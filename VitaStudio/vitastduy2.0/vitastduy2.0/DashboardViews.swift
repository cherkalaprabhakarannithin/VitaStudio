import SwiftUI

// MARK: - Dashboard Tab
struct DashboardTabViewDashboard: View {
    @ObservedObject var viewModel: VitaStudyViewModel
    @Binding var showingTaskSheet: Bool
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                // Quick Stats
                HStack(spacing: 12) {
                    QuickStatCardDashboard(
                        icon: "hourglass.bottomhalf.fill",
                        title: "Focus Hours",
                        value: String(viewModel.totalFocusHours),
                        color: VitaColors.primary
                    )
                    
                    QuickStatCardDashboard(
                        icon: "calendar",
                        title: "Today",
                        value: String(viewModel.todayStats.sessions),
                        color: VitaColors.secondary
                    )
                }
                
                // Today Stats
                HStack(spacing: 12) {
                    QuickStatCardDashboard(
                        icon: "clock",
                        title: "Study Time",
                        value: "\(viewModel.todayStats.hours)h",
                        color: VitaColors.accent
                    )
                    
                    QuickStatCardDashboard(
                        icon: "checkmark.circle",
                        title: "Exercises",
                        value: String(viewModel.todayStats.exercises),
                        color: VitaColors.primary
                    )
                }
                
                HStack(spacing: 12) {
                    QuickStatCardDashboard(
                        icon: "tree.fill",
                        title: "Forest",
                        value: String(viewModel.completedForestCount),
                        color: VitaColors.primary
                    )
                    
                    QuickStatCardDashboard(
                        icon: "leaf.circle.fill",
                        title: "Coins",
                        value: String(viewModel.focusCoins),
                        color: VitaColors.secondary
                    )
                }
                
                // Add Task Button
                Button(action: { showingTaskSheet = true }) {
                    HStack(spacing: 12) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 20, weight: .bold))
                        
                        Text("Create New Task")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                        
                        Spacer()
                        
                        Image(systemName: "arrow.right")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(16)
                    .foregroundColor(.white)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                VitaColors.primary,
                                VitaColors.secondary
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(14)
                }
                .accessibilityLabel("Create new task")
                .accessibilityHint("Opens the task creation form.")
                
                // Upcoming Tasks
                VStack(alignment: .leading, spacing: 12) {
                    Text("Scheduled Tasks")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(VitaColors.dark)
                    
                    if viewModel.allTasks.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "calendar.badge.exclamationmark")
                                .font(.system(size: 32, weight: .semibold))
                                .foregroundColor(.gray.opacity(0.4))
                            
                            Text("No tasks yet")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.gray)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 32)
                        .background(.ultraThinMaterial)
                        .cornerRadius(14)
                    } else {
                        VStack(spacing: 10) {
                            ForEach(viewModel.allTasks.prefix(5)) { task in
                                TaskRowViewDashboard(task: task, viewModel: viewModel)
                            }
                        }
                    }
                }
            }
            .padding(16)
        }
    }
}

struct QuickStatCardDashboard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(color)
                Spacer()
            }
            
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(VitaColors.dark)
            
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(.ultraThinMaterial)
        .cornerRadius(12)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(title)
        .accessibilityValue(value)
    }
}

typealias QuickStatCard = QuickStatCardDashboard

struct TaskRowViewDashboard: View {
    let task: StudyTask
    @ObservedObject var viewModel: VitaStudyViewModel
    
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Image(systemName: task.taskType.icon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(VitaColors.primary)
                    
                    Text(task.name)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(VitaColors.dark)
                }
                
                HStack(spacing: 12) {
                    Label(
                        "\(task.duration)m",
                        systemImage: "clock"
                    )
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.gray)
                    
                    Label(
                        "\(task.breakDuration)m break",
                        systemImage: "cup.and.saucer"
                    )
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.gray)
                }
            }
            
            Spacer()
            
            Button(action: { viewModel.startTask(task) }) {
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(VitaColors.primary)
            }
            .accessibilityLabel("Start \(task.name)")
            .accessibilityHint("Begins a \(task.duration) minute \(task.taskType.rawValue.lowercased()) session.")
        }
        .padding(12)
        .background(.ultraThinMaterial)
        .cornerRadius(12)
        .accessibilityElement(children: .contain)
    }
}

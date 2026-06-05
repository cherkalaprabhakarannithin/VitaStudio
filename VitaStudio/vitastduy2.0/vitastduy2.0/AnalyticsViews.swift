import SwiftUI

// MARK: - Analytics Tab
struct AnalyticsTabView: View {
    @ObservedObject var viewModel: VitaStudyViewModel
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                // Summary Cards
                VStack(spacing: 12) {
                    Text("Your Stats")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundColor(VitaColors.dark)
                    
                    HStack(spacing: 12) {
                        StatCardAnalytics(
                            icon: "hourglass.bottomhalf.fill",
                            title: "Total Hours",
                            value: String(viewModel.totalFocusHours),
                            color: VitaColors.primary
                        )
                        
                        StatCardAnalytics(
                            icon: "checkmark.circle.fill",
                            title: "Sessions",
                            value: String(viewModel.sessionsHistory.count),
                            color: VitaColors.secondary
                        )
                    }
                    
                    HStack(spacing: 12) {
                        StatCardAnalytics(
                            icon: "tree.fill",
                            title: "Forest",
                            value: String(viewModel.completedForestCount),
                            color: VitaColors.primary
                        )
                        
                        StatCardAnalytics(
                            icon: "calendar.badge.clock",
                            title: "Week Min",
                            value: String(viewModel.weeklyForestMinutes),
                            color: VitaColors.secondary
                        )
                    }
                }
                
                // Weekly Progress
                VStack(alignment: .leading, spacing: 12) {
                    Text("This Week")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(VitaColors.dark)
                    
                    VStack(spacing: 10) {
                        HStack(spacing: 12) {
                            ForEach(0..<7, id: \.self) { day in
                                VStack(spacing: 6) {
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(
                                            LinearGradient(
                                                gradient: Gradient(colors: [
                                                    VitaColors.primary.opacity(Double(Int.random(in: 3...10)) / 10),
                                                    VitaColors.secondary.opacity(Double(Int.random(in: 3...10)) / 10)
                                                ]),
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(height: CGFloat(Int.random(in: 40...140)))
                                    
                                    Text(["M", "T", "W", "T", "F", "S", "S"][day])
                                        .font(.system(size: 10, weight: .semibold))
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(12)
                        .background(LiquidGlass(color: Color.white.opacity(0.5)))
                        .cornerRadius(12)
                    }
                }
                
                // Recent Sessions
                VStack(alignment: .leading, spacing: 12) {
                    Text("Recent Sessions")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(VitaColors.dark)
                    
                    if viewModel.sessionsHistory.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "calendar.badge.minus")
                                .font(.system(size: 32, weight: .semibold))
                                .foregroundColor(.gray.opacity(0.3))
                            Text("No sessions yet")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.gray)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 24)
                        .background(LiquidGlass(color: Color.white.opacity(0.3)))
                        .cornerRadius(12)
                    } else {
                        VStack(spacing: 8) {
                            ForEach(viewModel.sessionsHistory.reversed().prefix(5), id: \.id) { session in
                                SessionAnalyticsRow(session: session)
                            }
                        }
                    }
                }
            }
            .padding(16)
        }
    }
}

struct StatCardAnalytics: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(VitaColors.dark)
            
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(LiquidGlass(color: color.opacity(0.08)))
        .cornerRadius(12)
    }
}

struct SessionAnalyticsRow: View {
    let session: SessionAnalytics
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: session.taskType.icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(VitaColors.primary)
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(session.taskType.rawValue)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(VitaColors.dark)
                
                HStack(spacing: 12) {
                    Label("\(session.duration)m", systemImage: "clock")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(.gray)
                    
                    Label("⭐ \(session.focusScore)", systemImage: "")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(.gray)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(session.exercisesCompleted)")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(VitaColors.primary)
                
                Text("exercises")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(.gray)
            }
        }
        .padding(12)
        .background(LiquidGlass(color: Color.white.opacity(0.4)))
        .cornerRadius(12)
    }
}

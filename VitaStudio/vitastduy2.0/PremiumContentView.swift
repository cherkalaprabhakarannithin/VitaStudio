import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = VitaStudyViewModel()
    @EnvironmentObject var notificationManager: NotificationManager
    @State private var showingTaskSheet = false
    
    var body: some View {
        ZStack {
            // Liquid Glass Background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.97, green: 0.96, blue: 0.95),
                    Color(red: 0.99, green: 0.97, blue: 0.96)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Premium Header with Liquid Glass
                PremiumHeaderView(viewModel: viewModel)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                
                // Tab Bar with Liquid Glass
                LiquidGlassTabBar(selectedTab: $viewModel.selectedTab)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 12)
                
                // Tab Content
                ZStack {
                    TabView(selection: $viewModel.selectedTab) {
                        // Dashboard Tab
                        DashboardTabView(viewModel: viewModel, showingTaskSheet: $showingTaskSheet)
                            .tag(0)
                        
                        // Active Session Tab
                        ActiveSessionTabView(viewModel: viewModel)
                            .tag(1)
                        
                        // Analytics Tab
                        AnalyticsTabView(viewModel: viewModel)
                            .tag(2)
                        
                        // AI Chat Tab
                        AIChatTabView(viewModel: viewModel)
                            .tag(3)
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    .ignoresSafeArea(edges: .bottom)
                }
            }
        }
        .sheet(isPresented: $showingTaskSheet) {
            CreateTaskSheet(viewModel: viewModel, isPresented: $showingTaskSheet)
        }
        .sheet(isPresented: $viewModel.showResetSuggestion) {
            ResetExerciseSheet(viewModel: viewModel)
        }
        .onAppear {
            viewModel.loadTasks()
        }
    }
}

// MARK: - Premium Header
struct PremiumHeaderView: View {
    @ObservedObject var viewModel: VitaStudyViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Image(systemName: "leaf.circle.fill")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(VitaColors.primary)
                        
                        Text("Vita Study")
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .foregroundColor(VitaColors.dark)
                    }
                    
                    Text(viewModel.currentTask?.name ?? "Ready to focus")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 8) {
                    StatBadge(
                        icon: "flame.circle.fill",
                        value: String(viewModel.currentStreak),
                        label: "Streak",
                        color: VitaColors.primary
                    )
                    
                    StatBadge(
                        icon: "star.circle.fill",
                        value: String(viewModel.totalPoints),
                        label: "Points",
                        color: VitaColors.secondary
                    )
                }
            }
        }
        .padding(16)
        .background(LiquidGlass(color: Color.white.opacity(0.7)))
        .cornerRadius(16)
    }
}

struct StatBadge: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(color)
            
            VStack(alignment: .trailing, spacing: 0) {
                Text(value)
                    .font(.system(size: 12, weight: .bold))
                Text(label)
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundColor(.gray)
            }
        }
    }
}

// MARK: - Liquid Glass Tab Bar
struct LiquidGlassTabBar: View {
    @Binding var selectedTab: Int
    let tabs = ["Dashboard", "Session", "Analytics", "AI Chat"]
    let icons = ["house.fill", "timer", "chart.bar.fill", "message.circle.fill"]
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(tabs.indices, id: \.self) { index in
                VStack(spacing: 4) {
                    Image(systemName: icons[index])
                        .font(.system(size: 16, weight: .semibold))
                    Text(tabs[index])
                        .font(.system(size: 10, weight: .semibold))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .foregroundColor(selectedTab == index ? .white : .gray)
                .background(
                    selectedTab == index ?
                    LinearGradient(
                        gradient: Gradient(colors: [
                            VitaColors.primary,
                            VitaColors.secondary
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ) :
                    LinearGradient(gradient: Gradient(colors: [Color.clear]), startPoint: .center, endPoint: .center)
                )
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gray.opacity(0.2), lineWidth: selectedTab == index ? 0 : 1)
                )
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        selectedTab = index
                    }
                }
            }
        }
        .padding(8)
        .background(LiquidGlass(color: Color.white.opacity(0.5)))
        .cornerRadius(16)
    }
}

// MARK: - Dashboard Tab
struct DashboardTabView: View {
    @ObservedObject var viewModel: VitaStudyViewModel
    @Binding var showingTaskSheet: Bool
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                // Quick Stats
                HStack(spacing: 12) {
                    QuickStatCard(
                        icon: "hourglass.bottomhalf.fill",
                        title: "Focus Hours",
                        value: String(viewModel.totalFocusHours),
                        color: VitaColors.primary
                    )
                    
                    QuickStatCard(
                        icon: "calendar",
                        title: "Today",
                        value: String(viewModel.todayStats.sessions),
                        color: VitaColors.secondary
                    )
                }
                
                // Today Stats
                HStack(spacing: 12) {
                    QuickStatCard(
                        icon: "clock",
                        title: "Study Time",
                        value: "\(viewModel.todayStats.hours)h",
                        color: VitaColors.accent
                    )
                    
                    QuickStatCard(
                        icon: "checkmark.circle",
                        title: "Exercises",
                        value: String(viewModel.todayStats.exercises),
                        color: VitaColors.primary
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
                        .background(LiquidGlass(color: Color.white.opacity(0.3)))
                        .cornerRadius(14)
                    } else {
                        VStack(spacing: 10) {
                            ForEach(viewModel.allTasks.prefix(5)) { task in
                                TaskRowView(task: task, viewModel: viewModel)
                            }
                        }
                    }
                }
            }
            .padding(16)
        }
    }
}

struct QuickStatCard: View {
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
        .background(LiquidGlass(color: color.opacity(0.1)))
        .cornerRadius(12)
    }
}

struct TaskRowView: View {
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
        }
        .padding(12)
        .background(LiquidGlass(color: Color.white.opacity(0.4)))
        .cornerRadius(12)
    }
}

// MARK: - Active Session Tab
struct ActiveSessionTabView: View {
    @ObservedObject var viewModel: VitaStudyViewModel
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                if viewModel.currentTask == nil {
                    VStack(spacing: 20) {
                        Image(systemName: "timer.circle.fill")
                            .font(.system(size: 60, weight: .semibold))
                            .foregroundColor(VitaColors.accent)
                        
                        Text("No Active Session")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(VitaColors.dark)
                        
                        Text("Start a task from the dashboard to begin your focus session")
                            .font(.system(size: 13, weight: .regular))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(32)
                } else {
                    // Timer Display
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        VitaColors.primary.opacity(0.1),
                                        VitaColors.secondary.opacity(0.1)
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        VStack(spacing: 16) {
                            Text(viewModel.currentTask?.name ?? "Session")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.gray)
                            
                            Text(viewModel.isOnBreak ? viewModel.formattedBreakTime : viewModel.formattedSessionTime)
                                .font(.system(size: 56, weight: .black, design: .monospaced))
                                .foregroundColor(VitaColors.dark)
                            
                            if viewModel.isOnBreak {
                                Text("Break Time")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(VitaColors.primary)
                            }
                        }
                    }
                    .frame(height: 280)
                    .padding(.horizontal, 20)
                    
                    // Energy & Fatigue Bars
                    VStack(spacing: 14) {
                        // Energy
                        VStack(spacing: 6) {
                            HStack {
                                HStack(spacing: 6) {
                                    Image(systemName: "heart.fill")
                                        .font(.system(size: 12, weight: .bold))
                                    Text("Energy")
                                        .font(.system(size: 12, weight: .semibold))
                                }
                                .foregroundColor(Color(red: 0.46, green: 0.89, blue: 0.60))
                                
                                Spacer()
                                
                                Text("\(viewModel.energyPercentage)%")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(VitaColors.dark)
                            }
                            
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(Color.gray.opacity(0.2))
                                
                                Capsule()
                                    .fill(Color(red: 0.46, green: 0.89, blue: 0.60))
                                    .frame(width: max(0, CGFloat(viewModel.energyPercentage) / 100 * 300), height: 10)
                            }
                            .frame(height: 10)
                        }
                        .padding(12)
                        .background(LiquidGlass(color: Color(red: 0.46, green: 0.89, blue: 0.60).opacity(0.08)))
                        .cornerRadius(12)
                        
                        // Fatigue
                        VStack(spacing: 6) {
                            HStack {
                                HStack(spacing: 6) {
                                    Image(systemName: "bolt.fill")
                                        .font(.system(size: 12, weight: .bold))
                                    Text("Fatigue")
                                        .font(.system(size: 12, weight: .semibold))
                                }
                                .foregroundColor(VitaColors.primary)
                                
                                Spacer()
                                
                                Text("\(viewModel.fatiguePercentage)%")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(VitaColors.dark)
                            }
                            
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(Color.gray.opacity(0.2))
                                
                                Capsule()
                                    .fill(VitaColors.primary)
                                    .frame(width: max(0, CGFloat(viewModel.fatiguePercentage) / 100 * 300), height: 10)
                            }
                            .frame(height: 10)
                        }
                        .padding(12)
                        .background(LiquidGlass(color: VitaColors.primary.opacity(0.08)))
                        .cornerRadius(12)
                    }
                    
                    // Control Buttons
                    HStack(spacing: 12) {
                        if !viewModel.isOnBreak {
                            Button(action: {
                                if viewModel.isTaskRunning {
                                    viewModel.pauseTask()
                                } else {
                                    viewModel.resumeTask()
                                }
                            }) {
                                HStack(spacing: 8) {
                                    Image(systemName: viewModel.isTaskRunning ? "pause.fill" : "play.fill")
                                        .font(.system(size: 14, weight: .bold))
                                    Text(viewModel.isTaskRunning ? "Pause" : "Resume")
                                        .font(.system(size: 12, weight: .bold))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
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
                                .cornerRadius(10)
                            }
                            
                            Button(action: { viewModel.startBreak() }) {
                                HStack(spacing: 6) {
                                    Image(systemName: "cup.and.saucer.fill")
                                        .font(.system(size: 13, weight: .bold))
                                    Text("Break")
                                        .font(.system(size: 12, weight: .bold))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .foregroundColor(VitaColors.dark)
                                .background(
                                    LiquidGlass(color: VitaColors.accent)
                                )
                                .cornerRadius(10)
                            }
                        } else {
                            Button(action: { viewModel.endBreak() }) {
                                HStack(spacing: 8) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 14, weight: .bold))
                                    Text("Resume Study")
                                        .font(.system(size: 12, weight: .bold))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .foregroundColor(.white)
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [
                                            Color(red: 0.46, green: 0.89, blue: 0.60),
                                            Color(red: 0.35, green: 0.80, blue: 0.50)
                                        ]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .cornerRadius(10)
                            }
                        }
                        
                        Button(action: { viewModel.completeTask() }) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(Color(red: 0.46, green: 0.89, blue: 0.60))
                                .frame(width: 48, height: 48)
                                .background(
                                    LiquidGlass(color: Color(red: 0.46, green: 0.89, blue: 0.60).opacity(0.15))
                                )
                                .cornerRadius(10)
                        }
                    }
                }
            }
            .padding(16)
        }
    }
}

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

// MARK: - AI Chat Tab
struct AIChatTabView: View {
    @ObservedObject var viewModel: VitaStudyViewModel
    @FocusState private var isInputFocused: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // Chat Messages
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 12) {
                    if viewModel.aiMessages.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "bubble.right.fill")
                                .font(.system(size: 40, weight: .semibold))
                                .foregroundColor(VitaColors.primary.opacity(0.3))
                            
                            Text("Chat with AI Wellness Coach")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundColor(VitaColors.dark)
                            
                            Text("Ask about your focus, fatigue, tips, and more!")
                                .font(.system(size: 12, weight: .regular))
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(32)
                    } else {
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(viewModel.aiMessages) { message in
                                ChatMessageView(message: message)
                            }
                        }
                    }
                }
                .padding(16)
            }
            
            Divider()
            
            // Input Area
            HStack(spacing: 12) {
                TextField("Ask me anything...", text: $viewModel.aiInputText)
                    .font(.system(size: 13, weight: .regular))
                    .textFieldStyle(.roundedBorder)
                    .focused($isInputFocused)
                
                Button(action: {
                    viewModel.sendAIMessage()
                    isInputFocused = false
                }) {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 40, height: 40)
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
                        .cornerRadius(8)
                }
            }
            .padding(12)
            .background(LiquidGlass(color: Color.white.opacity(0.6)))
        }
    }
}

struct ChatMessageView: View {
    let message: AIMessage
    
    var body: some View {
        HStack(spacing: 12) {
            if message.isUser {
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(message.content)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(.white)
                        .padding(12)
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
                        .cornerRadius(12)
                    
                    Text(message.timestamp.formatted(date: .omitted, time: .shortened))
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(.gray)
                }
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Text(message.content)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(VitaColors.dark)
                        .padding(12)
                        .background(LiquidGlass(color: Color.white.opacity(0.6)))
                        .cornerRadius(12)
                    
                    Text(message.timestamp.formatted(date: .omitted, time: .shortened))
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(.gray)
                }
                
                Spacer()
            }
        }
    }
}

// MARK: - Sheets
struct CreateTaskSheet: View {
    @ObservedObject var viewModel: VitaStudyViewModel
    @Binding var isPresented: Bool
    
    var body: some View {
        NavigationView {
            Form {
                Section("Task Details") {
                    TextField("Task Name", text: $viewModel.newTaskName)
                    
                    Picker("Task Type", selection: $viewModel.newTaskType) {
                        ForEach(TaskType.allCases, id: \.self) { type in
                            Label(type.rawValue, systemImage: type.icon)
                                .tag(type)
                        }
                    }
                }
                
                Section("Duration") {
                    Stepper("Study Duration: \(viewModel.newTaskDuration) min", value: $viewModel.newTaskDuration, in: 5...120, step: 5)
                    Stepper("Break Duration: \(viewModel.newBreakDuration) min", value: $viewModel.newBreakDuration, in: 1...30, step: 1)
                }
                
                Section("Schedule") {
                    DatePicker("Date & Time", selection: $viewModel.newTaskDate)
                }
            }
            .navigationTitle("Create Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        viewModel.createNewTask()
                        isPresented = false
                    }
                    .disabled(viewModel.newTaskName.isEmpty)
                }
                
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
            }
        }
    }
}

struct ResetExerciseSheet: View {
    @ObservedObject var viewModel: VitaStudyViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    VitaColors.primary.opacity(0.15),
                                    VitaColors.secondary.opacity(0.15)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    Image(systemName: viewModel.suggestedExercise?.icon ?? "figure.walk")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(VitaColors.primary)
                }
                .frame(height: 120)
                
                VStack(spacing: 8) {
                    Text(viewModel.suggestedExercise?.name ?? "Reset Exercise")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(VitaColors.dark)
                    
                    Text("Time to take a quick break and refresh your mind!")
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                }
                
                if let exercise = viewModel.suggestedExercise {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Instructions:")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(VitaColors.dark)
                        
                        ForEach(exercise.instructions.indices, id: \.self) { index in
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(VitaColors.primary)
                                    .frame(width: 20, height: 20)
                                    .overlay(
                                        Text("\(index + 1)")
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundColor(.white)
                                    )
                                
                                Text(exercise.instructions[index])
                                    .font(.system(size: 12, weight: .regular))
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .padding(12)
                    .background(LiquidGlass(color: Color.white.opacity(0.5)))
                    .cornerRadius(12)
                }
            }
            
            Spacer()
            
            HStack(spacing: 12) {
                Button(action: {
                    viewModel.showResetSuggestion = false
                    dismiss()
                }) {
                    Text("Skip")
                        .font(.system(size: 14, weight: .bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .foregroundColor(VitaColors.dark)
                        .background(LiquidGlass(color: Color.white.opacity(0.6)))
                        .cornerRadius(10)
                }
                
                Button(action: {
                    viewModel.completeExercise()
                    dismiss()
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 14, weight: .bold))
                        Text("Complete")
                            .font(.system(size: 14, weight: .bold))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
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
                    .cornerRadius(10)
                }
            }
        }
        .padding(20)
    }
}

// MARK: - Liquid Glass Effect
struct LiquidGlass: View {
    let color: Color
    
    var body: some View {
        ZStack {
            color
                .opacity(0.7)
            
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.white.opacity(0.3),
                    Color.white.opacity(0.1)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(NotificationManager())
}

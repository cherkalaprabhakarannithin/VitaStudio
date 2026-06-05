import SwiftUI

struct FocusHomeView: View {
    @ObservedObject var viewModel: VitaStudyViewModel
    
    var body: some View {
        VStack(spacing: 22) {
            VStack(spacing: 12) {
                Text("Ready to grow focus")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(VitaColors.dark)
                
                Text("Choose a Pomodoro length, plant a seed, and stay here until it becomes a tree.")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)
            }
            
            FocusTreeProgressView(tree: nil, progress: 0, isIdle: true)
                .frame(height: 300)
            
            VStack(spacing: 12) {
                Stepper("Focus: \(viewModel.newTaskDuration) min", value: $viewModel.newTaskDuration, in: 5...120, step: 5)
                Stepper("Break: \(viewModel.newBreakDuration) min", value: $viewModel.newBreakDuration, in: 1...30, step: 1)
            }
            .font(.system(size: 14, weight: .semibold))
            .foregroundColor(VitaColors.dark)
            .padding(14)
            .background(LiquidGlass(color: Color.white.opacity(0.5)))
            .cornerRadius(14)
            
            Button {
                viewModel.startQuickFocusSession()
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 18, weight: .bold))
                    
                    Text("Start Focus")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .foregroundColor(.white)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.21, green: 0.58, blue: 0.36),
                            VitaColors.primary
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(16)
            }
            .accessibilityLabel("Start focus")
            .accessibilityHint("Plants a seed and starts the focus timer.")
            
            FocusStatsStrip(viewModel: viewModel)
        }
    }
}

struct FocusStatsStrip: View {
    @ObservedObject var viewModel: VitaStudyViewModel
    
    var body: some View {
        HStack(spacing: 12) {
            QuickStatCardDashboard(icon: "flame.fill", title: "Streak", value: String(viewModel.currentStreak), color: VitaColors.primary)
            QuickStatCardDashboard(icon: "tree.fill", title: "Forest", value: String(viewModel.completedForestCount), color: Color(red: 0.21, green: 0.58, blue: 0.36))
            QuickStatCardDashboard(icon: "leaf.circle.fill", title: "Coins", value: String(viewModel.focusCoins), color: VitaColors.secondary)
        }
    }
}

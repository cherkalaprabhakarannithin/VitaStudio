import SwiftUI

struct FocusSessionView: View {
    let tree: FocusTree
    let task: StudyTask
    @ObservedObject var viewModel: VitaStudyViewModel
    
    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 6) {
                Text(task.name)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(VitaColors.dark)
                
                Text(viewModel.isOnBreak ? "Break time" : "Stay focused, your tree is growing")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.gray)
            }
            
            FocusTreeProgressView(tree: tree, progress: viewModel.focusProgress)
                .frame(height: 330)
            
            Text(viewModel.isOnBreak ? viewModel.formattedBreakTime : viewModel.formattedSessionTime)
                .font(.system(size: 44, weight: .black, design: .monospaced))
                .foregroundColor(VitaColors.dark)
                .accessibilityLabel("Timer")
                .accessibilityValue(viewModel.isOnBreak ? viewModel.formattedBreakTime : viewModel.formattedSessionTime)
            
            HStack(spacing: 12) {
                if !viewModel.isOnBreak {
                    Button {
                        viewModel.abandonActiveTree(reason: "Session interrupted.")
                    } label: {
                        Label("Give Up", systemImage: "xmark.circle.fill")
                            .font(.system(size: 13, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .foregroundColor(.white)
                            .background(LiquidGlass(color: VitaColors.primary))
                            .cornerRadius(12)
                    }
                    .accessibilityLabel("Give up focus session")
                    .accessibilityHint("Stops the timer and marks the active tree as withered.")
                    
                    Button {
                        viewModel.startBreak()
                    } label: {
                        Label("Break", systemImage: "cup.and.saucer.fill")
                            .font(.system(size: 13, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .foregroundColor(VitaColors.dark)
                            .background(LiquidGlass(color: VitaColors.accent))
                            .cornerRadius(12)
                    }
                } else {
                    Button {
                        viewModel.endBreak()
                    } label: {
                        Label("Resume Study", systemImage: "checkmark.circle.fill")
                            .font(.system(size: 13, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .foregroundColor(.white)
                            .background(LiquidGlass(color: Color(red: 0.21, green: 0.58, blue: 0.36)))
                            .cornerRadius(12)
                    }
                }
                
                Image(systemName: "hourglass")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(Color(red: 0.21, green: 0.58, blue: 0.36))
                    .frame(width: 52, height: 52)
                    .background(LiquidGlass(color: Color(red: 0.21, green: 0.58, blue: 0.36).opacity(0.16)))
                    .cornerRadius(12)
                    .accessibilityHidden(true)
            }
            
            VStack(spacing: 14) {
                FocusMetricBar(title: "Energy", value: viewModel.energyPercentage, color: Color(red: 0.46, green: 0.89, blue: 0.60), icon: "heart.fill")
                FocusMetricBar(title: "Fatigue", value: viewModel.fatiguePercentage, color: VitaColors.primary, icon: "bolt.fill")
            }
        }
    }
}

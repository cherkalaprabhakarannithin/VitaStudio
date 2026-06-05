import SwiftUI

// MARK: - Premium Header
struct PremiumHeaderView: View {
    @ObservedObject var viewModel: VitaStudyViewModel
    @Binding var showingAccessibilitySettings: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Image(systemName: "leaf.circle.fill")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(VitaColors.primary)
                        
                        Text("VitaStudio")
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .foregroundColor(VitaColors.dark)
                    }
                    
                    Text(viewModel.currentTask?.name ?? "Ready to focus")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                Button {
                    showingAccessibilitySettings = true
                } label: {
                    Image(systemName: "accessibility")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(VitaColors.primary)
                        .frame(width: 44, height: 44)
                        .background(LiquidGlass(color: Color.white.opacity(0.7)))
                        .cornerRadius(12)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Accessibility settings")
                .accessibilityHint("Opens display and motion options for this app.")
                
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
        .accessibilityElement(children: .contain)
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

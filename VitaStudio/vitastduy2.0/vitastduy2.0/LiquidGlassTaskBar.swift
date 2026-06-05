import SwiftUI

// MARK: - Liquid Glass Task Bar
struct LiquidGlassTaskBar: View {
    @Binding var selectedTab: Int
    let reduceMotion: Bool
    @AppStorage("vitaAccessibilityHighContrast") private var highContrast = false
    
    private let tabs: [TaskBarItem] = [
        TaskBarItem(title: "Dashboard", icon: "house.fill", accessibilityHint: "Shows today's study tasks and quick stats."),
        TaskBarItem(title: "Session", icon: "timer", accessibilityHint: "Shows the active focus timer and session controls."),
        TaskBarItem(title: "Analytics", icon: "chart.bar.fill", accessibilityHint: "Shows focus history and weekly progress."),
        TaskBarItem(title: "Forest", icon: "tree.fill", accessibilityHint: "Shows your focus forest, coins, and tree unlocks.")
    ]
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(tabs.indices, id: \.self) { index in
                let tab = tabs[index]
                
                Button {
                    withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
                        selectedTab = index
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 16, weight: .semibold))
                        Text(tab.title)
                            .font(.caption2.weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .padding(.vertical, 8)
                    .foregroundColor(selectedTab == index ? .white : inactiveColor)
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
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
                .accessibilityHint(tab.accessibilityHint)
                .accessibilityAddTraits(selectedTab == index ? [.isSelected] : [])
            }
        }
        .padding(8)
        .background(LiquidGlass(color: Color.white.opacity(0.5)))
        .cornerRadius(16)
        .accessibilityLabel("Task bar")
    }
    
    private var inactiveColor: Color {
        highContrast ? VitaColors.dark : .gray
    }
}

private struct TaskBarItem {
    let title: String
    let icon: String
    let accessibilityHint: String
}

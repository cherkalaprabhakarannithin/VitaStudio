import SwiftUI

// MARK: - Liquid Glass Effect
struct LiquidGlass: View {
    let color: Color
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @AppStorage("vitaAccessibilitySolidGlass") private var solidGlass = false
    @AppStorage("vitaAccessibilityHighContrast") private var highContrast = false
    
    var body: some View {
        ZStack {
            if reduceTransparency || solidGlass || highContrast {
                color
                    .opacity(0.95)
            } else {
                color
                    .opacity(0.7)
            }
            
            if !reduceTransparency && !solidGlass && !highContrast {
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
}

extension View {
    @ViewBuilder
    func conditionalDynamicType(_ enabled: Bool) -> some View {
        if enabled {
            self.dynamicTypeSize(.accessibility2)
        } else {
            self
        }
    }
}

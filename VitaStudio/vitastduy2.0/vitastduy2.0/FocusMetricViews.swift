import SwiftUI

struct FocusMetricBar: View {
    let title: String
    let value: Int
    let color: Color
    let icon: String
    
    var body: some View {
        VStack(spacing: 7) {
            HStack {
                Label(title, systemImage: icon)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(color)
                
                Spacer()
                
                Text("\(value)%")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(VitaColors.dark)
            }
            
            MeterBar(value: value, color: color)
        }
        .padding(12)
        .background(LiquidGlass(color: color.opacity(0.08)))
        .cornerRadius(12)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(title)
        .accessibilityValue("\(value) percent")
    }
}

struct MeterBar: View {
    let value: Int
    let color: Color
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.gray.opacity(0.2))
                
                Capsule()
                    .fill(color)
                    .frame(width: geometry.size.width * min(max(CGFloat(value) / 100, 0), 1))
            }
        }
        .frame(height: 10)
        .accessibilityHidden(true)
    }
}

import SwiftUI

struct PlantProgressRing: View {
    let plant: Plant?
    let progress: Double
    var isIdle = false
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.7), lineWidth: 18)
            
            Circle()
                .trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.21, green: 0.58, blue: 0.36),
                            VitaColors.primary
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 18, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.35), value: progress)
            
            VStack(spacing: 12) {
                PlantStageView(plant: plant, isIdle: isIdle)
                Text(stageTitle)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(VitaColors.dark)
                Text("\(Int(progress * 100))%")
                    .font(.system(size: 12, weight: .black))
                    .foregroundColor(VitaColors.primary)
            }
        }
        .padding(24)
        .background(LiquidGlass(color: Color.white.opacity(0.38)))
        .cornerRadius(24)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(stageTitle)
        .accessibilityValue("\(Int(progress * 100)) percent complete")
    }
    
    private var stageTitle: String {
        guard let plant else { return "Seed ready" }
        if plant.isDead { return "Ready to restart" }
        if plant.isCompleted { return "Healthy tree" }
        
        switch plant.growthStage {
        case 0: return "Seed"
        case 1: return "Sprout"
        case 2: return "Small plant"
        case 3: return "Growing tree"
        case 4: return "Almost full tree"
        default: return "Healthy tree"
        }
    }
}

struct PlantStageView: View {
    let plant: Plant?
    var isIdle = false
    
    private var stage: Int {
        if isIdle { return 0 }
        if plant?.isCompleted == true { return 5 }
        return plant?.growthStage ?? 0
    }
    
    private var isDead: Bool {
        plant?.isDead == true
    }
    
    var body: some View {
        ZStack {
            if plant?.isCompleted == true && !isDead {
                Circle()
                    .fill(VitaColors.accent.opacity(0.36))
                    .frame(width: 150, height: 150)
                    .blur(radius: 9)
            }
            
            Image(systemName: symbol)
                .font(.system(size: size, weight: .black))
                .foregroundColor(color)
                .scaleEffect(plant?.isCompleted == true ? 1.08 : 1)
                .opacity(isDead ? 0.72 : 1)
                .animation(.spring(response: 0.45, dampingFraction: 0.72), value: stage)
                .animation(.easeInOut(duration: 0.35), value: isDead)
            
            if isDead {
                Image(systemName: "bolt.slash.fill")
                    .font(.system(size: 36, weight: .black))
                    .foregroundColor(Color(red: 0.33, green: 0.20, blue: 0.13))
                    .offset(x: 30, y: -34)
                    .rotationEffect(.degrees(-18))
            }
        }
        .frame(width: 170, height: 170)
    }
    
    private var symbol: String {
        if isDead { return "tree" }
        
        switch stage {
        case 0: return "circle.fill"
        case 1: return "leaf.fill"
        case 2: return "camera.macro"
        case 3: return "tree"
        default: return "tree.fill"
        }
    }
    
    private var size: CGFloat {
        switch stage {
        case 0: return 34
        case 1: return 58
        case 2: return 78
        case 3: return 102
        case 4: return 122
        default: return 136
        }
    }
    
    private var color: Color {
        if isDead { return Color(red: 0.35, green: 0.24, blue: 0.16) }
        if stage == 0 { return Color(red: 0.45, green: 0.28, blue: 0.16) }
        return Color(red: 0.21, green: 0.58, blue: 0.36)
    }
}

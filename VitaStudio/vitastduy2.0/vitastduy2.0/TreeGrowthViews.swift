import SwiftUI

struct FocusTreeProgressView: View {
    let tree: FocusTree?
    let progress: Double
    var isIdle = false
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.65), lineWidth: 18)
            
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
                TreeStageVisual(tree: tree, isIdle: isIdle)
                
                Text(stageTitle)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(VitaColors.dark)
                
                Text("\(Int(progress * 100))%")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(VitaColors.primary)
            }
        }
        .padding(22)
        .background(LiquidGlass(color: Color.white.opacity(0.38)))
        .cornerRadius(20)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(stageTitle)
        .accessibilityValue("\(Int(progress * 100)) percent grown")
    }
    
    private var stageTitle: String {
        guard let tree else { return "Seed ready" }
        if tree.isDead { return "Tree withered" }
        if tree.isCompleted { return "Fully grown tree" }
        
        switch tree.growthStage {
        case 0: return "Seed planted"
        case 1: return "Sprout"
        case 2: return "Small plant"
        case 3: return "Growing tree"
        case 4: return "Almost full tree"
        default: return "Fully grown tree"
        }
    }
}

struct TreeStageVisual: View {
    let tree: FocusTree?
    var isIdle = false
    
    private var stage: Int {
        if isIdle { return 0 }
        return tree?.displayStage ?? 0
    }
    
    private var isDead: Bool {
        tree?.isDead == true
    }
    
    private var isComplete: Bool {
        tree?.isCompleted == true || stage == 5
    }
    
    var body: some View {
        ZStack {
            if isComplete && !isDead {
                Circle()
                    .fill(VitaColors.accent.opacity(0.35))
                    .frame(width: 150, height: 150)
                    .blur(radius: 8)
            }
            
            Image(systemName: symbol)
                .font(.system(size: size, weight: .bold))
                .foregroundColor(color)
                .scaleEffect(isComplete ? 1.08 : 1)
                .animation(.spring(response: 0.45, dampingFraction: 0.72), value: stage)
            
            if isDead {
                Image(systemName: "bolt.slash.fill")
                    .font(.system(size: 34, weight: .bold))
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
        case 0: return 32
        case 1: return 58
        case 2: return 76
        case 3: return 100
        case 4: return 120
        default: return 132
        }
    }
    
    private var color: Color {
        if isDead { return Color(red: 0.35, green: 0.24, blue: 0.16) }
        if stage == 0 { return Color(red: 0.45, green: 0.28, blue: 0.16) }
        return Color(red: 0.21, green: 0.58, blue: 0.36)
    }
}

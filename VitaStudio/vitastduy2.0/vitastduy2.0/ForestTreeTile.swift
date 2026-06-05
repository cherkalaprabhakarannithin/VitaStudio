import SwiftUI

struct ForestTreeTile: View {
    let tree: FocusTree
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(spacing: 8) {
                TreeStageVisual(tree: tree)
                    .frame(width: 58, height: 58)
                    .scaleEffect(0.42)
                    .frame(width: 58, height: 58)
                
                Text(tree.treeType.rawValue)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(VitaColors.dark)
                    .lineLimit(1)
                
                Text(statusText)
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundColor(tree.isCompleted ? VitaColors.primary : .gray)
            }
            .frame(maxWidth: .infinity, minHeight: 112)
            .padding(10)
            
            if tree.isCompleted {
                Image(systemName: "sparkle")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(VitaColors.primary)
                    .padding(8)
            }
            
            if tree.isDead {
                Image(systemName: "bolt.slash.fill")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color(red: 0.33, green: 0.20, blue: 0.13))
                    .padding(8)
            }
        }
        .background(LiquidGlass(color: Color.white.opacity(tree.isDead ? 0.22 : 0.5)))
        .cornerRadius(12)
        .shadow(color: tree.isCompleted ? VitaColors.primary.opacity(0.18) : .clear, radius: 10, x: 0, y: 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(tree.treeType.rawValue) tree")
        .accessibilityValue("\(statusText), stage \(tree.displayStage) of 5, \(Int(tree.focusedSeconds / 60)) focused minutes")
    }
    
    private var statusText: String {
        if tree.isDead { return "Withered" }
        if tree.isCompleted { return "Grown" }
        return "Stage \(tree.growthStage)"
    }
}

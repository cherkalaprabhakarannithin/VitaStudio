import SwiftUI

struct TreeTypeRow: View {
    let treeType: FocusTreeType
    @ObservedObject var viewModel: VitaStudyViewModel
    
    private var isUnlocked: Bool {
        viewModel.unlockedTreeTypes.contains(treeType)
    }
    
    private var isSelected: Bool {
        viewModel.selectedTreeType == treeType
    }
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: treeType.icon)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(isUnlocked ? VitaColors.primary : .gray)
                .frame(width: 36, height: 36)
                .background(LiquidGlass(color: (isUnlocked ? VitaColors.primary : Color.gray).opacity(0.1)))
                .cornerRadius(10)
            
            VStack(alignment: .leading, spacing: 3) {
                Text(treeType.rawValue)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(VitaColors.dark)
                
                Text(isUnlocked ? "Unlocked" : "\(treeType.cost) coins")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Button {
                if isUnlocked {
                    viewModel.selectTreeType(treeType)
                } else {
                    viewModel.unlockTreeType(treeType)
                }
            } label: {
                Text(isSelected ? "Selected" : isUnlocked ? "Use" : "Unlock")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(isSelected ? VitaColors.dark : .white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(isSelected ? LiquidGlass(color: VitaColors.accent) : LiquidGlass(color: VitaColors.primary))
                    .cornerRadius(9)
            }
            .disabled(!isUnlocked && viewModel.focusCoins < treeType.cost)
            .opacity(!isUnlocked && viewModel.focusCoins < treeType.cost ? 0.45 : 1)
            .accessibilityLabel(isUnlocked ? "Use \(treeType.rawValue)" : "Unlock \(treeType.rawValue)")
            .accessibilityValue(isUnlocked ? "Unlocked" : "\(treeType.cost) coins")
        }
        .padding(12)
        .background(LiquidGlass(color: Color.white.opacity(0.45)))
        .cornerRadius(12)
    }
}

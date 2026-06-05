import SwiftUI

// MARK: - Forest Tab
struct ForestTabView: View {
    @ObservedObject var viewModel: VitaStudyViewModel
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                HStack(spacing: 12) {
                    QuickStatCard(
                        icon: "tree.fill",
                        title: "Trees",
                        value: String(viewModel.completedForestCount),
                        color: VitaColors.primary
                    )
                    
                    QuickStatCard(
                        icon: "leaf.circle.fill",
                        title: "Coins",
                        value: String(viewModel.focusCoins),
                        color: VitaColors.secondary
                    )
                }
                
                HStack(spacing: 12) {
                    QuickStatCard(
                        icon: "flame.fill",
                        title: "Streak",
                        value: String(viewModel.userStats.streak),
                        color: VitaColors.primary
                    )
                    
                    QuickStatCard(
                        icon: "timer",
                        title: "Minutes",
                        value: String(viewModel.userStats.totalFocusTime),
                        color: VitaColors.secondary
                    )
                }
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Tree Nursery")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(VitaColors.dark)
                    
                    VStack(spacing: 10) {
                        ForEach(FocusTreeType.allCases) { treeType in
                            TreeTypeRow(treeType: treeType, viewModel: viewModel)
                        }
                    }
                }
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Your Forest")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(VitaColors.dark)
                    
                    if viewModel.forestTrees.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "tree")
                                .font(.system(size: 36, weight: .semibold))
                                .foregroundColor(.gray.opacity(0.35))
                            
                            Text("No trees planted yet")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.gray)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 28)
                        .background(LiquidGlass(color: Color.white.opacity(0.35)))
                        .cornerRadius(14)
                    } else {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 92), spacing: 12)], spacing: 12) {
                            ForEach(viewModel.forestTrees.prefix(24)) { tree in
                                ForestTreeTile(tree: tree)
                            }
                        }
                    }
                }
            }
            .padding(16)
        }
    }
}

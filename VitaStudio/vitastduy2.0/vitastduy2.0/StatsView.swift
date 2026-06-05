import SwiftUI

struct StatsView: View {
    @ObservedObject var viewModel: StatsViewModel
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                HStack(spacing: 12) {
                    ForestStatCard(icon: "timer", title: "Minutes", value: "\(viewModel.totalFocusMinutes)")
                    ForestStatCard(icon: "checkmark.circle.fill", title: "Done", value: "\(viewModel.completedSessions)")
                }
                
                HStack(spacing: 12) {
                    ForestStatCard(icon: "arrow.counterclockwise.circle.fill", title: "Restarts", value: "\(viewModel.failedSessions)")
                    ForestStatCard(icon: "percent", title: "Restart", value: "\(viewModel.failureRate)%")
                }
                
                HStack(spacing: 12) {
                    ForestStatCard(icon: "flame.fill", title: "Streak", value: "\(viewModel.stats.streak)")
                    ForestStatCard(icon: "leaf.circle.fill", title: "Coins", value: "\(viewModel.stats.coins)")
                }
                
                HStack(spacing: 12) {
                    ForestStatCard(icon: "figure.mind.and.body", title: "Resets", value: "\(viewModel.totalResetsCompleted)")
                    ForestStatCard(icon: "sparkles", title: "Unlocked", value: "\(viewModel.stats.unlockedPlantKinds.count)")
                }
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Recent Sessions")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundColor(VitaColors.dark)
                    
                    if viewModel.plants.isEmpty {
                        Text("Finish one study block to start your progress history.")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity)
                            .padding(24)
                            .background(LiquidGlass(color: Color.white.opacity(0.35)))
                            .cornerRadius(16)
                    } else {
                        VStack(spacing: 10) {
                            ForEach(viewModel.plants.prefix(8)) { plant in
                                RecentPlantRow(plant: plant)
                            }
                        }
                    }
                }
            }
            .padding(18)
        }
    }
}

struct RecentPlantRow: View {
    let plant: Plant
    
    var body: some View {
        HStack(spacing: 12) {
            PlantStageView(plant: plant)
                .scaleEffect(0.22)
                .frame(width: 40, height: 40)
            
            VStack(alignment: .leading, spacing: 3) {
                Text(plant.kind.rawValue)
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundColor(VitaColors.dark)
                Text("\(Int(plant.focusedSeconds / 60)) focused minutes")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.gray)
                Label(plant.kinestheticMode.rawValue, systemImage: plant.kinestheticMode.systemImage)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Text(plant.isCompleted ? "Grown" : "Restart")
                .font(.system(size: 11, weight: .black))
                .foregroundColor(plant.isCompleted ? VitaColors.primary : .gray)
        }
        .padding(12)
        .background(LiquidGlass(color: Color.white.opacity(0.45)))
        .cornerRadius(14)
    }
}

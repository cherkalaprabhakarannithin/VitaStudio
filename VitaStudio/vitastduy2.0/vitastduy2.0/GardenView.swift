import SwiftUI

struct GardenView: View {
    @ObservedObject var viewModel: GardenViewModel
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Plant Shop")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundColor(VitaColors.dark)
                    
                    VStack(spacing: 10) {
                        ForEach(PlantKind.allCases) { kind in
                            PlantKindRow(kind: kind, viewModel: viewModel)
                        }
                    }
                }
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Study Garden")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundColor(VitaColors.dark)
                    
                    if viewModel.plants.isEmpty {
                        EmptyGardenView()
                    } else {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 94), spacing: 12)], spacing: 12) {
                            ForEach(viewModel.plants) { plant in
                                PlantTile(plant: plant)
                            }
                        }
                    }
                }
            }
            .padding(18)
        }
    }
}

struct PlantKindRow: View {
    let kind: PlantKind
    @ObservedObject var viewModel: GardenViewModel
    
    private var isUnlocked: Bool {
        viewModel.stats.unlockedPlantKinds.contains(kind)
    }
    
    private var isSelected: Bool {
        viewModel.stats.selectedPlantKind == kind
    }
    
    var body: some View {
        HStack(spacing: 12) {
            PlantStageView(plant: Plant.preview(kind: kind), isIdle: false)
                .scaleEffect(0.24)
                .frame(width: 42, height: 42)
            
            VStack(alignment: .leading, spacing: 3) {
                Text(kind.rawValue)
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundColor(VitaColors.dark)
                Text(isUnlocked ? "Unlocked" : "\(kind.unlockCost) coins")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Button {
                isUnlocked ? viewModel.select(kind) : viewModel.unlock(kind)
            } label: {
                Text(isSelected ? "Selected" : isUnlocked ? "Use" : "Unlock")
                    .font(.system(size: 12, weight: .black))
                    .foregroundColor(isSelected ? VitaColors.dark : .white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(isSelected ? LiquidGlass(color: VitaColors.accent) : LiquidGlass(color: VitaColors.primary))
                    .cornerRadius(10)
            }
            .disabled(!isUnlocked && viewModel.stats.coins < kind.unlockCost)
            .opacity(!isUnlocked && viewModel.stats.coins < kind.unlockCost ? 0.45 : 1)
        }
        .padding(12)
        .background(LiquidGlass(color: Color.white.opacity(0.45)))
        .cornerRadius(14)
    }
}

struct PlantTile: View {
    let plant: Plant
    
    var body: some View {
        VStack(spacing: 7) {
            PlantStageView(plant: plant)
                .scaleEffect(0.42)
                .frame(width: 62, height: 62)
            
            Text(plant.kind.rawValue)
                .font(.system(size: 11, weight: .black))
                .foregroundColor(VitaColors.dark)
                .lineLimit(1)
            
            Text(status)
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(plant.isCompleted ? VitaColors.primary : .gray)
                .lineLimit(1)
            
            Label(plant.kinestheticMode.rawValue, systemImage: plant.kinestheticMode.systemImage)
                .font(.system(size: 8, weight: .black))
                .foregroundColor(.gray)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, minHeight: 132)
        .padding(10)
        .background(LiquidGlass(color: Color.white.opacity(plant.isDead ? 0.22 : 0.52)))
        .cornerRadius(14)
        .shadow(color: plant.isCompleted ? VitaColors.primary.opacity(0.18) : .clear, radius: 10, x: 0, y: 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(plant.kind.rawValue) plant")
        .accessibilityValue("\(status), stage \(plant.growthStage) of 5")
    }
    
    private var status: String {
        if plant.isDead { return "Restart" }
        if plant.isCompleted { return "Tree" }
        return "Stage \(plant.growthStage)"
    }
}

struct EmptyGardenView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "tree")
                .font(.system(size: 42, weight: .bold))
                .foregroundColor(.gray.opacity(0.35))
            Text("No plants yet")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 34)
        .background(LiquidGlass(color: Color.white.opacity(0.35)))
        .cornerRadius(16)
    }
}

private extension Plant {
    static func preview(kind: PlantKind) -> Plant {
        Plant(
            id: UUID(),
            startTime: Date(),
            duration: 25 * 60,
            setupDuration: 2 * 60,
            growthStage: 5,
            isDead: false,
            isCompleted: true,
            kind: kind,
            kinestheticMode: .stretch,
            completedAt: Date(),
            focusedSeconds: 25 * 60
        )
    }
}

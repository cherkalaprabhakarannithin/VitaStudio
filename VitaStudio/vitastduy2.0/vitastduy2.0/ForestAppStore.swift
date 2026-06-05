import Combine
import Foundation

@MainActor
final class ForestAppStore: ObservableObject {
    @Published private(set) var state: ForestAppState
    
    init(state: ForestAppState? = nil) {
        self.state = state ?? ForestPersistenceStore.load()
        normalizeStreak()
    }
    
    var plants: [Plant] { state.plants }
    var sessions: [Session] { state.sessions }
    var stats: Stats { state.stats }
    
    func update(_ mutation: (inout ForestAppState) -> Void) {
        mutation(&state)
        ForestPersistenceStore.save(state)
    }
    
    func setSelectedPlantKind(_ kind: PlantKind) {
        guard state.stats.unlockedPlantKinds.contains(kind) else { return }
        update { $0.stats.selectedPlantKind = kind }
    }
    
    func unlock(_ kind: PlantKind) {
        guard !state.stats.unlockedPlantKinds.contains(kind),
              state.stats.coins >= kind.unlockCost else { return }
        
        update {
            $0.stats.coins -= kind.unlockCost
            $0.stats.unlockedPlantKinds.insert(kind)
            $0.stats.selectedPlantKind = kind
        }
    }
    
    private func normalizeStreak() {
        guard let last = state.stats.lastCompletionDate else { return }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let lastDay = calendar.startOfDay(for: last)
        guard let days = calendar.dateComponents([.day], from: lastDay, to: today).day, days > 1 else { return }
        
        update { $0.stats.streak = 0 }
    }
}

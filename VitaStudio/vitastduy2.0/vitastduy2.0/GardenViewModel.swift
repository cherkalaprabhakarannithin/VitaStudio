import Combine
import Foundation

@MainActor
final class GardenViewModel: ObservableObject {
    @Published private(set) var plants: [Plant] = []
    @Published private(set) var stats = Stats()
    
    private let store: ForestAppStore
    private var cancellables: Set<AnyCancellable> = []
    
    init(store: ForestAppStore) {
        self.store = store
        bind()
    }
    
    func unlock(_ kind: PlantKind) {
        store.unlock(kind)
    }
    
    func select(_ kind: PlantKind) {
        store.setSelectedPlantKind(kind)
    }
    
    private func bind() {
        store.$state
            .sink { [weak self] state in
                self?.plants = state.plants
                self?.stats = state.stats
            }
            .store(in: &cancellables)
    }
}

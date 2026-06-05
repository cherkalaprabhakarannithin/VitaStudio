import Combine
import Foundation

@MainActor
final class StatsViewModel: ObservableObject {
    @Published private(set) var plants: [Plant] = []
    @Published private(set) var sessions: [Session] = []
    @Published private(set) var stats = Stats()
    
    private let store: ForestAppStore
    private var cancellables: Set<AnyCancellable> = []
    
    init(store: ForestAppStore) {
        self.store = store
        bind()
    }
    
    var totalFocusMinutes: Int {
        Int(stats.totalFocusTime / 60)
    }
    
    var completedSessions: Int {
        plants.filter(\.isCompleted).count
    }
    
    var failedSessions: Int {
        plants.filter(\.isDead).count
    }
    
    var failureRate: Int {
        guard !plants.isEmpty else { return 0 }
        return Int((Double(failedSessions) / Double(plants.count)) * 100)
    }
    
    var totalResetsCompleted: Int {
        stats.totalResetsCompleted
    }
    
    private func bind() {
        store.$state
            .sink { [weak self] state in
                self?.plants = state.plants
                self?.sessions = state.sessions
                self?.stats = state.stats
            }
            .store(in: &cancellables)
    }
}

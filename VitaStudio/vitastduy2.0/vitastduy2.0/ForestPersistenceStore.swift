import Foundation

enum ForestPersistenceStore {
    private static let storageKey = "forestStyleAppState"
    
    static func load() -> ForestAppState {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let state = try? JSONDecoder().decode(ForestAppState.self, from: data) else {
            return ForestAppState()
        }
        return state
    }
    
    static func save(_ state: ForestAppState) {
        guard let data = try? JSONEncoder().encode(state) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }
}

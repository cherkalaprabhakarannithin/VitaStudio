import Foundation

// MARK: - Models
struct StudyTask: Identifiable, Codable {
    let id = UUID()
    var name: String
    var taskType: TaskType
    var scheduledDate: Date
    var duration: Int // minutes
    var breakDuration: Int // minutes
    var isCompleted: Bool = false
    var focusScore: Int = 0
    var exercisesCompleted: Int = 0
    var createdDate: Date = Date()
    
    enum CodingKeys: String, CodingKey {
        case name, taskType, scheduledDate, duration, breakDuration, isCompleted, focusScore, exercisesCompleted, createdDate
    }
}

enum TaskType: String, Codable, CaseIterable {
    case study = "Study"
    case reading = "Reading"
    case assignment = "Assignment"
    case coding = "Coding"
    case revision = "Revision"
    
    var icon: String {
        switch self {
        case .study: return "book.fill"
        case .reading: return "text.book.closed.fill"
        case .assignment: return "list.bullet.clipboard.fill"
        case .coding: return "chevron.left.slash.chevron.right"
        case .revision: return "checkmark.circle.fill"
        }
    }
}

struct SessionAnalytics: Identifiable {
    let id = UUID()
    let date: Date
    let taskType: TaskType
    let duration: Int
    let focusScore: Int
    let exercisesCompleted: Int
    let breaksTaken: Int
    let energyLevel: Int
}

struct FatigueAlert: Identifiable {
    let id = UUID()
    let timestamp: Date
    let fatigueLevel: Double
    let suggestion: String
    let exerciseName: String
}

struct ResistanceExercise: Identifiable, Equatable {
    let id: Int
    let name: String
    let icon: String
    let duration: Int
    let points: Int
    let instructions: [String]
    
    static func == (lhs: ResistanceExercise, rhs: ResistanceExercise) -> Bool {
        lhs.id == rhs.id
    }
}

enum FocusTreeState: String, Codable {
    case growing = "Growing"
    case completed = "Completed"
    case failed = "Failed"
}

enum FocusTreeType: String, Codable, CaseIterable, Identifiable {
    case oak = "Oak"
    case pine = "Pine"
    case maple = "Maple"
    case cherry = "Cherry"
    case olive = "Olive"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .oak: return "tree.fill"
        case .pine: return "tree"
        case .maple: return "leaf.fill"
        case .cherry: return "camera.macro"
        case .olive: return "leaf.circle.fill"
        }
    }
    
    var cost: Int {
        switch self {
        case .oak: return 0
        case .pine: return 80
        case .maple: return 120
        case .cherry: return 180
        case .olive: return 240
        }
    }
}

struct FocusSession: Identifiable, Codable {
    let id: UUID
    var taskName: String
    var focusDuration: Int
    var breakDuration: Int
    var startedAt: Date
    var completedAt: Date?
    var treeID: UUID
}

struct UserStats: Codable {
    var coins: Int = 0
    var streak: Int = 0
    var totalFocusTime: Int = 0
}

struct Tree: Identifiable, Codable {
    let id: UUID
    var taskName: String
    var treeType: FocusTreeType
    var plantedAt: Date
    var completedAt: Date?
    var plannedDuration: Int
    var focusedSeconds: TimeInterval
    var growthStage: Int
    var isDead: Bool
    var isCompleted: Bool
    var state: FocusTreeState
    var coinsEarned: Int
    
    var growthProgress: Double {
        guard plannedDuration > 0 else { return 0 }
        return min(focusedSeconds / TimeInterval(plannedDuration * 60), 1)
    }
    
    var displayStage: Int {
        if isDead { return growthStage }
        if isCompleted { return 5 }
        return growthStage
    }
}

typealias FocusTree = Tree

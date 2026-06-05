import Foundation

enum PlantKind: String, Codable, CaseIterable, Identifiable {
    case oak = "Oak"
    case pine = "Pine"
    case maple = "Maple"
    case blossom = "Blossom"
    case olive = "Olive"
    
    var id: String { rawValue }
    
    var unlockCost: Int {
        switch self {
        case .oak: return 0
        case .pine: return 80
        case .maple: return 140
        case .blossom: return 220
        case .olive: return 300
        }
    }
}

enum KinestheticMode: String, Codable, CaseIterable, Identifiable {
    case stretch = "Stretch"
    case walk = "Walk"
    case breathe = "Breathe"
    case deskReset = "Desk Reset"
    
    var id: String { rawValue }
    
    var systemImage: String {
        switch self {
        case .stretch: return "figure.flexibility"
        case .walk: return "figure.walk"
        case .breathe: return "wind"
        case .deskReset: return "chair"
        }
    }
    
    var prompt: String {
        switch self {
        case .stretch: return "Loosen shoulders, wrists, neck, and back."
        case .walk: return "Walk slowly, then return ready to sit still."
        case .breathe: return "Breathe in for four, hold, then release."
        case .deskReset: return "Clear your desk and place your body in focus posture."
        }
    }
}

struct KinestheticResetExercise: Identifiable, Codable, Equatable {
    let id: Int
    let name: String
    let icon: String
    let duration: Int
    let points: Int
    let instructions: [String]
    
    static let library: [KinestheticResetExercise] = [
        KinestheticResetExercise(
            id: 1,
            name: "Neck & Shoulder Release",
            icon: "figure.cooldown",
            duration: 90,
            points: 10,
            instructions: [
                "Drop your shoulders away from your ears.",
                "Slowly turn your head left and right.",
                "Roll both shoulders backward for ten calm circles."
            ]
        ),
        KinestheticResetExercise(
            id: 2,
            name: "Box Breathing Reset",
            icon: "lungs.fill",
            duration: 60,
            points: 8,
            instructions: [
                "Inhale for four counts.",
                "Hold for four counts.",
                "Exhale for four counts, then hold again."
            ]
        ),
        KinestheticResetExercise(
            id: 3,
            name: "Posture Reboot",
            icon: "figure.stand",
            duration: 30,
            points: 6,
            instructions: [
                "Place both feet flat on the floor.",
                "Lengthen your spine and open your chest.",
                "Relax your jaw and reset your gaze."
            ]
        ),
        KinestheticResetExercise(
            id: 4,
            name: "Eye & Wrist Relief",
            icon: "eye.fill",
            duration: 45,
            points: 8,
            instructions: [
                "Look at something far away for twenty seconds.",
                "Open and close your hands slowly.",
                "Circle both wrists in each direction."
            ]
        ),
        KinestheticResetExercise(
            id: 5,
            name: "Full Body Stretch",
            icon: "figure.flexibility",
            duration: 120,
            points: 14,
            instructions: [
                "Stand up and reach both arms overhead.",
                "Fold forward gently with soft knees.",
                "Rise slowly and take three steady breaths."
            ]
        )
    ]
}

struct Plant: Identifiable, Codable, Equatable {
    let id: UUID
    var startTime: Date
    var duration: TimeInterval
    var setupDuration: TimeInterval
    var growthStage: Int
    var isDead: Bool
    var isCompleted: Bool
    var kind: PlantKind
    var kinestheticMode: KinestheticMode
    var completedAt: Date?
    var focusedSeconds: TimeInterval
    
    var progress: Double {
        guard duration > 0 else { return 0 }
        return min(max(focusedSeconds / duration, 0), 1)
    }
    
    enum CodingKeys: String, CodingKey {
        case id, startTime, duration, setupDuration, growthStage, isDead, isCompleted, kind, kinestheticMode, completedAt, focusedSeconds
    }
    
    init(
        id: UUID,
        startTime: Date,
        duration: TimeInterval,
        setupDuration: TimeInterval = 2 * 60,
        growthStage: Int,
        isDead: Bool,
        isCompleted: Bool,
        kind: PlantKind,
        kinestheticMode: KinestheticMode = .stretch,
        completedAt: Date?,
        focusedSeconds: TimeInterval
    ) {
        self.id = id
        self.startTime = startTime
        self.duration = duration
        self.setupDuration = setupDuration
        self.growthStage = growthStage
        self.isDead = isDead
        self.isCompleted = isCompleted
        self.kind = kind
        self.kinestheticMode = kinestheticMode
        self.completedAt = completedAt
        self.focusedSeconds = focusedSeconds
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        startTime = try container.decode(Date.self, forKey: .startTime)
        duration = try container.decode(TimeInterval.self, forKey: .duration)
        setupDuration = try container.decodeIfPresent(TimeInterval.self, forKey: .setupDuration) ?? 2 * 60
        growthStage = try container.decode(Int.self, forKey: .growthStage)
        isDead = try container.decode(Bool.self, forKey: .isDead)
        isCompleted = try container.decode(Bool.self, forKey: .isCompleted)
        kind = try container.decode(PlantKind.self, forKey: .kind)
        kinestheticMode = try container.decodeIfPresent(KinestheticMode.self, forKey: .kinestheticMode) ?? .stretch
        completedAt = try container.decodeIfPresent(Date.self, forKey: .completedAt)
        focusedSeconds = try container.decode(TimeInterval.self, forKey: .focusedSeconds)
    }
}

struct Session: Identifiable, Codable, Equatable {
    let id: UUID
    var plantID: UUID
    var startTime: Date
    var endTime: Date?
    var duration: TimeInterval
    var setupDuration: TimeInterval
    var kinestheticMode: KinestheticMode
    var completed: Bool
    var resetsCompleted: Int = 0
    
    enum CodingKeys: String, CodingKey {
        case id, plantID, startTime, endTime, duration, setupDuration, kinestheticMode, completed, resetsCompleted
    }
    
    init(
        id: UUID,
        plantID: UUID,
        startTime: Date,
        endTime: Date?,
        duration: TimeInterval,
        setupDuration: TimeInterval = 2 * 60,
        kinestheticMode: KinestheticMode = .stretch,
        completed: Bool,
        resetsCompleted: Int = 0
    ) {
        self.id = id
        self.plantID = plantID
        self.startTime = startTime
        self.endTime = endTime
        self.duration = duration
        self.setupDuration = setupDuration
        self.kinestheticMode = kinestheticMode
        self.completed = completed
        self.resetsCompleted = resetsCompleted
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        plantID = try container.decode(UUID.self, forKey: .plantID)
        startTime = try container.decode(Date.self, forKey: .startTime)
        endTime = try container.decodeIfPresent(Date.self, forKey: .endTime)
        duration = try container.decode(TimeInterval.self, forKey: .duration)
        setupDuration = try container.decodeIfPresent(TimeInterval.self, forKey: .setupDuration) ?? 2 * 60
        kinestheticMode = try container.decodeIfPresent(KinestheticMode.self, forKey: .kinestheticMode) ?? .stretch
        completed = try container.decode(Bool.self, forKey: .completed)
        resetsCompleted = try container.decodeIfPresent(Int.self, forKey: .resetsCompleted) ?? 0
    }
}

struct Stats: Codable, Equatable {
    var coins: Int = 0
    var streak: Int = 0
    var totalFocusTime: TimeInterval = 0
    var totalResetsCompleted: Int = 0
    var lastCompletionDate: Date?
    var unlockedPlantKinds: Set<PlantKind> = [.oak]
    var selectedPlantKind: PlantKind = .oak
    var selectedKinestheticMode: KinestheticMode = .stretch
    
    enum CodingKeys: String, CodingKey {
        case coins, streak, totalFocusTime, totalResetsCompleted, lastCompletionDate, unlockedPlantKinds, selectedPlantKind, selectedKinestheticMode
    }
    
    init() {}
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        coins = try container.decodeIfPresent(Int.self, forKey: .coins) ?? 0
        streak = try container.decodeIfPresent(Int.self, forKey: .streak) ?? 0
        totalFocusTime = try container.decodeIfPresent(TimeInterval.self, forKey: .totalFocusTime) ?? 0
        totalResetsCompleted = try container.decodeIfPresent(Int.self, forKey: .totalResetsCompleted) ?? 0
        lastCompletionDate = try container.decodeIfPresent(Date.self, forKey: .lastCompletionDate)
        unlockedPlantKinds = try container.decodeIfPresent(Set<PlantKind>.self, forKey: .unlockedPlantKinds) ?? [.oak]
        selectedPlantKind = try container.decodeIfPresent(PlantKind.self, forKey: .selectedPlantKind) ?? .oak
        selectedKinestheticMode = try container.decodeIfPresent(KinestheticMode.self, forKey: .selectedKinestheticMode) ?? .stretch
    }
}

struct ForestAppState: Codable, Equatable {
    var plants: [Plant] = []
    var sessions: [Session] = []
    var stats = Stats()
}

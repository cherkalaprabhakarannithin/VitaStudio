import Combine
import Foundation

enum FocusSessionPhase: String {
    case idle
    case kinestheticSetup
    case focus
    case completed
    case failed
}

@MainActor
final class FocusSessionViewModel: ObservableObject {
    @Published var focusMinutes = 25
    @Published var setupMinutes = 2
    @Published var resetEveryMinutes = 8
    @Published var selectedKinestheticMode: KinestheticMode
    @Published private(set) var activePlant: Plant?
    @Published private(set) var remainingSeconds: TimeInterval = 25 * 60
    @Published private(set) var setupRemainingSeconds: TimeInterval = 2 * 60
    @Published private(set) var phase: FocusSessionPhase = .idle
    @Published private(set) var isRunning = false
    @Published private(set) var isPaused = false
    @Published private(set) var currentEnergy: Double = 88
    @Published private(set) var currentFatigue: Double = 0
    @Published private(set) var completedResets = 0
    @Published var showResetPrompt = false
    @Published var suggestedExercise: KinestheticResetExercise?
    
    private let store: ForestAppStore
    private var timer: Timer?
    private var endDate: Date?
    private var pausedRemaining: TimeInterval = 0
    private var activeSessionID: UUID?
    private var lastResetPromptSecond: TimeInterval = 0
    private var didAnnounceFocusStart = false
    
    init(store: ForestAppStore) {
        self.store = store
        selectedKinestheticMode = store.stats.selectedKinestheticMode
        remainingSeconds = TimeInterval(focusMinutes * 60)
        setupRemainingSeconds = TimeInterval(setupMinutes * 60)
    }
    
    var progress: Double {
        guard let plant = activePlant, plant.duration > 0 else { return 0 }
        return min(max(plant.focusedSeconds / plant.duration, 0), 1)
    }
    
    var energyPercentage: Int {
        Int(currentEnergy.rounded())
    }
    
    var fatiguePercentage: Int {
        Int(currentFatigue.rounded())
    }
    
    var formattedRemainingTime: String {
        let total = Int(max(phase == .kinestheticSetup ? setupRemainingSeconds : remainingSeconds, 0))
        let minutes = total / 60
        let seconds = total % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var phaseTitle: String {
        switch phase {
        case .idle: return "Ready for kinesthetic focus"
        case .kinestheticSetup: return selectedKinestheticMode.rawValue
        case .focus: return isPaused ? "Paused" : "Study focus"
        case .completed: return "Tree grown"
        case .failed: return "Session interrupted"
        }
    }
    
    var phaseSubtitle: String {
        switch phase {
        case .idle: return "Pick a body primer, then start one study step."
        case .kinestheticSetup: return selectedKinestheticMode.prompt
        case .focus: return "Keep the task visible while your plant grows. Reset your body when your energy dips."
        case .completed: return "Your completed session was saved to the garden."
        case .failed: return "No shame. The session was interrupted and saved so you can restart cleanly."
        }
    }

    var coachTitle: String {
        switch phase {
        case .idle: return "Coach cue"
        case .kinestheticSetup: return "Prime your body"
        case .focus: return currentFatigue >= 55 ? "Reset recommended" : "Stay with the next step"
        case .completed: return "Session saved"
        case .failed: return "Restart gently"
        }
    }

    var coachMessage: String {
        switch phase {
        case .idle:
            return "Choose the shortest useful timer, clear one visible task, and let setup be part of starting."
        case .kinestheticSetup:
            return "Do the movement slowly. When the timer changes, begin with only the first two minutes of work."
        case .focus where isPaused:
            return "Paused is still progress. Resume with one tiny action, or stop cleanly and restart later."
        case .focus where currentFatigue >= 70:
            return "Energy is dipping. Take the suggested reset now, then return to the exact line or problem you left."
        case .focus where currentFatigue >= 45:
            return "Keep your eyes on one task surface. A short reset soon will protect the rest of the session."
        case .focus:
            return "You are in the good middle. Avoid adding new tasks; keep feeding this plant one minute at a time."
        case .completed:
            return "Log the win mentally: what made this block work, and what is the next smallest study step?"
        case .failed:
            return "The session was stored. Lower the timer by five minutes or switch the setup mode before trying again."
        }
    }

    var coachIcon: String {
        switch phase {
        case .idle: return "sparkles"
        case .kinestheticSetup: return selectedKinestheticMode.systemImage
        case .focus: return currentFatigue >= 55 ? "figure.mind.and.body" : "target"
        case .completed: return "checkmark.seal.fill"
        case .failed: return "arrow.counterclockwise.circle.fill"
        }
    }
    
    var setupProgress: Double {
        let duration = TimeInterval(setupMinutes * 60)
        guard duration > 0 else { return 1 }
        return min(max((duration - setupRemainingSeconds) / duration, 0), 1)
    }
    
    func start() {
        if isRunning {
            killActivePlant()
        } else {
            stopTimer()
        }
        
        let duration = TimeInterval(focusMinutes * 60)
        let setupDuration = TimeInterval(setupMinutes * 60)
        let plant = Plant(
            id: UUID(),
            startTime: Date(),
            duration: duration,
            setupDuration: setupDuration,
            growthStage: 0,
            isDead: false,
            isCompleted: false,
            kind: store.stats.selectedPlantKind,
            kinestheticMode: selectedKinestheticMode,
            completedAt: nil,
            focusedSeconds: 0
        )
        let session = Session(
            id: UUID(),
            plantID: plant.id,
            startTime: plant.startTime,
            endTime: nil,
            duration: duration,
            setupDuration: setupDuration,
            kinestheticMode: selectedKinestheticMode,
            completed: false
        )
        
        activePlant = plant
        activeSessionID = session.id
        remainingSeconds = duration
        setupRemainingSeconds = setupDuration
        currentEnergy = 88
        currentFatigue = 0
        completedResets = 0
        lastResetPromptSecond = 0
        didAnnounceFocusStart = setupDuration <= 0
        showResetPrompt = false
        suggestedExercise = nil
        phase = setupDuration > 0 ? .kinestheticSetup : .focus
        endDate = Date().addingTimeInterval(setupDuration > 0 ? setupDuration : duration)
        isRunning = true
        isPaused = false
        
        store.update {
            $0.plants.insert(plant, at: 0)
            $0.sessions.insert(session, at: 0)
        }
        startTimer()
        NotificationManager.shared.announceTaskStarted(setupDuration > 0 ? "Kinesthetic setup" : "Focus timer")
    }
    
    private func startTimer() {
        // Use target/selector to avoid capturing `self` in a @Sendable closure.
        timer = Timer.scheduledTimer(timeInterval: 1,
                                     target: FocusSessionViewModel.self,
                                     selector: #selector(FocusSessionViewModel.timerFired(_:)),
                                     userInfo: Unmanaged.passUnretained(self).toOpaque(),
                                     repeats: true)
        // Kick off an immediate tick on the main actor.
        tick()
    }
    
    @objc private static func timerFired(_ timer: Timer) {
        // Recover the instance reference from userInfo without capturing it in the closure.
        guard let opaque = timer.userInfo as? UnsafeMutableRawPointer else { return }
        let instance = Unmanaged<FocusSessionViewModel>.fromOpaque(opaque).takeUnretainedValue()
        Task { @MainActor in
            instance.tick()
        }
    }
    
    func pause() {
        guard isRunning, !isPaused else { return }
        pausedRemaining = phase == .kinestheticSetup ? setupRemainingSeconds : remainingSeconds
        isPaused = true
        stopTimer()
    }
    
    func resume() {
        guard isRunning, isPaused else { return }
        endDate = Date().addingTimeInterval(pausedRemaining)
        isPaused = false
        startTimer()
    }
    
    func stop() {
        killActivePlant()
    }
    
    func handleScenePhaseBackground() {
        guard isRunning else { return }
        killActivePlant()
    }
    
    func setKinestheticMode(_ mode: KinestheticMode) {
        selectedKinestheticMode = mode
        store.update { $0.stats.selectedKinestheticMode = mode }
    }
    
    func completeSuggestedReset() {
        guard let exercise = suggestedExercise else { return }
        
        completedResets += 1
        currentEnergy = min(100, currentEnergy + 18)
        currentFatigue = max(0, currentFatigue - 28)
        showResetPrompt = false
        suggestedExercise = nil
        
        store.update {
            $0.stats.coins += exercise.points
            $0.stats.totalResetsCompleted += 1
            if let sessionID = activeSessionID,
               let index = $0.sessions.firstIndex(where: { $0.id == sessionID }) {
                $0.sessions[index].resetsCompleted = completedResets
            }
        }
    }
    
    func dismissResetPrompt() {
        showResetPrompt = false
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func tick() {
        guard let endDate, var plant = activePlant, !plant.isDead, !plant.isCompleted else { return }
        
        if phase == .kinestheticSetup {
            setupRemainingSeconds = max(endDate.timeIntervalSinceNow, 0)
            if setupRemainingSeconds <= 0 {
                phase = .focus
                remainingSeconds = plant.duration
                self.endDate = Date().addingTimeInterval(plant.duration)
                if !didAnnounceFocusStart {
                    didAnnounceFocusStart = true
                    NotificationManager.shared.announceTaskStarted("Focus timer")
                }
            }
            return
        }
        
        remainingSeconds = max(endDate.timeIntervalSinceNow, 0)
        plant.focusedSeconds = plant.duration - remainingSeconds
        plant.growthStage = growthStage(for: plant.progress)
        activePlant = plant
        updateKinestheticState(for: plant)
        persistActivePlant(plant)
        
        if remainingSeconds <= 0 {
            completeActivePlant()
        }
    }
    
    private func growthStage(for progress: Double) -> Int {
        switch progress {
        case ..<0.2: return 0
        case ..<0.4: return 1
        case ..<0.6: return 2
        case ..<0.8: return 3
        case ..<1.0: return 4
        default: return 5
        }
    }
    
    private func completeActivePlant() {
        guard var plant = activePlant else { return }
        stopTimer()
        
        plant.focusedSeconds = plant.duration
        plant.growthStage = 5
        plant.isCompleted = true
        plant.isDead = false
        plant.completedAt = Date()
        activePlant = plant
        isRunning = false
        isPaused = false
        phase = .completed
        remainingSeconds = 0
        
        let baseCoins = max(10, Int(plant.duration / 60))
        let resetBonus = completedResets * 3
        store.update {
            if let index = $0.plants.firstIndex(where: { $0.id == plant.id }) {
                $0.plants[index] = plant
            }
            if let sessionID = activeSessionID,
               let index = $0.sessions.firstIndex(where: { $0.id == sessionID }) {
                $0.sessions[index].endTime = Date()
                $0.sessions[index].completed = true
                $0.sessions[index].resetsCompleted = completedResets
            }
            $0.stats.totalFocusTime += plant.duration
            $0.stats.totalResetsCompleted += plant.setupDuration > 0 ? 1 : 0
            updateStreak(stats: &$0.stats)
            $0.stats.coins += baseCoins + resetBonus + ($0.stats.streak >= 3 ? 5 : 0)
        }
        NotificationManager.shared.announceTaskEnded("Focus timer")
    }
    
    private func killActivePlant() {
        guard var plant = activePlant, !plant.isCompleted else { return }
        stopTimer()
        
        plant.isDead = true
        plant.isCompleted = false
        plant.completedAt = Date()
        activePlant = plant
        isRunning = false
        isPaused = false
        phase = .failed
        
        store.update {
            if let index = $0.plants.firstIndex(where: { $0.id == plant.id }) {
                $0.plants[index] = plant
            }
            if let sessionID = activeSessionID,
               let index = $0.sessions.firstIndex(where: { $0.id == sessionID }) {
                $0.sessions[index].endTime = Date()
                $0.sessions[index].completed = false
                $0.sessions[index].resetsCompleted = completedResets
            }
        }
        NotificationManager.shared.announceTaskEnded("Focus timer")
    }
    
    private func updateKinestheticState(for plant: Plant) {
        let elapsedMinutes = plant.focusedSeconds / 60
        let progressFatigue = plant.progress * 58
        let timeFatigue = min(35, elapsedMinutes * 1.15)
        currentFatigue = min(95, progressFatigue + timeFatigue - Double(completedResets * 16))
        currentEnergy = max(12, min(100, 88 - currentFatigue * 0.58 + Double(completedResets * 8)))
        
        guard phase == .focus, !showResetPrompt else { return }
        
        let cadence = TimeInterval(max(resetEveryMinutes, 3) * 60)
        let shouldPromptByCadence = plant.focusedSeconds - lastResetPromptSecond >= cadence
        let shouldPromptByFatigue = currentFatigue >= 55 && plant.focusedSeconds - lastResetPromptSecond >= 180
        
        if shouldPromptByCadence || shouldPromptByFatigue {
            suggestedExercise = exercise(for: selectedKinestheticMode)
            showResetPrompt = true
            lastResetPromptSecond = plant.focusedSeconds
        }
    }
    
    private func exercise(for mode: KinestheticMode) -> KinestheticResetExercise {
        let library = KinestheticResetExercise.library
        switch mode {
        case .stretch:
            return library.first { $0.name == "Full Body Stretch" } ?? library[0]
        case .walk:
            return KinestheticResetExercise(
                id: 6,
                name: "Walking Reset",
                icon: "figure.walk",
                duration: 120,
                points: 14,
                instructions: [
                    "Stand up and walk slowly around your space.",
                    "Let your eyes soften while your body moves.",
                    "Return to your desk and take one steady breath."
                ]
            )
        case .breathe:
            return library.first { $0.name == "Box Breathing Reset" } ?? library[1]
        case .deskReset:
            return library.first { $0.name == "Posture Reboot" } ?? library[2]
        }
    }
    
    private func persistActivePlant(_ plant: Plant) {
        store.update {
            if let index = $0.plants.firstIndex(where: { $0.id == plant.id }) {
                $0.plants[index] = plant
            }
        }
    }
    
    private func updateStreak(stats: inout Stats) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        guard let last = stats.lastCompletionDate else {
            stats.streak = 1
            stats.lastCompletionDate = Date()
            return
        }
        
        let lastDay = calendar.startOfDay(for: last)
        if lastDay == today {
            stats.lastCompletionDate = Date()
            return
        }
        
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: today), lastDay == yesterday {
            stats.streak += 1
        } else {
            stats.streak = 1
        }
        stats.lastCompletionDate = Date()
    }
}

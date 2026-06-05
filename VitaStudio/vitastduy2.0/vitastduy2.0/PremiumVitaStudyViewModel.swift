import SwiftUI
import Combine

// MARK: - View Model
@MainActor
class VitaStudyViewModel: NSObject, ObservableObject {
    // MARK: - Published Properties
    @Published var allTasks: [StudyTask] = []
    @Published var currentTask: StudyTask?
    @Published var isTaskRunning = false
    @Published var sessionTime: TimeInterval = 0
    @Published var isOnBreak = false
    @Published var breakTime: TimeInterval = 0
    
    // Energy & Fatigue
    @Published var currentEnergy: Double = 85.0
    @Published var currentFatigue: Double = 0.0
    @Published var fatigueAlerts: [FatigueAlert] = []
    
    // Analytics
    @Published var sessionsHistory: [SessionAnalytics] = []
    @Published var totalFocusHours: Int = 0
    @Published var totalPoints: Int = 0
    @Published var currentStreak: Int = 0
    @Published var todayStats: (sessions: Int, hours: Int, exercises: Int) = (0, 0, 0)
    
    // Focus Forest
    @Published var forestTrees: [FocusTree] = []
    @Published var focusSessions: [FocusSession] = []
    @Published var userStats = UserStats()
    @Published var focusCoins: Int = 0
    @Published var selectedTreeType: FocusTreeType = .oak
    @Published var unlockedTreeTypes: Set<FocusTreeType> = [.oak]
    
    // UI State
    @Published var selectedTab: Int = 0
    @Published var showTaskCreation = false
    @Published var showResetSuggestion = false
    @Published var suggestedExercise: ResistanceExercise?
    
    // Task Creation
    @Published var newTaskName: String = ""
    @Published var newTaskType: TaskType = .study
    @Published var newTaskDuration: Int = 25
    @Published var newBreakDuration: Int = 5
    @Published var newTaskDate: Date = Date()
    
    private var sessionTimer: Timer?
    private var breakTimer: Timer?
    private let exerciseDatabase = getExercisesLibrary()
    private var lastFatigueAlert: Double = 0
    @ObservedObject var notificationManager: NotificationManager = NotificationManager()
    
    // MARK: - Computed Properties
    var formattedSessionTime: String {
        let hours = Int(sessionTime) / 3600
        let minutes = (Int(sessionTime) % 3600) / 60
        let seconds = Int(sessionTime) % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
    
    var formattedBreakTime: String {
        let minutes = Int(breakTime) / 60
        let seconds = Int(breakTime) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var energyPercentage: Int { Int(currentEnergy) }
    var fatiguePercentage: Int { Int(currentFatigue) }
    var activeTree: FocusTree? { forestTrees.first { !$0.isDead && !$0.isCompleted && $0.state == .growing } }
    var activeSession: FocusSession? { focusSessions.first { $0.completedAt == nil } }
    var completedForestCount: Int { forestTrees.filter(\.isCompleted).count }
    var failedTreeCount: Int { forestTrees.filter(\.isDead).count }
    var focusProgress: Double {
        guard let task = currentTask, task.duration > 0 else { return 0 }
        return min(sessionTime / TimeInterval(task.duration * 60), 1)
    }
    
    var weeklyForestMinutes: Int {
        let weekStart = Calendar.current.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        return forestTrees
            .filter { $0.state == .completed && $0.plantedAt >= weekStart }
            .reduce(0) { $0 + Int($1.focusedSeconds / 60) }
    }
    
    // MARK: - Task Management
    func createNewTask() {
        let newTask = StudyTask(
            name: newTaskName,
            taskType: newTaskType,
            scheduledDate: newTaskDate,
            duration: newTaskDuration,
            breakDuration: newBreakDuration
        )
        allTasks.append(newTask)
        saveTasks()
        resetTaskForm()
        notificationManager.scheduleTaskReminder(taskName: newTaskName, atTime: newTaskDate)
    }
    
    func deleteTask(_ task: StudyTask) {
        allTasks.removeAll { $0.id == task.id }
        saveTasks()
    }
    
    func startTask(_ task: StudyTask) {
        stopBreakTimer()
        isOnBreak = false
        currentTask = task
        isTaskRunning = true
        sessionTime = 0
        currentEnergy = 85.0
        currentFatigue = 0.0
        lastFatigueAlert = 0
        plantFocusTree(for: task)
        startSessionTimer()
    }
    
    func startQuickFocusSession() {
        let task = StudyTask(
            name: "Focus Session",
            taskType: .study,
            scheduledDate: Date(),
            duration: newTaskDuration,
            breakDuration: newBreakDuration
        )
        startTask(task)
    }
    
    func pauseTask() {
        isTaskRunning = false
        stopSessionTimer()
    }
    
    func resumeTask() {
        isTaskRunning = true
        startSessionTimer()
    }
    
    func startBreak() {
        pauseTask()
        isOnBreak = true
        breakTime = 0
        guard let task = currentTask else { return }
        notificationManager.scheduleBreakReminder(duration: task.breakDuration * 60)
        startBreakTimer()
    }
    
    func endBreak() {
        isOnBreak = false
        stopBreakTimer()
        resumeTask()
    }
    
    func completeTask() {
        guard var task = currentTask else { return }
        
        stopSessionTimer()
        isTaskRunning = false
        
        task.isCompleted = true
        task.focusScore = calculateFocusScore()
        
        let analytics = SessionAnalytics(
            date: Date(),
            taskType: task.taskType,
            duration: Int(sessionTime) / 60,
            focusScore: task.focusScore,
            exercisesCompleted: task.exercisesCompleted,
            breaksTaken: 0,
            energyLevel: Int(currentEnergy)
        )
        
        sessionsHistory.append(analytics)
        totalFocusHours += Int(sessionTime) / 3600
        totalPoints += task.focusScore
        currentStreak += 1
        completeActiveTree(focusScore: task.focusScore)
        userStats.streak = currentStreak
        userStats.totalFocusTime += Int(sessionTime) / 60
        
        updateTodayStats()
        saveTasks()
        saveForest()
        currentTask = nil
    }
    
    // MARK: - Session Logic
    private func startSessionTimer() {
        sessionTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            DispatchQueue.main.async {
                self?.updateSessionMetrics()
            }
        }
    }
    
    private func stopSessionTimer() {
        sessionTimer?.invalidate()
        sessionTimer = nil
    }
    
    private func startBreakTimer() {
        breakTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.breakTime += 1
                guard let task = self.currentTask else { return }
                if self.breakTime >= TimeInterval(task.breakDuration * 60) {
                    self.endBreak()
                }
            }
        }
    }
    
    private func stopBreakTimer() {
        breakTimer?.invalidate()
        breakTimer = nil
    }
    
    private func updateSessionMetrics() {
        sessionTime += 1
        updateActiveTreeGrowth()
        updateFatigu()
        detectFatigue()
        
        if let task = currentTask, sessionTime >= TimeInterval(task.duration * 60) {
            completeTask()
        }
    }
    
    // MARK: - Focus Forest
    private func plantFocusTree(for task: StudyTask) {
        if activeTree != nil {
            abandonActiveTree(reason: "A new session was started.")
        }
        
        let treeID = UUID()
        let tree = FocusTree(
            id: treeID,
            taskName: task.name,
            treeType: selectedTreeType,
            plantedAt: Date(),
            completedAt: nil,
            plannedDuration: task.duration,
            focusedSeconds: 0,
            growthStage: 0,
            isDead: false,
            isCompleted: false,
            state: .growing,
            coinsEarned: 0
        )
        let session = FocusSession(
            id: UUID(),
            taskName: task.name,
            focusDuration: task.duration,
            breakDuration: task.breakDuration,
            startedAt: Date(),
            completedAt: nil,
            treeID: treeID
        )
        
        forestTrees.insert(tree, at: 0)
        focusSessions.insert(session, at: 0)
        saveForest()
    }
    
    private func updateActiveTreeGrowth() {
        guard let index = forestTrees.firstIndex(where: { $0.state == .growing }) else { return }
        forestTrees[index].focusedSeconds = sessionTime
        forestTrees[index].growthStage = growthStage(for: forestTrees[index])
    }
    
    private func completeActiveTree(focusScore: Int) {
        guard let index = forestTrees.firstIndex(where: { $0.state == .growing }) else { return }
        let minutes = max(1, Int(sessionTime / 60))
        let earned = max(5, min(60, minutes * 2 + focusScore / 4))
        
        forestTrees[index].focusedSeconds = sessionTime
        forestTrees[index].completedAt = Date()
        forestTrees[index].growthStage = 5
        forestTrees[index].isCompleted = true
        forestTrees[index].isDead = false
        forestTrees[index].state = .completed
        forestTrees[index].coinsEarned = earned
        focusCoins += earned
        userStats.coins = focusCoins
        
        if let sessionIndex = focusSessions.firstIndex(where: { $0.treeID == forestTrees[index].id }) {
            focusSessions[sessionIndex].completedAt = Date()
        }
        
        saveForest()
    }
    
    func abandonActiveTree(reason: String = "You left the focus session.") {
        guard isTaskRunning, !isOnBreak,
              let index = forestTrees.firstIndex(where: { $0.state == .growing }) else { return }
        
        stopSessionTimer()
        forestTrees[index].focusedSeconds = sessionTime
        forestTrees[index].growthStage = growthStage(for: forestTrees[index])
        forestTrees[index].completedAt = Date()
        forestTrees[index].isDead = true
        forestTrees[index].isCompleted = false
        forestTrees[index].state = .failed
        
        if let sessionIndex = focusSessions.firstIndex(where: { $0.treeID == forestTrees[index].id }) {
            focusSessions[sessionIndex].completedAt = Date()
        }
        
        isTaskRunning = false
        currentTask = nil
        saveForest()
    }
    
    private func growthStage(for tree: FocusTree) -> Int {
        guard !tree.isDead, !tree.isCompleted else { return tree.growthStage }
        return min(Int(tree.growthProgress / 0.2), 5)
    }
    
    func unlockTreeType(_ treeType: FocusTreeType) {
        guard !unlockedTreeTypes.contains(treeType), focusCoins >= treeType.cost else { return }
        focusCoins -= treeType.cost
        userStats.coins = focusCoins
        unlockedTreeTypes.insert(treeType)
        selectedTreeType = treeType
        saveForest()
    }
    
    func selectTreeType(_ treeType: FocusTreeType) {
        guard unlockedTreeTypes.contains(treeType) else { return }
        selectedTreeType = treeType
        saveForest()
    }
    
    private func updateFatigu() {
        let minutes = sessionTime / 60
        let baseFatigue: Double
        
        if minutes <= 15 {
            baseFatigue = Double(minutes) * 2.0
        } else if minutes <= 30 {
            baseFatigue = 30 + Double(minutes - 15) * 1.8
        } else if minutes <= 45 {
            baseFatigue = 57 + Double(minutes - 30) * 1.5
        } else {
            baseFatigue = 79 + Double(minutes - 45) * 1.0
        }
        
        currentFatigue = min(95, baseFatigue)
        currentEnergy = max(15, 85 - (currentFatigue * 0.65))
    }
    
    private func detectFatigue() {
        let thresholds: [Double] = [35, 60, 80]
        
        for threshold in thresholds {
            if currentFatigue >= threshold && lastFatigueAlert < threshold {
                suggestExercise()
                lastFatigueAlert = threshold
                break
            }
        }
    }
    
    private func suggestExercise() {
        suggestedExercise = exerciseDatabase.randomElement()
        showResetSuggestion = true
        
        if let exercise = suggestedExercise {
            let alert = FatigueAlert(
                timestamp: Date(),
                fatigueLevel: currentFatigue,
                suggestion: "Time for a quick reset!",
                exerciseName: exercise.name
            )
            fatigueAlerts.append(alert)
        }
    }
    
    func completeExercise() {
        guard let exercise = suggestedExercise else { return }
        
        if var task = currentTask {
            task.exercisesCompleted += 1
            currentTask = task
        }
        
        totalPoints += exercise.points
        currentEnergy = min(95, currentEnergy + 20)
        currentFatigue = max(0, currentFatigue - 25)
        showResetSuggestion = false
        suggestedExercise = nil
    }
    
    // MARK: - Analytics
    private func calculateFocusScore() -> Int {
        let durationScore = min(Int(sessionTime / 60) * 3, 50)
        let energyScore = Int(currentEnergy * 0.3)
        return durationScore + energyScore
    }
    
    private func updateTodayStats() {
        let today = Calendar.current.startOfDay(for: Date())
        let todaySessions = sessionsHistory.filter { Calendar.current.startOfDay(for: $0.date) == today }
        todayStats = (
            sessions: todaySessions.count,
            hours: todaySessions.reduce(0) { $0 + $1.duration } / 60,
            exercises: todaySessions.reduce(0) { $0 + $1.exercisesCompleted }
        )
    }
    
    // MARK: - Persistence
    private func saveTasks() {
        if let encoded = try? JSONEncoder().encode(allTasks) {
            UserDefaults.standard.set(encoded, forKey: "studyTasks")
        }
    }
    
    func loadTasks() {
        if let data = UserDefaults.standard.data(forKey: "studyTasks"),
           let decoded = try? JSONDecoder().decode([StudyTask].self, from: data) {
            allTasks = decoded
        }
        loadForest()
    }
    
    private func saveForest() {
        if let encoded = try? JSONEncoder().encode(forestTrees) {
            UserDefaults.standard.set(encoded, forKey: "focusForestTrees")
        }
        if let encoded = try? JSONEncoder().encode(focusSessions) {
            UserDefaults.standard.set(encoded, forKey: "focusSessions")
        }
        if let encoded = try? JSONEncoder().encode(userStats) {
            UserDefaults.standard.set(encoded, forKey: "userStats")
        }
        UserDefaults.standard.set(focusCoins, forKey: "focusCoins")
        UserDefaults.standard.set(selectedTreeType.rawValue, forKey: "selectedTreeType")
        let unlocked = unlockedTreeTypes.map(\.rawValue)
        UserDefaults.standard.set(unlocked, forKey: "unlockedTreeTypes")
    }
    
    private func loadForest() {
        if let data = UserDefaults.standard.data(forKey: "focusForestTrees"),
           let decoded = try? JSONDecoder().decode([FocusTree].self, from: data) {
            forestTrees = decoded
        }
        
        if let data = UserDefaults.standard.data(forKey: "focusSessions"),
           let decoded = try? JSONDecoder().decode([FocusSession].self, from: data) {
            focusSessions = decoded
        }
        
        if let data = UserDefaults.standard.data(forKey: "userStats"),
           let decoded = try? JSONDecoder().decode(UserStats.self, from: data) {
            userStats = decoded
        }
        
        focusCoins = UserDefaults.standard.integer(forKey: "focusCoins")
        if userStats.coins != focusCoins {
            userStats.coins = focusCoins
        }
        currentStreak = userStats.streak
        totalFocusHours = userStats.totalFocusTime / 60
        
        if let rawSelected = UserDefaults.standard.string(forKey: "selectedTreeType"),
           let selected = FocusTreeType(rawValue: rawSelected) {
            selectedTreeType = selected
        }
        
        if let rawUnlocked = UserDefaults.standard.stringArray(forKey: "unlockedTreeTypes") {
            let decoded = rawUnlocked.compactMap(FocusTreeType.init(rawValue:))
            unlockedTreeTypes = Set(decoded).union([.oak])
        }
    }
    
    private func resetTaskForm() {
        newTaskName = ""
        newTaskType = .study
        newTaskDuration = 25
        newBreakDuration = 5
        newTaskDate = Date()
    }
}

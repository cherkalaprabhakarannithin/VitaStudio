import SwiftUI
import Combine
import UserNotifications
import AudioToolbox

@main
struct VitaStudyPremiumApp: App {
    @StateObject private var notificationManager = NotificationManager.shared
    
    var body: some Scene {
        WindowGroup {
            ForestStyleAppView()
                .environmentObject(notificationManager)
                .onAppear {
                    notificationManager.requestNotificationPermission()
                }
        }
    }
}

class NotificationManager: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()
    
    @Published var isNotificationEnabled = false
    
    override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }
    
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async {
                self.isNotificationEnabled = granted
            }
        }
    }
    
    func scheduleBreakReminder(duration: Int) {
        let content = UNMutableNotificationContent()
        content.title = "Break Time Complete"
        content.body = "Time to get back to your study session!"
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(duration), repeats: false)
        let request = UNNotificationRequest(identifier: "breakTimer", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error.localizedDescription)")
            }
        }
    }
    
    func scheduleTaskReminder(taskName: String, atTime: Date) {
        let content = UNMutableNotificationContent()
        content.title = "Task Reminder"
        content.body = "Time to start: \(taskName)"
        content.sound = .default
        
        let dateComponents = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: atTime)
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
        let request = UNNotificationRequest(identifier: "taskReminder_\(UUID())", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling task reminder: \(error.localizedDescription)")
            }
        }
    }
    
    func announceTaskStarted(_ taskName: String) {
        playAlertSound()
        postImmediateNotification(
            title: "Task Started",
            body: "\(taskName) has started. Stay with one clear step."
        )
    }
    
    func announceTaskEnded(_ taskName: String) {
        playAlertSound()
        postImmediateNotification(
            title: "Task Complete",
            body: "\(taskName) ended. Take a breath before the next task."
        )
    }
    
    private func playAlertSound() {
        AudioServicesPlaySystemSound(1005)
    }
    
    private func postImmediateNotification(title: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        
        let request = UNNotificationRequest(
            identifier: "timerAlert_\(UUID().uuidString)",
            content: content,
            trigger: nil
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error posting timer notification: \(error.localizedDescription)")
            }
        }
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, 
                             willPresent notification: UNNotification, 
                             withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound, .badge])
    }
}

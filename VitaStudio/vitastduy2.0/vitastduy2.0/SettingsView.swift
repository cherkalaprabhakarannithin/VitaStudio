import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var notificationManager: NotificationManager
    @AppStorage("vitaAccessibilityLargeText") private var largeText = false
    @AppStorage("vitaAccessibilityHighContrast") private var highContrast = false
    @AppStorage("vitaAccessibilityReduceAnimations") private var reduceAnimations = false
    @AppStorage("vitaAccessibilitySolidGlass") private var solidGlass = false
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Settings")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundColor(VitaColors.dark)
                    
                    Text("VitaStudio controls")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.gray)
                }
                
                settingsSection(title: "Notifications", icon: "bell.badge.fill") {
                    HStack {
                        Label(notificationManager.isNotificationEnabled ? "Notifications enabled" : "Notifications off", systemImage: notificationManager.isNotificationEnabled ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(notificationManager.isNotificationEnabled ? VitaColors.primary : .gray)
                        
                        Spacer()
                        
                        Button {
                            notificationManager.requestNotificationPermission()
                        } label: {
                            Text("Allow")
                                .font(.system(size: 12, weight: .black))
                                .foregroundColor(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .background(LiquidGlass(color: VitaColors.primary))
                                .cornerRadius(10)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    Text("Timer starts and ends use notification banners and a short sound alert.")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.gray)
                }
                
                settingsSection(title: "Accessibility", icon: "accessibility") {
                    Toggle("Larger app text", isOn: $largeText)
                    Toggle("High contrast colors", isOn: $highContrast)
                    Toggle("Reduce animations", isOn: $reduceAnimations)
                    Toggle("Solid backgrounds", isOn: $solidGlass)
                }
            }
            .padding(18)
        }
    }
    
    private func settingsSection<Content: View>(
        title: String,
        icon: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon)
                .font(.system(size: 16, weight: .black, design: .rounded))
                .foregroundColor(VitaColors.dark)
            
            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LiquidGlass(color: Color.white.opacity(0.5)))
        .cornerRadius(16)
    }
}

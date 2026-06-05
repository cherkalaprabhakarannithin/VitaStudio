import SwiftUI

struct HomeView: View {
    @ObservedObject var focusViewModel: FocusSessionViewModel
    @ObservedObject var statsViewModel: StatsViewModel
    @Binding var selectedTab: Int
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 22) {
                VStack(spacing: 12) {
                    PlantProgressRing(plant: nil, progress: 0, isIdle: true)
                        .frame(height: 310)
                    
                    Text("One study step at a time")
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundColor(VitaColors.dark)
                    
                    Text("Choose a body reset, start a short focus block, and let the plant show progress when time feels slippery.")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 18)
                }
                VStack(alignment: .leading, spacing: 10) {
                    Text("Body First Setup")
                        .font(.system(size: 14, weight: .black, design: .rounded))
                        .foregroundColor(VitaColors.dark)
                    
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 132), spacing: 10)], spacing: 10) {
                        ForEach(KinestheticMode.allCases) { mode in
                            KinestheticModeButton(
                                mode: mode,
                                isSelected: focusViewModel.selectedKinestheticMode == mode
                            ) {
                                focusViewModel.setKinestheticMode(mode)
                            }
                        }
                    }
                }

                CoachCueCard(
                    icon: focusViewModel.coachIcon,
                    title: focusViewModel.coachTitle,
                    message: focusViewModel.coachMessage,
                    tint: Color(red: 0.21, green: 0.58, blue: 0.36)
                )
                
                HStack(spacing: 12) {
                    StepperCard(title: "Focus", value: "\(focusViewModel.focusMinutes)m") {
                        Stepper("", value: $focusViewModel.focusMinutes, in: 5...120, step: 5)
                            .labelsHidden()
                    }
                    
                    StepperCard(title: "Setup", value: "\(focusViewModel.setupMinutes)m") {
                        Stepper("", value: $focusViewModel.setupMinutes, in: 0...10, step: 1)
                            .labelsHidden()
                    }
                }
                
                StepperCard(title: "Reset Reminder", value: "Every \(focusViewModel.resetEveryMinutes)m") {
                    Stepper("", value: $focusViewModel.resetEveryMinutes, in: 3...20, step: 1)
                        .labelsHidden()
                }
                
                Button {
                    focusViewModel.start()
                    selectedTab = 1
                } label: {
                    Label("Start Study Focus", systemImage: "figure.mind.and.body")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .foregroundColor(.white)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(red: 0.21, green: 0.58, blue: 0.36),
                                    VitaColors.primary
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .cornerRadius(18)
                }
                
                HStack(spacing: 12) {
                    ForestStatCard(icon: "timer", title: "Minutes", value: "\(statsViewModel.totalFocusMinutes)")
                    ForestStatCard(icon: "tree.fill", title: "Trees", value: "\(statsViewModel.completedSessions)")
                    ForestStatCard(icon: "arrow.counterclockwise.circle.fill", title: "Restarts", value: "\(statsViewModel.failedSessions)")
                }
            }
            .padding(18)
        }
    }
}

struct CoachCueCard: View {
    let icon: String
    let title: String
    let message: String
    let tint: Color
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .black))
                .foregroundColor(.white)
                .frame(width: 42, height: 42)
                .background(LiquidGlass(color: tint))
                .cornerRadius(12)
            
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .foregroundColor(VitaColors.dark)
                
                Text(message)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.gray)
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LiquidGlass(color: Color.white.opacity(0.5)))
        .cornerRadius(16)
        .accessibilityElement(children: .combine)
    }
}

struct KinestheticModeButton: View {
    let mode: KinestheticMode
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 9) {
                Image(systemName: mode.systemImage)
                    .font(.system(size: 16, weight: .black))
                
                Text(mode.rawValue)
                    .font(.system(size: 12, weight: .black))
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)
                
                Spacer(minLength: 0)
            }
            .foregroundColor(isSelected ? .white : VitaColors.dark)
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 46)
            .background(isSelected ? LiquidGlass(color: VitaColors.primary) : LiquidGlass(color: Color.white.opacity(0.46)))
            .cornerRadius(14)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(mode.rawValue)
        .accessibilityValue(isSelected ? "Selected" : "Not selected")
    }
}

struct StepperCard<Control: View>: View {
    let title: String
    let value: String
    @ViewBuilder var control: Control
    
    var body: some View {
        VStack(spacing: 10) {
            Text(title)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.gray)
            
            Text(value)
                .font(.system(size: 22, weight: .black, design: .rounded))
                .foregroundColor(VitaColors.dark)
            
            control
        }
        .frame(maxWidth: .infinity)
        .padding(14)
        .background(LiquidGlass(color: Color.white.opacity(0.5)))
        .cornerRadius(16)
    }
}

struct ForestStatCard: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: 7) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(VitaColors.primary)
            
            Text(value)
                .font(.system(size: 18, weight: .black))
                .foregroundColor(VitaColors.dark)
            
            Text(title)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(LiquidGlass(color: Color.white.opacity(0.42)))
        .cornerRadius(14)
    }
}

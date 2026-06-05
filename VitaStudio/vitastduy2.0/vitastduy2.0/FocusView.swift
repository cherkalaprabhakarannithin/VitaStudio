import SwiftUI

struct FocusView: View {
    @ObservedObject var viewModel: FocusSessionViewModel
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 22) {
                if let plant = viewModel.activePlant {
                    VStack(spacing: 6) {
                        Text(viewModel.phaseTitle)
                            .font(.system(size: 22, weight: .black, design: .rounded))
                            .foregroundColor(VitaColors.dark)
                        
                        Text(viewModel.phaseSubtitle)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }

                    CoachCueCard(
                        icon: viewModel.coachIcon,
                        title: viewModel.coachTitle,
                        message: viewModel.coachMessage,
                        tint: viewModel.currentFatigue >= 55 ? VitaColors.secondary : VitaColors.primary
                    )
                    
                    if viewModel.phase == .kinestheticSetup {
                        KinestheticSetupRing(
                            mode: plant.kinestheticMode,
                            progress: viewModel.setupProgress
                        )
                        .frame(height: 340)
                    } else {
                        PlantProgressRing(plant: plant, progress: viewModel.progress)
                            .frame(height: 340)
                    }
                    
                    Text(viewModel.formattedRemainingTime)
                        .font(.system(size: 52, weight: .black, design: .monospaced))
                        .foregroundColor(VitaColors.dark)
                    
                    if viewModel.phase == .focus {
                        HStack(spacing: 12) {
                            KinestheticMetricCard(
                                icon: "heart.fill",
                                title: "Energy",
                                value: "\(viewModel.energyPercentage)%",
                                color: Color(red: 0.21, green: 0.58, blue: 0.36)
                            )
                            
                            KinestheticMetricCard(
                                icon: "bolt.fill",
                                title: "Fatigue",
                                value: "\(viewModel.fatiguePercentage)%",
                                color: VitaColors.primary
                            )
                            
                            KinestheticMetricCard(
                                icon: "figure.mind.and.body",
                                title: "Resets",
                                value: "\(viewModel.completedResets)",
                                color: VitaColors.secondary
                            )
                        }
                        
                        if let exercise = viewModel.suggestedExercise {
                            Button {
                                viewModel.showResetPrompt = true
                            } label: {
                                Label("Kinesthetic Reset: \(exercise.name)", systemImage: exercise.icon)
                                    .font(.system(size: 13, weight: .black, design: .rounded))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 13)
                                    .foregroundColor(.white)
                                    .background(LiquidGlass(color: VitaColors.secondary))
                                    .cornerRadius(14)
                            }
                            .accessibilityHint("Opens the suggested movement reset.")
                        }
                    }
                    
                    HStack(spacing: 12) {
                        Button {
                            viewModel.isPaused ? viewModel.resume() : viewModel.pause()
                        } label: {
                            Label(viewModel.isPaused ? "Resume" : "Pause", systemImage: viewModel.isPaused ? "play.fill" : "pause.fill")
                                .font(.system(size: 14, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .foregroundColor(.white)
                                .background(LiquidGlass(color: VitaColors.primary))
                                .cornerRadius(14)
                        }
                        
                        Button {
                            viewModel.stop()
                        } label: {
                            Label("Stop", systemImage: "xmark.circle.fill")
                                .font(.system(size: 14, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .foregroundColor(VitaColors.dark)
                                .background(LiquidGlass(color: VitaColors.accent))
                                .cornerRadius(14)
                        }
                    }
                } else {
                    VStack(spacing: 18) {
                        PlantStageView(plant: nil, isIdle: true)
                            .frame(height: 220)
                        
                        Text("No active session")
                            .font(.system(size: 22, weight: .black, design: .rounded))
                            .foregroundColor(VitaColors.dark)
                        
                        Text("Start from Home to begin a kinesthetic focus session.")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 60)
                }
            }
            .padding(18)
        }
    }
}

struct KinestheticMetricCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 7) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .black))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 16, weight: .black, design: .rounded))
                .foregroundColor(VitaColors.dark)
            
            Text(title)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(10)
        .background(LiquidGlass(color: Color.white.opacity(0.42)))
        .cornerRadius(14)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(title)
        .accessibilityValue(value)
    }
}

struct KinestheticResetSheet: View {
    @ObservedObject var viewModel: FocusSessionViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 18) {
            if let exercise = viewModel.suggestedExercise {
                Image(systemName: exercise.icon)
                    .font(.system(size: 52, weight: .black))
                    .foregroundColor(VitaColors.primary)
                    .frame(width: 92, height: 92)
                    .background(LiquidGlass(color: VitaColors.accent.opacity(0.55)))
                    .cornerRadius(22)
                
                VStack(spacing: 6) {
                    Text(exercise.name)
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundColor(VitaColors.dark)
                    
                    Text("\(exercise.duration) sec reset - \(exercise.points) coins")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.gray)
                }
                
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(Array(exercise.instructions.enumerated()), id: \.offset) { index, instruction in
                        HStack(alignment: .top, spacing: 10) {
                            Text("\(index + 1)")
                                .font(.system(size: 12, weight: .black))
                                .foregroundColor(.white)
                                .frame(width: 24, height: 24)
                                .background(VitaColors.primary)
                                .clipShape(Circle())
                            
                            Text(instruction)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(VitaColors.dark)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(LiquidGlass(color: Color.white.opacity(0.55)))
                .cornerRadius(16)
                
                Button {
                    viewModel.completeSuggestedReset()
                    dismiss()
                } label: {
                    Label("Complete Reset", systemImage: "checkmark.circle.fill")
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .foregroundColor(.white)
                        .background(LiquidGlass(color: VitaColors.primary))
                        .cornerRadius(16)
                }
            }
        }
        .padding(22)
        .presentationDetents([.medium, .large])
    }
}

struct KinestheticSetupRing: View {
    let mode: KinestheticMode
    let progress: Double
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.7), lineWidth: 18)
            
            Circle()
                .trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            VitaColors.secondary,
                            VitaColors.primary
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 18, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.35), value: progress)
            
            VStack(spacing: 12) {
                Image(systemName: mode.systemImage)
                    .font(.system(size: 86, weight: .black))
                    .foregroundColor(VitaColors.primary)
                    .symbolEffect(.pulse, value: Int(progress * 100))
                
                Text(mode.rawValue)
                    .font(.system(size: 16, weight: .black, design: .rounded))
                    .foregroundColor(VitaColors.dark)
                
                Text("\(Int(progress * 100))% ready")
                    .font(.system(size: 12, weight: .black))
                    .foregroundColor(VitaColors.primary)
            }
        }
        .padding(24)
        .background(LiquidGlass(color: Color.white.opacity(0.38)))
        .cornerRadius(24)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(mode.rawValue) setup")
        .accessibilityValue("\(Int(progress * 100)) percent ready")
    }
}

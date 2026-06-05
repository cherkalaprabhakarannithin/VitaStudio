import SwiftUI

// MARK: - Sheets
struct CreateTaskSheet: View {
    @ObservedObject var viewModel: VitaStudyViewModel
    @Binding var isPresented: Bool
    
    var body: some View {
        NavigationView {
            Form {
                Section("Task Details") {
                    TextField("Task Name", text: $viewModel.newTaskName)
                    
                    Picker("Task Type", selection: $viewModel.newTaskType) {
                        ForEach(TaskType.allCases, id: \.self) { type in
                            Label(type.rawValue, systemImage: type.icon)
                                .tag(type)
                        }
                    }
                }
                
                Section("Duration") {
                    Stepper("Study Duration: \(viewModel.newTaskDuration) min", value: $viewModel.newTaskDuration, in: 5...120, step: 5)
                    Stepper("Break Duration: \(viewModel.newBreakDuration) min", value: $viewModel.newBreakDuration, in: 1...30, step: 1)
                }
                
                Section("Schedule") {
                    DatePicker("Date & Time", selection: $viewModel.newTaskDate)
                }
            }
            .navigationTitle("Create Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        viewModel.createNewTask()
                        isPresented = false
                    }
                    .disabled(viewModel.newTaskName.isEmpty)
                }
                
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
            }
        }
    }
}

struct AccessibilitySettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("vitaAccessibilityLargeText") private var largeText = false
    @AppStorage("vitaAccessibilityHighContrast") private var highContrast = false
    @AppStorage("vitaAccessibilityReduceAnimations") private var reduceAnimations = false
    @AppStorage("vitaAccessibilitySolidGlass") private var solidGlass = false
    
    var body: some View {
        NavigationView {
            Form {
                Section("Display") {
                    Toggle(isOn: $largeText) {
                        Label("Larger app text", systemImage: "textformat.size")
                    }
                    .accessibilityHint("Uses a larger Dynamic Type size across VitaStudio.")
                    
                    Toggle(isOn: $highContrast) {
                        Label("High contrast colors", systemImage: "circle.lefthalf.filled")
                    }
                    .accessibilityHint("Increases contrast for text, backgrounds, and selected controls.")
                    
                    Toggle(isOn: $solidGlass) {
                        Label("Solid backgrounds", systemImage: "square.fill")
                    }
                    .accessibilityHint("Reduces translucent glass effects inside the app.")
                }
                
                Section("Motion") {
                    Toggle(isOn: $reduceAnimations) {
                        Label("Reduce animations", systemImage: "slowmo")
                    }
                    .accessibilityHint("Turns off nonessential app animations.")
                }
                
                Section("VoiceOver") {
                    HStack(spacing: 12) {
                        Image(systemName: "speaker.wave.2.fill")
                            .foregroundColor(VitaColors.primary)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Screen reader support")
                                .font(.headline)
                            Text("Controls include labels, hints, selected states, and readable progress values.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Screen reader support")
                    .accessibilityValue("Controls include labels, hints, selected states, and readable progress values.")
                }
            }
            .navigationTitle("Accessibility")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct ResetExerciseSheet: View {
    @ObservedObject var viewModel: VitaStudyViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    VitaColors.primary.opacity(0.15),
                                    VitaColors.secondary.opacity(0.15)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    Image(systemName: viewModel.suggestedExercise?.icon ?? "figure.walk")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(VitaColors.primary)
                }
                .frame(height: 120)
                
                VStack(spacing: 8) {
                    Text(viewModel.suggestedExercise?.name ?? "Reset Exercise")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(VitaColors.dark)
                    
                    Text("Time to take a quick break and refresh your mind!")
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                }
                
                if let exercise = viewModel.suggestedExercise {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Instructions:")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(VitaColors.dark)
                        
                        ForEach(exercise.instructions.indices, id: \.self) { index in
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(VitaColors.primary)
                                    .frame(width: 20, height: 20)
                                    .overlay(
                                        Text("\(index + 1)")
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundColor(.white)
                                    )
                                
                                Text(exercise.instructions[index])
                                    .font(.system(size: 12, weight: .regular))
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .padding(12)
                    .background(LiquidGlass(color: Color.white.opacity(0.5)))
                    .cornerRadius(12)
                }
            }
            
            Spacer()
            
            HStack(spacing: 12) {
                Button(action: {
                    viewModel.showResetSuggestion = false
                    dismiss()
                }) {
                    Text("Skip")
                        .font(.system(size: 14, weight: .bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .foregroundColor(VitaColors.dark)
                        .background(LiquidGlass(color: Color.white.opacity(0.6)))
                        .cornerRadius(10)
                }
                
                Button(action: {
                    viewModel.completeExercise()
                    dismiss()
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 14, weight: .bold))
                        Text("Complete")
                            .font(.system(size: 14, weight: .bold))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .foregroundColor(.white)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                VitaColors.primary,
                                VitaColors.secondary
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(10)
                }
            }
        }
        .padding(20)
    }
}

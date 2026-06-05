import Foundation

// MARK: - Exercise Library
func getExercisesLibrary() -> [ResistanceExercise] {
    [
        ResistanceExercise(
            id: 1,
            name: "Neck & Shoulder Release",
            icon: "figure.stand",
            duration: 90,
            points: 28,
            instructions: ["Drop right ear to right shoulder", "Hold 15 seconds", "Return to center", "Repeat on left side"]
        ),
        ResistanceExercise(
            id: 2,
            name: "20-20-20 Eye Rest",
            icon: "eyes",
            duration: 20,
            points: 16,
            instructions: ["Look away from screen", "Find object 20 feet away", "Focus for 20 seconds", "Blink slowly 5 times"]
        ),
        ResistanceExercise(
            id: 3,
            name: "Box Breathing",
            icon: "lungs",
            duration: 60,
            points: 24,
            instructions: ["Inhale for 4 counts", "Hold for 4 counts", "Exhale for 4 counts", "Hold for 4 counts"]
        ),
        ResistanceExercise(
            id: 4,
            name: "Posture Reset",
            icon: "figure.stand",
            duration: 15,
            points: 12,
            instructions: ["Shoulders back and down", "Spine against chair", "Feet flat on floor", "Screen at eye level"]
        ),
        ResistanceExercise(
            id: 5,
            name: "Full Body Stretch",
            icon: "figure.yoga",
            duration: 120,
            points: 32,
            instructions: ["Reach arms overhead", "Lean right 15 seconds", "Lean left 15 seconds", "Touch toes gently"]
        ),
        ResistanceExercise(
            id: 6,
            name: "Hand & Wrist Flex",
            icon: "hand.raised.fill",
            duration: 45,
            points: 20,
            instructions: ["Extend arms forward", "Make tight fists", "Hold 5 seconds", "Spread fingers wide"]
        ),
        ResistanceExercise(
            id: 7,
            name: "Walking Exercise",
            icon: "figure.walk",
            duration: 120,
            points: 30,
            instructions: ["Stand and walk around", "Do 20 high knees", "Swing arms in circles", "Return feeling refreshed"]
        ),
        ResistanceExercise(
            id: 8,
            name: "4-7-8 Breathing",
            icon: "wind",
            duration: 90,
            points: 26,
            instructions: ["Exhale completely", "Inhale for 4 counts", "Hold for 7 counts", "Exhale for 8 counts"]
        )
    ]
}

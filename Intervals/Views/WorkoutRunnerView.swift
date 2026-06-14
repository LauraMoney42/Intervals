import SwiftUI

// MARK: - WorkoutRunnerView

struct WorkoutRunnerView: View {

    @State private var vm: WorkoutRunnerViewModel

    init(workout: IntervalWorkout) {
        _vm = State(initialValue: WorkoutRunnerViewModel(workout: workout))
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            switch vm.state {
            case .idle:
                idleView

            case .running, .paused:
                if let exercise = vm.currentExercise {
                    activeView(exercise: exercise)
                }

            case .finished:
                finishedView
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle(vm.workout.name)
        .preferredColorScheme(.dark)
    }

    // MARK: - Idle (not yet started)

    private var idleView: some View {
        VStack(spacing: 32) {
            Image(systemName: "timer")
                .font(.system(size: 64))
                .foregroundStyle(.white.opacity(0.6))

            VStack(spacing: 8) {
                Text(vm.workout.name)
                    .font(.title.bold())
                    .foregroundStyle(.white)

                Text("\(vm.workout.exercises.count) exercise\(vm.workout.exercises.count == 1 ? "" : "s")")
                    .font(.subheadline)
                    .foregroundStyle(.gray)
            }

            // Exercise list preview
            VStack(alignment: .leading, spacing: 10) {
                ForEach(Array(vm.workout.exercises.enumerated()), id: \.element.id) { index, ex in
                    HStack(spacing: 12) {
                        Text("\(index + 1)")
                            .font(.caption.bold())
                            .foregroundStyle(.black)
                            .frame(width: 22, height: 22)
                            .background(Color.white.opacity(0.7))
                            .clipShape(Circle())

                        VStack(alignment: .leading, spacing: 2) {
                            Text(ex.name)
                                .font(.subheadline.bold())
                                .foregroundStyle(.white)
                            if !ex.description.isEmpty {
                                Text(ex.description)
                                    .font(.caption)
                                    .foregroundStyle(.gray)
                            }
                        }

                        Spacer()

                        Text(durationLabel(ex.duration))
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.gray)
                    }
                }
            }
            .padding()
            .background(Color.white.opacity(0.06))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .padding(.horizontal)

            startButton
        }
        .padding()
    }

    // MARK: - Active (running / paused)

    private func activeView(exercise: Exercise) -> some View {
        VStack(spacing: 28) {

            // Progress label
            Text(vm.exerciseCountLabel)
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(.gray)

            // Exercise name
            Text(exercise.name)
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            // Description
            if !exercise.description.isEmpty {
                Text(exercise.description)
                    .font(.body)
                    .foregroundStyle(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            // Countdown ring + time
            ZStack {
                // Track
                Circle()
                    .stroke(Color.white.opacity(0.12), lineWidth: 14)

                // Progress arc
                Circle()
                    .trim(from: 0, to: CGFloat(1.0 - vm.exerciseProgress))
                    .stroke(
                        vm.isPaused ? Color.orange : Color.green,
                        style: StrokeStyle(lineWidth: 14, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1.0), value: vm.exerciseProgress)

                // Time label
                VStack(spacing: 4) {
                    Text(timeString(vm.timeRemaining))
                        .font(.system(size: 52, weight: .bold, design: .monospaced))
                        .foregroundStyle(.white)
                        .contentTransition(.numericText(countsDown: true))
                        .animation(.easeInOut, value: vm.timeRemaining)

                    Text(vm.isPaused ? "paused" : "remaining")
                        .font(.caption)
                        .foregroundStyle(.gray)
                }
            }
            .frame(width: 230, height: 230)

            // Controls
            HStack(spacing: 20) {
                // Stop
                Button(action: vm.stop) {
                    Image(systemName: "stop.fill")
                        .font(.title2)
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                        .background(Color.red.opacity(0.8))
                        .clipShape(Circle())
                }

                // Pause / Resume
                if vm.isRunning {
                    Button(action: vm.pause) {
                        Label("Pause", systemImage: "pause.fill")
                            .font(.title3.bold())
                            .foregroundStyle(.black)
                            .padding(.horizontal, 36)
                            .padding(.vertical, 16)
                            .background(Color.orange)
                            .clipShape(Capsule())
                    }
                } else {
                    Button(action: vm.resume) {
                        Label("Resume", systemImage: "play.fill")
                            .font(.title3.bold())
                            .foregroundStyle(.black)
                            .padding(.horizontal, 36)
                            .padding(.vertical, 16)
                            .background(Color.green)
                            .clipShape(Capsule())
                    }
                }
            }

            // Upcoming exercise hint
            if currentExerciseIndex + 1 < vm.workout.exercises.count {
                let next = vm.workout.exercises[vm.currentExerciseIndex + 1]
                HStack(spacing: 6) {
                    Image(systemName: "arrow.right.circle")
                        .font(.caption)
                    Text("Next: \(next.name)")
                        .font(.caption)
                }
                .foregroundStyle(.gray)
            }
        }
        .padding()
    }

    // MARK: - Finished

    private var finishedView: some View {
        VStack(spacing: 28) {
            Text("🎉")
                .font(.system(size: 80))

            Text("Done!")
                .font(.system(size: 52, weight: .bold))
                .foregroundStyle(.white)

            Text("Great work!")
                .font(.title3)
                .foregroundStyle(.gray)

            Button(action: vm.stop) {
                Text("Back to Workout")
                    .font(.headline)
                    .foregroundStyle(.black)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 16)
                    .background(Color.green)
                    .clipShape(Capsule())
            }
        }
    }

    // MARK: - Start button

    private var startButton: some View {
        Button(action: vm.start) {
            Label("Start Workout", systemImage: "play.fill")
                .font(.title3.bold())
                .foregroundStyle(.black)
                .padding(.horizontal, 40)
                .padding(.vertical, 18)
                .background(Color.green)
                .clipShape(Capsule())
        }
    }

    // MARK: - Helpers

    /// Index accessor to avoid repeated guard in view body
    private var currentExerciseIndex: Int { vm.currentExerciseIndex }

    private func timeString(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return m > 0
            ? String(format: "%d:%02d", m, s)
            : String(format: "0:%02d", s)
    }

    private func durationLabel(_ seconds: Int) -> String {
        seconds >= 60
            ? String(format: "%d:%02d", seconds / 60, seconds % 60)
            : "\(seconds)s"
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        WorkoutRunnerView(workout: IntervalWorkout(
            name: "Morning Flow",
            exercises: [
                Exercise(name: "Jumping Jacks", description: "Full body warm-up", duration: 30),
                Exercise(name: "Push-Ups", description: "Keep your core tight", duration: 20),
                Exercise(name: "Plank", description: "Hold steady, breathe", duration: 45),
                Exercise(name: "Lunges", description: "Alternate legs", duration: 30)
            ]
        ))
    }
}

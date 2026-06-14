import SwiftUI

// MARK: - Home Screen

struct ContentView: View {
    // Load persisted workout (or blank) on launch
    @State private var workout = IntervalWorkout.load()
    @State private var showingAddExercise = false
    @State private var showingRunner = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if workout.exercises.isEmpty {
                    emptyStateView
                } else {
                    exerciseList
                }
                startButton
            }
            .navigationTitle("Intervals")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddExercise = true
                    } label: {
                        Image(systemName: "plus")
                            .fontWeight(.semibold)
                    }
                }
                if !workout.exercises.isEmpty {
                    ToolbarItem(placement: .topBarLeading) {
                        EditButton()
                    }
                }
            }
            .sheet(isPresented: $showingAddExercise) {
                AddExerciseView { exercise in
                    workout.addExercise(exercise)
                }
            }
            // Full-screen runner — dismissible via Close button
            .fullScreenCover(isPresented: $showingRunner) {
                NavigationStack {
                    WorkoutRunnerView(workout: workout)
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Close") { showingRunner = false }
                            }
                        }
                }
            }
        }
    }

    // MARK: - Exercise List

    private var exerciseList: some View {
        List {
            ForEach(workout.exercises) { exercise in
                ExerciseRow(exercise: exercise)
            }
            .onDelete(perform: workout.removeExercise)
            .onMove(perform: workout.moveExercise)
        }
        .listStyle(.plain)
    }

    // MARK: - Empty State

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "figure.strengthtraining.traditional")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            Text("No Exercises Yet")
                .font(.title3)
                .fontWeight(.semibold)
            Text("Tap + to add your first exercise.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Start Button

    private var startButton: some View {
        Button {
            showingRunner = true
        } label: {
            Label("Start Workout", systemImage: "play.fill")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(workout.exercises.isEmpty ? Color(.systemGray4) : Color.accentColor)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .disabled(workout.exercises.isEmpty)
        .padding()
    }
}

// MARK: - Exercise Row

struct ExerciseRow: View {
    let exercise: Exercise

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(exercise.name)
                    .font(.headline)
                Spacer()
                Text(durationLabel(exercise.duration))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            if !exercise.description.isEmpty {
                Text(exercise.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 4)
    }

    private func durationLabel(_ seconds: Int) -> String {
        seconds >= 60
            ? String(format: "%d:%02d", seconds / 60, seconds % 60)
            : "\(seconds)s"
    }
}

// MARK: - Add Exercise Sheet

struct AddExerciseView: View {
    @Environment(\.dismiss) private var dismiss
    let onAdd: (Exercise) -> Void

    @State private var name = ""
    @State private var description = ""
    @State private var duration: Double = 30  // slider uses Double; saved as Int

    var trimmedName: String { name.trimmingCharacters(in: .whitespaces) }

    var body: some View {
        NavigationStack {
            Form {
                Section("Exercise") {
                    TextField("Name (e.g. Push-ups)", text: $name)
                    TextField("Description (optional)", text: $description, axis: .vertical)
                        .lineLimit(3, reservesSpace: true)
                }

                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Duration")
                            Spacer()
                            Text("\(Int(duration))s")
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                        }
                        Slider(value: $duration, in: 5...300, step: 5)
                    }
                } header: {
                    Text("Timing")
                }
            }
            .navigationTitle("Add Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        onAdd(Exercise(
                            name: trimmedName,
                            description: description.trimmingCharacters(in: .whitespaces),
                            duration: Int(duration)
                        ))
                        dismiss()
                    }
                    .disabled(trimmedName.isEmpty)
                }
            }
        }
    }
}

#Preview {
    ContentView()
}

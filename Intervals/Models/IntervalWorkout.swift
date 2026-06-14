// Intervals — IntervalWorkout.swift
// @Observable class holding an ordered list of exercises.
// Persists to Documents/interval_workout.json via JSON automatically on every mutation.

import Foundation
import Observation

@Observable
final class IntervalWorkout: Identifiable, Codable {

    var id: UUID
    var name: String
    var exercises: [Exercise]

    // MARK: - Init

    init(id: UUID = UUID(), name: String = "My Workout", exercises: [Exercise] = []) {
        self.id = id
        self.name = name
        self.exercises = exercises
    }

    // MARK: - Codable (manual — required because @Observable macros interfere with synthesis)

    enum CodingKeys: String, CodingKey {
        case id, name, exercises
    }

    required init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id        = try c.decode(UUID.self,       forKey: .id)
        name      = try c.decode(String.self,     forKey: .name)
        exercises = try c.decode([Exercise].self, forKey: .exercises)
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id,        forKey: .id)
        try c.encode(name,      forKey: .name)
        try c.encode(exercises, forKey: .exercises)
    }

    // MARK: - Mutation helpers (each saves automatically)

    func addExercise(_ exercise: Exercise) {
        exercises.append(exercise)
        save()
    }

    func removeExercise(at offsets: IndexSet) {
        exercises.remove(atOffsets: offsets)
        save()
    }

    func moveExercise(from source: IndexSet, to destination: Int) {
        exercises.move(fromOffsets: source, toOffset: destination)
        save()
    }

    func updateExercise(_ updated: Exercise) {
        guard let idx = exercises.firstIndex(where: { $0.id == updated.id }) else { return }
        exercises[idx] = updated
        save()
    }

    // MARK: - JSON Persistence

    private static var saveURL: URL {
        FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("interval_workout.json")
    }

    /// Persist current state to Documents directory.
    func save() {
        guard let data = try? JSONEncoder().encode(self) else { return }
        try? data.write(to: Self.saveURL, options: .atomic)
    }

    /// Load from disk, or return a blank workout if none exists.
    static func load() -> IntervalWorkout {
        guard
            let data    = try? Data(contentsOf: saveURL),
            let workout = try? JSONDecoder().decode(IntervalWorkout.self, from: data)
        else {
            return IntervalWorkout()
        }
        return workout
    }
}

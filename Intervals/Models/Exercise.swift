// Intervals — Exercise.swift
// A single interval: name, description, and duration in whole seconds.
// Duration is Int (not TimeInterval) — WorkoutRunnerViewModel.timeRemaining is Int.

import Foundation

struct Exercise: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var description: String
    var duration: Int       // seconds — matches WorkoutRunnerViewModel.timeRemaining: Int

    init(id: UUID = UUID(),
         name: String,
         description: String = "",
         duration: Int = 30) {
        self.id = id
        self.name = name
        self.description = description
        self.duration = duration
    }
}

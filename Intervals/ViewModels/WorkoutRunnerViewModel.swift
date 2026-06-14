import Foundation
import AVFoundation
import AudioToolbox

// MARK: - Runner State

enum RunnerState {
    case idle       // not yet started
    case running    // countdown active
    case paused     // user paused mid-exercise
    case finished   // all exercises complete
}

// MARK: - WorkoutRunnerViewModel

@Observable
final class WorkoutRunnerViewModel {

    // MARK: Public state (read-only from views)

    private(set) var state: RunnerState = .idle
    private(set) var currentExerciseIndex: Int = 0
    private(set) var timeRemaining: Int = 0

    // MARK: Computed

    var currentExercise: Exercise? {
        guard currentExerciseIndex < workout.exercises.count else { return nil }
        return workout.exercises[currentExerciseIndex]
    }

    /// 0.0 → 1.0 progress through current exercise's duration
    var exerciseProgress: Double {
        guard let ex = currentExercise, ex.duration > 0 else { return 0 }
        return Double(ex.duration - timeRemaining) / Double(ex.duration)
    }

    /// "2 of 5"
    var exerciseCountLabel: String {
        "\(currentExerciseIndex + 1) of \(workout.exercises.count)"
    }

    var isRunning: Bool { state == .running }
    var isPaused: Bool  { state == .paused  }
    var isFinished: Bool { state == .finished }
    var isIdle: Bool    { state == .idle    }

    // MARK: Private

    let workout: IntervalWorkout
    private var countdownTimer: Timer?
    private let synthesizer = AVSpeechSynthesizer()

    // MARK: Init

    init(workout: IntervalWorkout) {
        self.workout = workout
    }

    // MARK: - Controls

    func start() {
        guard !workout.exercises.isEmpty else { return }
        currentExerciseIndex = 0
        state = .running
        beginCurrentExercise()
    }

    func pause() {
        guard state == .running else { return }
        state = .paused
        countdownTimer?.invalidate()
        synthesizer.pauseSpeaking(at: .word)
    }

    func resume() {
        guard state == .paused else { return }
        state = .running
        synthesizer.continueSpeaking()
        startCountdown()
    }

    func stop() {
        countdownTimer?.invalidate()
        countdownTimer = nil
        synthesizer.stopSpeaking(at: .immediate)
        currentExerciseIndex = 0
        timeRemaining = 0
        state = .idle
    }

    // MARK: - Private Engine

    /// Called at the start of each exercise interval.
    private func beginCurrentExercise() {
        guard let exercise = currentExercise else {
            finish()
            return
        }

        timeRemaining = exercise.duration

        // 1. Play system tone (marks interval start)
        // Sound 1057 = pleasant bell chime, non-intrusive
        AudioServicesPlaySystemSound(1057)

        // 2. TTS: "[Exercise Name]. [Description]"
        let speechText = exercise.description.isEmpty
            ? exercise.name
            : "\(exercise.name). \(exercise.description)"
        speak(speechText)

        // 3. Begin countdown (runs alongside speech)
        startCountdown()
    }

    private func startCountdown() {
        countdownTimer?.invalidate()
        countdownTimer = Timer.scheduledTimer(
            withTimeInterval: 1.0,
            repeats: true
        ) { [weak self] _ in
            self?.tick()
        }
        // Ensure timer fires while scrolling / in RunLoop.common
        RunLoop.main.add(countdownTimer!, forMode: .common)
    }

    private func tick() {
        guard state == .running else { return }

        if timeRemaining > 0 {
            timeRemaining -= 1
        }

        if timeRemaining == 0 {
            countdownTimer?.invalidate()
            advanceToNextExercise()
        }
    }

    private func advanceToNextExercise() {
        currentExerciseIndex += 1

        if currentExerciseIndex < workout.exercises.count {
            // Brief pause before announcing the next exercise
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
                self?.beginCurrentExercise()
            }
        } else {
            finish()
        }
    }

    private func finish() {
        countdownTimer?.invalidate()
        state = .finished

        // Final chime + TTS "Done!"
        AudioServicesPlaySystemSound(1057)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.speak("Done!")
        }
    }

    // MARK: - TTS Helper

    private func speak(_ text: String) {
        synthesizer.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = bestVoice()
        utterance.rate = 0.50           // slightly slower than default for clarity
        utterance.pitchMultiplier = 1.05 // subtle warmth
        utterance.volume = 1.0
        synthesizer.speak(utterance)
    }

    /// Picks the highest-quality on-device voice for the current locale.
    /// Prefers premium (neural) → enhanced → system default.
    private func bestVoice() -> AVSpeechSynthesisVoice? {
        let langCode = Locale.current.language.languageCode?.identifier ?? "en"
        let voices = AVSpeechSynthesisVoice.speechVoices()
            .filter { $0.language.hasPrefix(langCode) }
        return voices.first(where: { $0.quality == .premium })
            ?? voices.first(where: { $0.quality == .enhanced })
            ?? AVSpeechSynthesisVoice(language: langCode)
    }
}

import XCTest
@testable import Training

@MainActor
final class WorkoutEngineTests: XCTestCase {
    private let catalog = TestSupport.catalog
    private let t0 = Date(timeIntervalSince1970: 1_000_000)

    /// Treino B do exemplo: 2 voltas, 45 s entre voltas; marcha 40 s, elevação 8 rep.
    private let workoutB = TrainingPlan.Workout(name: "Treino B", rounds: 2, restBetweenRoundsSeconds: 45, exercises: [
        .init(code: "marcha_no_lugar", sets: nil, repetitions: nil, durationSeconds: 40, restSeconds: nil),
        .init(code: "elevacao_bracos", sets: nil, repetitions: 8, durationSeconds: nil, restSeconds: nil),
    ])

    /// Treino A: rotação 2 × 30 s (20 s de descanso), elevação 2 × 8 (30 s).
    private let workoutA = TrainingPlan.Workout(name: "Treino A", rounds: nil, restBetweenRoundsSeconds: nil, exercises: [
        .init(code: "rotacao_ombros", sets: 2, repetitions: nil, durationSeconds: 30, restSeconds: 20),
        .init(code: "elevacao_bracos", sets: 2, repetitions: 8, durationSeconds: nil, restSeconds: 30),
    ])

    func testStepsForSetsAndRests() {
        let steps = WorkoutSteps.build(workoutA, catalog: catalog)
        // rotação, descanso, rotação, descanso, elevação, descanso, elevação
        XCTAssertEqual(steps.map(\.duration), [30, 20, 30, 20, nil, 30, nil])
        XCTAssertEqual(steps.last?.exercise?.set, 2)
    }

    func testStepsForRounds() {
        let steps = WorkoutSteps.build(workoutB, catalog: catalog)
        // marcha, elevação, descanso entre voltas, marcha, elevação
        XCTAssertEqual(steps.count, 5)
        guard case .rest(let rest) = steps[2].kind else { return XCTFail("Deveria descansar entre voltas") }
        XCTAssertEqual(rest.seconds, 45)
        XCTAssertTrue(rest.betweenRounds)
        XCTAssertEqual(steps[3].exercise?.round, 2)
    }

    func testTimerAdvancesAndCuesFinalSeconds() {
        let engine = WorkoutEngine(steps: WorkoutSteps.build(workoutB, catalog: catalog))
        var cues: [WorkoutEngine.Cue] = []
        engine.onCue = { cues.append($0) }
        XCTAssertEqual(engine.phase, .ready)
        engine.start(now: t0)
        for tenth in 1...400 {
            engine.tick(now: t0.addingTimeInterval(Double(tenth) / 10))
        }
        XCTAssertEqual(engine.index, 1, "Depois de 40 s vai para a elevação")
        XCTAssertFalse(engine.isTimed)
        XCTAssertEqual(cues.filter { $0 == .tick }.count, 3)
        XCTAssertEqual(cues.filter { $0 == .stepChanged }.count, 2)
    }

    func testPauseKeepsRemainingTime() {
        let engine = WorkoutEngine(steps: WorkoutSteps.build(workoutB, catalog: catalog))
        engine.start(now: t0)
        engine.tick(now: t0.addingTimeInterval(10))
        engine.pause(now: t0.addingTimeInterval(10))
        engine.tick(now: t0.addingTimeInterval(100))
        XCTAssertEqual(engine.remaining, 30, accuracy: 0.01)
        engine.resume(now: t0.addingTimeInterval(100))
        engine.tick(now: t0.addingTimeInterval(105))
        XCTAssertEqual(engine.remaining, 25, accuracy: 0.01)
        engine.restartStep(now: t0.addingTimeInterval(105))
        XCTAssertEqual(engine.remaining, 40, accuracy: 0.01)
    }

    func testAdvancingThroughEveryStepFinishes() {
        let engine = WorkoutEngine(steps: WorkoutSteps.build(workoutA, catalog: catalog))
        var finished = false
        engine.onCue = { if $0 == .finished { finished = true } }
        engine.start(now: t0)
        for _ in engine.steps { engine.advance(now: t0) }
        XCTAssertEqual(engine.phase, .finished)
        XCTAssertTrue(finished)
        XCTAssertEqual(engine.progress, 1)
    }
}

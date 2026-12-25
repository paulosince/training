import Foundation
@testable import Training

enum TestSupport {
    static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()

    static let catalog = ExerciseCatalog(format: 1, exercises: [
        .init(code: "elevacao_bracos", name: "Elevação dos braços", kind: .repetitions, demonstration: "elevacao_bracos.riv"),
        .init(code: "rotacao_ombros", name: "Rotação dos ombros", kind: .time, demonstration: "rotacao_ombros.riv"),
        .init(code: "marcha_no_lugar", name: "Marcha no lugar", kind: .time, demonstration: "marcha_no_lugar.riv"),
    ])

    static func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 9) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
    }

    static func plan(_ sizes: [Int]) -> TrainingPlan {
        let workout = TrainingPlan.Workout(name: nil, rounds: nil, restBetweenRoundsSeconds: nil, exercises: [
            .init(code: "marcha_no_lugar", sets: nil, repetitions: nil, durationSeconds: 30, restSeconds: nil),
        ])
        return TrainingPlan(format: 1, name: "Teste", phases: sizes.enumerated().map {
            TrainingPlan.Phase(name: "Fase \($0.offset + 1)", workouts: Array(repeating: workout, count: $0.element))
        })
    }

    /// Dados com um plano começando em `start` e descanso aos domingos e quartas.
    static func data(plan: TrainingPlan, start: Day) -> StoredData {
        var data = StoredData()
        data.versions = [PlanVersion(id: UUID(), uploadedAt: start.date(in: calendar), startDay: start, plan: plan, fileName: nil)]
        data.restDaysChanges = [RestDaysChange(from: Day(year: 2000, month: 1, day: 1), weekdays: [1, 4])]
        return data
    }

    static func complete(_ data: inout StoredData, at date: Date) {
        let version = data.versions.last!
        let index = data.completions.filter { $0.versionID == version.id }.count
        let ref = version.queue[index]
        data.completions.append(Completion(id: UUID(), date: date, day: Day(date, calendar: calendar),
                                           versionID: version.id, phaseIndex: ref.phaseIndex,
                                           phaseName: ref.phaseName, position: ref.position,
                                           workoutName: ref.workoutName))
    }
}

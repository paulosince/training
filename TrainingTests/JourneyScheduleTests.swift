import XCTest
@testable import Training

final class JourneyScheduleTests: XCTestCase {
    private var calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()

    /// Domingo e quarta.
    private let rest: Set<Int> = [1, 4]

    private func plan(_ sizes: [Int]) -> TrainingPlan {
        let workout = TrainingPlan.Workout(name: nil, rounds: nil, restBetweenRoundsSeconds: nil, exercises: [])
        return TrainingPlan(format: 1, name: "Teste", phases: sizes.enumerated().map {
            TrainingPlan.Phase(name: "Fase \($0.offset + 1)", workouts: Array(repeating: workout, count: $0.element))
        })
    }

    private func workouts(_ schedule: JourneySchedule) -> [(Day, ScheduledWorkout)] {
        schedule.statuses.compactMap { day, status in
            if case .workout(let workout) = status { return (day, workout) }
            return nil
        }.sorted { $0.0 < $1.0 }
    }

    func testRestDaysNeverGetWorkouts() {
        let start = Day(year: 2026, month: 12, day: 1)
        let schedule = JourneySchedule(plan: plan([10, 10]), start: start, today: start, completed: [],
                                       restWeekdays: rest, through: Day(year: 2027, month: 2, day: 28),
                                       calendar: calendar)
        for (day, _) in workouts(schedule) {
            XCTAssertFalse(rest.contains(day.weekday(in: calendar)))
        }
        XCTAssertEqual(workouts(schedule).count, 20)
    }

    func testPhasesFollowInOrderAcrossMonths() {
        let start = Day(year: 2026, month: 12, day: 20)
        let schedule = JourneySchedule(plan: plan([8, 8]), start: start, today: start, completed: [],
                                       restWeekdays: rest, through: Day(year: 2027, month: 3, day: 1),
                                       calendar: calendar)
        let list = workouts(schedule)
        XCTAssertEqual(list.map(\.1.phaseIndex), Array(repeating: 0, count: 8) + Array(repeating: 1, count: 8))
        XCTAssertEqual(list.map(\.1.positionInPhase), Array(1...8) + Array(1...8))
        // A primeira fase atravessa a virada do ano.
        let firstPhaseMonths = Set(list.filter { $0.1.phaseIndex == 0 }.map { Month($0.0) })
        XCTAssertGreaterThan(firstPhaseMonths.count, 1)
    }

    func testMissedDayPushesThePlan() {
        // 2026-12-01 é terça. Terça feita, quinta perdida (quarta é descanso).
        let tuesday = Day(year: 2026, month: 12, day: 1)
        let thursday = Day(year: 2026, month: 12, day: 3)
        let friday = Day(year: 2026, month: 12, day: 4)
        let schedule = JourneySchedule(plan: plan([3]), start: tuesday, today: friday, completed: [tuesday],
                                       restWeekdays: rest, through: Day(year: 2026, month: 12, day: 31),
                                       calendar: calendar)
        XCTAssertEqual(schedule.statuses[thursday], .missed)
        guard case .workout(let fridayWorkout) = schedule.statuses[friday] else {
            return XCTFail("Sexta deveria ter treino")
        }
        XCTAssertEqual(fridayWorkout.positionInPhase, 2)
        XCTAssertFalse(fridayWorkout.isDone)
        XCTAssertEqual(schedule.streak, 0)
    }

    func testStreakSkipsRestDaysAndPendingToday() {
        // Seg 30/11, ter 1/12 feitas; qua 2 descanso; qui 3 é hoje, ainda sem treino.
        let monday = Day(year: 2026, month: 11, day: 30)
        let tuesday = Day(year: 2026, month: 12, day: 1)
        let thursday = Day(year: 2026, month: 12, day: 3)
        let streak = JourneySchedule.streak(start: monday, today: thursday, completed: [monday, tuesday],
                                            restWeekdays: rest, calendar: calendar)
        XCTAssertEqual(streak, 2)
    }

    func testDecodesTheIllustrativeExampleFromTrainingFormat() throws {
        let json = """
        {
          "formato": 1,
          "nome": "Plano de exemplo",
          "fases": [
            {
              "nome": "Fase de exemplo",
              "treinos": [
                {
                  "nome": "Treino A",
                  "exercicios": [
                    { "codigo": "rotacao_ombros", "series": 2, "duracao_s": 30, "descanso_s": 20 },
                    { "codigo": "elevacao_bracos", "series": 2, "repeticoes": 8, "descanso_s": 30 }
                  ]
                },
                {
                  "nome": "Treino B",
                  "voltas": 2,
                  "descanso_entre_voltas_s": 45,
                  "exercicios": [
                    { "codigo": "marcha_no_lugar", "duracao_s": 40 },
                    { "codigo": "elevacao_bracos", "repeticoes": 8 }
                  ]
                }
              ]
            }
          ]
        }
        """
        let plan = try TrainingPlan.decode(from: Data(json.utf8))
        XCTAssertEqual(plan.phases.count, 1)
        XCTAssertEqual(plan.phases[0].workouts.map(\.name), ["Treino A", "Treino B"])
        XCTAssertEqual(plan.phases[0].workouts[1].rounds, 2)
        XCTAssertEqual(plan.phases[0].workouts[0].exercises[0].durationSeconds, 30)
    }

    @MainActor
    func testSampleJourneyCoversTwelveMonths() {
        let state = AppState(isShowingSplash: false, calendar: calendar)
        XCTAssertEqual(state.journeyMonths.count, 12)
        XCTAssertEqual(state.journeyMonths.first, Month(state.today))
        XCTAssertGreaterThan(state.journeySchedule.streak, 0)
    }
}

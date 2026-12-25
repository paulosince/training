import XCTest
@testable import Training

/// Regras da Jornada. Dezembro de 2026: dia 1 é terça; descanso domingo e quarta.
final class ProgressTests: XCTestCase {
    private let calendar = TestSupport.calendar
    private let end = Day(year: 2027, month: 6, day: 30)

    private func workouts(_ progress: JourneyProgress) -> [(Day, ScheduledWorkout)] {
        progress.statuses.compactMap { day, status in
            if case .workout(let workout) = status { return (day, workout) }
            return nil
        }.sorted { $0.0 < $1.0 }
    }

    func testRestDaysNeverGetWorkoutsAndPhasesFollowInOrder() {
        let start = Day(year: 2026, month: 12, day: 24)
        let data = TestSupport.data(plan: TestSupport.plan([8, 8]), start: start)
        let progress = JourneyProgress(data: data, today: start, through: end, calendar: calendar)
        let list = workouts(progress)
        XCTAssertEqual(list.count, 16)
        for (day, _) in list { XCTAssertFalse([1, 4].contains(day.weekday(in: calendar))) }
        XCTAssertEqual(list.map(\.1.phaseIndex), Array(repeating: 0, count: 8) + Array(repeating: 1, count: 8))
        // A primeira fase atravessa a virada do ano.
        XCTAssertGreaterThan(Set(list.filter { $0.1.phaseIndex == 0 }.map { Month($0.0) }).count, 1)
    }

    func testStreakCountsWorkoutsAndSkipsRestDays() {
        let start = Day(year: 2026, month: 11, day: 30) // segunda
        var data = TestSupport.data(plan: TestSupport.plan([20]), start: start)
        TestSupport.complete(&data, at: TestSupport.date(2026, 11, 30))
        TestSupport.complete(&data, at: TestSupport.date(2026, 12, 1))
        // Quarta (2) é descanso; quinta (3) é hoje, ainda sem treino.
        let progress = JourneyProgress(data: data, today: Day(year: 2026, month: 12, day: 3), through: end, calendar: calendar)
        XCTAssertEqual(progress.streak, 2)
        XCTAssertEqual(progress.nextWorkout?.position, 3)
        XCTAssertEqual(progress.freezesLeftThisWeek, 3)
    }

    func testMissedDayUsesAFreezeAndPushesThePlan() {
        let start = Day(year: 2026, month: 12, day: 1) // terça
        var data = TestSupport.data(plan: TestSupport.plan([20]), start: start)
        TestSupport.complete(&data, at: TestSupport.date(2026, 12, 1))
        // Quinta (3) perdida. Hoje é sexta (4).
        let progress = JourneyProgress(data: data, today: Day(year: 2026, month: 12, day: 4), through: end, calendar: calendar)
        XCTAssertEqual(progress.statuses[Day(year: 2026, month: 12, day: 3)], .frozen)
        XCTAssertEqual(progress.streak, 1)
        XCTAssertEqual(progress.freezesLeftThisWeek, 2)
        guard case .workout(let friday) = progress.statuses[Day(year: 2026, month: 12, day: 4)] else {
            return XCTFail("Sexta deveria ter o próximo treino")
        }
        XCTAssertEqual(friday.positionInPhase, 2)
        XCTAssertFalse(friday.isDone)
    }

    func testFourthMissInAWeekBreaksTheStreakAndOpensRecovery() {
        // Semana de 6 a 12 de dezembro: seg 7, ter 8, qui 10, sex 11, sáb 12 são dias de treino.
        let start = Day(year: 2026, month: 12, day: 1)
        var data = TestSupport.data(plan: TestSupport.plan([40]), start: start)
        for day in [1, 2, 3, 4, 5] where ![2].contains(day) { // ter, qui, sex, sáb (qua é descanso)
            TestSupport.complete(&data, at: TestSupport.date(2026, 12, day))
        }
        // Perdeu 7, 8, 10 (congelados) e 11 (quebra).
        let progress = JourneyProgress(data: data, today: Day(year: 2026, month: 12, day: 12), through: end, calendar: calendar)
        XCTAssertEqual(progress.statuses[Day(year: 2026, month: 12, day: 11)], .missed)
        XCTAssertEqual(progress.streak, 0)
        XCTAssertEqual(progress.freezesLeftThisWeek, 0)
        XCTAssertEqual(progress.recovery, RecoveryWindow(lostStreak: 4, deadline: Day(year: 2026, month: 12, day: 18)))
    }

    func testTwoWorkoutsFourHoursApartRecoverTheStreak() {
        let start = Day(year: 2026, month: 12, day: 1)
        var data = TestSupport.data(plan: TestSupport.plan([40]), start: start)
        for day in [1, 3, 4, 5] { TestSupport.complete(&data, at: TestSupport.date(2026, 12, day)) }
        // Perde 7, 8, 10, 11. No sábado 12, dois treinos: 8h e 12h.
        TestSupport.complete(&data, at: TestSupport.date(2026, 12, 12, 8))
        TestSupport.complete(&data, at: TestSupport.date(2026, 12, 12, 12))
        let progress = JourneyProgress(data: data, today: Day(year: 2026, month: 12, day: 12), through: end, calendar: calendar)
        XCTAssertNil(progress.recovery)
        XCTAssertEqual(progress.streak, 4 + 2)
        guard case .workout(let saturday) = progress.statuses[Day(year: 2026, month: 12, day: 12)] else {
            return XCTFail("Sábado deveria ter treino feito")
        }
        XCTAssertEqual(saturday.count, 2)
    }

    func testTwoWorkoutsLessThanFourHoursApartDoNotRecover() {
        let start = Day(year: 2026, month: 12, day: 1)
        var data = TestSupport.data(plan: TestSupport.plan([40]), start: start)
        for day in [1, 3, 4, 5] { TestSupport.complete(&data, at: TestSupport.date(2026, 12, day)) }
        TestSupport.complete(&data, at: TestSupport.date(2026, 12, 12, 8))
        TestSupport.complete(&data, at: TestSupport.date(2026, 12, 12, 11))
        let progress = JourneyProgress(data: data, today: Day(year: 2026, month: 12, day: 12), through: end, calendar: calendar)
        XCTAssertNotNil(progress.recovery)
        XCTAssertEqual(progress.streak, 2)
    }

    func testRecoveryExpiresAfterOneWeek() {
        let start = Day(year: 2026, month: 12, day: 1)
        var data = TestSupport.data(plan: TestSupport.plan([40]), start: start)
        for day in [1, 3, 4, 5] { TestSupport.complete(&data, at: TestSupport.date(2026, 12, day)) }
        // Quebra em 11; prazo até 18. Volta a treinar em 14..18 (um por dia), dois treinos em 19.
        for day in [14, 15, 17, 18] { TestSupport.complete(&data, at: TestSupport.date(2026, 12, day)) }
        TestSupport.complete(&data, at: TestSupport.date(2026, 12, 19, 8))
        TestSupport.complete(&data, at: TestSupport.date(2026, 12, 19, 13))
        let progress = JourneyProgress(data: data, today: Day(year: 2026, month: 12, day: 19), through: end, calendar: calendar)
        XCTAssertNil(progress.recovery)
        XCTAssertEqual(progress.streak, 6)
    }

    func testRestDayChangesDoNotRewriteThePast() {
        let start = Day(year: 2026, month: 12, day: 1)
        var data = TestSupport.data(plan: TestSupport.plan([20]), start: start)
        TestSupport.complete(&data, at: TestSupport.date(2026, 12, 1))
        // A partir do dia 3, só sábado é descanso. Quarta, dia 2, continua descanso.
        data.restDaysChanges.append(RestDaysChange(from: Day(year: 2026, month: 12, day: 3), weekdays: [7]))
        let progress = JourneyProgress(data: data, today: Day(year: 2026, month: 12, day: 3), through: end, calendar: calendar)
        XCTAssertEqual(progress.statuses[Day(year: 2026, month: 12, day: 2)], .rest)
        XCTAssertEqual(progress.statuses[Day(year: 2026, month: 12, day: 5)], .rest)
        if case .workout = progress.statuses[Day(year: 2026, month: 12, day: 6)] {} else {
            XCTFail("Domingo deveria ter treino depois da mudança")
        }
    }

    func testFinishedPlanStopsCountingMissedDays() {
        let start = Day(year: 2026, month: 12, day: 1)
        var data = TestSupport.data(plan: TestSupport.plan([1]), start: start)
        TestSupport.complete(&data, at: TestSupport.date(2026, 12, 1))
        let progress = JourneyProgress(data: data, today: Day(year: 2026, month: 12, day: 10), through: end, calendar: calendar)
        XCTAssertNil(progress.nextWorkout)
        XCTAssertEqual(progress.streak, 1)
        XCTAssertNil(progress.statuses[Day(year: 2026, month: 12, day: 3)])
    }
}

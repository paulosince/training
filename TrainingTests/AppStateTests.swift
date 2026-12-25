import XCTest
@testable import Training

@MainActor
final class AppStateTests: XCTestCase {
    private var now = TestSupport.date(2026, 12, 1, 9) // terça
    private func makeState() -> AppState {
        AppState(isShowingSplash: false, store: .inMemory, catalog: TestSupport.catalog,
                 calendar: TestSupport.calendar, clock: { [unowned self] in self.now })
    }

    func testStartsOnJourneyWithSplash() {
        let state = AppState()
        XCTAssertEqual(state.selectedTab, .journey)
        XCTAssertTrue(state.isShowingSplash)
        state.finishSplash()
        XCTAssertFalse(state.isShowingSplash)
    }

    func testHasExactlyTheThreeApprovedTabs() {
        XCTAssertEqual(AppTab.allCases.map(\.title), ["Jornada", "Treino", "Perfil"])
    }

    func testJourneyCoversTwelveMonths() {
        let state = makeState()
        XCTAssertEqual(state.journeyMonths.count, 12)
        XCTAssertEqual(state.journeyMonths.first, Month(year: 2026, month: 12))
    }

    func testImportCompleteAndSecondWorkoutFlow() throws {
        let state = makeState()
        XCTAssertEqual(state.todayState, .noPlan)
        let json = try JSONEncoder().encode(TestSupport.plan([10]))
        guard case .success(let version) = state.importPlan(json, fileName: "plano.json") else {
            return XCTFail("Plano deveria ser aceito")
        }
        XCTAssertEqual(version.startDay, Day(year: 2026, month: 12, day: 1))
        guard case .ready(let first, nil) = state.todayState else { return XCTFail("Deveria ter treino hoje") }
        state.recordCompletion(of: first)
        XCTAssertEqual(state.todayState, .doneToday(second: nil))
        XCTAssertEqual(state.progress.streak, 1)
    }

    func testInvalidPlanChangesNothing() {
        let state = makeState()
        guard case .failure = state.importPlan(Data("{}".utf8), fileName: nil) else {
            return XCTFail("Deveria recusar")
        }
        XCTAssertTrue(state.data.versions.isEmpty)
    }

    func testRestDaysNeedAtLeastOneTrainingDay() {
        let state = makeState()
        state.setRestWeekdays(Set(1...7))
        XCTAssertEqual(state.restWeekdays, StoredData.defaultRestWeekdays)
        state.setRestWeekdays([1, 7])
        XCTAssertEqual(state.restWeekdays, [1, 7])
    }

    func testDataSurvivesRelaunch() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID()).json")
        defer { try? FileManager.default.removeItem(at: url) }
        let first = AppState(store: DataStore(url: url), catalog: TestSupport.catalog, calendar: TestSupport.calendar)
        first.setRestWeekdays([1, 4])
        first.setPreferences(Preferences(sound: false, haptics: true))
        let second = AppState(store: DataStore(url: url), catalog: TestSupport.catalog, calendar: TestSupport.calendar)
        XCTAssertEqual(second.data, first.data)
        XCTAssertFalse(second.data.preferences.sound)
    }
}

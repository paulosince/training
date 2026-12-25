import XCTest
@testable import Training

@MainActor
final class AppStateTests: XCTestCase {
    func testStartsOnJourneyWithSplash() {
        let state = AppState()
        XCTAssertEqual(state.selectedTab, .journey)
        XCTAssertTrue(state.isShowingSplash)
    }

    func testFinishSplashHidesIt() {
        let state = AppState()
        state.finishSplash()
        XCTAssertFalse(state.isShowingSplash)
    }

    func testHasExactlyTheThreeApprovedTabs() {
        XCTAssertEqual(AppTab.allCases.map(\.title), ["Jornada", "Treino", "Perfil"])
    }

    func testSelectingTab() {
        let state = AppState()
        state.selectedTab = .profile
        XCTAssertEqual(state.selectedTab, .profile)
    }
}

import XCTest

final class LaunchUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    private func launch(_ arguments: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"] + arguments
        app.launch()
        let splash = app.descendants(matching: .any)["splash"]
        let gone = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: splash)
        XCTAssertEqual(XCTWaiter().wait(for: [gone], timeout: 5), .completed, "A splash não saiu em 5 segundos")
        return app
    }

    /// A splash sai sozinha, as abas respondem ao toque e ao arraste.
    func testSplashLeadsToTabs() {
        let app = launch()

        for tab in ["journey", "workout", "profile"] {
            XCTAssertTrue(app.buttons["tab.\(tab)"].isHittable, "Aba \(tab) não está acessível")
        }
        XCTAssertTrue(app.buttons["tab.journey"].isSelected)

        app.buttons["tab.profile"].tap()
        XCTAssertTrue(app.buttons["tab.profile"].isSelected)
        XCTAssertFalse(app.buttons["tab.journey"].isSelected)

        app.swipeRight()
        let workoutSelected = XCTNSPredicateExpectation(predicate: NSPredicate(format: "isSelected == true"), object: app.buttons["tab.workout"])
        XCTAssertEqual(XCTWaiter().wait(for: [workoutSelected], timeout: 3), .completed, "O arraste não trocou para a aba Treino")
    }

    /// Com o plano de exemplo: abre o treino, inicia, pausa e sai.
    func testStartsAWorkoutFromTheSamplePlan() {
        let app = launch(["-loadSamplePlan"])
        app.buttons["tab.workout"].tap()

        let start = app.buttons["startWorkout"]
        guard start.waitForExistence(timeout: 3) else {
            // Hoje pode ser dia de descanso (domingo, o padrão).
            XCTAssertTrue(app.staticTexts["Hoje é dia de descanso"].exists)
            return
        }
        start.tap()

        let control = app.buttons["mainControl"]
        XCTAssertTrue(control.waitForExistence(timeout: 3))
        XCTAssertEqual(control.label, "Iniciar")
        control.tap()
        XCTAssertEqual(control.label, "Pausar")
        control.tap()
        XCTAssertEqual(control.label, "Continuar")

        app.buttons["Sair do treino"].tap()
        app.buttons["Sair sem salvar"].tap()
        XCTAssertTrue(start.waitForExistence(timeout: 3))
    }
}

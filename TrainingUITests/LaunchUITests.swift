import XCTest

final class LaunchUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    /// A splash precisa sair sozinha e revelar as três abas.
    func testSplashLeadsToTabs() {
        let app = XCUIApplication()
        app.launch()

        let splash = app.descendants(matching: .any)["splash"]
        let gone = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: splash)
        XCTAssertEqual(XCTWaiter().wait(for: [gone], timeout: 5), .completed, "A splash não saiu em 5 segundos")

        for tab in ["journey", "workout", "profile"] {
            XCTAssertTrue(app.buttons["tab.\(tab)"].isHittable, "Aba \(tab) não está acessível")
        }
        XCTAssertTrue(app.buttons["tab.journey"].isSelected)

        app.buttons["tab.profile"].tap()
        XCTAssertTrue(app.buttons["tab.profile"].isSelected)
        XCTAssertFalse(app.buttons["tab.journey"].isSelected)

        // Arrastar para a direita volta uma aba, e a barra acompanha.
        app.swipeRight()
        let workoutSelected = XCTNSPredicateExpectation(predicate: NSPredicate(format: "isSelected == true"), object: app.buttons["tab.workout"])
        XCTAssertEqual(XCTWaiter().wait(for: [workoutSelected], timeout: 3), .completed, "O arraste não trocou para a aba Treino")
    }
}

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

        for title in ["Jornada", "Treino", "Perfil"] {
            XCTAssertTrue(app.tabBars.buttons[title].isHittable, "Aba \(title) não está acessível")
        }

        app.tabBars.buttons["Perfil"].tap()
        XCTAssertTrue(app.tabBars.buttons["Perfil"].isSelected)
    }
}

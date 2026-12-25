import XCTest
@testable import Training

final class PlanValidatorTests: XCTestCase {
    private let catalog = TestSupport.catalog

    /// O exemplo ilustrativo de docs/TRAINING_FORMAT.md, seção 2.3.
    private let example = """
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

    func testAcceptsTheIllustrativeExample() throws {
        let plan = try PlanValidator.validate(Data(example.utf8), catalog: catalog).get()
        XCTAssertEqual(plan.phases[0].workouts.map(\.name), ["Treino A", "Treino B"])
        XCTAssertEqual(plan.phases[0].workouts[1].rounds, 2)
    }

    func testRejectsUnknownCodeAndWrongTarget() {
        let json = example
            .replacingOccurrences(of: "\"marcha_no_lugar\", \"duracao_s\": 40", with: "\"pular_corda\", \"duracao_s\": 40")
            .replacingOccurrences(of: "\"rotacao_ombros\", \"series\": 2, \"duracao_s\": 30", with: "\"rotacao_ombros\", \"series\": 2, \"repeticoes\": 30")
        guard case .failure(let failure) = PlanValidator.validate(Data(json.utf8), catalog: catalog) else {
            return XCTFail("Deveria recusar")
        }
        XCTAssertTrue(failure.messages.contains { $0.contains("pular_corda") })
        XCTAssertTrue(failure.messages.contains { $0.contains("é por tempo") })
    }

    func testRejectsMissingFieldAndBadJSON() {
        let missingName = example.replacingOccurrences(of: "\"nome\": \"Plano de exemplo\",", with: "")
        guard case .failure(.unreadable(let message)) = PlanValidator.validate(Data(missingName.utf8), catalog: catalog) else {
            return XCTFail("Deveria recusar")
        }
        XCTAssertTrue(message.contains("nome"))
        guard case .failure(.unreadable) = PlanValidator.validate(Data("não é json".utf8), catalog: catalog) else {
            return XCTFail("Deveria recusar")
        }
    }

    func testBundledSamplePlanAndCatalogAreValid() throws {
        let bundle = Bundle(for: AppState.self)
        let catalogURL = try XCTUnwrap(bundle.url(forResource: "exercises", withExtension: "json"))
        let catalog = try ExerciseCatalog.decode(from: Data(contentsOf: catalogURL))
        XCTAssertFalse(catalog.exercises.isEmpty)
        XCTAssertEqual(Set(catalog.exercises.map(\.code)).count, catalog.exercises.count, "Códigos repetidos no catálogo")
        let sampleURL = try XCTUnwrap(bundle.url(forResource: "SamplePlan", withExtension: "json"))
        _ = try PlanValidator.validate(Data(contentsOf: sampleURL), catalog: catalog).get()
    }
}

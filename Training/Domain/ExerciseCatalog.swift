import Foundation

/// Catálogo de exercícios (TRAINING_FORMAT.md, seção 3). Fica no repositório,
/// em `Training/Resources/Catalog/exercises.json`, e entra no app a cada versão.
struct ExerciseCatalog: Codable, Equatable {
    var format: Int
    var exercises: [Entry]

    enum CodingKeys: String, CodingKey {
        case format = "formato"
        case exercises = "exercicios"
    }

    enum Kind: String, Codable {
        case time = "tempo"
        case repetitions = "repeticoes"
    }

    struct Entry: Codable, Equatable, Identifiable {
        var code: String
        var name: String
        var kind: Kind
        /// Nome do arquivo `.riv` da demonstração.
        var demonstration: String

        var id: String { code }

        /// Nome do arquivo sem a extensão `.riv`.
        var demonstrationResourceName: String {
            demonstration.hasSuffix(".riv") ? String(demonstration.dropLast(4)) : demonstration
        }

        enum CodingKeys: String, CodingKey {
            case code = "codigo"
            case name = "nome"
            case kind = "tipo"
            case demonstration = "demonstracao"
        }
    }

    func entry(for code: String) -> Entry? {
        exercises.first { $0.code == code }
    }

    static func decode(from data: Data) throws -> ExerciseCatalog {
        try JSONDecoder().decode(ExerciseCatalog.self, from: data)
    }

    /// Catálogo que acompanha o app.
    static let bundled: ExerciseCatalog = {
        guard let url = Bundle.main.url(forResource: "exercises", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let catalog = try? decode(from: data) else {
            return ExerciseCatalog(format: 1, exercises: [])
        }
        return catalog
    }()
}

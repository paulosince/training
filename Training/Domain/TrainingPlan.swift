import Foundation

/// Plano de treino no formato de `docs/TRAINING_FORMAT.md` (formato 1).
/// Os nomes das chaves seguem a proposta do documento, ainda a validar.
struct TrainingPlan: Codable, Equatable {
    var format: Int
    var name: String
    var phases: [Phase]

    enum CodingKeys: String, CodingKey {
        case format = "formato"
        case name = "nome"
        case phases = "fases"
    }

    struct Phase: Codable, Equatable {
        var name: String
        var workouts: [Workout]

        enum CodingKeys: String, CodingKey {
            case name = "nome"
            case workouts = "treinos"
        }
    }

    struct Workout: Codable, Equatable {
        var name: String?
        var rounds: Int?
        var restBetweenRoundsSeconds: Int?
        var exercises: [Exercise]

        enum CodingKeys: String, CodingKey {
            case name = "nome"
            case rounds = "voltas"
            case restBetweenRoundsSeconds = "descanso_entre_voltas_s"
            case exercises = "exercicios"
        }
    }

    struct Exercise: Codable, Equatable {
        var code: String
        var sets: Int?
        var repetitions: Int?
        var durationSeconds: Int?
        var restSeconds: Int?

        enum CodingKeys: String, CodingKey {
            case code = "codigo"
            case sets = "series"
            case repetitions = "repeticoes"
            case durationSeconds = "duracao_s"
            case restSeconds = "descanso_s"
        }
    }

    static func decode(from data: Data) throws -> TrainingPlan {
        try JSONDecoder().decode(TrainingPlan.self, from: data)
    }
}

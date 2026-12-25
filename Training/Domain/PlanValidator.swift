import Foundation

/// Confere um plano enviado antes de guardá-lo (TRAINING_FORMAT.md, seção 4).
/// Se houver qualquer problema, o upload é recusado e nada muda.
enum PlanValidator {
    static let supportedFormat = 1

    enum Failure: Error, Equatable {
        case unreadable(String)
        case problems([String])

        var messages: [String] {
            switch self {
            case .unreadable(let message): [message]
            case .problems(let list): list
            }
        }
    }

    /// Lê e valida o arquivo. Devolve o plano ou os problemas encontrados.
    static func validate(_ data: Data, catalog: ExerciseCatalog) -> Result<TrainingPlan, Failure> {
        let plan: TrainingPlan
        do {
            plan = try TrainingPlan.decode(from: data)
        } catch let DecodingError.keyNotFound(key, context) {
            return .failure(.unreadable("Falta o campo \"\(key.stringValue)\"\(where_(context.codingPath))."))
        } catch let DecodingError.typeMismatch(_, context) {
            return .failure(.unreadable("O campo \"\(context.codingPath.last?.stringValue ?? "?")\" tem um tipo inesperado\(where_(context.codingPath.dropLast()))."))
        } catch let DecodingError.valueNotFound(_, context) {
            return .failure(.unreadable("O campo \"\(context.codingPath.last?.stringValue ?? "?")\" está vazio\(where_(context.codingPath.dropLast()))."))
        } catch {
            return .failure(.unreadable("O arquivo não é um JSON válido."))
        }
        let problems = problems(in: plan, catalog: catalog)
        return problems.isEmpty ? .success(plan) : .failure(.problems(problems))
    }

    static func problems(in plan: TrainingPlan, catalog: ExerciseCatalog) -> [String] {
        var problems: [String] = []
        if plan.format != supportedFormat {
            problems.append("Formato \(plan.format) não é suportado. Use \"formato\": \(supportedFormat).")
        }
        if plan.name.trimmingCharacters(in: .whitespaces).isEmpty {
            problems.append("O plano precisa de um nome.")
        }
        if plan.phases.isEmpty {
            problems.append("O plano precisa de pelo menos uma fase.")
        }
        for (p, phase) in plan.phases.enumerated() {
            let phaseLabel = "Fase \(p + 1)"
            if phase.name.trimmingCharacters(in: .whitespaces).isEmpty {
                problems.append("\(phaseLabel): falta o nome.")
            }
            if phase.workouts.isEmpty {
                problems.append("\(phaseLabel): precisa de pelo menos um treino.")
            }
            for (w, workout) in phase.workouts.enumerated() {
                let workoutLabel = "\(phaseLabel), treino \(w + 1)"
                if let rounds = workout.rounds, rounds < 1 {
                    problems.append("\(workoutLabel): \"voltas\" precisa ser 1 ou mais.")
                }
                if let rest = workout.restBetweenRoundsSeconds, rest < 0 {
                    problems.append("\(workoutLabel): \"descanso_entre_voltas_s\" não pode ser negativo.")
                }
                if workout.exercises.isEmpty {
                    problems.append("\(workoutLabel): precisa de pelo menos um exercício.")
                }
                for (e, exercise) in workout.exercises.enumerated() {
                    let label = "\(workoutLabel), exercício \(e + 1)"
                    if let sets = exercise.sets, sets < 1 {
                        problems.append("\(label): \"series\" precisa ser 1 ou mais.")
                    }
                    if let rest = exercise.restSeconds, rest < 0 {
                        problems.append("\(label): \"descanso_s\" não pode ser negativo.")
                    }
                    guard let entry = catalog.entry(for: exercise.code) else {
                        problems.append("\(label): o código \"\(exercise.code)\" não existe no catálogo.")
                        continue
                    }
                    switch entry.kind {
                    case .time:
                        if exercise.repetitions != nil {
                            problems.append("\(label): \(entry.name) é por tempo; use \"duracao_s\", não \"repeticoes\".")
                        }
                        if let duration = exercise.durationSeconds {
                            if duration < 1 { problems.append("\(label): \"duracao_s\" precisa ser 1 ou mais.") }
                        } else {
                            problems.append("\(label): \(entry.name) é por tempo e precisa de \"duracao_s\".")
                        }
                    case .repetitions:
                        if exercise.durationSeconds != nil {
                            problems.append("\(label): \(entry.name) é por repetições; use \"repeticoes\", não \"duracao_s\".")
                        }
                        if let reps = exercise.repetitions {
                            if reps < 1 { problems.append("\(label): \"repeticoes\" precisa ser 1 ou mais.") }
                        } else {
                            problems.append("\(label): \(entry.name) é por repetições e precisa de \"repeticoes\".")
                        }
                    }
                }
            }
        }
        return problems
    }

    private static func where_<C: Collection>(_ path: C) -> String where C.Element == CodingKey {
        let parts = path.compactMap { key -> String? in
            if let index = key.intValue { return "item \(index + 1)" }
            return key.stringValue
        }
        return parts.isEmpty ? "" : " em \(parts.joined(separator: " › "))"
    }
}

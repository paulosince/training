import Foundation

/// Uma etapa da execução: um exercício (uma série) ou um descanso.
struct WorkoutStep: Equatable, Identifiable {
    enum Kind: Equatable {
        case exercise(ExerciseStep)
        case rest(RestStep)
    }

    let id: Int
    let kind: Kind

    var exercise: ExerciseStep? {
        if case .exercise(let step) = kind { return step }
        return nil
    }

    /// Segundos da etapa, se ela é por tempo (exercício por tempo ou descanso).
    var duration: Int? {
        switch kind {
        case .exercise(let step):
            if case .duration(let seconds) = step.target { return seconds }
            return nil
        case .rest(let rest):
            return rest.seconds
        }
    }
}

struct ExerciseStep: Equatable {
    enum Target: Equatable {
        case duration(Int)
        case repetitions(Int)
    }

    let entry: ExerciseCatalog.Entry
    let target: Target
    let set: Int
    let sets: Int
    let round: Int
    let rounds: Int
    /// Posição do exercício no treino, começando em 1.
    let exerciseNumber: Int
    let exerciseCount: Int
}

struct RestStep: Equatable {
    let seconds: Int
    let betweenRounds: Bool
}

/// Transforma um treino do plano na sequência de etapas da execução:
/// voltas → exercícios → séries, com descanso depois de cada série
/// (`descanso_s`) e entre voltas (`descanso_entre_voltas_s`).
enum WorkoutSteps {
    static func build(_ workout: TrainingPlan.Workout, catalog: ExerciseCatalog) -> [WorkoutStep] {
        var steps: [WorkoutStep] = []
        let rounds = max(1, workout.rounds ?? 1)
        let count = workout.exercises.count

        for round in 1...rounds {
            for (index, exercise) in workout.exercises.enumerated() {
                let entry = catalog.entry(for: exercise.code) ?? ExerciseCatalog.Entry(
                    code: exercise.code, name: exercise.code,
                    kind: exercise.durationSeconds != nil ? .time : .repetitions, demonstration: "")
                let target: ExerciseStep.Target = exercise.durationSeconds.map { .duration($0) }
                    ?? .repetitions(exercise.repetitions ?? 1)
                let sets = max(1, exercise.sets ?? 1)

                for set in 1...sets {
                    steps.append(WorkoutStep(id: steps.count, kind: .exercise(ExerciseStep(
                        entry: entry, target: target, set: set, sets: sets, round: round, rounds: rounds,
                        exerciseNumber: index + 1, exerciseCount: count))))

                    let lastOfRound = index == count - 1 && set == sets
                    let lastOverall = lastOfRound && round == rounds
                    guard !lastOverall else { continue }
                    let rest = lastOfRound ? (workout.restBetweenRoundsSeconds ?? 0) : (exercise.restSeconds ?? 0)
                    if rest > 0 {
                        steps.append(WorkoutStep(id: steps.count,
                                                 kind: .rest(RestStep(seconds: rest, betweenRounds: lastOfRound))))
                    }
                }
            }
        }
        return steps
    }
}

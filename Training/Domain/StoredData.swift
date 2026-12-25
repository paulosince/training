import Foundation

/// Tudo o que o app guarda no aparelho. Não há login nem servidor:
/// os dados ficam só neste iPhone.
struct StoredData: Codable, Equatable {
    var versions: [PlanVersion] = []
    var completions: [Completion] = []
    var restDaysChanges: [RestDaysChange] = []
    var preferences = Preferences()

    /// Dias de descanso padrão, até o usuário escolher no Perfil: domingo.
    static let defaultRestWeekdays: Set<Int> = [1]

    /// Os dias de descanso que valiam num dia. Mudanças no Perfil valem a partir
    /// do dia em que foram feitas, sem reescrever o passado.
    func restWeekdays(on day: Day) -> Set<Int> {
        restDaysChanges.last(where: { $0.from <= day })?.weekdays ?? Self.defaultRestWeekdays
    }

    var currentVersion: PlanVersion? { versions.last }
}

/// Uma versão do plano enviada pelo usuário. Cada upload vira uma versão nova;
/// o app usa a mais recente e guarda as anteriores.
struct PlanVersion: Codable, Equatable, Identifiable {
    var id: UUID
    var uploadedAt: Date
    /// Primeiro dia de treino desta versão.
    var startDay: Day
    var plan: TrainingPlan
    var fileName: String?

    /// Os treinos do plano em sequência, com a posição de cada um na fase.
    var queue: [WorkoutRef] {
        plan.phases.enumerated().flatMap { phase in
            phase.element.workouts.enumerated().map { workout in
                WorkoutRef(versionID: id, phaseIndex: phase.offset, phaseName: phase.element.name,
                           position: workout.offset + 1,
                           workoutName: workout.element.name ?? "Treino \(workout.offset + 1)",
                           workout: workout.element)
            }
        }
    }
}

/// Um treino do plano, localizado na fase.
struct WorkoutRef: Equatable {
    let versionID: UUID
    let phaseIndex: Int
    let phaseName: String
    /// Posição na fase, começando em 1.
    let position: Int
    let workoutName: String
    let workout: TrainingPlan.Workout
}

/// Um treino concluído.
struct Completion: Codable, Equatable, Identifiable {
    var id: UUID
    var date: Date
    var day: Day
    var versionID: UUID
    var phaseIndex: Int
    var phaseName: String
    var position: Int
    var workoutName: String
}

struct RestDaysChange: Codable, Equatable {
    var from: Day
    var weekdays: Set<Int>
}

struct Preferences: Codable, Equatable {
    /// Som nos segundos finais do cronômetro.
    var sound = true
    /// Vibração nos segundos finais do cronômetro.
    var haptics = true
}

extension WorkoutRef: Identifiable {
    var id: String { "\(versionID)-\(phaseIndex)-\(position)" }
}

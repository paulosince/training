import Foundation

/// Situação de um dia na Jornada.
enum DayStatus: Equatable {
    /// Dia de descanso escolhido no Perfil.
    case rest
    /// Dia de treino que passou sem treino feito. Não consome treino:
    /// o dia perdido empurra a fase (TRAINING_FORMAT.md, 2.1).
    case missed
    /// Dia com um treino do plano, feito ou pendente.
    case workout(ScheduledWorkout)
}

struct ScheduledWorkout: Equatable {
    let phaseIndex: Int
    let phaseName: String
    /// Posição do treino dentro da fase, começando em 1.
    let positionInPhase: Int
    let workoutName: String
    let isDone: Bool
}

/// Projeta os treinos do plano nos dias do calendário.
/// Regras de TRAINING_FORMAT.md, 2.1: os treinos seguem em sequência, ocupam
/// só os dias que não são de descanso, e nenhum treino é pulado.
struct JourneySchedule {
    let statuses: [Day: DayStatus]
    let streak: Int

    init(plan: TrainingPlan,
         start: Day,
         today: Day,
         completed: Set<Day>,
         restWeekdays: Set<Int>,
         through end: Day,
         calendar: Calendar) {
        let queue: [(phase: Int, position: Int)] = plan.phases.enumerated().flatMap { phase in
            phase.element.workouts.indices.map { (phase: phase.offset, position: $0 + 1) }
        }

        var statuses: [Day: DayStatus] = [:]
        var next = 0
        var day = start
        while day <= end {
            if restWeekdays.contains(day.weekday(in: calendar)) {
                statuses[day] = .rest
            } else if day < today && !completed.contains(day) {
                statuses[day] = .missed
            } else if next < queue.count {
                let (phaseIndex, position) = queue[next]
                let phase = plan.phases[phaseIndex]
                statuses[day] = .workout(ScheduledWorkout(
                    phaseIndex: phaseIndex,
                    phaseName: phase.name,
                    positionInPhase: position,
                    workoutName: phase.workouts[position - 1].name ?? "Treino \(position)",
                    isDone: completed.contains(day)
                ))
                next += 1
            }
            day = day.adding(days: 1, calendar: calendar)
        }

        self.statuses = statuses
        self.streak = Self.streak(start: start, today: today, completed: completed,
                                  restWeekdays: restWeekdays, calendar: calendar)
    }

    /// Treinos feitos em sequência até hoje. Dias de descanso não quebram a
    /// sequência; hoje ainda sem treino também não.
    static func streak(start: Day, today: Day, completed: Set<Day>,
                       restWeekdays: Set<Int>, calendar: Calendar) -> Int {
        var count = 0
        var day = today
        while day >= start {
            if completed.contains(day) {
                count += 1
            } else if !restWeekdays.contains(day.weekday(in: calendar)) && day != today {
                break
            }
            day = day.adding(days: -1, calendar: calendar)
        }
        return count
    }
}

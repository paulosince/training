import Foundation

/// Situação de um dia na Jornada.
enum DayStatus: Equatable {
    /// Dia de descanso.
    case rest
    /// Dia de treino que passou sem treino. Não consome treino: o dia perdido
    /// empurra a fase (TRAINING_FORMAT.md, 2.1).
    case missed
    /// Dia perdido coberto por um congelamento: a sequência continua.
    case frozen
    /// Dia com treino do plano, feito ou pendente.
    case workout(ScheduledWorkout)
}

struct ScheduledWorkout: Equatable {
    let phaseIndex: Int
    let phaseName: String
    let positionInPhase: Int
    let workoutName: String
    let isDone: Bool
    /// Treinos feitos no dia (2 no dia de recuperação da sequência).
    let count: Int
}

/// Recuperação da sequência em aberto (PRODUCT.md, seção 3): depois que a
/// sequência zera, dá para recuperá-la uma vez fazendo dois treinos no mesmo
/// dia, com pelo menos 4 horas entre eles, em até 1 semana.
struct RecoveryWindow: Equatable {
    /// Sequência que volta se a recuperação for feita.
    let lostStreak: Int
    /// Último dia para recuperar.
    let deadline: Day
}

/// Regras de progresso: sequência, congelamentos, recuperação e projeção
/// dos treinos no calendário. Funções puras, sem estado, para poder testar.
struct JourneyProgress: Equatable {
    static let freezesPerWeek = 3
    static let recoveryMinimumInterval: TimeInterval = 4 * 60 * 60
    static let recoveryWindowDays = 7

    let statuses: [Day: DayStatus]
    let streak: Int
    let freezesLeftThisWeek: Int
    let recovery: RecoveryWindow?
    /// Próximo treino do plano em uso, ou nil se não há plano ou ele terminou.
    let nextWorkout: WorkoutRef?
    /// Treinos feitos hoje, em ordem de horário.
    let completionsToday: [Completion]

    init(data: StoredData, today: Day, through end: Day, calendar: Calendar) {
        var statuses: [Day: DayStatus] = [:]
        let completionsByDay = Dictionary(grouping: data.completions.sorted { $0.date < $1.date }, by: \.day)
        let versions = data.versions

        var streak = 0
        var pending: RecoveryWindow?
        var frozenByWeek: [Day: Int] = [:]

        func weekStart(_ day: Day) -> Day {
            // Semana de domingo a sábado: os congelamentos renovam aos domingos.
            let back = (day.weekday(in: calendar) - 1)
            return day.adding(days: -back, calendar: calendar)
        }

        func isRest(_ day: Day) -> Bool {
            data.restWeekdays(on: day).contains(day.weekday(in: calendar))
        }

        // Passado: do início do primeiro plano até ontem (hoje entra se já tem treino).
        if let first = versions.first {
            var day = min(first.startDay, data.completions.map(\.day).min() ?? first.startDay)
            while day <= today {
                if let window = pending, day > window.deadline { pending = nil }
                let done = completionsByDay[day] ?? []

                if let firstDone = done.first {
                    streak += done.count
                    if let window = pending, done.count >= 2,
                       done.last!.date.timeIntervalSince(firstDone.date) >= Self.recoveryMinimumInterval {
                        streak += window.lostStreak
                        pending = nil
                    }
                    statuses[day] = .workout(ScheduledWorkout(
                        phaseIndex: firstDone.phaseIndex, phaseName: firstDone.phaseName,
                        positionInPhase: firstDone.position, workoutName: firstDone.workoutName,
                        isDone: true, count: done.count))
                } else if isRest(day) {
                    statuses[day] = .rest
                } else if day < today, Self.workoutWasDue(on: day, data: data) {
                    let week = weekStart(day)
                    if frozenByWeek[week, default: 0] < Self.freezesPerWeek {
                        frozenByWeek[week, default: 0] += 1
                        statuses[day] = .frozen
                    } else {
                        statuses[day] = .missed
                        if streak > 0 {
                            pending = RecoveryWindow(
                                lostStreak: streak,
                                deadline: day.adding(days: Self.recoveryWindowDays, calendar: calendar))
                        }
                        streak = 0
                    }
                }
                day = day.adding(days: 1, calendar: calendar)
            }
        }

        // Futuro: os próximos treinos do plano em uso, nos dias que não são de descanso.
        let completionsToday = completionsByDay[today] ?? []
        var next: WorkoutRef?
        if let current = data.currentVersion {
            let queue = current.queue
            var index = data.completions.filter { $0.versionID == current.id }.count
            next = index < queue.count ? queue[index] : nil
            var day = max(today, current.startDay)
            if day == today && !completionsToday.isEmpty {
                day = day.adding(days: 1, calendar: calendar)
            }
            while day <= end && index < queue.count {
                if isRest(day) {
                    statuses[day] = .rest
                } else {
                    let ref = queue[index]
                    statuses[day] = .workout(ScheduledWorkout(
                        phaseIndex: ref.phaseIndex, phaseName: ref.phaseName,
                        positionInPhase: ref.position, workoutName: ref.workoutName,
                        isDone: false, count: 0))
                    index += 1
                }
                day = day.adding(days: 1, calendar: calendar)
            }
            while day <= end {
                if isRest(day) { statuses[day] = .rest }
                day = day.adding(days: 1, calendar: calendar)
            }
        }

        self.statuses = statuses
        self.streak = streak
        self.freezesLeftThisWeek = Self.freezesPerWeek - frozenByWeek[weekStart(today), default: 0]
        self.recovery = pending
        self.nextWorkout = next
        self.completionsToday = completionsToday
    }

    /// Havia treino marcado neste dia? Só se já existia um plano em uso e ele
    /// ainda não tinha acabado.
    static func workoutWasDue(on day: Day, data: StoredData) -> Bool {
        guard let version = data.versions.last(where: { $0.startDay <= day }) else { return false }
        let doneBefore = data.completions.filter { $0.versionID == version.id && $0.day < day }.count
        return doneBefore < version.queue.count
    }

    /// Primeiro dia de treino a partir de um dia (inclusive).
    static func firstTrainingDay(from day: Day, data: StoredData, calendar: Calendar) -> Day {
        var candidate = day
        for _ in 0..<7 {
            if !data.restWeekdays(on: candidate).contains(candidate.weekday(in: calendar)) { return candidate }
            candidate = candidate.adding(days: 1, calendar: calendar)
        }
        return day
    }
}

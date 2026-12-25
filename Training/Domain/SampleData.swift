import Foundation

/// DADOS DE EXEMPLO, só para dar forma à Jornada enquanto não existem upload,
/// persistência nem Perfil. Nada aqui é prescrição de exercício.
///
/// O plano repete os dois treinos do exemplo ilustrativo de
/// `docs/TRAINING_FORMAT.md` (Treino A e Treino B) em quatro fases genéricas.
enum SampleData {
    /// Domingo e quarta, no padrão do `Calendar` (1 = domingo).
    /// Fixo até o usuário escolher os dias de descanso no Perfil.
    static let restWeekdays: Set<Int> = [1, 4]

    /// O plano de exemplo começa 15 dias antes de hoje, com todos os treinos
    /// passados marcados como feitos, para mostrar as cores de "feito".
    static let daysSinceStart = 15

    static let freezesAvailable = 3

    static let plan: TrainingPlan = {
        let workoutA = TrainingPlan.Workout(
            name: "Treino A", rounds: nil, restBetweenRoundsSeconds: nil,
            exercises: [
                .init(code: "rotacao_ombros", sets: 2, repetitions: nil, durationSeconds: 30, restSeconds: 20),
                .init(code: "elevacao_bracos", sets: 2, repetitions: 8, durationSeconds: nil, restSeconds: 30),
            ])
        let workoutB = TrainingPlan.Workout(
            name: "Treino B", rounds: 2, restBetweenRoundsSeconds: 45,
            exercises: [
                .init(code: "marcha_no_lugar", sets: nil, repetitions: nil, durationSeconds: 40, restSeconds: nil),
                .init(code: "elevacao_bracos", sets: nil, repetitions: 8, durationSeconds: nil, restSeconds: nil),
            ])
        let phaseSizes = [16, 24, 28, 32]
        let phases = phaseSizes.enumerated().map { index, size in
            TrainingPlan.Phase(
                name: "Fase \(index + 1)",
                workouts: (0..<size).map { $0.isMultiple(of: 2) ? workoutA : workoutB })
        }
        return TrainingPlan(format: 1, name: "Plano de exemplo", phases: phases)
    }()

    static func completedDays(start: Day, today: Day, calendar: Calendar) -> Set<Day> {
        var done: Set<Day> = []
        var day = start
        while day < today {
            if !restWeekdays.contains(day.weekday(in: calendar)) { done.insert(day) }
            day = day.adding(days: 1, calendar: calendar)
        }
        return done
    }
}

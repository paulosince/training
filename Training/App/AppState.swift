import Foundation
import Observation

/// Estado central do aplicativo. As telas leem e alteram tudo por aqui, para
/// que navegação, dados e regras fiquem num único lugar.
/// Tudo fica no aparelho: não há login nem servidor.
@MainActor
@Observable
final class AppState {
    var selectedTab: AppTab
    private(set) var isShowingSplash: Bool

    private(set) var data: StoredData {
        didSet { store.save(data) }
    }

    let catalog: ExerciseCatalog
    let calendar: Calendar
    let feedback: Feedback
    private let store: DataStore
    private let clock: () -> Date

    /// Muda quando o app volta ao primeiro plano, para recalcular o dia de hoje.
    private var refreshToken = 0

    init(selectedTab: AppTab = .journey,
         isShowingSplash: Bool = true,
         store: DataStore = .inMemory,
         catalog: ExerciseCatalog = .bundled,
         calendar: Calendar = .current,
         clock: @escaping () -> Date = { .now }) {
        self.selectedTab = selectedTab
        self.isShowingSplash = isShowingSplash
        self.store = store
        self.catalog = catalog
        self.calendar = calendar
        self.clock = clock
        self.data = store.load()
        self.feedback = Feedback(preferences: { Preferences() })
        self.feedback.preferences = { [weak self] in self?.data.preferences ?? Preferences() }
    }

    func finishSplash() {
        isShowingSplash = false
    }

    func refresh() {
        refreshToken += 1
    }

    // MARK: Datas

    var now: Date {
        _ = refreshToken
        return clock()
    }

    var today: Day { Day(now, calendar: calendar) }

    /// O mês atual e os onze seguintes.
    var journeyMonths: [Month] {
        let first = Month(today)
        return (0..<12).map { first.adding(months: $0) }
    }

    // MARK: Progresso

    var progress: JourneyProgress {
        let end = journeyMonths.last!.days(in: calendar).last!
        return JourneyProgress(data: data, today: today, through: end, calendar: calendar)
    }

    var restWeekdays: Set<Int> { data.restWeekdays(on: today) }

    /// O que a aba Treino mostra hoje.
    var todayState: TodayState {
        let progress = self.progress
        guard data.currentVersion != nil else { return .noPlan }
        guard let next = progress.nextWorkout else {
            return progress.completionsToday.isEmpty ? .planFinished : .doneToday(second: nil)
        }
        let done = progress.completionsToday
        if done.isEmpty {
            if restWeekdays.contains(today.weekday(in: calendar)) {
                return .restDay(next: next)
            }
            return .ready(next, recovery: progress.recovery)
        }
        guard let recovery = progress.recovery, done.count == 1 else {
            return .doneToday(second: nil)
        }
        let unlock = done[0].date.addingTimeInterval(JourneyProgress.recoveryMinimumInterval)
        return .doneToday(second: SecondWorkout(workout: next, recovery: recovery, availableFrom: unlock))
    }

    // MARK: Ações

    /// Valida e guarda um plano novo. Ele vira a versão em uso; as anteriores
    /// e o histórico ficam guardados.
    @discardableResult
    func importPlan(_ fileData: Data, fileName: String?) -> Result<PlanVersion, PlanValidator.Failure> {
        switch PlanValidator.validate(fileData, catalog: catalog) {
        case .failure(let failure):
            feedback.error()
            return .failure(failure)
        case .success(let plan):
            let start = JourneyProgress.firstTrainingDay(from: today, data: data, calendar: calendar)
            let version = PlanVersion(id: UUID(), uploadedAt: now, startDay: start, plan: plan, fileName: fileName)
            data.versions.append(version)
            feedback.success()
            return .success(version)
        }
    }

    /// Plano de exemplo que acompanha o app, para experimentar sem ter um plano.
    @discardableResult
    func importSamplePlan() -> Result<PlanVersion, PlanValidator.Failure> {
        guard let url = Bundle.main.url(forResource: "SamplePlan", withExtension: "json"),
              let fileData = try? Data(contentsOf: url) else {
            return .failure(.unreadable("O plano de exemplo não está no app."))
        }
        return importPlan(fileData, fileName: "Plano de exemplo")
    }

    /// Registra um treino concluído agora.
    func recordCompletion(of workout: WorkoutRef) {
        let date = now
        data.completions.append(Completion(
            id: UUID(), date: date, day: Day(date, calendar: calendar), versionID: workout.versionID,
            phaseIndex: workout.phaseIndex, phaseName: workout.phaseName,
            position: workout.position, workoutName: workout.workoutName))
    }

    /// Novos dias de descanso, valendo a partir de hoje.
    func setRestWeekdays(_ weekdays: Set<Int>) {
        guard weekdays.count < 7 else { return }
        data.restDaysChanges.removeAll { $0.from == today }
        data.restDaysChanges.append(RestDaysChange(from: today, weekdays: weekdays))
    }

    func setPreferences(_ preferences: Preferences) {
        data.preferences = preferences
    }

    /// Apaga planos, histórico e ajustes deste aparelho.
    func eraseAllData() {
        data = StoredData()
    }
}

/// O que a aba Treino mostra.
enum TodayState: Equatable {
    case noPlan
    case planFinished
    case restDay(next: WorkoutRef)
    case ready(WorkoutRef, recovery: RecoveryWindow?)
    case doneToday(second: SecondWorkout?)
}

/// Segundo treino do dia, para recuperar a sequência.
struct SecondWorkout: Equatable {
    let workout: WorkoutRef
    let recovery: RecoveryWindow
    let availableFrom: Date
}

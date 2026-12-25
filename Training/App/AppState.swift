import Foundation
import Observation

/// Estado central do aplicativo. As telas leem e alteram o estado por aqui,
/// para que navegação, fluxo e dados fiquem em um único lugar.
@MainActor
@Observable
final class AppState {
    var selectedTab: AppTab
    private(set) var isShowingSplash: Bool

    // MARK: Jornada
    // Enquanto não há upload, persistência nem Perfil, estes dados vêm de
    // `SampleData` e servem só para dar forma à tela.

    let calendar: Calendar
    let today: Day
    var plan: TrainingPlan
    var planStart: Day
    var restWeekdays: Set<Int>
    var completedDays: Set<Day>
    var freezesAvailable: Int
    let freezesPerWeek = 3

    init(selectedTab: AppTab = .journey,
         isShowingSplash: Bool = true,
         now: Date = .now,
         calendar: Calendar = .current) {
        self.selectedTab = selectedTab
        self.isShowingSplash = isShowingSplash
        self.calendar = calendar
        let today = Day(now, calendar: calendar)
        self.today = today
        let start = today.adding(days: -SampleData.daysSinceStart, calendar: calendar)
        self.plan = SampleData.plan
        self.planStart = start
        self.restWeekdays = SampleData.restWeekdays
        self.completedDays = SampleData.completedDays(start: start, today: today, calendar: calendar)
        self.freezesAvailable = SampleData.freezesAvailable
    }

    func finishSplash() {
        isShowingSplash = false
    }

    /// O mês atual e os onze seguintes.
    var journeyMonths: [Month] {
        let first = Month(today)
        return (0..<12).map { first.adding(months: $0) }
    }

    var journeySchedule: JourneySchedule {
        let lastMonth = journeyMonths.last!
        let end = lastMonth.days(in: calendar).last!
        return JourneySchedule(plan: plan, start: planStart, today: today,
                               completed: completedDays, restWeekdays: restWeekdays,
                               through: end, calendar: calendar)
    }
}

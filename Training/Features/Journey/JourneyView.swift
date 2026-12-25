import SwiftUI

/// Jornada: header com streak, treinador e congelamentos, e o calendário
/// vertical do mês atual e dos onze seguintes, com as fases em blocos de cor.
/// Os dados ainda são de exemplo (veja `SampleData`).
struct JourneyView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        let schedule = appState.journeySchedule

        ScrollView {
            LazyVStack(alignment: .leading, spacing: 32) {
                ForEach(appState.journeyMonths) { month in
                    MonthCalendarView(month: month,
                                      statuses: schedule.statuses,
                                      today: appState.today,
                                      calendar: appState.calendar)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            JourneyHeader(streak: schedule.streak,
                          freezesAvailable: appState.freezesAvailable,
                          freezesTotal: appState.freezesPerWeek)
        }
        .background(Theme.background)
    }
}

#Preview {
    JourneyView()
        .environment(AppState(isShowingSplash: false))
}

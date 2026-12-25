import SwiftUI

/// Jornada: header com sequência, treinador e congelamentos, e o calendário
/// vertical do mês atual e dos onze seguintes, com as fases em blocos de cor.
struct JourneyView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let progress = appState.progress

        ScrollView {
            LazyVStack(alignment: .leading, spacing: 32) {
                if appState.data.currentVersion == nil {
                    noPlanCard
                }
                ForEach(appState.journeyMonths) { month in
                    MonthCalendarView(month: month,
                                      statuses: progress.statuses,
                                      today: appState.today,
                                      calendar: appState.calendar)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            JourneyHeader(streak: progress.streak,
                          freezesAvailable: progress.freezesLeftThisWeek,
                          freezesTotal: JourneyProgress.freezesPerWeek,
                          recovery: progress.recovery,
                          calendar: appState.calendar)
        }
        .background(Theme.background)
    }

    private var noPlanCard: some View {
        MessageCard(symbol: "map.fill", title: "Sua jornada começa com um plano",
                    text: "Envie um plano de treino no Perfil, ou use o plano de exemplo para ver como fica.") {
            Button("Usar plano de exemplo") {
                appState.importSamplePlan()
            }
            .buttonStyle(PrimaryButtonStyle())
            Button("Ir para o Perfil") {
                appState.feedback.selection()
                withAnimation(Motion.animation(Motion.glide, reduceMotion: reduceMotion)) {
                    appState.selectedTab = .profile
                }
            }
            .buttonStyle(SecondaryButtonStyle())
        }
    }
}

#Preview {
    JourneyView()
        .environment(AppState(isShowingSplash: false))
}

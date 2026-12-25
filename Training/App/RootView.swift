import SwiftUI

struct RootView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Tempo que a splash fica visível antes de sair.
    static let splashDuration: Duration = .milliseconds(1200)

    var body: some View {
        @Bindable var appState = appState

        ZStack {
            TabView(selection: $appState.selectedTab) {
                ForEach(AppTab.allCases) { tab in
                    screen(for: tab)
                        .tabItem { Label(tab.title, systemImage: tab.systemImage) }
                        .tag(tab)
                }
            }

            if appState.isShowingSplash {
                SplashView()
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .task {
            // A espera roda uma vez, na raiz. Mesmo se for cancelada,
            // a splash sai, para o app nunca ficar preso nela.
            if appState.isShowingSplash {
                try? await Task.sleep(for: Self.splashDuration)
            }
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.35)) {
                appState.finishSplash()
            }
        }
    }

    @ViewBuilder
    private func screen(for tab: AppTab) -> some View {
        switch tab {
        case .journey: JourneyView()
        case .workout: WorkoutView()
        case .profile: ProfileView()
        }
    }
}

#Preview {
    RootView()
        .environment(AppState(isShowingSplash: false))
}

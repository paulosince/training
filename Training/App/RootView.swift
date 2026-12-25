import SwiftUI

struct RootView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase

    /// Tempo que a splash fica visível antes de sair.
    static let splashDuration: Duration = .milliseconds(1200)

    var body: some View {
        @Bindable var appState = appState

        ZStack {
            TabPager(selection: $appState.selectedTab) { tab in
                screen(for: tab)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                AppTabBar(selection: $appState.selectedTab)
            }

            if appState.isShowingSplash {
                SplashView()
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { appState.refresh() }
        }
        .task {
            // A espera roda uma vez, na raiz. Mesmo se for cancelada,
            // a splash sai, para o app nunca ficar preso nela.
            if appState.isShowingSplash {
                try? await Task.sleep(for: Self.splashDuration)
            }
            withAnimation(Motion.animation(Motion.fade, reduceMotion: reduceMotion)) {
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

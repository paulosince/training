import SwiftUI

struct RootView: View {
    @Environment(AppState.self) private var appState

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

import SwiftUI

/// Continuação da tela de lançamento do sistema: mostra a capivara,
/// faz uma entrada suave e some, revelando as abas.
/// Com "Reduzir movimento" ativo, não há animação de escala.
struct SplashView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    /// Tempo que a capivara fica visível antes de sair.
    static let duration: Duration = .milliseconds(1200)

    var body: some View {
        ZStack {
            Theme.launchBackground.ignoresSafeArea()

            Theme.capybara
                .resizable()
                .scaledToFit()
                .frame(width: 200, height: 200)
                .scaleEffect(reduceMotion || appeared ? 1 : 0.92)
                .accessibilityLabel("Capivara treinadora")
        }
        .task {
            if !reduceMotion {
                withAnimation(.spring(duration: 0.6, bounce: 0.35)) { appeared = true }
            }
            try? await Task.sleep(for: Self.duration)
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.35)) {
                appState.finishSplash()
            }
        }
    }
}

#Preview {
    SplashView()
        .environment(AppState())
}

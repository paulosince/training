import SwiftUI

/// Continuação da tela de lançamento do sistema: mostra a capivara com uma
/// entrada suave. Quem decide quando a splash sai é a `RootView`, para que a
/// saída não dependa do ciclo de vida desta view.
/// Com "Reduzir movimento" ativo, não há animação de escala.
struct SplashView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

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
        .accessibilityIdentifier("splash")
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.spring(duration: 0.6, bounce: 0.35)) { appeared = true }
        }
    }
}

#Preview {
    SplashView()
}

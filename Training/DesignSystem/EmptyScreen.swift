import SwiftUI

/// Tela vazia usada enquanto o conteúdo de cada aba não é implementado.
/// Quando há título, ele aparece na barra de navegação; a Jornada não tem
/// título fixo, porque o header dela será dinâmico.
struct EmptyScreen: View {
    let title: String?
    let accessibilityName: String

    var body: some View {
        NavigationStack {
            Theme.background
                .ignoresSafeArea(edges: .top)
                .accessibilityElement()
                .accessibilityLabel(accessibilityName)
                .navigationTitle(title ?? "")
                .toolbar(title == nil ? .hidden : .automatic, for: .navigationBar)
        }
    }
}

#Preview {
    EmptyScreen(title: "Treino", accessibilityName: "Treino")
}

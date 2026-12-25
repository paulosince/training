import SwiftUI

/// Mostra as telas das abas como páginas: dá para arrastar o dedo para o
/// lado para trocar de aba, e um toque na barra desliza até a aba escolhida.
/// As três telas continuam vivas, então cada uma guarda o próprio estado.
struct TabPager<Content: View>: View {
    @Binding var selection: AppTab
    @ViewBuilder let content: (AppTab) -> Content

    var body: some View {
        TabView(selection: $selection) {
            ForEach(AppTab.allCases) { tab in
                content(tab).tag(tab)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
    }
}

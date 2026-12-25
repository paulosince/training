import SwiftUI

/// Barra de abas própria do app. O `TabView` do sistema troca as telas sem
/// animação; com uma barra própria, a troca desliza na direção da aba.
/// Com "Reduzir movimento" ativo, a troca é imediata, sem deslize.
struct AppTabBar: View {
    @Binding var selection: AppTab
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(AppState.self) private var appState

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { tab in
                button(for: tab)
            }
        }
        .padding(.top, 6)
        .padding(.bottom, 2)
        .background(.bar, ignoresSafeAreaEdges: .bottom)
        .overlay(alignment: .top) { Divider() }
        .onChange(of: selection) { appState.feedback.selection() }
    }

    private func button(for tab: AppTab) -> some View {
        let isSelected = tab == selection
        return Button {
            withAnimation(reduceMotion ? nil : Motion.glide) {
                selection = tab
            }
        } label: {
            VStack(spacing: 3) {
                Image(systemName: tab.systemImage)
                    .font(.system(size: 22))
                    .frame(height: 26)
                Text(tab.title)
                    .font(.caption2.weight(.medium))
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .foregroundStyle(isSelected ? Color.accentColor : Color.secondary)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.title)
        .accessibilityIdentifier("tab.\(tab.rawValue)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    AppTabBar(selection: .constant(.workout))
        .environment(AppState(isShowingSplash: false))
}

import Observation

/// Estado central do aplicativo. As telas leem e alteram o estado por aqui,
/// para que navegação e fluxo fiquem em um único lugar.
@MainActor
@Observable
final class AppState {
    var selectedTab: AppTab
    private(set) var isShowingSplash: Bool

    init(selectedTab: AppTab = .journey, isShowingSplash: Bool = true) {
        self.selectedTab = selectedTab
        self.isShowingSplash = isShowingSplash
    }

    func finishSplash() {
        isShowingSplash = false
    }
}

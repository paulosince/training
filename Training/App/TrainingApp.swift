import SwiftUI

@main
struct TrainingApp: App {
    @State private var appState = AppState.forLaunch()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appState)
        }
    }
}

extension AppState {
    /// Os testes de interface passam `-uiTesting` para começar com os dados
    /// vazios e só na memória, e `-loadSamplePlan` para já ter um plano.
    static func forLaunch() -> AppState {
        let arguments = ProcessInfo.processInfo.arguments
        let testing = arguments.contains("-uiTesting")
        let state = AppState(store: testing ? .inMemory : .onDevice)
        if arguments.contains("-loadSamplePlan") {
            state.importSamplePlan()
        }
        return state
    }
}

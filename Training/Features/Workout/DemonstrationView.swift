import RiveRuntime
import SwiftUI

/// Demonstração do exercício em loop. Quando o `.riv` do catálogo está no app,
/// toca pelo runtime do Rive; senão mostra um substituto provisório.
/// As demonstrações precisam de revisão técnica antes do uso real.
struct DemonstrationView: View {
    let entry: ExerciseCatalog.Entry?
    let resting: Bool

    var body: some View {
        if !resting, let entry, Self.hasRiveFile(for: entry) {
            RiveDemonstration(resourceName: entry.demonstrationResourceName)
                .id(entry.code)
                .accessibilityLabel("Demonstração: \(entry.name)")
        } else {
            ProvisionalDemonstration(resting: resting)
        }
    }

    static func hasRiveFile(for entry: ExerciseCatalog.Entry) -> Bool {
        Bundle.main.url(forResource: entry.demonstrationResourceName, withExtension: "riv") != nil
    }
}

private struct RiveDemonstration: View {
    @StateObject private var model: RiveViewModel

    init(resourceName: String) {
        _model = StateObject(wrappedValue: RiveViewModel(fileName: resourceName))
    }

    var body: some View {
        model.view()
    }
}

/// Substituto provisório: a capivara se exercitando (ou descansando), sem
/// mostrar técnica de exercício, até existir o `.riv` revisado.
private struct ProvisionalDemonstration: View {
    let resting: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var up = false

    var body: some View {
        VStack(spacing: 12) {
            ZStack(alignment: .topTrailing) {
                Theme.capybara
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 240, maxHeight: 240)
                    .scaleEffect(resting ? 0.92 : 1)
                    .rotationEffect(.degrees(resting ? -5 : 0))
                    .offset(y: animating && up ? -10 : 0)
                if resting {
                    Image(systemName: "moon.zzz.fill")
                        .font(.system(size: 34, weight: .semibold))
                        .foregroundStyle(.indigo.opacity(0.7))
                        .offset(x: 6, y: -6)
                        .transition(.opacity)
                }
            }
            Text("Demonstração provisória")
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(resting ? "Capivara descansando" : "Capivara se exercitando. Demonstração provisória.")
        .onAppear { startBobbing() }
        .onChange(of: resting) { startBobbing() }
    }

    private var animating: Bool { !resting && !reduceMotion }

    private func startBobbing() {
        up = false
        guard animating else { return }
        withAnimation(.easeInOut(duration: 0.55).repeatForever(autoreverses: true)) { up = true }
    }
}

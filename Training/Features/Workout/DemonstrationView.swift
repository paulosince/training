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

/// Substituto provisório: a capivara parada, com um anel que pulsa no ritmo do
/// exercício, sem mostrar técnica e sem animar a personagem (a referência
/// ainda não foi aprovada), até existir o `.riv` revisado.
private struct ProvisionalDemonstration: View {
    let resting: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse = false

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .stroke(Color.accentColor.opacity(resting ? 0.15 : 0.35), lineWidth: 6)
                    .frame(width: 250, height: 250)
                    .scaleEffect(animating && pulse ? 1.06 : 0.96)
                    .opacity(animating && pulse ? 0.4 : 1)
                Theme.capybara
                    .resizable()
                    .scaledToFit()
                    .frame(width: 220, height: 220)
                    .saturation(resting ? 0.6 : 1)
                if resting {
                    Image(systemName: "moon.zzz.fill")
                        .font(.system(size: 34, weight: .semibold))
                        .foregroundStyle(.indigo.opacity(0.75))
                        .offset(x: 95, y: -95)
                        .transition(.opacity)
                }
            }
            Text("Demonstração provisória")
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(resting ? "Descanso" : "Demonstração provisória do exercício")
        .onAppear { startPulse() }
        .onChange(of: resting) { startPulse() }
    }

    private var animating: Bool { !resting && !reduceMotion }

    private func startPulse() {
        pulse = false
        guard animating else { return }
        withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) { pulse = true }
    }
}

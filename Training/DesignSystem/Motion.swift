import SwiftUI

/// Curvas e durações do app, num lugar só, para todas as telas se moverem do
/// mesmo jeito. Com "Reduzir movimento", nada desliza ou salta: as trocas
/// viram esmaecimentos curtos.
enum Motion {
    /// Resposta rápida a um toque (botões, seleção).
    static let snappy = Animation.spring(response: 0.32, dampingFraction: 0.82)
    /// Movimento principal: troca de aba, troca de etapa do treino.
    static let glide = Animation.timingCurve(0.32, 0.72, 0.0, 1.0, duration: 0.42)
    /// Entrada com um pouco de vida: capivara, conquistas.
    static let bouncy = Animation.spring(response: 0.5, dampingFraction: 0.62)
    /// Aparecer e sumir.
    static let fade = Animation.timingCurve(0.2, 0.0, 0.0, 1.0, duration: 0.28)
    /// Usada no lugar de qualquer movimento quando "Reduzir movimento" está ligado.
    static let reduced = Animation.easeInOut(duration: 0.2)

    /// A curva certa conforme "Reduzir movimento".
    static func animation(_ animation: Animation, reduceMotion: Bool) -> Animation {
        reduceMotion ? reduced : animation
    }

    /// Transição de entrada e saída de conteúdo que avança (próxima etapa,
    /// próximo exercício). Com "Reduzir movimento", só esmaece.
    static func advance(reduceMotion: Bool) -> AnyTransition {
        guard !reduceMotion else { return .opacity }
        return .asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal: .move(edge: .leading).combined(with: .opacity))
    }

    /// Botões que afundam de leve ao toque.
    struct PressStyle: ButtonStyle {
        @Environment(\.accessibilityReduceMotion) private var reduceMotion

        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .scaleEffect(configuration.isPressed && !reduceMotion ? 0.94 : 1)
                .opacity(configuration.isPressed ? 0.85 : 1)
                .animation(Motion.animation(Motion.snappy, reduceMotion: reduceMotion), value: configuration.isPressed)
        }
    }
}

extension ButtonStyle where Self == Motion.PressStyle {
    static var press: Motion.PressStyle { Motion.PressStyle() }
}

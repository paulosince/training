import AudioToolbox
import UIKit

/// Vibrações e sons do app, num lugar só. Obedece às preferências do Perfil.
/// Os sons são sons do sistema, provisórios até existir uma identidade sonora.
@MainActor
final class Feedback {
    var preferences: () -> Preferences

    init(preferences: @escaping () -> Preferences) {
        self.preferences = preferences
    }

    private let light = UIImpactFeedbackGenerator(style: .light)
    private let rigid = UIImpactFeedbackGenerator(style: .rigid)
    private let selectionGenerator = UISelectionFeedbackGenerator()
    private let notification = UINotificationFeedbackGenerator()

    private enum SystemSound {
        static let tick: SystemSoundID = 1104
        static let go: SystemSoundID = 1103
        static let done: SystemSoundID = 1025
    }

    /// Toque comum em botão.
    func tap() {
        guard preferences().haptics else { return }
        light.impactOccurred()
    }

    /// Mudança de seleção (aba, dia de descanso, opção).
    func selection() {
        guard preferences().haptics else { return }
        selectionGenerator.selectionChanged()
    }

    /// Cada um dos segundos finais do cronômetro.
    func countdownTick() {
        if preferences().haptics { rigid.impactOccurred(intensity: 0.7) }
        if preferences().sound { AudioServicesPlaySystemSound(SystemSound.tick) }
    }

    /// Troca de etapa: começou um exercício ou um descanso.
    func stepChanged() {
        if preferences().haptics { rigid.impactOccurred() }
        if preferences().sound { AudioServicesPlaySystemSound(SystemSound.go) }
    }

    /// Treino concluído, plano aceito.
    func success() {
        if preferences().haptics { notification.notificationOccurred(.success) }
        if preferences().sound { AudioServicesPlaySystemSound(SystemSound.done) }
    }

    /// Algo não deu certo (plano recusado).
    func error() {
        guard preferences().haptics else { return }
        notification.notificationOccurred(.error)
    }

    /// Prepara o motor de vibração antes de uma sequência de toques.
    func prepare() {
        rigid.prepare()
        light.prepare()
    }
}

import Foundation
import Observation

/// Máquina de estados da execução do treino (PRODUCT.md, seção 4).
/// O tempo é calculado a partir de datas, então pausar, bloquear a tela ou
/// sair e voltar ao app não atrapalha o cronômetro.
@MainActor
@Observable
final class WorkoutEngine {
    enum Phase: Equatable {
        /// Antes de começar: a demonstração já aparece.
        case ready
        case running
        case paused
        case finished
    }

    enum Cue: Equatable {
        /// Um dos segundos finais do cronômetro.
        case tick
        /// Começou uma etapa nova enquanto o treino corria.
        case stepChanged
        case finished
    }

    /// Quantos segundos finais têm sinal de som e vibração.
    static let finalSeconds = 3

    let steps: [WorkoutStep]
    private(set) var index = 0
    private(set) var phase: Phase = .ready
    /// Segundos que faltam na etapa por tempo.
    private(set) var remaining: TimeInterval = 0

    var onCue: ((Cue) -> Void)?

    private var endDate: Date?
    private var lastCuedSecond: Int?

    init(steps: [WorkoutStep]) {
        self.steps = steps
        self.remaining = TimeInterval(steps.first?.duration ?? 0)
        if steps.isEmpty { phase = .finished }
    }

    var current: WorkoutStep? { steps.indices.contains(index) ? steps[index] : nil }

    var isTimed: Bool { current?.duration != nil }

    /// O próximo exercício depois da etapa atual.
    var nextExercise: ExerciseStep? {
        steps.dropFirst(index + 1).lazy.compactMap(\.exercise).first
    }

    /// Exercício mostrado na tela: o atual ou, num descanso, o próximo.
    var displayedExercise: ExerciseStep? { current?.exercise ?? nextExercise }

    /// Progresso de 0 a 1 no treino inteiro.
    var progress: Double {
        guard !steps.isEmpty else { return 1 }
        return phase == .finished ? 1 : Double(index) / Double(steps.count)
    }

    func start(now: Date) {
        guard phase == .ready else { return }
        phase = .running
        beginTimer(now: now)
        onCue?(.stepChanged)
    }

    func pause(now: Date) {
        guard phase == .running else { return }
        if let endDate { remaining = max(0, endDate.timeIntervalSince(now)) }
        endDate = nil
        phase = .paused
    }

    func resume(now: Date) {
        guard phase == .paused else { return }
        phase = .running
        beginTimer(now: now)
    }

    /// Volta a etapa atual ao começo.
    func restartStep(now: Date) {
        guard phase != .finished else { return }
        remaining = TimeInterval(current?.duration ?? 0)
        lastCuedSecond = nil
        endDate = nil
        if phase == .running { beginTimer(now: now) }
    }

    /// Vai para a próxima etapa (também conclui uma série por repetições).
    func advance(now: Date) {
        guard phase != .finished else { return }
        guard index + 1 < steps.count else {
            index = steps.count
            endDate = nil
            phase = .finished
            onCue?(.finished)
            return
        }
        index += 1
        remaining = TimeInterval(current?.duration ?? 0)
        lastCuedSecond = nil
        endDate = nil
        if phase == .running {
            beginTimer(now: now)
            onCue?(.stepChanged)
        }
    }

    /// Chamado várias vezes por segundo enquanto a tela está aberta.
    func tick(now: Date) {
        guard phase == .running, let endDate else { return }
        remaining = max(0, endDate.timeIntervalSince(now))
        let second = Int(remaining.rounded(.up))
        if second >= 1, second <= Self.finalSeconds, second != lastCuedSecond {
            lastCuedSecond = second
            onCue?(.tick)
        }
        if remaining <= 0 { advance(now: now) }
    }

    private func beginTimer(now: Date) {
        guard isTimed else { endDate = nil; return }
        if remaining <= 0 { remaining = TimeInterval(current?.duration ?? 0) }
        endDate = now.addingTimeInterval(remaining)
    }
}

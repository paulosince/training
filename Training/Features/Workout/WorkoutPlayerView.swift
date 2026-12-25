import SwiftUI
import UIKit

/// Execução do treino (PRODUCT.md, seção 4): uma tela só, sem barra de abas,
/// com a demonstração ocupando a maior parte, o cronômetro ou as repetições,
/// e os controles Reiniciar, Iniciar/Pausar/Continuar e Avançar.
struct WorkoutPlayerView: View {
    let workout: WorkoutRef

    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var engine: WorkoutEngine?
    @State private var confirmingExit = false
    @State private var recorded = false

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            if let engine {
                if engine.phase == .finished {
                    FinishedView(workoutName: workout.workoutName, streak: appState.progress.streak) {
                        dismiss()
                    }
                    .transition(reduceMotion ? .opacity : .scale(scale: 0.9).combined(with: .opacity))
                } else {
                    PlayerContent(engine: engine, workout: workout, onClose: close)
                        .transition(.opacity)
                }
            }
        }
        .animation(Motion.animation(Motion.bouncy, reduceMotion: reduceMotion), value: engine?.phase)
        .onAppear(perform: setUp)
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(100))
                engine?.tick(now: .now)
            }
        }
        .onChange(of: engine?.phase) { _, phase in
            if phase == .finished, !recorded {
                recorded = true
                appState.recordCompletion(of: workout)
            }
        }
        .confirmationDialog("Sair do treino?", isPresented: $confirmingExit, titleVisibility: .visible) {
            Button("Sair sem salvar", role: .destructive) { dismiss() }
            Button("Continuar treinando", role: .cancel) {}
        } message: {
            Text("Este treino só conta quando chega ao fim.")
        }
    }

    private func setUp() {
        guard engine == nil else { return }
        let engine = WorkoutEngine(steps: WorkoutSteps.build(workout.workout, catalog: appState.catalog))
        let feedback = appState.feedback
        feedback.prepare()
        engine.onCue = { cue in
            switch cue {
            case .tick: feedback.countdownTick()
            case .stepChanged: feedback.stepChanged()
            case .finished: feedback.success()
            }
        }
        self.engine = engine
        UIApplication.shared.isIdleTimerDisabled = true
    }

    private func close() {
        appState.feedback.tap()
        if engine?.phase == .ready { dismiss() } else {
            engine?.pause(now: .now)
            confirmingExit = true
        }
    }
}

private struct PlayerContent: View {
    let engine: WorkoutEngine
    let workout: WorkoutRef
    let onClose: () -> Void

    @Environment(AppState.self) private var appState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var step: WorkoutStep? { engine.current }
    private var exercise: ExerciseStep? { engine.displayedExercise }
    private var isResting: Bool { if case .rest = step?.kind { return true } else { return false } }
    private var tint: Color { PhasePalette.vibrant(workout.phaseIndex) }

    var body: some View {
        VStack(spacing: 14) {
            topBar
            header
                .id(step?.id)
                .transition(Motion.advance(reduceMotion: reduceMotion))

            DemonstrationView(entry: exercise?.entry, resting: isResting)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            metric
            nextUp
            controls
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
        .animation(Motion.animation(Motion.glide, reduceMotion: reduceMotion), value: engine.index)
    }

    private var topBar: some View {
        VStack(spacing: 10) {
            HStack {
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.headline)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(Color(.secondarySystemBackground)))
                }
                .buttonStyle(.press)
                .accessibilityLabel("Sair do treino")
                Spacer()
                Text(workout.workoutName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Color.clear.frame(width: 44, height: 44)
            }
            ProgressView(value: engine.progress)
                .tint(tint)
                .animation(Motion.animation(Motion.glide, reduceMotion: reduceMotion), value: engine.progress)
                .accessibilityLabel("Progresso do treino")
        }
    }

    private var header: some View {
        VStack(spacing: 4) {
            Text(isResting ? "Descanso" : (exercise?.entry.name ?? ""))
                .font(.largeTitle.weight(.bold))
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.7)
                .lineLimit(2)
            Text(subtitle)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private var subtitle: String {
        if case .rest(let rest) = step?.kind {
            return rest.betweenRounds ? "Entre voltas" : "Entre séries"
        }
        guard let exercise else { return "" }
        var parts = ["Exercício \(exercise.exerciseNumber) de \(exercise.exerciseCount)"]
        if exercise.sets > 1 { parts.append("Série \(exercise.set) de \(exercise.sets)") }
        if exercise.rounds > 1 { parts.append("Volta \(exercise.round) de \(exercise.rounds)") }
        return parts.joined(separator: " · ")
    }

    @ViewBuilder
    private var metric: some View {
        if let duration = step?.duration {
            let seconds = engine.phase == .ready ? duration : Int(engine.remaining.rounded(.up))
            Text(Self.clock(seconds))
                .font(.system(size: 72, weight: .heavy, design: .rounded))
                .monospacedDigit()
                .contentTransition(reduceMotion ? .identity : .numericText(countsDown: true))
                .animation(Motion.animation(Motion.snappy, reduceMotion: reduceMotion), value: seconds)
                .foregroundStyle(seconds <= WorkoutEngine.finalSeconds && engine.phase == .running ? tint : .primary)
                .accessibilityLabel("\(seconds) segundos")
        } else if case .repetitions(let reps) = step?.exercise?.target {
            VStack(spacing: 0) {
                Text("\(reps)")
                    .font(.system(size: 72, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                Text("repetições")
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)
        }
    }

    @ViewBuilder
    private var nextUp: some View {
        if let next = engine.nextExercise {
            Text(isResting ? "Prepare-se: \(next.entry.name)" : "A seguir: \(next.entry.name)")
                .font(.footnote.weight(.medium))
                .foregroundStyle(.secondary)
        } else {
            Text("Último exercício")
                .font(.footnote.weight(.medium))
                .foregroundStyle(.secondary)
        }
    }

    private var controls: some View {
        HStack(spacing: 22) {
            roundButton("arrow.counterclockwise", label: "Reiniciar etapa") {
                engine.restartStep(now: .now)
            }
            mainButton
            roundButton("forward.end.fill", label: "Avançar") {
                engine.advance(now: .now)
            }
        }
        .padding(.top, 4)
    }

    private var mainButton: some View {
        let (title, symbol) = mainAction
        return Button {
            appState.feedback.tap()
            let now = Date.now
            switch engine.phase {
            case .ready: engine.start(now: now)
            case .paused: engine.resume(now: now)
            case .running: engine.isTimed ? engine.pause(now: now) : engine.advance(now: now)
            case .finished: break
            }
        } label: {
            Label(title, systemImage: symbol)
                .font(.headline)
                .foregroundStyle(.white)
                .frame(minWidth: 170, minHeight: 60)
                .padding(.horizontal, 8)
                .background(Capsule().fill(tint))
                .contentTransition(.symbolEffect(.replace))
        }
        .buttonStyle(.press)
        .accessibilityIdentifier("mainControl")
    }

    private var mainAction: (String, String) {
        switch engine.phase {
        case .ready: ("Iniciar", "play.fill")
        case .paused: ("Continuar", "play.fill")
        case .running: engine.isTimed ? ("Pausar", "pause.fill") : ("Concluir série", "checkmark")
        case .finished: ("Concluído", "checkmark")
        }
    }

    private func roundButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button {
            appState.feedback.tap()
            action()
        } label: {
            Image(systemName: symbol)
                .font(.title3.weight(.semibold))
                .frame(width: 56, height: 56)
                .background(Circle().fill(Color(.secondarySystemBackground)))
        }
        .buttonStyle(.press)
        .accessibilityLabel(label)
    }

    static func clock(_ seconds: Int) -> String {
        String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}

/// Fim do treino: a capivara comemora e a sequência aparece atualizada.
private struct FinishedView: View {
    let workoutName: String
    let streak: Int
    let onDone: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Theme.capybara
                .resizable()
                .scaledToFit()
                .frame(width: 220, height: 220)
                .scaleEffect(shown || reduceMotion ? 1 : 0.6)
                .rotationEffect(.degrees(shown || reduceMotion ? 0 : -8))
                .accessibilityHidden(true)
            Text("Treino concluído!")
                .font(.largeTitle.weight(.heavy))
            Text(workoutName)
                .font(.headline)
                .foregroundStyle(.secondary)
            Label("\(streak) \(streak == 1 ? "treino seguido" : "treinos seguidos")", systemImage: "flame.fill")
                .font(.title3.weight(.bold))
                .foregroundStyle(.orange)
                .opacity(shown ? 1 : 0)
            Spacer()
            Button("Voltar", action: onDone)
                .buttonStyle(PrimaryButtonStyle())
                .accessibilityIdentifier("finishedDone")
        }
        .padding(24)
        .onAppear {
            withAnimation(Motion.animation(Motion.bouncy, reduceMotion: reduceMotion).delay(0.1)) { shown = true }
        }
    }
}

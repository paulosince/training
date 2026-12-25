import SwiftUI

/// Aba Treino: o treino de hoje, pronto para começar.
struct WorkoutView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var playing: WorkoutRef?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    content
                }
                .padding(20)
                .frame(maxWidth: .infinity)
                .animation(Motion.animation(Motion.glide, reduceMotion: reduceMotion), value: appState.todayState)
            }
            .background(Theme.background)
            .navigationTitle(AppTab.workout.title)
        }
        .fullScreenCover(item: $playing) { workout in
            WorkoutPlayerView(workout: workout)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch appState.todayState {
        case .noPlan:
            MessageCard(symbol: "doc.badge.plus",
                        title: "Nenhum plano ainda",
                        text: "Peça a uma IA um plano no formato do Training e envie o arquivo no Perfil. Para experimentar, use o plano de exemplo.") {
                Button("Ir para o Perfil") { go(to: .profile) }
                    .buttonStyle(PrimaryButtonStyle())
                Button("Usar plano de exemplo") {
                    appState.importSamplePlan()
                }
                .buttonStyle(SecondaryButtonStyle())
            }

        case .planFinished:
            MessageCard(symbol: "trophy.fill", title: "Plano concluído",
                        text: "Você terminou todos os treinos do plano. Envie um plano novo no Perfil para continuar.") {
                Button("Ir para o Perfil") { go(to: .profile) }
                    .buttonStyle(PrimaryButtonStyle())
            }

        case .restDay(let next):
            MessageCard(symbol: "moon.zzz.fill", title: "Hoje é dia de descanso",
                        text: "O próximo treino é \(next.workoutName), da \(next.phaseName).") { EmptyView() }

        case .ready(let workout, let recovery):
            if let recovery {
                RecoveryBanner(recovery: recovery, calendar: appState.calendar)
            }
            WorkoutCard(workout: workout, catalog: appState.catalog)
            Button {
                appState.feedback.tap()
                playing = workout
            } label: {
                Label("Começar treino", systemImage: "play.fill")
            }
            .buttonStyle(PrimaryButtonStyle())
            .accessibilityIdentifier("startWorkout")

        case .doneToday(let second):
            MessageCard(symbol: "checkmark.seal.fill", title: "Treino de hoje feito",
                        text: "Sequência: \(appState.progress.streak) \(appState.progress.streak == 1 ? "treino" : "treinos").") { EmptyView() }
            if let second {
                secondWorkout(second)
            }
        }
    }

    @ViewBuilder
    private func secondWorkout(_ second: SecondWorkout) -> some View {
        RecoveryBanner(recovery: second.recovery, calendar: appState.calendar)
        if appState.now >= second.availableFrom {
            WorkoutCard(workout: second.workout, catalog: appState.catalog)
            Button {
                appState.feedback.tap()
                playing = second.workout
            } label: {
                Label("Começar segundo treino", systemImage: "play.fill")
            }
            .buttonStyle(PrimaryButtonStyle())
        } else {
            Text("O segundo treino fica disponível às \(second.availableFrom.formatted(date: .omitted, time: .shortened)), 4 horas depois do primeiro.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private func go(to tab: AppTab) {
        appState.feedback.selection()
        withAnimation(Motion.animation(Motion.glide, reduceMotion: reduceMotion)) {
            appState.selectedTab = tab
        }
    }
}

/// Resumo de um treino: fase, nome e exercícios.
struct WorkoutCard: View {
    let workout: WorkoutRef
    let catalog: ExerciseCatalog

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 6) {
                Circle().fill(PhasePalette.vibrant(workout.phaseIndex)).frame(width: 8, height: 8)
                Text("\(workout.phaseName) · treino \(workout.position)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            Text(workout.workoutName)
                .font(.title2.weight(.bold))

            if let rounds = workout.workout.rounds, rounds > 1 {
                Label(roundsText(rounds), systemImage: "repeat")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 10) {
                ForEach(Array(workout.workout.exercises.enumerated()), id: \.offset) { item in
                    HStack {
                        Text(catalog.entry(for: item.element.code)?.name ?? item.element.code)
                            .font(.body.weight(.medium))
                        Spacer()
                        Text(detail(item.element))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(PhasePalette.soft(workout.phaseIndex)))
    }

    private func roundsText(_ rounds: Int) -> String {
        let rest = workout.workout.restBetweenRoundsSeconds.map { ", \($0) s de descanso entre elas" } ?? ""
        return "\(rounds) voltas\(rest)"
    }

    private func detail(_ exercise: TrainingPlan.Exercise) -> String {
        let sets = exercise.sets ?? 1
        let target = exercise.durationSeconds.map { "\($0) s" } ?? "\(exercise.repetitions ?? 0) rep."
        return sets > 1 ? "\(sets) × \(target)" : target
    }
}

/// Aviso da recuperação da sequência.
struct RecoveryBanner: View {
    let recovery: RecoveryWindow
    let calendar: Calendar

    var body: some View {
        Label {
            Text("Faça dois treinos hoje, com 4 horas entre eles, para recuperar sua sequência de \(recovery.lostStreak). Dá até \(recovery.deadline.date(in: calendar).formatted(.dateTime.day().month(.wide))).")
                .font(.subheadline)
        } icon: {
            Image(systemName: "flame.fill").foregroundStyle(.orange)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.orange.opacity(0.14)))
    }
}

/// Cartão de mensagem com a capivara ou um ícone, título, texto e ações.
struct MessageCard<Actions: View>: View {
    let symbol: String
    let title: String
    let text: String
    @ViewBuilder let actions: () -> Actions

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: symbol)
                .font(.system(size: 40, weight: .semibold))
                .foregroundStyle(Color.accentColor)
                .symbolRenderingMode(.hierarchical)
            Text(title)
                .font(.title3.weight(.bold))
                .multilineTextAlignment(.center)
            Text(text)
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            actions()
        }
        .padding(22)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color(.secondarySystemBackground)))
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(Capsule().fill(Color.accentColor))
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.96 : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(Motion.animation(Motion.snappy, reduceMotion: reduceMotion), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Color.accentColor)
            .frame(maxWidth: .infinity, minHeight: 48)
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

#Preview {
    WorkoutView()
        .environment(AppState(isShowingSplash: false))
}

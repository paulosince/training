import SwiftUI

/// Header da Jornada, sem título fixo: streak grande à esquerda, treinador
/// no centro e congelamentos à direita.
/// A capivara ainda é estática; a animação vem depois da aprovação da referência.
struct JourneyHeader: View {
    let streak: Int
    let freezesAvailable: Int
    let freezesTotal: Int
    var recovery: RecoveryWindow? = nil
    var calendar: Calendar = .current

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var bob = false

    var body: some View {
        ZStack {
            HStack(alignment: .center) {
                streakView
                Spacer(minLength: 0)
                FreezeIndicator(available: freezesAvailable, total: freezesTotal)
            }

            Theme.capybara
                .resizable()
                .scaledToFit()
                .frame(width: 92, height: 92)
                .offset(y: bob ? -3 : 3)
                .accessibilityLabel("Capivara treinadora")
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) { bob = true }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(Theme.launchBackground, ignoresSafeAreaEdges: .top)
    }

    private var streakView: some View {
        VStack(alignment: .leading, spacing: -4) {
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Image(systemName: "flame.fill")
                    .font(.title)
                    .foregroundStyle(.orange)
                Text("\(streak)")
                    .font(.system(size: 54, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
            }
            Text(streak == 1 ? "treino seguido" : "treinos seguidos")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)
            if let recovery {
                Text("Recupere \(recovery.lostStreak) até \(recovery.deadline.date(in: calendar).formatted(.dateTime.day().month(.abbreviated)))")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.orange)
                    .padding(.top, 6)
            }
        }
        .contentTransition(.numericText())
        .animation(Motion.animation(Motion.bouncy, reduceMotion: reduceMotion), value: streak)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }
}

extension JourneyHeader {
    fileprivate var accessibilityText: String {
        var text = streak == 1 ? "1 treino seguido" : "\(streak) treinos seguidos"
        if let recovery {
            text += ". Dá para recuperar a sequência de \(recovery.lostStreak) até \(recovery.deadline.date(in: calendar).formatted(.dateTime.day().month(.wide)))"
        }
        return text
    }
}

/// Congelamentos disponíveis na semana. Renovam aos domingos.
struct FreezeIndicator: View {
    let available: Int
    let total: Int

    var body: some View {
        VStack(alignment: .trailing, spacing: 4) {
            HStack(spacing: 3) {
                ForEach(0..<total, id: \.self) { index in
                    Image(systemName: "snowflake")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(index < available ? Color.cyan : Color.secondary.opacity(0.35))
                }
            }
            Text("congelamentos")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(available) de \(total) congelamentos disponíveis nesta semana")
    }
}

#Preview {
    JourneyHeader(streak: 12, freezesAvailable: 2, freezesTotal: 3)
}

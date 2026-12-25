import SwiftUI

/// Um mês do calendário da Jornada. As cores das fases continuam de um mês
/// para o outro, porque as fases não seguem a fronteira dos meses.
struct MonthCalendarView: View {
    let month: Month
    let statuses: [Day: DayStatus]
    let today: Day
    let calendar: Calendar

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

    var body: some View {
        let days = month.days(in: calendar)

        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.title3.weight(.bold))
                .accessibilityAddTraits(.isHeader)

            phaseChips(for: days)

            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(Array(weekdaySymbols.enumerated()), id: \.offset) { item in
                    Text(item.element)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                }
                ForEach(0..<leadingBlanks, id: \.self) { _ in
                    Color.clear.frame(height: 40).accessibilityHidden(true)
                }
                ForEach(days, id: \.self) { day in
                    DayCell(day: day, status: statuses[day], isToday: day == today, calendar: calendar)
                }
            }
        }
    }

    private var title: String {
        let text = month.firstDay.date(in: calendar).formatted(.dateTime.month(.wide).year())
        return text.prefix(1).uppercased() + text.dropFirst()
    }

    private var weekdaySymbols: [String] {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let first = calendar.firstWeekday - 1
        return Array(symbols[first...] + symbols[..<first])
    }

    private var leadingBlanks: Int {
        (month.firstDay.weekday(in: calendar) - calendar.firstWeekday + 7) % 7
    }

    @ViewBuilder
    private func phaseChips(for days: [Day]) -> some View {
        let phases = days.compactMap { day -> (Int, String)? in
            if case .workout(let workout) = statuses[day] { return (workout.phaseIndex, workout.phaseName) }
            return nil
        }
        let unique = phases.reduce(into: [(Int, String)]()) { result, phase in
            if !result.contains(where: { $0.0 == phase.0 }) { result.append(phase) }
        }
        if !unique.isEmpty {
            HStack(spacing: 6) {
                ForEach(unique, id: \.0) { phase in
                    HStack(spacing: 5) {
                        Circle().fill(PhasePalette.vibrant(phase.0)).frame(width: 8, height: 8)
                        Text(phase.1).font(.caption.weight(.semibold))
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(PhasePalette.soft(phase.0)))
                }
            }
        }
    }
}

/// Um dia no calendário: suave quando o treino está pendente, vibrante quando
/// foi feito, apagado no descanso. Hoje ganha um contorno.
struct DayCell: View {
    let day: Day
    let status: DayStatus?
    let isToday: Bool
    let calendar: Calendar

    var body: some View {
        ZStack {
            if case .frozen = status {
                Image(systemName: "snowflake")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.cyan)
            } else {
                Text("\(day.day)")
                    .font(.callout.weight(isDone || isToday ? .bold : .regular))
                    .monospacedDigit()
                    .foregroundStyle(foreground)
            }
        }
            .frame(maxWidth: .infinity, minHeight: 40)
            .overlay(alignment: .topTrailing) {
                if case .workout(let workout) = status, workout.count > 1 {
                    Text("\(workout.count)×")
                        .font(.system(size: 9, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 3)
                        .background(Capsule().fill(Color.orange))
                        .offset(x: 2, y: -3)
                }
            }
            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(fill))
            .overlay {
                if isToday {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(Color.primary.opacity(0.75), lineWidth: 2)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityText)
    }

    private var isDone: Bool {
        if case .workout(let workout) = status { return workout.isDone }
        return false
    }

    private var fill: Color {
        switch status {
        case .workout(let workout):
            workout.isDone ? PhasePalette.vibrant(workout.phaseIndex) : PhasePalette.soft(workout.phaseIndex)
        case .missed:
            Color.secondary.opacity(0.12)
        case .frozen:
            Color.cyan.opacity(0.18)
        case .rest, .none:
            .clear
        }
    }

    private var foreground: Color {
        switch status {
        case .workout(let workout) where workout.isDone: .white
        case .rest, .none: .secondary
        default: .primary
        }
    }

    private var accessibilityText: String {
        let date = day.date(in: calendar).formatted(.dateTime.day().month(.wide))
        let today = isToday ? ", hoje" : ""
        switch status {
        case .workout(let workout):
            let state = workout.isDone ? (workout.count > 1 ? "\(workout.count) treinos feitos" : "feito") : "pendente"
            return "\(date)\(today), \(workout.workoutName), \(workout.phaseName), \(state)"
        case .missed: return "\(date)\(today), treino não feito"
        case .frozen: return "\(date)\(today), congelamento usado"
        case .rest: return "\(date)\(today), descanso"
        case .none: return "\(date)\(today)"
        }
    }
}

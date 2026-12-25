import Foundation

/// Um dia do calendário, sem hora. Datas seguem o fuso local do aparelho.
struct Day: Hashable, Comparable, Codable {
    let year: Int
    let month: Int
    let day: Int

    init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    init(_ date: Date, calendar: Calendar) {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        self.init(year: parts.year!, month: parts.month!, day: parts.day!)
    }

    func date(in calendar: Calendar) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
    }

    func adding(days: Int, calendar: Calendar) -> Day {
        Day(calendar.date(byAdding: .day, value: days, to: date(in: calendar))!, calendar: calendar)
    }

    func weekday(in calendar: Calendar) -> Int {
        calendar.component(.weekday, from: date(in: calendar))
    }

    static func < (lhs: Day, rhs: Day) -> Bool {
        (lhs.year, lhs.month, lhs.day) < (rhs.year, rhs.month, rhs.day)
    }
}

/// Um mês do calendário.
struct Month: Hashable, Identifiable {
    let year: Int
    let month: Int

    var id: String { "\(year)-\(month)" }

    init(year: Int, month: Int) {
        self.year = year
        self.month = month
    }

    init(_ day: Day) {
        self.init(year: day.year, month: day.month)
    }

    var firstDay: Day { Day(year: year, month: month, day: 1) }

    func adding(months: Int) -> Month {
        let index = year * 12 + (month - 1) + months
        return Month(year: index / 12, month: index % 12 + 1)
    }

    func days(in calendar: Calendar) -> [Day] {
        let count = calendar.range(of: .day, in: .month, for: firstDay.date(in: calendar))!.count
        return (1...count).map { Day(year: year, month: month, day: $0) }
    }
}

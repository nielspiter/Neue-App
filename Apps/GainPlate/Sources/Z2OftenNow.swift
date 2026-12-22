import Foundation

/// GP-0370 (D4): „Oft um diese Zeit“ im Blatt „Eintragen“. Gezeigt wird, was zu dieser Tageszeit schon mindestens zweimal
/// eingetragen wurde, das Häufigste zuerst; gibt es das noch nicht, das zuletzt Eingetragene. Nichts wird erfunden: ohne
/// Einträge kein Abschnitt. Reine Rechnung auf Namen und Zeiten, ohne Bildschirm prüfbar.
enum Z2OftenNow {
    /// So viele Zeilen höchstens.
    static let limit = 4
    /// So weit zurück zählt es (Tage).
    static let days = 60

    struct Result: Equatable {
        /// Stellen in der übergebenen Liste.
        var indices: [Int]
        /// `true` = „Oft um diese Zeit“, `false` = „Zuletzt“.
        var isOften: Bool
    }

    static func pick(names: [String], dates: [Date], skip: [Bool] = [], now: Date = .now, limit: Int = Z2OftenNow.limit,
                     calendar: Calendar = .current) -> Result {
        guard names.count == dates.count else { return Result(indices: [], isOften: false) }
        let kind: TodayTimeGroups.Kind = TodayTimeGroups.kind(forHour: calendar.component(.hour, from: now))
        let first: Date = calendar.date(byAdding: .day, value: -days, to: now) ?? .distantPast
        var count: [String: Int] = [:]
        var newest: [String: Int] = [:]
        for index in names.indices {
            if index < skip.count, skip[index] { continue }
            let date: Date = dates[index]
            guard date >= first, date <= now else { continue }
            guard TodayTimeGroups.kind(forHour: calendar.component(.hour, from: date)) == kind else { continue }
            let key: String = Z2MealsTab.key(names[index])
            guard !key.isEmpty else { continue }
            count[key, default: 0] += 1
            if let old = newest[key] {
                if dates[old] < date { newest[key] = index }
            } else {
                newest[key] = index
            }
        }
        let often: [Int] = newest.filter { (count[$0.key] ?? 0) >= 2 }
            .sorted { a, b in
                let countA: Int = count[a.key] ?? 0
                let countB: Int = count[b.key] ?? 0
                return countA != countB ? countA > countB : dates[a.value] > dates[b.value]
            }
            .map(\.value)
        if !often.isEmpty { return Result(indices: Array(often.prefix(limit)), isOften: true) }
        return Result(indices: NewSearchLogic.recentIndices(names: names, dates: dates, skip: skip, limit: limit), isOften: false)
    }
}

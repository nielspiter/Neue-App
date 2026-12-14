import Foundation

/// Rechnungen für Tagebuch und Verlauf. Die App misst nichts: alles beruht auf den Einträgen und auf Start und Stopp der Nacht.
enum SleepMath {
    /// Zeit von „Gute Nacht“ bis zum Aufstehen, abzüglich der geschätzten Einschlafdauer. Nie negativ.
    static func sleepDuration(bed: Date, wake: Date, latencyMinutes: Int = 0) -> TimeInterval {
        max(0, wake.timeIntervalSince(bed) - Double(latencyMinutes) * 60)
    }

    /// Uhrzeit als Minuten ab 18:00 (Zubettgehzeiten nach Mitternacht zählen weiter, z. B. 00:30 = 390).
    static func minutesAfterEvening(_ date: Date, calendar: Calendar = .current) -> Int {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        let minutes = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        let fromSix = minutes - 18 * 60
        return fromSix >= 0 ? fromSix : fromSix + 24 * 60
    }

    /// Uhrzeit als Minuten ab Mitternacht (für Aufstehzeiten).
    static func minutesOfDay(_ date: Date, calendar: Calendar = .current) -> Int {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }

    /// Mittelwert und Streuung (Standardabweichung, gerundet) einer Reihe von Minutenwerten.
    static func meanAndSpread(_ values: [Int]) -> (mean: Int, spread: Int)? {
        guard !values.isEmpty else { return nil }
        let mean = Double(values.reduce(0, +)) / Double(values.count)
        let variance = values.reduce(0.0) { $0 + pow(Double($1) - mean, 2) } / Double(values.count)
        return (Int(mean.rounded()), Int(variance.squareRoot().rounded()))
    }

    /// Durchschnittliche Zubettgehzeit mit Streuung in Minuten.
    static func bedtimeRegularity(_ nights: [NightFacts], calendar: Calendar = .current) -> (eveningMinutes: Int, spread: Int)? {
        guard let result = meanAndSpread(nights.map { minutesAfterEvening($0.bedtime, calendar: calendar) }) else { return nil }
        return (result.mean, result.spread)
    }

    /// Mittleres Gefühl der Nächte mit Eintrag.
    static func averageFeeling(_ nights: [NightFacts]) -> Double? {
        let values = nights.map(\.feeling).filter { (1...5).contains($0) }
        guard !values.isEmpty else { return nil }
        return Double(values.reduce(0, +)) / Double(values.count)
    }

    /// Mittlere Schlafzeit der abgeschlossenen Nächte.
    static func averageDuration(_ nights: [NightFacts]) -> TimeInterval? {
        let values = nights.compactMap(\.duration)
        guard !values.isEmpty else { return nil }
        return values.reduce(0, +) / Double(values.count)
    }

    struct NoteComparison: Equatable {
        let note: EveningNote
        let withNote: Double
        let withoutNote: Double
        let nightsWith: Int
    }

    /// Gefühl in Nächten mit und ohne Notiz. Erst ab je zwei Nächten, sonst sagt der Vergleich nichts.
    static func compare(_ nights: [NightFacts], note: EveningNote, minimum: Int = 2) -> NoteComparison? {
        let rated = nights.filter { (1...5).contains($0.feeling) }
        let with = rated.filter { $0.notes.contains(note) }
        let without = rated.filter { !$0.notes.contains(note) }
        guard with.count >= minimum, without.count >= minimum,
              let a = averageFeeling(with), let b = averageFeeling(without) else { return nil }
        return NoteComparison(note: note, withNote: a, withoutNote: b, nightsWith: with.count)
    }

    /// Alle Vergleiche, größter Unterschied zuerst.
    static func comparisons(_ nights: [NightFacts]) -> [NoteComparison] {
        EveningNote.allCases.compactMap { compare(nights, note: $0) }
            .sorted { abs($0.withNote - $0.withoutNote) > abs($1.withNote - $1.withoutNote) }
    }

    /// Nächte in Folge mit Eintrag bis heute (eine Nacht gehört zum Tag, an dem man aufsteht).
    static func streak(_ wakeDates: [Date], today: Date = .now, calendar: Calendar = .current) -> Int {
        let days = Set(wakeDates.map { calendar.startOfDay(for: $0) })
        var day = calendar.startOfDay(for: today)
        if !days.contains(day) { day = calendar.date(byAdding: .day, value: -1, to: day) ?? day }
        var count = 0
        while days.contains(day) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return count
    }

    /// „7 h 42“.
    static func durationText(_ seconds: TimeInterval) -> String {
        let minutes = Int((seconds / 60).rounded())
        return T("duration.hm", minutes / 60, minutes % 60)
    }

    /// Minuten ab 18:00 als Uhrzeit, z. B. 327 → „23:27“.
    static func clockText(eveningMinutes: Int) -> String {
        clockText(minutesOfDay: (eveningMinutes + 18 * 60) % (24 * 60))
    }

    static func clockText(minutesOfDay: Int) -> String {
        let m = ((minutesOfDay % 1440) + 1440) % 1440
        return String(format: "%02d:%02d", m / 60, m % 60)
    }
}

/// Plan des sanften Weckers: Im Fenster vor der Weckzeit wird der Ton langsam lauter, ab der Weckzeit ist er voll laut.
enum AlarmPlan {
    /// Nächster Zeitpunkt mit dieser Uhrzeit nach `now` (heute, sonst morgen).
    static func nextAlarm(hour: Int, minute: Int, after now: Date = .now, calendar: Calendar = .current) -> Date {
        var parts = calendar.dateComponents([.year, .month, .day], from: now)
        parts.hour = hour
        parts.minute = minute
        parts.second = 0
        let today = calendar.date(from: parts) ?? now
        if today > now { return today }
        return calendar.date(byAdding: .day, value: 1, to: today) ?? today
    }

    static func windowStart(alarm: Date, windowMinutes: Int) -> Date {
        alarm.addingTimeInterval(-Double(max(0, windowMinutes)) * 60)
    }

    /// Lautstärke 0…1 zum Zeitpunkt `now`: vor dem Fenster still, im Fenster von leise (0,05) bis voll, danach voll.
    static func volume(at now: Date, alarm: Date, windowMinutes: Int) -> Float {
        let start = windowStart(alarm: alarm, windowMinutes: windowMinutes)
        if now < start { return 0 }
        if now >= alarm || windowMinutes <= 0 { return 1 }
        let share = now.timeIntervalSince(start) / alarm.timeIntervalSince(start)
        return Float(0.05 + 0.95 * min(1, max(0, share)))
    }

    /// Klingelt der Wecker zu diesem Zeitpunkt (Fenster begonnen)?
    static func isRinging(at now: Date, alarm: Date, windowMinutes: Int) -> Bool {
        now >= windowStart(alarm: alarm, windowMinutes: windowMinutes)
    }
}

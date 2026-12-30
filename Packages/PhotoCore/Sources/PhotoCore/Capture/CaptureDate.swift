import Foundation

/// Aufnahmezeit aus den Angaben im Foto. Bleibt auf dem iPhone und geht nie an den KI-Dienst.
enum CaptureDate {
    /// - Parameters:
    ///   - original: Aufnahmezeit im Foto, Form „2026:05:03 14:07:09" (Uhrzeit am Ort der Aufnahme).
    ///   - offset: Zeitzone im Foto, z. B. „+02:00". Fehlt sie, gilt die Uhrzeit in `fallback`.
    /// - Returns: `nil`, wenn keine lesbare Aufnahmezeit da ist oder sie in der Zukunft liegt (falsch gestellte Kamera). Geraten wird nicht.
    static func parse(original: String?, offset: String?, fallback: TimeZone = .current, now: Date = Date()) -> Date? {
        guard let original else { return nil }
        let halves = original.trimmingCharacters(in: CharacterSet(charactersIn: " \0")).split(separator: " ")
        guard halves.count == 2 else { return nil }
        let day = halves[0].split(separator: ":", omittingEmptySubsequences: false).map { number($0) }
        let time = halves[1].split(separator: ":", omittingEmptySubsequences: false).map { number($0) }
        guard day.count == 3, time.count == 3,
              let year = day[0], let month = day[1], let dayOfMonth = day[2],
              let hour = time[0], let minute = time[1], let second = time[2],
              // 0000 und andere Platzhalter von Kameras ohne gestellte Uhr sind keine Angabe.
              year >= 1826 else { return nil }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone(offset) ?? fallback
        let parts = DateComponents(year: year, month: month, day: dayOfMonth, hour: hour, minute: minute, second: second)
        guard (1...12).contains(month), (0...23).contains(hour), (0...59).contains(minute), (0...59).contains(second),
              let date = calendar.date(from: parts),
              // Den 31. Februar rechnet der Kalender sonst still in den März um.
              calendar.component(.month, from: date) == month, calendar.component(.day, from: date) == dayOfMonth,
              // Fünf Minuten Spielraum: Kamera und iPhone gehen nie ganz gleich.
              date <= now.addingTimeInterval(300) else { return nil }
        return date
    }

    /// „+02:00", „-0330" oder „Z"; alles andere zählt als nicht vorhanden.
    static func zone(_ offset: String?) -> TimeZone? {
        guard let text = offset?.trimmingCharacters(in: CharacterSet(charactersIn: " \0")), let sign = text.first else { return nil }
        if text == "Z" { return TimeZone(secondsFromGMT: 0) }
        guard sign == "+" || sign == "-" else { return nil }
        let digits = text.dropFirst().filter { $0 != ":" }
        guard digits.count == 4, let value = number(digits) else { return nil }
        let hours = value / 100, minutes = value % 100
        guard hours <= 14, minutes < 60 else { return nil }
        return TimeZone(secondsFromGMT: (sign == "-" ? -1 : 1) * (hours * 3600 + minutes * 60))
    }

    /// Nur Ziffern; `Int` nähme auch „+5" an.
    private static func number(_ text: some StringProtocol) -> Int? {
        guard !text.isEmpty, text.allSatisfy({ $0.isASCII && $0.isNumber }) else { return nil }
        return Int(text)
    }
}

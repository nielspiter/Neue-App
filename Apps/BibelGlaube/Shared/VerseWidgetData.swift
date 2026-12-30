import Foundation
import PhotoCoreShared

extension Calendar {
    /// Tag, Monat und Jahr stehen und zählen immer im gregorianischen Kalender, auch wenn das iPhone (z. B. Region Saudi-Arabien) einen anderen
    /// führt: Sonst hieße es auf einer englischen Seite „4 Muharram“, und ein Plan zum 1. Januar begänne im Muharram. Zeitzone und erster
    /// Wochentag bleiben die des iPhones. Ein gregorianisches iPhone behält seinen Kalender unverändert.
    var inGregorian: Calendar {
        guard identifier != .gregorian else { return self }
        var result = Calendar(identifier: .gregorian)
        result.locale = locale
        result.timeZone = timeZone
        result.firstWeekday = firstWeekday
        return result
    }
}

/// Reihenfolge des Tagesverses, für App und Widget dieselbe Rechnung.
enum DailyOrder {
    /// Platz des Tages in einer Liste mit `count` Einträgen. Das Jahr mischt leicht, damit nicht jedes Jahr am gleichen Tag derselbe kommt.
    static func index(for date: Date, count: Int, calendar: Calendar = .current) -> Int {
        guard count > 0 else { return 0 }
        let own = calendar.inGregorian
        let day = own.ordinality(of: .day, in: .year, for: date) ?? 1
        return (day - 1 + own.component(.year, from: date) * 7) % count
    }
}

/// Was das Widget „Vers des Tages“ braucht: alle Verse der festen Auswahl in der gewählten Übersetzung. Die App legt sie in die App-Gruppe
/// auf dem iPhone; das Widget rechnet damit jeden Tag selbst weiter, ohne Netz und ohne dass die App offen war. Keine eigenen Einträge
/// (Markierungen, Notizen, Gebete) darin.
struct VerseWidgetData: Codable, Equatable {
    struct Verse: Codable, Equatable {
        let text: String
        /// „Psalm 23,1“.
        let place: String
    }

    static let kind = "VerseOfTheDay"
    static let key = "verse.widget"
    static let store = SharedSnapshot(appGroup: "group.com.nielspiter.bibelglaube")

    /// „Tagesvers“ in der Sprache der App.
    let title: String
    let edition: String
    let verses: [Verse]

    func verse(on date: Date, calendar: Calendar = .current) -> Verse? {
        verses.isEmpty ? nil : verses[DailyOrder.index(for: date, count: verses.count, calendar: calendar)]
    }

    var encoded: String? {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        return (try? encoder.encode(self)).flatMap { String(data: $0, encoding: .utf8) }
    }

    static func decode(_ text: String?) -> VerseWidgetData? {
        text.flatMap { try? JSONDecoder().decode(VerseWidgetData.self, from: Data($0.utf8)) }
    }

    static func read() -> VerseWidgetData? { decode(store.string(key)) }

    /// Jetzt und jede Mitternacht danach: Dann wechselt der Vers.
    static func changes(from now: Date, days: Int = 7, calendar: Calendar = .current) -> [Date] {
        let today = calendar.startOfDay(for: now)
        return [now] + (1...days).compactMap { calendar.date(byAdding: .day, value: $0, to: today) }
    }
}

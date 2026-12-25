import Foundation

/// „Fehlender Tag ist nie null“ (G-A3): Ein Tag ohne Einträge ist unbekannt, nie „0 kcal gegessen“. Ein Tag mit wenigen
/// Einträgen kann unvollständig sein: Dann fragt „Heute“ einmal ruhig „War gestern vollständig eingetragen?“.
/// Tage mit „Nein, nicht alles“ zählen im Wochen-Abgleich nicht als brauchbar; mit zu wenigen brauchbaren Tagen bleibt das Ziel.
/// Die Antworten liegen nur auf dem iPhone (`UserDefaults`), je Kalendertag „JJJJ-MM-TT“ → vollständig ja/nein.
enum DayCompleteness {
    static let storageKey = "gain.dayComplete"
    /// Unter diesem Anteil des Tagesziels fragt die App nach.
    static let askBelowShare = 0.5

    /// Kalendertag als „2026-11-29“ (ohne Sprache und Zeitzone im Text, damit der Schlüssel stabil bleibt).
    static func dayKey(_ date: Date, calendar: Calendar = .current) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    static func load(defaults: UserDefaults = .standard) -> [String: Bool] {
        (defaults.dictionary(forKey: storageKey) as? [String: Bool]) ?? [:]
    }

    static func mark(_ day: Date, complete: Bool, defaults: UserDefaults = .standard, calendar: Calendar = .current) {
        var marks = load(defaults: defaults)
        marks[dayKey(day, calendar: calendar)] = complete
        defaults.set(marks, forKey: storageKey)
    }

    /// Angabe eines Tags setzen (`true`/`false`) oder löschen (`nil`, dann gilt der automatische Stand).
    static func set(key: String, _ value: Bool?, defaults: UserDefaults = .standard) {
        var marks = load(defaults: defaults)
        marks[key] = value
        defaults.set(marks, forKey: storageKey)
    }

    static func set(_ day: Date, _ value: Bool?, defaults: UserDefaults = .standard, calendar: Calendar = .current) {
        set(key: dayKey(day, calendar: calendar), value, defaults: defaults)
    }

    /// Angabe eines Tags (`nil` = keine).
    static func mark(for day: Date, defaults: UserDefaults = .standard, calendar: Calendar = .current) -> Bool? {
        load(defaults: defaults)[dayKey(day, calendar: calendar)]
    }

    /// Tage, die der Nutzer als „nicht alles eingetragen“ markiert hat.
    static func incompleteDays(_ marks: [String: Bool]) -> Set<String> {
        Set(marks.filter { !$0.value }.map { $0.key })
    }

    /// Nach welchem Tag gefragt wird: gestern, wenn dort etwas eingetragen ist, aber weniger als die Hälfte des Ziels,
    /// und noch keine Antwort vorliegt. Ohne Einträge nie (der Tag ist ohnehin unbekannt). In einem Schutzfall nie:
    /// Dort schlägt der Abgleich kein Ziel vor, die Antwort würde nichts ändern und die Frage nur prüfen (G-14).
    static func dayToAsk(meals: [(date: Date, kcal: Double)], target: (Date) -> Double, marks: [String: Bool],
                         protected: Bool, now: Date = .now, calendar: Calendar = .current) -> Date? {
        guard !protected,
              let yesterday = calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: now)) else { return nil }
        guard marks[dayKey(yesterday, calendar: calendar)] == nil else { return nil }
        let eaten = meals.filter { calendar.isDate($0.date, inSameDayAs: yesterday) }
        guard !eaten.isEmpty else { return nil }
        let goal = target(yesterday)
        guard goal > 0 else { return nil }
        let kcal = eaten.reduce(0) { $0 + $1.kcal }
        return kcal < goal * askBelowShare ? yesterday : nil
    }
}

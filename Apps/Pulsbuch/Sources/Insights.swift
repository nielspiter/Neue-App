import Foundation

/// Mittelwert mehrerer Messungen (gerundet auf ganze mmHg).
struct Average: Equatable, Sendable {
    var systolic: Int
    var diastolic: Int
    var pulse: Int
    var count: Int

    var text: String { "\(systolic)/\(diastolic)" }
}

/// Eigener Zielbereich, den der Arzt genannt hat (z. B. „unter 135/85“). Ab Werk leer.
struct TargetRange: Equatable, Codable, Sendable {
    var systolicBelow: Int
    var diastolicBelow: Int

    func contains(_ reading: ReadingValue) -> Bool {
        reading.systolic < systolicBelow && reading.diastolic < diastolicBelow
    }

    var text: String { T("target.below", "\(systolicBelow)/\(diastolicBelow)") }

    static let storageKey = "pulsbuch.target"

    static func load(_ defaults: UserDefaults = .standard) -> TargetRange? {
        guard let data = defaults.data(forKey: storageKey) else { return nil }
        return try? JSONDecoder().decode(TargetRange.self, from: data)
    }

    static func save(_ range: TargetRange?, _ defaults: UserDefaults = .standard) {
        if let range, let data = try? JSONEncoder().encode(range) {
            defaults.set(data, forKey: storageKey)
        } else {
            defaults.removeObject(forKey: storageKey)
        }
    }
}

/// Zeitraum für Verlauf und Bericht.
enum Period: String, CaseIterable, Identifiable, Sendable {
    case week, month, quarter, all

    var id: String { rawValue }
    var days: Int? {
        switch self {
        case .week: return 7
        case .month: return 30
        case .quarter: return 90
        case .all: return nil
        }
    }
    var title: String { T("period.\(rawValue)") }
    /// Gratis: 7 und 30 Tage im Diagramm; 90 Tage und alles mit Abo (Liste und Bericht immer vollständig).
    var needsPremiumForChart: Bool { self == .quarter || self == .all }
}

/// Was eine Eingabe noch braucht, bevor sie gespeichert werden kann.
enum EntryCheck: Equatable, Sendable {
    case ok
    case missing
    /// Zahl außerhalb des möglichen Bereichs oder oberer nicht über unterem Wert: „Bitte prüfen“.
    case implausible
}

enum Insights {
    static let systolicRange = 50...300
    static let diastolicRange = 30...200
    static let pulseRange = 30...250
    static let weightRange = 20.0...400.0

    static func check(systolic: Int?, diastolic: Int?, pulse: Int?) -> EntryCheck {
        guard let systolic, let diastolic, let pulse else { return .missing }
        guard systolicRange.contains(systolic), diastolicRange.contains(diastolic), pulseRange.contains(pulse),
              systolic > diastolic else { return .implausible }
        return .ok
    }

    /// Sehr hoher Wert: nur ein neutraler Hinweis (112 bei Beschwerden), keine Deutung.
    static func isVeryHigh(_ reading: ReadingValue) -> Bool {
        reading.systolic >= 180 || reading.diastolic >= 120
    }

    static func average(_ readings: [ReadingValue]) -> Average? {
        guard !readings.isEmpty else { return nil }
        let n = Double(readings.count)
        func mean(_ key: KeyPath<ReadingValue, Int>) -> Int {
            Int((Double(readings.reduce(0) { $0 + $1[keyPath: key] }) / n).rounded())
        }
        return Average(systolic: mean(\.systolic), diastolic: mean(\.diastolic), pulse: mean(\.pulse), count: readings.count)
    }

    /// Messungen der letzten `days` Tage (heute eingeschlossen). `nil` = alle.
    static func within(_ readings: [ReadingValue], days: Int?, now: Date = .now, calendar: Calendar = .current) -> [ReadingValue] {
        guard let days else { return readings }
        let start = calendar.date(byAdding: .day, value: -(days - 1), to: calendar.startOfDay(for: now)) ?? now
        return readings.filter { $0.date >= start && $0.date <= now }
    }

    static func filter(_ readings: [ReadingValue], period: Period, daypart: Daypart? = nil, tag: ReadingTag? = nil,
                       now: Date = .now, calendar: Calendar = .current) -> [ReadingValue] {
        within(readings, days: period.days, now: now, calendar: calendar).filter { reading in
            (daypart == nil || reading.daypart == daypart) && (tag == nil || reading.tags.contains(tag!))
        }
    }

    /// 7-Tage-Mittel getrennt nach morgens und abends (wie beim Arzt üblich: zwei Messreihen).
    static func morningEvening(_ readings: [ReadingValue], days: Int = 7, now: Date = .now,
                               calendar: Calendar = .current) -> (morning: Average?, evening: Average?) {
        let recent = within(readings, days: days, now: now, calendar: calendar)
        return (average(recent.filter { $0.daypart == .morning }),
                average(recent.filter { $0.daypart == .evening }))
    }

    /// Nach Tagen gruppiert, neuester Tag zuerst, innerhalb des Tages neueste Messung zuerst.
    static func byDay(_ readings: [ReadingValue], calendar: Calendar = .current) -> [(day: Date, readings: [ReadingValue])] {
        let groups = Dictionary(grouping: readings) { calendar.startOfDay(for: $0.date) }
        return groups.keys.sorted(by: >).map { day in
            (day, groups[day]!.sorted { $0.date > $1.date })
        }
    }

    /// Anteil der Messungen im eigenen Zielbereich (0…1), `nil` ohne Zielbereich oder ohne Messungen.
    static func shareInTarget(_ readings: [ReadingValue], target: TargetRange?) -> Double? {
        guard let target, !readings.isEmpty else { return nil }
        return Double(readings.filter(target.contains).count) / Double(readings.count)
    }

    /// Tabelle zum Teilen (CSV, Semikolon wegen deutscher Tabellenprogramme, Datum ISO).
    static func csv(_ readings: [ReadingValue], calendar: Calendar = .current) -> String {
        var lines = ["Datum;Uhrzeit;Oben (mmHg);Unten (mmHg);Puls (/min);Gewicht (kg);Stichworte;Notiz"]
        let day = DateFormatter()
        day.calendar = calendar
        day.locale = Locale(identifier: "en_US_POSIX")
        day.timeZone = calendar.timeZone
        day.dateFormat = "yyyy-MM-dd"
        let time = DateFormatter()
        time.calendar = calendar
        time.locale = Locale(identifier: "en_US_POSIX")
        time.timeZone = calendar.timeZone
        time.dateFormat = "HH:mm"
        for r in readings.sorted(by: { $0.date < $1.date }) {
            let weight = r.weightKg.map { String(format: "%.1f", locale: Locale(identifier: "de_DE"), $0) } ?? ""
            let tags = ReadingTag.allCases.filter(r.tags.contains).map(\.title).joined(separator: ", ")
            let note = r.note.replacingOccurrences(of: ";", with: ",").replacingOccurrences(of: "\n", with: " ")
            lines.append([day.string(from: r.date), time.string(from: r.date), "\(r.systolic)", "\(r.diastolic)",
                          "\(r.pulse)", weight, tags, note].joined(separator: ";"))
        }
        return lines.joined(separator: "\n") + "\n"
    }
}

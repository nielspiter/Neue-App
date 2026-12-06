import Foundation

/// GP-0034 (D205, Stufe 2, Nr. 8): „Heute eingetragen“ nach Tageszeit gruppiert. Rein rechnend, ohne Oberfläche.
/// Die Gruppe folgt allein der Uhrzeit des Eintrags; sie sagt nichts darüber, was oder wie viel gegessen werden sollte.
enum TodayTimeGroups {
    /// Tageszeit-Gruppe in der angezeigten Reihenfolge.
    enum Kind: String, CaseIterable, Equatable {
        case breakfast, lunch, dinner, snack

        var titleKey: String {
            switch self {
            case .breakfast: return "z2.group.breakfast"
            case .lunch: return "z2.group.lunch"
            case .dinner: return "z2.group.dinner"
            case .snack: return "z2.group.snack"
            }
        }
    }

    /// Grenzen in vollen Stunden (inklusive Beginn, exklusive Ende), im Ortszeit-Kalender des Geräts.
    /// Frühstück 5–11 Uhr, Mittag 11–15 Uhr, Abend 17–22 Uhr; alles andere (15–17 Uhr, 22–5 Uhr) ist Zwischendurch.
    static let breakfastHours = 5..<11
    static let lunchHours = 11..<15
    static let dinnerHours = 17..<22

    /// Eine nicht leere Gruppe mit ihren Einträgen (Reihenfolge wie übergeben) und der Summe.
    struct Group: Identifiable {
        let kind: Kind
        let meals: [Meal]
        var id: String { kind.rawValue }
        var totalKcal: Double { meals.reduce(0) { $0 + $1.kcal } }
        /// Mindestens ein Eintrag ist eine Schätzung: dann wird die Summe gerundet gezeigt („ca.“).
        var hasEstimate: Bool { meals.contains { $0.isEstimate } }
    }

    static func kind(forHour hour: Int) -> Kind {
        if breakfastHours.contains(hour) { return .breakfast }
        if lunchHours.contains(hour) { return .lunch }
        if dinnerHours.contains(hour) { return .dinner }
        return .snack
    }

    static func kind(for date: Date, calendar: Calendar = .current) -> Kind {
        kind(forHour: calendar.component(.hour, from: date))
    }

    /// Gruppen in fester Reihenfolge (Frühstück, Mittag, Abend, Zwischendurch); leere Gruppen fehlen.
    static func groups(of meals: [Meal], calendar: Calendar = .current) -> [Group] {
        Kind.allCases.compactMap { kind in
            let inKind = meals.filter { self.kind(for: $0.date, calendar: calendar) == kind }
            return inKind.isEmpty ? nil : Group(kind: kind, meals: inKind)
        }
    }
}

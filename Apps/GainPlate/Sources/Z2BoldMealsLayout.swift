import CoreGraphics
import Foundation

/// Neue Gestaltung „Mahlzeiten“ (nur `LookVariant.bold`): welche Gruppe offen ist, wie groß die Teller sind und wo
/// „Andere Mahlzeit“ steht. Reine Rechnung, damit sie ohne Oberfläche prüfbar ist.
enum Z2BoldMealsLayout {
    /// Spalten des Rasters.
    static let columns = 2
    static let columnGap: CGFloat = 10
    static let pageMargin: CGFloat = 20
    /// Das Plus ragt so weit rechts über den Teller hinaus.
    static let plusOverhang: CGFloat = 13
    /// Tippfläche des Plus und darin der blaue Kreis (außen bleibt ein Ring in der Farbe der Seite).
    static let plusTap: CGFloat = 44
    static let plusDot: CGFloat = 38
    static let foldedHeight: CGFloat = 46
    /// Kleine Fotos einer zugeklappten Gruppe.
    static let miniSide: CGFloat = 32
    static let miniOverlap: CGFloat = -9
    static let miniLimit = 3
    /// Anteil des Fotos am Teller; ringsum bleibt das Porzellan.
    static let foodShare: CGFloat = 0.856
    /// Bis zu so vielen verschiedenen Gerichten erklärt ein Satz die Seite, und die Teller sind groß.
    static let fewLimit = 1

    static func isFew(dishes: Int) -> Bool { dishes <= fewLimit }

    /// Durchmesser eines Tellers. `screen` ist die Fläche der Liste; `.zero`, solange sie noch nicht gemessen ist.
    static func plateSide(screen: CGSize, isFew: Bool) -> CGFloat {
        let isShort: Bool = screen.height > 0 && screen.height < 640
        let wanted: CGFloat
        if isFew { wanted = isShort ? 128 : 160 } else { wanted = isShort ? 92 : 118 }
        guard screen.width > 0 else { return min(wanted, 148) }
        let column: CGFloat = (screen.width - pageMargin * 2 - columnGap) / CGFloat(columns)
        // Das Plus bleibt in seiner Spalte: links und rechts vom Teller je sein halber Überstand.
        return max(min(wanted, column - plusOverhang), 60)
    }

    /// „Andere Mahlzeit“ füllt das freie Feld des Rasters; ist keins frei, steht sie als Zeile darunter.
    static func addIsTile(shown: Int) -> Bool { shown % columns != 0 || shown == 0 }

    /// Reihen des Rasters als Bereiche der Gerichte. Ist nur „Andere Mahlzeit“ da, bleibt eine Reihe ohne Gericht.
    static func lines(dishes: Int, hasAdd: Bool) -> [Range<Int>] {
        guard dishes > 0 else { return hasAdd ? [0..<0] : [] }
        return stride(from: 0, to: dishes, by: columns).map { $0..<min($0 + columns, dishes) }
    }

    /// Linie unter einer zugeklappten Zeile nur, wenn gleich die nächste zugeklappte Zeile folgt.
    static func hasLine(isOpen: Bool, nextIsOpen: Bool?) -> Bool {
        guard !isOpen, let nextIsOpen else { return false }
        return !nextIsOpen
    }
}

/// Auf- und zugeklappte Gruppen auf „Mahlzeiten“, gemerkt bis zum Tageswechsel. Ohne eigene Wahl ist die Tageszeit von
/// jetzt offen, sie wandert also durch den Tag mit. Gespeichert wird nur auf dem iPhone, etwa `2026-12-31|lunch-,dinner+`;
/// das Präfix `z2.` löscht `AppDataWipe` mit.
enum Z2MealFolds {
    static let storageKey = "z2.meals.folds"

    static func dayKey(_ date: Date, calendar: Calendar = .app) -> String {
        let parts: DateComponents = calendar.dateComponents([.year, .month, .day], from: date)
        return "\(parts.year ?? 0)-\(parts.month ?? 0)-\(parts.day ?? 0)"
    }

    /// Eigene Wahl des Tages je Gruppe; ein anderer Tag oder Unlesbares zählt nicht.
    static func choices(_ raw: String, day: String) -> [String: Bool] {
        let parts: [Substring] = raw.split(separator: "|", omittingEmptySubsequences: false)
        guard parts.count == 2, String(parts[0]) == day else { return [:] }
        var out: [String: Bool] = [:]
        for item in parts[1].split(separator: ",") {
            guard let mark = item.last, mark == "+" || mark == "-" else { continue }
            out[String(item.dropLast())] = mark == "+"
        }
        return out
    }

    static func isOpen(_ id: String, raw: String, day: String, byDefault: Bool) -> Bool {
        choices(raw, day: day)[id] ?? byDefault
    }

    /// Neuer Speicherwert nach einem Tipp; die Wahl eines früheren Tages fällt weg.
    static func setting(_ id: String, open: Bool, raw: String, day: String) -> String {
        var all: [String: Bool] = choices(raw, day: day)
        all[id] = open
        let items: [String] = all.keys.sorted().map { key in key + (all[key] == true ? "+" : "-") }
        return day + "|" + items.joined(separator: ",")
    }
}

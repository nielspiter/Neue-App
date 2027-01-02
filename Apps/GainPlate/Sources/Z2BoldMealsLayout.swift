import CoreGraphics
import Foundation

/// Neue Gestaltung „Mahlzeiten“ (nur `LookVariant.bold`): welche Gruppe offen ist, wie hoch die Zeilen sind und wann
/// ein Hinweis hilft. Reine Rechnung, damit sie ohne Oberfläche prüfbar ist.
enum Z2BoldMealsLayout {
    static let pageMargin: CGFloat = 20
    /// Der blaue Kreis des Plus; die Tippfläche ist 44 groß.
    static let plusDot: CGFloat = 38
    /// So weit darf der leere Rand einer Zeile hinter die Menüleiste reichen.
    static let barOverlap: CGFloat = 2
    /// Zugeklappte Zeile und Kopf der offenen Gruppe: eine Zeile Text. Auf einem kurzen Bildschirm niedriger, damit
    /// alle Tageszeiten darauf passen.
    static func foldedHeight(_ screen: CGSize) -> CGFloat { isShort(screen) ? 50 : 60 }
    /// Fotos einer zugeklappten Zeile. Darüber und darunter bleiben mindestens 7 Punkt: Sie berühren die Trennlinie nie.
    static func miniSide(_ screen: CGSize) -> CGFloat { isShort(screen) ? 36 : 42 }
    /// Die Fotos liegen nebeneinander, nie übereinander.
    static let miniGap: CGFloat = 4
    static func headerHeight(_ screen: CGSize) -> CGFloat { isShort(screen) ? 44 : 50 }

    /// Anteil des Fotos am Teller; ringsum bleibt das Porzellan.
    static let foodShare: CGFloat = 0.856

    /// Bis zu dieser Höhe gilt der Bildschirm als kurz (iPhone SE). Gemessen wird die Liste samt dem Teil hinter der
    /// Menüleiste, am SE also 647; das nächstgrößere iPhone liegt über 670.
    static let shortLimit: CGFloat = 660
    /// Ein Gericht ist auf jedem iPhone eine Zeile: Foto links, Name und kcal, Plus rechts. Auf kurzen Bildschirmen ist sie
    /// niedriger, damit Abend und Sonstige Mahlzeit über der Menüleiste bleiben.
    static func dishPlate(_ screen: CGSize) -> CGFloat { isShort(screen) ? 48 : 64 }
    static func dishRowHeight(_ screen: CGSize) -> CGFloat { isShort(screen) ? 54 : 76 }
    /// Zeile „Andere Mahlzeit eintragen“ mit gestricheltem Kreis, leichter als ein Teller.
    static func addRowHeight(_ screen: CGSize) -> CGFloat { isShort(screen) ? 44 : 52 }
    /// Luft zwischen der offenen Tageszeit und der nächsten: So steht „Andere Mahlzeit eintragen“ vom Gericht darüber und vom „Abend“ darunter
    /// gleich weit weg.
    static func afterOpen(_ screen: CGSize) -> CGFloat { isShort(screen) ? 4 : 8 }
    static func addCircle(_ screen: CGSize) -> CGFloat { isShort(screen) ? 36 : 44 }
    /// Höhe der Menüleiste ohne den Rand für den Home-Strich (Kern, `TabShell`).
    static let barHeight: CGFloat = 72

    /// Oberkante der Menüleiste auf dem Bildschirm. Die Liste reicht bis hinter die Leiste und kennt sie deshalb nicht.
    static func barTop(screen: CGFloat, homeInset: CGFloat) -> CGFloat { max(screen - homeInset - barHeight, 0) }

    /// Eine zugeklappte Zeile steht ganz über der Menüleiste oder gar nicht da. Nie ganz 0, damit VoiceOver sie weiter findet.
    /// Höhere Zeilen (größte Schrift) bleiben stehen. `bottom`: Unterkante der Zeile auf dem Bildschirm.
    static func rowOpacity(bottom: CGFloat, height: CGFloat, barTop: CGFloat) -> Double {
        max(Z2RowClear.opacity(bottom: bottom, height: height, inset: barOverlap, barTop: barTop, fade: 0), 0.011)
    }

    static func isShort(_ screen: CGSize) -> Bool { screen.height > 0 && screen.height < shortLimit }

    /// Der Hinweis füllt den Platz, den wenige Gerichte frei lassen. `dishes`: alle Gerichte der Seite, `open`: davon sichtbar
    /// aufgeklappt. Auf kurzen Bildschirmen reicht der Platz nur mit höchstens einem Gericht.
    static func showsHint(dishes: Int, open: Int, isShort: Bool) -> Bool {
        isShort ? dishes <= 1 : dishes <= 3 && open <= 1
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

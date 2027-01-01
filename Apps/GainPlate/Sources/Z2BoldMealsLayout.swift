import CoreGraphics
import Foundation
import UIKit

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
    /// Luft über und unter den Fotos einer zugeklappten Zeile.
    static let miniInset: CGFloat = 2
    /// Die Fotos einer zugeklappten Gruppe liegen nebeneinander, nie übereinander.
    static let miniGap: CGFloat = 4

    /// Fotos einer zugeklappten Gruppe; auf einem kurzen Bildschirm etwas kleiner, damit alle Tageszeiten darauf passen.
    static func miniSide(_ screen: CGSize) -> CGFloat { isShort(screen) ? 44 : 46 }
    static func foldedHeight(_ screen: CGSize) -> CGFloat { miniSide(screen) + miniInset * 2 }
    /// Mit größerer Schrift braucht der Name der Gruppe den Platz.
    static func miniLimit(isBigText: Bool) -> Int { isBigText ? 2 : 3 }

    /// Anteil des Fotos am Teller; ringsum bleibt das Porzellan.
    static let foodShare: CGFloat = 0.856
    /// Bis zu so vielen verschiedenen Gerichten erklärt ein Satz die Seite, und der Teller ist groß.
    static let fewLimit = 1

    /// Bis zu dieser Höhe gilt der Bildschirm als kurz (iPhone SE). Gemessen wird die Liste samt dem Teil hinter der
    /// Menüleiste, am SE also 647; das nächstgrößere iPhone liegt über 670.
    static let shortLimit: CGFloat = 660
    /// Dort stehen die Gerichte als Zeilen statt im Raster: So bleiben Abend und Sonstige Mahlzeit über der Menüleiste.
    static let dishRowHeight: CGFloat = 58
    static let dishRowPlate: CGFloat = 48
    /// Zeile „Andere Mahlzeit“.
    static let addRowHeight: CGFloat = 44
    static let addRowCircle: CGFloat = 36
    /// Gestrichelter Kreis neben einem Gericht: deutlich leichter als ein Teller. Ohne Gericht darf er etwas größer sein.
    static let addSide: CGFloat = 56
    static let addSideAlone: CGFloat = 88

    /// Höhe der Menüleiste ohne den Rand für den Home-Strich (Kern, `TabShell`).
    static let barHeight: CGFloat = 72

    /// Oberkante der Menüleiste auf dem Bildschirm. Die Liste reicht bis hinter die Leiste und kennt sie deshalb nicht.
    static func barTop(screen: CGFloat, homeInset: CGFloat) -> CGFloat { max(screen - homeInset - barHeight, 0) }

    /// Eine zugeklappte Zeile steht ganz über der Menüleiste oder gar nicht da. Nie ganz 0, damit VoiceOver sie weiter findet.
    /// Höhere Zeilen (größte Schrift) bleiben stehen. `bottom`: Unterkante der Zeile auf dem Bildschirm.
    static func rowOpacity(bottom: CGFloat, height: CGFloat, barTop: CGFloat) -> Double {
        max(Z2RowClear.opacity(bottom: bottom, height: height, inset: miniInset, barTop: barTop, fade: 0), 0.011)
    }

    static func isShort(_ screen: CGSize) -> Bool { screen.height > 0 && screen.height < shortLimit }

    static func isFew(dishes: Int) -> Bool { dishes <= fewLimit }

    /// Durchmesser eines Tellers im Raster. `screen` ist die Fläche der Liste; `.zero`, solange sie noch nicht gemessen ist.
    static func plateSide(screen: CGSize, isFew: Bool) -> CGFloat {
        let wanted: CGFloat = isFew ? 160 : 112
        guard screen.width > 0 else { return min(wanted, 148) }
        let column: CGFloat = columnWidth(screen)
        // Das Plus bleibt in seiner Spalte: links und rechts vom Teller je sein halber Überstand.
        return max(min(wanted, column - plusOverhang), 60)
    }

    static func columnWidth(_ screen: CGSize) -> CGFloat {
        max((screen.width - pageMargin * 2 - columnGap) / CGFloat(columns), 0)
    }

    /// Braucht ein Name der Gruppe zwei Zeilen, bekommen alle Platz für zwei: Alle Felder sind gleich hoch, und die kcal
    /// einer Reihe stehen auf einer Linie. `measure` ist die Breite einer Zeile; 6 % Luft bleiben frei.
    static func needsTwoLines(_ names: [String], width: CGFloat, measure: (String) -> CGFloat) -> Bool {
        guard width > 0 else { return false }
        let room: CGFloat = width / 1.06
        return names.contains { measure($0) > room }
    }

    /// Der Name in zwei ausgewogenen Zeilen. Ohne gemessene Breite bleibt der Umbruch frei.
    static func balancedName(_ name: String, width: CGFloat, measure: (String) -> CGFloat) -> String {
        guard width > 0 else { return name }
        return twoLines(name, room: width / 1.06, measure: measure)
    }

    /// Zwei möglichst gleich lange Zeilen; ein kurzes Wort („mit“, „und“, „z“) steht lieber am Anfang der zweiten.
    /// Passt keine Teilung, bleibt der Name, wie er ist, und bricht von selbst um.
    private static func twoLines(_ name: String, room: CGFloat, measure: (String) -> CGFloat) -> String {
        let words: [String] = name.split(separator: " ").map(String.init)
        guard words.count > 1 else { return name }
        var best: (text: String, endsShort: Bool, width: CGFloat)?
        for cut in 1..<words.count {
            let first: String = words[..<cut].joined(separator: " ")
            let second: String = words[cut...].joined(separator: " ")
            let widest: CGFloat = max(measure(first), measure(second))
            guard widest <= room else { continue }
            let endsShort: Bool = words[cut - 1].count <= 3
            if let known = best {
                let isBetter: Bool = endsShort == known.endsShort ? widest < known.width : !endsShort
                guard isBetter else { continue }
            }
            best = (first + "\n" + second, endsShort, widest)
        }
        return best?.text ?? name
    }

    /// Breite einer Zeile in der Schrift der Namen (`subheadline`, halbfett) bei der eingestellten Textgröße.
    static func nameWidth(_ text: String, category: UIContentSizeCategory) -> CGFloat {
        let traits = UITraitCollection(preferredContentSizeCategory: category)
        let size: CGFloat = UIFont.preferredFont(forTextStyle: .subheadline, compatibleWith: traits).pointSize
        let font: UIFont = .systemFont(ofSize: size, weight: .semibold)
        return ceil((text as NSString).size(withAttributes: [.font: font]).width)
    }

    /// „Andere Mahlzeit“ füllt das freie Feld des Rasters; ist keins frei oder gibt es kein Raster (`isShort`), steht sie
    /// als Zeile darunter.
    static func addIsTile(shown: Int, isShort: Bool) -> Bool { !isShort && (shown % columns != 0 || shown == 0) }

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

import CoreGraphics
import Foundation

/// Die eine Lesefunktion für alles, was in ein Zahlenfeld getippt wird. Belegtext liest `DokumentLeser.zahl` (deutsche Schreibweise).
///
/// Es gelten Dezimal- und Tausenderzeichen der App-Sprache, dazu das Zeichen der iPhone-Tastatur: Sie folgt der Region des iPhones,
/// nicht der Sprache der App. Unlesbares ergibt `nil`, nie eine geratene Zahl.
enum Eingabe {
    /// `stellen`: so viele Nachkommastellen hat das Feld. In Feldern mit zwei Stellen (Geldbeträge) ist „1.000“ immer tausend;
    /// bei Stück, Kurs und TER sind drei Nachkommastellen üblich, dort entscheiden Sprache und Tastatur.
    static func zahl(_ text: String, stellen: Int = 8, locale: Locale = AppSprache.locale, tastatur: Locale = .autoupdatingCurrent) -> Double? {
        var t = ""
        for z in text where !z.isWhitespace && !"'’€$£%".contains(z) {
            if let ziffer = z.wholeNumberValue, (0...9).contains(ziffer) { t += String(ziffer) } else { t.append(z) }
        }
        for code in ["EUR", "CHF"] { t = t.replacingOccurrences(of: code, with: "", options: .caseInsensitive) }
        guard t.contains(where: \.isNumber), t.allSatisfy({ $0.isNumber || $0 == "." || $0 == "," }) else { return nil }
        let zeichen = t.filter { $0 == "." || $0 == "," }
        guard let letztes = zeichen.last else { return Double(t) }
        let einmal = zeichen.filter { $0 == letztes }.count == 1
        // Beide Zeichen: Das letzte trennt die Nachkommastellen, das andere die Tausender.
        if Set(zeichen).count == 2 { return einmal ? wert(t, dezimal: letztes) : nil }
        let istDezimal = String(letztes) == (locale.decimalSeparator ?? ",")
        // Mehrmals dasselbe Zeichen kann nur Tausender trennen.
        guard einmal else { return gruppiert(t, letztes) ? Double(t.filter(\.isNumber)) : nil }
        if istDezimal { return wert(t, dezimal: letztes) }
        // Trennt das Zeichen in dieser Sprache Tausender und steht nicht auf der Tastatur, stammt es aus der Vorgabe der App: Aus „1.000“
        // wird beim Löschen einer Null „1.00“, gemeint sind 100.
        let nurTrenner = String(letztes) == locale.groupingSeparator && String(letztes) != tastatur.decimalSeparator
        let tausender = stellen < 3 ? nurTrenner || gruppiert(t, letztes) : nurTrenner && gruppiert(t, letztes)
        return tausender ? Double(t.filter(\.isNumber)) : wert(t, dezimal: letztes)
    }

    /// Was gemeint sein kann, wenn es nicht sicher ist: Die App schreibt „1.234“ für tausend, die Tastatur trennt mit demselben Punkt die
    /// Nachkommastellen (App auf Deutsch, iPhone mit Region Schweiz). Dann wird gefragt statt geraten. Sonst leer.
    static func deutungen(_ text: String, stellen: Int = 8, locale: Locale = AppSprache.locale, tastatur: Locale = .autoupdatingCurrent) -> [Double] {
        guard stellen >= 3, zahl(text, stellen: stellen, locale: locale, tastatur: tastatur) != nil else { return [] }
        let zeichen = text.filter { $0 == "." || $0 == "," }
        guard zeichen.count == 1, let z = zeichen.first, String(z) != (locale.decimalSeparator ?? ","), String(z) == tastatur.decimalSeparator else { return [] }
        let t = text.filter { $0.isNumber || $0 == z }
        guard gruppiert(t, z), let tausend = Double(t.filter(\.isNumber)), let komma = wert(t, dezimal: z) else { return [] }
        return [tausend, komma]
    }

    /// Der Text ohne Tausenderzeichen, zum Bearbeiten: Wer aus „1.234,50“ die Nachkommastellen löscht, behält so 1234 und nie „1.234“.
    static func ungruppiert(_ text: String, locale: Locale = AppSprache.locale) -> String {
        let komma = locale.decimalSeparator ?? ","
        let teile = text.components(separatedBy: komma)
        guard teile.count <= 2 else { return text }
        let ganz = teile[0].filter { $0.isNumber || $0 == "-" }
        return teile.count == 2 ? ganz + komma + teile[1] : ganz
    }

    /// Leer oder lesbar: Nur dann darf gespeichert werden, sonst würde aus einem Tippfehler still eine Null.
    static func inOrdnung(_ text: String, stellen: Int = 8) -> Bool {
        text.trimmingCharacters(in: .whitespaces).isEmpty || zahl(text, stellen: stellen) != nil
    }

    /// „1.234“, „12.345.678“: vorn ein bis drei Ziffern ohne führende Null, danach immer genau drei.
    private static func gruppiert(_ t: String, _ zeichen: Character) -> Bool {
        let teile = t.split(separator: zeichen, omittingEmptySubsequences: false)
        guard teile.count > 1, let vorn = teile.first, (1...3).contains(vorn.count), vorn.first != "0" else { return false }
        return teile.dropFirst().allSatisfy { $0.count == 3 }
    }

    private static func wert(_ t: String, dezimal: Character) -> Double? {
        let teile = t.split(separator: dezimal, omittingEmptySubsequences: false)
        guard teile.count == 2 else { return nil }
        let ganz = teile[0].filter(\.isNumber), bruch = teile[1].filter(\.isNumber)
        return Double((ganz.isEmpty ? "0" : ganz) + "." + (bruch.isEmpty ? "0" : bruch))
    }
}

/// Wo das Währungszeichen steht: „630,50 €“ auf Deutsch, „€630.50“ auf Englisch.
struct Waehrungszeichen: Equatable {
    let text: String
    let vorn: Bool
    /// Abstand zur Zahl, wie ihn die Sprache schreibt.
    let abstand: CGFloat

    init(code: String = Steuerland.aktuell.waehrung, locale: Locale = AppSprache.locale) {
        let muster = 1.0.formatted(.currency(code: code).precision(.fractionLength(0)).locale(locale))
        text = muster.filter { !$0.isNumber && !$0.isWhitespace }
        abstand = muster.contains(where: \.isWhitespace) ? 4 : 0
        vorn = !(muster.first?.isNumber ?? true)
    }
}

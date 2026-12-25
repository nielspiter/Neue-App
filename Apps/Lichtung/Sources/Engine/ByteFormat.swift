import Foundation

/// Megabyte-Anzeige wie in den iPhone-Einstellungen (1 MB = 1.000.000 Byte, 1 GB = 1.000 MB).
/// Reine Logik, getestet in `LichtungTests`.
enum ByteFormat {
    static let mb: Double = 1_000_000
    static let gb: Double = 1_000_000_000

    /// Zahl und Einheit getrennt, z. B. ("2,43", "GB") – für die große Zahl im Kopf.
    static func parts(_ bytes: Int64, locale: Locale = LichtLanguage.locale) -> (number: String, unit: String) {
        let value = Double(max(0, bytes))
        // Französisch schreibt Oktett: Mo und Go (Nachprüfung 22.12.2026, Gestaltung 6).
        let french = locale.language.languageCode?.identifier == "fr"
        let megabyte = french ? "Mo" : "MB", gigabyte = french ? "Go" : "GB"
        if value >= gb {
            let g = value / gb
            // Zwei Stellen: Nur so gehen Zeilen und Summe auf (1,05 + 1,01 + 0,36 + 0,01 = 2,43).
            let digits = g >= 100 ? 0 : 2
            return (number(g, digits: digits, locale: locale), gigabyte)
        }
        let m = value / mb
        if m >= 10 { return (number(m, digits: 0, locale: locale), megabyte) }
        if bytes > 0 && m < 0.1 { return (number(0.1, digits: 1, locale: locale), megabyte) }
        return (number(m, digits: 1, locale: locale), megabyte)
    }

    /// Zahl mit Einheit, z. B. "310 MB", "2,43 GB", "0,9 MB".
    static func string(_ bytes: Int64, locale: Locale = LichtLanguage.locale) -> String {
        let p = parts(bytes, locale: locale)
        return p.number + "\u{00A0}" + p.unit
    }

    /// Glatte Null für den aufgeräumten Start: „0 MB“.
    static func zero(locale: Locale = LichtLanguage.locale) -> String { "0\u{00A0}" + parts(0, locale: locale).unit }

    /// Beträge für Zeilen unter ihrer Summe. Rundet man jede Zeile für sich, fehlt manchmal ein Hundertstel; das trägt dann die größte
    /// Zeile. Andere Zeilen bleiben, wie sie sind.
    static func aligned(_ rows: [Int64]) -> [Int64] {
        let total = rows.reduce(0, +)
        guard let top = rows.max(), let place = rows.firstIndex(of: top) else { return rows }
        let unit: Int64
        if total >= 1_000_000_000, total < 100_000_000_000, top >= 1_000_000_000 {
            unit = 10_000_000
        } else if total < 1_000_000_000, top >= 10_000_000 {
            unit = 1_000_000
        } else {
            return rows
        }
        func rounded(_ value: Int64) -> Int64 { (value + unit / 2) / unit }
        let others = rows.enumerated().filter { $0.offset != place }.reduce(Int64(0)) { $0 + rounded($1.element) }
        let fitting = (rounded(total) - others) * unit
        // Mehr als ein paar Hundertstel dürfen es nie sein, sonst stimmte die Zeile selbst nicht mehr.
        guard abs(fitting - top) <= unit * Int64(rows.count) else { return rows }
        var result = rows
        result[place] = fitting
        return result
    }

    static func number(_ value: Double, digits: Int, locale: Locale) -> String {
        let f = NumberFormatter()
        f.locale = locale
        f.numberStyle = .decimal
        f.minimumFractionDigits = digits
        f.maximumFractionDigits = digits
        f.roundingMode = .halfUp
        return f.string(from: NSNumber(value: value)) ?? String(format: "%.\(digits)f", value)
    }

    /// Videolänge "4:12" bzw. "1:02:05".
    static func duration(_ seconds: Double) -> String {
        let total = Int(seconds.rounded())
        let h = total / 3600, m = (total % 3600) / 60, s = total % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%d:%02d", m, s)
    }
}

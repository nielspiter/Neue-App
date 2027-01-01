import Foundation

/// Trennzeichen der Tabelle nach Region: Mit Dezimalkomma bleibt das Semikolon, mit Dezimalpunkt wird es zum Komma.
/// Sonst zeigt Excel, etwa mit Region USA, die ganze Tabelle in einer einzigen Spalte.
enum TableRegion {
    static func adapted(_ table: String, locale: Locale = .current) -> String {
        guard locale.decimalSeparator == "." else { return table }
        var result: String = ""
        var cell: String = ""
        var quoted: Bool = false
        func finish() {
            let needsQuotes: Bool = cell.contains(",") && !cell.hasPrefix("\"")
            result += needsQuotes ? "\"" + cell + "\"" : cell
            cell = ""
        }
        for character in table {
            if character == "\"" { quoted.toggle() }
            if !quoted && character == ";" {
                finish()
                result += ","
            } else if !quoted && character.isNewline {
                finish()
                result.append(character)
            } else {
                cell.append(character)
            }
        }
        finish()
        return result
    }
}

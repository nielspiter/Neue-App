import Foundation

/// Trennzeichen der Tabelle nach Region: Mit Dezimalkomma bleibt das Semikolon, mit Dezimalpunkt wird es zum Komma.
/// Ausnahme Schweiz und Liechtenstein: Dort trennt Excel trotz Dezimalpunkt mit Semikolon.
/// Sonst zeigt Excel, etwa mit Region USA, die ganze Tabelle in einer einzigen Spalte.
enum TableRegion {
    private static let semicolonRegions: Set<String> = ["CH", "LI"]

    static func adapted(_ table: String, locale: Locale = .current) -> String {
        guard locale.decimalSeparator == ".", !semicolonRegions.contains(locale.region?.identifier ?? "") else { return table }
        var result: String = ""
        var cell: String = ""
        var quoted: Bool = false
        func finish() {
            // Die App kann auf Deutsch stehen, das iPhone auf Region USA: „1,50“ läse Excel dort als 150.
            if cell.range(of: "^\"?-?[0-9]+,[0-9]{1,2}\"?$", options: .regularExpression) != nil { cell = cell.replacingOccurrences(of: ",", with: ".") }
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

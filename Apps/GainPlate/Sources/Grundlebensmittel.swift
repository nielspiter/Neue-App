import Foundation

// Paket GP-0008: Liste häufiger deutscher Grundlebensmittel (nur Namen und Suchwörter, keine Nährwerte).
// Datei: Resources/grundlebensmittel.json, Format: [{ "name": "Weizenmehl", "synonyme": ["Mehl", "…"] }].
// Eingabe für die Suche („häufige Grundlebensmittel zuerst“, Paket GP-0002); hier nur Laden und Abgleichen.

struct Grundlebensmittel: Codable, Equatable {
    var name: String
    var synonyme: [String]

    static let dateiname = "grundlebensmittel"

    /// Liest die Liste aus JSON-Daten.
    static func laden(aus data: Data) throws -> [Grundlebensmittel] {
        try JSONDecoder().decode([Grundlebensmittel].self, from: data)
    }

    /// Liest die mitgelieferte Liste. Leer, falls die Datei fehlt (die Suche funktioniert dann wie bisher).
    static func laden(bundle: Bundle = .main) -> [Grundlebensmittel] {
        guard let url = bundle.url(forResource: dateiname, withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let liste = try? laden(aus: data) else { return [] }
        return liste
    }

    /// Schreibweise zum Vergleichen: klein, ohne Akzente und Umlaute-Striche, ß = ss.
    static func schluessel(_ text: String) -> String {
        text.replacingOccurrences(of: "ß", with: "ss")
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "de_DE"))
            .trimmingCharacters(in: .whitespaces)
    }

    /// Alle Namen und Suchwörter dieses Eintrags in Vergleichsschreibweise.
    var alleSchluessel: Set<String> {
        Set(([name] + synonyme).map(Grundlebensmittel.schluessel))
    }
}

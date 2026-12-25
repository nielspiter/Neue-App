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

    /// Einmal geladen (GP-0044): die mitgelieferte Liste für die Suche der neuen Oberfläche.
    static let alle: [Grundlebensmittel] = laden()

    /// GP-0044 (D182): Namen und Suchwörter (Vergleichsschreibweise) aller Grundlebensmittel, bei denen die Eingabe selbst
    /// Name oder Suchwort ist („milch“ → Vollmilch, Milch, Kuhmilch, …). Leer, wenn die Eingabe kein Grundlebensmittel meint.
    static func gemeinte(_ eingabe: String, in liste: [Grundlebensmittel]) -> Set<String> {
        let key = schluessel(eingabe)
        guard !key.isEmpty else { return [] }
        var out: Set<String> = []
        for eintrag in liste where eintrag.alleSchluessel.contains(key) {
            out.formUnion(eintrag.alleSchluessel)
        }
        return out
    }

    /// Alle Namen und Suchwörter dieses Eintrags in Vergleichsschreibweise.
    var alleSchluessel: Set<String> {
        Set(([name] + synonyme).map(Grundlebensmittel.schluessel))
    }
}

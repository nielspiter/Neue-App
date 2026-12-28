import Foundation

/// Rückfrage beim Prüfen eines eingelesenen Rezepts (Übernahme aus Astras Entwurf): klare Antwortknöpfe statt Freitext.
/// „1 Dose Tomaten“ → „Wie viel enthält die Dose?“ · 400 g · 800 g · Andere · Unbekannt. Die Dose bleibt eine Dose, nur mit Größe.
/// Unsicher gelesene Zeilen („etwas Feta nach Geschmack“) → Menge eingeben oder ohne Menge übernehmen.
/// Reine Funktion: erfindet keine Mengen, schlägt nur übliche Größen vor; die Wahl trifft der Nutzer.
struct ReviewQuestion: Equatable, Sendable {
    enum Kind: Equatable, Sendable {
        /// Gebinde ohne Größe (Dose, Glas, Packung).
        case size(MeasureUnit)
        /// Menge fehlt oder ist vage.
        case amount
        /// Vom Foto undeutlich gelesen: die ganze Zeile ansehen.
        case check
    }

    struct Option: Equatable, Sendable {
        /// Knopf, z. B. „400 g“.
        var label: String
        /// Neue Zutatenzeile, z. B. „1 Dose Tomaten (400 g)“ (wird wie jede Zeile neu gelesen).
        var replacement: String
    }

    var kind: Kind
    var options: [Option]

    /// Übliche Größen je Gebinde in Gramm.
    static let sizes: [MeasureUnit: [Int]] = [
        .can: [400, 800],
        .jar: [250, 500],
        .pack: [250, 500]
    ]

    /// Rückfrage zu einer Zeile, oder nil, wenn die Zeile klar ist.
    /// `doubtful`: Die Texterkennung war sich bei dieser Zeile nicht sicher.
    static func make(for line: IngredientLine, doubtful: Bool = false) -> ReviewQuestion? {
        if !line.isFood { return nil }
        if let q = line.quantity, q > 0, let unit = line.unit, let list = sizes[unit], line.size == nil, !hasSize(line.name),
           !(unit == .pack && isSmallSachet(line.name)) {
            let options = list.map { grams -> Option in
                let size = "\(grams) g"
                return Option(label: size, replacement: line.raw + " (" + Quantity.each(size, count: q, language: line.language) + ")")
            }
            return ReviewQuestion(kind: .size(unit), options: options)
        }
        if !line.confident {
            return ReviewQuestion(kind: .amount, options: [])
        }
        if doubtful { return ReviewQuestion(kind: .check, options: []) }
        return nil
    }

    /// Kleine Tütchen (Backpulver, Vanillezucker, Trockenhefe …): „1 Pck.“ ist dort schon die genaue Menge.
    static func isSmallSachet(_ name: String) -> Bool {
        let words = ["backpulver", "vanill", "hefe", "natron", "puddingpulver", "sahnesteif", "gelatine", "tortenguss", "zitronensäure", "safran",
                     "yeast", "baking", "pudding", "gelatin", "saffron", "custard", "levure", "sucre vanillé", "gélatine", "levadura", "gelatina",
                     "azafrán", "lievito", "vanigl", "zafferano", "fermento", "açafrão", "gist", "bakpoeder", "saffraan", "drożdż", "drozdz",
                     "proszek do pieczenia", "żelatyn", "budyń", "cukier wanil"]
        let lower = name.lowercased()
        return words.contains { lower.contains($0) }
    }

    /// Steht die Größe schon im Namen („(400 g) Tomaten“, „Tomaten, 14 oz“)?
    static func hasSize(_ name: String) -> Bool {
        name.range(of: #"\d+([.,]\d+)?\s?(g|kg|ml|l|cl|oz|lb)\b"#, options: [.regularExpression, .caseInsensitive]) != nil
    }
}

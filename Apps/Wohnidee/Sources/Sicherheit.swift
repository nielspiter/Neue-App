import SwiftUI

/// Kurze Sicherheitshinweise, nur an dem Schritt, zu dem sie gehören. Höchstens zwei.
enum Sicherheit: String, CaseIterable, Identifiable {
    case power, tip, drill, ladder, facade
    var id: String { rawValue }
    var text: String { T("safety.\(rawValue)") }

    /// `isFacade`: Arbeiten außen am Haus.
    static func hints(for change: InteriorProposal.Change, isFacade: Bool) -> [Sicherheit] {
        let title = plain(change.title)
        let whole = plain(change.title + " " + change.detail)
        func has(_ parts: [String], in text: String? = nil) -> Bool { parts.contains { (text ?? title).contains($0) } }

        let isLamp = change.kind == "light" || has(lamp)
        if isFacade {
            var result: [Sicherheit] = isLamp ? [.power] : []
            if !["plants", "outdoor", "layout", "textile", "furniture"].contains(change.kind) { result.append(.facade) }
            return result
        }
        // Holland sagt „kast“, ein deutscher Blumenkasten kippt nicht.
        let isTall = has(tall) || (title.contains("kast") && !title.contains("kasten"))
        let isCurtain = has(curtain)
        var found: Set<Sicherheit> = []
        if isLamp { found.insert(.power) }
        if isLamp, has(ceiling) { found.insert(.ladder) }
        if isTall || (change.kind == "furniture" && !has(low)) { found.formUnion([.tip, .drill]) }
        if isCurtain { found.formUnion([.drill, .ladder]) }
        if has(onWall) || has(drilling, in: whole) { found.insert(.drill) }
        if change.kind == "paint" || has(painting) { found.insert(.ladder) }
        return Array(allCases.filter { found.contains($0) }.prefix(2))
    }

    /// Kleinbuchstaben ohne Akzente.
    private static func plain(_ text: String) -> String {
        text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil).lowercased()
            .replacingOccurrences(of: "ł", with: "l").replacingOccurrences(of: "ß", with: "ss")
    }

    // Wortstämme in allen acht Sprachen: Eigene Schritte haben keine Art, nur einen Namen.
    private static let lamp = ["lamp", "leucht", "light fixture", "lighting", "luminaire", "lustre", "plafonnier", "luminaria", "lampadario",
                               "candeeiro", "verlichting", "oswietlen", "zyrandol", "kinkiet", "steckdose", "power outlet", "prise electrique"]
    private static let ceiling = ["decken", "hangel", "hangend", "pendel", "pendant", "ceiling", "plafon", "suspension", "techo", "colgante", "soffitt", "sospension",
                                  "teto", "suspens", "hanglamp", "sufit", "wiszac"]
    private static let tall = ["regal", "schrank", "kommode", "vitrine", "shelf", "shelv", "bookcase", "wardrobe", "cabinet", "dresser", "chest of drawers",
                               "etagere", "armoire", "commode", "bibliotheque", "estanter", "armario", "comoda", "librer", "scaffal", "armadi", "cassettier",
                               "mensol", "estante", "roupeiro", "szaf", "komod", "polka", "polki", "polek"]
    private static let low = ["tisch", "sofa", "couch", "sessel", "stuhl", "hocker", "bank", "bett", "table", "chair", "stool", "bench", "bed", "canape",
                              "fauteuil", "chaise", "tabouret", "banc", "lit ", "mesa", "sillon", "silla", "taburete", "banco", "cama", "tavol", "divan", "tapis", "tappet",
                              "poltron", "sedi", "sgabell", "panca", "letto", "cadeir", "tafel", "stoel", "kruk", "stol", "kanap", "fotel", "krzesl",
                              "taboret", "lawk", "lozk"]
    private static let curtain = ["vorhang", "gardine", "curtain", "rideau", "cortina", "tende ", "tenda", "gordijn", "zaslon", "firan"]
    private static let onWall = ["spiegel", "mirror", "miroir", "espejo", "specchi", "espelho", "lustro", "bilder", "wandbild", "picture", "tableau", "cuadro",
                                 "quadr", "schilderij", "obraz", "garderobe", "coat rack", "hooks"]
    private static let drilling = ["bohr", "drill", "percer", "percage", "taladr", "trapan", "forare", "furar", " boren", "gaten boren", "wierc"]
    private static let painting = ["streich", "paint", "peind", "peinture", "pintar", "pintura", "tintegg", "dipinger", "pitturar", "verven", "schilderen", "malowa"]
}

/// Die Hinweise als ruhige Zeilen mit Zeichen, für Schritt, Vorschlag und Raum gleich.
struct SicherheitsZeilen: View {
    let hints: [Sicherheit]

    var body: some View {
        if !hints.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                ForEach(hints) { hint in
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Image(systemName: "exclamationmark.shield").font(.system(size: 14, weight: .semibold)).accessibilityHidden(true)
                        Text(hint.text).fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(T("safety.label") + ": " + hint.text)
                }
            }
            .font(Grundriss.note)
            .foregroundStyle(Grundriss.ink)
            .multilineTextAlignment(.leading)
        }
    }
}

import SwiftUI

/// Kurze Sicherheitshinweise, nur an dem Schritt, zu dem sie gehören. Höchstens zwei.
enum Sicherheit: String, CaseIterable, Identifiable {
    case power, tip, drill, ladder, facade
    var id: String { rawValue }
    var text: String { T("safety.\(rawValue)") }

    /// `isFacade`: Arbeiten außen am Haus.
    static func hints(for change: InteriorProposal.Change, isFacade: Bool) -> [Sicherheit] {
        let title = plain(change.title)
        let words = Set(Self.words(title))
        // „Hält ohne Bohren“ ist keine Bohrarbeit. Steht daneben noch ein anderes Bohren, bleibt der Hinweis.
        let full = plain(change.title + " . " + change.detail)
        let whole = withoutNegatedDrilling(full)
        let isGlued = whole != full && !drilling.contains { whole.contains($0) }
        func has(_ parts: [String], in text: String? = nil) -> Bool { parts.contains { (text ?? title).contains($0) } }

        let isLamp = change.kind == "light" || has(lamp)
        if isFacade {
            var result: [Sicherheit] = isLamp ? [.power] : []
            if !["plants", "outdoor", "layout", "textile", "furniture"].contains(change.kind) { result.append(.facade) }
            return result
        }
        // Holland sagt „kast“, ein deutscher Blumenkasten kippt nicht.
        // Ein Lowboard kippt nicht; das Regal darüber schon, darum nur das flache Möbel aus dem Namen nehmen.
        let rest = flat.reduce(title) { $0.replacingOccurrences(of: $1, with: " ") }
        let isTall = has(tall, in: rest) || (rest.contains("kast") && !rest.contains("kasten"))
        let isLow = has(low) || rest != title || !words.isDisjoint(with: lowWords)
        let isCurtain = has(curtain) || !words.isDisjoint(with: curtainWords)
        let isScreen = has(screen, in: rest) || words.contains("tv") || words.contains("tele")
        let isPainting = change.kind == "paint" || has(painting)
        let hangsOnWall = has(onWall) || (isScreen && rest == title && words.contains(where: Farbziel.isWallWord))
            || (!isLow && !isPainting && change.kind != "layout" && (has(toWall, in: " " + title) || has(mounting, in: whole)))
        var found: Set<Sicherheit> = []
        if isLamp { found.insert(.power) }
        if isLamp, has(ceiling) { found.insert(.ladder) }
        if isTall || (change.kind == "furniture" && !isLow) { found.formUnion([.tip, .drill]) }
        if isCurtain { found.formUnion([.drill, .ladder]) }
        if hangsOnWall || has(drilling, in: whole) { found.insert(.drill) }
        // Hohe Möbel bleiben: Gegen Kippen hilft nur eine feste Verbindung zur Wand.
        if isGlued, !found.contains(.tip) { found.remove(.drill) }
        if isPainting { found.insert(.ladder) }
        return Array(allCases.filter { found.contains($0) }.prefix(2))
    }

    /// Kleinbuchstaben ohne Akzente.
    static func plain(_ text: String) -> String {
        text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil).lowercased()
            .replacingOccurrences(of: "ł", with: "l").replacingOccurrences(of: "ß", with: "ss")
    }

    static func words(_ text: String) -> [String] { text.split { !$0.isLetter && !$0.isNumber }.map(String.init) }

    private static func withoutNegatedDrilling(_ text: String) -> String {
        let pattern = "(?<!nicht |not |pas |no |non |nao |niet |nie )\\b(?:ohne (?:zu )?bohr\\w*|bohrfrei\\w*|kein\\w* bohr\\w*|without (?:any )?drill\\w*|no[- ]drill\\w*|drill[- ]free"
            + "|sans perc\\w*|sin taladr\\w*|senza (?:forare|fori|trapan\\w*)|sem furar|sem furos|zonder (?:te )?boren|bez wierc\\w*)"
        return text.replacingOccurrences(of: pattern, with: " ", options: .regularExpression)
    }

    // Wortstämme in allen acht Sprachen: Eigene Schritte haben keine Art, nur einen Namen.
    private static let lamp = ["lamp", "leucht", "light fixture", "lighting", "luminaire", "lustre", "plafonnier", "luminaria", "lampadario",
                               "candeeiro", "verlichting", "oswietlen", "zyrandol", "kinkiet", "steckdose", "power outlet", "prise electrique"]
    private static let ceiling = ["decken", "hangel", "hangend", "pendel", "pendant", "ceiling", "plafon", "suspension", "techo", "colgante", "soffitt", "sospension",
                                  "teto", "suspens", "hanglamp", "sufit", "wiszac"]
    static let tall = ["regal", "schrank", "kommode", "vitrine", "shelf", "shelv", "bookcase", "wardrobe", "cabinet", "dresser", "chest of drawers",
                               "etagere", "armoire", "commode", "bibliotheque", "estanter", "armario", "comoda", "librer", "scaffal", "armadi", "cassettier",
                               "mensol", "estante", "roupeiro", "szaf", "komod", "polka", "polki", "polek"]
    static let low = ["tisch", "sofa", "couch", "sessel", "stuhl", "hocker", "bank", "bett", "table", "chair", "stool", "bench", "canape",
                              "fauteuil", "chaise", "tabouret", "banc", "mesa", "sillon", "silla", "taburete", "banco", "cama", "tavol", "divan", "tapis", "tappet",
                              "poltron", "sedi", "sgabell", "panca", "letto", "cadeir", "tafel", "stoel", "kruk", "stol", "kanap", "fotel", "krzesl",
                              "taboret", "lawk", "lozk", "teppich", "carpet", "alfombra", "vloerkleed", "karpet", "dywan", "pouf", "poef"]
    /// Kurze Wörter nur als ganzes Wort: „bed“ steckt in „bedroom“, „rug“ in vielen anderen.
    static let lowWords: Set<String> = ["bed", "beds", "daybed", "lit", "lits", "rug", "rugs", "puf", "pufs", "pufy", "puff", "puffs", "laufer", "tapete", "tapetes"]
    /// Flache Möbel, deren Name nach Schrank klingt oder sonst nirgends steht.
    private static let flat = ["lowboard", "low board", "low cabinet", "niedriger schrank", "fernsehtisch", "tv-schrank", "tv schrank", "tv-mobel", "tv stand", "tv unit", "tv cabinet",
                               "meuble tv", "meuble bas", "mueble tv", "mueble bajo", "mueble para la tele", "mobile tv", "mobile basso", "mobile porta tv", "porta tv",
                               "movel tv", "movel de tv", "movel baixo", "movel para tv", "tv-meubel", "tv meubel", "tv-kast", "tv kast", "laag kastje", "lage kast",
                               "szafka rtv", "szafka tv", "szafke rtv", "szafke tv", "niska szafka", "niska komoda", "szafka pod telewizor", "szafke pod telewizor"]
    private static let screen = ["fernseh", "televis", "telewiz", "beamer"]
    /// Etwas kommt an die Wand; außer bei Farbe und bei Möbeln, die nur dorthin gerückt werden.
    private static let toWall = [" an die wand", " an der wand", " on the wall", " to the wall", " au mur", " a la pared", " en la pared", " alla parete", " a parete",
                                 " al muro", " a muro", " na parede", " a parede", " aan de muur", " aan de wand", " na scian", " do scian"]
    private static let mounting = ["wandhalter", "wandmontage", "wall mount", "wall-mount", "wall bracket", "dubel", "cheville", "tassell"]
    private static let curtain = ["vorhang", "gardine", "curtain", "rideau", "cortina", "tenda", "jalousie", "plissee", "blinds", "persiana", "zaluzj", "rolet", "gordijn", "zaslon", "firan"]
    private static let curtainWords: Set<String> = ["tende", "tendine", "rollo", "rollos", "estor", "estores", "stores"]
    private static let onWall = ["spiegel", "mirror", "miroir", "espejo", "specchi", "espelho", "lustro", "bilder", "wandbild", "picture", "tableau", "cuadro",
                                 "quadr", "schilderij", "obraz", "garderobe", "coat rack", "hooks"]
    private static let drilling = ["bohr", "drill", "percer", "percage", "taladr", "trapan", "forare", "furar", " boren", "gaten boren", "wierc"]
    static let painting = ["streich", "paint", "peind", "peinture", "pintar", "pintura", "tintegg", "dipinger", "pitturar", "verven", "schilderen", "malowa"]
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

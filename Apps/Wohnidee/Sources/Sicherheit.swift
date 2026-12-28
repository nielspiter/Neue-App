import SwiftUI

/// Kurze Sicherheitshinweise, nur an dem Schritt, zu dem sie gehören. Höchstens zwei; drei nur, wenn Strom, Kippen und Bohren
/// zusammenkommen (hoher TV-Schrank mit Licht): Sonst verdrängte das Kippen den Hinweis auf Leitungen in der Wand.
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
        let rest = title.replacingOccurrences(of: flatPattern, with: " ", options: .regularExpression)
        // „Tv-kast hoog“ ist kein flaches Möbel mehr.
        let isRaised = rest != title && !["light", "paint"].contains(change.kind) && !Set(Self.words(rest.replacingOccurrences(of: "high gloss", with: " ").replacingOccurrences(of: "high-gloss", with: " ")))
            .isDisjoint(with: heights)
        let isTall = isRaised || has(tall, in: rest) || (rest.contains("kast") && !rest.contains("kasten"))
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
        // Hängende Möbel tragen Gewicht: Der Hinweis bleibt, auch bei flachen und auch, wenn „ohne Bohren“ dabeisteht.
        if hangs(change, title: title, full: full, isFlat: rest != title, isLow: isLow) { found.insert(.drill) }
        if isPainting { found.insert(.ladder) }
        let limit = found.isSuperset(of: [.power, .tip, .drill]) ? 3 : 2
        return Array(allCases.filter { found.contains($0) }.prefix(limit))
    }

    /// Hängt das Stück an der Wand, statt zu stehen? „Schwebendes Lowboard“, „Meuble TV suspendu“, „Bett, Kopfteil an die Wand schrauben“.
    /// Im Zweifel ja: Ein Hinweis zu viel schadet nicht, ein fehlender schon.
    private static func hangs(_ change: InteriorProposal.Change, title: String, full: String, isFlat: Bool, isLow: Bool) -> Bool {
        guard change.kind != "paint", change.kind != "light" else { return false }
        func hasWord(_ text: String, _ stems: [String]) -> Bool { words(text).contains { word in stems.contains { word.hasPrefix($0) } } }
        // „Wall-mounted“ sind zwei Wörter.
        func isHanging(_ text: String) -> Bool { hasWord(text, hanging) || onWallMounted.contains { text.contains($0) } }
        func hasWall(_ text: String) -> Bool { toWall.contains { (" " + text).contains($0) } }
        // „Hängelampe über dem Sideboard“ ist eine Lampe, „Schwebendes Lowboard mit Beleuchtung“ ein Möbel.
        let lampAt = lamp.compactMap { title.range(of: $0)?.lowerBound }.min()
        let pieceAt = title.range(of: flatPattern, options: .regularExpression)?.lowerBound
            ?? (boards + low).compactMap { title.range(of: $0)?.lowerBound }.min()
        if let lampAt, change.kind != "furniture" {
            guard let pieceAt, pieceAt < lampAt else { return false }
        }
        let isBoard = isFlat || boards.contains { title.contains($0) }
        let isPiece = isBoard || isLow || change.kind == "furniture"
        if isPiece, change.kind != "plants", isHanging(title) { return true }
        if isBoard, isHanging(full) || (change.kind != "layout" && hasWall(full)) { return true }
        // Aufhängen oder festschrauben und die Wand im selben Satz.
        return full.components(separatedBy: CharacterSet(charactersIn: ".!?;\n")).contains { sentence in
            (hasWord(sentence, hanging) || (isPiece && hasWord(sentence, fastening))) && hasWall(sentence)
        }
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
    static let low = ["tisch", "sofa", "couch", "sessel", "stuhl", "hocker", "bank", "bett", "chair", "stool", "bench", "canape",
                              "fauteuil", "chaise", "tabouret", "banc", "mesa", "sillon", "silla", "taburete", "banco", "cama", "tavol", "divan", "tapis", "tappet",
                              "poltron", "sedi", "sgabell", "panca", "letto", "cadeir", "tafel", "stoel", "kruk", "stol", "kanap", "fotel", "krzesl",
                              "taboret", "lawk", "lozk", "teppich", "carpet", "alfombra", "vloerkleed", "karpet", "dywan", "pouf", "poef"]
    /// Kurze Wörter nur als ganzes Wort: „bed“ steckt in „bedroom“, „rug“ in vielen anderen, „table“ in „portable“ und „tablette murale“.
    static let lowWords: Set<String> = ["bed", "beds", "daybed", "lit", "lits", "rug", "rugs", "puf", "pufs", "pufy", "puff", "puffs", "laufer", "tapete", "tapetes",
                                        "table", "tables", "sidetable", "sidetables"]
    /// Flache Möbel, deren Name nach Schrank klingt oder sonst nirgends steht.
    private static let flat = ["lowboard", "low board", "low cabinet", "niedriger schrank", "fernsehtisch", "tv-schrank", "tv schrank", "tv-mobel", "tv stand", "tv unit", "tv cabinet",
                               "meuble tv", "meuble bas", "mueble tv", "mueble bajo", "mueble para la tele", "mobile tv", "mobile basso", "mobile porta tv", "porta tv",
                               "movel tv", "movel de tv", "movel baixo", "movel para tv", "tv-meubel", "tv meubel", "tv-kast", "tv kast", "laag kastje", "lage kast",
                               "szafka rtv", "szafka tv", "szafke rtv", "szafke tv", "niska szafka", "niska komoda", "szafka pod telewizor", "szafke pod telewizor"]
    /// Nur ganze Wörter, höchstens mit einer Endung der Mehrzahl: „low cabinet“ steckt sonst in „yellow cabinet“.
    private static let flatPattern = "\\b(?:fernseh|media)?(?:" + flat.joined(separator: "|") + ")(?:e|en|s|n|er|es)?\\b"
    /// Damit ist auch ein TV-Schrank hoch genug zum Kippen.
    private static let heights: Set<String> = ["hoch", "hohe", "hoher", "hohes", "hohen", "high", "tall", "haut", "haute", "hauts", "hautes", "alto", "alta", "altos", "altas", "alti", "alte",
                                               "hoog", "hoge", "wysoki", "wysoka", "wysokie", "wysokiej"]
    /// Hängen und schweben, als Wortanfang.
    private static let hanging = ["hang", "aufhang", "aufgehang", "aufzuhang", "wandhang", "schweb", "freischweb", "wandmont", "wandklapp", "wandtisch", "wandbord", "wandboard",
                                  "float", "hung", "suspend", "wallmount", "wallhung", "suspendu", "accroch", "mural", "flottant",
                                  "colgante", "colgar", "colgad", "suspendid", "flotante", "sospes", "appes", "append", "pensil",
                                  "suspens", "flutuante", "pendur", "zwevend", "ophang", "opgehang", "wandgehang", "wandmeubel",
                                  "wiszac", "powies", "zawies", "podwiesz", "nascienn"]
    private static let onWallMounted = ["wall-mount", "wall mount", "wall-hung", "wall hung", "wandhalter", "wall bracket"]
    /// Festmachen, als Wortanfang; zählt nur zusammen mit der Wand.
    private static let fastening = ["montier", "montage", "befestig", "festmach", "festgemacht", "schraub", "geschraub", "festgeschraub", "angeschraub", "festschraub", "anschraub", "verschraub", "anbring", "angebracht", "mount", "fix", "fasten", "attach", "screw",
                                    "secure", "install", "viss", "fij", "ancl", "sujet", "atornill", "fiss", "avvit", "monta", "aparafus", "prend", "bevestig", "schroe", "geschroe", "vastschroe", "vastgeschroe", "vastgezet", "monter",
                                    "przymoc", "przykrec", "zamont", "mocowan"]
    /// Flache Stücke zum Abstellen, die es auch hängend gibt.
    private static let boards = ["board", "konsol", "consol", "nachttisch", "nachtkast", "nightstand", "chevet", "meuble", "mueble", "mobile", "movel", "meubel", "mebel", "buffet", "credenza",
                                 "aparador", "dressoir", "unit", "szafk"]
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

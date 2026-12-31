import Foundation

/// Eine Zutat, die für ein geplantes Gericht noch fehlt.
struct Luecke: Equatable, Sendable {
    /// Stelle in der Zutatenliste.
    var zutat: Int
    /// Ein Teil ist schon da: Die Menge aus dem Rezept wäre dann falsch.
    var teil: Bool
}

/// Was für ein Gericht fehlt und wofür der Einkauf ist (neue Startseite).
enum Luecken {
    /// Fehlende Zutaten eines Rezepts, nach derselben Regel wie „Es fehlen noch 3 Zutaten“.
    static func finde(_ lines: [IngredientLine], rows: [ShoppingProgress.Row], recipe: String, before: Set<String> = []) -> [Luecke] {
        let missing = ShoppingProgress.missingRows(rows, for: recipe, before: before)
        guard !missing.isEmpty else { return [] }
        var out: [Luecke] = []
        for (index, line) in lines.enumerated() {
            guard let row = missing.first(where: { ShoppingMerger.gehoert(line, zu: $0.full.id) }) else { continue }
            out.append(Luecke(zutat: index, teil: row.had != nil))
        }
        return out
    }

    /// Höchstens drei bekommen ein Schild: was dem Gericht den Namen gibt zuerst, dann das Schwerste.
    static func schilder(_ luecken: [Luecke], zutaten: [RezeptZutat], hoechstens: Int = 3) -> [Luecke] {
        let bekannt = luecken.filter { zutaten.indices.contains($0.zutat) }
        let reihe = bekannt.sorted { a, b in
            let links = zutaten[a.zutat], rechts = zutaten[b.zutat]
            if links.inTitle != rechts.inTitle { return links.inTitle }
            if links.grams != rechts.grams { return links.grams > rechts.grams }
            return a.zutat < b.zutat
        }
        return Array(reihe.prefix(hoechstens))
    }

    /// Ein geplantes Gericht dieser Woche.
    struct Mahl: Equatable, Sendable {
        /// Kalendertag „2027-01-15“.
        var tag: String
        var recipe: String
    }

    enum Wofuer: Equatable, Sendable {
        case heute
        /// Ein einziges Gericht an einem späteren Tag.
        case gericht(String, tag: String)
        case heuteUnd(tag: String)
    }

    /// Für wen eingekauft wird, nur wenn es sich in einer kurzen Zeile ganz stimmig sagen lässt, sonst nil.
    static func wofuer(_ rows: [ShoppingProgress.Row], mahle: [Mahl], heute: String) -> Wofuer? {
        let open = rows.filter { $0.state == .open }
        guard !open.isEmpty else { return nil }
        var fehlt: [Mahl] = []
        for mahl in mahle where mahl.tag >= heute {
            let sooner = Set(mahle.filter { $0.tag <= mahl.tag }.map(\.recipe))
            if ShoppingProgress.missing(open, for: mahl.recipe, before: sooner) > 0 { fehlt.append(mahl) }
        }
        // Steht noch etwas für ein anderes Rezept auf der Liste, wäre die Zeile falsch.
        let namen = Set(fehlt.map(\.recipe))
        guard open.allSatisfy({ !namen.isDisjoint(with: $0.full.recipes) }) else { return nil }
        let tage = Set(fehlt.map(\.tag)).sorted()
        guard let first = tage.first, let last = tage.last else { return nil }
        if tage.count == 1 {
            if first == heute { return .heute }
            return fehlt.count == 1 ? .gericht(fehlt[0].recipe, tag: first) : nil
        }
        return tage.count == 2 && first == heute ? .heuteUnd(tag: last) : nil
    }
}

/// Maße der neuen Startseite.
enum StartMass {
    static let luecke: CGFloat = 6

    /// Kante einer Wochenkachel: sieben nebeneinander mit Abstand, höchstens 48.
    static func kachel(seite breite: CGFloat) -> CGFloat {
        let frei: CGFloat = breite - 40 - 6 * luecke
        return min(48, max(32, (frei / 7).rounded(.down)))
    }

    /// Bildhöhe: Titel, Knöpfe, Woche und Einkauf bleiben im ersten Bild, auf kleinen iPhones wird das Bild niedriger.
    static func bild(ganz: CGFloat, sichtbar: CGFloat) -> CGFloat {
        let platz: CGFloat = max(sichtbar * 0.39, sichtbar - 384)
        return min(ganz, platz).rounded()
    }
}

/// Ein Gericht in einem Wort für die schmale Wochenkachel: „Zitronen-Risotto“ wird „Risotto“, „Ofengemüse mit Feta“ „Ofengemüse“.
/// Immer ein Wort aus dem Titel, nie ein erfundenes. Der ganze Titel steht im Plan und wird vorgelesen.
enum KurzName {
    /// Ab diesen Wörtern folgt nur noch die Beschreibung.
    private static let bindewoerter: Set<String> = [
        "mit", "und", "im", "in", "auf", "aus", "nach", "vom", "von", "für", "ohne", "zu", "with", "and", "of", "on", "from", "without",
        "met", "en", "op", "uit", "van", "zonder", "avec", "et", "au", "aux", "à", "de", "du", "des", "sans", "con", "y", "a", "al", "del",
        "sin", "alla", "alle", "ai", "agli", "di", "e", "senza", "com", "ao", "do", "da", "sem", "z", "ze", "i", "na", "w", "bez", "&", "+"
    ]
    /// Dort steht das Gericht am Ende („Apple cake“), in den übrigen Sprachen am Anfang („Torta salata“).
    private static let gerichtAmEnde: Set<String> = ["de", "en", "nl"]

    static func von(_ titel: String, sprache: String) -> String {
        let vorne: Substring = titel.split(whereSeparator: { "(,:|–".contains($0) }).first ?? ""
        let alle: [String] = vorne.split(whereSeparator: \.isWhitespace).map(String.init)
        guard let erstes = alle.first else { return titel.trimmingCharacters(in: .whitespacesAndNewlines) }
        var kern: [String] = [erstes]
        for wort in alle.dropFirst() {
            if bindewoerter.contains(wort.lowercased()) { break }
            kern.append(wort)
        }
        let amEnde: Bool = gerichtAmEnde.contains(sprache)
        let wort: String = (amEnde ? kern.last : kern.first) ?? erstes
        // „Zitronen-Risotto“: Im Deutschen und Niederländischen trägt der letzte Teil die Bedeutung.
        guard amEnde, sprache != "en", let teil = wort.split(separator: "-").last, teil.count >= 3 else { return wort }
        return teil.prefix(1).uppercased() + teil.dropFirst()
    }
}

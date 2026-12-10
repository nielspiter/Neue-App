import Foundation

/// Paket WW-0011: Kategoriepfad je Teil für Kleinanzeigen und Vinted, abgeleitet aus `item.category` (dem Wort der KI für
/// die Art des Teils) und `item.audience`. Nur hinter dem Schalter `NewSurface.isOn`. Hier steht ohne Oberfläche, was die
/// Zeile zeigt, was eine Wahl bewirkt und welche Zeile in den Übergabetext kommt; `PlatformCategoryRow` zeigt es nur an.
///
/// Ehrlichkeit: Der Pfad ist ein Vorschlag, den der Verkäufer ändern kann, keine amtliche Zuordnung der Plattform. Ist die
/// Art unbekannt oder fehlt eine nötige Angabe (z. B. Damen oder Herren), steht „bitte wählen“, nie ein geratener Pfad.
///
/// Gespeichert wird eine Wahl wie die Bestätigungen in derselben Menge `confirmed` (am Teil `confirmedFacts`), mit eigenen
/// Kennungen „pcat.for.<bereich>“ und „pcat.kind.<art>“. So gilt sie für Stapel und Übergabe, ohne neues Datenfeld.
enum PlatformCategory {
    /// Für wen das Teil ist. Vinted und Kleinanzeigen trennen Kleidung und Schuhe danach.
    enum Audience: String, CaseIterable, Hashable {
        case women, men, girls, boys

        var isKids: Bool { self == .girls || self == .boys }
    }

    /// Art des Teils, so grob, wie beide Plattformen sie gemeinsam unterscheiden.
    enum Kind: String, CaseIterable, Hashable {
        case jeans, trousers, dress, skirt, top
        case shirtBlouse = "shirt_blouse"
        case knit
        case jacketCoat = "jacket_coat"
        case blazerSuit = "blazer_suit"
        case sportswear, shoes, sneakers, boots, bag, accessory

        var isShoes: Bool { self == .shoes || self == .sneakers || self == .boots }
        var isClothing: Bool { !isShoes && self != .bag && self != .accessory }
    }

    static let audiencePrefix = "pcat.for."
    static let kindPrefix = "pcat.kind."

    /// Nur diese Plattformen bekommen eine Kategoriezeile (eBay ist nicht Teil von WW-0011).
    static func supports(_ platform: ListingPlatform) -> Bool {
        platform == .kleinanzeigen || platform == .vinted
    }

    // MARK: Art aus dem Wort der KI

    /// Eine Regel: trifft, wenn ein Wort einen der Wortteile enthält (und keinen aus `unless`) oder genau ein Wort aus `exact` ist.
    /// `kind == nil` heißt: bewusst unbekannt („bitte wählen“), z. B. Badeanzug oder Unterwäsche.
    private struct Rule {
        let kind: Kind?
        let stems: [String]
        var exact: [String] = []
        var unless: [String] = []

        func matches(_ word: String) -> Bool {
            if exact.contains(word) { return true }
            return stems.contains { word.contains($0) } && !unless.contains { word.contains($0) }
        }
    }

    /// Reihenfolge zählt: „Jeansjacke“ ist eine Jacke, „Jeansrock“ ein Rock, „Strickjacke“ und „Sweatshirt“ sind Pullover,
    /// „Handschuhe“ sind keine Schuhe, „Jumpsuit“ ist kein Anzug, „Bootcut-Jeans“ sind keine Stiefel, „Baggy“ ist keine Tasche.
    private static let rules: [Rule] = [
        Rule(kind: nil, stems: ["jumpsuit", "overall", "playsuit", "badeanzug", "bikini", "badehose", "swimsuit", "bademode",
                                "schlafanzug", "pyjama", "strampler", "unterhose", "unterwäsche", "dessous", "boxershorts",
                                "socke", "strumpf", "unterhemd", "lingerie", "underwear", "bademantel", "schneeanzug"]),
        Rule(kind: .accessory, stems: ["handschuh", "glove"]),
        Rule(kind: .boots, stems: ["stiefel", "boots", "booties"]),
        Rule(kind: .sneakers, stems: ["sneaker", "turnschuh", "trainers"]),
        Rule(kind: .shoes, stems: ["schuh", "shoe", "pumps", "loafer", "sandal", "ballerina", "slipper", "mokassin", "espadrille",
                                   "clogs", "heels", "pantolette", "zehentrenner"]),
        Rule(kind: .bag, stems: ["tasche", "rucksack", "backpack", "clutch", "handbag", "shopper"], exact: ["bag", "bags"]),
        Rule(kind: .sportswear, stems: ["sport", "trainingsanzug", "trainingsjacke", "trainingshose", "tracksuit", "trikot",
                                        "activewear", "radhose", "funktionsshirt"]),
        Rule(kind: .knit, stems: ["strickjacke", "cardigan", "sweatjacke"]),
        Rule(kind: .jacketCoat, stems: ["jacke", "mantel", "parka", "anorak", "coat", "jacket", "weste", "gilet", "blouson",
                                        "poncho"], exact: ["vest", "cape"], unless: ["westernhemd", "westernbluse"]),
        Rule(kind: .blazerSuit, stems: ["blazer", "sakko", "anzug", "kostüm", "suit"]),
        Rule(kind: .dress, stems: ["kleid", "dress"], unless: ["kleidung"]),
        Rule(kind: .skirt, stems: ["rock", "skirt"]),
        Rule(kind: .knit, stems: ["pullover", "pulli", "strick", "sweat", "hoodie", "sweater", "jumper", "knit", "troyer",
                                  "rollkragen"]),
        Rule(kind: .jeans, stems: ["jeans", "denim"], unless: ["hemd", "shirt", "bluse"]),
        Rule(kind: .trousers, stems: ["hose", "trousers", "pants", "chino", "leggings", "shorts", "jogger", "culotte", "cargo"]),
        Rule(kind: .shirtBlouse, stems: ["bluse", "blouse", "hemd", "tunika"]),
        Rule(kind: .top, stems: ["shirt", "top", "polo", "longsleeve"], unless: ["laptop"]),
        Rule(kind: .accessory, stems: ["schal", "tuch", "mütze", "beanie", "gürtel", "krawatte", "scarf", "belt", "sonnenbrille",
                                       "sunglasses"], exact: ["hut", "hat", "cap", "basecap"])
    ]

    /// Art aus dem Wort der KI (`item.category`, deutsch oder englisch). `nil` = unbekannt: dann „bitte wählen“.
    static func suggestedKind(category: String) -> Kind? {
        let words = category.lowercased()
            .split(whereSeparator: { !$0.isLetter })
            .map(String.init)
        guard !words.isEmpty else { return nil }
        for rule in rules where words.contains(where: { rule.matches($0) }) {
            return rule.kind
        }
        return nil
    }

    /// Bereich aus `item.audience`. Nur „women“ und „men“ sind eindeutig; „kids“ (ohne Mädchen oder Jungen), „unisex“
    /// und „unknown“ bleiben offen, der Verkäufer wählt.
    static func suggestedAudience(_ audience: String) -> Audience? {
        switch audience.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "women": return .women
        case "men": return .men
        default: return nil
        }
    }

    // MARK: Wahl des Verkäufers

    static func id(_ audience: Audience) -> String { audiencePrefix + audience.rawValue }
    static func id(_ kind: Kind) -> String { kindPrefix + kind.rawValue }

    static func chosenAudience(_ confirmed: Set<String>) -> Audience? {
        Audience.allCases.first { confirmed.contains(id($0)) }
    }

    static func chosenKind(_ confirmed: Set<String>) -> Kind? {
        Kind.allCases.first { confirmed.contains(id($0)) }
    }

    /// Hat der Verkäufer hier selbst etwas gewählt?
    static func hasChoice(_ confirmed: Set<String>) -> Bool {
        confirmed.contains { $0.hasPrefix(audiencePrefix) || $0.hasPrefix(kindPrefix) }
    }

    /// Bereich: Wahl des Verkäufers, sonst der eindeutige Bereich der Auswertung.
    static func audience(_ analysis: ResaleAnalysis, confirmed: Set<String>) -> Audience? {
        chosenAudience(confirmed) ?? suggestedAudience(analysis.item.audience)
    }

    /// Art: Wahl des Verkäufers, sonst aus dem Wort der KI.
    static func kind(_ analysis: ResaleAnalysis, confirmed: Set<String>) -> Kind? {
        chosenKind(confirmed) ?? suggestedKind(category: analysis.item.category)
    }

    // MARK: Zuordnungstabelle

    /// Zuordnung Art und Bereich → Kategoriepfad je Plattform. Stand: 6.12.2026.
    /// Prüfung WW-0016 (6.12.2026): Geprüft werden sollten die öffentlichen Kategorie-Seiten ohne Anmeldung, nämlich
    /// kleinanzeigen.de (Kategorie Mode & Beauty) und der Katalog auf vinted.de (Damen, Herren, Kinder); genaue Adressen
    /// erst bei der Prüfung festhalten. Beide Hosts waren am 6.12.2026 aus der Arbeitsumgebung gesperrt (Proxy 403, Name nicht auflösbar).
    /// Darum sind alle Pfade NICHT GEPRÜFT: Sie stehen noch nach dem bekannten Aufbau (Stand WW-0011), nichts wurde
    /// korrigiert und nichts geraten. Vor der Freigabe (`NewSurface.released`) die Pfade Zeile für Zeile gegen diese
    /// Seiten abgleichen und hier URL und Datum der echten Prüfung eintragen. In der App heißt der Pfad stets „Vorschlag“.
    /// Die Namen sind Eigennamen der deutschen Plattformen und werden darum nicht übersetzt.
    /// `nil` = kein Pfad ohne Raten (Art unbekannt, Bereich nötig und offen, oder die Art gibt es im Bereich nicht).
    static func path(kind: Kind?, audience: Audience?, platform: ListingPlatform) -> String? {
        guard let kind else { return nil }
        let parts: [String]?
        switch platform {
        case .kleinanzeigen: parts = kleinanzeigen(kind, audience)
        case .vinted: parts = vinted(kind, audience)
        case .ebay: parts = nil
        }
        return parts.map { $0.joined(separator: " > ") }
    }

    private static func kleinanzeigen(_ kind: Kind, _ audience: Audience?) -> [String]? {
        // Taschen und Accessoires stehen bei Kleinanzeigen ohne Bereich.
        if kind == .bag || kind == .accessory { return ["Mode & Beauty", "Taschen & Accessoires"] }
        guard let audience else { return nil }
        if audience.isKids {
            if (kind == .dress || kind == .skirt) && audience == .boys { return nil }
            return ["Familie, Kind & Baby", kind.isShoes ? "Baby- & Kinderschuhe" : "Baby- & Kinderkleidung"]
        }
        if kind.isShoes { return ["Mode & Beauty", audience == .women ? "Damenschuhe" : "Herrenschuhe"] }
        let women = audience == .women
        let leaf: String?
        switch kind {
        case .jeans: leaf = "Jeans"
        case .trousers: leaf = "Hosen"
        case .dress: leaf = women ? "Kleider" : nil
        case .skirt: leaf = women ? "Röcke" : nil
        case .top: leaf = "Shirts & Tops"
        case .shirtBlouse: leaf = women ? "Blusen & Tuniken" : "Hemden"
        case .knit: leaf = "Pullover"
        case .jacketCoat: leaf = "Jacken & Mäntel"
        case .blazerSuit: leaf = "Anzüge"
        case .sportswear: leaf = "Sportbekleidung"
        case .shoes, .sneakers, .boots, .bag, .accessory: leaf = nil
        }
        guard let leaf else { return nil }
        return ["Mode & Beauty", women ? "Damenbekleidung" : "Herrenbekleidung", leaf]
    }

    private static func vinted(_ kind: Kind, _ audience: Audience?) -> [String]? {
        guard let audience else { return nil }
        switch audience {
        case .girls, .boys:
            if (kind == .dress || kind == .skirt) && audience == .boys { return nil }
            let top = ["Kinder", audience == .girls ? "Mädchen" : "Jungen"]
            if kind.isShoes { return top + ["Schuhe"] }
            if kind == .bag || kind == .accessory { return top + ["Accessoires"] }
            return top
        case .women, .men:
            let women = audience == .women
            let top = women ? "Damen" : "Herren"
            switch kind {
            case .shoes: return [top, "Schuhe"]
            case .sneakers: return [top, "Schuhe", "Sneaker"]
            case .boots: return [top, "Schuhe", "Stiefel"]
            case .bag: return women ? [top, "Taschen"] : [top, "Accessoires", "Taschen & Rucksäcke"]
            case .accessory: return [top, "Accessoires"]
            default: break
            }
            let leaf: String?
            switch kind {
            case .jeans: leaf = "Jeans"
            case .trousers: leaf = women ? "Hosen & Leggings" : "Hosen"
            case .dress: leaf = women ? "Kleider" : nil
            case .skirt: leaf = women ? "Röcke" : nil
            case .top, .shirtBlouse: leaf = "Tops & T-Shirts"
            case .knit: leaf = "Pullover & Sweatshirts"
            case .jacketCoat: leaf = "Oberbekleidung"
            case .blazerSuit: leaf = "Anzüge & Blazer"
            case .sportswear: leaf = "Sportbekleidung"
            case .shoes, .sneakers, .boots, .bag, .accessory: leaf = nil
            }
            guard let leaf else { return nil }
            return [top, "Kleidung", leaf]
        }
    }

    /// Pfad für dieses Teil auf der Plattform (Wahl des Verkäufers vor Vorschlag). `nil` = „bitte wählen“.
    static func path(_ analysis: ResaleAnalysis, confirmed: Set<String>, platform: ListingPlatform) -> String? {
        guard supports(platform) else { return nil }
        return path(kind: kind(analysis, confirmed: confirmed), audience: audience(analysis, confirmed: confirmed), platform: platform)
    }

    // MARK: Zeile und Auswahl

    struct Row: Equatable {
        let label: String
        /// Pfad rechts; `nil` = „bitte wählen“.
        let value: String?
        /// Vom Verkäufer gewählt (Haken); sonst Vorschlag der App.
        let isChosen: Bool

        var shownValue: String { value ?? T("pick.choose") }
    }

    static func row(_ analysis: ResaleAnalysis, confirmed: Set<String>, platform: ListingPlatform) -> Row {
        let value = path(analysis, confirmed: confirmed, platform: platform)
        return Row(label: T("pcat.label", platform.name), value: value, isChosen: value != nil && hasChoice(confirmed))
    }

    /// Eine Wahl im Auswahlmenü der Zeile.
    enum Option: Hashable {
        case audience(Audience)
        case kind(Kind)
        /// Eigene Wahl verwerfen, wieder den Vorschlag der App zeigen.
        case suggestion
    }

    /// Was beim Antippen zur Wahl steht: erst die anderen Bereiche, dann die Arten, die es im Bereich auf der Plattform gibt
    /// (ohne Bereich alle), zuletzt „Vorschlag der App“, wenn der Verkäufer schon selbst gewählt hat.
    static func options(_ analysis: ResaleAnalysis, confirmed: Set<String>, platform: ListingPlatform) -> [Option] {
        guard supports(platform) else { return [] }
        let currentAudience = audience(analysis, confirmed: confirmed)
        let currentKind = kind(analysis, confirmed: confirmed)
        var list: [Option] = Audience.allCases.filter { $0 != currentAudience }.map { Option.audience($0) }
        list += Kind.allCases
            .filter { $0 != currentKind }
            .filter { currentAudience == nil || path(kind: $0, audience: currentAudience, platform: platform) != nil }
            .map { Option.kind($0) }
        if hasChoice(confirmed) { list.append(.suggestion) }
        return list
    }

    /// Beschriftung einer Wahl im Menü.
    static func title(_ option: Option) -> String {
        switch option {
        case .audience(let audience): return audienceTitle(audience)
        case .kind(let kind): return kindTitle(kind)
        case .suggestion: return T("pcat.suggestion")
        }
    }

    static func audienceTitle(_ audience: Audience) -> String {
        switch audience {
        case .women: return T("pcat.for.women")
        case .men: return T("pcat.for.men")
        case .girls: return T("pcat.for.girls")
        case .boys: return T("pcat.for.boys")
        }
    }

    static func kindTitle(_ kind: Kind) -> String {
        switch kind {
        case .jeans: return T("pcat.kind.jeans")
        case .trousers: return T("pcat.kind.trousers")
        case .dress: return T("pcat.kind.dress")
        case .skirt: return T("pcat.kind.skirt")
        case .top: return T("pcat.kind.top")
        case .shirtBlouse: return T("pcat.kind.shirt_blouse")
        case .knit: return T("pcat.kind.knit")
        case .jacketCoat: return T("pcat.kind.jacket_coat")
        case .blazerSuit: return T("pcat.kind.blazer_suit")
        case .sportswear: return T("pcat.kind.sportswear")
        case .shoes: return T("pcat.kind.shoes")
        case .sneakers: return T("pcat.kind.sneakers")
        case .boots: return T("pcat.kind.boots")
        case .bag: return T("pcat.kind.bag")
        case .accessory: return T("pcat.kind.accessory")
        }
    }

    /// Neue Menge nach einer Wahl. Andere Kennungen (Marke, Größe, …) bleiben unberührt.
    static func applying(_ option: Option, to confirmed: Set<String>) -> Set<String> {
        var result = confirmed
        switch option {
        case .audience(let audience):
            result = result.filter { !$0.hasPrefix(audiencePrefix) }
            result.insert(id(audience))
        case .kind(let kind):
            result = result.filter { !$0.hasPrefix(kindPrefix) }
            result.insert(id(kind))
        case .suggestion:
            result = result.filter { !$0.hasPrefix(audiencePrefix) && !$0.hasPrefix(kindPrefix) }
        }
        return result
    }

    // MARK: Übergabetext

    /// Zeile für den Übergabetext („Kategorie: Damen > Kleidung > Jeans“). `nil` ohne Pfad: dann keine Zeile, nie geraten.
    static func listingLine(_ analysis: ResaleAnalysis, confirmed: Set<String>, platform: ListingPlatform) -> String? {
        guard showsPaths else { return nil }  // WW-0273
        return path(analysis, confirmed: confirmed, platform: platform).map { T("listing.f.category", $0) }
    }

    // MARK: Freigabe der Pfade (WW-0273)

    /// WW-0273 (Koordination 10.12.): Die Pfade sind ungeprüft (siehe Zuordnungstabelle). Bis URL und Datum der echten
    /// Prüfung oben eingetragen sind, steht kein Kategorie-Vorschlag im Übergabetext und keiner als eigener Pfad im
    /// Einstell-Assistenten, auch nach der Freigabe der neuen Oberfläche. Erst mit eingetragener Prüfung auf `true` setzen.
    static let pathsChecked = false
    /// Nur für Tests der Pfad-Regeln: Pfade wie geprüft behandeln (Tests setzen es in `setUp` und in `tearDown` zurück).
    static var checkedForTests = false
    static var showsPaths: Bool { pathsChecked || checkedForTests }
}

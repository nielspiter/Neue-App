import Foundation

/// Findet Sachen, die vielleicht schon in der Liste stehen, zum Beispiel weil dasselbe Sofa auf zwei Fotos ist.
/// Entscheidet nie selbst: Das Ergebnis ist immer nur eine Frage („Ist das dieselbe Sache?“).
enum Duplicates {
    struct Traits: Equatable {
        var name: String
        var category: ItemCategory
        var brand: String = ""
        var shape: String?
    }

    /// Dinge, von denen in einem Raum selten zwei stehen: Hier reicht dieselbe Form, auch wenn die Namen ganz verschieden sind.
    private static let rarelyTwice: Set<String> = ["sofa", "tv", "bed", "rug", "desk", "dining_table", "laptop"]

    static func mayBeSame(_ a: Traits, _ b: Traits) -> Bool {
        let first = words(head(a.name))
        let second = words(head(b.name))
        // Ohne Namen lässt sich nichts vergleichen.
        guard !first.isEmpty, !second.isEmpty else { return false }
        guard a.category == b.category || a.category == .other || b.category == .other else { return false }
        if differs(a.brand, b.brand) { return false }
        if let shape = a.shape, shape == b.shape, rarelyTwice.contains(shape) { return true }
        let short = first.count <= second.count ? first : second
        let long = first.count <= second.count ? second : first
        return short.allSatisfy { word in long.contains { sameWord(word, $0) } }
    }

    /// Zwei lesbare, ganz verschiedene Marken: sicher zwei Sachen.
    private static func differs(_ a: String, _ b: String) -> Bool {
        let first = Set(words(a))
        let second = Set(words(b))
        return !first.isEmpty && !second.isEmpty && first.isDisjoint(with: second)
    }

    /// „Sofa, 3-Sitzer, grau“ → „Sofa“. Größe und Farbe beschreibt die KI jedes Mal etwas anders.
    private static func head(_ name: String) -> String { name.split(separator: ",").first.map(String.init) ?? "" }

    static func words(_ text: String) -> [String] {
        let plain = text.replacingOccurrences(of: "ß", with: "ss").replacingOccurrences(of: "ł", with: "l").replacingOccurrences(of: "Ł", with: "l")
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en_US")).lowercased()
        let all = plain.split { !$0.isLetter && !$0.isNumber }.map(String.init)
        let kept = all.filter { !fillers.contains($0) }
        return kept.isEmpty ? all : kept
    }

    /// Gleich, zusammengesetzt („Stehlampe“ und „Lampe“) oder nur andere Endung („Stuhl“ und „Stühle“).
    private static func sameWord(_ first: String, _ second: String) -> Bool {
        let a = common(first)
        let b = common(second)
        if a == b { return true }
        let shorter = min(a.count, b.count)
        guard shorter >= 4 else { return false }
        if a.hasSuffix(b) || b.hasSuffix(a) { return true }
        let start = a.commonPrefix(with: b).count
        return start >= max(4, Int((Double(max(a.count, b.count)) * 0.75).rounded(.up)))
    }

    /// Ein Wort für alle, die dasselbe meinen: „Notebook“ → „laptop“, „Stehleuchte“ → „stehlampe“.
    private static func common(_ word: String) -> String {
        if let known = synonyms[word] { return known }
        return word.hasSuffix("leuchte") ? String(word.dropLast(7)) + "lampe" : word
    }

    private static let synonyms: [String: String] = {
        // Je Zeile dieselbe Sache in den acht Sprachen, ohne Akzente; das erste Wort steht für alle.
        let groups = [
            ["laptop", "notebook", "macbook", "portatil", "portatile"],
            ["sofa", "couch", "canape", "divano", "divan", "kanapa", "bank"],
            ["fernseher", "tv", "television", "televisor", "televiseur", "televisore", "telewizor", "televisie", "fernsehgerat", "smart-tv"],
            ["kaffeemaschine", "kaffeevollautomat", "kaffeeautomat", "espressomaschine", "siebtragermaschine", "siebtrager", "cafetiere", "cafetera",
             "cafeteira", "koffiemachine", "koffiezetapparaat", "ekspres"],
            ["smartphone", "handy", "iphone", "mobiltelefon"],
            ["tablet", "ipad"],
            ["bildschirm", "monitor"],
            ["fahrrad", "bike", "bicycle", "velo", "bicicleta", "bici", "bicicletta", "fiets", "rower"],
            ["kuhlschrank", "kuhlgefrierkombination", "fridge", "refrigerator", "refrigerateur", "frigo", "frigorifero", "frigorifico", "koelkast", "lodowka"],
            ["bild", "gemalde", "poster", "wandbild", "kunstdruck"],
            ["sessel", "armchair", "fauteuil", "sillon", "butaca", "poltrona", "fotel"],
            ["kommode", "sideboard", "anrichte"],
            ["teppich", "laufer"],
            ["schreibtisch", "burotisch"],
            ["mikrowelle", "mikrowellenherd"],
            ["lautsprecher", "boxen", "speaker", "soundbar"]
        ]
        var out: [String: String] = [:]
        for group in groups { for word in group { out[word] = group[0] } }
        return out
    }()

    /// Farben, Stoffe und Bindewörter sagen nicht, was es ist.
    private static let fillers: Set<String> = [
        "mit", "und", "aus", "fur", "in", "der", "die", "das", "ein", "eine", "with", "and", "of", "the", "a", "de", "des", "du", "la", "le", "en", "et",
        "avec", "con", "y", "e", "di", "da", "do", "em", "com", "met", "van", "z", "i", "na", "ze",
        "grau", "graues", "grauer", "graue", "weiss", "weisses", "weisser", "weisse", "schwarz", "schwarzes", "schwarzer", "schwarze",
        "braun", "braunes", "brauner", "braune", "blau", "blaues", "blauer", "blaue", "rot", "rotes", "roter", "rote", "grun", "grunes", "beige",
        "grey", "gray", "white", "black", "brown", "blue", "red", "green", "wooden", "fabric", "leather",
        "gris", "grise", "blanc", "blanche", "noir", "noire", "blanco", "blanca", "negro", "negra", "grigio", "grigia", "bianco", "bianca", "nero", "nera",
        "cinzento", "branco", "branca", "preto", "preta", "grijs", "grijze", "wit", "witte", "zwart", "zwarte", "szary", "szara", "bialy", "biala", "czarny", "czarna"
    ]
}

/// Womit ein Vorschlag vielleicht doppelt ist.
enum Twin: Equatable {
    /// Schon in der Liste dieses Raums.
    case listed(UUID)
    /// Weiter oben im selben Ergebnis, aber auf einem anderen Foto.
    case suggested(Int)
}

/// Welche Vorschläge in die Liste kommen. Mögliche Doppelte sind nie vorab dabei, auch nicht mit „Alle“, bis der Nutzer geantwortet hat.
struct ResultPick: Equatable {
    private(set) var selected: Set<Int>
    private(set) var twins: [Int: Twin] = [:]
    /// Antwort „Dieselbe“ und „Zusätzlich“.
    private(set) var same: Set<Int> = []
    private(set) var extra: Set<Int> = []
    private let count: Int
    private let sure: Set<Int>

    init(_ items: [DetectedItem]) {
        count = items.count
        sure = ResultSelection.initial(items)
        selected = sure
    }

    /// Frage noch offen?
    func isOpen(_ index: Int) -> Bool { twins[index] != nil && !same.contains(index) && !extra.contains(index) }
    /// Alle, die ohne Rückfrage in die Liste dürfen.
    var free: Set<Int> { Set((0..<count).filter { !isOpen($0) && !same.contains($0) }) }
    var hasAll: Bool { !free.isEmpty && selected == free }

    /// Neu verglichen, z. B. nach der Wahl eines anderen Raums. Antworten gelten nur für dasselbe Paar.
    mutating func setTwins(_ new: [Int: Twin]) {
        let old = twins
        twins = new
        for index in 0..<count where old[index] != new[index] {
            same.remove(index)
            extra.remove(index)
            if new[index] != nil {
                selected.remove(index)
            } else if sure.contains(index) {
                selected.insert(index)
            }
        }
    }

    mutating func answer(_ index: Int, isSame: Bool) {
        guard twins[index] != nil else { return }
        if isSame {
            same.insert(index)
            extra.remove(index)
            selected.remove(index)
            // Dieselbe Sache wie weiter oben: Dann soll wenigstens die obere in die Liste.
            if case .suggested(let first) = twins[index], free.contains(first) { selected.insert(first) }
        } else {
            extra.insert(index)
            same.remove(index)
            selected.insert(index)
        }
    }

    /// Haken setzen oder wegnehmen; `false`, solange erst die Frage zu beantworten ist.
    @discardableResult
    mutating func toggle(_ index: Int) -> Bool {
        guard free.contains(index) else { return false }
        if selected.contains(index) { selected.remove(index) } else { selected.insert(index) }
        return true
    }

    mutating func toggleAll() { selected = hasAll ? [] : free }

    /// Vergleicht jeden Vorschlag mit den Sachen im gewählten Raum und, bei mehreren Fotos, mit den Vorschlägen davor.
    static func findTwins(_ items: [DetectedItem], listed: [(id: UUID, traits: Duplicates.Traits)], photos: Int) -> [Int: Twin] {
        var out: [Int: Twin] = [:]
        for (index, entry) in items.enumerated() {
            if let match = listed.first(where: { Duplicates.mayBeSame($0.traits, entry.traits) }) {
                out[index] = .listed(match.id)
            } else if photos > 1 {
                let place = PhotoFiling.spot(of: entry, photos: photos)
                // Zwei Sessel auf demselben Foto sind zwei Sessel; nur über Fotos hinweg kann es derselbe sein.
                let earlier = items.indices.prefix(index).first {
                    out[$0] == nil && PhotoFiling.spot(of: items[$0], photos: photos) != place && Duplicates.mayBeSame(items[$0].traits, entry.traits)
                }
                if let earlier { out[index] = .suggested(earlier) }
            }
        }
        return out
    }
}

extension DetectedItem {
    /// Bild aus dem Modell, solange es kein Foto gibt.
    var piece: Furniture { shape.flatMap(Furniture.init(rawValue:)) ?? .other }
    var traits: Duplicates.Traits { Duplicates.Traits(name: name, category: kind, brand: brandModel, shape: shape) }
}

extension Item {
    var traits: Duplicates.Traits { Duplicates.Traits(name: name, category: category, brand: brandModel, shape: shapeRaw) }
}

/// Welches Foto wohin gehört.
enum PhotoFiling {
    /// Foto (ab 0), in dem die Stelle der Sache liegt; nil, wenn die KI keine sichere nennt.
    static func spot(of entry: DetectedItem, photos: Int) -> Int? {
        guard let x = entry.spotX, let y = entry.spotY, (0...1000).contains(x), (0...1000).contains(y) else { return nil }
        let number = entry.spotPhoto ?? 1
        return (1...max(photos, 1)).contains(number) && photos > 0 ? number - 1 : nil
    }

    /// Steht auf dem Foto dieser Sache keine andere? Dann ist das ganze Foto ihr Bild.
    static func isAlone(_ entry: DetectedItem, in items: [DetectedItem], photos: Int) -> Bool {
        guard let photo = spot(of: entry, photos: photos) else { return false }
        return items.filter { spot(of: $0, photos: photos) == photo }.count == 1
    }

    /// Foto (ab 0) mit Typenschild oder Etikett dieser Sache.
    static func label(of entry: DetectedItem, photos: Int) -> Int? {
        guard let number = entry.labelPhoto, number >= 1, number <= photos else { return nil }
        return number - 1
    }

    /// Alle Fotos, die zum Raum gehören. Ein Typenschild gehört zu seiner Sache; kommt die nicht in die Liste, bleibt auch
    /// dieses Foto beim Raum. So geht keines verloren.
    static func room(chosen: [DetectedItem], photos: Int) -> [Int] {
        let labels = Set(chosen.compactMap { label(of: $0, photos: photos) })
        return (0..<max(photos, 0)).filter { !labels.contains($0) }
    }
}

import Foundation

/// Ein Wort (klein, ohne Akzente) mit seinen möglichen Grundformen. Zwei Wörter gelten als dasselbe, wenn sie sich nur in der Beugung
/// EINER Sprache unterscheiden: „tomaten“ und „tomaat“, „cebule“ und „cebuli“, aber nicht „pimiento“ und „pimienta“.
/// Die Endungen der Sprachen bleiben deshalb getrennt, Polnisch gilt nur bei polnischen Rezepten.
struct WordForms: Sendable {
    let word: String
    let polish: Bool
    private let english: Set<String>
    private let italian: Set<String>
    private let german: Set<String>
    private let dutch: Set<String>
    private let slavic: Set<String>

    init(_ word: String, polish: Bool) {
        self.word = word
        self.polish = polish
        english = Self.plurals(word)
        italian = Self.italianSingulars(word)
        german = Self.germanStems(word)
        dutch = Set(Self.stems(word, ["", "s", "en", "n"], shortest: 3).map(Self.singleLetters))
        slavic = polish ? Self.polishStems(word) : []
    }

    func isSame(_ other: WordForms) -> Bool {
        if word == other.word { return !word.isEmpty }
        if let group = Self.irregular.first(where: { $0.contains(word) }) { return group.contains(other.word) }
        guard word.count >= 3, other.word.count >= 3, word.prefix(2) == other.word.prefix(2) else { return false }
        if !english.isDisjoint(with: other.english) || italian.contains(other.word) || other.italian.contains(word) { return true }
        if !german.isDisjoint(with: other.german) || !dutch.isDisjoint(with: other.dutch) { return true }
        guard polish, other.polish, !Self.isApart(word, other.word) else { return false }
        return !slavic.isDisjoint(with: other.slavic)
    }

    // MARK: Sprache

    /// Polnisch an den eigenen Buchstaben oder an häufigen Küchenwörtern erkannt.
    static func isPolish(_ text: String) -> Bool {
        if text.lowercased().contains(where: { "ąęłńśźż".contains($0) }) { return true }
        return StepIngredients.words(text).contains { polishWords.contains($0) }
    }

    private static let polishWords: Set<String> = [
        "bulion", "bulionu", "ryz", "ryzu", "cebula", "cytryna", "cytryny", "dodac", "dodaj", "gotuj",
        "jajka", "lyzeczka", "lyzeczki", "lyzka", "lyzki",
        "masla", "maslo", "oraz", "piecz", "pokroj", "posiekaj", "smaz", "szklanka", "szklanki", "ugotuj", "wlej",
        "wsyp", "wymieszaj"
    ]

    // MARK: Formen

    private static let irregular: [Set<String>] = [
        ["ei", "eier", "eieren", "eiern", "eies"],
        ["ui", "uien"],
        ["ol", "ole", "olen"],
        ["uova", "uovo"],
        ["leaf", "leaves"],
        ["ail", "aulx"],
        ["jaj", "jaja", "jajko"],
        ["loaf", "loaves"],
        ["half", "halves"]
    ]

    /// Mąka (Mehl) und mak (Mohn) sehen ohne Akzente gleich aus.
    private static func isApart(_ a: String, _ b: String) -> Bool {
        poppy.contains(a) && flour.contains(b) || poppy.contains(b) && flour.contains(a)
    }

    private static let poppy: Set<String> = ["mak", "maku", "makiem"]
    private static let flour: Set<String> = ["maka", "maki", "make", "mace"]

    private static func stems(_ word: String, _ endings: [String], shortest: Int) -> Set<String> {
        Set(endings.filter { ($0.isEmpty || word.hasSuffix($0)) && word.count - $0.count >= shortest }.map { String(word.dropLast($0.count)) })
    }

    /// Mehrzahl in Englisch, Französisch, Spanisch und Portugiesisch.
    private static func plurals(_ word: String) -> Set<String> {
        var out: Set<String> = [word]
        guard word.count >= 4 else { return out }
        if word.hasSuffix("s") || word.hasSuffix("x") { out.insert(String(word.dropLast())) }
        func replace(_ ending: String, _ other: String) {
            if word.count >= 5, word.hasSuffix(ending) { out.insert(String(word.dropLast(ending.count)) + other) }
        }
        replace("es", "")
        replace("ies", "y")
        replace("ves", "f")
        replace("ces", "z")
        replace("oes", "ao")
        replace("aes", "ao")
        return out
    }

    /// Mögliche Einzahl im Italienischen („limoni“ → „limone“, „pesche“ → „pesca“, aber nicht „pesce“ → „pesca“).
    private static func italianSingulars(_ word: String) -> Set<String> {
        guard word.count >= 4, let last = word.last, last == "i" || last == "e" else { return [word] }
        let stem = String(word.dropLast())
        if last == "i" {
            var out: Set<String> = [word, stem + "o", stem + "e", word + "o"]
            if stem.hasSuffix("h") { out.insert(String(stem.dropLast()) + "o") }
            return out
        }
        if stem.hasSuffix("h") { return [word, String(stem.dropLast()) + "a"] }
        if stem.hasSuffix("c") || stem.hasSuffix("g") { return [word, stem + "ia"] }
        return [word, stem + "a"]
    }

    private static func germanStems(_ word: String) -> Set<String> {
        stems(word, ["", "e", "n", "en", "er", "ern", "s", "es"], shortest: 4)
            .union(stems(word, ["s", "es", "en", "er", "ern"], shortest: 3).filter { $0.count == 3 })
            .union([word])
    }

    /// „tomaat“ und „tomat(en)“, „kip“ und „kipp(en)“: doppelte Buchstaben zählen einfach.
    private static func singleLetters(_ word: String) -> String {
        var out = ""
        for letter in word where letter != out.last { out.append(letter) }
        return out
    }

    private static let polishEndings = ["", "a", "e", "y", "i", "u", "o", "em", "om", "ow", "ami", "ach", "ie", "ia", "ii", "ej", "ego", "iem"]

    /// Fälle im Polnischen, mit flüchtigem e („czosnek“, „czosnku“; „cukier“, „cukru“) und Lautwechsel („mąka“, „mące“).
    private static func polishStems(_ word: String) -> Set<String> {
        var out = stems(word, polishEndings, shortest: 3)
        for stem in out.union([word]) where stem.count >= 5 {
            if stem.hasSuffix("ek") { out.insert(String(stem.dropLast(2)) + "k") }
            if stem.hasSuffix("ier") { out.insert(String(stem.dropLast(3)) + "r") }
        }
        if word.count >= 4, word.hasSuffix("ce") { out.insert(String(word.dropLast(2)) + "k") }
        if word.count >= 5, word.hasSuffix("cie") { out.insert(String(word.dropLast(3)) + "t") }
        if word.count >= 5, word.hasSuffix("dzie") { out.insert(String(word.dropLast(4)) + "d") }
        return out
    }
}

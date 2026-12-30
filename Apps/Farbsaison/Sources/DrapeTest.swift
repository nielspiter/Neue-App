import Foundation

/// Die drei Eigenschaften, nach denen Farbberater vergleichen: Wärme, Helligkeit, Leuchtkraft.
enum ColorAxis: String, CaseIterable, Codable {
    case warmth, depth, chroma
}

/// Zwei Tücher, die sich möglichst nur in einer Eigenschaft unterscheiden (getestet).
struct ClothPair: Equatable {
    let axis: ColorAxis
    /// Warm, hell oder klar.
    let plus: UInt32
    /// Kühl, dunkel oder gedeckt.
    let minus: UInt32
    /// Welches Tuch zuerst kommt; wechselt, damit die Reihenfolge nichts verrät.
    let plusFirst: Bool

    var cloths: [UInt32] { plusFirst ? [plus, minus] : [minus, plus] }
}

/// Der Tücher-Test: neun Paare, der Mensch entscheidet, die App zählt. Ohne KI und ohne Netz.
struct DrapeTest: Equatable {
    /// Je Eigenschaft drei Paare, abwechselnd gefragt.
    static let pairs: [ClothPair] = [
        ClothPair(axis: .warmth, plus: 0xF0A084, minus: 0xE79AB4, plusFirst: true),
        ClothPair(axis: .depth, plus: 0xBFCFDF, minus: 0x33475F, plusFirst: false),
        ClothPair(axis: .chroma, plus: 0x2A8AD0, minus: 0x7489A0, plusFirst: true),
        ClothPair(axis: .warmth, plus: 0xD9502F, minus: 0xCC3C5E, plusFirst: false),
        ClothPair(axis: .depth, plus: 0xEBC6CF, minus: 0x6B2E42, plusFirst: true),
        ClothPair(axis: .chroma, plus: 0xE2508A, minus: 0xB1788F, plusFirst: false),
        ClothPair(axis: .warmth, plus: 0x8E8F62, minus: 0x639391, plusFirst: true),
        ClothPair(axis: .depth, plus: 0xC6D8CC, minus: 0x2D4C40, plusFirst: false),
        ClothPair(axis: .chroma, plus: 0x14A085, minus: 0x739A8E, plusFirst: false)
    ]

    /// Gewähltes Tuch je Paar (0 oder 1), `nil` = kein Unterschied.
    private(set) var answers: [Int?] = []

    var index: Int { answers.count }
    var isDone: Bool { answers.count >= Self.pairs.count }
    var current: ClothPair? { isDone ? nil : Self.pairs[answers.count] }
    /// Angefangen und noch nicht fertig: Schließen verlöre die Auswahl.
    var hasProgress: Bool { !answers.isEmpty && !isDone }

    mutating func answer(_ cloth: Int?) {
        guard !isDone else { return }
        answers.append(cloth)
    }

    mutating func back() {
        if !answers.isEmpty { answers.removeLast() }
    }

    /// Summe je Eigenschaft von -3 (kühl, dunkel, gedeckt) bis +3 (warm, hell, klar).
    func score(_ axis: ColorAxis) -> Int {
        var sum = 0
        for (pair, answer) in zip(Self.pairs, answers) where pair.axis == axis {
            guard let answer else { continue }
            let tookPlus = (answer == 0) == pair.plusFirst
            sum += tookPlus ? 1 : -1
        }
        return sum
    }

    func result(date: Date = Date()) -> DrapeTestResult {
        DrapeTestResult(date: date, warmth: score(.warmth), depth: score(.depth), chroma: score(.chroma))
    }
}

/// Ergebnis des Tests; gespeichert wird nur das letzte, nur auf dem iPhone.
struct DrapeTestResult: Codable, Equatable {
    var date: Date
    var warmth: Int
    var depth: Int
    var chroma: Int

    static let key = "farbsaison.drapeTest"

    static func load(_ defaults: UserDefaults = .standard) -> DrapeTestResult? {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(DrapeTestResult.self, from: $0) }
    }

    func save(_ defaults: UserDefaults = .standard) {
        if let data = try? JSONEncoder().encode(self) { defaults.set(data, forKey: Self.key) }
    }

    /// Passende Typen: leer = keine klare Richtung, zwei = liegen gleichauf.
    var types: [SeasonType] {
        // Mindestens eine Eigenschaft muss mit zwei Stimmen Vorsprung entschieden sein.
        guard max(abs(warmth), abs(depth), abs(chroma)) >= 2 else { return [] }
        let answer = [Double(warmth), Double(depth), Double(chroma)]
        let ranked = SeasonType.allCases
            .map { (type: $0, fit: Self.fit(answer, $0.profile)) }
            .sorted { $0.fit > $1.fit }
        guard let best = ranked.first else { return [] }
        return ranked.prefix(2).filter { best.fit - $0.fit < 0.03 }.map { $0.type }
    }

    var title: String {
        let found = types
        switch found.count {
        case 0: return T("test.result.none")
        case 1: return T("test.result.one", found[0].title)
        default: return T("test.result.two", found[0].title, found[1].title)
        }
    }

    /// Kurz für die Zeile „Zuletzt am …“.
    var shortTitle: String {
        types.isEmpty ? T("test.result.none") : types.map(\.title).joined(separator: " / ")
    }

    /// Ähnlichkeit der Richtung (Kosinus): 1 = genau gleich.
    private static func fit(_ a: [Double], _ b: [Double]) -> Double {
        var dot = 0.0
        var lengthA = 0.0
        var lengthB = 0.0
        for (x, y) in zip(a, b) {
            dot += x * y
            lengthA += x * x
            lengthB += y * y
        }
        guard lengthA > 0, lengthB > 0 else { return 0 }
        return dot / (lengthA * lengthB).squareRoot()
    }
}

extension SeasonType {
    /// Lage des Typs auf den drei Achsen (warm, hell, klar): Die namengebende Eigenschaft zählt am stärksten.
    var profile: [Double] {
        switch self {
        case .lightSpring: return [0.5, 1, 0.1]
        case .warmSpring: return [1, 0.3, 0.3]
        case .brightSpring: return [0.5, 0.1, 1]
        case .lightSummer: return [-0.5, 1, -0.1]
        case .coolSummer: return [-1, 0.3, -0.3]
        case .softSummer: return [-0.5, 0.1, -1]
        case .softAutumn: return [0.5, -0.1, -1]
        case .warmAutumn: return [1, -0.3, -0.3]
        case .deepAutumn: return [0.5, -1, -0.1]
        case .deepWinter: return [-0.5, -1, 0.1]
        case .coolWinter: return [-1, -0.3, 0.3]
        case .brightWinter: return [-0.5, -0.1, 1]
        }
    }
}

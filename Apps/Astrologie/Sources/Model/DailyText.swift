import Foundation

/// Ein Tipp für heute mit Begründung („warum“ = der Transit dahinter, SOLL P3).
struct DailyHint: Equatable, Identifiable {
    var id: String { key }
    let key: String
    let hit: TransitHit?
}

/// Tagestext auf dem Gerät: ein Satz + 3 Tun / 3 Lassen, jedes mit Transit. Rein regelbasiert aus der eigenen Rechnung,
/// ohne KI und ohne Netz. Ton: warm, klug, nie ruppig, keine Angst-Aussagen (SOLL X1/X2).
/// Gerechnet wird immer mit dem Himmel von 12 Uhr mittags: Der Satz gilt für den ganzen Tag und ändert sich nicht bis Mitternacht.
struct DailyReading: Equatable {
    let headlineKey: String
    let hits: [TransitHit]
    let tone: Double
    let dos: [DailyHint]
    let donts: [DailyHint]
    /// Mittag des Tages, für den dieser Text gilt.
    let reference: Date

    static let bodies: [Body] = [.sun, .moon, .mercury, .venus, .mars, .jupiter, .saturn, .uranus, .neptune, .pluto]

    /// Mittag des Kalendertags (12 Uhr Ortszeit).
    static func noon(of date: Date, calendar: Calendar = .current) -> Date {
        calendar.date(bySettingHour: 12, minute: 0, second: 0, of: date) ?? date
    }

    init(natal: [Body: EclipticPosition], date: Date, calendar: Calendar = .current) {
        let noon = Self.noon(of: date, calendar: calendar)
        reference = noon
        let hits = Transits.today(natal: natal, at: noon, limit: 6)
        self.hits = hits
        tone = Transits.tone(hits)
        let day = calendar.ordinality(of: .day, in: .year, for: date) ?? 1
        let variant = day % 4 + 1
        let mood = tone > 0.25 ? "good" : (tone < -0.25 ? "hard" : "mixed")
        headlineKey = "day.\(mood).\(variant)"

        var dos: [DailyHint] = [], donts: [DailyHint] = []
        func add(_ hit: TransitHit, to list: inout [DailyHint], _ prefix: String) -> Bool {
            let key = "\(prefix).\(hit.transiting.rawValue)"
            guard list.count < 3, !list.contains(where: { $0.key == key }) else { return false }
            list.append(DailyHint(key: key, hit: hit))
            return true
        }
        for hit in hits {
            switch hit.kind {
            case .trine, .sextile: _ = add(hit, to: &dos, "do")
            case .square, .opposition: _ = add(hit, to: &donts, "dont")
            case .conjunction: if !add(hit, to: &dos, "do") { _ = add(hit, to: &donts, "dont") }
            }
        }
        // Auffüllen mit ruhigen Alltags-Tipps (wechseln täglich, damit sich nichts wiederholt: SOLL X3).
        func fill(_ list: inout [DailyHint], _ prefix: String) {
            for n in 0..<6 where list.count < 3 { list.append(DailyHint(key: "\(prefix).generic.\((day + n) % 6 + 1)", hit: nil)) }
        }
        fill(&dos, "do")
        fill(&donts, "dont")
        self.dos = dos
        self.donts = donts
    }
}

extension TransitHit {
    /// Stabiler Schlüssel, z. B. "moon.square.sun" (für das Tagebuch).
    var key: String { "\(transiting.rawValue).\(kind).\(natal.rawValue)" }
}

/// Muster-Bericht aus dem Tagebuch (SOLL V2). Ehrlich heißt hier: Behauptet wird nur, was reiner Zufall fast nie schafft.
/// Dafür mischt die App die Stimmungen 400-mal neu (in Blöcken von 3 bis 12 Tagen, weil gute und schlechte Tage oft zusammenhängen) und
/// vergleicht jeden Fund mit dem STÄRKSTEN Zufallsfund über alle geprüften Transite. „Kein Zusammenhang“ ist ein gleichwertiges Ergebnis.
struct PatternReport: Equatable {
    struct Day: Equatable {
        var mood: Double
        var keys: Set<String>
    }

    struct Finding: Equatable {
        let key: String
        let days: Int
        let moodWith: Double
        let moodWithout: Double
        /// So oft schafft reiner Zufall einen mindestens so deutlichen Unterschied (0…1).
        let chance: Double
        var difference: Double { moodWith - moodWithout }
    }

    static let minimumDays = 14
    static let shuffles = 400
    let days: Int
    let average: Double
    let findings: [Finding]
    var isReady: Bool { days >= Self.minimumDays }

    /// Mehrere Einträge an einem Tag zählen als ein Tag (Mittel der Stimmung). Dazu kommt je Tag, ob leichte oder fordernde
    /// Transite überwogen haben.
    static func days(from entries: [(date: Date, mood: Int, keys: [String])], calendar: Calendar = .current) -> [Day] {
        let groups = Dictionary(grouping: entries) { calendar.startOfDay(for: $0.date) }
        return groups.keys.sorted().map { start in
            let list = groups[start] ?? []
            var keys = Set(list.flatMap(\.keys))
            let easy = keys.filter { $0.contains(".trine.") || $0.contains(".sextile.") }.count
            let hard = keys.filter { $0.contains(".square.") || $0.contains(".opposition.") }.count
            if easy >= hard + 2 { keys.insert("tone.good") }
            if hard >= easy + 2 { keys.insert("tone.hard") }
            return Day(mood: Double(list.map(\.mood).reduce(0, +)) / Double(max(list.count, 1)), keys: keys)
        }
    }

    init(days list: [Day]) {
        let n = list.count
        days = n
        let moods = list.map(\.mood)
        let total = moods.reduce(0, +)
        average = n == 0 ? 0 : total / Double(n)
        let mean = average
        let spread = n == 0 ? 0 : (moods.map { ($0 - mean) * ($0 - mean) }.reduce(0, +) / Double(n)).squareRoot()
        guard n >= Self.minimumDays, spread > 0.01 else { findings = []; return }

        // Kandidaten: an mindestens 4 Tagen da, an mindestens 4 nicht, und mindestens dreimal neu aufgetreten.
        // (Ein langsamer Transit, der einmal drei Wochen am Stück gilt, ist eine Phase und kein Muster.)
        var where_: [String: [Int]] = [:]
        for (i, day) in list.enumerated() { for key in day.keys { where_[key, default: []].append(i) } }
        let candidates = where_.filter { _, at in
            guard at.count >= 4, n - at.count >= 4 else { return false }
            let episodes = 1 + zip(at, at.dropFirst()).filter { $1 - $0 > 1 }.count
            return episodes >= 3
        }.sorted { $0.key < $1.key }
        guard !candidates.isEmpty else { findings = []; return }

        func strength(_ values: [Double], _ at: [Int]) -> Double {
            var sum = 0.0
            for i in at { sum += values[i] }
            let a = Double(at.count), b = Double(n) - a
            let gap = sum / a - (total - sum) / b
            return gap / (spread * (1 / a + 1 / b).squareRoot())
        }

        var random = SeededRandom(seed: UInt64(n) &* 7919 &+ 17)
        let block = min(12, max(3, n / 5))
        var strongest: [Double] = []
        for _ in 0..<Self.shuffles {
            let start = Int(random.next() % UInt64(n))
            var blocks = stride(from: 0, to: n, by: block).map { from in (from..<min(from + block, n)).map { moods[($0 + start) % n] } }
            blocks.shuffle(using: &random)
            let mixed = blocks.flatMap { $0 }
            strongest.append(candidates.map { abs(strength(mixed, $0.value)) }.max() ?? 0)
        }

        var found: [Finding] = []
        for (key, at) in candidates {
            let s = strength(moods, at)
            let chance = Double(1 + strongest.filter { $0 >= abs(s) - 1e-9 }.count) / Double(Self.shuffles + 1)
            let sum = at.map { moods[$0] }.reduce(0, +)
            let a = sum / Double(at.count), b = (total - sum) / Double(n - at.count)
            if chance <= 0.05, abs(a - b) >= 0.5 {
                found.append(Finding(key: key, days: at.count, moodWith: a, moodWithout: b, chance: chance))
            }
        }
        findings = Array(found.sorted { $0.chance == $1.chance ? abs($0.difference) > abs($1.difference) : $0.chance < $1.chance }.prefix(3))
    }
}

/// Kleiner Zufallsgenerator mit festem Startwert: Derselbe Verlauf ergibt immer denselben Bericht.
struct SeededRandom: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

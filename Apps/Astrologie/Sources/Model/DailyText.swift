import Foundation
import PhotoCore

/// Ein Tipp für heute mit Begründung („warum“ = der Transit dahinter, SOLL P3).
struct DailyHint: Equatable, Identifiable {
    var id: String { key }
    let key: String
    let hit: TransitHit?
}

/// Tagestext auf dem Gerät: ein Satz + 3 Tun / 3 Lassen, jedes mit Transit. Rein regelbasiert aus der eigenen Rechnung,
/// ohne KI und ohne Netz. Ton: warm, klug, nie ruppig, keine Angst-Aussagen und keine Vorhersagen, sondern Anregungen (SOLL X1/X2).
///
/// So entsteht der Satz: Der Mond bildet an fast jedem Tag ein bis fünf genaue Winkel zum eigenen Horoskop. Einer davon trägt den Tag
/// (`lead`), und zu jedem Geburtsplaneten und Winkel gehört genau ein Satz. „Weil heute …“ nennt also immer den Stand, aus dem der
/// Satz kommt. Derselbe Mond-Winkel kehrt erst nach 27 Tagen wieder, deshalb wiederholt sich der Satz im Alltag kaum.
/// Gerechnet wird für den ganzen Kalendertag: Der Text ändert sich nicht bis Mitternacht.
struct DailyReading: Equatable {
    let headlineKey: String
    /// Der Transit hinter dem Satz; nil nur an den seltenen Tagen, an denen kein schneller Planet das Horoskop berührt.
    let lead: TransitHit?
    /// Alle Transite des Tages: zuerst `lead`, dann die übrigen Mond-Winkel nach Uhrzeit, dann die längeren nach Stärke.
    let hits: [TransitHit]
    let dos: [DailyHint]
    let donts: [DailyHint]
    /// Mittag des Tages, für den dieser Text gilt.
    let reference: Date

    static let bodies: [Body] = [.sun, .moon, .mercury, .venus, .mars, .jupiter, .saturn, .uranus, .neptune, .pluto]
    /// Diese Planeten wechseln ihre Winkel in Stunden bis Tagen; nur sie dürfen Satz und Tipps begründen. Die langsamen stehen mit
    /// Anfang und Ende unter „Tiefer schauen“.
    static let fast: Set<Body> = [.moon, .sun, .mercury, .venus, .mars]
    static let quietCount = 3

    /// Mittag des Kalendertags (12 Uhr Ortszeit).
    static func noon(of date: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.date(bySettingHour: 12, minute: 0, second: 0, of: date) ?? date
    }

    /// Alle Transite eines Kalendertags (ohne Mondknoten). Eine Quelle für „Heute“, Tagebuch, Export und Muster-Bericht.
    static func transits(natal: [Body: EclipticPosition], date: Date, calendar: Calendar = TextLanguage.calendar) -> [TransitHit] {
        let start = calendar.startOfDay(for: date)
        let end = calendar.date(byAdding: .day, value: 1, to: start) ?? start.addingTimeInterval(86_400)
        return Transits.day(natal: natal.filter { $0.key != .node }, start: start, noon: noon(of: date, calendar: calendar), end: end)
    }

    init(natal: [Body: EclipticPosition], date: Date, calendar: Calendar = TextLanguage.calendar) {
        let noon = Self.noon(of: date, calendar: calendar)
        reference = noon
        let day = calendar.ordinality(of: .day, in: .year, for: date) ?? 1
        let all = Self.transits(natal: natal, date: date, calendar: calendar)
        let choice = Self.choice(all, natal: natal, noon: noon, calendar: calendar, depth: 0)
        let lead = choice.lead
        self.lead = lead
        hits = (lead.map { [$0] } ?? []) + all.filter { $0 != lead }
        headlineKey = choice.key

        // Tipps nach dem berührten Geburtsplaneten, jeder nur einmal: So rät die App nie bei demselben Thema zu und ab.
        var dos: [DailyHint] = [], donts: [DailyHint] = []
        var used = Set<Body>()
        let blocked = Self.clashes[headlineKey] ?? []
        // Mond-Winkel zuerst; Sonne bis Mars gelten Tage bis Wochen und kommen deshalb reihum dran.
        let longer = hits.filter { Self.fast.contains($0.transiting) && $0.transiting != .moon && $0 != lead }
        let turn = longer.isEmpty ? 0 : day % longer.count
        let order = hits.filter { $0 == lead || $0.transiting == .moon } + longer[turn...] + longer[..<turn]
        for hit in order where !used.contains(hit.natal) {
            let good = !hit.kind.isTense
            let key = "\(good ? "do" : "dont").\(hit.natal.rawValue)"
            guard !blocked.contains(key), (good ? dos : donts).count < 3 else { continue }
            used.insert(hit.natal)
            if good { dos.append(DailyHint(key: key, hit: hit)) } else { donts.append(DailyHint(key: key, hit: hit)) }
        }
        // Auffüllen mit ruhigen Alltags-Tipps (wechseln täglich, damit sich nichts wiederholt: SOLL X3).
        func fill(_ list: inout [DailyHint], _ prefix: String) {
            for n in 0..<6 where list.count < 3 {
                let key = "\(prefix).generic.\((day * 2 + n) % 6 + 1)"
                if !blocked.contains(key) { list.append(DailyHint(key: key, hit: nil)) }
            }
        }
        fill(&dos, "do")
        fill(&donts, "dont")
        self.dos = dos
        self.donts = donts
    }

    /// Derselbe Satz kommt frühestens nach so vielen Tagen wieder.
    static let pause = 14

    /// Satz und tragender Transit eines Tages. Mond-Winkel kehren ohnehin erst nach 27 Tagen wieder. An den seltenen Tagen ohne Mond-Winkel
    /// wird kein Satz genommen, den ein Mond-Tag davor oder danach trägt oder den ein früherer solcher Tag hatte.
    private static func choice(_ all: [TransitHit], natal: [Body: EclipticPosition], noon: Date, calendar: Calendar,
                               depth: Int) -> (lead: TransitHit?, key: String) {
        let day = calendar.ordinality(of: .day, in: .year, for: noon) ?? 1
        let usual = lead(all, at: noon, day: day)
        let quiet = "day.quiet.\(day % quietCount + 1)"
        // Die Tiefe ist begrenzt, damit die Rechnung sicher endet.
        if all.contains(where: { $0.transiting == .moon }) || depth >= 6 { return (usual, usual.map(key) ?? quiet) }
        // Ohne Geburtsstellen gibt es an keinem Tag einen Winkel: Die Suche über die Nachbartage liefe sonst minutenlang ins Leere.
        guard natal.contains(where: { $0.key != .node }) else { return (nil, quiet) }

        var used = Set<String>()
        let points = natal.filter { $0.key != .node }
        for offset in (1 - pause)...(pause - 1) where offset != 0 {
            guard let other = calendar.date(byAdding: .day, value: offset, to: noon) else { continue }
            let start = calendar.startOfDay(for: other)
            let end = calendar.date(byAdding: .day, value: 1, to: start) ?? start.addingTimeInterval(86_400)
            let moon = Transits.moonHits(natal: points, from: start, to: end)
            if !moon.isEmpty {
                let number = calendar.ordinality(of: .day, in: .year, for: other) ?? 1
                if let hit = lead(moon, at: other, day: number) { used.insert(key(hit)) }
            } else if offset < 0 {
                let earlier = transits(natal: natal, date: other, calendar: calendar)
                used.insert(choice(earlier, natal: natal, noon: other, calendar: calendar, depth: depth + 1).key)
            }
        }

        let others = all.filter { fast.contains($0.transiting) }
        if !others.isEmpty {
            let turn = day % others.count
            let order = others[turn...] + others[..<turn]
            if let hit = order.first(where: { !used.contains(key($0)) }) { return (hit, key(hit)) }
        }
        for step in 0..<quietCount {
            let next = "day.quiet.\((day + step) % quietCount + 1)"
            if !used.contains(next) { return (nil, next) }
        }
        return (nil, quiet)
    }

    /// Der tragende Transit: einer der drei gewichtigsten Mond-Winkel des Tages. Welcher, wechselt mit jedem Mondumlauf, damit nicht jeden
    /// Monat dieselben Sätze kommen. Ohne Mond-Winkel reihum einer von Sonne, Merkur, Venus und Mars.
    static func lead(_ hits: [TransitHit], at noon: Date, day: Int) -> TransitHit? {
        let moon = hits.filter { $0.transiting == .moon }
            .sorted { $0.weight == $1.weight ? ($0.exactAt ?? noon) < ($1.exactAt ?? noon) : $0.weight > $1.weight }
            .prefix(3)
        guard !moon.isEmpty else {
            let others = hits.filter { fast.contains($0.transiting) }
            return others.isEmpty ? nil : others[day % others.count]
        }
        let orbit = Int((noon.timeIntervalSinceReferenceDate / (27.3217 * 86_400)).rounded(.down))
        return moon[((orbit % moon.count) + moon.count) % moon.count]
    }

    /// Satz zum Transit, z. B. "day.venus.trine.2" (Geburts-Venus, zweites Trigon des Umlaufs).
    static func key(_ hit: TransitHit) -> String {
        "day.\(hit.natal.rawValue).\(hit.kind)" + (hit.kind.isDouble ? (hit.isSecond ? ".2" : ".1") : "")
    }

    /// Tipps, die dem Satz des Tages widersprechen würden.
    static let clashes: [String: Set<String>] = [
        "day.sun.opposition": ["do.saturn"],
        "day.moon.square.1": ["do.saturn", "do.mercury"],
        "day.mars.square.1": ["do.mercury"],
        "day.neptune.square.2": ["do.saturn"],
        "day.uranus.opposition": ["do.saturn"],
        "day.saturn.trine.2": ["do.uranus"],
        "day.mercury.trine.1": ["dont.generic.4"],
        "day.pluto.sextile.2": ["dont.generic.4"],
        "day.venus.trine.2": ["dont.generic.3"],
        "day.jupiter.sextile.2": ["dont.generic.3"],
        "day.jupiter.trine.1": ["dont.generic.3", "dont.jupiter"]
    ]
}

/// Ausblick auf morgen und die Tage danach. Dieselbe Rechnung wie „Heute“, nur mit dem Datum des jeweiligen Tages: Der Satz für morgen ist
/// deshalb genau der, den die App morgen zeigt.
enum Outlook {
    static let days = 7

    static func readings(natal: [Body: EclipticPosition], from now: Date, calendar: Calendar = TextLanguage.calendar) -> [DailyReading] {
        // Ab Mittag gezählt: So trifft auch am Tag der Zeitumstellung jeder Schritt genau den nächsten Kalendertag.
        let noon = DailyReading.noon(of: now, calendar: calendar)
        return (1...days).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: noon).map { DailyReading(natal: natal, date: $0, calendar: calendar) }
        }
    }
}

extension TransitHit {
    /// Stabiler Schlüssel, z. B. "moon.square.sun" (für das Tagebuch).
    var key: String { "\(transiting.rawValue).\(kind).\(natal.rawValue)" }
}

/// Muster-Bericht aus dem Tagebuch (SOLL V2). Ehrlich heißt hier: Behauptet wird nur, was reiner Zufall fast nie schafft.
/// Dafür mischt die App die Stimmungen 2000-mal neu (in Blöcken von 3 bis 12 Tagen, weil gute und schlechte Tage oft zusammenhängen) und
/// vergleicht jeden Fund mit dem STÄRKSTEN Zufallsfund über alle geprüften Transite. „Kein Zusammenhang“ ist ein gleichwertiges Ergebnis.
/// Geprüft wird nur an festen Tagen (14, 28, 56, 112 …), nicht bei jedem Öffnen: Wer jeden Tag neu nachsieht, findet sonst irgendwann
/// zufällig etwas. Die erlaubte Fehlerquote ist auf die Prüftage verteilt und ergibt zusammen höchstens 5 %.
struct PatternReport: Equatable, Sendable {
    struct Day: Equatable, Sendable {
        var mood: Double
        var keys: Set<String>
        /// Zeitpunkt des (ersten) Eintrags: Für ihn zeigt die Scheibe, wo der Himmelskörper stand.
        var date: Date?
    }

    struct Finding: Equatable, Sendable {
        let key: String
        let days: Int
        let moodWith: Double
        let moodWithout: Double
        /// So oft schafft reiner Zufall einen mindestens so deutlichen Unterschied (0…1).
        let chance: Double
        var difference: Double { moodWith - moodWithout }
    }

    static let minimumDays = 14
    static let shuffles = 2000
    /// Zugelassene Zufallsfunde je Prüftag; danach halbiert sich der Wert mit jeder Verdopplung. Summe über alle Prüftage ≤ 5 %.
    static let limits = [0.005, 0.01, 0.015, 0.01]

    /// Tagebuch-Tage insgesamt.
    let days: Int
    /// So viele (die ersten) Tage sind ausgewertet; 0, solange es zu wenige sind.
    let checkedDays: Int
    let average: Double
    let findings: [Finding]
    /// Die ausgewerteten Tage, der älteste zuerst.
    let checked: [Day]
    var isReady: Bool { checkedDays > 0 }
    /// Nächster Prüftag.
    var nextCheck: Int { checkedDays == 0 ? Self.minimumDays : checkedDays * 2 }

    /// Letzter erreichter Prüftag und seine Grenze.
    static func check(for days: Int) -> (days: Int, limit: Double)? {
        guard days >= minimumDays else { return nil }
        var at = minimumDays, step = 0
        while at * 2 <= days { at *= 2; step += 1 }
        let limit = step < limits.count ? limits[step] : (limits.last ?? 0) / pow(2, Double(step - limits.count + 1))
        return (at, limit)
    }

    /// Mehrere Einträge an einem Tag zählen als ein Tag (Mittel der Stimmung). Die Transite werden für jeden Tag vollständig und mit dem
    /// heutigen Geburtshoroskop gerechnet (`transits`), nicht aus alten Einträgen gelesen. Dazu kommt je Tag, ob leichte oder fordernde
    /// überwogen haben.
    static func days(from entries: [(date: Date, mood: Int)], calendar: Calendar = TextLanguage.calendar, transits: (Date) -> [String]) -> [Day] {
        let groups = Dictionary(grouping: entries) { calendar.startOfDay(for: $0.date) }
        return groups.keys.sorted().map { start in
            let list = groups[start] ?? []
            var result = day(moods: list.map(\.mood), transits: transits(start))
            // Wie bei den Einträgen mit Zeitzone: der Zeitpunkt des ersten Eintrags.
            result.date = list.first?.date
            return result
        }
    }

    private static func day(moods: [Int], transits: [String]) -> Day {
        var keys = Set(transits)
        let easy = keys.filter { $0.contains(".trine.") || $0.contains(".sextile.") }.count
        let hard = keys.filter { $0.contains(".square.") || $0.contains(".opposition.") }.count
        if easy >= hard + 2 { keys.insert("tone.good") }
        if hard >= easy + 2 { keys.insert("tone.hard") }
        return Day(mood: Double(moods.reduce(0, +)) / Double(max(moods.count, 1)), keys: keys)
    }

    /// Ein Eintrag mit der Zeitzone, in der er geschrieben wurde.
    struct Record: Equatable, Sendable {
        var date: Date
        var zone: TimeZone
        var mood: Int
    }

    /// Jeder Eintrag zählt an dem Kalendertag, an dem er geschrieben wurde, auch wenn das iPhone inzwischen in einer anderen Zeitzone ist.
    static func days(from records: [Record], natal: [Body: EclipticPosition]) -> [Day] {
        let groups = Dictionary(grouping: records) { record -> Date in
            let c = Calendar.gregorian(in: record.zone).dateComponents([.year, .month, .day], from: record.date)
            return BirthDraft.date(c.year, c.month, c.day) ?? record.date
        }
        return groups.keys.sorted().compactMap { key -> Day? in
            guard let list = groups[key], let first = list.first else { return nil }
            let hits = DailyReading.transits(natal: natal, date: first.date, calendar: .gregorian(in: first.zone))
            var result = day(moods: list.map(\.mood), transits: hits.map(\.key))
            result.date = first.date
            return result
        }
    }

    /// Reihenfolge der Funde: der seltenste Zufall zuerst, dann der größte Unterschied; bei Gleichstand Sonne vor Mond vor den Planeten.
    static func isStronger(_ a: Finding, _ b: Finding) -> Bool {
        if a.chance != b.chance { return a.chance < b.chance }
        if abs(abs(a.difference) - abs(b.difference)) > 1e-9 { return abs(a.difference) > abs(b.difference) }
        func rank(_ key: String) -> Int {
            let last = key.split(separator: ".").last.flatMap { Body(rawValue: String($0)) }
            return last.flatMap { Body.allCases.firstIndex(of: $0) } ?? Body.allCases.count
        }
        let x = rank(a.key), y = rank(b.key)
        return x == y ? a.key < b.key : x < y
    }

    static func make(records: [Record], natal: [Body: EclipticPosition]) -> PatternReport {
        PatternReport(days: days(from: records, natal: natal))
    }

    /// Bericht für ein Tagebuch mit dem eigenen Horoskop.
    static func make(entries: [(date: Date, mood: Int)], natal: [Body: EclipticPosition], calendar: Calendar = TextLanguage.calendar) -> PatternReport {
        PatternReport(days: days(from: entries, calendar: calendar) { DailyReading.transits(natal: natal, date: $0, calendar: calendar).map(\.key) })
    }

    init(days all: [Day]) {
        days = all.count
        let check = Self.check(for: all.count)
        checkedDays = check?.days ?? 0
        let list = Array(all.prefix(checkedDays))
        checked = list
        let n = list.count
        let moods = list.map(\.mood)
        let total = moods.reduce(0, +)
        average = n == 0 ? 0 : total / Double(n)
        let mean = average
        let spread = n == 0 ? 0 : (moods.map { ($0 - mean) * ($0 - mean) }.reduce(0, +) / Double(n)).squareRoot()
        guard let check, spread > 0.01 else { findings = []; return }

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
            if chance <= check.limit, abs(a - b) >= 0.5 {
                found.append(Finding(key: key, days: at.count, moodWith: a, moodWithout: b, chance: chance))
            }
        }
        findings = Array(found.sorted(by: Self.isStronger).prefix(3))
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

import Foundation

/// Ein Tipp für heute mit Begründung („warum“ = der Transit dahinter, SOLL P3).
struct DailyHint: Equatable, Identifiable {
    var id: String { key }
    let key: String
    let hit: TransitHit?
}

/// Tagestext auf dem Gerät: ein Satz + 3 Tun / 3 Lassen, jedes mit Transit. Rein regelbasiert aus der eigenen Rechnung,
/// ohne KI und ohne Netz. Ton: warm, klug, nie ruppig, keine Angst-Aussagen (SOLL X1/X2).
struct DailyReading: Equatable {
    let headlineKey: String
    let hits: [TransitHit]
    let tone: Double
    let dos: [DailyHint]
    let donts: [DailyHint]
    let moonSign: Sign

    static let bodies: [Body] = [.sun, .moon, .mercury, .venus, .mars, .jupiter, .saturn, .uranus, .neptune, .pluto]

    init(natal: [Body: EclipticPosition], date: Date, calendar: Calendar = .current) {
        let hits = Transits.today(natal: natal, at: date, limit: 6)
        self.hits = hits
        tone = Transits.tone(hits)
        let day = calendar.ordinality(of: .day, in: .year, for: date) ?? 1
        let variant = day % 4 + 1
        let mood = tone > 0.25 ? "good" : (tone < -0.25 ? "hard" : "mixed")
        headlineKey = "day.\(mood).\(variant)"
        moonSign = Sign(rawValue: Int(Ephemeris.positions(at: date)[.moon]!.longitude / 30) % 12) ?? .aries

        var dos: [DailyHint] = [], donts: [DailyHint] = []
        for hit in hits {
            let body = hit.transiting.rawValue
            switch hit.kind {
            case .trine, .sextile:
                if dos.count < 3, !dos.contains(where: { $0.key == "do.\(body)" }) { dos.append(DailyHint(key: "do.\(body)", hit: hit)) }
            case .square, .opposition:
                if donts.count < 3, !donts.contains(where: { $0.key == "dont.\(body)" }) { donts.append(DailyHint(key: "dont.\(body)", hit: hit)) }
            case .conjunction:
                if dos.count < 3, !dos.contains(where: { $0.key == "do.\(body)" }) { dos.append(DailyHint(key: "do.\(body)", hit: hit)) }
                else if donts.count < 3, !donts.contains(where: { $0.key == "dont.\(body)" }) { donts.append(DailyHint(key: "dont.\(body)", hit: hit)) }
            }
        }
        // Auffüllen mit ruhigen Alltags-Tipps (wechseln täglich, damit sich nichts wiederholt: SOLL X3).
        var n = 0
        while dos.count < 3 && n < 6 { let k = "do.generic.\((day + n) % 6 + 1)"; if !dos.contains(where: { $0.key == k }) { dos.append(DailyHint(key: k, hit: nil)) }; n += 1 }
        n = 0
        while donts.count < 3 && n < 6 { let k = "dont.generic.\((day + n) % 6 + 1)"; if !donts.contains(where: { $0.key == k }) { donts.append(DailyHint(key: k, hit: nil)) }; n += 1 }
        self.dos = dos
        self.donts = donts
    }
}

extension TransitHit {
    /// Stabiler Schlüssel, z. B. "moon.square.sun" (für das Tagebuch).
    var key: String { "\(transiting.rawValue).\(kind).\(natal.rawValue)" }
}

/// Muster-Bericht aus dem Tagebuch (SOLL V2): ehrlich mit Anzahl, „kein Zusammenhang“ ist ein gleichwertiges Ergebnis.
struct PatternReport: Equatable {
    struct Finding: Equatable {
        let key: String
        let days: Int
        let moodWith: Double
        let moodWithout: Double
        var difference: Double { moodWith - moodWithout }
    }

    static let minimumDays = 14
    let days: Int
    let average: Double
    let findings: [Finding]
    var isReady: Bool { days >= Self.minimumDays }

    init(entries: [(mood: Int, keys: [String])]) {
        days = entries.count
        average = entries.isEmpty ? 0 : Double(entries.map(\.mood).reduce(0, +)) / Double(entries.count)
        guard entries.count >= Self.minimumDays else { findings = []; return }
        var all = Set<String>()
        for e in entries { all.formUnion(e.keys) }
        var found: [Finding] = []
        for key in all {
            let with = entries.filter { $0.keys.contains(key) }
            let without = entries.filter { !$0.keys.contains(key) }
            guard with.count >= 3, without.count >= 3 else { continue }
            let a = Double(with.map(\.mood).reduce(0, +)) / Double(with.count)
            let b = Double(without.map(\.mood).reduce(0, +)) / Double(without.count)
            if abs(a - b) >= 0.6 { found.append(Finding(key: key, days: with.count, moodWith: a, moodWithout: b)) }
        }
        findings = Array(found.sorted { abs($0.difference) * Double($0.days) > abs($1.difference) * Double($1.days) }.prefix(3))
    }
}

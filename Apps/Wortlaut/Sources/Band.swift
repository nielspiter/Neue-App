import Foundation

/// Das Gesprächsband: wer wann sprach, maßstäblich zur Zeit, dazu die markierten Stellen (reine Rechnung).
struct Band: Equatable {
    /// Farbe und Reihe eines Stücks. „Ich“ liegt immer unten, die anderen oben: die erste Person in Kopiertinte, weitere im
    /// zweiten Ton. Ohne Namen grau auf der Mittellinie.
    enum Voice: Int, CaseIterable { case first, me, third, unknown }

    struct Span: Equatable {
        var start: Double
        var end: Double
        var voice: Voice
    }

    /// Zusammenhängendes Stück aus `from..<to` Rasterfeldern.
    struct Run: Equatable {
        var from: Int
        var to: Int
        var voice: Voice
    }

    /// Stelle, an der etwas fehlt. Ohne Länge = der Ton selbst fehlt (Schnitt), mit Länge = Ton ohne Text (leerer Rahmen).
    struct Hole: Equatable {
        var start: Double
        var end: Double
    }

    var spans: [Span]
    var marks: [Double]
    var duration: Double
    var holes: [Hole] = []

    static func make(segments: [Segment], duration: Double, gaps: [Gap] = []) -> Band {
        let voices = voices(in: segments)
        return Band(spans: segments.map { Span(start: $0.start, end: $0.end, voice: voice(of: $0, in: voices)) },
                    marks: segments.filter(\.marked).map(\.start),
                    duration: max(duration, segments.last?.end ?? 0, 1),
                    holes: gaps.filter { $0.kind != .crash }.map { Hole(start: $0.start, end: $0.end) })
    }

    /// Absätze ohne Namen liegen grau auf der Mittellinie, bis jemand sie benennt.
    static func voice(of segment: Segment, in voices: [String: Voice]) -> Voice {
        voices[segment.speaker ?? ""] ?? .unknown
    }

    /// Welche Stimme gehört zu welchem Namen.
    static func voices(in segments: [Segment]) -> [String: Voice] {
        var result: [String: Voice] = [:]
        for segment in segments {
            guard let name = segment.speaker, !name.isEmpty, result[name] == nil else { continue }
            if Speaker.isMe(name) { result[name] = .me; continue }
            result[name] = result.values.contains(.first) ? .third : .first
        }
        return result
    }

    /// Ruhige Stücke auf `fields` Feldern (siehe `BandLayout`).
    func runs(fields: Int) -> [Run] { BandLayout(self, fields: fields).runs }

    /// Wer gerade spricht.
    func voice(at time: Double) -> Voice? {
        spans.last { $0.start <= time && time < $0.end }?.voice
    }
}

/// Verteilt ein Gespräch auf gleich breite Felder. Jedes Feld bekommt die Stimme, die darin am längsten spricht; ganz kurze
/// Stücke gehen im längeren Nachbarn auf, damit der Streifen auch bei Hunderten Absätzen ruhig bleibt. Wo der Ton fehlt,
/// liegt eine eigene kurze Strecke. Zeichnen, Zeiger, Fähnchen und Ziehen benutzen dieselbe Umrechnung.
struct BandLayout: Equatable {
    /// Zusammenhängender Ton zwischen zwei Schnitten.
    private struct Section: Equatable {
        var start: Double
        var end: Double
        var from: Int
        var to: Int
    }

    let fields: Int
    private(set) var runs: [Band.Run] = []
    /// Strecken, in denen der Ton fehlt (Felder).
    private(set) var cuts: [Range<Int>] = []
    private var sections: [Section] = []

    /// `focus`: Zeiten, an denen auf jeden Fall die Stimme zu sehen ist, die dort wirklich spricht (Zeiger, Fundstellen).
    init(_ band: Band, fields: Int = 60, focus: [Double] = []) {
        self.fields = max(1, fields)
        guard band.duration > 0, fields > 0 else { return }
        place(band)
        for section in sections where section.to > section.from { runs += Self.runs(of: section, in: band, focus: focus) }
    }

    /// Legt die Schnitte auf ganze Felder; der Ton teilt sich den Rest.
    private mutating func place(_ band: Band) {
        let times = band.holes.filter { $0.end - $0.start < 0.01 && $0.start <= band.duration + 1 }.map { min($0.start, band.duration) }.sorted()
        let wanted = max(1, min(3, 15 / max(1, times.count)))
        // Schnitte, die auf dasselbe Feld fallen, sind im Streifen einer.
        var places: [(time: Double, field: Int)] = []
        let rough = Double(fields - min(times.count * wanted, fields / 2))
        for time in times {
            let field = Int((time / band.duration * rough).rounded())
            if places.last?.field != field { places.append((time, field)) }
        }
        places = Array(places.prefix(fields / 4))
        let width = places.isEmpty ? 0 : min(wanted, max(1, fields / 2 / places.count))
        let sound = fields - places.count * width
        var start = 0.0, from = 0
        for (index, place) in places.enumerated() {
            let to = max(from, min(fields - (places.count - index) * width, Int((place.time / band.duration * Double(sound)).rounded()) + index * width))
            sections.append(Section(start: start, end: place.time, from: from, to: to))
            cuts.append(to..<(to + width))
            start = place.time
            from = to + width
        }
        sections.append(Section(start: start, end: band.duration, from: from, to: fields))
    }

    /// Ort einer Zeit als Anteil der Breite (0…1).
    func position(of time: Double) -> Double {
        guard let section = sections.last(where: { $0.start <= time }) ?? sections.first else { return 0 }
        let length = section.end - section.start
        let share = length > 0 ? min(1, max(0, (time - section.start) / length)) : 0
        return (Double(section.from) + share * Double(section.to - section.from)) / Double(fields)
    }

    /// Umkehrung: Zeit an einem Ort des Streifens. In einem Schnitt gilt sein Beginn.
    func time(at share: Double) -> Double {
        let field = min(1, max(0, share)) * Double(fields)
        guard let section = sections.last(where: { Double($0.from) <= field }) ?? sections.first else { return 0 }
        guard section.to > section.from else { return section.start }
        let part = min(1, max(0, (field - Double(section.from)) / Double(section.to - section.from)))
        return section.start + part * (section.end - section.start)
    }

    // MARK: Glätten

    private struct Piece {
        var length: Int
        /// `nil` = hier spricht niemand.
        var voice: Band.Voice?
        /// Absätze ohne Namen bleiben getrennt, damit man auch dann ein Gespräch sieht.
        var paragraph: Int
        var isFixed = false

        func isSame(as other: Piece) -> Bool { voice == other.voice && paragraph == other.paragraph }
    }

    private static func runs(of section: Section, in band: Band, focus: [Double]) -> [Band.Run] {
        let count = section.to - section.from
        let width = (section.end - section.start) / Double(count)
        guard width > 0 else { return [] }
        var cells = Self.cells(count: count, start: section.start, width: width, spans: band.spans)
        for time in focus where time >= section.start && time < section.end {
            guard let index = band.spans.lastIndex(where: { $0.start <= time && time < $0.end }) else { continue }
            let span = band.spans[index]
            let field = min(count - 1, Int((time - section.start) / width))
            // Zwei Felder, damit das Stück neben dem Zeiger zu erkennen ist.
            let second = field + 1 < count ? field + 1 : max(0, field - 1)
            for place in [field, second] {
                cells[place] = Piece(length: 1, voice: span.voice, paragraph: span.voice == .unknown ? index : -1, isFixed: true)
            }
        }
        var pieces = joined(cells)
        smooth(&pieces, minimum: 2)
        if pieces.filter({ $0.voice != nil }).count > 20 { smooth(&pieces, minimum: 3) }
        var result: [Band.Run] = []
        var at = section.from
        for piece in pieces {
            if let voice = piece.voice { result.append(Band.Run(from: at, to: at + piece.length, voice: voice)) }
            at += piece.length
        }
        return result
    }

    /// Je Feld die Stimme mit der meisten Redezeit; Felder, in denen überwiegend niemand spricht, bleiben leer.
    private static func cells(count: Int, start: Double, width: Double, spans: [Band.Span]) -> [Piece] {
        var time = [[Int: Double]](repeating: [:], count: count)
        // Benannte Stimmen zählen zusammen (-1, -2, …), Absätze ohne Namen jeder für sich (0, 1, …).
        for (index, span) in spans.enumerated() where span.end > start && span.start < start + width * Double(count) && span.end > span.start {
            let key = span.voice == .unknown ? index : -1 - span.voice.rawValue
            let first = min(count - 1, max(0, Int((span.start - start) / width)))
            let last = min(count - 1, max(first, Int((span.end - start) / width)))
            for field in first...last {
                let from = max(span.start, start + Double(field) * width), to = min(span.end, start + Double(field + 1) * width)
                if to > from { time[field][key, default: 0] += to - from }
            }
        }
        return time.map { shares in
            guard shares.values.reduce(0, +) >= width * 0.4,
                  let best = shares.max(by: { $0.value == $1.value ? $0.key < $1.key : $0.value < $1.value }) else {
                return Piece(length: 1, voice: nil, paragraph: -1)
            }
            guard best.key < 0 else { return Piece(length: 1, voice: .unknown, paragraph: best.key) }
            return Piece(length: 1, voice: Band.Voice(rawValue: -1 - best.key), paragraph: -1)
        }
    }

    private static func joined(_ pieces: [Piece]) -> [Piece] {
        var result: [Piece] = []
        for piece in pieces {
            if let last = result.last, last.isSame(as: piece) {
                result[result.count - 1].length += piece.length
                result[result.count - 1].isFixed = last.isFixed || piece.isFixed
            } else {
                result.append(piece)
            }
        }
        return result
    }

    /// Das kürzeste Stück geht im längeren Nachbarn auf, bis keins mehr zu kurz ist. Steht es allein, wird es breiter.
    private static func smooth(_ pieces: inout [Piece], minimum: Int) {
        while true {
            let short = pieces.indices.filter { pieces[$0].voice != nil && !pieces[$0].isFixed && pieces[$0].length < minimum }
            guard let index = short.min(by: { pieces[$0].length < pieces[$1].length }) else { return }
            let around = [index - 1, index + 1].filter { pieces.indices.contains($0) }
            if let host = around.filter({ pieces[$0].voice != nil }).max(by: { pieces[$0].length < pieces[$1].length }) {
                pieces[index].voice = pieces[host].voice
                pieces[index].paragraph = pieces[host].paragraph
            } else if let pause = around.filter({ pieces[$0].length > 1 }).max(by: { pieces[$0].length < pieces[$1].length }) {
                pieces[pause].length -= 1
                pieces[index].length += 1
            } else {
                pieces[index].isFixed = true
            }
            pieces = joined(pieces)
        }
    }
}

extension Band {
    /// Kurzfassung für schmale Streifen (Ordner, Ich): Breiten der Stücke in Punkten, zusammen mit den Fugen genau `width`.
    /// Reihenfolge und Redeanteile bleiben, es gibt höchstens ein Wechselpaar je 26 Punkt und kein Stück unter 5.
    func short(width: Double, joint: Double = 2) -> [(voice: Voice, width: Double)] {
        var pieces: [(voice: Voice, width: Double)] = []
        func add(_ voice: Voice, _ length: Double) {
            if let last = pieces.last, last.voice == voice { pieces[pieces.count - 1].width += length } else { pieces.append((voice, length)) }
        }
        for span in spans where span.end > span.start { add(span.voice, span.end - span.start) }
        guard !pieces.isEmpty, width > 0 else { return [(.unknown, max(0, width))] }
        let limit = max(1, Int(width / 26) * 2)
        while pieces.count > limit {
            // Das kürzeste Stück wandert zur nächsten Stelle derselben Stimme; kommt sie nur einmal vor, bleibt sie stehen.
            let movable = pieces.indices.filter { index in pieces.indices.contains { $0 != index && pieces[$0].voice == pieces[index].voice } }
            guard let index = movable.min(by: { pieces[$0].width < pieces[$1].width }) else { break }
            let voice = pieces[index].voice
            let targets = pieces.indices.filter { $0 != index && pieces[$0].voice == voice }
            guard let target = targets.min(by: { abs($0 - index) < abs($1 - index) }) else { break }
            pieces[target].width += pieces[index].width
            pieces.remove(at: index)
            let rest = pieces
            pieces = []
            for piece in rest { add(piece.voice, piece.width) }
        }
        // Zu schmal für alle Stimmen: die mit der meisten Redezeit.
        let room = width - Double(pieces.count - 1) * joint
        guard room >= Double(pieces.count) * 5 else {
            return [(pieces.max { $0.width < $1.width }?.voice ?? .unknown, width)]
        }
        let total = pieces.reduce(0) { $0 + $1.width }
        var result = pieces.map { (voice: $0.voice, width: max(5, $0.width / total * room)) }
        // Was die kleinsten dazubekommen, geben die übrigen im selben Verhältnis ab.
        for _ in 0..<4 {
            let excess = result.reduce(0) { $0 + $1.width } - room
            let large = result.filter { $0.width > 5.01 }.reduce(0) { $0 + $1.width - 5 }
            guard excess > 0.01, large > 0 else { break }
            result = result.map { (voice: $0.voice, width: $0.width > 5.01 ? max(5, $0.width - excess * ($0.width - 5) / large) : 5) }
        }
        return result
    }
}

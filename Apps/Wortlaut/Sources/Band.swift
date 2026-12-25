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

    struct Person: Equatable {
        var name: String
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
        Band(spans: spans(of: segments),
                    marks: segments.filter(\.marked).map(\.start),
                    duration: max(duration, segments.last?.end ?? 0, 1),
                    holes: gaps.filter { $0.kind != .crash }.map { Hole(start: $0.start, end: $0.end) })
    }

    /// Je Absatz ein Stück. Einzige Quelle des Streifens auf allen Seiten.
    static func spans(of segments: [Segment]) -> [Span] {
        let voices = voices(in: segments)
        return segments.map { Span(start: $0.start, end: $0.end, voice: voice(of: $0, in: voices)) }
    }

    /// Alle Personen mit Namen in der Reihenfolge ihres Auftretens (für die Legende).
    static func people(in segments: [Segment]) -> [Person] {
        let voices = voices(in: segments)
        var result: [Person] = []
        for segment in segments {
            guard let name = segment.speaker, let voice = voices[name], !result.contains(where: { $0.name == name }) else { continue }
            result.append(Person(name: name, voice: voice))
        }
        return result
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

/// Verteilt ein Gespräch auf gleich breite Felder. Jedes Feld zeigt eine Stimme, die darin wirklich spricht. Sprechen mehrere,
/// kommt die dran, die bisher am meisten zu kurz kam: So bleiben auch schnelle Wechsel als Hin und Her zu sehen, und die
/// Redeanteile stimmen. Wo der Ton fehlt, liegt eine eigene kurze Strecke.
///
/// Gerechnet wird nur aus den Absätzen, nie aus Zeiger oder Fundstellen: Dasselbe Gespräch sieht deshalb auf jeder Seite
/// gleich aus. Zeichnen, Zeiger, Fähnchen und Ziehen benutzen dieselbe Umrechnung.
struct BandLayout: Equatable {
    /// Zusammenhängender Ton zwischen zwei Schnitten.
    private struct Section: Equatable {
        var start: Double
        var end: Double
        var from: Int
        var to: Int
    }

    /// Felder eines Streifens in voller Breite, rund 4 Punkt je Feld.
    static let fullFields = 90

    let fields: Int
    private(set) var runs: [Band.Run] = []
    /// Strecken, in denen der Ton fehlt (Felder).
    private(set) var cuts: [Range<Int>] = []
    private var sections: [Section] = []

    init(_ band: Band, fields: Int = BandLayout.fullFields) {
        self.fields = max(1, fields)
        guard band.duration > 0, fields > 0 else { return }
        place(band)
        // Mehr Wechsel als Felder (stundenlange Gespräche): doppelt so breite Stücke, damit der Streifen lesbar bleibt.
        let size = fields >= 60 && Self.turns(in: band) > fields ? 2 : 1
        var cells = sections.filter { $0.to > $0.from }.flatMap { Self.cells(of: $0, in: band, size: size) }
        Self.showEveryVoice(in: &cells)
        runs = Self.runs(from: cells)
    }

    /// Legt die Schnitte auf ganze Felder; der Ton teilt sich den Rest.
    private mutating func place(_ band: Band) {
        let times = band.holes.filter { $0.end - $0.start < 0.01 && $0.start <= band.duration + 1 }.map { min($0.start, band.duration) }.sorted()
        let wanted = max(1, min(4, 20 / max(1, times.count)))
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

    /// Das Stück, das zu einer Stelle gehört: möglichst eines dieser Stimme gleich daneben, sonst das nächste.
    func run(at time: Double, voice: Band.Voice?) -> Int? {
        let field = min(fields - 1, Int(position(of: time) * Double(fields) + 0.000_001))
        // Ein Absatz beginnt an dieser Stelle; bei gleichem Abstand gilt deshalb das Stück dahinter.
        func distance(_ index: Int) -> Int {
            let run = runs[index]
            if run.from > field { return (run.from - field) * 2 }
            return run.to <= field ? (field - run.to + 1) * 2 + 1 : 0
        }
        let near = runs.indices.filter { runs[$0].voice == voice && distance($0) <= 5 }
        return (near.isEmpty ? Array(runs.indices) : near).min { distance($0) < distance($1) }
    }

    // MARK: Felder

    private struct Cell {
        var from: Int
        var to: Int
        /// `nil` = hier spricht überwiegend niemand.
        var voice: Band.Voice?
        /// Absatz ohne Namen, der hier am längsten spricht; so bleiben sie getrennt, und man sieht auch dann ein Gespräch.
        var paragraph = -1
        /// Wer hier zuerst spricht.
        var starter: Band.Voice?
        /// Redezeit je Stimme.
        var times: [Band.Voice: Double] = [:]
        /// Redezeit je Absatz ohne Namen.
        var unnamed: [Int: Double] = [:]
    }

    private static func turns(in band: Band) -> Int {
        zip(band.spans, band.spans.dropFirst()).reduce(1) { $0 + ($1.0.voice != $1.1.voice || $1.0.voice == .unknown ? 1 : 0) }
    }

    private static func cells(of section: Section, in band: Band, size: Int) -> [Cell] {
        let count = section.to - section.from
        let width = (section.end - section.start) / Double(count)
        guard width > 0 else { return [] }
        // Bleibt ein Feld übrig, gehört es zum letzten Stück.
        let total = max(1, count / size)
        var cells: [Cell] = (0..<total).map { index in
            Cell(from: section.from + index * size, to: index == total - 1 ? section.to : section.from + (index + 1) * size)
        }
        for (index, span) in band.spans.enumerated() where span.end > section.start && span.start < section.end && span.end > span.start {
            let first = min(total - 1, max(0, Int((span.start - section.start) / width) / size))
            let last = min(total - 1, max(first, Int((span.end - section.start) / width) / size))
            for place in first...last {
                let start = section.start + Double(cells[place].from - section.from) * width
                let end = section.start + Double(cells[place].to - section.from) * width
                let time = min(span.end, end) - max(span.start, start)
                guard time > 0 else { continue }
                if cells[place].starter == nil { cells[place].starter = span.voice }
                cells[place].times[span.voice, default: 0] += time
                if span.voice == .unknown { cells[place].unnamed[index, default: 0] += time }
            }
        }
        // Guthaben: Redezeit, die eine Stimme hatte, ohne schon ein Feld dafür bekommen zu haben.
        var credit: [Band.Voice: Double] = [:]
        for place in cells.indices {
            let times = cells[place].times
            let spoken = times.values.reduce(0, +)
            guard spoken >= Double(cells[place].to - cells[place].from) * width * 0.4 else { continue }
            // Am Anfang steht, wer beginnt, auch wenn das Feld breit ist (Kurzfassung).
            var best = credit.isEmpty ? cells[place].starter : nil
            let isOpening = best != nil
            for (voice, time) in times { credit[voice, default: 0] += time }
            for voice in Band.Voice.allCases where times[voice] != nil && !isOpening {
                if let current = best, credit[voice, default: 0] <= credit[current, default: 0] + 0.000_001 { continue }
                best = voice
            }
            guard let winner = best else { continue }
            credit[winner, default: 0] -= spoken
            show(winner, in: &cells[place])
        }
        return cells
    }

    private static func show(_ voice: Band.Voice, in cell: inout Cell) {
        cell.voice = voice
        guard voice == .unknown else { cell.paragraph = -1; return }
        cell.paragraph = cell.unnamed.max { $0.value == $1.value ? $0.key < $1.key : $0.value < $1.value }?.key ?? -1
    }

    /// Wer auch nur einmal kurz spricht, hat mindestens ein Feld, und zwar dort, wo er am längsten spricht.
    private static func showEveryVoice(in cells: inout [Cell]) {
        for voice in Band.Voice.allCases where !cells.contains(where: { $0.voice == voice }) {
            var best: (place: Int, time: Double)?
            for (place, cell) in cells.enumerated() {
                guard let time = cell.times[voice], time > (best?.time ?? 0) else { continue }
                // Niemandem das einzige Feld wegnehmen.
                if let other = cell.voice, cells.filter({ $0.voice == other }).count < 2 { continue }
                best = (place, time)
            }
            if let best { show(voice, in: &cells[best.place]) }
        }
    }

    private static func runs(from cells: [Cell]) -> [Band.Run] {
        var result: [Band.Run] = []
        var paragraph = -1
        for cell in cells {
            guard let voice = cell.voice else { continue }
            if let last = result.last, last.to == cell.from, last.voice == voice,
               paragraph == cell.paragraph || last.to - last.from < 2 {
                result[result.count - 1].to = cell.to
            } else {
                result.append(Band.Run(from: cell.from, to: cell.to, voice: voice))
            }
            paragraph = cell.paragraph
        }
        return result
    }
}

extension BandLayout {
    /// Kurzer Streifen (Ordner, Ich): dieselbe Rechnung mit gleich breiten, nur entsprechend weniger Feldern, ohne Schnitte.
    static func short(_ band: Band, width: Double) -> BandLayout {
        var whole = band
        whole.holes = []
        return BandLayout(whole, fields: max(1, Int((width / 4).rounded())))
    }
}

import Foundation

/// Das Gesprächsband: wer wann sprach, maßstäblich zur Zeit, dazu die markierten Stellen (reine Rechnung).
struct Band: Equatable {
    /// Farbe und Reihe eines Stücks (`BandRows`). „Ich“ liegt immer unten, die erste andere Person oben in Kopiertinte,
    /// weitere dazwischen im zweiten Ton. Ohne Namen grau auf der Mittellinie.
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
    /// Nur im Ausschnitt gesetzt: alle Stimmen des ganzen Gesprächs. So behält jede ihre Reihe, auch wenn sie im Ausschnitt schweigt.
    var rowVoices: Set<Voice> = []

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

    /// Für Stellen ohne Legende: Alle anderen Personen teilen sich Farbe und Reihe, so bleibt kein Ton ungeklärt.
    var meAndOthers: Band {
        var result = self
        result.spans = spans.map { Span(start: $0.start, end: $0.end, voice: $0.voice == .third ? .first : $0.voice) }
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

    // MARK: Lupe

    /// Wie viele Sekunden die Lupe über der Abschrift zeigt: rund sieben Absätze dieses Gesprächs. `nil` = kurz genug, der ganze
    /// Streifen ist lesbar.
    var lensLength: Double? {
        let lengths = spans.map { $0.end - $0.start }.sorted()
        guard lengths.count >= 8 else { return nil }
        let length = max(60, lengths[lengths.count / 2] * 7)
        return length < duration * 0.6 ? length : nil
    }

    /// Der Ausschnitt um den Absatz einer Stelle. Innerhalb eines Absatzes steht er still. Ist der Absatz zu kurz, um darin den Punkt zu
    /// sehen, rückt die Lupe näher heran; ist er länger als die Lupe, wandert sie mit der Stelle.
    func lens(at time: Double) -> ClosedRange<Double>? {
        guard var length = lensLength else { return nil }
        let span = spans.last { $0.start <= time + 0.01 } ?? spans[0]
        let own = max(1, span.end - span.start)
        while own < length * 0.085, length > 45 { length /= 2 }
        var middle = own <= length * 0.6 ? (span.start + span.end) / 2 : time
        if abs(time - middle) > length / 2 { middle = time }
        let from = min(max(0, middle - length / 2), duration - length)
        return from...(from + length)
    }

    /// Der Ausschnitt beim Ziehen im ganzen Streifen: Er liegt so, dass die Stelle bei `share` der Breite steht, also unter dem Finger.
    func lens(at time: Double, under share: Double) -> ClosedRange<Double>? {
        guard let length = lensLength else { return nil }
        let from = min(max(0, time - share * length), duration - length)
        return from...(from + length)
    }

    /// Nur dieser Ausschnitt mit den Fähnchen, die darin stehen; seine Zeiten ab null.
    func excerpt(_ range: ClosedRange<Double>) -> Band {
        let from = range.lowerBound, to = range.upperBound
        func place(_ time: Double) -> Double { min(max(time, from), to) - from }
        let flags: [Double] = marks.map { middle(at: $0) }.filter { $0 > from && $0 < to }.map { $0 - from }
        return Band(spans: spans.filter { $0.end > from && $0.start < to }.map { Span(start: place($0.start), end: place($0.end), voice: $0.voice) },
                    marks: flags, duration: max(0.01, to - from),
                    holes: holes.filter { $0.end > from && $0.start < to }.map { Hole(start: place($0.start), end: place($0.end)) },
                    rowVoices: Set(spans.map(\.voice)))
    }

    /// Mitte des Absatzes, zu dem eine Stelle gehört: Dort sitzen Punkt und Fähnchen.
    func middle(at time: Double) -> Double {
        spans.last { $0.start <= time && time < $0.end }.map { ($0.start + $0.end) / 2 } ?? time
    }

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

    // MARK: Stücke nach echter Zeit

    /// Ein gezeichnetes Stück: Beginn und Ende als Anteil der Breite.
    struct Piece: Equatable {
        var from: Double
        var to: Double
        var voice: Band.Voice
    }

    /// So viele Stücke lassen sich nebeneinander noch lesen.
    static let mostPieces = 80

    /// Ein Stück je Absatz, genau von seinem Beginn bis zu seinem Ende. In langen Gesprächen verschmelzen Nachbarn derselben
    /// Stimme; sind es dann immer noch zu viele, gelten die ruhigen Felder (`runs`).
    func pieces(of band: Band) -> [Piece] {
        let spans = band.spans.count > Self.mostPieces ? Self.merged(band.spans) : band.spans
        guard spans.count <= Self.mostPieces else {
            return runs.map { Piece(from: Double($0.from) / Double(fields), to: Double($0.to) / Double(fields), voice: $0.voice) }
        }
        var result: [Piece] = []
        for span in spans {
            for section in sections where section.end > section.start {
                let start = max(span.start, section.start), end = min(span.end, section.end)
                guard end > start else { continue }
                result.append(Piece(from: place(start, in: section), to: place(end, in: section), voice: span.voice))
            }
        }
        return result
    }

    private func place(_ time: Double, in section: Section) -> Double {
        let share = (time - section.start) / (section.end - section.start)
        return (Double(section.from) + share * Double(section.to - section.from)) / Double(fields)
    }

    /// Absätze ohne Namen bleiben getrennt: Ob dort dieselbe Person spricht, weiß niemand.
    private static func merged(_ spans: [Band.Span]) -> [Band.Span] {
        var result: [Band.Span] = []
        for span in spans {
            if let last = result.last, last.voice == span.voice, span.voice != .unknown {
                result[result.count - 1].end = max(last.end, span.end)
            } else {
                result.append(span)
            }
        }
        return result
    }

    /// Das Stück, das zu einer Stelle gehört: möglichst eines dieser Stimme gleich daneben, sonst das nächste.
    func piece(at time: Double, voice: Band.Voice?, in pieces: [Piece]) -> Int? {
        let place = position(of: time)
        // An der Grenze zweier Stücke beginnt ein Absatz: Dann gilt das Stück dahinter.
        func distance(_ index: Int) -> Double {
            let piece = pieces[index]
            if piece.from > place { return piece.from - place }
            return piece.to > place + 0.000_001 ? 0 : place - piece.to + 0.000_01
        }
        let near = pieces.indices.filter { pieces[$0].voice == voice && distance($0) < 0.05 }
        return (near.isEmpty ? Array(pieces.indices) : near).min { distance($0) < distance($1) }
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

import Foundation

/// Das Gesprächsband: wer wann sprach, maßstäblich zur Zeit, dazu die markierten Stellen (reine Rechnung).
struct Band: Equatable {
    /// Farbe eines Stücks. „Ich“ ist immer dieselbe Stimme, die anderen in der Reihenfolge ihres Auftretens.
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

    static func make(segments: [Segment], duration: Double, me: String, gaps: [Gap] = []) -> Band {
        let voices = voices(in: segments, me: me)
        return Band(spans: segments.map { Span(start: $0.start, end: $0.end, voice: voice(of: $0, in: voices)) },
                    marks: segments.filter(\.marked).map(\.start),
                    duration: max(duration, segments.last?.end ?? 0, 1),
                    holes: gaps.filter { $0.kind != .crash }.map { Hole(start: $0.start, end: $0.end) })
    }

    /// Solange noch niemand benannt ist, trägt das ganze Band die Farbe der App. Danach bleiben nur Unbenannte grau.
    static func voice(of segment: Segment, in voices: [String: Voice]) -> Voice {
        voices.isEmpty ? .first : voices[segment.speaker ?? ""] ?? .unknown
    }

    /// Welche Stimme gehört zu welchem Namen.
    static func voices(in segments: [Segment], me: String) -> [String: Voice] {
        var result: [String: Voice] = [:]
        for segment in segments {
            guard let name = segment.speaker, !name.isEmpty, result[name] == nil else { continue }
            if name == me { result[name] = .me; continue }
            result[name] = result.values.contains(.first) ? .third : .first
        }
        return result
    }

    /// Mehrere Gespräche hintereinander (Band eines Ordners).
    static func joined(_ bands: [Band]) -> Band {
        let total = bands.reduce(0) { $0 + $1.duration }
        let gap = bands.count > 1 ? total * 0.012 : 0
        var result = Band(spans: [], marks: [], duration: 0)
        for (index, band) in bands.enumerated() {
            if index > 0 { result.duration += gap }
            result.spans += band.spans.map { Span(start: $0.start + result.duration, end: $0.end + result.duration, voice: $0.voice) }
            result.marks += band.marks.map { $0 + result.duration }
            result.holes += band.holes.map { Hole(start: $0.start + result.duration, end: $0.end + result.duration) }
            result.duration += band.duration
        }
        return result
    }

    /// Teilt die Zeit in gleich breite Felder und gibt jedem die Stimme, die darin am längsten spricht. Felder, in denen
    /// überwiegend niemand spricht, bleiben leer. So bleibt das Band auch bei Hunderten Absätzen ruhig und lesbar.
    func runs(fields: Int) -> [Run] {
        guard fields > 0, duration > 0 else { return [] }
        let count = Voice.allCases.count
        var time = [Double](repeating: 0, count: fields * count)
        let width = duration / Double(fields)
        for span in spans where span.end > span.start {
            let first = min(fields - 1, max(0, Int(span.start / width)))
            let last = min(fields - 1, max(first, Int(span.end / width)))
            for field in first...last {
                let from = max(span.start, Double(field) * width), to = min(span.end, Double(field + 1) * width)
                time[field * count + span.voice.rawValue] += max(0, to - from)
            }
        }
        var runs: [Run] = []
        for field in 0..<fields {
            let slice = time[(field * count)..<((field + 1) * count)]
            guard slice.reduce(0, +) >= width * 0.4, let best = slice.indices.max(by: { slice[$0] < slice[$1] }),
                  let voice = Voice(rawValue: best - field * count) else { continue }
            if let last = runs.last, last.voice == voice, last.to == field {
                runs[runs.count - 1].to = field + 1
            } else {
                runs.append(Run(from: field, to: field + 1, voice: voice))
            }
        }
        return runs
    }
}

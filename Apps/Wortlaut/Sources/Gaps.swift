import Foundation

/// Eine Stelle, an der im Gespräch etwas fehlt. Lücken werden nie verschwiegen: Sie stehen in der Abschrift, im Band
/// und in allem, was als Text, PDF oder Untertitel geteilt wird.
struct Gap: Codable, Hashable, Identifiable, Sendable {
    enum Kind: String, Codable, Sendable {
        /// Vom Nutzer angehalten.
        case pause
        /// Anruf, belegtes oder stummes Mikrofon: In dieser Zeit gibt es keinen Ton.
        case interruption
        /// Der Speicher war voll: kein Ton.
        case storage
        /// Die Aufnahme endete durch Absturz oder leeren Akku; die letzten Sekunden können fehlen.
        case crash
        /// Ein gesichertes Teilstück war nicht mehr lesbar; an seiner Stelle ist Stille.
        case damaged
        /// Der Ton ist da, aber der Text fehlt. Er lässt sich nachholen.
        case text
    }

    var id = UUID()
    var kind: Kind
    /// Stelle in der Aufnahme (Sekunden).
    var start: Double
    /// Ende in der Aufnahme; gleich `start`, wenn der Ton selbst fehlt.
    var end: Double
    /// So viele Sekunden fehlen.
    var missing: Double

    init(id: UUID = UUID(), kind: Kind, start: Double, end: Double? = nil, missing: Double? = nil) {
        self.id = id
        self.kind = kind
        self.start = start
        self.end = max(start, end ?? start)
        self.missing = max(0, missing ?? (self.end - start))
    }

    /// Hier fehlt etwas, das gesagt worden sein kann. Eine eigene Pause ist Absicht.
    var isLoss: Bool { kind != .pause }

    /// Fügt eine Lücke an und fasst sie mit der vorigen zusammen, wenn sie direkt daran anschließt.
    static func add(_ new: Gap, to gaps: inout [Gap]) {
        if let index = gaps.lastIndex(where: { $0.kind == new.kind }), new.start - gaps[index].end < 3, new.start >= gaps[index].start {
            if new.kind == .text {
                gaps[index].end = max(gaps[index].end, new.end)
                gaps[index].missing = gaps[index].end - gaps[index].start
                return
            }
            if new.start - gaps[index].start < 0.5 {
                gaps[index].missing += new.missing
                return
            }
        }
        gaps.append(new)
    }
}

/// Merkt sich, bis wohin der Ton als Text vorliegt. Bricht die Erkennung ab, obwohl etwas zu hören war, wird daraus eine
/// sichtbare Lücke. Reine Stille zählt nie als Lücke, sonst stünden in jeder Pause Fehlalarme.
struct TextCoverage: Sendable {
    /// Ab diesem Pegel (0…1, etwa -39 dB) gilt ein Moment als hörbar.
    static let audible: Float = 0.22
    /// So viele hörbare Sekunden müssen ohne Text sein.
    static let minimum: Double = 1.5

    private(set) var covered: Double = 0
    private var last: Double = 0
    private var sounds: [(at: Double, length: Double)] = []

    mutating func heard(level: Float, at seconds: Double) {
        let length = min(0.5, max(0, seconds - last))
        last = seconds
        if level >= Self.audible, seconds > covered { sounds.append((seconds, length)) }
    }

    /// Bis hierher ist alles abgeschrieben (oder ordentlich als Stille erkannt).
    mutating func cover(until seconds: Double) {
        guard seconds > covered else { return }
        covered = seconds
        sounds.removeAll { $0.at <= seconds }
    }

    /// Fehlt zwischen dem letzten Text und `seconds` etwas Hörbares?
    func gap(before seconds: Double) -> Gap? {
        let open = sounds.filter { $0.at <= seconds }
        guard let first = open.first, let end = open.last, open.reduce(0, { $0 + $1.length }) >= Self.minimum else { return nil }
        return Gap(kind: .text, start: max(covered, first.at - first.length), end: end.at)
    }
}

/// Ergebnis einer neu geschriebenen Abschrift, Stück für Stück. `merge` ersetzt nur, was wirklich neu vorliegt.
struct Rewrite: Sendable {
    struct Piece: Equatable, Sendable {
        enum State: Equatable, Sendable {
            /// Neuer Text ist da.
            case text
            /// Ordentlich gelesen, aber keine Sprache erkannt.
            case silent
            /// Die Erkennung ist gescheitert; `partial` enthält, was bis dahin ankam.
            case failed
        }
        var start: Double
        var end: Double
        var state: State
        var partial: [Segment] = []
    }

    struct Merged: Equatable {
        var segments: [Segment]
        var gaps: [Gap]
        /// An so vielen Absätzen blieb der bisherige Text stehen.
        var kept: Int
    }

    var segments: [Segment] = []
    var pieces: [Piece] = []

    var isComplete: Bool { !pieces.contains { $0.state == .failed } }
    var hasText: Bool { !segments.isEmpty || pieces.contains { !$0.partial.isEmpty } }

    /// Neuer Text ersetzt den alten nur in den gelungenen Stücken. In gescheiterten und in stummen Stücken bleibt der
    /// bisherige Text stehen (lieber ein Satz doppelt als einer weniger). Fehlt dort alles, entsteht eine Lücke.
    func merge(into old: [Segment], gaps oldGaps: [Gap]) -> Merged {
        var kept: [Segment] = []
        var added: [Segment] = []
        var gaps = oldGaps.filter { $0.kind != .text }
        func overlap(_ from: Double, _ to: Double, _ piece: Piece) -> Double { min(to, piece.end) - max(from, piece.start) }
        for piece in pieces where piece.state != .text {
            let here = old.filter { segment in
                let shared = overlap(segment.start, segment.end, piece)
                let length = segment.end - segment.start
                if length < 0.05 { return segment.start >= piece.start && segment.start < piece.end }
                return piece.state == .failed ? shared > min(0.5, length / 2) : shared > length / 2
            }
            for segment in here where !kept.contains(where: { $0.id == segment.id }) { kept.append(segment) }
            guard piece.state == .failed else { continue }
            let known = oldGaps.filter { $0.kind == .text && overlap($0.start, $0.end, piece) > 0.5 }
            if here.isEmpty {
                added += piece.partial
                let from = max(piece.start, piece.partial.last?.end ?? piece.start)
                if piece.end - from > 2 { Gap.add(Gap(kind: .text, start: from, end: piece.end), to: &gaps) }
            } else {
                for gap in known where !gaps.contains(where: { $0.id == gap.id }) { gaps.append(gap) }
            }
        }
        let fresh = Paragraphs.carryOver(from: old, to: segments + added)
        return Merged(segments: (fresh + kept).sorted { $0.start < $1.start }, gaps: gaps.sorted { $0.start < $1.start }, kept: kept.count)
    }
}

/// Reihenfolge in der Abschrift: Absätze und Lücken nach ihrer Zeit.
enum TranscriptEntry: Identifiable, Equatable {
    case paragraph(Segment)
    case gap(Gap)

    var id: UUID {
        switch self {
        case .paragraph(let segment): return segment.id
        case .gap(let gap): return gap.id
        }
    }

    static func list(_ segments: [Segment], gaps: [Gap]) -> [TranscriptEntry] {
        var result: [TranscriptEntry] = []
        var rest = gaps.sorted { $0.start < $1.start }[...]
        for segment in segments {
            while let gap = rest.first, gap.start <= segment.start {
                result.append(.gap(gap))
                rest = rest.dropFirst()
            }
            result.append(.paragraph(segment))
        }
        return result + rest.map(TranscriptEntry.gap)
    }
}

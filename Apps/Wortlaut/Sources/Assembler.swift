import Foundation

/// Setzt aus den Meldungen der Spracherkennung die laufende Abschrift zusammen (reine Logik, ohne Ton).
///
/// Zwei Eigenheiten der Erkennung werden hier abgefangen:
/// 1. Nach einer Pause meldet sie manchmal nur noch die **neuen** Wörter, ohne die alten vorher als fertig zu melden.
///    Dann werden die bisherigen Wörter gesichert, bevor die neuen sie ersetzen.
/// 2. Zwischenergebnisse kommen oft ohne Zeiten. Dann zählt der Zeitpunkt, zu dem das Wort eintraf.
///
/// Fertige Absätze werden nur angehängt, nie neu gebaut. So bleibt jede Meldung auch nach Stunden schnell.
struct TranscriptAssembler {
    private var closed: [Segment] = []
    private var open: [Word] = []
    private var openID = UUID()
    private(set) var pending: [Word] = []
    /// Anfang der laufenden Erkennung, sobald ein Rücksprung gesichert wurde (erkennt ein spätes Gesamt-Ergebnis).
    private var headOfTask: [String] = []
    private var savedInTask = 0
    /// Wörter seit `beginTask`, nur zum Nachschlagen eines gescheiterten Stücks.
    private var recent: [Word] = []

    private let pause: Double
    private let maxWords: Int

    init(pause: Double = Paragraphs.pause, maxWords: Int = Paragraphs.maxWords) {
        self.pause = pause
        self.maxWords = maxWords
    }

    /// Fertige Absätze einschließlich des noch offenen letzten.
    var segments: [Segment] {
        guard let last = openSegment else { return closed }
        return closed + [last]
    }

    /// Alles bisher Erkannte, auch der Satz, der gerade entsteht (für die Sicherung alle paar Sekunden).
    var snapshot: [Segment] {
        guard !pending.isEmpty else { return segments }
        var copy = self
        copy.commitPending()
        return copy.segments
    }

    /// Zahl aller gesicherten Wörter.
    private(set) var wordCount = 0

    /// Absätze nur aus den Wörtern, die nach den ersten `count` gesichert wurden.
    func words(after count: Int) -> [Segment] { Paragraphs.build(Array(recent.suffix(max(0, wordCount - count)))) }

    var liveText: String { pending.map(\.text).joined(separator: " ") }
    var isEmpty: Bool { closed.isEmpty && open.isEmpty && pending.isEmpty }

    /// Eine neue Erkennung beginnt: Offenes sichern, Rücksprung-Gedächtnis leeren.
    mutating func beginTask() {
        commitPending()
        headOfTask = []
        savedInTask = 0
        recent = []
    }

    /// Zwischenergebnis: ersetzt den offenen Satz. `now` = aufgenommene Sekunden beim Eintreffen.
    mutating func update(_ raw: [Word], now: Double, detectsReset: Bool = true) {
        guard !raw.isEmpty else { return }
        var words = raw
        if detectsReset {
            if savedInTask > 0, raw.count > savedInTask, Self.starts(raw, with: headOfTask) {
                // Spätes Gesamt-Ergebnis: Die schon gesicherten Wörter nicht doppelt übernehmen.
                words = Array(raw.dropFirst(savedInTask))
            } else if Self.isReset(from: pending, to: raw) {
                if headOfTask.isEmpty { headOfTask = pending.prefix(4).map { Self.normalized($0.text) } }
                savedInTask += pending.count
                commitPending()
            }
        }
        pending = Self.timed(words, previous: pending, now: now)
    }

    /// Endgültiges Teilstück einer Erkennung, die danach weiterläuft.
    mutating func commitChunk(_ words: [Word], now: Double) {
        pending = Self.timed(words, previous: pending, now: now)
        commitPending()
    }

    mutating func commitPending() {
        for word in pending { append(word) }
        wordCount += pending.count
        recent += pending
        pending = []
    }

    // MARK: Absätze

    private var openSegment: Segment? {
        guard let first = open.first, let last = open.last else { return nil }
        let text = open.map(\.text).joined(separator: " ").trimmingCharacters(in: .whitespaces)
        return text.isEmpty ? nil : Segment(id: openID, start: first.start, end: last.end, text: text)
    }

    private mutating func append(_ word: Word) {
        if let last = open.last, word.start - last.end >= pause || open.count >= maxWords {
            if let segment = openSegment { closed.append(segment) }
            open = []
            openID = UUID()
        }
        open.append(word)
    }

    // MARK: Regeln

    static func normalized(_ text: String) -> String {
        text.lowercased().trimmingCharacters(in: .punctuationCharacters.union(.whitespaces))
    }

    private static func starts(_ words: [Word], with head: [String]) -> Bool {
        guard head.count >= 2, words.count >= head.count else { return false }
        return zip(words, head).allSatisfy { normalized($0.text) == $1 }
    }

    /// `true`, wenn die neue Meldung den bisherigen Text nicht fortsetzt, sondern neu beginnt.
    static func isReset(from old: [Word], to new: [Word]) -> Bool {
        guard let oldFirst = old.first, let oldLast = old.last, let newFirst = new.first, let newLast = new.last else { return false }
        // Mit Zeiten: Das erste neue Wort liegt hinter dem letzten alten.
        if newLast.end > newFirst.start, oldLast.end > oldFirst.start, newFirst.start >= oldLast.end - 0.05 { return true }
        // Ohne Zeiten: höchstens halb so viele Wörter und kein Anfang des alten Textes (das wäre eine Korrektur).
        guard old.count >= 3, new.count * 2 <= old.count else { return false }
        return !zip(new, old).allSatisfy { normalized($0.text) == normalized($1.text) }
    }

    /// Ergänzt fehlende Zeiten: bekannte Wörter behalten ihre, neue bekommen den Zeitpunkt des Eintreffens.
    static func timed(_ words: [Word], previous: [Word], now: Double) -> [Word] {
        guard !words.contains(where: { $0.end > $0.start }) else { return words }
        var result: [Word] = []
        result.reserveCapacity(words.count)
        for (index, word) in words.enumerated() {
            if index < previous.count {
                result.append(Word(text: word.text, start: previous[index].start, end: previous[index].end))
            } else {
                let remaining = Double(words.count - index)
                let earliest = max(result.last?.end ?? 0, word.start)
                let start = max(earliest, now - remaining * 0.35)
                result.append(Word(text: word.text, start: start, end: start + 0.3))
            }
        }
        return result
    }
}

/// Setzt die Markierungen aus der Aufnahme auf die Absätze: der Absatz an dieser Stelle, sonst der nächstgelegene.
enum Marks {
    static func apply(_ marks: [Double], to segments: [Segment]) -> [Segment] {
        guard !segments.isEmpty else { return segments }
        var result = segments
        for mark in marks {
            let nearest = result.indices.min { distance(mark, result[$0]) < distance(mark, result[$1]) }
            if let nearest { result[nearest].marked = true }
        }
        return result
    }

    private static func distance(_ time: Double, _ segment: Segment) -> Double {
        if time < segment.start { return segment.start - time }
        return time > segment.end ? time - segment.end : 0
    }
}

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
    /// Aufgenommene Sekunden bei der letzten Meldung (erkennt eine Sprechpause ohne Zeitangaben).
    private var lastUpdate: Double?
    /// Die Zeiten des offenen Satzes sind nur geschätzt und taugen nicht zum Vergleichen.
    private var isPendingEstimated = false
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
        lastUpdate = nil
        recent = []
    }

    /// Zwischenergebnis: ersetzt den offenen Satz. `now` = aufgenommene Sekunden beim Eintreffen.
    /// `isLive: false` = eine fertige Datei wird gelesen: `now` sagt dann nichts darüber, wann gesprochen wurde.
    mutating func update(_ raw: [Word], now: Double, detectsReset: Bool = true, isLive: Bool = true) {
        guard !raw.isEmpty else { return }
        var words = raw
        if detectsReset {
            let old = isPendingEstimated ? pending.map { Word(text: $0.text, start: 0, end: 0) } : pending
            if isLateTotal(raw) {
                // Spätes Gesamt-Ergebnis: Die schon gesicherten Wörter nicht doppelt übernehmen.
                words = Array(raw.dropFirst(savedInTask))
            } else if startsAnew(old: old, raw: raw, now: now, isLive: isLive) {
                if headOfTask.isEmpty { headOfTask = pending.prefix(4).map { Self.normalized($0.text) } }
                savedInTask += pending.count
                commitPending()
            }
        }
        lastUpdate = now
        pending = Self.timed(words, previous: pending, now: now, after: open.last?.end ?? closed.last?.end ?? 0, isLive: isLive)
        isPendingEstimated = !words.contains { $0.end > $0.start }
    }

    /// Endgültiges Teilstück einer Erkennung, die danach weiterläuft.
    mutating func commitChunk(_ words: [Word], now: Double) {
        lastUpdate = now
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

    /// Enthält die Meldung den ganzen Text der Erkennung, also auch schon gesicherte Wörter?
    private func isLateTotal(_ raw: [Word]) -> Bool {
        guard savedInTask > 0, raw.count > savedInTask, !headOfTask.isEmpty,
              zip(raw, headOfTask).allSatisfy({ Self.normalized($0.text) == $1 }) else { return false }
        // Ein kurzer Anfang („Nein danke“) kann auch einfach noch einmal gesagt worden sein: Dann muss nach den
        // gesicherten Wörtern der offene Satz kommen.
        guard headOfTask.count < 4, let next = pending.first else { return true }
        return Self.normalized(raw[savedInTask].text) == Self.normalized(next.text)
    }

    /// Beginnt die Meldung einen neuen Satz? Am sichersten sagen es ihre Zeiten: Liegt sie ganz vor der letzten Meldung, ist es derselbe
    /// Satz in besserer Fassung; beginnt sie erst danach, ein neuer. Ohne Zeiten entscheidet der Text (`isReset`).
    private func startsAnew(old: [Word], raw: [Word], now: Double, isLive: Bool) -> Bool {
        if isLive, isPendingEstimated, let lastUpdate, let first = raw.first, let last = raw.last, last.end > first.start {
            if last.end <= lastUpdate + 0.3 { return false }
            if first.start > lastUpdate { return !old.isEmpty }
        }
        return Self.isReset(from: old, to: raw, silence: isLive ? max(0, now - (lastUpdate ?? now)) : nil)
    }

    /// `true`, wenn die neue Meldung den bisherigen Text nicht fortsetzt, sondern neu beginnt.
    /// `silence`: aufgenommene Sekunden seit der letzten Meldung, `nil` = unbekannt. Im Zweifel bleibt der alte Text
    /// stehen: Ein Wort zu viel lässt sich streichen, ein fehlender Satz fällt niemandem auf.
    static func isReset(from old: [Word], to new: [Word], silence: Double? = 0) -> Bool {
        guard let oldFirst = old.first, let oldLast = old.last, let newFirst = new.first, let newLast = new.last else { return false }
        // Mit Zeiten: Das erste neue Wort liegt hinter dem letzten alten.
        if newLast.end > newFirst.start, oldLast.end > oldFirst.start, newFirst.start >= oldLast.end - 0.05 { return true }
        let before = old.map { normalized($0.text) }.filter { !$0.isEmpty }, after = new.map { normalized($0.text) }.filter { !$0.isEmpty }
        // Nach einer Sprechpause ist es nur dann derselbe Satz, wenn (fast) alle alten Wörter in ihrer Reihenfolge wiederkehren. In langen
        // Sätzen berichtigt die Erkennung auch nach einer Pause noch einzelne Wörter; unter einem Viertel zählt das als Korrektur.
        if (silence ?? 0) >= newSentencePause { return !before.isEmpty && !after.isEmpty && lostWords(before, in: after) * 4 >= max(before.count, 1) }
        // Ohne Zeiten: höchstens halb so viele Wörter und kein Anfang des alten Textes (das wäre eine Korrektur). Beim Lesen einer Datei
        // beginnt so auch ein Satz, der mit demselben Wort anfängt; ebenso, wenn der alte echte Zeiten hat: Dann war er schon fertig.
        if old.count >= 3, new.count * 2 <= old.count {
            return silence == nil || oldLast.end > oldFirst.start || !zip(new, old).allSatisfy { normalized($0.text) == normalized($1.text) }
        }
        guard !before.isEmpty, !after.isEmpty else { return false }
        // Beim Lesen einer Datei ist die Pause nicht zu sehen. Berichtigt wird dort meist ein Wort; fehlen mehrere und mindestens ein
        // Viertel des Satzes, ist es ein neuer.
        if silence == nil, before.count >= 2 {
            let lost = lostWords(before, in: after)
            if lost >= 2, lost < before.count, lost * 4 >= before.count { return true }
        }
        // Kurze Sätze („Nein danke“): Wie viel vom alten Text steht noch da?
        let kept = before.filter { word in after.contains { isSame(word, $0) } }.count
        // Ohne Pause oder ohne Uhr: nur, wenn vom alten Text gar nichts übrig ist. Ein einzelnes Wort wird beim Mitlaufen
        // ständig berichtigt; beim Lesen einer Datei ist die Pause nicht zu sehen, dort bleibt es stehen.
        guard kept == 0, before.count >= 2 || silence == nil else { return false }
        return !isMisheard(before.prefix(3).joined(), after.prefix(3).joined())
    }

    /// Ab so vielen aufgenommenen Sekunden ohne Meldung kann ein neuer Satz begonnen haben.
    static let newSentencePause: Double = 1

    /// Dasselbe Wort oder seine Fortsetzung („Blut“, „Blutwerte“).
    private static func isSame(_ a: String, _ b: String) -> Bool {
        a == b || (min(a.count, b.count) >= 3 && (a.hasPrefix(b) || b.hasPrefix(a)))
    }

    /// So viele Wörter des alten Satzes kommen im neuen nicht in derselben Reihenfolge wieder. Getrennt oder zusammen geschrieben
    /// („Blut werte“, „Blutwerte“) ist dasselbe.
    static func lostWords(_ old: [String], in new: [String]) -> Int {
        if new.joined().hasPrefix(old.joined()) { return 0 }
        if old.count == 1 { return new.contains { isSame(old[0], $0) } || isMisheard(old[0], new[0]) ? 0 : 1 }
        // Der gemeinsame Anfang ist meist fast alles; verglichen wird nur der Rest.
        let shared = zip(old, new).prefix { $0 == $1 }.count
        let old = old.dropFirst(shared), new = Array(new.dropFirst(shared))
        var row = Array(repeating: 0, count: new.count + 1)
        for word in old {
            var diagonal = 0
            for index in new.indices {
                let above = row[index + 1]
                row[index + 1] = isSame(word, new[index]) || isSlip(word, new[index]) ? diagonal + 1 : max(above, row[index])
                diagonal = above
            }
        }
        return old.count - row[new.count]
    }

    /// Ein Schreibfehler innerhalb eines längeren Wortes („Meier“, „Meyer“). „möglich“ und „unmöglich“ oder zwei Zahlen sind verschiedene Aussagen.
    private static func isSlip(_ a: String, _ b: String) -> Bool {
        guard min(a.count, b.count) >= 5, !a.hasSuffix(b), !b.hasSuffix(a), !(a + b).contains(where: \.isNumber) else { return false }
        return distance(Array(a), Array(b)) * 3 <= max(a.count, b.count)
    }

    /// Ähnlich genug für ein verhörtes und dann berichtigtes Wort („und“, „Hund“): höchstens die Hälfte der Zeichen ist anders.
    static func isMisheard(_ a: String, _ b: String) -> Bool {
        let a = Array(a), b = Array(b)
        guard !a.isEmpty, !b.isEmpty else { return false }
        return distance(a, b) * 2 <= max(a.count, b.count)
    }

    private static func distance(_ a: [Character], _ b: [Character]) -> Int {
        var row = Array(0...b.count)
        for i in 1...a.count {
            var diagonal = row[0]
            row[0] = i
            for j in 1...b.count {
                let change = diagonal + (a[i - 1] == b[j - 1] ? 0 : 1)
                diagonal = row[j]
                row[j] = min(change, row[j] + 1, row[j - 1] + 1)
            }
        }
        return row[b.count]
    }

    /// Ergänzt fehlende Zeiten: bekannte Wörter behalten ihre, neue bekommen den Zeitpunkt des Eintreffens (`isLive`)
    /// oder schließen an die vorigen an. Nie vor `after`, dem Ende des schon gesicherten Textes.
    static func timed(_ words: [Word], previous: [Word], now: Double, after: Double = 0, isLive: Bool = true) -> [Word] {
        guard !words.contains(where: { $0.end > $0.start }) else { return words }
        var result: [Word] = []
        result.reserveCapacity(words.count)
        for (index, word) in words.enumerated() {
            if index < previous.count {
                result.append(Word(text: word.text, start: previous[index].start, end: previous[index].end))
            } else {
                let remaining = Double(words.count - index)
                let earliest = max(result.last?.end ?? after, word.start)
                let start = isLive ? max(earliest, now - remaining * 0.35) : earliest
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

    /// Markierung von Hand setzen oder entfernen. Die gemerkten Zeitpunkte ziehen mit, sonst käme eine entfernte
    /// Markierung beim Neuschreiben der Abschrift zurück und eine neue ginge verloren.
    static func toggle(_ id: UUID, in segments: [Segment], times: [Double]) -> (segments: [Segment], times: [Double]) {
        guard let index = segments.firstIndex(where: { $0.id == id }) else { return (segments, times) }
        var result = segments
        result[index].marked.toggle()
        if result[index].marked { return (result, times + [(segments[index].start + segments[index].end) / 2]) }
        let kept = times.filter { time in
            segments.indices.min { distance(time, segments[$0]) < distance(time, segments[$1]) } != index
        }
        return (result, kept)
    }
}

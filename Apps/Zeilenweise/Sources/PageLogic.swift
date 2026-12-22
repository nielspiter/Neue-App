import Foundation

/// Wörter in einem Text finden und austauschen: immer nur ganze Wörter, nie ein Stück eines längeren Worts.
enum Words {
    /// Alle Stellen, an denen `word` als ganzes Wort steht. Steht es nur in einer Verbindung mit Bindestrich
    /// („Meyer“ in „Meyer-Schulze“), zählt diese Stelle erst, wenn es keine freie gibt.
    static func ranges(of word: String, in text: String) -> [Range<String.Index>] {
        let needle = word.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !needle.isEmpty else { return [] }
        var strict: [Range<String.Index>] = []
        var joined: [Range<String.Index>] = []
        var start = text.startIndex
        while start < text.endIndex, let hit = text.range(of: needle, range: start..<text.endIndex) {
            let before = hit.lowerBound > text.startIndex ? text[text.index(before: hit.lowerBound)] : nil
            let after = hit.upperBound < text.endIndex ? text[hit.upperBound] : nil
            let startsInside = isLetter(before) && isLetter(needle.first)
            let endsInside = isLetter(after) && isLetter(needle.last)
            if !startsInside && !endsInside {
                if joins(before, side: before.flatMap { _ in outer(text, hit.lowerBound, -1) })
                    || joins(after, side: after.flatMap { _ in outer(text, hit.upperBound, 1) }) {
                    joined.append(hit)
                } else {
                    strict.append(hit)
                }
            }
            start = text.index(after: hit.lowerBound)
        }
        return strict.isEmpty ? joined : strict
    }

    /// Die n-te Stelle (1 = erste). Ohne brauchbare Nummer oder wenn es sie nicht gibt: die erste.
    static func range(of word: String, nth: Int, in text: String) -> Range<String.Index>? {
        let all = ranges(of: word, in: text)
        return all.indices.contains(nth - 1) ? all[nth - 1] : all.first
    }

    static func contains(_ word: String, in text: String) -> Bool { !ranges(of: word, in: text).isEmpty }

    /// Alle ganzen Vorkommen austauschen (für Namen und Orte).
    static func replacingAll(_ word: String, with new: String, in text: String) -> String {
        var out = text
        for range in ranges(of: word, in: text).reversed() { out.replaceSubrange(range, with: new) }
        return out
    }

    static func tokens(_ text: String) -> [String] { text.split(whereSeparator: \.isWhitespace).map(String.init) }

    /// Wort ohne Satzzeichen am Rand: „Paradeplatz.“ → „Paradeplatz“. Lücken „[...]“ bleiben, wie sie sind.
    static func bare(_ token: String) -> String {
        if token.contains("[") { return token }
        return token.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
    }

    /// Welche Wörter hat eine Handänderung ausgetauscht? Gleicher Anfang und gleiches Ende fallen weg; dazwischen
    /// Wort für Wort, oder ein altes Wort gegen mehrere neue. Bei größeren Umbauten wird nichts geraten.
    static func changes(from old: String, to new: String) -> [WordChange] {
        var a = tokens(old), b = tokens(new)
        while let x = a.first, let y = b.first, x == y { a.removeFirst(); b.removeFirst() }
        while let x = a.last, let y = b.last, x == y { a.removeLast(); b.removeLast() }
        guard !a.isEmpty, !b.isEmpty else { return [] }
        let pairs: [(String, String)]
        if a.count == b.count { pairs = Array(zip(a, b)) } else if a.count == 1 { pairs = [(a[0], b.joined(separator: " "))] } else { return [] }
        return pairs.map { WordChange(old: bare($0.0), new: bare($0.1)) }.filter { !$0.old.isEmpty && !$0.new.isEmpty && $0.old != $0.new }
    }

    private static func isLetter(_ c: Character?) -> Bool { c.map { $0.isLetter || $0.isNumber } ?? false }

    private static func outer(_ text: String, _ index: String.Index, _ step: Int) -> Character? {
        if step < 0 {
            let first = text.index(before: index)
            return first > text.startIndex ? text[text.index(before: first)] : nil
        }
        let next = text.index(after: index)
        return next < text.endIndex ? text[next] : nil
    }

    private static func joins(_ c: Character?, side: Character?) -> Bool {
        guard let c, "-‐‑'’".contains(c) else { return false }
        return isLetter(side)
    }
}

/// Ein ausgetauschtes Wort (alt → neu).
struct WordChange: Equatable {
    let old: String
    let new: String
}

/// Was der Nutzer an einer Seite geändert hat. Wird mit der Seite gespeichert, die Lesung der KI bleibt unverändert daneben.
struct PageEdits: Codable, Equatable {
    /// Gewählte Lesarten: "<seite>-<zeile>|<wort>" → gewählter Text.
    var chosen: [String: String] = [:]
    /// Von Hand berichtigte Zeilen: "<seite>-<zeile>" → Text.
    var lines: [String: LineEdit] = [:]
    /// Bildstreifen verschoben: "<seite>-<zeile>" → Anteil der Bildhöhe (+ = nach unten).
    var offsets: [String: Double] = [:]
    /// Übersetzungen je Sprache und Zeile, die nicht aus der ersten Lesung stammen.
    var translations: [String: [String: LineTranslation]] = [:]

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        chosen = (try? c.decodeIfPresent([String: String].self, forKey: .chosen)) ?? [:]
        lines = (try? c.decodeIfPresent([String: LineEdit].self, forKey: .lines)) ?? [:]
        offsets = (try? c.decodeIfPresent([String: Double].self, forKey: .offsets)) ?? [:]
        translations = (try? c.decodeIfPresent([String: [String: LineTranslation]].self, forKey: .translations)) ?? [:]
    }
}

struct LineEdit: Codable, Equatable {
    var original: String
    var modern: String
}

struct LineTranslation: Codable, Equatable {
    var text: String
    /// Heutige Schreibweise, aus der diese Übersetzung entstanden ist. Weicht sie vom jetzigen Text ab, ist sie überholt.
    var source: String
    var byHand = false
}

/// So steht eine Zeile gerade da: Lesung der KI, gewählte Lesarten und Handänderungen zusammen.
struct EffectiveLine: Equatable {
    var original: String
    var modern: String
    var translation: String
    /// Die Übersetzung gehört noch zu einem älteren Wortlaut der Zeile.
    var translationIsStale: Bool
    var isEdited: Bool
}

/// Eine Seite mit allen Änderungen. Reine Rechenlogik, damit Anzeige, Kopie, PDF und Mappe immer dasselbe zeigen.
struct PageText {
    let reading: HandwritingReading
    var edits: PageEdits
    /// Sprache, in die die erste Lesung übersetzt wurde.
    let baseLanguage: String

    init(_ reading: HandwritingReading, edits: PageEdits = PageEdits(), baseLanguage: String) {
        self.reading = reading; self.edits = edits; self.baseLanguage = baseLanguage
    }

    static func key(_ line: ReadLine, _ word: UncertainWord) -> String { "\(line.id)|\(word.text)" }

    // MARK: Zeilen

    func original(_ line: ReadLine) -> String {
        edits.lines[line.id]?.original ?? applied(line, to: line.original) { ($0.placeInOriginal(of: line), $0.nthOriginal) } new: { _, pick in pick }
    }

    func modern(_ line: ReadLine) -> String {
        edits.lines[line.id]?.modern ?? applied(line, to: line.modern) { ($0.placeInModern(of: line), $0.nthModern) } new: { $0.modern(for: $1) }
    }

    func line(_ line: ReadLine, language: String) -> EffectiveLine {
        let now = modern(line)
        let stored = translation(line, language: language)
        return EffectiveLine(original: original(line), modern: now, translation: stored?.text ?? "",
                             translationIsStale: stored.map { !$0.text.isEmpty && $0.source != now } ?? false,
                             isEdited: edits.lines[line.id] != nil)
    }

    private func translation(_ line: ReadLine, language: String) -> LineTranslation? {
        if let own = edits.translations[language]?[line.id] { return own }
        return language == baseLanguage ? LineTranslation(text: line.translation, source: line.modern) : nil
    }

    /// Alle Stellen am unveränderten Text bestimmen und von hinten austauschen, damit eine Wahl die andere nicht verschiebt.
    private func applied(_ line: ReadLine, to text: String, place: (UncertainWord) -> (String, Int),
                         new: (UncertainWord, String) -> String) -> String {
        var swaps: [(Range<String.Index>, String)] = []
        for word in line.uncertainWords {
            guard let pick = edits.chosen[Self.key(line, word)], !pick.isEmpty, pick != word.text else { continue }
            let (old, nth) = place(word)
            guard let range = Words.range(of: old, nth: nth, in: text), !swaps.contains(where: { $0.0.overlaps(range) }) else { continue }
            swaps.append((range, new(word, pick)))
        }
        var out = text
        for (range, new) in swaps.sorted(by: { $0.0.lowerBound > $1.0.lowerBound }) { out.replaceSubrange(range, with: new) }
        return out
    }

    /// Unsichere Wörter, die noch nicht entschieden sind.
    func openWords(_ line: ReadLine) -> [UncertainWord] {
        line.uncertainWords.filter { word in
            guard edits.chosen[Self.key(line, word)] == nil else { return false }
            guard let edit = edits.lines[line.id] else { return true }
            // Von Hand geändert: Nur was noch unverändert dasteht, bleibt fraglich.
            return Words.contains(word.placeInModern(of: line), in: edit.modern)
        }
    }

    // MARK: Ändern

    /// Lesart wählen. Ist die Zeile schon von Hand geändert, wird das Wort dort ausgetauscht.
    mutating func choose(_ pick: String, line: ReadLine, word: UncertainWord) {
        if var edit = edits.lines[line.id] {
            let before = edits.chosen[Self.key(line, word)]
            let oldOriginal = before ?? word.placeInOriginal(of: line)
            let oldModern = before.map { word.modern(for: $0) } ?? word.placeInModern(of: line)
            if let range = Words.range(of: oldOriginal, nth: word.nthOriginal, in: edit.original) { edit.original.replaceSubrange(range, with: pick) }
            if let range = Words.range(of: oldModern, nth: word.nthModern, in: edit.modern) { edit.modern.replaceSubrange(range, with: word.modern(for: pick)) }
            edits.lines[line.id] = edit
        }
        edits.chosen[Self.key(line, word)] = pick
    }

    /// Zeile von Hand berichtigen. Steht danach wieder die Lesung da, gilt die Zeile als unverändert.
    mutating func correct(_ line: ReadLine, original: String, modern: String, translation: String, language: String) {
        let before = self.line(line, language: language)
        let original = original.trimmingCharacters(in: .whitespacesAndNewlines)
        let modern = modern.trimmingCharacters(in: .whitespacesAndNewlines)
        let translation = translation.trimmingCharacters(in: .whitespacesAndNewlines)
        if original != before.original || modern != before.modern {
            edits.lines[line.id] = LineEdit(original: original, modern: modern)
        }
        if translation != before.translation {
            edits.translations[language, default: [:]][line.id] = LineTranslation(text: translation, source: modern, byHand: true)
        }
    }

    /// Zurück zur ersten Lesung dieser Zeile (Text, Lesarten, Streifen und Übersetzungen).
    mutating func reset(_ line: ReadLine) {
        edits.lines[line.id] = nil
        edits.offsets[line.id] = nil
        for word in line.uncertainWords { edits.chosen[Self.key(line, word)] = nil }
        for language in edits.translations.keys { edits.translations[language]?[line.id] = nil }
    }

    /// Streifen verschieben; auf Wunsch rücken die Zeilen darunter auf derselben Seite mit.
    mutating func move(_ line: ReadLine, to offset: Double, withLinesBelow: Bool) {
        let delta = offset - (edits.offsets[line.id] ?? 0)
        let moved = withLinesBelow ? reading.lines.filter { $0.page == line.page && $0.line >= line.line } : [line]
        for item in moved {
            let value = LineGeometry.limited(offset: (edits.offsets[item.id] ?? 0) + delta, top: item.top, bottom: item.bottom)
            edits.offsets[item.id] = abs(value) < 0.0005 ? nil : value
        }
    }

    /// Lage des Streifens samt Verschiebung.
    func position(_ line: ReadLine) -> (top: Double, bottom: Double) {
        let shift = LineGeometry.limited(offset: edits.offsets[line.id] ?? 0, top: line.top, bottom: line.bottom)
        return (line.top + shift, line.bottom + shift)
    }

    // MARK: Übersetzung

    /// Zeilen, denen in dieser Sprache eine passende Übersetzung fehlt. Eigene Übersetzungen bleiben unangetastet.
    func untranslated(in language: String) -> [ReadLine] {
        reading.lines.filter { line in
            let now = modern(line)
            guard !now.isEmpty else { return false }
            guard let stored = translation(line, language: language), !stored.text.isEmpty else { return true }
            return stored.source != now
        }
    }

    /// Neue Übersetzungen übernehmen. Jede trägt den Wortlaut, aus dem sie entstand; hat der Nutzer die Zeile inzwischen
    /// geändert, bleibt sie als überholt erkennbar.
    mutating func store(_ translated: [String: LineTranslation], language: String) {
        for (id, item) in translated where !item.text.isEmpty {
            edits.translations[language, default: [:]][id] = item
        }
    }

    // MARK: Namen & Daten

    /// Ausgetauschte Wörter mit ihrer Zeile. Nur Wörter mit großem Anfangsbuchstaben und Zahlen können Name, Ort oder Datum sein.
    private var changes: [(line: ReadLine, change: WordChange)] {
        reading.lines.flatMap { line -> [(line: ReadLine, change: WordChange)] in
            var found = Words.changes(from: line.original, to: original(line))
            for change in Words.changes(from: line.modern, to: modern(line)) where !found.contains(change) { found.append(change) }
            return found.filter { $0.old.first.map { $0.isUppercase || $0.isNumber } ?? false }.map { (line: line, change: $0) }
        }
    }

    /// Kommt das alte Wort nirgends mehr vor? Dann meint die Änderung jede Nennung, sonst nur die dieser Zeile.
    private func isGone(_ word: String) -> Bool {
        !reading.lines.contains { Words.contains(word, in: original($0)) || Words.contains(word, in: modern($0)) }
    }

    private func belongs(_ event: LifeEvent, to line: ReadLine) -> Bool {
        if event.line > 0 { return event.line == line.line && max(1, event.page) == line.page }
        let quote = event.quote.trimmingCharacters(in: .whitespaces)
        return !quote.isEmpty && (line.original.contains(quote) || quote.contains(line.original) || line.modern.contains(quote))
    }

    var events: [LifeEvent] {
        let all = changes
        guard !all.isEmpty else { return reading.events }
        return reading.events.map { event in
            var out = event
            for (line, change) in all where belongs(event, to: line) || isGone(change.old) {
                out.person = Words.replacingAll(change.old, with: change.new, in: out.person)
                out.place = Words.replacingAll(change.old, with: change.new, in: out.place)
                out.quote = Words.replacingAll(change.old, with: change.new, in: out.quote)
                if belongs(event, to: line) { out.date = DateWords.replace(change, in: out.date) }
            }
            return out
        }
    }

    var people: [Person] {
        let all = changes
        guard !all.isEmpty else { return reading.people }
        let now = events
        return reading.people.map { person in
            var out = person
            for (_, change) in all {
                let renamed = Words.replacingAll(change.old, with: change.new, in: out.name)
                guard renamed != out.name else { continue }
                // Steht der alte Name noch in einer anderen Zeile, nur ändern, wenn das Ereignis dieser Person geändert wurde.
                let inEvent = zip(reading.events, now).contains { $0.person == person.name && $1.person == renamed }
                if isGone(change.old) || inEvent { out.name = renamed }
            }
            return out
        }
    }

    var mainPerson: String { Person.main(people) }

    /// Titel, Zusammenfassung und Hinweis mit den gewählten Namen.
    func renamed(_ text: String) -> String {
        changes.reduce(text) { out, item in isGone(item.change.old) ? Words.replacingAll(item.change.old, with: item.change.new, in: out) : out }
    }

    /// Text zum Kopieren und Teilen aus den gewählten Ebenen.
    func plainText(title: String, layers: Layers, language: String, footer: String) -> String {
        var out = [title]
        for line in reading.lines {
            let now = self.line(line, language: language)
            var parts: [String] = []
            if layers.original { parts.append(now.original) }
            if layers.modern { parts.append(now.modern) }
            if layers.translation && !now.translation.isEmpty {
                parts.append(now.translationIsStale ? "\(now.translation) (\(T("translation.stale")))" : now.translation)
            }
            let number = reading.pageCount > 1 ? "\(line.page)/\(line.line)" : "\(line.line)"
            out.append("\(number)  " + parts.joined(separator: "\n    "))
        }
        out.append("— " + footer)
        return out.joined(separator: "\n")
    }

    struct Layers { var original = false; var modern = true; var translation = false }
}

/// Tag, Monat und Jahr in einem Datum der Form 1843-03-14 (oder nur Jahr) austauschen.
enum DateWords {
    static func replace(_ change: WordChange, in date: String) -> String {
        var parts = date.split(separator: "-", omittingEmptySubsequences: false).map(String.init)
        let isISO = parts.count >= 1 && parts[0].count == 4 && parts.allSatisfy { Int($0) != nil }
        guard isISO else { return Words.replacingAll(change.old, with: change.new, in: date) }
        if let old = Int(change.old), let new = Int(change.new) {
            if change.old.count == 4, change.new.count == 4 {
                if parts[0] == change.old { parts[0] = change.new }
            } else if (1...31).contains(new), parts.count == 3, Int(parts[2]) == old {
                parts[2] = String(format: "%02d", new)
            }
        } else if let old = month(change.old), let new = month(change.new), parts.count >= 2, Int(parts[1]) == old {
            parts[1] = String(format: "%02d", new)
        }
        return parts.joined(separator: "-")
    }

    /// Monat aus deutschen, lateinischen, französischen und englischen Schreibweisen (auch gekürzt): „Mart.“ → 3.
    static func month(_ word: String) -> Int? {
        let w = word.lowercased().trimmingCharacters(in: CharacterSet.letters.inverted)
            .folding(options: .diacriticInsensitive, locale: Locale(identifier: "de"))
        guard w.count >= 3 else { return nil }
        let starts: [(String, Int)] = [
            ("jan", 1), ("jen", 1), ("feb", 2), ("hornung", 2), ("fev", 2), ("mar", 3), ("mer", 3), ("apr", 4), ("avr", 4),
            ("mai", 5), ("may", 5), ("maj", 5), ("jun", 6), ("juin", 6), ("jul", 7), ("juil", 7), ("aug", 8), ("aou", 8),
            ("sep", 9), ("oct", 10), ("okt", 10), ("nov", 11), ("dec", 12), ("dez", 12)
        ]
        return starts.first { w.hasPrefix($0.0) }?.1
    }
}

/// Lesestand: Welche Zeile steht oben? Gespeichert wird erst, wenn der Nutzer wirklich gerollt hat; bloßes Öffnen und
/// Schließen ändert nichts.
struct ReadingTracker {
    /// So weit muss gerollt werden, bevor es als Lesen zählt.
    static let threshold: CGFloat = 20
    private(set) var baseline: CGFloat?

    /// Die Seite steht: von hier aus wird gemessen (nach dem Sprung zur gespeicherten Zeile).
    mutating func settle(at offset: CGFloat) { baseline = offset }

    /// `frames`: Zeilen-Kennung mit Ober- und Unterkante im sichtbaren Bereich (0 = oberer Rand).
    /// `nil` = Lesestand nicht ändern.
    func line(offset: CGFloat, frames: [LineFrame]) -> String? {
        guard let baseline, abs(offset - baseline) >= Self.threshold else { return nil }
        let sorted = frames.sorted { $0.top < $1.top }
        // Erste Zeile, die noch mindestens zur Hälfte zu sehen ist; ist alles durchgerollt, die letzte.
        return (sorted.first { ($0.top + $0.bottom) / 2 >= 0 } ?? sorted.last)?.id
    }
}

struct LineFrame: Equatable {
    let id: String
    let top: CGFloat
    let bottom: CGFloat
}

/// Zählt gelesene Seiten je Kalendermonat (Abo: bis zu 300). Dieselbe Lesung aus dem Zwischenspeicher zählt nur einmal.
/// Gespeichert werden nur Monat, Anzahl und Prüfsummen, keine Inhalte.
struct MonthlyPages {
    static let limit = 300
    private static let key = "zeilenweise.monthlyPages"

    private struct Record: Codable {
        var month: String
        var count: Int
        var seen: [String]
    }

    let store: UserDefaults
    var now: () -> Date = { Date() }

    init(store: UserDefaults = .standard, now: @escaping () -> Date = { Date() }) { self.store = store; self.now = now }

    private var month: String {
        let parts = Calendar(identifier: .gregorian).dateComponents([.year, .month], from: now())
        return "\(parts.year ?? 0)-\(parts.month ?? 0)"
    }

    private var record: Record {
        guard let data = store.data(forKey: Self.key), let saved = try? JSONDecoder().decode(Record.self, from: data),
              saved.month == month else { return Record(month: month, count: 0, seen: []) }
        return saved
    }

    var used: Int { record.count }
    var isUsedUp: Bool { used >= Self.limit }

    func note(_ fingerprint: String) {
        var now = record
        guard !now.seen.contains(fingerprint) else { return }
        now.count += 1
        now.seen.append(fingerprint)
        if let data = try? JSONEncoder().encode(now) { store.set(data, forKey: Self.key) }
    }

    /// Erster Tag des nächsten Monats: dann zählt es wieder bei null.
    var renewal: Date {
        let calendar = Calendar(identifier: .gregorian)
        let start = calendar.dateInterval(of: .month, for: now())?.end
        return start ?? now()
    }
}

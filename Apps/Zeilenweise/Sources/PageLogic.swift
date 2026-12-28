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

    /// Die n-te Stelle (1 = erste). Gibt es das Wort nur einmal, ist es diese; sonst gilt nur eine Nummer, die es wirklich gibt.
    /// Nie wird auf die erste Stelle ausgewichen: Lieber keine Stelle als die falsche.
    static func range(of word: String, nth: Int, in text: String) -> Range<String.Index>? {
        let all = ranges(of: word, in: text)
        if all.count == 1 { return all[0] }
        return all.indices.contains(nth - 1) ? all[nth - 1] : nil
    }

    static func contains(_ word: String, in text: String) -> Bool { !ranges(of: word, in: text).isEmpty }

    /// Alle ganzen Vorkommen austauschen (für Namen und Orte).
    static func replacingAll(_ word: String, with new: String, in text: String) -> String {
        var out = text
        for range in ranges(of: word, in: text).reversed() { out.replaceSubrange(range, with: new) }
        return out
    }

    /// Plätze eines Textstücks, gezählt in Wörtern. Beginnt es mitten in einem Wort („(Hansen“), gehört es zu diesem.
    static func slots(of place: Range<String.Index>, in text: String) -> Range<Int> {
        let before = tokens(String(text[..<place.lowerBound])).count
        let isGlued = place.lowerBound > text.startIndex && !text[text.index(before: place.lowerBound)].isWhitespace
        let first = isGlued ? max(0, before - 1) : before
        return first..<(first + max(1, tokens(String(text[place])).count))
    }

    static func tokens(_ text: String) -> [String] { text.split(whereSeparator: \.isWhitespace).map(String.init) }

    /// Steht hier mindestens ein gelesenes Wort? Lücken „[...]“ und das Zeichen „[?]“ zählen nicht.
    static func isReadable(_ text: String) -> Bool {
        text.replacingOccurrences(of: "\\[[^\\]]*\\]", with: " ", options: .regularExpression).contains { $0.isLetter || $0.isNumber }
    }

    /// Wort ohne Satzzeichen am Rand: „Paradeplatz.“ → „Paradeplatz“. Lücken „[...]“ bleiben, wie sie sind.
    static func bare(_ token: String) -> String {
        if token.contains("[") { return token }
        return token.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
    }

    /// Welche Wörter hat eine Handänderung ausgetauscht? Gleicher Anfang und gleiches Ende fallen weg; dazwischen
    /// Wort für Wort, oder ein altes Wort gegen mehrere neue. Bei größeren Umbauten wird nichts geraten.
    static func changes(from old: String, to new: String) -> [WordChange] {
        let x = tokens(old), y = tokens(new)
        let shorter = min(x.count, y.count)
        var head = 0, tail = 0
        while head < shorter, x[head] == y[head] { head += 1 }
        while tail < shorter - head, x[x.count - 1 - tail] == y[y.count - 1 - tail] { tail += 1 }
        let a = Array(x[head..<(x.count - tail)]), b = Array(y[head..<(y.count - tail)])
        guard !a.isEmpty, !b.isEmpty else { return [] }
        let pairs: [(String, String)]
        if a.count == b.count { pairs = Array(zip(a, b)) } else if a.count == 1 { pairs = [(a[0], b.joined(separator: " "))] } else { return [] }
        return pairs.enumerated().map { place, pair in
            let index = head + place
            return WordChange(old: bare(pair.0), new: bare(pair.1), before: index > 0 ? bare(x[index - 1]) : "",
                              after: x[min(x.count, index + 1)..<min(x.count, index + 3)].map(bare))
        }
        .filter { !$0.old.isEmpty && !$0.new.isEmpty && $0.old != $0.new }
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
    /// Wort davor und bis zu zwei Wörter danach (für Tag und Monat: „14. Martii“, „14 de marzo“).
    var before = ""
    var after: [String] = []

    func isSame(as other: WordChange) -> Bool { old == other.old && new == other.new }
}

/// Trägt Wortstellen von einem Text in den von Hand geänderten Text hinüber. Übernommen wird eine Stelle nur, wenn es genau
/// eine Möglichkeit gibt und ein Nachbar mitgewandert ist; sonst gilt sie als verloren.
enum WordTrace {
    private struct Piece {
        let text: String
        let range: Range<Int>
    }

    /// Wörter und einzelne Satzzeichen mit ihrer Lage (in Zeichen).
    private static func pieces(_ text: String) -> [Piece] {
        var out: [Piece] = []
        var word = "", start = 0
        func close(_ end: Int) { if !word.isEmpty { out.append(Piece(text: word, range: start..<end)); word = "" } }
        for (index, c) in text.enumerated() {
            if c.isLetter || c.isNumber {
                if word.isEmpty { start = index }
                word.append(c)
            } else {
                close(index)
                if !c.isWhitespace { out.append(Piece(text: String(c), range: index..<(index + 1))) }
            }
        }
        close(text.count)
        return out
    }

    /// Für jedes Stück von `a` das einzige mögliche Gegenstück in `b` (längste gemeinsame Folge).
    private static func partners(_ a: [Piece], _ b: [Piece]) -> [Int: Int] {
        let n = a.count, m = b.count
        var front = [[Int]](repeating: [Int](repeating: 0, count: m + 1), count: n + 1)
        var rest = front
        for i in 0..<n { for j in 0..<m { front[i + 1][j + 1] = a[i].text == b[j].text ? front[i][j] + 1 : max(front[i][j + 1], front[i + 1][j]) } }
        for i in (0..<n).reversed() { for j in (0..<m).reversed() { rest[i][j] = a[i].text == b[j].text ? rest[i + 1][j + 1] + 1 : max(rest[i + 1][j], rest[i][j + 1]) } }
        let best = front[n][m]
        var out: [Int: Int] = [:]
        for i in 0..<n {
            // Lässt sich das Stück ebenso gut weglassen, ist seine Stelle nicht sicher.
            if (0...m).contains(where: { front[i][$0] + rest[i + 1][$0] == best }) { continue }
            let hits = (0..<m).filter { a[i].text == b[$0].text && front[i][$0] + 1 + rest[i + 1][$0 + 1] == best }
            if hits.count == 1 { out[i] = hits[0] }
        }
        return out
    }

    static func carry(_ spots: [String: Range<Int>], from old: String, to new: String) -> [String: Range<Int>] {
        guard old != new else { return spots }
        let a = pieces(old), b = pieces(new)
        guard !a.isEmpty, !b.isEmpty else { return [:] }
        let partner = partners(a, b)
        let from = Array(old), to = Array(new)
        var out: [String: Range<Int>] = [:]
        for (key, spot) in spots {
            let own = a.indices.filter { a[$0].range.overlaps(spot) }
            guard let first = own.first, let last = own.last, let start = partner[first], let end = partner[last], end - start == last - first,
                  own.allSatisfy({ partner[$0] == start + $0 - first }) else { continue }
            let left = first == 0 ? start == 0 : partner[first - 1] == start - 1
            let right = last == a.count - 1 ? end == b.count - 1 : partner[last + 1] == end + 1
            guard left || right else { continue }
            let lower = b[start].range.lowerBound + spot.lowerBound - a[first].range.lowerBound
            let range = lower..<(lower + spot.count)
            guard range.lowerBound >= 0, range.upperBound <= to.count, Array(from[spot]) == Array(to[range]) else { continue }
            out[key] = range
        }
        return out
    }
}

/// Was der Nutzer an einer Seite geändert hat. Wird mit der Seite gespeichert, die Lesung der KI bleibt unverändert daneben.
struct PageEdits: Codable, Equatable {
    /// Gewählte Lesarten: "<seite>-<zeile>|<wort>|<nummer>" → gewählter Text (`PageText.key`). Ältere Seiten ohne Nummer werden
    /// beim Lesen umgeschrieben.
    var chosen: [String: String] = [:]
    /// Von Hand berichtigte Zeilen: "<seite>-<zeile>" → Text.
    var lines: [String: LineEdit] = [:]
    /// Bildstreifen verschoben: "<seite>-<zeile>" → Anteil der Bildhöhe (+ = nach unten).
    var offsets: [String: Double] = [:]
    /// Übersetzungen je Sprache und Zeile, die nicht aus der ersten Lesung stammen.
    var translations: [String: [String: LineTranslation]] = [:]
    /// Der Nutzer möchte statt der freigestellten Tinte die Ausschnitte aus dem Foto sehen.
    var showsPhoto = false

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        chosen = (try? c.decodeIfPresent([String: String].self, forKey: .chosen)) ?? [:]
        lines = (try? c.decodeIfPresent([String: LineEdit].self, forKey: .lines)) ?? [:]
        offsets = (try? c.decodeIfPresent([String: Double].self, forKey: .offsets)) ?? [:]
        translations = (try? c.decodeIfPresent([String: [String: LineTranslation]].self, forKey: .translations)) ?? [:]
        showsPhoto = (try? c.decodeIfPresent(Bool.self, forKey: .showsPhoto)) ?? false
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

/// Abschrift oder heutige Schreibweise.
enum TextLayer: CaseIterable, Hashable { case original, modern }

/// Ein unsicheres (oder schon entschiedenes) Wort an seiner Stelle im gezeigten Text.
struct WordMark: Equatable {
    let word: UncertainWord
    /// Lage in Zeichen.
    let range: Range<Int>
    /// Noch nicht entschieden.
    let isOpen: Bool
}

/// Eine Seite mit allen Änderungen. Reine Rechenlogik, damit Anzeige, Kopie, PDF und Mappe immer dasselbe zeigen.
struct PageText {
    let reading: HandwritingReading
    var edits: PageEdits
    /// Sprache, in die die erste Lesung übersetzt wurde.
    let baseLanguage: String

    init(_ reading: HandwritingReading, edits: PageEdits = PageEdits(), baseLanguage: String) {
        self.reading = reading; self.edits = edits; self.baseLanguage = baseLanguage
        upgradeOldChoices()
    }

    /// Kennung eines Worts: Zeile, Wort und seine Nummer in der Abschrift, damit gleiche Wörter einer Zeile getrennt bleiben.
    static func key(_ line: ReadLine, _ word: UncertainWord) -> String { "\(oldKey(line, word))|\(word.nthOriginal)" }

    private static func oldKey(_ line: ReadLine, _ word: UncertainWord) -> String { "\(line.id)|\(word.text)" }

    /// Wahl aus älteren Fassungen (Schlüssel ohne Nummer) übernehmen, so wie sie damals zu sehen war. Lässt sich die Stelle nicht
    /// eindeutig bestimmen, wird daraus eine sichtbare Handänderung der Zeile.
    private mutating func upgradeOldChoices() {
        guard !edits.chosen.isEmpty else { return }
        for line in reading.lines {
            var unclear: [(UncertainWord, String)] = []
            for word in line.uncertainWords {
                guard let pick = edits.chosen[Self.oldKey(line, word)] else { continue }
                if TextLayer.allCases.contains(where: { Self.place(word, of: line, in: $0) != nil }) {
                    if edits.chosen[Self.key(line, word)] == nil { edits.chosen[Self.key(line, word)] = pick }
                } else if pick != word.text, !unclear.contains(where: { $0.0 == word }) {
                    unclear.append((word, pick))
                }
            }
            for word in line.uncertainWords { edits.chosen[Self.oldKey(line, word)] = nil }
            guard edits.lines[line.id] == nil, !unclear.isEmpty else { continue }
            var edit = LineEdit(original: original(line), modern: modern(line))
            for (word, pick) in unclear {
                if let range = Words.ranges(of: word.placeInOriginal(of: line), in: edit.original).first { edit.original.replaceSubrange(range, with: pick) }
                if let range = Words.ranges(of: word.placeInModern(of: line), in: edit.modern).first { edit.modern.replaceSubrange(range, with: word.modern(for: pick, in: line)) }
            }
            edits.lines[line.id] = edit
        }
    }

    // MARK: Wortstellen

    /// Alle Stellen, die für das Wort in der unveränderten Lesung infrage kommen.
    static func candidates(_ word: UncertainWord, of line: ReadLine, in layer: TextLayer) -> [Range<String.Index>] {
        let isOld = word.textOriginal.isEmpty && word.textModern.isEmpty
        switch layer {
        case .original:
            let text = word.placeInOriginal(of: line)
            if !isOld, let own = Words.range(of: text, nth: word.nthOriginal, in: line.original) { return [own] }
            return Words.ranges(of: text, in: line.original)
        case .modern:
            // Neue Lesungen sagen eigens, wenn es das Wort in der heutigen Zeile nicht gibt.
            if !isOld && word.textModern.isEmpty { return [] }
            let text = word.placeInModern(of: line)
            if !isOld, let own = Words.range(of: text, nth: word.nthModern, in: line.modern) { return [own] }
            return Words.ranges(of: text, in: line.modern)
        }
    }

    /// Stelle des Worts in der unveränderten Lesung; `nil`, wenn sie nicht eindeutig ist (gleiche Wörter ohne Nummer oder zwei
    /// unsichere Wörter mit derselben Angabe).
    static func place(_ word: UncertainWord, of line: ReadLine, in layer: TextLayer) -> Range<String.Index>? {
        let own = candidates(word, of: line, in: layer)
        guard own.count == 1, let place = own.first else { return nil }
        // Ältere Lesungen nennen nur das Wort der Abschrift: Steht es dort mehrmals, ist auch die heutige Stelle geraten.
        if layer == .modern, word.textOriginal.isEmpty, word.textModern.isEmpty, candidates(word, of: line, in: .original).count > 1 { return nil }
        let claims = line.uncertainWords.filter { other in candidates(other, of: line, in: layer).contains { $0.overlaps(place) } }
        return claims.count <= 1 ? place : nil
    }

    /// Text einer Zeile mit den Stellen ihrer unsicheren Wörter (in Zeichen).
    private struct Placed {
        var text: String
        var spots: [String: Range<Int>]

        func replacing(_ key: String, with new: String) -> String {
            guard let spot = spots[key] else { return text }
            var out = Array(text)
            out.replaceSubrange(spot, with: Array(new))
            return String(out)
        }
    }

    /// Lesung der KI mit den gewählten Lesarten, ohne Handänderung.
    private func read(_ line: ReadLine, _ layer: TextLayer) -> Placed {
        let text = layer == .original ? line.original : line.modern
        let places = line.uncertainWords.compactMap { word in Self.place(word, of: line, in: layer).map { (word: word, range: $0) } }
            .sorted { $0.range.lowerBound < $1.range.lowerBound }
        var out = Placed(text: "", spots: [:])
        var from = text.startIndex
        for item in places where item.range.lowerBound >= from {
            out.text += text[from..<item.range.lowerBound]
            var piece = String(text[item.range])
            if let pick = edits.chosen[Self.key(line, item.word)], !pick.isEmpty, !item.word.isFirstReading(pick, in: line) {
                piece = layer == .original ? pick : item.word.modern(for: pick, in: line)
            }
            let start = out.text.count
            out.text += piece
            out.spots[Self.key(line, item.word)] = start..<(start + piece.count)
            from = item.range.upperBound
        }
        out.text += text[from...]
        return out
    }

    /// So steht die Zeile jetzt da. Nach einer Handänderung wandern die Wortstellen mit, soweit sie eindeutig bleiben.
    private func current(_ line: ReadLine, _ layer: TextLayer) -> Placed {
        let base = read(line, layer)
        guard let edit = edits.lines[line.id] else { return base }
        let text = layer == .original ? edit.original : edit.modern
        return Placed(text: text, spots: WordTrace.carry(base.spots, from: base.text, to: text))
    }

    /// In welchen Ebenen würde eine Wahl für dieses Wort etwas ändern? Leer: Die Stelle ist nicht eindeutig, dann berichtigt der
    /// Nutzer die Zeile selbst.
    func layers(_ line: ReadLine, _ word: UncertainWord) -> Set<TextLayer> {
        let key = Self.key(line, word)
        return Set(TextLayer.allCases.filter { current(line, $0).spots[key] != nil })
    }

    /// Markierte Wörter einer Ebene: offene und schon entschiedene. Ist die Stelle eines offenen Worts nicht eindeutig, sind alle
    /// infrage kommenden Stellen markiert.
    func marks(_ line: ReadLine, _ layer: TextLayer) -> [WordMark] {
        let now = current(line, layer)
        let open = openWords(line)
        return line.uncertainWords.flatMap { word -> [WordMark] in
            let isOpen = open.contains(word)
            if let spot = now.spots[Self.key(line, word)] { return [WordMark(word: word, range: spot, isOpen: isOpen)] }
            guard isOpen, layers(line, word).isEmpty else { return [] }
            let text = layer == .original ? line.original : line.modern
            // Eine andere, schon gewählte Lesart davor kann länger oder kürzer sein als das Gelesene: Die Stellen dahinter rücken mit.
            let placed = line.uncertainWords.compactMap { other -> (end: String.Index, growth: Int)? in
                guard let own = Self.place(other, of: line, in: layer), let spot = now.spots[Self.key(line, other)] else { return nil }
                return (own.upperBound, spot.count - text[own].count)
            }
            return Self.candidates(word, of: line, in: layer).map { range in
                let growth = placed.filter { $0.end <= range.lowerBound }.reduce(0) { $0 + $1.growth }
                let start = text.distance(from: text.startIndex, to: range.lowerBound) + growth
                return WordMark(word: word, range: start..<(start + text[range].count), isOpen: true)
            }
        }
        .sorted { $0.range.lowerBound < $1.range.lowerBound }
    }

    // MARK: Zeilen

    func original(_ line: ReadLine) -> String { current(line, .original).text }

    func modern(_ line: ReadLine) -> String { current(line, .modern).text }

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

    /// Unsichere Wörter, die noch nicht entschieden sind. Nach einer Handänderung nur, was noch unverändert dasteht.
    func openWords(_ line: ReadLine) -> [UncertainWord] {
        line.uncertainWords.filter { word in
            guard edits.chosen[Self.key(line, word)] == nil else { return false }
            return edits.lines[line.id] == nil || !layers(line, word).isEmpty
        }
    }

    /// Schon entschiedene Wörter: Sie bleiben antippbar, damit sich die Wahl ändern oder zurücknehmen lässt.
    func decidedWords(_ line: ReadLine) -> [UncertainWord] {
        line.uncertainWords.filter { edits.chosen[Self.key(line, $0)] != nil && !layers(line, $0).isEmpty }
    }

    // MARK: Ändern

    /// Lesart wählen. Getauscht wird genau dieses Wort, auch in einer von Hand geänderten Zeile. Rückgabe: die Ebenen, in denen sich
    /// etwas ändern ließ. Leer heißt: nichts geändert, weil die Stelle nicht eindeutig ist.
    @discardableResult
    mutating func choose(_ pick: String, line: ReadLine, word: UncertainWord) -> Set<TextLayer> {
        let key = Self.key(line, word)
        let hit = layers(line, word)
        guard !hit.isEmpty else { return [] }
        if edits.lines[line.id] != nil {
            let new = word.isFirstReading(pick, in: line) ? word.placeInOriginal(of: line) : pick
            edits.lines[line.id] = LineEdit(original: current(line, .original).replacing(key, with: new),
                                            modern: current(line, .modern).replacing(key, with: word.modern(for: pick, in: line)))
        }
        edits.chosen[key] = pick
        dropEmptyEdit(line)
        return hit
    }

    /// Wahl zurücknehmen: Das Wort steht wieder da wie zuerst gelesen und gilt wieder als offen.
    mutating func unchoose(line: ReadLine, word: UncertainWord) {
        guard edits.chosen[Self.key(line, word)] != nil else { return }
        choose(word.placeInOriginal(of: line), line: line, word: word)
        edits.chosen[Self.key(line, word)] = nil
        dropEmptyEdit(line)
    }

    /// Steht wieder genau die Lesung da, gilt die Zeile nicht mehr als von Hand geändert.
    private mutating func dropEmptyEdit(_ line: ReadLine) {
        guard let edit = edits.lines[line.id], edit == LineEdit(original: read(line, .original).text, modern: read(line, .modern).text) else { return }
        edits.lines[line.id] = nil
    }

    /// Zeile von Hand berichtigen. Steht danach wieder die Lesung da, gilt die Zeile als unverändert.
    mutating func correct(_ line: ReadLine, original: String, modern: String, translation: String, language: String) {
        let before = self.line(line, language: language)
        let original = original.trimmingCharacters(in: .whitespacesAndNewlines)
        let modern = modern.trimmingCharacters(in: .whitespacesAndNewlines)
        let translation = translation.trimmingCharacters(in: .whitespacesAndNewlines)
        if original != before.original || modern != before.modern {
            edits.lines[line.id] = LineEdit(original: original, modern: modern)
            dropEmptyEdit(line)
        }
        if translation != before.translation {
            edits.translations[language, default: [:]][line.id] = LineTranslation(text: translation, source: modern, byHand: true)
        }
    }

    /// Die Übersetzung passt trotz der Änderung noch: Sie gilt ab jetzt für den jetzigen Wortlaut der Zeile.
    mutating func confirmTranslation(_ line: ReadLine, language: String) {
        let now = self.line(line, language: language)
        guard now.translationIsStale else { return }
        edits.translations[language, default: [:]][line.id] = LineTranslation(text: now.translation, source: now.modern, byHand: true)
    }

    /// Hat der Nutzer an dieser Zeile etwas geändert (Text, Lesart, Ausschnitt oder Übersetzung)?
    func isChanged(_ line: ReadLine) -> Bool {
        edits.lines[line.id] != nil || edits.offsets[line.id] != nil
            || line.uncertainWords.contains { edits.chosen[Self.key(line, $0)] != nil }
            || edits.translations.values.contains { $0[line.id]?.byHand == true }
    }

    /// Zurück zur ersten Lesung dieser Zeile (Text, Lesarten, Streifen und Übersetzungen).
    mutating func reset(_ line: ReadLine) {
        edits.lines[line.id] = nil
        edits.offsets[line.id] = nil
        for word in line.uncertainWords { edits.chosen[Self.key(line, word)] = nil }
        for language in edits.translations.keys { edits.translations[language]?[line.id] = nil }
    }

    /// Streifen verschieben; auf Wunsch rücken die Zeilen darunter auf derselben Seite mit. Gemerkt wird die volle Verschiebung,
    /// begrenzt wird erst beim Ausschneiden: So führt Hin- und Zurückschieben jede Zeile an ihren alten Platz.
    mutating func move(_ line: ReadLine, to offset: Double, withLinesBelow: Bool) {
        let shown = LineGeometry.limited(offset: edits.offsets[line.id] ?? 0, top: line.top, bottom: line.bottom)
        let new = LineGeometry.limited(offset: offset, top: line.top, bottom: line.bottom)
        let delta = new - shown
        guard abs(delta) >= 0.0005 else { return }
        edits.offsets[line.id] = abs(new) < 0.0005 ? nil : new
        guard withLinesBelow, let index = reading.lines.firstIndex(where: { $0.id == line.id }) else { return }
        for item in reading.lines[(index + 1)...] where item.page == line.page {
            let value = (edits.offsets[item.id] ?? 0) + delta
            edits.offsets[item.id] = abs(value) < 0.0005 ? nil : value
        }
    }

    /// Lage des Streifens samt Verschiebung.
    func position(_ line: ReadLine) -> (top: Double, bottom: Double) {
        let shift = LineGeometry.limited(offset: edits.offsets[line.id] ?? 0, top: line.top, bottom: line.bottom)
        return (line.top + shift, line.bottom + shift)
    }

    // MARK: Übersetzung

    /// Sprachen, in denen es für diese Seite schon eine Übersetzung gibt (ohne etwas zu senden).
    var translatedLanguages: [String] {
        [baseLanguage] + edits.translations.filter { $0.key != baseLanguage && $0.value.values.contains { !$0.text.isEmpty } }.keys.sorted()
    }

    /// Zeilen, denen in dieser Sprache eine passende Übersetzung fehlt. Eigene Übersetzungen des Nutzers gehören nie dazu.
    func untranslated(in language: String) -> [ReadLine] {
        reading.lines.filter { line in
            let now = modern(line)
            guard !now.isEmpty else { return false }
            guard let stored = translation(line, language: language), !stored.text.isEmpty else { return true }
            return stored.source != now && !stored.byHand
        }
    }

    /// Neue Übersetzungen übernehmen. Jede trägt den Wortlaut, aus dem sie entstand; hat der Nutzer die Zeile inzwischen
    /// geändert, bleibt sie als überholt erkennbar. Selbst eingetippte Übersetzungen werden nie überschrieben.
    mutating func store(_ translated: [String: LineTranslation], language: String) {
        for (id, item) in translated where !item.text.isEmpty {
            if let own = edits.translations[language]?[id], own.byHand, !own.text.isEmpty { continue }
            edits.translations[language, default: [:]][id] = item
        }
    }

    // MARK: Namen & Daten

    /// Ausgetauschte Wörter mit ihrer Zeile. Nur Wörter mit großem Anfangsbuchstaben und Zahlen können Name, Ort oder Datum sein.
    private var allChanges: [(line: ReadLine, change: WordChange)] {
        reading.lines.flatMap { line -> [(line: ReadLine, change: WordChange)] in
            (Words.changes(from: line.original, to: original(line)) + Words.changes(from: line.modern, to: modern(line)))
                .filter { $0.old.first.map { $0.isUppercase || $0.isNumber } ?? false }.map { (line: line, change: $0) }
        }
    }

    /// Dieselben, je Zeile jeden Tausch nur einmal (Abschrift und heutige Zeile ändern sich meist gleich).
    private var changes: [(line: ReadLine, change: WordChange)] {
        allChanges.reduce(into: []) { out, item in
            if !out.contains(where: { $0.line.id == item.line.id && $0.change.isSame(as: item.change) }) { out.append(item) }
        }
    }

    /// Kommt das alte Wort nirgends mehr vor? Dann meint die Änderung jede Nennung, sonst nur die dieser Zeile.
    private func isGone(_ word: String) -> Bool {
        !reading.lines.contains { Words.contains(word, in: original($0)) || Words.contains(word, in: modern($0)) }
    }

    private func belongs(_ event: LifeEvent, to line: ReadLine) -> Bool {
        let quote = event.quote.trimmingCharacters(in: .whitespaces)
        let isQuoted = !quote.isEmpty && (line.original.contains(quote) || quote.contains(line.original) || line.modern.contains(quote))
        guard event.line > 0 else { return isQuoted }
        guard event.line == line.line, max(1, event.page) == line.page else { return false }
        // Zwei Zeilen mit derselben Nummer (Randnotiz): Nur die zitierte zählt.
        return isQuoted || reading.lines.filter { $0.page == line.page && $0.line == line.line }.count == 1
    }

    var events: [LifeEvent] {
        let all = changes
        guard !all.isEmpty else { return reading.events }
        let dates = allChanges
        let names = Set((reading.people.map(\.name) + reading.events.map(\.person)).flatMap { Words.tokens($0).map { Words.bare($0).lowercased() } })
        return reading.events.map { event in
            var out = event
            for (line, change) in all where belongs(event, to: line) || isGone(change.old) {
                out.person = Words.replacingAll(change.old, with: change.new, in: out.person)
                out.place = Words.replacingAll(change.old, with: change.new, in: out.place)
                out.quote = Words.replacingAll(change.old, with: change.new, in: out.quote)
            }
            for (line, change) in dates where belongs(event, to: line) {
                let result = DateWords.replace(change, in: out.date, names: names)
                out.date = result.date
                // Vielleicht ist das Datum gemeint, sicher ist es nicht: stehen lassen und mit „?“ zeigen.
                if result.isDoubtful { out.uncertain = true }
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
        var out = [signed(title)]
        for line in reading.lines {
            var parts: [String] = []
            if layers.original { parts.append(written(line, .original)) }
            if layers.modern { parts.append(written(line, .modern)) }
            if layers.translation { parts.append(writtenTranslation(line, language: language)) }
            out.append("\(number(of: line))  " + parts.filter { !$0.isEmpty }.joined(separator: "\n    "))
        }
        if DoubtSign.isUsed(in: out.joined(separator: "\n")) { out.append(DoubtSign.legend) }
        out.append("— " + footer)
        return out.joined(separator: "\n")
    }

    /// Nummer einer Zeile in Kopie und PDF, bei mehreren Seiten mit der Seite: „2/1“.
    func number(of line: ReadLine) -> String { reading.pageCount > 1 ? "\(line.page)/\(line.line)" : "\(line.line)" }

    struct Layers { var original = false; var modern = true; var translation = false }
}

/// Tag, Monat und Jahr in einem Datum der Form 1843-03-14 (oder nur Jahr) austauschen. Nur was sicher zum Datum gehört:
/// Namen („Marie“, „Julius“) und Altersangaben („14 Jahre“) ändern es nie.
enum DateWords {
    static func replace(_ change: WordChange, in date: String, names: Set<String> = []) -> (date: String, isDoubtful: Bool) {
        var parts = date.split(separator: "-", omittingEmptySubsequences: false).map(String.init)
        let isName = names.contains(change.old.lowercased())
        guard parts[0].count == 4, parts.allSatisfy({ Int($0) != nil }) else {
            return (isName ? date : Words.replacingAll(change.old, with: change.new, in: date), false)
        }
        let whole = parts.compactMap { Int($0) }
        if let old = numeric(change.old), let new = numeric(change.new) {
            // Ganzes Datum in Ziffern: „14.3.1843“.
            guard parts.count == 3, whole == [old.year, old.month, old.day] else { return (date, false) }
            return (String(format: "%04d-%02d-%02d", new.year, new.month, new.day), false)
        }
        if change.old.count == 4, let old = Int(change.old) {
            guard whole[0] == old else { return (date, false) }
            guard change.new.count == 4, Int(change.new) != nil else { return (date, true) }
            parts[0] = change.new
        } else if let old = day(change.old) {
            guard parts.count == 3, whole[2] == old, !change.after.contains(where: isAge) else { return (date, false) }
            let isBesideMonth = (change.after + [change.before]).contains { month($0) != nil && !names.contains($0.lowercased()) }
            guard isBesideMonth, let new = day(change.new) else { return (date, true) }
            parts[2] = String(format: "%02d", new)
        } else if let old = month(change.old) {
            guard parts.count >= 2, whole[1] == old else { return (date, false) }
            let isBesideNumber = (change.after.prefix(1) + [change.before]).contains { $0.contains(where: \.isNumber) }
            guard !isName || isBesideNumber else { return (date, false) }
            guard !isName, let new = month(change.new) else { return (date, true) }
            parts[1] = String(format: "%02d", new)
        }
        return (parts.joined(separator: "-"), false)
    }

    /// „14“, „14ten“, „14th“ → 14.
    static func day(_ word: String) -> Int? {
        let digits = word.prefix { $0.isASCII && $0.isNumber }
        guard (1...2).contains(digits.count), let value = Int(digits), (1...31).contains(value) else { return nil }
        return ["", "te", "ten", "ter", "tes", "th", "st", "nd", "rd", "er", "e", "o", "º", "ª"].contains(word.dropFirst(digits.count).lowercased()) ? value : nil
    }

    private static func numeric(_ word: String) -> (day: Int, month: Int, year: Int)? {
        let parts = word.split(whereSeparator: { "./-".contains($0) }).map(String.init)
        guard parts.count == 3, parts[2].count == 4, let d = Int(parts[0]), let m = Int(parts[1]), let y = Int(parts[2]),
              (1...31).contains(d), (1...12).contains(m) else { return nil }
        return (d, m, y)
    }

    private static func isAge(_ word: String) -> Bool {
        ["jahr", "jahre", "jahren", "jahres", "j", "monat", "monate", "monaten", "woche", "wochen", "tag", "tage", "tagen", "stunde", "stunden", "alt",
         "year", "years", "month", "months", "week", "weeks", "days", "old", "annos", "annorum", "anni", "ans", "mois", "jours", "años", "anos",
         "meses", "mesi", "giorni", "jaar", "maanden", "dagen", "lat", "miesięcy", "dni"].contains(word.lowercased())
    }

    /// Monat aus ganzen Monatsnamen und üblichen Kürzeln (Deutsch, Latein und die Sprachen der App): „Mart.“ → 3. Ein Wort, das
    /// nur so anfängt („Marie“, „Maier“, „Auguste“), ist kein Monat.
    static func month(_ word: String) -> Int? {
        let w = word.lowercased().trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
            .folding(options: .diacriticInsensitive, locale: Locale(identifier: "de"))
        return months[w]
    }

    private static let months: [String: Int] = {
        let names = [
            "januar jan jaenner janner jenner januarii januarius january janvier janv enero ene gennaio genn janeiro januari stycznia styczen",
            "februar feb febr feber hornung februarii februarius february fevrier fevr febrero febbraio febbr fevereiro fev februari lutego luty",
            "marz maerz mrz merz mart martii martius march mar mars marzo marco maart mrt marca marzec",
            "april apr aprill aprilis avril avr abril abr aprile kwietnia kwiecien",
            "mai mey may maii maius maji majus mayo mag maggio maio mei maja maj",
            "juni jun junii junius june juin junio giugno giu junho czerwca czerwiec",
            "juli jul julii julius july juillet juil julio luglio lug julho lipca lipiec",
            "august aug augusti augustus aout agosto ago augusti sierpnia sierpien",
            "september sept sep septembris septembre septiembre settembre sett setembro set wrzesnia wrzesien 7ber 7bris",
            "oktober okt october oct octobris octobre octubre ottobre ott outubro out pazdziernika pazdziernik 8ber 8bris",
            "november nov novembris novembre noviembre novembro listopada listopad 9ber 9bris",
            "dezember dez december dec decembris decembre diciembre dic dicembre dezembro grudnia grudzien 10ber 10bris xber xbris"
        ]
        var out: [String: Int] = [:]
        for (index, list) in names.enumerated() { for name in list.split(separator: " ") { out[String(name)] = index + 1 } }
        return out
    }()
}

/// Lesestand: Welche Zeile steht oben? Gespeichert wird erst, wenn der Nutzer wirklich gerollt hat; bloßes Öffnen und
/// Schließen ändert nichts.
struct ReadingTracker {
    /// So weit muss gerollt werden, bevor es als Lesen zählt.
    static let threshold: CGFloat = 20
    private(set) var baseline: CGFloat?

    /// Die Seite steht: von hier aus wird gemessen (nach dem Sprung zur gespeicherten Zeile).
    mutating func settle(at offset: CGFloat) { baseline = offset }

    /// Über der Leseposition ist der Inhalt gewachsen: Das ist kein Rollen.
    mutating func shift(by growth: CGFloat) { baseline = baseline.map { $0 + growth } }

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

/// Hält die oberste sichtbare Zeile fest, wenn darüber etwas wächst (Zeilen werden erst nach dem Öffnen freigestellt).
enum ScrollAnchor {
    /// Um so viel muss die Rollfläche mitrücken. `old` und `new`: Lage der Zeilen vor und nach der Änderung samt Rollstand.
    static func growth(from old: ScrollSnapshot, to new: ScrollSnapshot) -> CGFloat {
        // Steht der Kopf der Seite noch im Bild, bleibt er stehen.
        guard let first = old.frames.min(by: { $0.top < $1.top }), first.top <= 0,
              let anchor = old.frames.filter({ $0.bottom > 0 }).min(by: { $0.top < $1.top }),
              let now = new.frames.first(where: { $0.id == anchor.id }) else { return 0 }
        let growth = (now.top + new.offset) - (anchor.top + old.offset)
        return abs(growth) < 0.5 ? 0 : growth
    }
}

/// Lage der Zeilen im Rollbereich.
struct ScrollSnapshot: Equatable {
    var offset: CGFloat = 0
    var frames: [LineFrame] = []
}

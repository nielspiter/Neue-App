import Foundation

/// Der Satz, an dem es weitergeht: ganz statt abgeschnitten, dazu die Originalzeilen, in denen er steht.
struct Passage: Equatable {
    /// Ganzer Satz (oder mehrere kurze). Geht der Text danach mitten im Satz weiter, endet er mit „…“.
    let text: String
    /// Die gemerkte Zeile.
    let line: ReadLine
    /// Höchstens drei Zeilen derselben Seite; die gemerkte ist immer dabei.
    let window: [ReadLine]
    /// Beginnt oder endet der Text mitten in einer Zeile: hinter welchem Satzende. `nil` = die Zeile gehört ganz dazu.
    var start: Spot? = nil
    var end: Spot? = nil

    /// Satzende in einer Zeile. Es steht in jeder Fassung an derselben Stelle der Reihe nach, auch in der Übersetzung.
    struct Spot: Equatable {
        let line: ReadLine
        /// Das wievielte Satzende innerhalb der Zeile, ab 1, und wie viele es dort sind.
        let number: Int
        let count: Int
    }

    /// Mehr steht nie auf einmal da.
    static let maxLines = 3
    static let maxLength = 220

    /// `text`: die gezeigte Fassung einer Zeile (Abschrift, heute oder Übersetzung).
    static func find(at line: ReadLine, in lines: [ReadLine], text: (ReadLine) -> String) -> Passage {
        let own = lines.filter { $0.page == line.page }
        guard let current = own.firstIndex(where: { $0.id == line.id }) else { return Passage(text: Words.shown(text(line)), line: line, window: [line]) }
        let flow = Flow(own.map(text))
        let spot = flow.lines[current]
        let touching = flow.sentences.filter { $0.overlaps(spot) }
        func rows(_ part: Range<Int>) -> ClosedRange<Int> {
            let hit = own.indices.filter { flow.lines[$0].overlaps(part) }
            return (hit.first ?? current)...(hit.last ?? current)
        }
        func fits(_ part: Range<Int>) -> Bool { part.count <= maxLength && rows(part).count <= maxLines }

        var part: Range<Int>?
        if let first = touching.first, let last = touching.last {
            let all = first.lowerBound..<last.upperBound
            // Sonst der Satz, der am meisten von der Zeile hat.
            part = fits(all) ? all : touching.filter(fits).max { $0.clamped(to: spot).count < $1.clamped(to: spot).count }
        }
        // Ist der Satz zu lang, beginnt der Ausschnitt mit ihm, sonst eine Zeile vor der gemerkten.
        let startsHere = flow.sentences.contains { $0.lowerBound == spot.lowerBound }
        var window = part.map(rows) ?? (startsHere ? current : max(0, current - 1))...min(own.count - 1, current + 1)
        // Nur Zeilen, die auch im Text stehen: Bild und Klartext zeigen dasselbe.
        while part == nil, window.count < min(maxLines, own.count) {
            window = window.upperBound + 1 < own.count ? window.lowerBound...(window.upperBound + 1) : (window.lowerBound - 1)...window.upperBound
        }
        let shown = part ?? flow.lines[window.lowerBound].lowerBound..<flow.lines[window.upperBound].upperBound
        func boundary(_ row: Int, _ place: Int?) -> Spot? {
            let ends = flow.innerEnds(of: row)
            guard let place, let index = ends.firstIndex(of: place) else { return nil }
            return Spot(line: own[row], number: index + 1, count: ends.count)
        }
        let before = flow.sentences.last { $0.upperBound <= shown.lowerBound }?.upperBound
        return Passage(text: flow.text(shown), line: own[current], window: Array(own[window]),
                       start: boundary(window.lowerBound, before), end: boundary(window.upperBound, shown.upperBound))
    }

    /// Anzahl der Wörter der Abschrift vor diesem Satzende; `nil`, wenn die Abschrift die Zeile anders gliedert.
    static func words(before spot: Spot, in lines: [ReadLine]) -> Int? {
        let own = lines.filter { $0.page == spot.line.page }
        guard let row = own.firstIndex(where: { $0.id == spot.line.id }) else { return nil }
        let flow = Flow(own.map(\.original)), ends = flow.innerEnds(of: row)
        guard ends.count == spot.count, ends.indices.contains(spot.number - 1) else { return nil }
        return Words.tokens(String(flow.letters[flow.lines[row].lowerBound..<ends[spot.number - 1]])).count
    }

    /// Alle Zeilen einer Seite als ein Text, mit der Lage jeder Zeile und jedes Satzes (in Zeichen).
    private struct Flow {
        private(set) var letters: [Character] = []
        private(set) var lines: [Range<Int>] = []
        private(set) var sentences: [Range<Int>] = []

        /// `closed`: Zeilen, an deren Ende sicher ein Satz endet, auch wenn der Text dort kein Satzzeichen hat („Most esteemed Sir,“).
        init(_ texts: [String], closed: Set<Int> = []) {
            // Überschrift aus einem einzelnen Wort („Conclusum“): Danach beginnt ein neuer Satz.
            var headings = Set<Int>()
            for (row, raw) in texts.enumerated() {
                let text = Array(raw.trimmingCharacters(in: .whitespacesAndNewlines))
                if !text.isEmpty, let last = letters.last {
                    if closed.contains(row - 1) {
                        headings.insert(letters.count - 1)
                        letters.append(" ")
                    } else if last == "-", letters.dropLast().last?.isLetter == true, text[0].isLowercase {
                        // Getrenntes Wort: „Unmöglich-“ + „keit“.
                        letters.removeLast()
                        if let place = lines.lastIndex(where: { !$0.isEmpty }) { lines[place] = lines[place].lowerBound..<(lines[place].upperBound - 1) }
                    } else {
                        if last.isLetter, text[0].isUppercase, let line = lines.last, !line.isEmpty, !letters[line].contains(where: \.isWhitespace) {
                            headings.insert(letters.count - 1)
                        }
                        letters.append(" ")
                    }
                }
                let start = letters.count
                letters += text
                lines.append(start..<letters.count)
            }
            var start = 0
            for index in letters.indices where headings.contains(index) || ends(at: index) {
                sentences.append(start..<(index + 1))
                start = index + 1
                while start < letters.count, letters[start].isWhitespace { start += 1 }
            }
            if start < letters.count { sentences.append(start..<letters.count) }
        }

        /// Satzenden innerhalb einer Zeile (nicht an ihrem Rand).
        func innerEnds(of row: Int) -> [Int] {
            let line = lines[row]
            return sentences.map(\.upperBound).filter { $0 > line.lowerBound && $0 < line.upperBound }
        }

        private static let short: Set<String> = ["prof", "geb", "gest", "verh", "sel", "seel", "bzw", "usw", "etc", "vgl", "hrn", "frl", "mad", "mons", "mlle", "mme", "sig", "ca", "ao"]

        /// Endet hier ein Satz? Punkte nach Kürzeln („Dr.“, „H.“) und Zahlen („6.“) zählen nicht.
        private func ends(at index: Int) -> Bool {
            guard ".!?;".contains(letters[index]), index + 1 == letters.count || letters[index + 1].isWhitespace else { return false }
            guard letters[index] == "." else { return true }
            let begin = letters[..<index].lastIndex { $0.isWhitespace }.map { $0 + 1 } ?? 0
            let word = String(letters[begin..<index]).trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
            guard Self.isFull(word) else { return false }
            return letters[(index + 1)...].first { !$0.isWhitespace }?.isLowercase != true
        }

        /// Beendet ein Punkt nach diesem Wort einen Satz?
        private static func isFull(_ word: String) -> Bool {
            // Kurze Wörter in Kleinschreibung („ook op.“) beenden einen Satz, Kürzel („Dr.“, „st.“) nicht.
            let isWord = word.count > 2 || (word.count == 2 && word == word.lowercased() && word.contains { "aeiouyäöü".contains($0) })
            return isWord && !word.allSatisfy(\.isNumber) && !short.contains(word.lowercased())
        }

        /// Endet diese Briefzeile mit einem Satz? Anders als mitten im Text zählt am Zeilenende auch eine Jahreszahl („1864.“).
        static func closes(_ text: String) -> Bool {
            let line = text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard let last = line.last, ".!?".contains(last) else { return false }
            guard last == "." else { return true }
            let word = (Words.tokens(line).last ?? "").trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
            let isYear = word.count == 4 && word.allSatisfy(\.isNumber)
            return isYear || isFull(word)
        }

        // MARK: Satzblöcke

        /// Zeilen, in denen dieses Textstück steht.
        func rows(_ part: Range<Int>) -> Range<Int> {
            let hit = lines.indices.filter { lines[$0].overlaps(part) }
            guard let first = hit.first, let last = hit.last else { return 0..<0 }
            return first..<(last + 1)
        }

        /// Teilt einen sehr langen Satz: möglichst nach einem Komma, sonst am Zeilenende, nie mitten im Wort.
        func pieces(_ sentence: Range<Int>, maxRows: Int) -> [Range<Int>] {
            var out: [Range<Int>] = []
            var start = sentence.lowerBound
            while true {
                let hit = rows(start..<sentence.upperBound)
                guard hit.count > maxRows else { break }
                let limit = lines[hit.lowerBound + maxRows - 1].upperBound
                let least = lines[hit.lowerBound + maxRows / 2].lowerBound
                let clause = (least..<limit).last { ",;:".contains(letters[$0]) && letters[$0 + 1].isWhitespace }
                var cut = clause.map { $0 + 1 } ?? limit
                if !letters[cut].isWhitespace, let gap = letters[start..<cut].lastIndex(where: \.isWhitespace), gap > start { cut = gap }
                out.append(start..<cut)
                start = cut
                while start < sentence.upperBound, letters[start].isWhitespace { start += 1 }
            }
            out.append(start..<sentence.upperBound)
            return out
        }

        /// Der Wortlaut mit allen Satzzeichen; „…“ nur, wo ein langer Satz geteilt ist.
        func plain(_ part: Range<Int>) -> String {
            var out = String(letters[part]).trimmingCharacters(in: .whitespaces)
            if !sentences.contains(where: { $0.lowerBound == part.lowerBound }) { out = "…\u{00A0}" + out }
            if !sentences.contains(where: { $0.upperBound == part.upperBound }) { out += "\u{00A0}…" }
            return out
        }

        /// Wo eine Zeile in `plain(part)` beginnt.
        func start(of row: Int, in part: Range<Int>) -> Int {
            let isWhole = sentences.contains { $0.lowerBound == part.lowerBound }
            return lines[row].lowerBound - part.lowerBound + (isWhole ? 0 : 2)
        }

        /// Eine Stelle mitten in einer Zeile als Anzahl der Wörter davor; `nil` am Rand der Zeile.
        func cut(_ row: Int, at place: Int, line: ReadLine) -> SentenceBlock.WordCut? {
            let own = lines[row]
            guard place > own.lowerBound, place < own.upperBound else { return nil }
            let words = Words.tokens(String(letters[own.lowerBound..<place])).count
            let count = Words.tokens(String(letters[own])).count
            return words > 0 && words < count ? SentenceBlock.WordCut(line: line, words: words, count: count) : nil
        }

        /// Textstück zum Zeigen; „…“ dort, wo mitten im Satz begonnen oder aufgehört wird.
        func text(_ part: Range<Int>) -> String {
            var out = String(letters[part]).trimmingCharacters(in: .whitespaces)
            while let last = out.last, ";,:-–".contains(last) { out.removeLast() }
            guard !out.isEmpty else { return "" }
            if !sentences.contains(where: { $0.lowerBound == part.lowerBound }) { out = "…\u{00A0}" + out }
            let isWhole = out.last.map { ".!?…“”\"".contains($0) } ?? false
            return Words.shown(isWhole ? out : out + "\u{00A0}…")
        }
    }
}

/// Ein Bildblock der Übersetzung: die Briefzeilen eines Satzes und darunter der ganze Satz.
struct SentenceBlock: Identifiable, Equatable {
    /// Stelle in der Reihe der Blöcke.
    let id: Int
    let text: String
    /// Zeilen derselben Seite. Endet ein Satz mitten in einer Zeile, steht sie auch im nächsten Block.
    let lines: [ReadLine]
    /// Erste Zeile, die in keinem früheren Block steht; ihre Nummer merkt sich der Lesestand.
    let anchor: ReadLine?
    /// Beginnt oder endet der Text mitten in einer Zeile: hinter welchem Satzende.
    var start: Passage.Spot? = nil
    var end: Passage.Spot? = nil
    /// Derselbe Text mit Lücken wie in der Lesung („[...]“) und die Stelle, an der jede Zeile darin beginnt (in Zeichen; kleiner als 0,
    /// wenn sie schon vor dem Block beginnt). So lassen sich einzelne Wörter markieren.
    var raw = ""
    var starts: [String: Int] = [:]
    /// Beginnt oder endet der Block mitten in einem sehr langen Satz: hinter welchem Wort der Zeile.
    var startCut: WordCut? = nil
    var endCut: WordCut? = nil

    struct WordCut: Equatable {
        let line: ReadLine
        /// So viele Wörter der gezeigten Zeile stehen davor, und so viele hat sie.
        let words: Int
        let count: Int
    }

    /// Die erste Zeile steht schon im Block darüber.
    var repeatsLine: Bool { lines.count > 1 && anchor?.id != lines.first?.id }

    /// So hoch wird ein Block höchstens; längere Sätze gehen im nächsten weiter.
    static let maxLines = 4

    /// Für den Streifen: Kräftig bleibt nur, was darunter steht.
    var passage: Passage? { lines.first.map { Passage(text: text, line: $0, window: lines, start: start, end: end) } }

    /// Markierte Wörter einer Zeile an ihrer Stelle im Text des Blocks. `text`: die Zeile, auf die sich `marks` bezieht.
    func marks(_ marks: [WordMark], of line: ReadLine, text: String) -> [WordMark] {
        guard let start = starts[line.id] else { return [] }
        let indent = text.prefix { $0.isWhitespace }.count
        let shown = Array(raw), given = Array(text)
        return marks.compactMap { mark in
            let from = start - indent + mark.range.lowerBound
            let to = from + mark.range.count
            guard from >= 0, to <= shown.count, mark.range.upperBound <= given.count else { return nil }
            // Endet der Block vor diesem Wort, steht dort etwas anderes.
            guard Array(shown[from..<to]) == Array(given[mark.range]) else { return nil }
            return WordMark(word: mark.word, range: from..<to, isOpen: mark.isOpen)
        }
    }

    func contains(_ id: String) -> Bool { lines.contains { $0.id == id } }
}

extension Passage {
    /// Alle Zeilen satzweise. `translation`: Übersetzung einer Zeile, `source`: ihre heutige Schreibweise. Zeilen ohne Übersetzung
    /// stehen für sich und zeigen die heutige Schreibweise.
    static func blocks(of lines: [ReadLine], translation: (ReadLine) -> String, source: (ReadLine) -> String) -> [SentenceBlock] {
        var out: [SentenceBlock] = []
        var seen = Set<String>()
        func add(_ raw: String, _ own: [ReadLine], starts: [String: Int], start: Spot? = nil, end: Spot? = nil) {
            let anchor = own.first { !seen.contains($0.id) }
            seen.formUnion(own.map(\.id))
            out.append(SentenceBlock(id: out.count, text: Words.shown(raw), lines: own, anchor: anchor, start: start, end: end, raw: raw, starts: starts))
        }

        var run: [(line: ReadLine, text: String)] = []
        func close() {
            guard !run.isEmpty else { return }
            let own = run.map(\.line), texts = run.map(\.text)
            run = []
            var closed = Set<Int>()
            for row in own.indices.dropLast() where Flow.closes(source(own[row])) {
                if texts[row + 1].first?.isLowercase != true { closed.insert(row) }
            }
            let flow = Flow(texts, closed: closed)
            for part in joined(flow) {
                let rows = flow.rows(part)
                guard let first = rows.first, let last = rows.last else { continue }
                var starts: [String: Int] = [:]
                for row in rows { starts[own[row].id] = flow.start(of: row, in: part) }
                add(flow.plain(part), Array(own[rows]), starts: starts, start: spot(own[first], flow.innerEnds(of: first), before: part.lowerBound),
                    end: spot(own[last], flow.innerEnds(of: last), at: part.upperBound))
                if out[out.count - 1].start == nil { out[out.count - 1].startCut = flow.cut(first, at: part.lowerBound, line: own[first]) }
                if out[out.count - 1].end == nil { out[out.count - 1].endCut = flow.cut(last, at: part.upperBound, line: own[last]) }
            }
        }

        for line in lines {
            let text = translation(line).trimmingCharacters(in: .whitespacesAndNewlines)
            if let last = run.last, last.line.page != line.page { close() }
            if text.isEmpty {
                close()
                let own = source(line).trimmingCharacters(in: .whitespacesAndNewlines)
                add(own, [line], starts: [line.id: 0])
            } else {
                run.append((line: line, text: text))
            }
        }
        close()
        return out
    }

    /// Sätze eines Textes. Kurze, die sich eine Briefzeile teilen, stehen zusammen; sehr lange sind geteilt.
    private static func joined(_ flow: Flow) -> [Range<Int>] {
        var parts: [Range<Int>] = []
        for sentence in flow.sentences {
            for piece in flow.pieces(sentence, maxRows: SentenceBlock.maxLines) {
                guard let last = parts.last else { parts.append(piece); continue }
                let both = last.lowerBound..<piece.upperBound
                let isTouching = flow.rows(last).last == flow.rows(piece).first
                if isTouching, both.count <= maxLength, flow.rows(both).count <= maxLines {
                    parts[parts.count - 1] = both
                } else {
                    parts.append(piece)
                }
            }
        }
        return parts
    }

    /// Satzende in der Zeile, hinter dem ein Block beginnt.
    private static func spot(_ line: ReadLine, _ ends: [Int], before place: Int) -> Spot? {
        // Zwischen Satzende und nächstem Satz steht nur Leerraum.
        guard let index = ends.lastIndex(where: { $0 <= place && place - $0 <= 2 }) else { return nil }
        return Spot(line: line, number: index + 1, count: ends.count)
    }

    /// Satzende in der Zeile, mit dem ein Block endet.
    private static func spot(_ line: ReadLine, _ ends: [Int], at place: Int) -> Spot? {
        guard let index = ends.firstIndex(of: place) else { return nil }
        return Spot(line: line, number: index + 1, count: ends.count)
    }
}

extension Words {
    /// Lücken der Lesung lesbar: „[...]“ → „[unlesbar]“.
    static func shown(_ text: String) -> String { text.replacingOccurrences(of: "[...]", with: "[\(T("word.illegible"))]") }

    /// Anzahl der Lücken.
    static func gaps(in text: String) -> Int { text.components(separatedBy: "[...]").count - 1 }
}

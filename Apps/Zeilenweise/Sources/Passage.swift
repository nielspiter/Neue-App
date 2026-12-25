import Foundation

/// Der Satz, an dem es weitergeht: ganz statt abgeschnitten, dazu die Originalzeilen, in denen er steht.
struct Passage: Equatable {
    /// Ganzer Satz (oder mehrere kurze). Geht der Text danach mitten im Satz weiter, endet er mit „…“.
    let text: String
    /// Die gemerkte Zeile.
    let line: ReadLine
    /// Höchstens drei Zeilen derselben Seite; die gemerkte ist immer dabei.
    let window: [ReadLine]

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
        while window.count < min(maxLines, own.count) {
            window = window.upperBound + 1 < own.count ? window.lowerBound...(window.upperBound + 1) : (window.lowerBound - 1)...window.upperBound
        }
        let shown = part ?? flow.lines[window.lowerBound].lowerBound..<flow.lines[window.upperBound].upperBound
        return Passage(text: flow.text(shown), line: own[current], window: Array(own[window]))
    }

    /// Alle Zeilen einer Seite als ein Text, mit der Lage jeder Zeile und jedes Satzes (in Zeichen).
    private struct Flow {
        private(set) var letters: [Character] = []
        private(set) var lines: [Range<Int>] = []
        private(set) var sentences: [Range<Int>] = []

        init(_ texts: [String]) {
            // Überschrift aus einem einzelnen Wort („Conclusum“): Danach beginnt ein neuer Satz.
            var headings = Set<Int>()
            for raw in texts {
                let text = Array(raw.trimmingCharacters(in: .whitespacesAndNewlines))
                if !text.isEmpty, let last = letters.last {
                    if last == "-", letters.dropLast().last?.isLetter == true, text[0].isLowercase {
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

        private static let short: Set<String> = ["prof", "geb", "gest", "verh", "sel", "seel", "bzw", "usw", "etc", "vgl", "hrn", "frl", "mad", "mons", "mlle", "mme", "sig"]

        /// Endet hier ein Satz? Punkte nach Kürzeln („Dr.“, „H.“) und Zahlen („6.“) zählen nicht.
        private func ends(at index: Int) -> Bool {
            guard ".!?;".contains(letters[index]), index + 1 == letters.count || letters[index + 1].isWhitespace else { return false }
            guard letters[index] == "." else { return true }
            let begin = letters[..<index].lastIndex { $0.isWhitespace }.map { $0 + 1 } ?? 0
            let word = String(letters[begin..<index]).trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
            guard word.count > 2, !word.allSatisfy(\.isNumber), !Self.short.contains(word.lowercased()) else { return false }
            return letters[(index + 1)...].first { !$0.isWhitespace }?.isLowercase != true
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

extension Words {
    /// Lücken der Lesung lesbar: „[...]“ → „[unlesbar]“.
    static func shown(_ text: String) -> String { text.replacingOccurrences(of: "[...]", with: "[\(T("word.illegible"))]") }

    /// Anzahl der Lücken.
    static func gaps(in text: String) -> Int { text.components(separatedBy: "[...]").count - 1 }
}

import Foundation

/// Unsicherheit in Textform, an einer einzigen Stelle: Kopie, Teilen, PDF und Listen nutzen dieselben Zeichen. „[?]“ steht hinter
/// jedem Wort, das unsicher gelesen und noch nicht entschieden ist, „[unleserlich]“ an jeder Lücke.
enum DoubtSign {
    static let sign = "[?]"

    /// Setzt das Zeichen hinter jede Stelle (in Zeichen), nie mitten in ein Wort und nie zweimal an dieselbe Stelle.
    static func signed(_ text: String, after places: [Range<Int>]) -> String {
        guard !places.isEmpty else { return text }
        var letters = Array(text)
        let ends = Set(places.filter { $0.upperBound <= letters.count }.map { wordEnd(letters, from: $0.upperBound) })
        for end in ends.sorted(by: >) {
            let rest = String(letters[end...].drop(while: \.isWhitespace).prefix(sign.count))
            // Schreibt die Lesung das Zeichen selbst, genügt es.
            if rest == sign { continue }
            letters.insert(contentsOf: Array(" " + sign), at: end)
        }
        return String(letters)
    }

    /// Steht das Wort nur als Teil einer Verbindung da („Meyer-Schulze“), gehört das Zeichen hinter das Ganze.
    private static func wordEnd(_ letters: [Character], from start: Int) -> Int {
        func isLetter(_ index: Int) -> Bool { letters.indices.contains(index) && (letters[index].isLetter || letters[index].isNumber) }
        var end = start
        while isLetter(end) || (letters.indices.contains(end) && "-‐‑'’".contains(letters[end]) && isLetter(end + 1) && isLetter(end - 1)) { end += 1 }
        return end
    }

    /// Stellen ganzer Wörter in Zeichen.
    static func places(of word: String, in text: String) -> [Range<Int>] {
        Words.ranges(of: word, in: text).map { range in
            let start = text.distance(from: text.startIndex, to: range.lowerBound)
            return start..<(start + text[range].count)
        }
    }

    /// Kommt in diesem Text ein Zeichen vor? Dann gehört die Erklärung dazu.
    static func isUsed(in text: String) -> Bool { text.contains(sign) || text.contains("[\(T("word.illegible"))]") }

    /// Eine Zeile, die die Zeichen erklärt.
    static var legend: String { T("export.signs", sign, "[\(T("word.illegible"))]") }
}

extension PageText {
    /// So heißt ein unsicheres Wort in dieser Ebene; `nil` nur, wenn die Lesung gar kein Wort nennt.
    func name(of word: UncertainWord, in line: ReadLine, _ layer: TextLayer) -> String? {
        let names = layer == .original ? [word.placeInOriginal(of: line), word.text] : [word.textModern, word.placeInModern(of: line), word.placeInOriginal(of: line)]
        return names.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.first { !$0.isEmpty }
    }

    /// Die Auswertung nennt eine Zeile unsicher oder unlesbar, zeigt aber weder ein Wort noch eine Lücke: Dann trägt die ganze Zeile
    /// den Hinweis, bis der Nutzer sie selbst berichtigt.
    func isDoubtful(_ line: ReadLine) -> Bool {
        guard edits.lines[line.id] == nil else { return false }
        let hasGap = Words.gaps(in: original(line)) + Words.gaps(in: modern(line)) > 0
        let hasWord = line.uncertainWords.contains { name(of: $0, in: line, .original) != nil }
        switch line.legibility {
        case .sure: return !hasWord && !openWords(line).isEmpty
        case .unsure: return !hasGap && !hasWord
        case .illegible: return !hasGap
        }
    }

    /// Sicher gelesen: Die Auswertung hatte keinen Zweifel, oder der Nutzer hat ihn geklärt. Nur aus ihren eigenen Angaben, nichts geschätzt.
    func isSure(_ line: ReadLine) -> Bool {
        let old = original(line), new = modern(line)
        guard Words.isReadable(old) || Words.isReadable(new) else { return false }
        return openWords(line).isEmpty && Words.gaps(in: old) + Words.gaps(in: new) == 0 && !isDoubtful(line)
    }

    /// „13 von 14 Zeilen sicher gelesen“
    var sureNote: String {
        let lines = reading.lines, sure = lines.filter(isSure).count
        if lines.count == 1 { return T(sure == 1 ? "reading.sure.one" : "line.unsure") }
        return T("reading.sure", sure, lines.count)
    }

    var doubtfulLines: [ReadLine] { reading.lines.filter(isDoubtful) }

    /// Hinweis unter einer Zeile, die als Ganzes unsicher ist.
    static func doubtNote(_ line: ReadLine) -> String { T(line.legibility == .illegible ? "line.illegible" : "line.unsure") }

    /// Abschrift oder heutige Zeile in Textform, mit allen Zeichen.
    func written(_ line: ReadLine, _ layer: TextLayer) -> String {
        let text = layer == .original ? original(line) : modern(line)
        let marked = marks(line, layer).filter(\.isOpen)
        let lost = openWords(line).filter { word in !marked.contains { $0.word == word } }.compactMap { name(of: $0, in: line, layer) }
        let gaps = layer == .modern ? Words.gaps(in: original(line)) - Words.gaps(in: text) : 0
        return finished(DoubtSign.signed(text, after: marked.map(\.range)), lost: lost, gaps: gaps, line: line)
    }

    /// Übersetzung in Textform. Steht das unsichere Wort auch in ihr (Namen), trägt es dort sein Zeichen, sonst steht es dahinter.
    func writtenTranslation(_ line: ReadLine, language: String) -> String {
        let now = self.line(line, language: language)
        guard !now.translation.isEmpty else { return "" }
        var places: [Range<Int>] = [], lost: [String] = []
        for word in openWords(line) {
            let names = TextLayer.allCases.compactMap { name(of: word, in: line, $0) }
            let hits = names.map { DoubtSign.places(of: $0, in: now.translation) }.first { !$0.isEmpty } ?? []
            places += hits
            if hits.isEmpty, let name = name(of: word, in: line, .modern) { lost.append(name) }
        }
        let text = finished(DoubtSign.signed(now.translation, after: places), lost: lost,
                            gaps: Words.gaps(in: now.modern) - Words.gaps(in: now.translation), line: line)
        return now.translationIsStale ? "\(text) (\(T("translation.stale")))" : text
    }

    private func finished(_ text: String, lost: [String], gaps: Int, line: ReadLine) -> String {
        var parts = text.isEmpty ? [] : [text]
        if gaps > 0 { parts += [String](repeating: "[...]", count: gaps) }
        if !lost.isEmpty { parts.append("(\(Self.unsureNote(lost)))") }
        if isDoubtful(line) { parts.append("(\(Self.doubtNote(line)) \(DoubtSign.sign))") }
        return Words.shown(parts.joined(separator: " "))
    }

    /// „unsicher: Hansen [?], 14 [?]“
    static func unsureNote(_ words: [String]) -> String {
        T("text.unsure", words.map { "\($0) \(DoubtSign.sign)" }.joined(separator: ", "))
    }

    /// Hinweise unter einem Satz: Zeilen, die als Ganzes unsicher sind, und bei einer Übersetzung (`language`) die unsicheren Wörter und
    /// Lücken, die sich in ihr nicht markieren lassen.
    func doubtNotes(for lines: [ReadLine], language: String?) -> [String] {
        var out: [String] = []
        if let language {
            let words = lines.flatMap { line in openWords(line).compactMap { name(of: $0, in: line, .modern) } }
            var seen = Set<String>()
            let own = words.filter { seen.insert($0).inserted }
            if !own.isEmpty { out.append(Self.unsureNote(own)) }
            let isMissing = lines.contains { line in
                let now = self.line(line, language: language)
                return !now.translation.isEmpty && Words.gaps(in: now.modern) > Words.gaps(in: now.translation)
            }
            if isMissing { out.append(Words.shown("[...]")) }
        }
        for line in lines where isDoubtful(line) {
            let note = Self.doubtNote(line)
            if !out.contains(note) { out.append(note) }
        }
        return out
    }

    /// Titel und Zusammenfassung: Namen, Orte und Zahlen, die in ihrer Zeile noch offen sind, tragen das Zeichen auch hier.
    func signed(_ text: String) -> String {
        let words = reading.lines.flatMap { line in
            openWords(line).flatMap { word in TextLayer.allCases.compactMap { name(of: word, in: line, $0) } }
        }
        .filter { $0.first.map { $0.isUppercase || $0.isNumber } ?? false }
        return DoubtSign.signed(text, after: Set(words).flatMap { DoubtSign.places(of: $0, in: text) })
    }

    /// Text einer Vorschau (Start, Mappe) mit denselben Zeichen wie überall. Jedes offene Wort dieser Zeilen, das genau einmal dasteht,
    /// trägt sein Zeichen; die übrigen und unsichere Zeilen nennt der Hinweis darunter.
    func preview(_ text: String, of lines: [ReadLine], language: String?) -> (text: String, note: String) {
        var places: [Range<Int>] = [], rest: [String] = []
        for line in lines {
            for word in openWords(line) {
                let names = (language == nil ? [TextLayer.modern] : [.modern, .original]).compactMap { name(of: word, in: line, $0) }
                let hits = names.map { DoubtSign.places(of: $0, in: text) }.first { !$0.isEmpty } ?? []
                if hits.count == 1 {
                    places += hits
                } else if let name = names.first, !hits.isEmpty || language != nil, !rest.contains(name) {
                    // In der heutigen Schreibweise fehlt das Wort nur, wenn die Vorschau vorher endet.
                    rest.append(name)
                }
            }
        }
        let notes = (rest.isEmpty ? [] : [Self.unsureNote(rest)]) + doubtNotes(for: lines, language: nil)
        return (DoubtSign.signed(text, after: places), notes.joined(separator: ", "))
    }

    // MARK: Namen und Daten

    /// Steckt ein noch offenes Wort dieser Zeilen in Datum, Ort, Person oder Zitat?
    func isOpen(_ event: LifeEvent, in lines: [ReadLine]) -> Bool {
        lines.contains { line in
            openWords(line).contains { word in
                let names = TextLayer.allCases.compactMap { name(of: word, in: line, $0) }
                return names.contains { name in
                    [event.place, event.person, event.quote].contains { Words.contains(name, in: $0) }
                        || Words.tokens(name).contains { DateWords.isPart(Words.bare($0), of: event.date) }
                }
            }
        }
    }

    /// Hat der Nutzer das unsichere Wort dieses Namens schon entschieden? Den Namen selbst zu ändern zählt wie eine Wahl.
    func isDecided(_ name: String) -> Bool {
        if !reading.people.contains(where: { $0.name.trimmingCharacters(in: .whitespaces) == name }) { return true }
        return reading.lines.contains { line in
            decidedWords(line).contains { word in
                guard let pick = edits.chosen[Self.key(line, word)] else { return false }
                return Words.contains(pick, in: name) || Words.contains(word.modern(for: pick, in: line), in: name)
            }
        }
    }
}

extension DateWords {
    /// Gehört das Wort zu Tag, Monat oder Jahr dieses Datums („14ten“ zu 1843-03-14)?
    static func isPart(_ word: String, of date: String) -> Bool {
        let parts = date.split(separator: "-").map(String.init)
        guard let year = parts.first, year.count == 4, Int(year) != nil else { return Words.contains(word, in: date) }
        if word == year || (word.count == 2 && Int(word) != nil && word == year.suffix(2)) { return true }
        if parts.count > 1, let month = Int(parts[1]), self.month(word) == month { return true }
        if parts.count > 2, let day = Int(parts[2]), self.day(word) == day { return true }
        // Ganzes Datum in Ziffern: „14.3.1843“.
        return word.contains(where: { "./-".contains($0) }) && word.contains(year)
    }
}

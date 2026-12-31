import SwiftUI
import UIKit

// Neue Gestaltung von „Lesen“ (`LookVariant.bold`): die Handschrift als Tinte, unter jedem Wort das heutige. Hier steht die Rechnung, die
// Ansicht ist `Views/BoldPassage.swift`. Nur wo Wort und Handschrift sicher zusammengehören, steht das neue Bild, sonst das bisherige.

/// Wörter einer Briefzeile, wie sie unter der Handschrift stehen.
struct WordRow: Equatable {
    struct Word: Equatable {
        var text: String
        var marks: [WordMark] = []
        /// Unsicher gelesen: Auch die Handschrift darüber ist markiert.
        var isOpen = false
    }

    let line: ReadLine
    /// Alle Wörter der Zeile; so viele wie in der Abschrift.
    var words: [Word]
    /// Die Wörter des gezeigten Satzes.
    let shown: Range<Int>
}

/// Eine Spalte: Handschrift und darunter dieselben Wörter heute.
struct WordColumn {
    let text: String
    let marks: [WordMark]
    let isOpen: Bool
    let piece: InkPiece
}

struct InkRow: Identifiable {
    let line: ReadLine
    let columns: [WordColumn]
    var id: String { line.id }
}

enum WordPairs {
    // MARK: Text

    /// Die Zeilen des Satzes Wort für Wort in heutiger Schreibweise. `nil`, wenn sich die Wörter nicht einzeln gegenüberstellen lassen
    /// (andere Wortzahl, Satzende in der Zeile nicht eindeutig): Dann gilt der bisherige Aufbau.
    static func rows(of passage: Passage, in page: PageText) -> [WordRow]? {
        var out: [WordRow] = []
        for line in passage.window {
            guard let row = wordRow(line, of: passage, in: page) else { return nil }
            out.append(row)
        }
        return finished(out, like: passage.text)
    }

    private static func wordRow(_ line: ReadLine, of passage: Passage, in page: PageText) -> WordRow? {
        guard let places = Self.places(of: line, in: page) else { return nil }
        let count = places.count
        let lines = page.reading.lines
        var from = 0, to = count
        if let spot = passage.start, spot.line.id == line.id {
            guard let place = cut(spot, places, lines) else { return nil }
            from = place
        }
        if let spot = passage.end, spot.line.id == line.id {
            guard let place = cut(spot, places, lines) else { return nil }
            to = place
        }
        guard from < to else { return nil }
        return WordRow(line: line, words: Self.words(places, of: line, in: page), shown: from..<to)
    }

    /// Eine ganze Briefzeile Wort für Wort (Lesung). `nil`: Die Wörter lassen sich nicht einzeln gegenüberstellen, oder die Zeile ist als
    /// Ganzes unsicher oder von Hand geändert. Dann steht sie im bisherigen Aufbau mit ihrem Hinweis da.
    static func whole(_ line: ReadLine, in page: PageText) -> WordRow? {
        guard page.edits.lines[line.id] == nil, !page.isDoubtful(line), let places = Self.places(of: line, in: page) else { return nil }
        return WordRow(line: line, words: Self.words(places, of: line, in: page), shown: 0..<places.count)
    }

    /// Die heutigen Wörter, so viele wie in der Handschrift. Sie ist nach der ersten Lesung geteilt, auch wenn der Nutzer etwas berichtigt hat.
    private static func places(of line: ReadLine, in page: PageText) -> [(text: String, range: Range<Int>)]? {
        let original = page.original(line)
        guard let places = aligned(page.modern(line), with: original), !places.isEmpty else { return nil }
        return Words.tokens(line.original).count == places.count ? places : nil
    }

    /// Wörter der heutigen Zeile, eines je Wort der Abschrift. Schreibt man heute nur getrennt, was früher ein Wort war („soviel“, „so viel“),
    /// gilt es als eines. Jede andere Abweichung der Wortzahl: `nil`.
    static func aligned(_ modern: String, with original: String) -> [(text: String, range: Range<Int>)]? {
        let new = tokens(modern), old = Words.tokens(original)
        if new.count == old.count { return new }
        guard new.count > old.count, !old.isEmpty else { return nil }
        let signs = Array(modern)
        var out: [(text: String, range: Range<Int>)] = []
        var next = 0
        for (index, word) in old.enumerated() {
            // So viele heutige Wörter sind für dieses eine höchstens übrig.
            let most = new.count - next - (old.count - index - 1)
            guard most >= 1 else { return nil }
            let wanted = letters(word)
            var taken = 1
            if most > 1, !wanted.isEmpty {
                for count in 2...most where letters(new[next..<(next + count)].map(\.text).joined()) == wanted { taken = count }
            }
            let range = new[next].range.lowerBound..<new[next + taken - 1].range.upperBound
            out.append((text: String(signs[range]), range: range))
            next += taken
        }
        return next == new.count ? out : nil
    }

    private static func letters(_ text: String) -> String { text.lowercased().filter { $0.isLetter || $0.isNumber } }

    private static func words(_ places: [(text: String, range: Range<Int>)], of line: ReadLine, in page: PageText) -> [WordRow.Word] {
        let marks = page.marks(line, .modern)
        let old = openSlots(page.marks(line, .original), in: page.original(line))
        return places.enumerated().map { index, place in
            word(place.text, at: place.range, marks: marks, isOpen: old.contains(index))
        }
    }

    /// Anzahl der Wörter bis zu diesem Satzende. Es muss auch in der heutigen Zeile hinter demselben Wort stehen.
    private static func cut(_ spot: Passage.Spot, _ places: [(text: String, range: Range<Int>)], _ lines: [ReadLine]) -> Int? {
        guard let count = Passage.words(before: spot, in: lines), count > 0, count < places.count else { return nil }
        guard let last = places[count - 1].text.last, ".!?;".contains(last) else { return nil }
        return count
    }

    /// Wörter wie `Words.tokens`, mit ihrer Lage in Zeichen.
    static func tokens(_ text: String) -> [(text: String, range: Range<Int>)] {
        var out: [(text: String, range: Range<Int>)] = []
        var word = "", start = 0, index = 0
        for letter in text {
            if letter.isWhitespace {
                if !word.isEmpty { out.append((word, start..<index)) }
                word = ""
            } else {
                if word.isEmpty { start = index }
                word.append(letter)
            }
            index += 1
        }
        if !word.isEmpty { out.append((word, start..<index)) }
        return out
    }

    private static func openSlots(_ marks: [WordMark], in text: String) -> Set<Int> {
        let places = tokens(text)
        var out = Set<Int>()
        for mark in marks where mark.isOpen {
            for index in places.indices where places[index].range.overlaps(mark.range) { out.insert(index) }
        }
        return out
    }

    /// Ein Wort mit seinen Markierungen; unsichere tragen wie überall „[?]“.
    private static func word(_ text: String, at range: Range<Int>, marks: [WordMark], isOpen: Bool) -> WordRow.Word {
        var own: [WordMark] = [], signs: [Range<Int>] = []
        for mark in marks where mark.range.overlaps(range) {
            let hit = mark.range.clamped(to: range)
            let local = (hit.lowerBound - range.lowerBound)..<(hit.upperBound - range.lowerBound)
            own.append(WordMark(word: mark.word, range: local, isOpen: mark.isOpen))
            if mark.isOpen, mark.range.upperBound <= range.upperBound { signs.append(local) }
        }
        let isMarked = isOpen || own.contains(where: \.isOpen)
        return WordRow.Word(text: DoubtSign.signed(text, after: signs), marks: own, isOpen: isMarked)
    }

    /// Beginnt oder endet der Text mitten im Satz, stehen dort dieselben drei Punkte wie im bisherigen Aufbau.
    private static func finished(_ rows: [WordRow], like text: String) -> [WordRow]? {
        guard !rows.isEmpty else { return nil }
        var out = rows
        if text.hasPrefix("…") {
            let first = out[0].shown.lowerBound
            var word = out[0].words[first]
            word.text = "…\u{00A0}" + word.text
            word.marks = word.marks.map { moved($0, by: 2) }
            out[0].words[first] = word
        }
        if text.hasSuffix("…") {
            let row = out.count - 1, last = out[row].shown.upperBound - 1
            var word = out[row].words[last]
            if !word.text.hasSuffix("…") {
                while let end = word.text.last, ";,:-–".contains(end) { word.text.removeLast() }
                word.text += "\u{00A0}…"
                out[row].words[last] = word
            }
        }
        return out
    }

    private static func moved(_ mark: WordMark, by count: Int) -> WordMark {
        WordMark(word: mark.word, range: (mark.range.lowerBound + count)..<(mark.range.upperBound + count), isOpen: mark.isOpen)
    }

    /// Mehrere Wörter einer Spalte hintereinander.
    static func joined(_ words: [WordRow.Word]) -> (text: String, marks: [WordMark], isOpen: Bool) {
        var text = "", marks: [WordMark] = [], isOpen = false
        for word in words {
            if !text.isEmpty { text += " " }
            let start = text.count
            marks += word.marks.map { moved($0, by: start) }
            text += word.text
            if word.isOpen { isOpen = true }
        }
        return (text, marks, isOpen)
    }

    // MARK: Handschrift

    /// Lücken unter diesem Teil der Zeilenhöhe trennen keine Wörter sicher: Sie bleiben zusammen in einer Spalte („Aber wie gesagt,“).
    static let leastGap: CGFloat = 0.12

    /// Spalten einer Zeile. An den Grenzen des gezeigten Satzes wird immer getrennt.
    static func groups(_ words: [InkWord], height: CGFloat, shown: Range<Int>) -> [Range<Int>] {
        var out: [Range<Int>] = []
        for index in words.indices {
            let isCut = index == shown.lowerBound || index == shown.upperBound
            if index > 0, !isCut, let last = out.last, words[index].start - words[index - 1].end < leastGap * height {
                out[out.count - 1] = last.lowerBound..<(index + 1)
            } else {
                out.append(index..<(index + 1))
            }
        }
        return out
    }

    /// Passt jede Spalte zur Länge ihrer Wörter? Gemessen an den 32 Zeilen der Beispiele: Richtig geteilte Zeilen weichen im Mittel um höchstens
    /// 0,24 ab, eine einzelne Spalte um 0,64; falsch geteilte um mindestens 0,36 und 1,5. Im Zweifel gilt der bisherige Aufbau.
    static func isSure(_ words: [InkWord], groups: [Range<Int>], weights: [Double]) -> Bool {
        guard words.count == weights.count, !groups.isEmpty, groups.allSatisfy({ $0.upperBound <= words.count }) else { return false }
        let widths: [Double] = groups.map { Double(words[$0.upperBound - 1].end - words[$0.lowerBound].start) }
        let expected: [Double] = groups.map { weights[$0].reduce(0, +) }
        let total: Double = expected.reduce(0, +)
        guard total > 0, widths.allSatisfy({ $0 > 0 }) else { return false }
        let unit: Double = widths.reduce(0, +) / total
        var sum = 0.0, most = 0.0
        for (width, weight) in zip(widths, expected) {
            let away: Double = abs(log(width / (weight * unit)))
            sum += away
            most = max(most, away)
        }
        return sum / Double(groups.count) <= 0.28 && most <= 0.65
    }

    // MARK: Maße

    /// Vergrößerung der Handschrift gegenüber der ganzen Zeile auf dem Bildschirm: so, dass sie etwa so breit läuft wie der Text darunter. Dann
    /// bleiben die Abstände ruhig. Die breiteste Spalte passt immer ganz hin.
    static func zoom(ink: [CGFloat], text: [CGFloat], limit: CGFloat) -> CGFloat {
        let wide: CGFloat = ink.reduce(0, +), most: CGFloat = ink.max() ?? 0
        guard wide > 0, most > 0 else { return 1 }
        let even: CGFloat = text.reduce(0, +) / wide
        return min(max(even, 0.95), 1.9, limit / most)
    }

    /// Ist ein Wort viel breiter geschrieben als gedruckt, wird es ein wenig kleiner, damit darunter keine große Lücke entsteht.
    static func squeeze(ink: CGFloat, text: CGFloat) -> CGFloat {
        guard ink > 0 else { return 1 }
        return min(1, max(0.72, (text * 1.25 + 8) / ink))
    }

    /// Platz einer Spalte in ihrer Reihe: linker Rand der Handschrift und des heutigen Worts.
    struct Slot: Equatable {
        let index: Int
        let ink: CGFloat
        let text: CGFloat
    }

    /// Kleinster Abstand zweier heutiger Wörter und zweier Schriftzüge. Schreibt die Hand breiter als der Druck, zählt nur der engere Abstand
    /// der Tinte: So stehen die Wörter darunter gleichmäßig.
    static let textGap: CGFloat = 12
    static let inkGap: CGFloat = 6

    /// Verteilt die Spalten einer Briefzeile auf Reihen; keine reicht über `limit` hinaus, solange sie selbst hineinpasst.
    /// - Parameter stops: Spalten, vor denen ein Satz endet. Braucht die Zeile zwei Reihen, wird dort umbrochen, wenn beide Teile passen.
    static func lines(ink: [CGFloat], text: [CGFloat], limit: CGFloat, stops: [Int] = []) -> [[Slot]] {
        let count: Int = min(ink.count, text.count)
        let found = filled(0..<count, ink, text, limit)
        guard found.count == 2 else { return found }
        for stop in stops where stop > 0 && stop < count {
            let first = filled(0..<stop, ink, text, limit), second = filled(stop..<count, ink, text, limit)
            if first.count == 1, second.count == 1 { return first + second }
        }
        return found
    }

    private static func filled(_ range: Range<Int>, _ ink: [CGFloat], _ text: [CGFloat], _ limit: CGFloat) -> [[Slot]] {
        var out: [[Slot]] = []
        var inkEnd: CGFloat = 0, textEnd: CGFloat = 0
        for index in range {
            // Das schmalere von beiden steht mittig zum breiteren; am Zeilenanfang beginnen beide am Rand.
            let shift: CGFloat = (ink[index] - text[index]) / 2
            let start: CGFloat = max(inkEnd + inkGap, textEnd + textGap - shift, -shift)
            let end: CGFloat = max(start + ink[index], start + shift + text[index])
            if !out.isEmpty, end <= limit + 0.5 {
                out[out.count - 1].append(Slot(index: index, ink: start, text: start + shift))
                inkEnd = start + ink[index]
                textEnd = start + shift + text[index]
            } else {
                out.append([Slot(index: index, ink: 0, text: 0)])
                inkEnd = ink[index]
                textEnd = text[index]
            }
        }
        return out
    }

    /// Schriftgröße (Platz in `texts`) und Vergrößerung der Handschrift, mit denen möglichst wenige Briefzeilen in eine zweite Reihe laufen.
    /// Lieber wird die Handschrift etwas kleiner als der Text; beides nur, wenn es wirklich eine Reihe spart.
    static func fit(ink: [[CGFloat]], texts: [[[CGFloat]]], limit: CGFloat) -> (size: Int, zoom: CGFloat) {
        let flat: [CGFloat] = ink.flatMap { $0 }
        var best: (size: Int, zoom: CGFloat) = (0, 1)
        var least = Int.max
        for (size, text) in texts.enumerated() {
            let start: CGFloat = zoom(ink: flat, text: text.flatMap { $0 }, limit: limit)
            let low: CGFloat = min(start, 0.85)
            var scale: CGFloat = start
            while scale >= low {
                var count = 0
                for (row, widths) in zip(ink, text) {
                    let drawn: [CGFloat] = zip(row, widths).map { $0 * scale * squeeze(ink: $0 * scale, text: $1) }
                    count += lines(ink: drawn, text: widths.map { min($0, limit) }, limit: limit).count
                }
                if count < least {
                    least = count
                    best = (size, scale)
                }
                scale -= 0.05
            }
        }
        return best
    }
}

/// Stellt die Handschrift zu den Zeilen eines Satzes bereit und merkt sie sich.
@MainActor
enum InkWordStore {
    struct Entry {
        let pieces: [InkPiece]?
        let groups: [Range<Int>]
        /// Unterkante der Briefzeile in Bildpunkten der Stücke: An ihr stehen auch Wörter zweier Zeilen auf einer Linie.
        var base: CGFloat = 0
    }

    private static var known: [String: Entry] = [:]

    static func clear() { known = [:] }

    /// `nil`, sobald sich in einer Zeile die Tinte nicht sauber abhebt oder ihre Wörter nicht sicher zu finden sind.
    static func load(_ rows: [WordRow], of source: PageSource) async -> [InkRow]? {
        var out: [InkRow] = []
        for row in rows {
            let entry = await stored(row, source)
            guard let pieces = entry.pieces, pieces.count == entry.groups.count else { return nil }
            var columns: [WordColumn] = []
            for (group, piece) in zip(entry.groups, pieces) {
                let words = WordPairs.joined(Array(row.words[group]))
                columns.append(WordColumn(text: words.text, marks: words.marks, isOpen: words.isOpen, piece: piece))
            }
            out.append(InkRow(line: row.line, columns: columns))
        }
        return out
    }

    /// Alle Wörter einer Briefzeile für die Lesung; `nil`, wenn sie nicht sicher zu finden sind. Die Lesung behält sie selbst.
    static func whole(_ row: WordRow, of source: PageSource) async -> Entry? {
        let entry = await make(row, source)
        guard let pieces = entry.pieces, !pieces.isEmpty, pieces.count == entry.groups.count else { return nil }
        return entry
    }

    private static func stored(_ row: WordRow, _ source: PageSource) async -> Entry {
        let key = "\(CutStore.key(source, [row.line]))|\(row.line.id)|\(row.shown.lowerBound)-\(row.shown.upperBound)"
        if let found = known[key] { return found }
        let made = await make(row, source)
        guard !Task.isCancelled else { return made }
        if known.count > 16 { known = [:] }
        known[key] = made
        return made
    }

    private static func make(_ row: WordRow, _ source: PageSource) async -> Entry {
        let none = Entry(pieces: nil, groups: [])
        let words: [InkWord], width: CGFloat, all: [Range<Int>]
        if let known = Samples.words(of: row.line, in: source.sampleID), known.count == row.words.count {
            words = known
            width = 1
            all = known.indices.map { $0..<($0 + 1) }
        } else {
            guard let ink = await CutStore.ink(source, row.line), ink.width > 0, ink.words.count == row.words.count else { return none }
            words = ink.words
            width = ink.width
            all = WordPairs.groups(words, height: ink.height, shown: row.shown)
            let weights: [Double] = Words.tokens(row.line.original).map(WordLayout.weight)
            guard WordPairs.isSure(words, groups: all, weights: weights) else { return none }
        }
        guard let first = all.firstIndex(where: { $0.lowerBound == row.shown.lowerBound }),
              let last = all.lastIndex(where: { $0.upperBound == row.shown.upperBound }), first <= last else { return none }
        guard let cut = await CutStore.cut(source, [row.line]) else { return none }
        let places: [ClosedRange<Double>] = all.map { group in
            let from = Double(words[group.lowerBound].start / width)
            let to = Double(words[group.upperBound - 1].end / width)
            return from...max(from, to)
        }
        let shown = first..<(last + 1)
        let work = Task.detached(priority: .userInitiated) { InkMask.pieces(from: cut, places: places, shown: shown) }
        let pieces = await work.value
        let lower: Double = source.page.position(row.line).bottom
        let share: Double = cut.bottom > cut.top ? (lower - cut.top) / (cut.bottom - cut.top) : 1
        let high: CGFloat = (pieces?.first?.full ?? 0) / max(0.3, cut.aspect)
        return Entry(pieces: pieces, groups: Array(all[shown]), base: CGFloat(share) * high)
    }
}

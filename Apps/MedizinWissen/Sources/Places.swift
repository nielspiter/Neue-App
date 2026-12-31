import CoreGraphics
import Foundation
import SwiftData
import PhotoCore

/// Stelle einer Antwort auf dem Foto: die Zeile(n) und darin die Wörter, die der Streifen verdeckt. Alles in Anteilen des Fotos.
struct Place: Equatable, Sendable {
    var line: CGRect
    var answer: [CGRect]

    init(line: CGRect, answer: [CGRect]) {
        self.line = line
        self.answer = answer
    }

    /// Vier Zahlen je Rechteck, zuerst die Zeile.
    var numbers: [Double] {
        ([line] + answer).flatMap { [Double($0.minX), Double($0.minY), Double($0.width), Double($0.height)] }
    }

    init?(numbers: [Double]) {
        guard numbers.count >= 8, numbers.count % 4 == 0 else { return nil }
        let boxes = stride(from: 0, to: numbers.count, by: 4).map {
            CGRect(x: numbers[$0], y: numbers[$0 + 1], width: numbers[$0 + 2], height: numbers[$0 + 3])
        }
        self.init(line: boxes[0], answer: Array(boxes.dropFirst()))
    }

    /// Abschnitt der Seite, in dem alle diese Stellen liegen.
    static func section(_ places: [Place]) -> Place? {
        let sorted = places.sorted { $0.line.minY < $1.line.minY }
        guard let first = sorted.first else { return nil }
        return Place(line: sorted.dropFirst().reduce(first.line) { $0.union($1.line) }, answer: sorted.flatMap(\.answer))
    }

    func merged(with other: Place) -> Place {
        var boxes = answer
        for box in other.answer {
            if let i = boxes.firstIndex(where: { $0.intersects(box) && Self.sameRow($0, box) }) { boxes[i] = boxes[i].union(box) } else { boxes.append(box) }
        }
        return Place(line: line.union(other.line), answer: boxes)
    }

    /// Nachbarzeilen können sich im Foto leicht überschneiden; sie bleiben trotzdem zwei Streifen.
    private static func sameRow(_ a: CGRect, _ b: CGRect) -> Bool {
        min(a.maxY, b.maxY) - max(a.minY, b.minY) > min(a.height, b.height) * 0.5
    }

    /// Liegt einer dieser Streifen in der zitierten Zeile? Dann verriete ihr Wortlaut eine andere Antwort.
    func sharesLine(with marks: [PageMark]) -> Bool {
        let row = line.insetBy(dx: 0, dy: line.height * 0.25)
        return marks.flatMap(\.rects).contains { $0.intersects(row) }
    }

    /// Teile von `rect`, die in derselben Zeile links und rechts neben `answer` liegen. Schmale Ränder zählen nicht.
    static func outside(_ rect: CGRect, of answer: [CGRect]) -> [CGRect] {
        var parts = [rect]
        for box in answer where sameRow(rect, box) && rect.intersects(box) {
            parts = parts.flatMap { part -> [CGRect] in
                guard part.minX < box.maxX, part.maxX > box.minX else { return [part] }
                return [CGRect(x: part.minX, y: part.minY, width: box.minX - part.minX, height: part.height),
                        CGRect(x: box.maxX, y: part.minY, width: part.maxX - box.maxX, height: part.height)]
            }
        }
        return parts.filter { $0.width > 0.02 }
    }

    /// Fasst Stellen zusammen, die dieselben Wörter verdecken; `members` sind die Plätze in der übergebenen Liste.
    static func groups(_ places: [Place?]) -> [(place: Place, members: [Int])] {
        var groups: [(place: Place, members: [Int])] = []
        for (index, place) in places.enumerated() {
            guard let place else { continue }
            if let i = groups.firstIndex(where: { $0.place.overlaps(place) }) {
                groups[i].place = groups[i].place.merged(with: place)
                groups[i].members.append(index)
            } else {
                groups.append((place: place, members: [index]))
            }
        }
        return groups.sorted { $0.place.line.minY < $1.place.line.minY }
    }

    /// Verdecken beide im Wesentlichen dieselben Wörter?
    func overlaps(_ other: Place) -> Bool {
        answer.contains { mine in
            other.answer.contains { theirs in
                let shared = mine.intersection(theirs)
                guard !shared.isNull else { return false }
                let smaller = min(mine.width * mine.height, theirs.width * theirs.height)
                return smaller > 0 && shared.width * shared.height > smaller * 0.4
            }
        }
    }
}

extension SourceFinder {
    /// Wörter der Antwort in der zitierten Zeile. Steht keines davon dort, wird die ganze Zeile verdeckt; ist die Zeile selbst nicht zu
    /// finden, gibt es keine Stelle. Geraten wird nicht.
    static func place(quote: String, asked: String, answers: [String], in lines: [Line]) -> Place? {
        let found = matchingLines(quote, in: lines)
        guard let first = found.first else { return nil }
        let whole = found.dropFirst().reduce(first.box) { $0.union($1.box) }
        let tokens = found.enumerated().flatMap { index, line in line.words.map { (line: index, word: $0) } }
        let known = keys(asked)
        for answer in answers.flatMap({ [firstSentence($0), $0] }) {
            let wanted = keys(answer).filter { key in !known.contains { matches($0, key) } }
            guard !wanted.isEmpty else { continue }
            let hits = tokens.indices.filter { i in keys(tokens[i].word.text).contains { key in wanted.contains { matches($0, key) } } }
            guard var from = hits.first, var to = hits.last else { continue }
            while to + 1 < tokens.count, tokens[to + 1].line == tokens[to].line, isUnit(tokens[to + 1].word.text) { to += 1 }
            if isList(answer) { (from, to) = wholeList(from, to, in: tokens) }
            // Derselbe Wert in einer zweiten Einheit dahinter, „126 mg/dl (7,0 mmol/l)“, verriete die Antwort.
            if tokens[from...to].contains(where: { $0.word.text.contains(where: \.isNumber) }), let end = bracketedValue(after: to, in: tokens) { to = end }
            let boxes = found.indices.compactMap { index -> CGRect? in
                let parts = tokens[from...to].filter { $0.line == index }.map { withoutColon($0.word) }
                return strip(over: parts)
            }
            return Place(line: whole, answer: boxes)
        }
        return Place(line: whole, answer: found.map { row in
            strip(over: row.words.map(\.box)).map { CGRect(x: row.box.minX, y: $0.minY, width: row.box.width, height: $0.height) } ?? row.box
        })
    }

    private static let joiners: Set<String> = ["und", "oder", "sowie", "bzw.", "and", "or", "et", "ou", "y", "o", "e", "i", "oraz", "lub", "en", "&", "+", "/"]

    /// Nennt die Antwort mehrere Glieder („Fieber, Husten und Dyspnoe“)?
    static func isList(_ answer: String) -> Bool {
        let words = answer.split(whereSeparator: \.isWhitespace)
        return words.dropLast().contains { $0.hasSuffix(",") || $0.hasSuffix(";") } || words.dropFirst().dropLast().contains { joiners.contains($0.lowercased()) }
    }

    /// Die ganze Aufzählung rund um die gefundenen Wörter: Nennt die KI ein Glied mit einem anderen Wort als das Skript, bliebe es sonst lesbar.
    private static func wholeList(_ from: Int, _ to: Int, in tokens: [(line: Int, word: Word)]) -> (Int, Int) {
        func text(_ i: Int) -> String { tokens[i].word.text }
        func endsItem(_ i: Int) -> Bool { text(i).hasSuffix(",") || text(i).hasSuffix(";") }
        func isJoiner(_ i: Int) -> Bool { joiners.contains(text(i).lowercased()) }
        func isBreak(_ i: Int) -> Bool { [":", ".", ")", ","].contains { text(i).hasSuffix($0) } || endsItem(i) }
        var last = to
        while last + 1 < tokens.count, endsItem(last) || isJoiner(last + 1) {
            last += 1
            if isJoiner(last), last + 1 < tokens.count { last += 1 }
            while last + 1 < tokens.count, tokens[last + 1].line == tokens[last].line, !isBreak(last), !isJoiner(last + 1), !text(last + 1).hasPrefix("(") { last += 1 }
        }
        var first = from
        while first > 0, endsItem(first - 1) || (isJoiner(first - 1) && first > 1) {
            var start = isJoiner(first - 1) ? first - 2 : first - 1
            let nearest = start
            while start > 0, tokens[start - 1].line == tokens[nearest].line, !isBreak(start - 1), !isJoiner(start - 1) { start -= 1 }
            // Beginnt die Zeile nicht mit der Aufzählung („Zeichen sind Fieber, …“), bleibt ihr Anfang lesbar.
            let isClear = start > 0 && tokens[start - 1].line == tokens[nearest].line
            first = isClear ? start : nearest
        }
        return (first, last)
    }

    /// Ein Streifen über Wörter einer Zeile. Liegt sie im Foto einen Hauch schräg, bleibt er so hoch wie ein Wort: Aus dieser Höhe rechnet
    /// der Ausschnitt den Abstand der Zeilen.
    private static func strip(over words: [CGRect]) -> CGRect? {
        guard let first = words.first else { return nil }
        let all = words.dropFirst().reduce(first) { $0.union($1) }
        let height = words.map(\.height).reduce(0, +) / CGFloat(words.count)
        guard all.height < height * 1.2 else { return all }
        return CGRect(x: all.minX, y: all.midY - height / 2, width: all.width, height: height)
    }

    /// Wörter auf der Seite, die den Wortlaut der richtigen Antwort verraten, je Zeile zu Streifen zusammengefasst. Was schon in der Frage oder in
    /// einer falschen Antwort steht (`known`), verrät nichts und bleibt lesbar; `covered` ist die Stelle selbst.
    static func traces(of answer: String, known: String, in lines: [Line], besides covered: [CGRect]) -> [CGRect] {
        let open = keys(known)
        let wanted = keys(answer).subtracting(open)
        guard !wanted.isEmpty else { return [] }
        func gives(_ word: Word) -> Bool { keys(word.text).contains { key in !open.contains(key) && wanted.contains { isSameWord($0, key) } } }
        var strips: [CGRect] = []
        for line in lines {
            var run: [CGRect] = []
            for word in line.words {
                if gives(word) {
                    run.append(withoutColon(word))
                } else {
                    if let found = strip(over: run) { strips.append(found) }
                    run = []
                }
            }
            if let found = strip(over: run) { strips.append(found) }
        }
        return strips.flatMap { Place.outside($0, of: covered) }
    }

    /// Dasselbe Wort bis auf die Endung („zerstört“ und „Zerstörung“), aber nicht „Insulinmangel“ und „Insulinresistenz“.
    static func isSameWord(_ a: String, _ b: String) -> Bool {
        if a == b { return true }
        let shared = a.commonPrefix(with: b).count
        return shared >= 6 && min(a.count, b.count) - shared <= 3
    }

    /// Letztes Wort einer Klammer mit einer Zahl, die gleich hinter `index` in derselben Zeile steht.
    private static func bracketedValue(after index: Int, in tokens: [(line: Int, word: Word)]) -> Int? {
        let start = index + 1
        guard start < tokens.count, tokens[start].line == tokens[index].line, tokens[start].word.text.hasPrefix("(") else { return nil }
        let row = tokens[start...].prefix { $0.line == tokens[index].line }
        guard let end = row.firstIndex(where: { $0.word.text.contains(")") }) else { return nil }
        return tokens[start...end].contains { $0.word.text.contains(where: \.isNumber) } ? end : nil
    }

    /// Doppelpunkt, Strichpunkt oder Komma am Wortende gehören zum Satz und bleiben neben dem Streifen stehen.
    private static func withoutColon(_ word: Word) -> CGRect {
        guard let last = word.text.last, ":;,".contains(last), word.text.count > 1 else { return word.box }
        func breadth(_ letter: Character) -> CGFloat {
            if ":;,.()'|".contains(letter) { return 0.28 }
            return letter == "%" ? 0.83 : 0.5
        }
        let all = word.text.reduce(CGFloat(0)) { $0 + breadth($1) }
        return CGRect(x: word.box.minX, y: word.box.minY, width: word.box.width * (1 - breadth(last) / all), height: word.box.height)
    }

    /// Bedeutungstragende Wörter: mindestens vier Buchstaben, Zahlen oder Abkürzungen in Großbuchstaben; ohne Füllwörter.
    static func keys(_ text: String) -> Set<String> {
        var result: Set<String> = []
        for part in text.components(separatedBy: CharacterSet.alphanumerics.inverted) where !part.isEmpty {
            let key = part.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en"))
            let isShort = part.count < 4
            let isAbbreviation = part.count >= 2 && part == part.uppercased() && part != part.lowercased()
            let hasDigit = part.contains(where: \.isNumber)
            if hasDigit || isAbbreviation || (!isShort && !fillers.contains(key)) { result.insert(key) }
        }
        return result
    }

    /// Gleich, oder bei langen Wörtern gleicher Anfang („zerstört“ und „Zerstörung“).
    static func matches(_ a: String, _ b: String) -> Bool {
        a == b || (a.count >= 6 && b.count >= 6 && a.prefix(6) == b.prefix(6))
    }

    /// Einheit oder reines Zeichen hinter einer Zahl gehört mit unter den Streifen.
    private static func isUnit(_ text: String) -> Bool {
        let bare = text.lowercased().trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        return bare.isEmpty || units.contains(bare)
    }

    private static let units: Set<String> = ["mg/dl", "mmol/l", "mmol/mol", "ml/min", "g/dl", "g/l", "mg/l", "mg", "g", "kg", "ml", "l", "mmhg", "h", "min", "cm", "mm"]

    private static let fillers: Set<String> = [
        "eine", "einer", "einem", "einen", "durch", "nach", "beim", "oder", "wird", "werden", "sind", "nicht", "auch", "etwa", "ohne",
        "with", "from", "that", "this", "into", "about", "over", "when", "what", "which", "does",
        "dans", "avec", "pour", "sans", "chez", "leur", "sont", "para", "entre", "desde", "como", "sono", "della", "delle", "degli",
        "nella", "com", "pela", "pelo", "voor", "door", "naar", "deze", "wordt", "jest", "przez", "oraz"
    ]

    /// Erster Satz; sehr kurze Anfänge wie „z. B.“ gelten nicht als Satz.
    static func firstSentence(_ text: String) -> String {
        var start = text.startIndex
        while let end = text.range(of: ". ", range: start..<text.endIndex) {
            if text.distance(from: text.startIndex, to: end.lowerBound) >= 8 { return String(text[..<end.lowerBound]) }
            start = end.upperBound
        }
        return text
    }
}

extension StudyAnalysis.CardDraft {
    /// Stelle suchen und den Beleg mit dem Foto vergleichen. Ein Foto, das es nicht gibt, belegt nichts.
    mutating func locate(in pages: [[SourceFinder.Line]]) {
        guard fromMaterial else { return }
        let lines = pages.indices.contains(sourcePhoto - 1) ? pages[sourcePhoto - 1] : []
        place = located(in: lines)
        isUnproven = place == nil || !Evidence.agrees(quote: &sourceQuote, answers: [back], in: lines)
    }

    func located(in lines: [SourceFinder.Line]) -> Place? {
        SourceFinder.place(quote: sourceQuote, asked: front, answers: [back], in: lines)
    }
}

extension StudyAnalysis.QuestionDraft {
    mutating func locate(in pages: [[SourceFinder.Line]]) {
        guard fromMaterial else { return }
        let lines = pages.indices.contains(sourcePhoto - 1) ? pages[sourcePhoto - 1] : []
        place = located(in: lines)
        var quote = sourceQuote ?? ""
        let right = options.indices.contains(correctIndex) ? options[correctIndex] : ""
        isUnproven = place == nil || !Evidence.agrees(quote: &quote, answers: [right], explanation: explanation, asked: vignette + " " + question, in: lines)
        sourceQuote = quote
    }

    func located(in lines: [SourceFinder.Line]) -> Place? {
        let right = options.indices.contains(correctIndex) ? options[correctIndex] : ""
        return SourceFinder.place(quote: sourceQuote ?? "", asked: vignette + " " + question, answers: [right, explanation], in: lines)
    }
}

extension StudyAnalysis {
    /// Vorschläge ohne Stelle im Skript (Kennungen wie auf der Ergebnisseite): Sie werden nach der Suche abgewählt und lassen sich
    /// zurückholen. Wurde gar keine Stelle gefunden (zum Beispiel Handschrift), bleibt alles gewählt, sonst bliebe nichts übrig.
    func idsWithoutPlace() -> Set<String> {
        let cardsFound = cards.contains { $0.place != nil }
        let questionsFound = questions.contains { $0.isValid && $0.place != nil }
        guard cardsFound || questionsFound else { return [] }
        var ids: Set<String> = []
        for i in cards.indices where cards[i].place == nil { ids.insert("c\(i)") }
        for i in questions.indices where questions[i].isValid && questions[i].place == nil { ids.insert("q\(i)") }
        return ids
    }

    /// Stellen auf den Fotos suchen; `pages` sind die erkannten Zeilen je Foto.
    func located(in pages: [[SourceFinder.Line]]) -> StudyAnalysis {
        var copy = self
        for i in copy.cards.indices where copy.cards[i].place == nil { copy.cards[i].locate(in: pages) }
        for i in copy.questions.indices where copy.questions[i].place == nil { copy.questions[i].locate(in: pages) }
        return copy
    }
}

/// Eine Stelle auf einer Seite; mehrere Karten können dieselbe abfragen (Karteikarte und Fallfrage).
struct Spot: Identifiable {
    let id: String
    var place: Place
    var cards: [StudyCard]

    /// Stellen je Seite, von oben nach unten.
    static func group(_ cards: [StudyCard]) -> [Spot] {
        var spots: [Spot] = []
        for card in cards {
            guard let place = card.place else { continue }
            if let i = spots.firstIndex(where: { $0.cards[0].sourcePhoto == card.sourcePhoto && $0.cards[0].deck?.id == card.deck?.id && $0.place.overlaps(place) }) {
                spots[i].cards.append(card)
                spots[i].place = spots[i].place.merged(with: place)
            } else {
                spots.append(Spot(id: card.id.uuidString, place: place, cards: [card]))
            }
        }
        return spots.sorted { $0.place.line.minY < $1.place.line.minY }
    }

    /// Wie viele Stellen diese Karten abfragen. Karten ohne Stelle auf einem Foto zählen einzeln.
    static func count(_ cards: [StudyCard]) -> Int {
        group(cards).count + cards.filter { $0.place == nil }.count
    }

    /// Verdeckte Stellen an den nächsten Tagen; der erste Eintrag ist heute samt allem Überfälligen.
    static func forecast(_ cards: [StudyCard], days: Int = 7, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [Int] {
        var groups = [[StudyCard]](repeating: [], count: days)
        for card in cards {
            let ahead = Repetition.studyDays(until: card.dueDay(calendar), now: now, calendar: calendar)
            if ahead < days { groups[max(0, ahead)].append(card) }
        }
        return groups.map { count($0) }
    }
}

extension Deck {
    /// Graue Streifen beim Lernen: alles auf dieser Seite, was heute oder in dieser Runde noch drankommt, außer der gesuchten Stelle selbst.
    /// `coming` sind die Karten, die in der Runde noch folgen, auch die mit „Nochmal“ beantworteten.
    func resting(around place: Place?, of card: StudyCard, coming: [StudyCard], now: Date = .now) -> [PageMark] {
        let ids = Set(coming.map(\.id))
        let open = cards.filter {
            $0.sourcePhoto == card.sourcePhoto && $0.fromMaterial && !$0.isOwn && $0.id != card.id && ($0.isDue(now) || ids.contains($0.id))
        }
        return Spot.group(open).compactMap { spot in
            // Fragt eine andere Karte teilweise dieselben Wörter ab, bleibt nur ihr Rest grau.
            let rects = spot.place.answer.flatMap { Place.outside($0, of: place?.answer ?? []) }
            return rects.isEmpty ? nil : PageMark(id: spot.id, rects: rects, look: .resting)
        }
    }

    /// Streifen und Marker einer Seite: Fälliges ist verdeckt, alles andere trägt den Marker.
    func marks(page: Int, now: Date = .now, next: StudyCard? = nil) -> [PageMark] {
        let own = cards.filter { $0.sourcePhoto == page && $0.fromMaterial && !$0.isOwn }
        return Spot.group(own).map { spot in
            let isDue = spot.cards.contains { $0.isDue(now) }
            let isNext = next.map { card in spot.cards.contains { $0.id == card.id } } ?? false
            return PageMark(id: spot.id, rects: spot.place.answer, look: isDue ? .covered(lifted: isNext) : .known)
        }
    }
}

extension Deck {
    /// Der Teil der Seite, um den es heute geht: alle fälligen Stellen, sonst alle.
    func section(page: Int, now: Date = .now) -> Place? {
        let spots = Spot.group(cards.filter { $0.sourcePhoto == page && $0.fromMaterial && !$0.isOwn })
        let due = spots.filter { spot in spot.cards.contains { $0.isDue(now) } }
        return Place.section((due.isEmpty ? spots : due).map(\.place))
    }

    /// Rechtes Ende der längsten Stelle dieser Seite, in Anteilen des Fotos. Gilt für alle ihre Karten, damit der Ausschnitt gleich groß bleibt.
    func reach(page: Int) -> CGFloat {
        let own = cards.filter { $0.sourcePhoto == page && $0.fromMaterial && !$0.isOwn }
        return own.compactMap(\.place).flatMap(\.answer).map(\.maxX).max() ?? 0
    }
}

/// Sucht Stellen nach (ältere und geänderte Karten) und vergleicht den Beleg mit dem Foto.
@MainActor
enum PlaceSearch {
    static func run(_ deck: Deck, in context: ModelContext) async {
        let open = deck.cards.filter(\.needsSearch)
        guard !open.isEmpty, !deck.photos.isEmpty else { return }
        for number in Set(open.map(\.sourcePhoto)).sorted() {
            let photo = number >= 1 && number <= deck.photos.count ? deck.photos[number - 1] : nil
            let lines = await Task.detached(priority: .utility) { photo.map { SourceFinder.lines(in: $0) } }.value
            // Während der Suche kann das Skript gelöscht worden sein.
            guard !Task.isCancelled, !deck.isDeleted, deck.modelContext != nil else { return }
            for card in open where card.sourcePhoto == number && !card.isDeleted && card.needsSearch { card.locate(in: lines) }
        }
        try? context.save()
    }
}

extension StudyCard {
    /// Aus einem Foto entstanden, aber die Stelle ist noch nicht gesucht oder der Beleg noch nicht verglichen.
    var needsSearch: Bool { fromMaterial && !isOwn && (!placeSearched || !evidenceChecked) }

    /// Die Suche ist gelaufen und hat den Beleg nicht gefunden: Dann wird keine Fundstelle behauptet.
    var isQuoteMissing: Bool { fromMaterial && !isOwn && placeSearched && place == nil }

    /// `lines` = erkannte Zeilen des Fotos, `nil` = dieses Foto gibt es nicht. Eine schon gefundene Stelle bleibt, wo sie ist.
    func locate(in lines: [SourceFinder.Line]?) {
        if !placeSearched { place = lines.flatMap { located(in: $0) } }
        evidenceChecked = true
        guard let lines else {
            sourcePhoto = 0
            place = nil
            needsCheck = true
            return
        }
        // Eine früher gefundene Stelle verliert ihren Beleg nicht, nur weil die Texterkennung diesmal gar nichts liefert.
        if lines.isEmpty, place != nil { return }
        var quote = sourceQuote
        let right = isQuestion && options.indices.contains(correctIndex) ? [options[correctIndex]] : []
        let agrees = isQuestion
            ? Evidence.agrees(quote: &quote, answers: right, explanation: back, asked: vignette + " " + front, in: lines)
            : Evidence.agrees(quote: &quote, answers: [back], in: lines)
        if place == nil || !agrees { needsCheck = true }
        sourceQuote = quote
    }

    /// Ergebnis der Suche aus dem Vorschlag übernehmen. Lief sie dort noch nicht, holt `PlaceSearch` sie nach.
    func takeEvidence(_ found: Place?, isUnproven: Bool) {
        if found != nil || isUnproven {
            place = found
            evidenceChecked = true
        }
        if fromMaterial, sourcePhoto == 0 {
            place = nil
            evidenceChecked = true
            needsCheck = true
        }
    }
}

extension StudyCard {
    func located(in lines: [SourceFinder.Line]) -> Place? {
        var answers = [back]
        if isQuestion, options.indices.contains(correctIndex) { answers.insert(options[correctIndex], at: 0) }
        return SourceFinder.place(quote: sourceQuote, asked: vignette + " " + front, answers: answers, in: lines)
    }
}

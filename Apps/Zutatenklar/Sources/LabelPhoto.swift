import CoreGraphics
import Foundation
import UIKit
import Vision

// „Ergebnis“ in der neuen Gestaltung (`LookVariant.bold`): Wo stehen die auffälligen Zutaten auf dem eigenen Foto? Die Texterkennung läuft
// nur auf dem iPhone. Schutzregel: Fehlt im Foto auch nur ein Strich, gibt es keine Fotoansicht, sondern die bisherige Seite.

/// Ein erkanntes Wort mit seiner Lage im Foto.
struct LabelWord: Codable, Equatable {
    var text: String
    var line: Int
    /// Ecken oben links, oben rechts, unten rechts, unten links, je x und y, in Anteilen des Fotos (Ursprung oben links).
    var corners: [Double]

    func corner(_ number: Int) -> CGPoint {
        guard corners.count == 8 else { return .zero }
        return CGPoint(x: corners[number * 2], y: corners[number * 2 + 1])
    }
}

/// Texterkennung auf dem Gerät (Vision), nach dem Vorbild von `Redaction` im Kern.
enum LabelReader {
    static func read(_ data: Data) async -> [LabelWord] {
        await Task.detached(priority: .userInitiated) { () -> [LabelWord] in words(in: data) }.value
    }

    private static func words(in data: Data) -> [LabelWord] {
        guard let cgImage = UIImage(data: data)?.cgImage else { return [] }
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = false
        let wanted: [String] = ["de-DE", "en-US", "fr-FR", "es-ES", "it-IT", "pt-BR", "nl-NL", "pl-PL"]
        let known: [String] = (try? request.supportedRecognitionLanguages()) ?? ["en-US"]
        request.recognitionLanguages = wanted.filter { known.contains($0) }
        do {
            try VNImageRequestHandler(cgImage: cgImage, options: [:]).perform([request])
        } catch {
            return []
        }
        // Vision zählt von unten: die oberste Zeile zuerst.
        let found: [VNRecognizedTextObservation] = request.results ?? []
        let lines = found.sorted { $0.boundingBox.midY > $1.boundingBox.midY }
        var words: [LabelWord] = []
        for (number, line) in lines.enumerated() {
            guard let candidate = line.topCandidates(1).first else { continue }
            for part in candidate.string.split(whereSeparator: \.isWhitespace) {
                let range: Range<String.Index> = part.startIndex..<part.endIndex
                guard let found = try? candidate.boundingBox(for: range) else { continue }
                let points: [CGPoint] = [found.topLeft, found.topRight, found.bottomRight, found.bottomLeft]
                let corners: [Double] = points.flatMap { [Double($0.x), Double(1 - $0.y)] }
                words.append(LabelWord(text: String(part), line: number, corners: corners))
            }
        }
        return words
    }
}

/// Sucht die gelesenen Zutaten der Reihe nach im erkannten Text. Reine Rechnung, getestet.
enum LabelFinder {
    struct Item: Equatable {
        let index: Int
        let text: String
        /// Muss im Foto angestrichen werden.
        let isNeeded: Bool
    }

    /// Ein Strich: eine Zutat (oder ein Teil davon) in einer Zeile.
    struct Mark: Identifiable, Equatable {
        let id: Int
        /// `IngredientResult.index`
        let owner: Int
        /// Ecken wie bei `LabelWord`.
        let corners: [CGPoint]
        /// Lücke zum Nachbarwort links und rechts, in Anteilen der Fotobreite; `nil` = dort steht keines.
        var before: CGFloat?
        var after: CGFloat?
    }

    struct Found: Equatable {
        let marks: [Mark]
        /// Fläche der ganzen Zutatenliste, in Anteilen des Fotos.
        let area: CGRect
        /// Übliche Höhe eines Wortes, in Anteilen der Fotohöhe.
        let wordHeight: CGFloat
        /// Wörter der Liste, für die Neigung.
        let listWords: [LabelWord]
    }

    /// Buchstaben und Ziffern des Fotos hintereinander, je mit ihrem Wort.
    private struct Letters {
        var all: [Character] = []
        var owner: [Int] = []
        var starts: [Bool] = []

        init(_ words: [LabelWord]) {
            for (number, word) in words.enumerated() {
                var opens = true
                for letter in Lexicon.fold(word.text) {
                    guard letter.isLetter || letter.isNumber else {
                        opens = true
                        continue
                    }
                    all.append(letter)
                    owner.append(number)
                    starts.append(opens)
                    opens = false
                }
            }
        }

        /// Steht `wanted` ab hier, als ganze Wörter? Lange Namen dürfen einen Lesefehler haben, Ziffern nie.
        func matches(_ wanted: [Character], at start: Int) -> Bool {
            let end = start + wanted.count
            guard !wanted.isEmpty, starts[start], end <= all.count, end == all.count || starts[end] else { return false }
            var errors = 0
            let allowed = min(wanted.count / 10, 2)
            for offset in wanted.indices {
                let read = all[start + offset]
                let hoped = wanted[offset]
                if read == hoped { continue }
                if read.isNumber || hoped.isNumber { return false }
                errors += 1
                if errors > allowed { return false }
            }
            return true
        }

        func places(_ wanted: [Character], in range: Range<Int>) -> [Range<Int>] {
            range.filter { matches(wanted, at: $0) }.map { $0..<($0 + wanted.count) }
        }
    }

    /// So viele Zeichen dürfen zwischen zwei Zutaten stehen („Säuerungsmittel:“, Prozente).
    static let slack = 60

    /// `nil`, sobald eine gesuchte Zutat nicht sicher an ihrer Stelle in der Liste gefunden ist.
    static func find(_ items: [Item], in words: [LabelWord]) -> Found? {
        let letters = Letters(words)
        guard !items.isEmpty, !letters.all.isEmpty else { return nil }
        let wanted: [[Character]] = items.map { item in Array(Lexicon.fold(item.text).filter { $0.isLetter || $0.isNumber }) }
        // Der Name des Produkts oder eine zweite Sprache kann dasselbe Wort tragen: Es zählt der Anfang, von dem aus am meisten passt.
        var best: [Int: Range<Int>] = [:]
        for first in 0..<min(3, items.count) {
            for place in letters.places(wanted[first], in: 0..<letters.all.count) {
                let chain = follow(wanted, from: first, at: place, in: letters)
                if chain.count > best.count { best = chain }
            }
        }
        let needed = items.indices.filter { items[$0].isNeeded }
        guard needed.allSatisfy({ best[$0] != nil }), best.count * 10 >= items.count * 6 else { return nil }
        guard let start = best.values.map(\.lowerBound).min(), let end = best.values.map(\.upperBound).max() else { return nil }

        let calm: [Range<Int>] = best.filter { !items[$0.key].isNeeded }.map(\.value)
        var marks: [Mark] = []
        for number in needed {
            // Steht die Zutat zweimal in der Liste, ist sie auch zweimal angestrichen.
            var places = letters.places(wanted[number], in: start..<end).filter { place in !calm.contains { $0.overlaps(place) } }
            if let own = best[number], !places.contains(own) { places.append(own) }
            for place in places {
                for piece in pieces(place, letters: letters, words: words) {
                    marks.append(Mark(id: marks.count, owner: items[number].index, corners: piece.corners, before: piece.before, after: piece.after))
                }
            }
        }
        let listWords = Array(words[letters.owner[start]...letters.owner[end - 1]])
        let points: [CGPoint] = listWords.flatMap { word in (0..<4).map { word.corner($0) } }
        let heights: [CGFloat] = listWords.map { abs($0.corner(3).y - $0.corner(0).y) }.sorted()
        return Found(marks: marks, area: box(points), wordHeight: heights[heights.count / 2], listWords: listWords)
    }

    private static func follow(_ wanted: [[Character]], from first: Int, at place: Range<Int>, in letters: Letters) -> [Int: Range<Int>] {
        var chain: [Int: Range<Int>] = [first: place]
        var next = place.upperBound
        var room = slack
        for number in wanted.indices where number > first {
            let limit = min(letters.all.count, next + room)
            if next < limit, let hit = letters.places(wanted[number], in: next..<limit).first {
                chain[number] = hit
                next = hit.upperBound
                room = slack
            } else {
                room += wanted[number].count
            }
        }
        return chain
    }

    private struct Piece {
        let corners: [CGPoint]
        let before: CGFloat?
        let after: CGFloat?
    }

    /// Je Zeile eine Form vom ersten bis zum letzten Wort, mit dem freien Platz daneben.
    private static func pieces(_ place: Range<Int>, letters: Letters, words: [LabelWord]) -> [Piece] {
        var rows: [ClosedRange<Int>] = []
        for number in letters.owner[place.lowerBound]...letters.owner[place.upperBound - 1] {
            if let row = rows.last, words[row.upperBound].line == words[number].line {
                rows[rows.count - 1] = row.lowerBound...number
            } else {
                rows.append(number...number)
            }
        }
        return rows.map { row in
            let first = words[row.lowerBound]
            let last = words[row.upperBound]
            var before: CGFloat?
            var after: CGFloat?
            if row.lowerBound > 0, words[row.lowerBound - 1].line == first.line {
                before = max(0, first.corner(0).x - words[row.lowerBound - 1].corner(1).x)
            }
            if row.upperBound + 1 < words.count, words[row.upperBound + 1].line == last.line {
                after = max(0, words[row.upperBound + 1].corner(0).x - last.corner(1).x)
            }
            return Piece(corners: [first.corner(0), last.corner(1), last.corner(2), first.corner(3)], before: before, after: after)
        }
    }

    static func box(_ points: [CGPoint]) -> CGRect {
        guard let left = points.map(\.x).min(), let right = points.map(\.x).max(),
              let top = points.map(\.y).min(), let bottom = points.map(\.y).max() else { return .zero }
        return CGRect(x: left, y: top, width: right - left, height: bottom - top)
    }
}

/// Der Ausschnitt des Fotos: die ganze Zutatenliste, so groß wie möglich. Reine Rechnung, getestet.
struct LabelCrop: Equatable {
    let size: CGSize
    /// Punkte je Bildpunkt.
    let scale: CGFloat
    /// Linke obere Ecke des ganzen Fotos im Ausschnitt.
    let origin: CGPoint

    static let margin: CGFloat = 14
    /// Kleiner sind die Wörter auf dem Foto nicht mehr zu lesen.
    static let leastWord: CGFloat = 9
    /// Stärker geneigt oder gedreht: bisherige Ansicht.
    static let mostTilt: Double = 12
    /// Rand oben und unten, wenn das Foto dem Allergie-Hinweis Platz macht.
    static let tightRim: CGFloat = 6

    static func height(screen: CGSize) -> CGFloat { min(max(screen.height * 0.3, 170), 300) }

    /// - Parameter words: alle Wörter des Fotos, damit oben und unten keine Zeile durchgeschnitten wird.
    /// - Parameter limit: höchstens so hoch, damit der Allergie-Hinweis darunter ganz ins erste Bild passt.
    static func fit(_ found: LabelFinder.Found, image: CGSize, screen: CGSize, words: [LabelWord] = [], limit: CGFloat? = nil) -> LabelCrop? {
        guard image.width > 0, image.height > 0, found.area.width > 0, found.area.height > 0 else { return nil }
        guard tilt(found.listWords, image: image) <= mostTilt else { return nil }
        let usual: CGFloat = height(screen: screen)
        let most: CGFloat = min(usual, limit ?? usual)
        let rim: CGFloat = most < usual ? tightRim : margin
        guard most > 2 * rim else { return nil }
        let list = CGRect(x: found.area.minX * image.width, y: found.area.minY * image.height,
                          width: found.area.width * image.width, height: found.area.height * image.height)
        let across: CGFloat = (screen.width - 2 * margin) / list.width
        let down: CGFloat = (most - 2 * rim) / list.height
        // Mehr als ein Punkt je Bildpunkt wäre unscharf.
        let scale: CGFloat = min(across, down, 1)
        guard found.wordHeight * image.height * scale >= leastWord else { return nil }
        let height: CGFloat = min(most, max(list.height * scale + 2 * rim, 110))
        let x = edge(center: list.midX * scale, whole: image.width * scale, window: screen.width)
        let y = edge(center: list.midY * scale, whole: image.height * scale, window: height)
        // Ein kleineres Foto steht ganz da, dort gibt es keinen Schnitt.
        guard image.height * scale > height else {
            return LabelCrop(size: CGSize(width: screen.width, height: height), scale: scale, origin: CGPoint(x: x, y: y))
        }
        let from: CGFloat = -y / scale
        let window = betweenLines(from...(from + height / scale), words: words, found: found, image: image, most: most / scale)
        let tall: CGFloat = (window.upperBound - window.lowerBound) * scale
        return LabelCrop(size: CGSize(width: screen.width, height: tall), scale: scale, origin: CGPoint(x: x, y: -window.lowerBound * scale))
    }

    /// Verschiebt Ober- und Unterkante in die nächste Lücke zwischen zwei Textzeilen, lieber zur Liste hin. Reicht das bei schräger Schrift
    /// nicht, kommt die angeschnittene Zeile ganz dazu, solange `most` es erlaubt. Alles in Bildpunkten.
    static func betweenLines(_ window: ClosedRange<CGFloat>, words: [LabelWord], found: LabelFinder.Found, image: CGSize,
                             most: CGFloat) -> ClosedRange<CGFloat> {
        let own: Set<Int> = Set(found.listWords.map(\.line))
        var spans: [Int: ClosedRange<CGFloat>] = [:]
        for word in words + found.listWords {
            let ys: [CGFloat] = (0..<4).map { word.corner($0).y * image.height }
            guard let top = ys.min(), let bottom = ys.max() else { continue }
            let old = spans[word.line] ?? top...bottom
            spans[word.line] = min(old.lowerBound, top)...max(old.upperBound, bottom)
        }
        let list: [ClosedRange<CGFloat>] = spans.filter { own.contains($0.key) }.map(\.value)
        let others: [ClosedRange<CGFloat>] = spans.filter { !own.contains($0.key) }.map(\.value)
        guard let listTop = list.map(\.lowerBound).min(), let listBottom = list.map(\.upperBound).max() else { return window }
        // So weit dürfen sich die Kästen zweier Zeilen überschneiden, ohne dass sich die Schrift berührt.
        let slack: CGFloat = found.wordHeight * image.height * 0.3

        func cut(_ y: CGFloat) -> [ClosedRange<CGFloat>] { others.filter { $0.lowerBound < y && $0.upperBound > y } }

        var top = window.lowerBound
        if let near = cut(top).map(\.upperBound).max() {
            if near <= listTop + slack {
                top = min(listTop, (near + listTop) / 2)
            } else {
                while let far = cut(top).map(\.lowerBound).min() { top = far }
            }
        }
        var bottom = window.upperBound
        if let near = cut(bottom).map(\.lowerBound).min() {
            if near >= listBottom - slack {
                bottom = max(listBottom, (near + listBottom) / 2)
            } else {
                while let far = cut(bottom).map(\.upperBound).max() { bottom = far }
            }
        }
        top = max(0, top)
        bottom = min(image.height, bottom)
        return bottom > top && bottom - top <= most + 0.5 ? top...bottom : window
    }

    /// Mitte der Liste in die Mitte, ohne dass am Rand das Foto aufhört; ein kleineres Foto steht mittig.
    private static func edge(center: CGFloat, whole: CGFloat, window: CGFloat) -> CGFloat {
        guard whole > window else { return (window - whole) / 2 }
        return min(0, max(window - whole, window / 2 - center))
    }

    /// Neigung der Zeilen in Grad, die mittlere aller Wörter.
    static func tilt(_ words: [LabelWord], image: CGSize) -> Double {
        let angles: [Double] = words.filter { $0.text.count > 3 }.map { word in
            let left = word.corner(0)
            let right = word.corner(1)
            let x = Double((right.x - left.x) * image.width)
            let y = Double((right.y - left.y) * image.height)
            return abs(atan2(y, x)) * 180 / .pi
        }.sorted()
        return angles.isEmpty ? 0 : angles[angles.count / 2]
    }

    func point(_ share: CGPoint, image: CGSize) -> CGPoint {
        CGPoint(x: origin.x + share.x * image.width * scale, y: origin.y + share.y * image.height * scale)
    }
}

/// Alles für die Fotoansicht; `nil` heißt: bisherige Ansicht.
struct LabelPhotoPlan: Equatable {
    let found: LabelFinder.Found
    let crop: LabelCrop

    /// Platz unter dem Allergie-Hinweis: So hoch blendet die Seite über den festen Knöpfen aus, dazu etwas Luft.
    static let fade: CGFloat = 20

    /// Wie das erste Bild aufgeteilt ist.
    struct FirstScreen: Equatable {
        let plan: LabelPhotoPlan
        /// Das Foto lässt sich nicht so weit verkleinern, dass es lesbar bleibt: Der Allergie-Hinweis steht dann über dem Foto.
        let isBoxOnTop: Bool
    }

    /// Der Allergie-Hinweis ist das Wichtigste und steht ganz im ersten Bild: Das Foto gibt dafür nach.
    /// - Parameter rest: Höhe von allem im ersten Bild außer dem Foto, samt Hinweis; 0 = noch nicht gemessen.
    func fitting(viewport: CGFloat, rest: CGFloat, image: CGSize, screen: CGSize, words: [LabelWord]) -> FirstScreen {
        guard rest > 0 else { return FirstScreen(plan: self, isBoxOnTop: false) }
        let room: CGFloat = viewport - rest - Self.fade
        if crop.size.height <= room { return FirstScreen(plan: self, isBoxOnTop: false) }
        guard let lower = LabelCrop.fit(found, image: image, screen: screen, words: words, limit: room), lower.size.height <= room + 0.5 else {
            return FirstScreen(plan: self, isBoxOnTop: true)
        }
        return FirstScreen(plan: LabelPhotoPlan(found: found, crop: lower), isBoxOnTop: false)
    }

    static func make(reading: LabelReading, results: [IngredientResult], status: CheckStatus, words: [LabelWord], image: CGSize,
                     screen: CGSize) -> LabelPhotoPlan? {
        // Ohne Auffälliges oder mit offenen Stellen könnte das Foto wie eine Entwarnung wirken.
        guard status == .unclear || status == .conflicts, results.contains(where: { $0.worst != .fits }) else { return nil }
        // Zweites Foto derselben Liste: Das erste zeigt nicht alles.
        guard Rules.isComplete(reading), (reading.restPhotos ?? 0) == 0 else { return nil }
        let items: [LabelFinder.Item] = results.map { result in
            let printed = result.ingredient.printed
            return LabelFinder.Item(index: result.index, text: printed.isEmpty ? result.ingredient.name : printed,
                                    isNeeded: result.worst != .fits || result.isHint)
        }
        guard let found = LabelFinder.find(items, in: words) else { return nil }
        guard let crop = LabelCrop.fit(found, image: image, screen: screen, words: words) else { return nil }
        return LabelPhotoPlan(found: found, crop: crop)
    }
}

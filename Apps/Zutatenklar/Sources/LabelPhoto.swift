import CoreGraphics
import Foundation
import UIKit
import Vision

// „Ergebnis“ in der neuen Gestaltung (`LookVariant.bold`): Wo stehen die auffälligen Zutaten auf dem eigenen Foto? Die Texterkennung läuft
// nur auf dem iPhone. Schutzregel: Ist die Stelle einer Zutat nicht sicher, steht ihre Zeile als gesetzter Text da, nie ein falscher Ausschnitt.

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

    /// Je sicher gefundener Zutat (`Item.index`) ihre Wörter im Foto, eine Spanne je Zeile. Leer, wenn das Foto nicht zur Liste passt:
    /// Mindestens sechs von zehn Zutaten müssen in ihrer Reihenfolge darauf stehen.
    static func find(_ items: [Item], in words: [LabelWord]) -> [Int: [ClosedRange<Int>]] {
        let letters = Letters(words)
        guard !items.isEmpty, !letters.all.isEmpty else { return [:] }
        let wanted: [[Character]] = items.map { item in Array(Lexicon.fold(item.text).filter { $0.isLetter || $0.isNumber }) }
        // Der Name des Produkts oder eine zweite Sprache kann dasselbe Wort tragen: Es zählt der Anfang, von dem aus am meisten passt.
        var best: [Int: Range<Int>] = [:]
        for first in 0..<min(3, items.count) {
            for place in letters.places(wanted[first], in: 0..<letters.all.count) {
                let chain = follow(wanted, from: first, at: place, in: letters)
                if chain.count > best.count { best = chain }
            }
        }
        guard best.count * 10 >= items.count * 6 else { return [:] }
        var found: [Int: [ClosedRange<Int>]] = [:]
        for (number, place) in best {
            found[items[number].index] = rows(letters.owner[place.lowerBound]...letters.owner[place.upperBound - 1], words: words)
        }
        return found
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

    /// Teilt eine Zutat in ihre Zeilen.
    private static func rows(_ place: ClosedRange<Int>, words: [LabelWord]) -> [ClosedRange<Int>] {
        var rows: [ClosedRange<Int>] = []
        for number in place {
            if let row = rows.last, words[row.upperBound].line == words[number].line {
                rows[rows.count - 1] = row.lowerBound...number
            } else {
                rows.append(number...number)
            }
        }
        return rows
    }
}

/// Die Zeile einer Zutat, aus dem Foto geschnitten, gerade gedreht und vergrößert. Es werden nie Wörter angeschnitten. Reine Rechnung, getestet.
struct LabelStrip: Equatable {
    /// Größe auf dem Bildschirm.
    let size: CGSize
    /// Punkte je Bildpunkt.
    let scale: CGFloat
    /// Neigung der Zeile im Foto, im Bogenmaß.
    let angle: CGFloat
    /// Linke obere Ecke im gerade gedrehten Foto, in Bildpunkten.
    let origin: CGPoint
    /// Striche, in Punkten auf dem Ausschnitt.
    let marks: [CGRect]
    /// Lage der Zutat im ungedrehten Foto, in Bildpunkten.
    let area: CGRect

    /// Kleiner ist ein Wort hier nicht mehr „vergrößert“: Dann ist der gesetzte Text besser.
    static let leastWord: CGFloat = 14
    /// Stärker geneigt oder gedreht: gesetzter Text.
    static let mostTilt: CGFloat = 12
    /// Eine Zutat über mehr Zeilen (lange Klammer) steht als Text da.
    static let mostRows = 3

    /// - Parameter word: größte Höhe eines Wortes auf dem Bildschirm.
    static func make(_ rows: [ClosedRange<Int>], words: [LabelWord], image: CGSize, width: CGFloat, word: CGFloat) -> LabelStrip? {
        guard let first = rows.first, rows.count <= mostRows, image.width > 0, image.height > 0, width > 0 else { return nil }
        let line = words.filter { $0.line == words[first.lowerBound].line }
        guard let start = line.first?.corner(0), let end = line.last?.corner(1) else { return nil }
        let angle: CGFloat = atan2((end.y - start.y) * image.height, (end.x - start.x) * image.width)
        guard abs(angle) * 180 / .pi <= mostTilt else { return nil }

        let boxes: [CGRect] = words.map { box($0, image: image, angle: angle) }
        let marked: [CGRect] = rows.map { row in row.map { boxes[$0] }.reduce(CGRect.null) { $0.union($1) } }
        let own: CGRect = marked.reduce(CGRect.null) { $0.union($1) }
        let heights: [CGFloat] = rows.flatMap { $0 }.map { boxes[$0].height }.sorted()
        let high: CGFloat = heights[heights.count / 2]
        guard high > 0, own.width > 0 else { return nil }
        // Mehr als ein Punkt je Bildpunkt wäre unscharf.
        let most: CGFloat = min(1, word / high)
        guard high * most >= leastWord else { return nil }

        let near: [CGRect] = boxes.filter { $0.midY >= own.minY && $0.midY <= own.maxY }
        let window = across(near, own: own, high: high, most: most, width: width)
        let scale: CGFloat = min(most, width / (window.range.upperBound - window.range.lowerBound))
        guard high * scale >= leastWord else { return nil }
        let left: CGFloat = window.range.lowerBound
        // Steht rechts nichts mehr, läuft das Foto bis zum Rand weiter.
        let right: CGFloat = window.isWhole ? left + width / scale : window.range.upperBound

        let inside: [CGRect] = near.filter { $0.maxX > left && $0.minX < right }
        let text: CGRect = inside.reduce(own) { $0.union($1) }
        let others: [CGRect] = boxes.filter { box in box.maxX > left && box.minX < right && !near.contains(box) }
        let above: CGFloat? = others.filter { $0.midY < text.midY }.map(\.maxY).max()
        let below: CGFloat? = others.filter { $0.midY > text.midY }.map(\.minY).min()
        let rim: CGFloat = high * 0.15
        // Zur Nachbarzeile hin nur bis zur Mitte der Lücke.
        let top: CGFloat = max(text.minY - rim, min(text.minY, ((above ?? -.infinity) + text.minY) / 2))
        let bottom: CGFloat = min(text.maxY + rim, max(text.maxY, ((below ?? .infinity) + text.maxY) / 2))

        let over: CGFloat = high * scale * 0.1
        let marks: [CGRect] = marked.map { box in
            CGRect(x: (box.minX - left) * scale - over, y: (box.minY - top) * scale - 1, width: box.width * scale + 2 * over,
                   height: box.height * scale + 2)
        }
        return LabelStrip(size: CGSize(width: (right - left) * scale, height: (bottom - top) * scale), scale: scale, angle: angle,
                          origin: CGPoint(x: left, y: top), marks: marks, area: flatBox(rows.flatMap { $0 }.map { words[$0] }, image: image))
    }

    /// Links und rechts kommen Nachbarwörter dazu, bis die Breite gefüllt ist, immer ganze Wörter. `isWhole`: Daneben steht nichts mehr.
    private static func across(_ near: [CGRect], own: CGRect, high: CGFloat, most: CGFloat,
                               width: CGFloat) -> (range: ClosedRange<CGFloat>, isWhole: Bool) {
        func whole(_ left: CGFloat, _ right: CGFloat) -> (left: CGFloat, right: CGFloat) {
            var range = (left: left, right: right)
            var isChanged = true
            while isChanged {
                isChanged = false
                for box in near where box.minX < range.right - 1 && box.maxX > range.left + 1 {
                    if box.minX < range.left { range.left = box.minX; isChanged = true }
                    if box.maxX > range.right { range.right = box.maxX; isChanged = true }
                }
            }
            return range
        }
        let pad: CGFloat = high * 0.25
        var range = whole(own.minX, own.maxX)
        var isLeftNext = true
        var isWhole = false
        while (range.right - range.left + 2 * pad) * most < width {
            let before: CGRect? = near.filter { $0.maxX <= range.left + 1 }.max { $0.maxX < $1.maxX }
            let after: CGRect? = near.filter { $0.minX >= range.right - 1 }.min { $0.minX < $1.minX }
            guard let more = isLeftNext ? before ?? after : after ?? before else {
                isWhole = true
                break
            }
            let wider = whole(min(range.left, more.minX), max(range.right, more.maxX))
            // Ein sehr langes Nachbarwort würde alles zu klein machen: Dann bleibt der Ausschnitt schmaler.
            guard high * width / (wider.right - wider.left + 2 * pad) >= leastWord else { break }
            range = wider
            isLeftNext.toggle()
        }
        let before: CGFloat? = near.filter { $0.maxX <= range.left + 1 }.map(\.maxX).max()
        let after: CGFloat? = near.filter { $0.minX >= range.right - 1 }.map(\.minX).min()
        let left: CGFloat = max(range.left - pad, min(range.left, ((before ?? -.infinity) + range.left) / 2))
        let right: CGFloat = min(range.right + pad, max(range.right, ((after ?? .infinity) + range.right) / 2))
        return (left...right, isWhole)
    }

    /// Ein Punkt des Fotos (Anteile) im gerade gedrehten Foto, in Bildpunkten.
    static func turned(_ share: CGPoint, image: CGSize, angle: CGFloat) -> CGPoint {
        let x: CGFloat = share.x * image.width
        let y: CGFloat = share.y * image.height
        return CGPoint(x: x * cos(angle) + y * sin(angle), y: y * cos(angle) - x * sin(angle))
    }

    /// Kasten eines Wortes im gerade gedrehten Foto.
    static func box(_ word: LabelWord, image: CGSize, angle: CGFloat) -> CGRect {
        around((0..<4).map { turned(word.corner($0), image: image, angle: angle) })
    }

    private static func flatBox(_ words: [LabelWord], image: CGSize) -> CGRect {
        around(words.flatMap { word in (0..<4).map { turned(word.corner($0), image: image, angle: 0) } })
    }

    private static func around(_ points: [CGPoint]) -> CGRect {
        guard let left = points.map(\.x).min(), let right = points.map(\.x).max(),
              let top = points.map(\.y).min(), let bottom = points.map(\.y).max() else { return .zero }
        return CGRect(x: left, y: top, width: right - left, height: bottom - top)
    }

    /// Was im Foto gesucht wird: der gedruckte Text jeder Zutat.
    static func items(_ results: [IngredientResult]) -> [LabelFinder.Item] {
        results.map { result in
            let printed = result.ingredient.printed
            return LabelFinder.Item(index: result.index, text: printed.isEmpty ? result.ingredient.name : printed)
        }
    }

    /// Ausschnitte für alle auffälligen Zutaten, soweit ihre Stelle sicher ist (Schlüssel: `IngredientResult.index`).
    static func all(_ results: [IngredientResult], words: [LabelWord], image: CGSize, width: CGFloat, word: CGFloat) -> [Int: LabelStrip] {
        guard results.contains(where: { $0.worst != .fits }), !words.isEmpty else { return [:] }
        let found = LabelFinder.find(items(results), in: words)
        var strips: [Int: LabelStrip] = [:]
        for result in results where result.worst != .fits {
            guard let rows = found[result.index] else { continue }
            strips[result.index] = make(rows, words: words, image: image, width: width, word: word)
        }
        return strips
    }
}

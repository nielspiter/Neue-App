import Foundation
import UIKit
import Vision
import PhotoCore

/// Wo eine Stelle des Briefs auf dem Foto steht: Seite und Umrisse der Zeilen (Anteile 0 bis 1, Ursprung oben links).
struct QuoteSpot: Codable, Equatable {
    struct Quad: Codable, Equatable {
        var topLeft: CGPoint
        var topRight: CGPoint
        var bottomRight: CGPoint
        var bottomLeft: CGPoint

        var minX: CGFloat { min(topLeft.x, bottomLeft.x) }
        var maxX: CGFloat { max(topRight.x, bottomRight.x) }
        var minY: CGFloat { min(topLeft.y, topRight.y) }
        var maxY: CGFloat { max(bottomLeft.y, bottomRight.y) }
    }

    var page: Int
    var quads: [Quad]

    var bottom: CGFloat { quads.map(\.maxY).max() ?? 0 }
}

/// Sucht den wörtlichen Fristsatz auf dem iPhone in den Fotos (Texterkennung von Apple, ohne Internet).
/// Die KI nennt nur den Wortlaut. Passt er nicht zum erkannten Text, wird nichts markiert, statt eine Stelle zu raten.
enum QuoteFinder {
    /// Ein Wort auf der Seite; getrennte Wörter am Zeilenende haben zwei Teile.
    struct Word: Equatable {
        struct Part: Equatable {
            var line: Int
            var range: Range<String.Index>
        }
        var text: String
        var parts: [Part]
    }

    static func normalized(_ text: String) -> String {
        let folded = text.lowercased().replacingOccurrences(of: "ß", with: "ss")
            .folding(options: .diacriticInsensitive, locale: Locale(identifier: "en_US"))
        return String(folded.unicodeScalars.filter { CharacterSet.alphanumerics.contains($0) })
    }

    static func words(in lines: [String]) -> [Word] {
        var result: [Word] = []
        var joinsNext = false
        for (index, line) in lines.enumerated() {
            let tokens = line.split(whereSeparator: { $0.isWhitespace })
            for (position, token) in tokens.enumerated() {
                let text = normalized(String(token))
                guard !text.isEmpty else { continue }
                let part = Word.Part(line: index, range: token.startIndex..<token.endIndex)
                if joinsNext, position == 0, token.first?.isLowercase == true, !result.isEmpty {
                    result[result.count - 1].text += text
                    result[result.count - 1].parts.append(part)
                } else {
                    result.append(Word(text: text, parts: [part]))
                }
                joinsNext = false
                if position == tokens.count - 1, let last = token.last, "-‐\u{00AD}".contains(last) { joinsNext = true }
            }
        }
        return result
    }

    /// Gleiches Wort trotz kleiner Lesefehler. Wörter mit Ziffern (Datum, Betrag, Tage) müssen genau stimmen.
    static func similar(_ a: String, _ b: String) -> Bool {
        if a == b { return true }
        if (a + b).contains(where: { $0.isNumber }) { return false }
        let shorter = min(a.count, b.count)
        guard shorter >= 4 else { return false }
        return distance(Array(a), Array(b)) <= max(1, shorter / 6)
    }

    static func distance(_ a: [Character], _ b: [Character]) -> Int {
        var row = Array(0...b.count)
        for i in 1...max(a.count, 1) where i <= a.count {
            var previous = row[0]
            row[0] = i
            for j in 1...max(b.count, 1) where j <= b.count {
                let old = row[j]
                row[j] = a[i - 1] == b[j - 1] ? previous : min(previous, row[j], row[j - 1]) + 1
                previous = old
            }
        }
        return row[b.count]
    }

    /// Bereiche je Zeile, in denen der Satz steht. `nil`, wenn er nicht sicher gefunden wurde.
    static func match(_ quote: String, in lines: [String]) -> [Int: Range<String.Index>]? {
        let wanted = quote.split(whereSeparator: { $0.isWhitespace }).map { normalized(String($0)) }.filter { !$0.isEmpty }
        let page = words(in: lines)
        guard wanted.count >= 2, !page.isEmpty else { return nil }
        // Bester zusammenhängender Vergleich beider Wortfolgen (Treffer 2, Lücke oder Fehler -1).
        let width = page.count + 1
        var score = [Int](repeating: 0, count: (wanted.count + 1) * width)
        var best = (value: 0, i: 0, j: 0)
        for i in 1...wanted.count {
            for j in 1...page.count {
                let diagonal = score[(i - 1) * width + j - 1] + (similar(wanted[i - 1], page[j - 1].text) ? 2 : -1)
                let value = max(0, diagonal, score[(i - 1) * width + j] - 1, score[i * width + j - 1] - 1)
                score[i * width + j] = value
                if value > best.value { best = (value, i, j) }
            }
        }
        var i = best.i, j = best.j
        var found: [Int] = []
        var foundWanted = Set<Int>()
        while i > 0, j > 0, score[i * width + j] > 0 {
            let here = score[i * width + j]
            let same = similar(wanted[i - 1], page[j - 1].text)
            if here == score[(i - 1) * width + j - 1] + (same ? 2 : -1) {
                if same {
                    found.append(j - 1)
                    foundWanted.insert(i - 1)
                }
                i -= 1
                j -= 1
            } else if here == score[(i - 1) * width + j] - 1 {
                i -= 1
            } else {
                j -= 1
            }
        }
        guard let first = found.min(), let last = found.max() else { return nil }
        let needed = wanted.count < 4 ? wanted.count : Int((Double(wanted.count) * 0.8).rounded(.up))
        guard found.count >= needed, last - first + 1 <= wanted.count + wanted.count / 2 + 2 else { return nil }
        // Jede Zahl des Satzes (Datum, Tage) muss auf dem Foto genauso stehen.
        for (index, word) in wanted.enumerated() where word.contains(where: { $0.isNumber }) && !foundWanted.contains(index) {
            return nil
        }
        var ranges: [Int: Range<String.Index>] = [:]
        for part in page[first...last].flatMap(\.parts) {
            if let known = ranges[part.line] {
                ranges[part.line] = min(known.lowerBound, part.range.lowerBound)..<max(known.upperBound, part.range.upperBound)
            } else {
                ranges[part.line] = part.range
            }
        }
        return ranges
    }

    /// Sucht alle Sätze in allen Seiten. Reihenfolge wie `quotes`; `nil` = nicht sicher gefunden.
    static func locate(_ quotes: [String], in pages: [UIImage]) async -> [QuoteSpot?] {
        await Task.detached(priority: .userInitiated) { () -> [QuoteSpot?] in
            var result = [QuoteSpot?](repeating: nil, count: quotes.count)
            for (page, image) in pages.enumerated() {
                if !result.contains(where: { $0 == nil }) { break }
                let texts = recognize(image)
                let lines = texts.map { $0.string }
                for (index, quote) in quotes.enumerated() where result[index] == nil && !quote.isEmpty {
                    guard let ranges = match(quote, in: lines) else { continue }
                    let quads = ranges.keys.sorted().compactMap { line in quad(of: texts[line], range: ranges[line]) }
                    if !quads.isEmpty { result[index] = QuoteSpot(page: page, quads: quads) }
                }
            }
            return result
        }.value
    }

    private static func recognize(_ image: UIImage) -> [VNRecognizedText] {
        guard let cgImage = ImagePrep.resized(image, maxSide: 2048).cgImage else { return [] }
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = false
        request.recognitionLanguages = ["de-DE", "en-US", "fr-FR", "it-IT"]
        do {
            try VNImageRequestHandler(cgImage: cgImage, options: [:]).perform([request])
        } catch {
            return []
        }
        return (request.results ?? []).compactMap { $0.topCandidates(1).first }
    }

    private static func quad(of text: VNRecognizedText, range: Range<String.Index>?) -> QuoteSpot.Quad? {
        guard let range, let box = try? text.boundingBox(for: range) else { return nil }
        // Vision zählt von unten links, hier oben links.
        func flip(_ point: CGPoint) -> CGPoint { CGPoint(x: point.x, y: 1 - point.y) }
        return QuoteSpot.Quad(topLeft: flip(box.topLeft), topRight: flip(box.topRight),
                              bottomRight: flip(box.bottomRight), bottomLeft: flip(box.bottomLeft))
    }
}

/// Steht das Datum, das die KI meldet, wirklich so im zitierten Satz?
enum QuoteDate {
    private static let months: [String: Int] = [
        "januar": 1, "jänner": 1, "february": 2, "februar": 2, "feber": 2, "märz": 3, "april": 4, "mai": 5, "juni": 6, "juli": 7,
        "august": 8, "september": 9, "oktober": 10, "november": 11, "dezember": 12,
        "january": 1, "march": 3, "may": 5, "june": 6, "july": 7, "october": 10, "december": 12,
        "janvier": 1, "février": 2, "mars": 3, "avril": 4, "juin": 6, "juillet": 7, "août": 8, "septembre": 9, "octobre": 10,
        "novembre": 11, "décembre": 12,
        "gennaio": 1, "febbraio": 2, "marzo": 3, "aprile": 4, "maggio": 5, "giugno": 6, "luglio": 7, "agosto": 8,
        "settembre": 9, "ottobre": 10, "dicembre": 12,
        "jan": 1, "jän": 1, "feb": 2, "mär": 3, "mrz": 3, "mar": 3, "apr": 4, "jun": 6, "jul": 7, "aug": 8, "sep": 9, "sept": 9,
        "okt": 10, "oct": 10, "nov": 11, "dez": 12, "dec": 12
    ]

    /// Alle Tage im Satz als (Tag, Monat, Jahr oder nil).
    static func days(in quote: String) -> [(day: Int, month: Int, year: Int?)] {
        var result: [(day: Int, month: Int, year: Int?)] = []
        let text = quote.lowercased()
        let full = NSRange(text.startIndex..., in: text)
        func group(_ match: NSTextCheckingResult, _ index: Int) -> String? {
            guard index < match.numberOfRanges, let range = Range(match.range(at: index), in: text) else { return nil }
            return String(text[range])
        }
        func year(_ raw: String?) -> Int? { raw.flatMap { Int($0) }.map { $0 < 100 ? 2000 + $0 : $0 } }
        if let numeric = try? NSRegularExpression(pattern: #"(?<!\d)(\d{1,2})[./]\s?(\d{1,2})(?:[./]\s?(\d{4})|[./](\d{2}))?(?!\d)"#) {
            for match in numeric.matches(in: text, range: full) {
                if let day = group(match, 1).flatMap({ Int($0) }), let month = group(match, 2).flatMap({ Int($0) }),
                   (1...31).contains(day), (1...12).contains(month) {
                    result.append((day, month, year(group(match, 3) ?? group(match, 4))))
                }
            }
        }
        if let iso = try? NSRegularExpression(pattern: #"(\d{4})-(\d{2})-(\d{2})"#) {
            for match in iso.matches(in: text, range: full) {
                if let day = group(match, 3).flatMap({ Int($0) }), let month = group(match, 2).flatMap({ Int($0) }) {
                    result.append((day, month, year(group(match, 1))))
                }
            }
        }
        if let written = try? NSRegularExpression(pattern: #"(?<!\d)(\d{1,2})(?:\.\s*|(?:er|th|st|nd|rd)?\s+)(?:of\s+)?(\p{L}+)\.?(?:\s+(\d{4}))?"#) {
            for match in written.matches(in: text, range: full) {
                if let day = group(match, 1).flatMap({ Int($0) }), let name = group(match, 2), let month = months[name], (1...31).contains(day) {
                    result.append((day, month, year(group(match, 3))))
                }
            }
        }
        return result
    }

    static func contains(_ date: Date, in quote: String, calendar: Calendar = TextLanguage.calendar) -> Bool {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return days(in: quote).contains { found in
            found.day == parts.day && found.month == parts.month && (found.year == nil || found.year == parts.year)
        }
    }
}

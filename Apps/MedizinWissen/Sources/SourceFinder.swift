import Foundation
import Vision

/// Sucht die zitierte Stelle auf dem gespeicherten Foto, damit sie markiert werden kann. Läuft nur auf dem iPhone.
enum SourceFinder {
    /// Eine erkannte Textzeile; `box` in Anteilen des Bildes, Ursprung oben links.
    struct Line: Equatable, Sendable {
        let text: String
        let box: CGRect
        /// Einzelne Wörter samt angehängter Zeichen; leer, wenn ihre Lage nicht bekannt ist.
        var words: [Word] = []
    }

    struct Word: Equatable, Sendable {
        let text: String
        let box: CGRect
    }

    static func find(_ quote: String, in jpeg: Data) async -> [CGRect] {
        guard !words(quote).isEmpty else { return [] }
        return await Task.detached(priority: .userInitiated) { () -> [CGRect] in
            match(quote, in: lines(in: jpeg))
        }.value
    }

    static func lines(in jpeg: Data) -> [Line] {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = false
        request.automaticallyDetectsLanguage = true
        do {
            try VNImageRequestHandler(data: jpeg, options: [:]).perform([request])
        } catch {
            return []
        }
        return (request.results ?? []).compactMap { observation in
            guard let candidate = observation.topCandidates(1).first else { return nil }
            return Line(text: candidate.string, box: flipped(observation.boundingBox), words: words(of: candidate))
        }
    }

    /// Vision zählt von unten, die App von oben.
    private static func flipped(_ box: CGRect) -> CGRect {
        CGRect(x: box.minX, y: 1 - box.maxY, width: box.width, height: box.height)
    }

    private static func words(of candidate: VNRecognizedText) -> [Word] {
        let text = candidate.string
        var words: [Word] = []
        for part in text.split(whereSeparator: \.isWhitespace) {
            guard let box = try? candidate.boundingBox(for: part.startIndex..<part.endIndex) else { return [] }
            words.append(Word(text: String(part), box: flipped(box.boundingBox)))
        }
        return words
    }

    /// Eine bis drei Zeilen in Folge, die zusammen die meisten Wörter des Zitats enthalten. Weniger als 60 %: lieber
    /// nichts markieren als die falsche Stelle.
    static func match(_ quote: String, in lines: [Line]) -> [CGRect] {
        matchingLines(quote, in: lines).map(\.box)
    }

    static func matchingLines(_ quote: String, in lines: [Line]) -> [Line] {
        let wanted = words(quote)
        guard !wanted.isEmpty else { return [] }
        let found = lines.map { words($0.text).intersection(wanted) }
        var best: (score: Double, range: Range<Int>)?
        for start in lines.indices {
            for length in 1...3 where start + length <= lines.count {
                let range = start..<(start + length)
                let hits = range.reduce(into: Set<String>()) { $0.formUnion(found[$1]) }
                let share = Double(hits.count) / Double(wanted.count)
                guard share >= 0.6 else { continue }
                let score = share - Double(length - 1) * 0.05
                if best == nil || score > best!.score { best = (score, range) }
            }
        }
        guard let best else { return [] }
        return best.range.filter { !found[$0].isEmpty }.map { lines[$0] }
    }

    /// Wörter in Kleinschreibung ohne Akzente; einzelne Buchstaben zählen nicht, einzelne Ziffern schon.
    static func words(_ text: String) -> Set<String> {
        let folded = text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en"))
        let parts = folded.components(separatedBy: CharacterSet.alphanumerics.inverted)
        return Set(parts.filter { $0.count > 1 || $0.first?.isNumber == true })
    }
}

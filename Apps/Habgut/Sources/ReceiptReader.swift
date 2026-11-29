import UIKit
import Vision

/// Liest Kaufdatum und Betrag aus einem Beleg-Foto, nur auf dem iPhone (Texterkennung von Apple).
/// Das Belegfoto verlässt das Gerät nie. Ergebnis ist ein Vorschlag, den der Nutzer bestätigt.
enum ReceiptReader {
    struct Suggestion: Equatable {
        var date: Date?
        var amount: Double?
        /// Händler, meist in der ersten Zeile des Belegs.
        var merchant: String?
        var isEmpty: Bool { date == nil && amount == nil && merchant == nil }
    }

    static func read(_ image: UIImage) async -> Suggestion {
        guard let cg = image.cgImage else { return Suggestion() }
        let lines: [String] = await Task.detached(priority: .userInitiated) {
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.recognitionLanguages = ["de-DE", "en-US"]
            request.usesLanguageCorrection = false
            guard (try? VNImageRequestHandler(cgImage: cg).perform([request])) != nil else { return [] }
            return (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
        }.value
        return parse(lines: lines)
    }

    /// Reine Textauswertung, getrennt testbar.
    static func parse(lines: [String], now: Date = .now) -> Suggestion {
        Suggestion(date: date(in: lines, now: now), amount: amount(in: lines), merchant: merchant(in: lines))
    }

    /// Händler: die erste der oberen Zeilen, die nach einem Namen aussieht (Buchstaben, kaum Ziffern, kein Belegwort).
    static func merchant(in lines: [String]) -> String? {
        let skip = ["rechnung", "beleg", "quittung", "kasse", "datum", "bon", "receipt", "invoice", "filiale", "tel", "www", "ust", "steuer", "danke", "einkauf", "willkommen", "thank", "welcome"]
        for raw in lines.prefix(4) {
            let line = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            let letters = line.filter(\.isLetter).count
            let digits = line.filter(\.isNumber).count
            let lower = line.lowercased()
            guard letters >= 3, digits <= 2, line.count <= 40, !skip.contains(where: { lower.contains($0) }) else { continue }
            return line
        }
        return nil
    }

    /// Erstes plausibles Datum (TT.MM.JJJJ, TT.MM.JJ, TT/MM/JJJJ, JJJJ-MM-TT), nicht in der Zukunft.
    static func date(in lines: [String], now: Date = .now) -> Date? {
        let calendar = Calendar(identifier: .gregorian)
        let patterns = [
            #"(\d{1,2})[./](\d{1,2})[./](\d{4})"#,
            #"(\d{4})-(\d{2})-(\d{2})"#,
            #"(\d{1,2})[./](\d{1,2})[./](\d{2})\b"#
        ]
        for line in lines {
            for (index, pattern) in patterns.enumerated() {
                guard let regex = try? NSRegularExpression(pattern: pattern),
                      let match = regex.firstMatch(in: line, range: NSRange(line.startIndex..., in: line)) else { continue }
                func group(_ n: Int) -> Int? {
                    Range(match.range(at: n), in: line).flatMap { Int(line[$0]) }
                }
                guard let a = group(1), let b = group(2), let c = group(3) else { continue }
                var parts = DateComponents()
                switch index {
                case 0: parts.day = a; parts.month = b; parts.year = c
                case 1: parts.year = a; parts.month = b; parts.day = c
                default: parts.day = a; parts.month = b; parts.year = 2000 + c
                }
                guard let month = parts.month, (1...12).contains(month), let day = parts.day, (1...31).contains(day),
                      let year = parts.year, year >= 1980,
                      let date = calendar.date(from: parts), date <= now else { continue }
                return date
            }
        }
        return nil
    }

    /// Betrag: zuerst eine Zeile mit Summe/Gesamt/Total, sonst der größte Betrag mit Komma und zwei Stellen.
    static func amount(in lines: [String]) -> Double? {
        let keywords = ["summe", "gesamt", "total", "zu zahlen", "betrag", "endbetrag"]
        let regex = try? NSRegularExpression(pattern: #"(\d{1,3}(?:[.\s]\d{3})*|\d+)[,.](\d{2})(?!\d)"#)
        func amounts(_ line: String) -> [Double] {
            guard let regex else { return [] }
            return regex.matches(in: line, range: NSRange(line.startIndex..., in: line)).compactMap { match in
                guard let whole = Range(match.range(at: 1), in: line), let cents = Range(match.range(at: 2), in: line) else { return nil }
                let digits = line[whole].filter(\.isNumber)
                return Double("\(digits).\(line[cents])")
            }
        }
        for line in lines where keywords.contains(where: { line.lowercased().contains($0) }) {
            if let value = amounts(line).max(), value > 0 { return value }
        }
        return lines.flatMap(amounts).filter { $0 > 0 && $0 < 100_000 }.max()
    }
}

import UIKit
import Vision

/// Liest Kaufdatum und Betrag aus einem Beleg-Foto, nur auf dem iPhone (Texterkennung von Apple).
/// Das Belegfoto wird nicht übertragen. Ergebnis ist ein Vorschlag, den der Nutzer bestätigt.
enum ReceiptReader {
    struct Suggestion: Equatable {
        var date: Date?
        var amount: Double?
        /// Händler, meist in der ersten Zeile des Belegs.
        var merchant: String?
        var isEmpty: Bool { date == nil && amount == nil && merchant == nil }
    }

    /// Ein erkanntes Textstück mit seiner Lage im Bild (0 bis 1, y von unten wie bei Apple).
    struct Piece: Equatable {
        var text: String
        var x: Double
        var midY: Double
        var height: Double
    }

    static func read(_ image: UIImage) async -> Suggestion {
        guard let cg = image.cgImage else { return Suggestion() }
        let orientation = cgOrientation(image.imageOrientation)
        let pieces: [Piece] = await Task.detached(priority: .userInitiated) {
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            let supported = (try? request.supportedRecognitionLanguages()) ?? []
            let wanted = ["de-DE", "en-US", "fr-FR", "es-ES", "it-IT", "pt-BR", "nl-NL", "pl-PL"]
            let usable = wanted.filter { supported.contains($0) }
            if !usable.isEmpty { request.recognitionLanguages = usable }
            request.usesLanguageCorrection = false
            let handler = VNImageRequestHandler(cgImage: cg, orientation: orientation)
            guard (try? handler.perform([request])) != nil else { return [] }
            return (request.results ?? []).compactMap { found in
                guard let text = found.topCandidates(1).first?.string else { return nil }
                let box = found.boundingBox
                return Piece(text: text, x: Double(box.minX), midY: Double(box.midY), height: Double(box.height))
            }
        }.value
        return parse(lines: rows(pieces))
    }

    private static func cgOrientation(_ orientation: UIImage.Orientation) -> CGImagePropertyOrientation {
        switch orientation {
        case .up: return .up
        case .down: return .down
        case .left: return .left
        case .right: return .right
        case .upMirrored: return .upMirrored
        case .downMirrored: return .downMirrored
        case .leftMirrored: return .leftMirrored
        case .rightMirrored: return .rightMirrored
        @unknown default: return .up
        }
    }

    /// „Summe“ links und „668,99“ rechts sind für die Texterkennung zwei Stücke: was auf gleicher Höhe steht, wird eine Zeile.
    static func rows(_ pieces: [Piece]) -> [String] {
        var rows: [[Piece]] = []
        for piece in pieces.sorted(by: { $0.midY > $1.midY }) {
            if let first = rows.last?.first, abs(first.midY - piece.midY) < max(first.height, piece.height) * 0.5 {
                rows[rows.count - 1].append(piece)
            } else {
                rows.append([piece])
            }
        }
        return rows.map { row in row.sorted { $0.x < $1.x }.map(\.text).joined(separator: " ") }
    }

    /// Reine Textauswertung, getrennt testbar.
    static func parse(lines: [String], now: Date = .now) -> Suggestion {
        Suggestion(date: date(in: lines, now: now), amount: amount(in: lines), merchant: merchant(in: lines))
    }

    /// Händler: die erste der oberen Zeilen, die nach einem Namen aussieht (Buchstaben, kaum Ziffern, kein Belegwort).
    static func merchant(in lines: [String]) -> String? {
        let skip = ["rechnung", "beleg", "quittung", "kasse", "datum", "bon", "receipt", "invoice", "filiale", "tel", "www", "ust", "steuer",
                    "danke", "einkauf", "willkommen", "thank", "welcome", "facture", "reçu", "merci", "factura", "recibo", "gracias",
                    "fattura", "scontrino", "ricevuta", "grazie", "fatura", "obrigad", "factuur", "kassabon", "bedankt", "paragon", "faktura", "dziękuj"]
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

    /// Erstes plausibles Datum (TT.MM.JJJJ, TT.MM.JJ, TT/MM/JJJJ, TT-MM-JJJJ, JJJJ-MM-TT), nicht in der Zukunft.
    static func date(in lines: [String], now: Date = .now) -> Date? {
        let calendar = Calendar(identifier: .gregorian)
        let patterns = [
            #"(?<!\d)(\d{1,2})[./-](\d{1,2})[./-](\d{4})(?!\d)"#,
            #"(?<!\d)(\d{4})-(\d{2})-(\d{2})(?!\d)"#,
            #"(?<!\d)(\d{1,2})[./](\d{1,2})[./](\d{2})(?![\d.,])"#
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

    /// Betrag: die Endsumme, sonst der größte Betrag mit zwei Stellen hinter dem Komma.
    /// Gegeben, Rückgeld, Zwischensumme und Steuer sind nie der Kaufpreis.
    static func amount(in lines: [String]) -> Double? {
        let never = ["gegeben", "rückgeld", "zurück", "wechselgeld", "zwischensumme", "netto", "mwst", "ust", "steuer", "rabatt", "erspar",
                     "change", "cash", "subtotal", "sub-total", "sub total", "vat", "tax", "discount", "tendered",
                     "sous-total", "tva", "rendu", "remise", "subtotal", "iva", "cambio", "entregado", "descuento",
                     "subtotale", "imponibile", "resto", "contanti", "sconto", "troco", "desconto",
                     "subtotaal", "btw", "wisselgeld", "korting", "ptu", "reszta", "gotówka", "rabat"]
        let strong = ["zu zahlen", "gesamtbetrag", "endbetrag", "gesamt", "summe", "grand total", "amount due", "total", "à payer",
                      "a pagar", "da pagare", "totale", "te betalen", "totaal", "do zapłaty", "suma", "razem", "montant"]
        let weak = ["betrag", "amount", "importe", "importo", "valor", "bedrag", "kwota"]
        func words(_ line: String) -> String { line.lowercased() }
        func isNever(_ line: String) -> Bool {
            let lower = words(line)
            // "Summe inkl. MwSt" bleibt eine Endsumme; "davon MwSt" nicht.
            if strong.contains(where: { lower.contains($0) }), lower.contains("inkl") || lower.contains("incl") || lower.contains("ttc") { return false }
            let parts = Set(lower.split { !$0.isLetter && $0 != "-" }.map(String.init))
            return never.contains { word in word.count <= 4 ? parts.contains(word) : lower.contains(word) }
        }
        let usable = lines.filter { !isNever($0) }
        for group in [strong, weak] {
            // Die letzte passende Zeile steht unten auf dem Beleg und ist die Endsumme.
            for line in usable.reversed() where group.contains(where: { words(line).contains($0) }) {
                if let value = amounts(in: line).max(), value > 0 { return value }
            }
        }
        return usable.flatMap { amounts(in: $0) }.filter { $0 > 0 && $0 < 100_000 }.max()
    }

    /// Alle Beträge einer Zeile: "1.299,00", "1,299.00", "1 299,00" oder "649.99".
    static func amounts(in line: String) -> [Double] {
        let pattern = #"(?<![\d.,])(\d{1,3}(?:[.,\s'\u00A0\u202F]\d{3})+|\d+)[.,](\d{2})(?![\d.,]*\d)"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        return regex.matches(in: line, range: NSRange(line.startIndex..., in: line)).compactMap { match in
            guard let whole = Range(match.range(at: 1), in: line), let cents = Range(match.range(at: 2), in: line) else { return nil }
            return Double("\(line[whole].filter(\.isNumber)).\(line[cents])")
        }
    }
}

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
        /// Währung des Betrags. Habgut rechnet in Euro; anderes wird nie still zu Euro.
        var currency: ReceiptCurrency = .euro
        var isEmpty: Bool { date == nil && amount == nil && merchant == nil }
    }

    /// Ein erkanntes Textstück mit seiner Lage im Bild (0 bis 1, y von unten wie bei Apple).
    struct Piece: Equatable {
        var text: String
        var x: Double
        var midY: Double
        var height: Double
    }

    /// Alle Seiten zusammen: Bei langen Rechnungen steht die Summe erst auf der letzten.
    static func read(_ pages: [UIImage]) async -> Suggestion {
        var lines: [String] = []
        for page in pages { lines += await text(page) }
        return parse(lines: lines)
    }

    private static func text(_ image: UIImage) async -> [String] {
        guard let cg = image.cgImage else { return [] }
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
        return rows(pieces)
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
    static func parse(lines: [String], now: Date = .now, region: String? = Locale.current.region?.identifier) -> Suggestion {
        var out = Suggestion(date: date(in: lines, now: now), merchant: merchant(in: lines))
        // Stehen in der Summenzeile zwei Währungen, ist nicht sicher, welche Zahl zu welcher gehört: dann lieber kein Betrag.
        if let total = total(in: lines), let currency = ReceiptCurrency.of(total: total.line, value: total.value, all: lines, region: region) {
            out.amount = total.value
            out.currency = currency
        }
        return out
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
    static func amount(in lines: [String]) -> Double? { total(in: lines)?.value }

    /// Der Betrag und die Zeile, in der er steht.
    static func total(in lines: [String]) -> (value: Double, line: String)? {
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
                if let value = amounts(in: line).max(), value > 0 { return (value, line) }
            }
            // Ohne Cent, z. B. „499,- €“ oder „4 990 Kč“: nur in der Summenzeile und nur mit Strich oder Währung daneben.
            for line in usable.reversed() where group.contains(where: { words(line).contains($0) }) {
                if let value = wholeAmounts(in: line).max(), value > 0 { return (value, line) }
            }
        }
        var best: (value: Double, line: String)?
        for line in usable {
            for value in amounts(in: line) where value > 0 && value < 100_000 && value > (best?.value ?? 0) { best = (value, line) }
        }
        return best
    }

    static let amountPattern = #"(?<![\d.,])(\d{1,3}(?:[.,\s'’\u00A0\u202F]\d{3})+|\d+)[.,](\d{2})(?![\d.,]*\d)"#

    /// Beträge ohne Cent: „499,-“, „499,– €“, „4 990 Kč“, „CHF 95“.
    static func wholeAmounts(in line: String) -> [Double] {
        let number = #"(?<![\d.,])(\d{1,3}(?:[.,\s'’\u00A0\u202F]\d{3})+|\d+)"#
        let end = #"(?![.,]?\d)"#
        let mark = ReceiptCurrency.anyMark
        let patterns = [number + #"[.,]\s?[-–—]{1,2}"#, number + end + "\\s*" + mark + "(?!\\p{L})", "(?<!\\p{L})" + mark + "\\.?\\s*" + number + end]
        return patterns.flatMap { pattern -> [Double] in
            guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) else { return [] }
            return regex.matches(in: line, range: NSRange(line.startIndex..., in: line)).compactMap { match in
                Range(match.range(at: 1), in: line).flatMap { Double(line[$0].filter(\.isNumber)) }
            }
        }
    }

    /// Alle Beträge einer Zeile: "1.299,00", "1,299.00", "1 299,00", "1'299.00" oder "649.99".
    static func amounts(in line: String) -> [Double] {
        guard let regex = try? NSRegularExpression(pattern: amountPattern) else { return [] }
        return regex.matches(in: line, range: NSRange(line.startIndex..., in: line)).compactMap { match in
            guard let whole = Range(match.range(at: 1), in: line), let cents = Range(match.range(at: 2), in: line) else { return nil }
            return Double("\(line[whole].filter(\.isNumber)).\(line[cents])")
        }
    }
}

extension Item {
    /// Übernimmt, was der Nutzer vom Beleg bestätigt hat. Der Belegbetrag gilt für alle Stücke zusammen.
    /// Ein Betrag in fremder Währung bleibt in dieser Währung stehen; ein ungeklärter wird nicht übernommen.
    func take(_ found: ReceiptReader.Suggestion) {
        if let day = found.date { setPurchaseDate(ItemEditView.noon(day)) }
        if let amount = found.amount, amount > 0 {
            switch found.currency {
            case .euro:
                setReceiptTotal(amount)
                foreignPrice = nil
                foreignCurrency = nil
            case .foreign(let mark):
                foreignPrice = amount
                foreignCurrency = mark
            case .unknown:
                break
            }
        }
        if let merchant = found.merchant, !note.localizedCaseInsensitiveContains(merchant) {
            let line = T("edit.merchant.note", merchant)
            note = note.isEmpty ? line : "\(line)\n\(note)"
        }
    }
}

/// Währung eines Belegs, so wie sie dort steht.
enum ReceiptCurrency: Equatable {
    case euro
    /// Zeichen oder Kürzel vom Beleg, z. B. „zł“ oder „CHF“.
    case foreign(String)
    /// Auf dem Beleg steht keine, und das iPhone gehört nicht in ein Euro-Land: nachfragen.
    case unknown

    /// Länder und Gebiete, in denen mit Euro bezahlt wird.
    static let euroRegions: Set<String> = [
        "AT", "BE", "BG", "CY", "DE", "EE", "ES", "FI", "FR", "GR", "HR", "IE", "IT", "LT", "LU", "LV", "MT", "NL", "PT", "SI", "SK",
        "AD", "MC", "ME", "SM", "VA", "XK", "BL", "GF", "GP", "MF", "MQ", "PM", "RE", "YT"
    ]

    /// Zuerst zählt die Zeile mit der Summe, dann der ganze Beleg, dann das Land. nil: zwei Währungen in der Summenzeile.
    static func of(total: String, value: Double, all lines: [String], region: String?) -> ReceiptCurrency? {
        let here = marks(in: total, isTotal: true)
        if here.count > 1 { return nil }
        if let only = here.first { return make(only) }
        let everywhere = lines.reduce(into: Set<String>()) { $0.formUnion(marks(in: $1, isTotal: false)) }
        if everywhere.count > 1 { return .unknown }
        if let only = everywhere.first {
            // Die Währung steht nur bei anderen Beträgen: Ist einer davon höher als die Summe oder steht sie nur bei einem einzigen,
            // kann es eine Umrechnung sein („Betrag in EUR 102.50“ unter 95.00 Franken). Dann fragen.
            let beside = lines.filter { marks(in: $0, isTotal: false).contains(only) }.map(ReceiptReader.amounts(in:)).filter { !$0.isEmpty }
            let other = beside.flatMap { $0 }
            if !other.isEmpty, !other.contains(value), beside.count == 1 || other.contains(where: { $0 > value }) { return .unknown }
            return make(only)
        }
        return region.map(euroRegions.contains) == true ? .euro : .unknown
    }

    private static func make(_ mark: String) -> ReceiptCurrency { mark == "€" ? .euro : .foreign(mark) }

    /// Kürzel, die nie ein Wort sind.
    private static let codes = ["PLN": "zł", "CHF": "CHF", "USD": "USD", "GBP": "GBP", "CZK": "CZK", "SEK": "SEK", "NOK": "NOK", "DKK": "DKK",
                                "HUF": "HUF", "RON": "RON", "BGN": "BGN", "UAH": "UAH", "RSD": "RSD", "ISK": "ISK", "CAD": "CAD", "AUD": "AUD",
                                "JPY": "JPY", "CNY": "CNY"]
    private static let signs = ["zł": "zł", "£": "£", "$": "$", "₺": "₺", "¥": "¥", "₴": "₴", "₹": "₹"]
    /// Kurze Wörter, die nur direkt neben einem Betrag eine Währung sind.
    private static let besideAmount = ["zl": "zł", "kr": "kr", "kč": "Kč", "kc": "Kč", "ft": "Ft", "lei": "lei", "tl": "TL", "try": "TL", "лв": "лв"]

    /// Alle Zeichen und Kürzel für einen Betrag ohne Cent in der Summenzeile.
    static var anyMark: String {
        let all = ["€", "eur", "euro", "fr", "sfr"] + Array(codes.keys) + Array(signs.keys) + Array(besideAmount.keys)
        // Längere zuerst, sonst träfe „eur“ den Anfang von „euro“.
        return "(?:" + all.sorted { ($0.count, $0) > ($1.count, $1) }.map(NSRegularExpression.escapedPattern(for:)).joined(separator: "|") + ")"
    }

    /// - Parameter isTotal: Nur in der Summenzeile heißt „Fr.“ Franken; sonst ist es eher ein Freitag.
    static func marks(in line: String, isTotal: Bool) -> Set<String> {
        var found: Set<String> = []
        if line.contains("€") || has(#"(?i)(?<!\p{L})(eur|euro)(?!\p{L})"#, line) { found.insert("€") }
        for (code, mark) in codes where has("(?<!\\p{L})\(code)(?!\\p{L})", line) { found.insert(mark) }
        for (sign, mark) in signs where line.lowercased().contains(sign) { found.insert(mark) }
        var words = besideAmount
        if isTotal {
            words["fr"] = "CHF"
            words["sfr"] = "CHF"
        }
        let amount = ReceiptReader.amountPattern
        for (word, mark) in words {
            let before = "(?i)(?<!\\p{L})\(word)\\.?\\s*\(amount)"
            let after = "(?i)\(amount)\\s*\(word)(?!\\p{L})"
            // In der Summenzeile auch neben einem Betrag ohne Cent.
            let whole = isTotal && (has("(?i)(?<!\\p{L})\(word)\\.?\\s*\\d", line) || has("(?i)\\d(?:[.,]\\s?[-–—]{1,2})?\\s*\(word)(?!\\p{L})", line))
            if whole || has(before, line) || has(after, line) { found.insert(mark) }
        }
        return found
    }

    private static func has(_ pattern: String, _ text: String) -> Bool { text.range(of: pattern, options: .regularExpression) != nil }
}

import Foundation
import PhotoCore

/// Sammlung als Tabelle für Excel und Numbers (auch ohne Abo). Je Stück mit Herkunft, Stand und Beleg des Preises.
enum CollectionExport {
    static func csv(cards: [CollectedCard], coins: [CollectedCoin] = [], locale: Locale = AppLang.locale) -> String {
        let header = [T("csv.name"), T("csv.game"), T("csv.set"), T("csv.number"), T("csv.variant"), T("csv.language"),
                      T("csv.condition"), T("csv.quantity"), T("csv.value"), T("csv.paid"), T("csv.currency"),
                      T("csv.basis"), T("csv.source"), T("csv.asOf"), T("csv.proof")]
        var lines = [header.map(field).joined(separator: ";")]
        for card in cards {
            let analysis = card.analysis
            let price = proof(card.priceBasis, search: analysis.flatMap { Valuation.soldItemsURL($0) })
            let paid = card.purchasePrice > 0 ? number(card.purchasePrice, locale) : ""
            let row: [String] = [
                card.name, card.gameKind.title, card.setName, card.number,
                analysis?.card.variant ?? "", analysis?.card.language ?? "", analysis?.condition.short ?? "", String(card.pieces),
                card.priceBasis.unit.map { number($0, locale) } ?? "", paid, card.currencyCode,
                card.priceBasis.kindTitle, price.source, price.asOf, price.link
            ]
            lines.append(row.map(field).joined(separator: ";"))
        }
        for coin in coins {
            let facts = coin.analysis?.coin
            let price = proof(coin.priceBasis, search: coin.analysis.flatMap { CoinValuation.soldItemsURL($0) })
            let issue = [facts?.year ?? coin.year, facts?.mintMark ?? ""].filter { !$0.isEmpty }.joined(separator: " ")
            let row: [String] = [
                coin.name, T("kind.coin"), facts?.country ?? coin.country, issue,
                facts?.variant ?? "", "", coin.analysis?.condition.title ?? "", String(coin.pieces),
                coin.priceBasis.unit.map { number($0, locale) } ?? "", "", coin.currencyCode,
                coin.priceBasis.kindTitle, price.source, price.asOf, price.link
            ]
            lines.append(row.map(field).joined(separator: ";"))
        }
        return lines.joined(separator: "\r\n")
    }

    /// Datei zum Teilen, mit Kennung am Anfang, damit Excel Umlaute richtig zeigt.
    static func file(cards: [CollectedCard], coins: [CollectedCoin]) -> URL? {
        let url = folder.appendingPathComponent(T("csv.file") + ".csv")
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try Data(("\u{FEFF}" + TableRegion.adapted(csv(cards: cards, coins: coins))).utf8).write(to: url, options: [.atomic, .completeFileProtection])
            return url
        } catch {
            return nil
        }
    }

    static func removeFiles() { try? FileManager.default.removeItem(at: folder) }

    private static var folder: URL { FileManager.default.temporaryDirectory.appendingPathComponent("export", isDirectory: true) }

    /// Komma oder Punkt wie in der Sprache des Nutzers: Excel liest „1.50“ auf Deutsch sonst als Datum.
    private static func number(_ value: Double, _ locale: Locale) -> String {
        value.formatted(.number.precision(.fractionLength(2)).grouping(.never).locale(locale))
    }

    private static func field(_ text: String) -> String {
        // Beginnt ein Text wie eine Formel, bekommt er ein Hochkomma, sonst würde Excel ihn ausrechnen.
        let safe = ["=", "+", "-", "@"].contains(where: { text.hasPrefix($0) }) ? "'" + text : text
        let cleaned = safe.replacingOccurrences(of: "\"", with: "\"\"")
        let needsQuotes = cleaned.contains(";") || cleaned.contains("\"") || cleaned.contains(where: \.isNewline)
        return needsQuotes ? "\"\(cleaned)\"" : cleaned
    }

    private static func proof(_ basis: Valuation.PriceBasis, search: URL?) -> (source: String, asOf: String, link: String) {
        let day = Date.ISO8601FormatStyle(timeZone: .current).year().month().day()
        switch basis {
        case .market(_, let quote):
            return (quote.source, (quote.asOf ?? quote.fetchedAt).formatted(day), quote.link?.absoluteString ?? "")
        case .own(_, let date): return ("", date.formatted(day), "")
        case .unknown: return ("", "", search?.absoluteString ?? "")
        case .open: return ("", "", "")
        }
    }
}

import Foundation
import SwiftData

/// Ein Messpunkt der Preistreppe (SOLL.md P4). Woher der Preis kam, steht dabei, damit der Nutzer Fehler erkennt (P7).
struct PriceMark: Codable, Hashable, Identifiable {
    enum Source: String, Codable {
        case web, photo, manual
        var label: String {
            switch self {
            case .web: return T("source.web")
            case .photo: return T("source.photo")
            case .manual: return T("source.manual")
            }
        }
    }
    var id = UUID()
    var date: Date
    var price: Double
    var source: Source
}

/// Ein bewachtes Produkt (SOLL.md P1–P6). Alles nur auf dem iPhone (SwiftData).
@Model
final class Watch {
    var uuid: UUID = UUID()
    var title: String = ""
    /// Laden oder Shop als Text (Domain oder Name), nie ein Logo.
    var shop: String = ""
    var urlString: String = ""
    var currency: String = "EUR"
    var targetPrice: Double?
    var createdAt: Date = Date()
    var marks: [PriceMark] = []
    var lastCheck: Date?
    var lastError: String = ""
    /// Zuletzt gemeldeter Preis, damit derselbe Treffer nicht zweimal meldet.
    var notifiedPrice: Double?
    // Nachkauf-Wache (P6)
    var purchasedAt: Date?
    var purchasePrice: Double?
    var deadline: Date?
    var archived: Bool = false

    init(title: String, shop: String, urlString: String = "", currency: String = "EUR", price: Double?,
         source: PriceMark.Source, targetPrice: Double? = nil, now: Date = Date()) {
        self.uuid = UUID()
        self.title = title
        self.shop = shop
        self.urlString = urlString
        self.currency = currency
        self.createdAt = now
        if let price { marks = [PriceMark(date: now, price: price, source: source)] }
        self.targetPrice = targetPrice ?? price.map(PriceRules.suggestedTarget)
    }

    var url: URL? { PriceRules.normalizedURL(urlString) }
    var sortedMarks: [PriceMark] { marks.sorted { $0.date < $1.date } }
    var current: Double? { sortedMarks.last?.price }
    var lowest: Double? { marks.map(\.price).min() }
    var isPurchased: Bool { purchasedAt != nil }
    var displayShop: String { shop.isEmpty ? (url?.host().map(PriceRules.shortHost) ?? "") : shop }

    /// Vorletzter zu letzter Preis: fällt, steigt oder gleich.
    var trend: PriceRules.Trend {
        let m = sortedMarks
        guard m.count >= 2 else { return .flat }
        return PriceRules.trend(from: m[m.count - 2].price, to: m[m.count - 1].price)
    }

    func add(price: Double, source: PriceMark.Source, at date: Date = Date()) {
        marks.append(PriceMark(date: date, price: price, source: source))
        if marks.count > 400 { marks = Array(sortedMarks.suffix(400)) }
    }
}

/// Regeln ohne Seiteneffekte (testbar).
enum PriceRules {
    enum Trend: Equatable { case down, up, flat }

    /// Gratis-Wachen ohne Abo (SOLL.md 8).
    static let freeWatches = 3
    /// Standard-Frist der Nachkauf-Wache in Tagen (14 Tage Widerruf im Online-Handel).
    static let defaultDeadlineDays = 14
    /// Kein Abruf derselben Seite öfter als einmal pro Stunde (SOLL.md 10, Annahme).
    static let minInterval: TimeInterval = 3600

    static func canAdd(activeCount: Int, hasAccess: Bool) -> Bool { hasAccess || activeCount < freeWatches }

    /// Vorschlag für den Wunschpreis: 10 % unter dem aktuellen Preis, auf ganze Euro abgerundet (bei kleinen Preisen auf 10 Cent).
    static func suggestedTarget(_ price: Double) -> Double {
        let raw = price * 0.9
        return raw >= 20 ? raw.rounded(.down) : (raw * 10).rounded(.down) / 10
    }

    static func trend(from a: Double, to b: Double) -> Trend {
        if b < a - 0.004 { return .down }
        if b > a + 0.004 { return .up }
        return .flat
    }

    /// Wie weit der Preis noch über dem Wunschpreis liegt (0 = erreicht). `nil` ohne Preis oder Ziel.
    static func gap(current: Double?, target: Double?) -> Double? {
        guard let current, let target else { return nil }
        return max(0, current - target)
    }

    /// Anteil für die Pegellatte: 1 = am Ziel, 0 = mindestens 50 % über dem Ziel.
    static func fill(current: Double?, target: Double?) -> Double {
        guard let current, let target, target > 0 else { return 0 }
        if current <= target { return 1 }
        let over = (current - target) / target
        return max(0, min(1, 1 - over / 0.5))
    }

    enum Alert: Equatable {
        case reached(price: Double)
        case droppedAfterPurchase(price: Double, saving: Double)
    }

    /// Soll gemeldet werden? Nur bei neuem, niedrigerem Preis als beim letzten Treffer.
    static func alert(for watch: Watch, newPrice: Double, now: Date = Date()) -> Alert? {
        if let last = watch.notifiedPrice, newPrice >= last - 0.004 { return nil }
        if watch.isPurchased {
            guard let paid = watch.purchasePrice, newPrice < paid - 0.004 else { return nil }
            if let deadline = watch.deadline, now > deadline { return nil }
            return .droppedAfterPurchase(price: newPrice, saving: paid - newPrice)
        }
        guard let target = watch.targetPrice, newPrice <= target + 0.004 else { return nil }
        return .reached(price: newPrice)
    }

    /// Verbleibende ganze Tage bis zur Frist (0 = heute, negativ = vorbei).
    static func daysLeft(until deadline: Date, now: Date = Date(), calendar: Calendar = .current) -> Int {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: deadline)).day ?? 0
    }

    static func isDue(lastCheck: Date?, now: Date = Date()) -> Bool {
        guard let lastCheck else { return true }
        return now.timeIntervalSince(lastCheck) >= minInterval
    }

    /// Link aus der Eingabe (auch ohne https://, auch aus geteiltem Text mit Link darin).
    static func normalizedURL(_ text: String) -> URL? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        if let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue),
           let match = detector.firstMatch(in: trimmed, range: NSRange(trimmed.startIndex..., in: trimmed)),
           let url = match.url, let scheme = url.scheme?.lowercased(), scheme == "https" || scheme == "http" {
            return url
        }
        return nil
    }

    /// Fehlertext zur letzten Prüfung.
    static func errorText(_ code: String) -> String {
        switch code {
        case "noPrice": return T("status.error.noPrice")
        case "blocked": return T("status.error.blocked")
        default: return T("status.error.network")
        }
    }

    /// „www.mediamarkt.de“ → „mediamarkt.de“.
    static func shortHost(_ host: String) -> String {
        host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
    }
}

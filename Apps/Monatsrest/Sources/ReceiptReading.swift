import Foundation

/// Antwort des Proxy-Rezepts `receipt` (Kassenbon lesen). Wird nie ohne Bestätigung gebucht.
struct ReceiptReading: Decodable, Sendable {
    struct Item: Decodable, Sendable {
        var text: String
        var amount: Double
        var category: String
    }

    var is_receipt: Bool
    var merchant: String
    var date: String
    var total: Double
    var currency: String
    var payment: String
    var category: String
    var items: [Item]
    var unreadable: [String]
    var confidence: String
    var note: String

    static let recipeID = "receipt"

    /// Lesbarer Kurzwert, ob der Nutzer genau hinsehen sollte.
    var needsCheck: Bool { confidence != "high" || !unreadable.isEmpty }

    /// Datum vom Bon, sonst heute (nie in der Zukunft).
    func purchaseDate(now: Date = Date()) -> Date {
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "en_US_POSIX")
        fmt.dateFormat = "yyyy-MM-dd"
        guard let parsed = fmt.date(from: date) else { return now }
        let noon = Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: parsed) ?? parsed
        return noon > now ? now : noon
    }

    /// Vorschlag für die Buchung (der Nutzer prüft und bestätigt).
    func draft(now: Date = Date()) -> Entry {
        Entry(
            amount: Decimal(total).cents,
            category: Category(receipt: category),
            date: purchaseDate(now: now),
            merchant: merchant,
            source: .receipt,
            items: items.map { ReceiptItem(text: $0.text, amount: Decimal($0.amount).cents, category: Category(receipt: $0.category)) }
        )
    }
}

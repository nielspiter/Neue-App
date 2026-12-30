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

    /// Der Tag, wie er auf dem Bon steht, mittags; `nil`, wenn er nicht lesbar ist.
    private var printedDay: Date? {
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "en_US_POSIX")
        fmt.calendar = .app
        fmt.dateFormat = "yyyy-MM-dd"
        return fmt.date(from: date)?.noon()
    }

    /// Datum vom Bon, sonst heute (nie in der Zukunft).
    func purchaseDate(now: Date = Date()) -> Date {
        guard let noon = printedDay else { return now }
        return noon > now ? now : noon
    }

    /// `false`: Statt des Tages vom Bon steht heute da, weil er fehlt oder in der Zukunft läge. Dann bitte prüfen.
    func isDateSure(now: Date = Date()) -> Bool {
        guard let noon = printedDay else { return false }
        return Calendar.app.startOfDay(for: noon) <= Calendar.app.startOfDay(for: now)
    }

    /// Währung auf dem Bon, wenn es eine andere ist als `code`; `nil` auch, wenn keine erkannt wurde.
    func otherCurrency(than code: String) -> String? {
        let printed = currency.trimmed.uppercased()
        guard printed.count == 3, printed.allSatisfy(\.isLetter), printed != code else { return nil }
        return printed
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

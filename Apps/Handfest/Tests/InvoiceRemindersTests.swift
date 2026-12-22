import XCTest
import PhotoCore
@testable import Handfest

final class InvoiceRemindersTests: XCTestCase {
    private func date(_ y: Int, _ m: Int, _ d: Int) -> Date {
        var c = DateComponents(); c.year = y; c.month = m; c.day = d; c.hour = 12
        return Calendar(identifier: .gregorian).date(from: c)!
    }

    private func invoice(_ number: String) -> BillingDocument {
        var d = BillingDocument(kind: .invoice, number: number, issueDate: date(2026, 12, 14))
        d.dueDate = date(2026, 12, 28)
        d.customer = Party(name: "Hausverwaltung Berg")
        d.items = [LineItem(title: "Anfahrt", unitPriceCents: 3_500)]
        return d
    }

    func testDueRemindersOnlyForSentOpenInvoices() {
        var sent = invoice("RE-2026-014"); sent.sentAt = date(2026, 12, 14)
        let draft = invoice("RE-2026-099")
        var paid = invoice("RE-2026-098"); paid.sentAt = date(2026, 12, 14)
        paid.payments = [Payment(date: date(2026, 12, 15), amountCents: paid.totals.grossCents)]
        let items = InvoiceReminders.items(from: [sent, draft, paid])
        XCTAssertEqual(items.count, 1)
        XCTAssertTrue(items[0].text.contains("RE-2026-014"))
        XCTAssertFalse(items[0].text.contains("Berg"))
    }

    /// Prüfbericht P5: Weder die stornierte Rechnung noch die Stornorechnung wird angemahnt.
    @MainActor
    func testNoReminderForCancelledInvoiceOrItsStorno() throws {
        let store = BillingStore(fileURL: nil)
        let doc = invoice("RE-2026-014")
        store.save(doc)
        store.markSent(doc.id, date: date(2026, 12, 14))
        XCTAssertEqual(InvoiceReminders.items(from: store.documents).count, 1)
        let storno = try XCTUnwrap(store.cancel(doc.id, date: date(2026, 12, 15)))
        store.markSent(storno.id, date: date(2026, 12, 15))
        XCTAssertTrue(InvoiceReminders.items(from: store.documents).isEmpty)
    }
}

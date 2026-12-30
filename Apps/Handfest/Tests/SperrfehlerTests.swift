import XCTest
@testable import Handfest

/// Sperrfehler aus FREIGABE.md Nr. 2 (Soll P1–P8): was nie passieren darf, kostenlos mit Tests abgesichert.
@MainActor
final class SperrfehlerTests: XCTestCase {
    private func date(_ y: Int, _ m: Int, _ d: Int) -> Date {
        var c = DateComponents(); c.year = y; c.month = m; c.day = d; c.hour = 12
        return Calendar.current.date(from: c)!
    }

    private func sentInvoice(in store: BillingStore, suggestion: Bool = true) -> BillingDocument {
        var doc = store.draft(.invoice, date: date(2026, 12, 1))
        doc.customer = Party(name: "Familie Weber", street: "Ring 2", postcode: "34117", city: "Kassel")
        doc.dueDate = date(2026, 12, 15)
        doc.items = [LineItem(title: "Arbeitsstunde", quantityMilli: 2_000, unit: .hour, unitPriceCents: 5_000)]
        if suggestion { doc.items.append(LineItem(title: "KI-Vorschlag", unitPriceCents: 50_000, isSuggestion: true)) }
        store.save(doc)
        store.markSent(doc.id, date: date(2026, 12, 1))
        return store.document(doc.id)!
    }

    /// Ein unbestätigter Vorschlag landet nie in der CSV für den Steuerberater.
    func testSuggestionNeverInCSV() {
        let store = BillingStore(fileURL: nil)
        let doc = sentInvoice(in: store)
        let csv = CSVExport.invoices(store.documents, year: 2026)
        XCTAssertTrue(csv.contains(Money.germanText(10_000)), "nur die bestätigte Position (100 € netto)")
        XCTAssertFalse(csv.contains(Money.germanText(60_000)), "Vorschlag darf die Summe nicht erhöhen")
        XCTAssertFalse(csv.contains("KI-Vorschlag"))
        XCTAssertEqual(doc.totals.taxBasisCents, 10_000)
    }

    /// Die Stornorechnung übernimmt nur bestätigte Positionen und hebt genau den Rechnungsbetrag auf.
    func testStornoNeverCopiesSuggestions() throws {
        let store = BillingStore(fileURL: nil)
        var company = store.company
        company.party.name = "Malerbetrieb Kraus"
        company.iban = "DE02 1203 0000 0000 2020 51"
        store.saveCompany(company)
        let doc = sentInvoice(in: store)
        XCTAssertNotNil(GiroCode.payload(for: doc, company: store.company), "Original hat einen Zahlcode")
        let storno = try XCTUnwrap(store.cancel(doc.id, date: date(2026, 12, 3)))
        XCTAssertFalse(storno.items.contains { $0.isSuggestion })
        XCTAssertEqual(storno.totals.grossCents, doc.totals.grossCents)
        XCTAssertNil(GiroCode.payload(for: storno, company: store.company), "Storno ohne Zahlcode")
    }

    /// Nummern bleiben einmalig, auch nach Storno und Löschen.
    func testNumbersStayUniqueAfterCancelAndDelete() throws {
        let store = BillingStore(fileURL: nil)
        let first = sentInvoice(in: store, suggestion: false)
        let storno = try XCTUnwrap(store.cancel(first.id, date: date(2026, 12, 3)))
        let draft = store.draft(.invoice, date: date(2026, 12, 4))
        store.save(draft)
        store.delete(draft.id)
        store.delete(first.id)
        let next = store.nextNumber(for: .invoice, date: date(2026, 12, 5))
        XCTAssertNotEqual(next, first.number)
        XCTAssertNotEqual(next, storno.number)
        let numbers = store.documents.map(\.number)
        XCTAssertEqual(Set(numbers).count, numbers.count)
    }

    /// Kleinunternehmer: nie Umsatzsteuer, weder in der Summe noch in der E-Rechnung.
    func testSmallBusinessNeverChargesVAT() {
        let store = BillingStore(fileURL: nil)
        var company = store.company
        company.isSmallBusiness = true
        store.saveCompany(company)
        let doc = sentInvoice(in: store, suggestion: false)
        XCTAssertEqual(doc.totals.taxCents, 0)
        XCTAssertEqual(doc.totals.grossCents, doc.totals.taxBasisCents)
        let xml = XRechnungCII.xml(for: doc, company: store.company)
        XCTAssertFalse(xml.contains("<ram:CategoryCode>S</ram:CategoryCode>"))
        XCTAssertFalse(xml.contains("RateApplicablePercent>19"))
        XCTAssertFalse(xml.contains("RateApplicablePercent>7"))
    }

    /// Gemischte Steuersätze mit Rabatt und Teilzahlung: Summen gehen auf den Cent auf.
    func testMixedRatesWithDiscountAndPartPaymentAddUp() {
        let items = [
            LineItem(title: "Arbeit", quantityMilli: 3_500, unit: .hour, unitPriceCents: 5_900),
            LineItem(title: "Material", quantityMilli: 1_000, unit: .piece, unitPriceCents: 12_345),
            LineItem(title: "Fachbuch", quantityMilli: 1_000, unit: .piece, unitPriceCents: 2_999, tax: .reduced)
        ]
        let t = Totals(items: items, discountBasisPoints: 300, prepaidCents: 10_000)
        XCTAssertEqual(t.lineNetCents, 20_650 + 12_345 + 2_999)
        XCTAssertEqual(t.breakdown.reduce(0) { $0 + $1.basisCents }, t.taxBasisCents)
        XCTAssertEqual(t.breakdown.reduce(0) { $0 + $1.taxCents }, t.taxCents)
        XCTAssertEqual(t.grossCents, t.taxBasisCents + t.taxCents)
        XCTAssertEqual(t.dueCents, t.grossCents - 10_000)
        XCTAssertEqual(t.breakdown.count, 2)
    }

    /// Nur ein wirklich leeres neues Dokument verschwindet beim Verlassen; wer mit Notiz, Fotos oder Bestellnummer anfängt, behält es.
    func testOnlyUntouchedDraftIsDiscarded() {
        let store = BillingStore(fileURL: nil)
        let fresh = store.draft(.invoice, date: date(2026, 12, 1))
        XCTAssertTrue(fresh.isUntouchedDraft)

        var noted = fresh
        noted.note = "Bad im Obergeschoss, Schlüssel beim Nachbarn"
        XCTAssertFalse(noted.isUntouchedDraft)
        var photographed = fresh
        photographed.photoFileNames = ["foto-1.jpg"]
        XCTAssertFalse(photographed.isUntouchedDraft)
        var signed = fresh
        signed.hasSignature = true
        XCTAssertFalse(signed.isUntouchedDraft)
        var referenced = fresh
        referenced.buyerReference = "B-4711"
        XCTAssertFalse(referenced.isUntouchedDraft)

        // Der Hinweis für Kleinunternehmer kommt von der App und ist keine Eingabe.
        var company = store.company
        company.isSmallBusiness = true
        store.saveCompany(company)
        let small = store.draft(.invoice, date: date(2026, 12, 1))
        XCTAssertFalse(small.note.isEmpty)
        XCTAssertTrue(small.isUntouchedDraft)
    }
}

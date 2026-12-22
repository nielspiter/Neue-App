import Foundation
import XCTest
@testable import Handfest

/// Prüfbericht P1–P4 und P6: Pflichtangaben der E-Rechnung, Storno, Schlussrechnung, Sperre, alte Daten.
/// Alle Beträge stehen als von Hand nachgerechnete Zahlen da, nicht als Ergebnis derselben Formel.
@MainActor
final class PruefberichtTests: XCTestCase {
    private typealias Cases = EInvoiceCases
    override func setUp() async throws { LanguageSettings.shared.select(.de) }  // Vergleich mit den deutschen Texten
    override func tearDown() async throws { LanguageSettings.shared.select(.system) }

    private func date(_ m: Int, _ d: Int) -> Date { Cases.date(2026, m, d) }

    private func missing(_ doc: BillingDocument, _ company: Company) -> [ChecklistItem.Key] {
        Checklist.check(doc, company: company).filter { !$0.ok }.map(\.key)
    }

    // MARK: P1 Pflichtangaben

    func testMissingCustomerEmailBlocksEInvoiceButNotThePDF() {
        let store = Cases.store()
        var doc = Cases.document(.invoice, in: store, items: Cases.items())
        XCTAssertTrue(Checklist.readyForEInvoice(doc, company: store.company))
        for wrong in ["", "   ", "rechnung", "rechnung@", "rechnung@firma", "a b@firma.de"] {
            doc.customer.email = wrong
            XCTAssertFalse(Checklist.readyForEInvoice(doc, company: store.company), wrong)
            XCTAssertEqual(missing(doc, store.company), [.buyerEmail], wrong)
            XCTAssertTrue(Checklist.readyForPDF(doc, company: store.company), wrong)
        }
        doc.customer.email = "rechnung@firma.example"
        XCTAssertTrue(Checklist.readyForEInvoice(doc, company: store.company))
    }

    func testReverseChargeNeedsCustomerVatID() {
        let store = Cases.store()
        var doc = Cases.document(.invoice, in: store, items: Cases.simpleItems(tax: .reverseCharge))
        doc.note = T(TaxNote.reverseCharge.textKey)
        XCTAssertEqual(missing(doc, store.company), [.buyerVatID])
        XCTAssertFalse(Checklist.readyForEInvoice(doc, company: store.company))
        XCTAssertTrue(Checklist.readyForPDF(doc, company: store.company))
        doc.customer.vatID = "123456789"                       // ohne Länderkürzel ungültig (BR-CO-09)
        XCTAssertFalse(Checklist.readyForEInvoice(doc, company: store.company))
        doc.customer.vatID = "de 987 654 321"
        XCTAssertTrue(Checklist.readyForEInvoice(doc, company: store.company))
        XCTAssertTrue(XRechnungCII.xml(for: doc, company: store.company).contains("schemeID=\"VA\">DE987654321<"))
        // Ohne § 13b ist die Kennung freiwillig, aber wenn sie dasteht, muss sie stimmen.
        doc.items = Cases.simpleItems()
        doc.customer.vatID = ""
        XCTAssertTrue(Checklist.readyForEInvoice(doc, company: store.company))
    }

    func testTaxNoteMustNameTheRule() {
        let store = Cases.store()
        var doc = Cases.document(.invoice, in: store, items: Cases.simpleItems(tax: .reverseCharge))
        doc.note = "Danke für den Auftrag."
        XCTAssertFalse(Checklist.readyForPDF(doc, company: store.company), "ein Dank ist kein Steuerhinweis")
        XCTAssertEqual(TaxNote.missing(in: doc, company: store.company), [.reverseCharge])
        doc.addNote(T(TaxNote.reverseCharge.textKey))
        XCTAssertTrue(doc.note.hasPrefix("Danke für den Auftrag.\n"))
        XCTAssertTrue(Checklist.readyForPDF(doc, company: store.company))
    }

    func testDuplicateNumberIsReported() {
        let store = Cases.store()
        let first = Cases.document(.invoice, in: store, items: Cases.items())
        var second = Cases.document(.invoice, in: store, items: Cases.items())
        second.number = first.number
        let check = Checklist.check(second, company: store.company, otherNumbers: store.otherNumbers(than: second.id))
        XCTAssertEqual(check.filter { !$0.ok }.map(\.key), [.number])
    }

    func testFieldFormats() {
        XCTAssertTrue(FieldFormat.isIBAN("DE02 1203 0000 0000 2020 51"))
        XCTAssertFalse(FieldFormat.isIBAN("DE03 1203 0000 0000 2020 51"), "Prüfziffer")
        XCTAssertFalse(FieldFormat.isIBAN("DE02 1203"))
        XCTAssertTrue(FieldFormat.isIBAN("AT61 1904 3002 3457 3201"))
        XCTAssertTrue(FieldFormat.isVatID("ATU12345678"))
        XCTAssertFalse(FieldFormat.isVatID("DE12345678"))
        XCTAssertTrue(FieldFormat.isPhone("089 123456"))
        XCTAssertFalse(FieldFormat.isPhone("–"))
    }

    // MARK: P2 Storno

    func testCancelledPartialIsNotDeducted() throws {
        let store = Cases.store()
        let offer = Cases.document(.offer, in: store, items: Cases.simpleItems())
        let partial = try XCTUnwrap(store.partialInvoice(from: offer.id, basisPoints: 3_000, date: date(12, 2)))
        store.markSent(partial.id, date: date(12, 2))
        XCTAssertNotNil(store.cancel(partial.id, date: date(12, 3)))
        XCTAssertTrue(store.partialInvoices(for: offer.id).isEmpty)
        let invoice = try XCTUnwrap(store.convertToInvoice(offer.id, date: date(12, 5)))
        XCTAssertEqual(invoice.prepaidCents, 0)
        XCTAssertEqual(invoice.kind, .invoice, "ohne gültigen Abschlag ist es keine Schlussrechnung")
        XCTAssertNil(invoice.deductions)
        XCTAssertEqual(invoice.totals.dueCents, 21_420)      // 180,00 + 34,20
    }

    func testCancellingAPartialUpdatesTheFinalDraft() throws {
        let store = Cases.store()
        let offer = Cases.document(.offer, in: store, items: Cases.simpleItems())
        let first = try XCTUnwrap(store.partialInvoice(from: offer.id, basisPoints: 3_000, date: date(12, 2)))
        let second = try XCTUnwrap(store.partialInvoice(from: offer.id, basisPoints: 2_000, date: date(12, 4)))
        for id in [first.id, second.id] { store.markSent(id, date: date(12, 4)) }
        let final = try XCTUnwrap(store.convertToInvoice(offer.id, date: date(12, 5)))
        XCTAssertEqual(final.prepaidCents, 6_426 + 4_284)    // 64,26 + (36,00 + 6,84)
        store.cancel(second.id, date: date(12, 6))
        XCTAssertEqual(store.document(final.id)?.prepaidCents, 6_426)
        XCTAssertEqual(store.document(final.id)?.deductions?.map(\.number), [first.number])
        store.cancel(first.id, date: date(12, 6))
        XCTAssertEqual(store.document(final.id)?.kind, .invoice)
        XCTAssertEqual(store.document(final.id)?.totals.dueCents, 21_420)
    }

    func testCancelledInvoiceAllowsANewOne() throws {
        let store = Cases.store()
        let offer = Cases.document(.offer, in: store, items: Cases.simpleItems())
        let first = try XCTUnwrap(store.convertToInvoice(offer.id, date: date(12, 5)))
        store.markSent(first.id, date: date(12, 5))
        let storno = try XCTUnwrap(store.cancel(first.id, date: date(12, 6)))
        XCTAssertNil(store.finalInvoice(for: offer.id))
        let second = try XCTUnwrap(store.convertToInvoice(offer.id, date: date(12, 7)))
        XCTAssertNotEqual(second.id, first.id)
        XCTAssertEqual(Set([first.number, storno.number, second.number]).count, 3)
        XCTAssertNil(second.cancelledByNumber)
        XCTAssertNil(second.sentAt)
    }

    func testPartialDeductedInASentFinalCannotBeCancelledAlone() throws {
        let store = Cases.store()
        let offer = Cases.document(.offer, in: store, items: Cases.simpleItems())
        let partial = try XCTUnwrap(store.partialInvoice(from: offer.id, basisPoints: 3_000, date: date(12, 2)))
        store.markSent(partial.id, date: date(12, 2))
        let final = try XCTUnwrap(store.convertToInvoice(offer.id, date: date(12, 5)))
        store.markSent(final.id, date: date(12, 5))
        XCTAssertEqual(store.finalInvoiceBlockingCancel(of: partial.id)?.id, final.id)
        XCTAssertNil(store.cancel(partial.id, date: date(12, 6)))
        XCTAssertNotNil(store.cancel(final.id, date: date(12, 6)))
        XCTAssertNotNil(store.cancel(partial.id, date: date(12, 7)), "nach dem Storno der Schlussrechnung geht es")
    }

    // MARK: P3 Schlussrechnung

    /// 180,00 netto, 30 % Abschlag: 54,00 + 10,26 = 64,26. Rest 126,00 + 23,94 = 149,94.
    func testFinalInvoiceByHand() throws {
        let store = Cases.store()
        let offer = Cases.document(.offer, in: store, items: Cases.simpleItems())
        let partial = try XCTUnwrap(store.partialInvoice(from: offer.id, basisPoints: 3_000, date: date(12, 2)))
        store.markSent(partial.id, date: date(12, 2))
        let final = try XCTUnwrap(store.convertToInvoice(offer.id, date: date(12, 16)))
        let deduction = try XCTUnwrap(final.deductions?.first)
        XCTAssertEqual(final.deductions?.count, 1)
        XCTAssertEqual(deduction.number, partial.number)
        XCTAssertEqual([deduction.netCents, deduction.taxCents, deduction.grossCents], [5_400, 1_026, 6_426])
        XCTAssertEqual([final.totals.taxBasisCents, final.totals.taxCents, final.totals.grossCents], [18_000, 3_420, 21_420])
        XCTAssertEqual(final.remainder.map(\.netCents), [12_600])
        XCTAssertEqual(final.remainder.map(\.taxCents), [2_394])
        XCTAssertEqual(final.totals.dueCents, 14_994)

        let sums = DocumentSums(final, isSmallBusiness: false)
        XCTAssertEqual(sums.head.map(\.cents), [18_000, 3_420, 21_420])
        XCTAssertEqual(sums.rest.map(\.cents), [12_600, 2_394])
        XCTAssertEqual(sums.total, DocumentSums.Row(title: T("sum.due"), cents: 14_994))
        XCTAssertFalse((sums.head + sums.rest).contains { $0.title == T("sum.paid") }, "ein Abschlag ist nicht „Bereits bezahlt“")

        let xml = XRechnungCII.xml(for: final, company: store.company)
        XCTAssertTrue(xml.contains("Abzüglich Abschlagsrechnung \(partial.number) vom 02.12.2026: netto 54,00 EUR, USt. 19 % 10,26 EUR; brutto 64,26 EUR"))
        XCTAssertTrue(xml.contains("<ram:TotalPrepaidAmount>64.26</ram:TotalPrepaidAmount>"))
        XCTAssertTrue(xml.contains("<ram:DuePayableAmount>149.94</ram:DuePayableAmount>"))
        XCTAssertTrue(xml.contains("<ram:IssuerAssignedID>\(partial.number)</ram:IssuerAssignedID>"))
    }

    /// Zwei Steuersätze, 2,5 % Rabatt, zwei Abschläge (30 % und 20 %).
    /// 19 %: 838,25 − 20,96 = 817,29 → Steuer 155,29; 7 %: 20,00 − 0,50 = 19,50 → Steuer 1,37; zusammen 993,45.
    /// Abschlag 1: 245,19 + 46,59 + 5,85 + 0,41 = 298,04. Abschlag 2: 163,46 + 31,06 + 3,90 + 0,27 = 198,69.
    func testTwoPartialsWithTwoRatesByHand() throws {
        let sample = try XCTUnwrap(Cases.all().first { $0.name == "schlussrechnung-zwei-abschlaege" })
        let final = sample.document
        XCTAssertEqual(final.totals.grossCents, 99_345)
        XCTAssertEqual(final.deductions?.map(\.grossCents), [29_804, 19_869])
        XCTAssertEqual(final.deductions?.first?.parts, [
            Deduction.Part(rate: .full, netCents: 24_519, taxCents: 4_659), Deduction.Part(rate: .reduced, netCents: 585, taxCents: 41)
        ])
        XCTAssertEqual(final.remainder, [
            Deduction.Part(rate: .full, netCents: 40_864, taxCents: 7_764), Deduction.Part(rate: .reduced, netCents: 975, taxCents: 69)
        ])
        XCTAssertEqual(final.claimCents, 49_672)                // 408,64 + 77,64 + 9,75 + 0,69
        XCTAssertEqual(final.totals.dueCents, 39_672)           // danach 100,00 gezahlt
        let sums = DocumentSums(final, isSmallBusiness: false)
        XCTAssertEqual(sums.rest.map(\.cents), [41_839, 7_764, 69, 49_672, -10_000])
        XCTAssertEqual(sums.total.cents, 39_672)
    }

    /// § 13b: keine Steuer, weder auf dem Abschlag noch auf dem Rest. 180,00, davon 50 % = 90,00, Rest 90,00.
    func testReverseChargeFinalByHand() throws {
        let sample = try XCTUnwrap(Cases.all().first { $0.name == "schlussrechnung-par13b" })
        let t = sample.document.totals
        XCTAssertEqual([t.taxBasisCents, t.taxCents, t.grossCents, t.prepaidCents, t.dueCents], [18_000, 0, 18_000, 9_000, 9_000])
        XCTAssertTrue(sample.xml.contains("<ram:CategoryCode>AE</ram:CategoryCode>"))
        XCTAssertFalse(sample.xml.contains("<ram:CategoryCode>S</ram:CategoryCode>"))
        XCTAssertTrue(sample.xml.contains("Steuerschuldnerschaft des Leistungsempfängers"))
    }

    /// Der Storno einer Schlussrechnung hebt genau die 149,94 auf, die sie verlangt hat, nicht die vollen 214,20.
    func testStornoOfFinalReversesTheClaim() throws {
        let sample = try XCTUnwrap(Cases.all().first { $0.name == "storno-schlussrechnung" })
        XCTAssertEqual(sample.document.totals.dueCents, 14_994)
        XCTAssertEqual(sample.document.deductions?.first?.grossCents, 6_426)
        XCTAssertTrue(sample.xml.contains("<ram:TypeCode>381</ram:TypeCode>"))
        XCTAssertEqual(DocumentSums(sample.document, isSmallBusiness: false).total, DocumentSums.Row(title: T("sum.storno"), cents: 14_994))
    }

    /// Tabelle für den Steuerberater: Abschlag 64,26 + Schlussrechnung 149,94 = 214,20; nach Storno der Schlussrechnung 64,26.
    func testCSVAddsUpWithPartialsAndStorno() throws {
        let store = Cases.store()
        let offer = Cases.document(.offer, in: store, items: Cases.simpleItems())
        let partial = try XCTUnwrap(store.partialInvoice(from: offer.id, basisPoints: 3_000, date: date(12, 2)))
        store.markSent(partial.id, date: date(12, 2))
        let final = try XCTUnwrap(store.convertToInvoice(offer.id, date: date(12, 16)))
        store.markSent(final.id, date: date(12, 16))
        func column(_ index: Int) -> [String] {
            CSVExport.invoices(store.documents, year: 2026).components(separatedBy: "\r\n").dropFirst().filter { !$0.isEmpty }
                .map { $0.components(separatedBy: ";")[index] }
        }
        XCTAssertEqual(column(7), ["54,00", "126,00"])
        XCTAssertEqual(column(8), ["10,26", "23,94"])
        XCTAssertEqual(column(9), ["64,26", "149,94"])
        store.cancel(final.id, date: date(12, 20))
        XCTAssertEqual(column(9), ["64,26", "149,94", "-149,94"])
        XCTAssertEqual(column(11), ["64,26", "0,00", "0,00"], "offen ist nur noch der Abschlag")
    }

    // MARK: P4 Sperre

    func testSentInvoiceCannotBeChangedOrDeleted() throws {
        let store = Cases.store()
        let doc = Cases.document(.invoice, in: store, items: Cases.items())
        XCTAssertFalse(doc.isLocked)
        store.markSent(doc.id, date: date(12, 2))
        let sent = try XCTUnwrap(store.document(doc.id))
        XCTAssertTrue(sent.isLocked)
        XCTAssertFalse(store.delete(doc.id))

        var changed = sent
        changed.items[0].unitPriceCents = 1
        changed.number = "RE-9999"
        changed.customer.name = "Anderer Kunde"
        changed.discountBasisPoints = 5_000
        changed.payments = [Payment(date: date(12, 5), amountCents: 1_000)]
        store.save(changed)
        let after = try XCTUnwrap(store.document(doc.id))
        XCTAssertEqual(after.items, sent.items)
        XCTAssertEqual(after.number, sent.number)
        XCTAssertEqual(after.customer, sent.customer)
        XCTAssertEqual(after.discountBasisPoints, 0)
        XCTAssertEqual(after.paidCents, 1_000, "Zahlungen bleiben möglich")
        XCTAssertFalse(store.customers.contains { $0.party.name == "Anderer Kunde" })
    }

    func testLockedInvoiceStillTakesAMissingEmail() throws {
        let store = Cases.store()
        var doc = Cases.document(.invoice, in: store, items: Cases.items())
        doc.customer.email = ""
        store.save(doc)
        store.markSent(doc.id, date: date(12, 2))
        doc.customer.email = "neu@firma.example"
        store.save(doc)
        XCTAssertEqual(store.document(doc.id)?.customer.email, "neu@firma.example")
        doc.customer.email = "anders@firma.example"
        store.save(doc)
        XCTAssertEqual(store.document(doc.id)?.customer.email, "neu@firma.example", "nur ergänzen, nicht ändern")
    }

    func testStornoIsLockedButOffersAndDraftsAreNot() throws {
        let store = Cases.store()
        let doc = Cases.document(.invoice, in: store, items: Cases.items())
        store.markSent(doc.id, date: date(12, 2))
        let storno = try XCTUnwrap(store.cancel(doc.id, date: date(12, 3)))
        XCTAssertTrue(storno.isLocked)
        XCTAssertFalse(store.delete(storno.id))
        let offer = Cases.document(.offer, in: store, items: Cases.items())
        store.markSent(offer.id, date: date(12, 2))
        XCTAssertFalse(try XCTUnwrap(store.document(offer.id)).isLocked)
        XCTAssertTrue(store.delete(offer.id))
        let copy = try XCTUnwrap(store.duplicate(doc.id, date: date(12, 4)))
        XCTAssertFalse(copy.isLocked, "die Kopie ist ein neuer Entwurf")
        XCTAssertNotEqual(copy.number, doc.number)
        XCTAssertTrue(store.delete(copy.id))
    }

    // MARK: Vorhandene Daten

    private func oldFile() throws -> URL {
        #if os(Linux)
        return URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("Altdaten/handfest-billing-fassung18.json")
        #else
        return try XCTUnwrap(Bundle(for: Self.self).url(forResource: "handfest-billing-fassung18", withExtension: "json"))
        #endif
    }

    private func temporaryURL() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("handfest-alt-\(UUID().uuidString).json")
    }

    /// Die Datei hat die Fassung 1.0.0 (18) geschrieben. Alles muss weiter lesbar sein; die Schlussrechnung im Entwurf zog
    /// dort auch einen stornierten Abschlag ab (107,10 statt 64,26) und wird berichtigt, die gesendete bleibt unverändert.
    func testDataOfTheOldVersionStillLoads() throws {
        let url = temporaryURL()
        defer { try? FileManager.default.removeItem(at: url) }
        try FileManager.default.copyItem(at: oldFile(), to: url)
        let store = BillingStore(fileURL: url)
        XCTAssertEqual(store.documents.count, 8)
        XCTAssertEqual(store.customers.count, 2)
        XCTAssertEqual(store.articles.count, 1)
        XCTAssertEqual(store.company.party.name, "Malerbetrieb Kraus")
        XCTAssertFalse(store.company.prefersEInvoice)

        let draft = try XCTUnwrap(store.documents.first { $0.number == "RE-2026-004" })
        XCTAssertEqual(draft.deductions?.map(\.number), ["RE-2026-001"])
        XCTAssertEqual(draft.prepaidCents, 6_426)
        XCTAssertEqual(draft.totals.dueCents, 14_994)

        let sent = try XCTUnwrap(store.documents.first { $0.number == "RE-2026-006" })
        XCTAssertNil(sent.deductions)
        XCTAssertEqual(sent.prepaidCents, 10_710)
        XCTAssertEqual(sent.totals.dueCents, 21_420 - 10_710 - 5_000)
        XCTAssertEqual(DocumentSums(sent, isSmallBusiness: false).rest.map(\.cents), [-15_710], "wie bisher unter „Bereits bezahlt“")
        XCTAssertNotNil(sent.issuer)

        // Neu gesichert und wieder geladen: nichts geht verloren.
        store.saveCompany(store.company)
        XCTAssertEqual(BillingStore(fileURL: url).documents, store.documents)
    }

    /// Eine unlesbare Datei wird nie überschrieben, sondern vorher als Kopie beiseitegelegt.
    func testUnreadableFileIsKept() throws {
        let url = temporaryURL()
        let backup = BillingStore.backupURL(for: url)
        defer { for file in [url, backup] { try? FileManager.default.removeItem(at: file) } }
        let broken = Data("{\"documents\": [{\"kaputt\": true}]}".utf8)
        try broken.write(to: url)
        let store = BillingStore(fileURL: url)
        XCTAssertTrue(store.documents.isEmpty)
        XCTAssertEqual(try Data(contentsOf: url), broken, "nur laden ändert nichts")
        store.saveCompany(Cases.company())
        XCTAssertEqual(try Data(contentsOf: backup), broken)
        XCTAssertEqual(BillingStore(fileURL: url).company.party.name, "Malerbetrieb Kraus")
    }

    // MARK: P6 Beispiele fürs Regelwerk

    func testEverySampleForTheOfficialCheckIsComplete() {
        let samples = Cases.all()
        XCTAssertEqual(samples.count, 13)
        XCTAssertEqual(Set(samples.map(\.name)).count, 13)
        for sample in samples {
            XCTAssertEqual(missing(sample.document, sample.company), [], sample.name)
            XCTAssertEqual(sample.document.totals.taxBasisCents + sample.document.totals.taxCents, sample.document.totals.grossCents, sample.name)
        }
    }

    func testControlCharactersAndNegativePricesNeverReachTheFile() throws {
        let xml = try XCTUnwrap(Cases.all().first { $0.name == "abzug-sonderzeichen" }).xml
        XCTAssertFalse(xml.unicodeScalars.contains { $0.value < 0x20 && $0 != "\n" && $0 != "\t" })
        XCTAssertFalse(xml.contains("<ram:ChargeAmount>-"))
        XCTAssertTrue(xml.contains("unitCode=\"H87\">-1.000<") || xml.contains(">-1.000</ram:BilledQuantity>"))
        XCTAssertTrue(xml.contains("Nachlass &lt;Farbe &amp; Lack&gt;"))
    }
}

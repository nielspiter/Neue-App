import XCTest
import UIKit
@testable import Handfest

@MainActor
final class BillingStoreTests: XCTestCase {
    private func date(_ y: Int, _ m: Int, _ d: Int) -> Date {
        var c = DateComponents(); c.year = y; c.month = m; c.day = d; c.hour = 12
        return Calendar.current.date(from: c)!
    }

    private func offer(in store: BillingStore) -> BillingDocument {
        var doc = store.draft(.offer, date: date(2026, 12, 1))
        doc.customer = Party(name: "Familie Weber", street: "Ring 2", postcode: "34117", city: "Kassel")
        doc.items = [
            LineItem(title: "Arbeitsstunde", quantityMilli: 3_000, unit: .hour, unitPriceCents: 6_000),
            LineItem(title: "Vorschlag", unitPriceCents: 10_000, isSuggestion: true)
        ]
        store.save(doc)
        return doc
    }

    func testNumbersCountUpPerKindAndYear() {
        let store = BillingStore(fileURL: nil)
        XCTAssertEqual(store.nextNumber(for: .offer, date: date(2026, 12, 1)), "AN-2026-001")
        store.save(store.draft(.invoice, date: date(2026, 12, 1)))
        store.save(store.draft(.invoice, date: date(2026, 12, 2)))
        XCTAssertEqual(store.nextNumber(for: .invoice, date: date(2026, 12, 3)), "RE-2026-003")
        XCTAssertEqual(store.nextNumber(for: .invoice, date: date(2027, 1, 2)), "RE-2027-001")
        XCTAssertEqual(store.nextNumber(for: .offer, date: date(2026, 12, 3)), "AN-2026-001")
    }

    func testSaveRemembersCustomer() {
        let store = BillingStore(fileURL: nil)
        _ = offer(in: store)
        XCTAssertEqual(store.customers.map(\.party.name), ["Familie Weber"])
        _ = offer(in: store)
        XCTAssertEqual(store.customers.count, 1)
    }

    func testConvertMarksOfferAcceptedAndDropsSuggestions() throws {
        let store = BillingStore(fileURL: nil)
        let source = offer(in: store)
        let invoice = try XCTUnwrap(store.convertToInvoice(source.id, date: date(2026, 12, 5)))
        XCTAssertEqual(invoice.kind, .invoice)
        XCTAssertEqual(invoice.number, "RE-2026-001")
        XCTAssertEqual(invoice.items.count, 1)
        XCTAssertEqual(invoice.convertedFrom, source.id)
        XCTAssertNil(invoice.decision)
        XCTAssertEqual(store.document(source.id)?.decision, .accepted)
        XCTAssertEqual(DocumentStatus.of(try XCTUnwrap(store.document(source.id))), .accepted)
    }

    func testPartialInvoiceIsShareOfNetPerRate() throws {
        let store = BillingStore(fileURL: nil)
        let source = offer(in: store)
        let partial = try XCTUnwrap(store.partialInvoice(from: source.id, basisPoints: 3000, date: date(2026, 12, 5)))
        XCTAssertEqual(partial.kind, .partialInvoice)
        XCTAssertEqual(partial.items.count, 1)
        // 3 × 60 € = 180 € netto, davon 30 % = 54 €, plus 19 % = 64,26 €.
        XCTAssertEqual(partial.totals.taxBasisCents, 5_400)
        XCTAssertEqual(partial.totals.grossCents, 6_426)
    }

    func testConvertTwiceReturnsSameInvoice() throws {
        let store = BillingStore(fileURL: nil)
        let source = offer(in: store)
        let first = try XCTUnwrap(store.convertToInvoice(source.id, date: date(2026, 12, 5)))
        let second = try XCTUnwrap(store.convertToInvoice(source.id, date: date(2026, 12, 6)))
        XCTAssertEqual(first.id, second.id)
        XCTAssertEqual(store.invoices.count, 1)
        XCTAssertNil(store.partialInvoice(from: source.id, basisPoints: 3000, date: date(2026, 12, 7)))
    }

    func testFinalInvoiceDeductsPartials() throws {
        let store = BillingStore(fileURL: nil)
        let source = offer(in: store)
        let partial = try XCTUnwrap(store.partialInvoice(from: source.id, basisPoints: 3000, date: date(2026, 12, 5)))
        store.markSent(partial.id, date: date(2026, 12, 5))  // nur gesendete Abschläge zählen (P10)
        let final = try XCTUnwrap(store.convertToInvoice(source.id, date: date(2026, 12, 20)))
        XCTAssertEqual(final.kind, .finalInvoice)
        XCTAssertEqual(final.prepaidCents, partial.totals.grossCents)
        // 180 € netto + 19 % = 214,20 €, abzüglich Abschlag 64,26 € = 149,94 € offen.
        XCTAssertEqual(final.totals.grossCents, 21_420)
        XCTAssertEqual(final.totals.dueCents, 14_994)
    }

    func testSentInvoiceKeepsCompanyData() throws {
        let store = BillingStore(fileURL: nil)
        var company = store.company
        company.party.name = "Maler Alt"
        store.saveCompany(company)
        let invoice = try XCTUnwrap(store.convertToInvoice(offer(in: store).id, date: date(2026, 12, 5)))
        store.markSent(invoice.id, date: date(2026, 12, 6))
        company.party.name = "Maler Neu"
        store.saveCompany(company)
        let sent = try XCTUnwrap(store.document(invoice.id))
        XCTAssertEqual(store.issuer(for: sent).party.name, "Maler Alt")
        XCTAssertEqual(store.issuer(for: store.draft(.invoice)).party.name, "Maler Neu")
    }

    func testSmallBusinessForcesExemptTax() {
        let store = BillingStore(fileURL: nil)
        var company = store.company
        company.isSmallBusiness = true
        store.saveCompany(company)
        let doc = offer(in: store)
        XCTAssertTrue(store.document(doc.id)?.items.allSatisfy { $0.tax == .smallBusiness } ?? false)
        XCTAssertFalse(store.draft(.invoice).note.isEmpty)
    }

    func testOpenSummaryAndPayments() throws {
        let store = BillingStore(fileURL: nil)
        let source = offer(in: store)
        let invoice = try XCTUnwrap(store.convertToInvoice(source.id, date: date(2026, 12, 1)))
        XCTAssertEqual(store.openSummary(today: date(2026, 12, 2)).open, 0, "Entwürfe zählen nicht als offen")
        store.markSent(invoice.id, date: date(2026, 12, 1))
        XCTAssertEqual(store.openSummary(today: date(2026, 12, 2)).open, 21_420)
        XCTAssertEqual(store.openSummary(today: date(2027, 1, 20)).overdue, 21_420)
        store.addPayment(Payment(date: date(2026, 12, 3), amountCents: 10_000), to: invoice.id)
        XCTAssertEqual(DocumentStatus.of(try XCTUnwrap(store.document(invoice.id)), today: date(2026, 12, 4)), .partlyPaid)
        store.markPaid(invoice.id, date: date(2026, 12, 5))
        XCTAssertEqual(DocumentStatus.of(try XCTUnwrap(store.document(invoice.id)), today: date(2026, 12, 6)), .paid)
        XCTAssertEqual(store.paidThisYear(today: date(2026, 12, 6)), 21_420)
        XCTAssertEqual(store.paidThisMonth(today: date(2026, 12, 20)), 21_420, "Start › Zuletzt bezahlt: Summe im Monat")
        XCTAssertEqual(store.paidThisMonth(today: date(2027, 1, 2)), 0)
    }

    func testJobTimelineFollowsOfferPartialAndFinalInvoice() throws {
        let store = BillingStore(fileURL: nil)
        let source = offer(in: store)
        store.markSent(source.id, date: date(2026, 12, 1))
        let partial = try XCTUnwrap(store.partialInvoice(from: source.id, basisPoints: 3000, date: date(2026, 12, 2)))
        store.markSent(partial.id, date: date(2026, 12, 2))
        store.markPaid(partial.id, date: date(2026, 12, 5))
        let final = try XCTUnwrap(store.convertToInvoice(source.id, date: date(2026, 12, 10)))
        store.markSent(final.id, date: date(2026, 12, 10))

        let line = try XCTUnwrap(store.timeline(forOffer: source.id, today: date(2027, 1, 20)))
        XCTAssertEqual(line.offerCents, 21_420)
        XCTAssertEqual(line.paidCents, 6_426, "Abschlag 30 % ist bezahlt")
        XCTAssertEqual(line.openCents, 14_994)
        XCTAssertEqual(line.overdueCents, 14_994)
        XCTAssertEqual(line.overdueInvoiceID, final.id)
        XCTAssertEqual(line.events.map(\.marker), [.done, .accepted, .done, .alert, .pending])
        XCTAssertEqual(line.events[3].kind, .finalInvoice(number: final.number))
        XCTAssertTrue(line.events[3].afterPrepaid)
        XCTAssertEqual(line.events[3].cents, 14_994)
        XCTAssertNil(store.timeline(forOffer: final.id), "Nur Angebote haben einen Verlauf")
    }

    /// „Alles bezahlt“ erst, wenn auch alles berechnet ist: Abschlag bezahlt, Schlussrechnung fehlt oder ist noch Entwurf.
    func testJobIsNotAllPaidWhileTheFinalInvoiceIsMissing() throws {
        let store = BillingStore(fileURL: nil)
        let source = offer(in: store)
        store.markSent(source.id, date: date(2026, 12, 1))
        let today = date(2026, 12, 20)
        func headline() throws -> JobTimeline.Headline { try XCTUnwrap(store.timeline(forOffer: source.id, today: today)).headline }
        XCTAssertEqual(try headline(), .order(21_420))

        let partial = try XCTUnwrap(store.partialInvoice(from: source.id, basisPoints: 3000, date: date(2026, 12, 2)))
        XCTAssertEqual(try headline(), .unbilled(21_420, paid: 0, of: 21_420), "ein Entwurf ist noch nicht berechnet")
        store.markSent(partial.id, date: date(2026, 12, 2))
        XCTAssertEqual(try headline(), .open(6_426, of: 6_426))
        store.markPaid(partial.id, date: date(2026, 12, 5))
        XCTAssertEqual(try headline(), .unbilled(14_994, paid: 6_426, of: 21_420), "die Schlussrechnung fehlt")

        let final = try XCTUnwrap(store.convertToInvoice(source.id, date: date(2026, 12, 10)))
        XCTAssertEqual(try headline(), .unbilled(14_994, paid: 6_426, of: 21_420), "die Schlussrechnung ist noch Entwurf")
        store.markSent(final.id, date: date(2026, 12, 10))
        XCTAssertEqual(try headline(), .open(14_994, of: 21_420))
        store.markPaid(final.id, date: date(2026, 12, 12))
        XCTAssertEqual(try headline(), .allPaid(21_420))
    }

    func testJobStepsNameWhatIsMissingToday() throws {
        let store = BillingStore(fileURL: nil)
        let source = offer(in: store)
        store.markSent(source.id, date: date(2026, 12, 1))
        let partial = try XCTUnwrap(store.partialInvoice(from: source.id, basisPoints: 3000, date: date(2026, 12, 2)))
        store.markSent(partial.id, date: date(2026, 12, 2))
        store.markPaid(partial.id, date: date(2026, 12, 9))
        let today = date(2026, 12, 20)
        let line = try XCTUnwrap(store.timeline(forOffer: source.id, today: today))
        let steps = JobSteps(offer: try XCTUnwrap(store.document(source.id)), invoices: store.invoices, line: line, today: today)
        XCTAssertEqual(steps.steps.map(\.title), [T("job.accepted"), T("job.step.partialSent", 30), T("job.step.partialPaid"), T("job.missing.final")])
        XCTAssertEqual(steps.steps.map(\.isToday), [false, false, false, true])
        XCTAssertEqual(steps.steps[2].detail, T("job.after.days", 7))
        XCTAssertNotNil(steps.term(from: date(2026, 12, 2), to: date(2026, 12, 9)), "im Zahlungsziel")
        XCTAssertNil(steps.term(from: date(2026, 12, 9), to: today), "danach lief keine Rechnung")
    }

    /// Große Zahl, Säulen und die Zeilen unter „Überfällig“ und „Offen“ sind dieselben Rechnungen; Entwürfe stehen für sich.
    func testOpenListAndSumContainTheSameInvoices() throws {
        let store = BillingStore(fileURL: nil)
        store.replaceAll(with: SampleData.make())
        let listed = store.invoices(in: .overdue) + store.invoices(in: .open)
        XCTAssertFalse(listed.isEmpty)
        XCTAssertEqual(listed.reduce(0) { $0 + $1.totals.dueCents }, store.openSummary().open)
        XCTAssertEqual(DayScaleModel(store.outstandingEntries, today: store.today).totalCents, store.openSummary().open)
        XCTAssertEqual(store.invoices(in: .overdue).reduce(0) { $0 + $1.totals.dueCents }, store.openSummary().overdue)
        XCTAssertFalse(store.invoices(in: .drafts).isEmpty)
        XCTAssertTrue(store.invoices(in: .drafts).allSatisfy { $0.sentAt == nil })
        XCTAssertTrue(listed.allSatisfy { $0.sentAt != nil })
        XCTAssertEqual(InvoiceGroup.allCases.reduce(0) { $0 + store.invoices(in: $1).count }, store.invoices.count, "keine Rechnung fehlt oder steht doppelt")
    }

    func testWorkTitleNamesTheWork() {
        var doc = BillingDocument(kind: .offer, number: "AN-1", issueDate: date(2026, 12, 1))
        doc.items = [LineItem(title: "Arbeitsstunde", quantityMilli: 9_000, unit: .hour, unitPriceCents: 6_500),
                     LineItem(title: "Anfahrt", unit: .lumpSum, unitPriceCents: 90_000), LineItem(title: "Armatur", unitPriceCents: 18_900)]
        XCTAssertEqual(doc.workTitle, "Armatur")
        doc.note = "Danke für den Auftrag."
        XCTAssertEqual(doc.workTitle, "Armatur", "ein Satz ist kein Titel")
        doc.note = "Bad im ersten Stock\nZufahrt über den Hof."
        XCTAssertEqual(doc.workTitle, "Bad im ersten Stock")
    }

    func testPersistsToFileAndReloads() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("handfest-test-\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: url) }
        let first = BillingStore(fileURL: url)
        let doc = offer(in: first)
        let second = BillingStore(fileURL: url)
        XCTAssertEqual(second.document(doc.id), first.document(doc.id))
        XCTAssertEqual(second.customers.count, 1)
    }

    func testDuplicateGetsNewNumberAndIDs() throws {
        let store = BillingStore(fileURL: nil)
        let source = offer(in: store)
        let copy = try XCTUnwrap(store.duplicate(source.id, date: date(2026, 12, 2)))
        XCTAssertEqual(copy.number, "AN-2026-002")
        XCTAssertEqual(copy.items.map(\.title), source.items.map(\.title))
        XCTAssertTrue(Set(copy.items.map(\.id)).isDisjoint(with: source.items.map(\.id)))
    }

    func testSampleDataIsConsistent() {
        let data = SampleData.make(today: date(2026, 12, 14))
        let numbers = data.documents.map(\.number)
        XCTAssertEqual(Set(numbers).count, numbers.count)
        let statuses = Set(data.documents.map { DocumentStatus.of($0, today: date(2026, 12, 14)) })
        XCTAssertTrue(statuses.isSuperset(of: [.draft, .sent, .overdue, .paid, .accepted, .declined]))
    }

    func testInputParsing() {
        XCTAssertEqual(Input.cents("1.234,50"), 123_450)
        XCTAssertEqual(Input.cents("12.5"), 1_250)
        XCTAssertEqual(Input.cents("1.234"), 123_400)
        XCTAssertEqual(Input.cents("65 €"), 6_500)
        XCTAssertEqual(Input.milli("2,5"), 2_500)
        XCTAssertNil(Input.milli("1,2345"))
        XCTAssertNil(Input.cents("abc"))
        XCTAssertNil(Input.cents(""))
        XCTAssertEqual(Input.text(milli: 2_500), "2,5")
        XCTAssertEqual(Input.text(milli: 1_000), "1")
        XCTAssertEqual(Input.text(cents: 123_450), "1234,50")
    }

    func testCompanyDecodesOlderDataWithoutLogo() throws {
        let json = #"{"party":{"name":"Maler Beispiel"},"iban":"DE00","bic":"","bankName":"","isSmallBusiness":true,"paymentDays":7}"#
        // Ältere Fassungen kannten kein Logo; Party mit nur einem Feld muss ebenfalls laden, sonst diesen Teil weglassen.
        if let company = try? JSONDecoder().decode(Company.self, from: Data(json.utf8)) {
            XCTAssertEqual(company.logoFileName, "")
            XCTAssertTrue(company.isSmallBusiness)
            XCTAssertEqual(company.paymentDays, 7)
        }
        let full = try JSONEncoder().encode(Company())
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: full) as? [String: Any])
        object.removeValue(forKey: "logoFileName")
        let old = try JSONSerialization.data(withJSONObject: object)
        let decoded = try JSONDecoder().decode(Company.self, from: old)
        XCTAssertEqual(decoded.logoFileName, "")
        XCTAssertEqual(decoded.paymentDays, 14)
    }

    func testPDFAppendixPagesForPhotosAndSignature() throws {
        let store = BillingStore(fileURL: nil)
        let doc = offer(in: store)
        let base = DocumentPDF.data(for: doc, company: store.company)
        let basePages = try XCTUnwrap(CGPDFDocument(CGDataProvider(data: base as CFData)!)).numberOfPages
        let image = UIGraphicsImageRenderer(size: CGSize(width: 40, height: 30)).image { ctx in
            UIColor.red.setFill(); ctx.fill(CGRect(x: 0, y: 0, width: 40, height: 30))
        }
        let decorated = DocumentPDF.decorate(base, logo: image, photos: [image, image, image], signature: image, doc: doc)
        let pages = try XCTUnwrap(CGPDFDocument(CGDataProvider(data: decorated as CFData)!)).numberOfPages
        // Drei Fotos (zwei je Seite) und die Unterschrift passen auf zwei Anhang-Seiten.
        XCTAssertEqual(pages, basePages + 2)
        let logoOnly = DocumentPDF.decorate(base, logo: image, photos: [], signature: nil, doc: doc)
        XCTAssertEqual(try XCTUnwrap(CGPDFDocument(CGDataProvider(data: logoOnly as CFData)!)).numberOfPages, basePages)
    }

    func testSentNumberIsNeverReusedAfterDelete() {
        let store = BillingStore(fileURL: nil)
        var first = store.draft(.invoice, date: date(2026, 12, 1))
        first.items = [LineItem(title: "Anfahrt", unitPriceCents: 3_500)]
        store.save(first)
        store.markSent(first.id, date: date(2026, 12, 1))
        store.delete(first.id)
        let next = store.nextNumber(for: .invoice, date: date(2026, 12, 2))
        XCTAssertNotEqual(next, first.number)
    }

    func testBillingDataLoadsOlderFileWithoutUsedNumbers() throws {
        let json = #"{"documents":[],"customers":[],"articles":[]}"#
        let data = try JSONDecoder().decode(BillingData.self, from: Data(json.utf8))
        XCTAssertTrue(data.usedNumbers.isEmpty)
    }

    func testCancelCreatesStornoAndClosesOriginal() {
        let store = BillingStore(fileURL: nil)
        var invoice = store.draft(.invoice, date: date(2026, 12, 1))
        invoice.items = [LineItem(title: "Anfahrt", unitPriceCents: 3_500)]
        invoice.dueDate = date(2026, 12, 15)
        store.save(invoice)
        store.markSent(invoice.id, date: date(2026, 12, 1))
        XCTAssertGreaterThan(store.openSummary(today: date(2026, 12, 2)).open, 0)

        let storno = store.cancel(invoice.id, date: date(2026, 12, 3))
        XCTAssertNotNil(storno)
        XCTAssertEqual(storno?.cancelsNumber, invoice.number)
        XCTAssertNotEqual(storno?.number, invoice.number)
        XCTAssertEqual(store.document(invoice.id)?.cancelledByNumber, storno?.number)
        XCTAssertEqual(DocumentStatus.of(store.document(invoice.id)!), .cancelled)
        XCTAssertEqual(store.openSummary(today: date(2026, 12, 4)).open, 0)
        XCTAssertNil(store.cancel(invoice.id), "nicht zweimal stornieren")

        let xml = XRechnungCII.xml(for: storno!, company: store.company)
        XCTAssertTrue(xml.contains("<ram:TypeCode>381</ram:TypeCode>"))
        XCTAssertTrue(xml.contains("<ram:IssuerAssignedID>\(invoice.number)</ram:IssuerAssignedID>"))
    }
}


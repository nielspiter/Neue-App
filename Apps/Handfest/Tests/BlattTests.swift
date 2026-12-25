import PDFKit
import PhotoCore
import XCTest
@testable import Handfest

/// Prüfbericht P3, D3 und D5: Was wirklich im PDF steht, wie die Tagesskala rechnet und was „Alle Daten löschen“ entfernt.
@MainActor
final class BlattTests: XCTestCase {
    private typealias Cases = EInvoiceCases

    override func setUp() async throws { LanguageSettings.shared.select(.de) }  // Vergleich mit den deutschen Texten
    override func tearDown() async throws { LanguageSettings.shared.select(.system) }

    private func text(_ sample: EInvoiceCases.Sample) throws -> String {
        let pdf = try XCTUnwrap(PDFDocument(data: DocumentPDF.data(for: sample.document, company: sample.company)))
        // PDFKit setzt zwischen Spalten mal Leerzeichen, mal Zeilenwechsel; für den Vergleich zählt nur die Reihenfolge.
        return try XCTUnwrap(pdf.string).replacingOccurrences(of: "\u{a0}", with: " ")
    }

    private func sample(_ name: String) throws -> EInvoiceCases.Sample {
        try XCTUnwrap(Cases.all().first { $0.name == name })
    }

    /// Zwei Abschläge, zwei Steuersätze: Jede Nummer, jedes Netto und jeder Steuerbetrag stehen im PDF (§ 14 Abs. 5 UStG).
    func testFinalInvoicePDFListsEveryPartialWithNetAndTax() throws {
        let sample = try sample("schlussrechnung-zwei-abschlaege")
        let text = try text(sample)
        for number in try XCTUnwrap(sample.document.deductions).map(\.number) { XCTAssertTrue(text.contains(number), number) }
        for amount in ["245,19", "46,59", "5,85", "0,41", "163,46", "31,06", "3,90", "0,27",   // je Abschlag Netto und Steuer
                       "993,45", "418,39", "77,64", "0,69", "496,72", "396,72"] {               // Summe, Rest, offen
            XCTAssertTrue(text.contains(amount), amount)
        }
        XCTAssertTrue(text.contains(T("sum.deductions")))
    }

    func testFinalInvoicePDFDoesNotCallPartialsPaid() throws {
        let text = try text(sample("schlussrechnung"))
        for amount in ["54,00", "10,26", "64,26", "126,00", "23,94", "149,94"] { XCTAssertTrue(text.contains(amount), amount) }
        XCTAssertFalse(text.contains(T("sum.paid")))
    }

    func testStornoPDFNamesTheOriginalAndAsksForNoPayment() throws {
        let sample = try sample("storno")
        let text = try text(sample)
        let original = try XCTUnwrap(sample.document.cancelsNumber)
        XCTAssertTrue(text.contains(original))
        XCTAssertTrue(text.contains(T("pdf.title.storno")))
        XCTAssertFalse(text.contains(T("pdf.payCode")), "auf einer Stornorechnung steht keine Zahlungsaufforderung")
    }

    func testReverseChargePDFCarriesNoteAndVatID() throws {
        let sample = try sample("par13b")
        let text = try text(sample)
        XCTAssertTrue(text.contains("Steuerschuldnerschaft des Leistungsempfängers"))
        XCTAssertTrue(text.contains(FieldFormat.compact(sample.document.customer.vatID)))
        XCTAssertTrue(text.contains("§ 13b"))
    }

    /// 60 Positionen brauchen mehrere Seiten; jede Position und die Summe bleiben im PDF.
    func testLongInvoiceBreaksPagesWithoutLosingItems() throws {
        let store = Cases.store()
        var doc = Cases.document(.invoice, in: store, items: Cases.items())
        doc.items = (1...60).map { LineItem(title: "Leistung Nr. \($0)", unitPriceCents: 1_000) }
        let pdf = try XCTUnwrap(PDFDocument(data: DocumentPDF.data(for: doc, company: store.company)))
        XCTAssertGreaterThan(pdf.pageCount, 1)
        let text = try XCTUnwrap(pdf.string)
        for index in 1...60 { XCTAssertTrue(text.contains("Leistung Nr. \(index)"), "\(index)") }
        XCTAssertTrue(text.contains("714,00"))                       // 600,00 + 114,00
        XCTAssertTrue(text.contains("1 / \(pdf.pageCount)"))
    }

    // MARK: Tagesskala

    private func entry(_ day: Int?, _ cents: Int, today: Date) -> DayScaleModel.Entry {
        DayScaleModel.Entry(id: UUID(), due: day.flatMap { Calendar.current.date(byAdding: .day, value: $0, to: today) }, cents: cents)
    }

    func testDayScaleAddsUpToTheBigNumber() {
        let today = Cases.date(2026, 12, 10)
        let model = DayScaleModel([entry(-9, 134_887, today: today), entry(4, 45_994, today: today), entry(4, 1_000, today: today),
                                   entry(8, 101_471, today: today), entry(-40, 5_000, today: today), entry(nil, 700, today: today)], today: today)
        XCTAssertEqual(model.totalCents, 289_052)
        XCTAssertEqual(model.bars.map(\.day), [-14, -9, 0, 4, 8], "älter als die Skala: ganz links")
        XCTAssertTrue(model.bars[0].isOlder)
        XCTAssertEqual(model.bars[3].cents, 46_994, "am selben Tag: eine Säule")
        XCTAssertEqual(model.bars.filter(\.isOverdue).count, 2)
        XCTAssertEqual(model.lastDueDay, 8, "Limette endet mit der letzten Fälligkeit")
        XCTAssertEqual(model.height(of: model.bars[1], tallest: 72), 72)
        XCTAssertEqual(model.height(of: model.bars[0], tallest: 72), 10, "kleine Beträge bleiben sichtbar")
        XCTAssertEqual(DayScaleModel([], today: today).lastDueDay, 0)
    }

    func testTouchingLabelsKeepTheLargerAmount() {
        let near = [CGRect(x: 100, y: 50, width: 40, height: 17), CGRect(x: 120, y: 55, width: 40, height: 17)]
        let labels = DayScaleModel.labels(near, cents: [100, 200], fixed: .zero, raises: false)
        XCTAssertNil(labels[0])
        XCTAssertNotNil(labels[1])
        let raised = DayScaleModel.labels(near, cents: [100, 200], fixed: .zero, raises: true)
        XCTAssertEqual(raised.compactMap { $0 }.count, 2, "große Schrift: beide Beträge bleiben")
    }

    func testPaidHopCountsFromTheDueDate() {
        let due = Cases.date(2026, 12, 1)
        XCTAssertEqual(PaidHopModel(due: due, paid: Cases.date(2026, 12, 10)).late, 9)
        XCTAssertEqual(PaidHopModel(due: due, paid: Cases.date(2026, 12, 10)).originDay, -9)
        XCTAssertFalse(PaidHopModel(due: due, paid: Cases.date(2026, 12, 10)).isSqueezed)
        XCTAssertTrue(PaidHopModel(due: due, paid: Cases.date(2027, 1, 30)).isSqueezed)
        XCTAssertEqual(PaidHopModel(due: due, paid: Cases.date(2026, 11, 28)).originDay, 3, "früher bezahlt: der Fälligkeitstag liegt rechts")
        XCTAssertEqual(PaidHopModel(due: due, paid: Cases.date(2026, 11, 28)).text, T("paid.early.days", 3))
        XCTAssertEqual(PaidHopModel(due: due, paid: Cases.date(2026, 12, 2)).text, T("paid.late.one"))
        XCTAssertEqual(PaidHopModel(due: due, paid: due).text, T("paid.onTime"))
        XCTAssertEqual(PaidView.countText(2, late: 0), T("paid.open.both"))
        XCTAssertEqual(PaidView.countText(1, late: 1), T("paid.open.oneLate"))
        XCTAssertEqual(PaidView.countText(3, late: 1), T("paid.open.some", 3, 1))
    }

    func testOfferValidityCountsTheDaysLeft() {
        let end = Cases.date(2026, 12, 15)
        let five = OfferValidity(end: end, today: Cases.date(2026, 12, 10))
        XCTAssertEqual(five.daysLeft, 5)
        XCTAssertTrue(five.isSoon)
        XCTAssertEqual(OfferValidity(end: end, today: Cases.date(2026, 12, 14)).text, T("offer.valid.one"))
        XCTAssertEqual(OfferValidity(end: end, today: end).text, T("offer.valid.today"))
        let expired = OfferValidity(end: end, today: Cases.date(2026, 12, 16))
        XCTAssertTrue(expired.isExpired)
        XCTAssertFalse(expired.isSoon)
    }

    func testExpiringOfferNamesItsLastDay() {
        let end = Cases.date(2026, 12, 15)
        func validity(_ day: Int) -> OfferValidity { OfferValidity(end: end, today: Cases.date(2026, 12, day)) }
        XCTAssertEqual(validity(10).text(until: "15.12."), T("offer.until.days", 5, "15.12."))
        XCTAssertEqual(validity(14).text(until: "15.12."), T("offer.until.one", "15.12."))
        XCTAssertEqual(validity(15).text(until: "15.12."), T("offer.valid.today"))
        XCTAssertEqual(validity(16).text(until: "15.12."), T("offer.state.expired"))
        XCTAssertEqual([7, 8, 15, 16].map { validity($0).isSoon }, [false, true, true, false])
    }

    func testOffersShareOneAxisWithToday() {
        let today = Cases.date(2026, 12, 10)
        var offer = BillingDocument(kind: .offer, number: "AN-1", issueDate: Cases.date(2026, 11, 20))
        offer.dueDate = Cases.date(2026, 12, 30)
        let span = OfferAxis.span(of: offer, today: today)
        XCTAssertEqual(span, OfferAxis.Span(from: -20, to: 20))
        let axis = OfferAxis([span, OfferAxis.Span(from: -5, to: 3)])
        XCTAssertEqual([axis.first, axis.last], [-20, 20])
        XCTAssertEqual(axis.x(0, width: 200), 100, accuracy: 0.01, "Heute liegt für alle Angebote an derselben Stelle")
        XCTAssertEqual(axis.x(99, width: 200), 200, accuracy: 0.01)
        XCTAssertEqual(axis.x(-99, width: 200), 0, accuracy: 0.01)
        let short = OfferAxis([])
        XCTAssertEqual([short.first, short.last], [-7, 14], "auch ohne Angebote liegt Heute auf der Achse")
    }

    func testReceivedMoneyStandsOnTheAxisButNotInTheSum() {
        let today = Cases.date(2026, 12, 10)
        let open = DayScaleModel.Entry(id: UUID(), due: Cases.date(2026, 12, 14), cents: 5_000, name: "Lenz")
        let paid = DayScaleModel.Entry(id: UUID(), due: Cases.date(2026, 12, 8), cents: 9_000, name: "Wagner")
        let long = DayScaleModel.Entry(id: UUID(), due: Cases.date(2026, 10, 1), cents: 7_000, name: "Alt")
        let model = DayScaleModel([open], received: [paid, long], today: today)
        XCTAssertEqual(model.totalCents, 5_000)
        XCTAssertEqual(model.received.map(\.day), [-2], "was länger her ist, steht nicht mehr auf der Achse")
        XCTAssertEqual(model.received.map(\.title), ["Wagner"])
        XCTAssertFalse(model.received[0].isOverdue)
        XCTAssertEqual(model.height(of: model.received[0], tallest: 90), 90, accuracy: 0.01)
        XCTAssertEqual(model.height(of: model.bars[0], tallest: 90), 50, accuracy: 0.01)
    }

    func testBarsCarryTheirCustomers() {
        let today = Cases.date(2026, 12, 10)
        func entry(_ name: String) -> DayScaleModel.Entry { .init(id: UUID(), due: today, cents: 100, name: name) }
        XCTAssertEqual(DayScaleModel([entry("Lenz"), entry("Lenz")], today: today).bars[0].title, "Lenz")
        XCTAssertEqual(DayScaleModel([entry("Lenz"), entry("Wagner")], today: today).bars[0].title, "Lenz +1")
        XCTAssertEqual(DayScaleModel.shortName("Hausverwaltung Sonnenhof Nord GmbH"), "Hausverwaltung")
        XCTAssertEqual(DayScaleModel.shortName("Donaudampfschifffahrtsgesellschaft").count, 22)
    }

    func testCustomerNamesNeverOverlap() {
        typealias Flag = DayScaleModel.Flag
        let apart = [Flag(x: 0, width: 40, weight: 1), Flag(x: 100, width: 40, weight: 1)]
        XCTAssertEqual(DayScaleModel.lanes(apart, most: 3), [0, 0])
        let close = [Flag(x: 0, width: 80, weight: 9), Flag(x: 30, width: 80, weight: 1), Flag(x: 60, width: 80, weight: 5)]
        XCTAssertEqual(DayScaleModel.lanes(close, most: 3), [2, 1, 0])
        XCTAssertEqual(DayScaleModel.lanes(close, most: 2), [1, nil, 0], "der kleinste Betrag gibt seinen Namen zuerst auf")
        XCTAssertEqual(DayScaleModel.lanes([], most: 2), [])
    }

    func testNextStepIsWhatIsMissing() throws {
        let store = BillingStore(fileURL: nil)
        store.replaceAll(with: SampleData.make())
        let offer = try XCTUnwrap(store.offers.first { $0.customer.name == SampleData.finalCustomer })
        XCTAssertEqual(store.nextStep(forOffer: offer.id), .write(offer: offer.id, isFinal: true))
        let customer = try XCTUnwrap(store.customers.first { $0.party.name == SampleData.finalCustomer })
        XCTAssertEqual(store.nextStep(for: customer), .write(offer: offer.id, isFinal: true))
        let late = try XCTUnwrap(store.invoices.first { store.status(of: $0) == .overdue })
        let debtor = try XCTUnwrap(store.customers.first { $0.party.name == late.customer.name })
        XCTAssertEqual(store.nextStep(for: debtor), .remind(late.id), "eine überfällige Rechnung geht vor")
    }

    func testSketchTicksAreWholeMetres() {
        XCTAssertEqual(WallMini.metreStep(12), 1)
        XCTAssertEqual(WallMini.metreStep(1), 5)
        XCTAssertEqual(WallMini.metreStep(0.4), 10)
    }

    func testEInvoiceStaysOnOneLine() {
        XCTAssertEqual("Die E-Rechnung".keepsHyphen, "Die E-\u{2060}Rechnung")
        XCTAssertEqual("AN-1 und PDF".keepsHyphen, "AN-1 und PDF")
    }

    func testSafetyNoteSaysWhatToDo() {
        XCTAssertEqual(PhotoSuggestionView.warning("wasser", advice: "Hahn zudrehen"), T("photo.safety.do", "Wasser", "Hahn zudrehen"))
    }

    func testJobShareAddsUpToTheOrder() throws {
        let store = BillingStore(fileURL: nil)
        store.replaceAll(with: SampleData.make())
        let offer = try XCTUnwrap(store.offers.first { $0.customer.name == SampleData.finalCustomer })
        let share = try XCTUnwrap(JobShare(try XCTUnwrap(store.timeline(forOffer: offer.id))))
        XCTAssertEqual(share.paid, 0.3, accuracy: 0.001)
        XCTAssertEqual(share.open, 0)
        XCTAssertFalse(share.isOverdue)
        let waiting = try XCTUnwrap(store.offers.first { store.status(of: $0) == .sent })
        XCTAssertNil(JobShare(try XCTUnwrap(store.timeline(forOffer: waiting.id))), "noch nichts berechnet: kein Maßstab")
    }

    /// Barlow hat kein schmales Leerzeichen; im Französischen riss es eine Lücke in „2 823,52 €“.
    func testFrenchAmountsUseSpacesTheFontKnows() {
        LanguageSettings.shared.select(.fr)
        for text in [282_352.euro, 282_352.wholeEuro] {
            XCTAssertFalse(text.contains("\u{202F}") || text.contains("\u{2009}"), text)
        }
        XCTAssertEqual("2\u{202F}823".plainSpaces, "2\u{00A0}823")
    }

    func testYearlySavingAndContactLinks() {
        XCTAssertEqual(MetrivaPaywall.saving(yearly: Decimal(13_499) / 100, monthly: Decimal(1_299) / 100), Decimal(2_089) / 100)
        XCTAssertNil(MetrivaPaywall.saving(yearly: 156, monthly: 13), "kein Vorteil: kein Satz")
        XCTAssertEqual(CustomerDetailView.contactURL("tel", "+49 (0)171 / 39 200-12")?.absoluteString, "tel:+491713920012")
        XCTAssertEqual(CustomerDetailView.contactURL("sms", "0171 3920012")?.absoluteString, "sms:01713920012")
        XCTAssertNil(CustomerDetailView.contactURL("tel", " "))
    }

    // MARK: Menüleiste

    func testBarDisappearsOnWritingAndSendingPages() {
        let navigator = Navigator()
        XCTAssertFalse(navigator.hidesBar)
        navigator.open(BillingDocument(kind: .invoice, number: "RE-1", issueDate: .now))
        XCTAssertTrue(navigator.hidesBar)
        navigator.closeAll()
        XCTAssertFalse(navigator.hidesBar)
    }

    // MARK: Dateien und Fragebogen

    func testSendFilesHoldXMLOnlyWhenAsked() throws {
        let sample = try sample("standard")
        let both = SendFiles.write(doc: sample.document, company: sample.company, includeXML: true)
        XCTAssertEqual(both.map(\.pathExtension), ["pdf", "xml"])
        let pdf = SendFiles.write(doc: sample.document, company: sample.company, includeXML: false)
        XCTAssertEqual(pdf.map(\.pathExtension), ["pdf"])
        XCTAssertFalse(FileManager.default.fileExists(atPath: both[1].path), "die alte XML bleibt nicht liegen")
        SharedFiles.removeAll()
        XCTAssertFalse(FileManager.default.fileExists(atPath: pdf[0].path))
    }

    /// P15: Zahlung, neues Logo und andere Sprache ändern die gesendete Rechnung nicht; heraus kommen dieselben Bytes.
    func testSentInvoiceComesOutAsItWasSent() throws {
        let store = Cases.store()
        let doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        defer {
            SharedFiles.removeAll()
            if let kept = SentArchive.directory?.appendingPathComponent(doc.id.uuidString) { try? FileManager.default.removeItem(at: kept) }
        }
        let files = SendFiles.write(doc: doc, company: store.company, includeXML: true)
        let sent = try files.map { try Data(contentsOf: $0) }
        store.markSent(doc.id, files: files)
        store.addPayment(Payment(date: .now, amountCents: 10_000), to: doc.id)
        var company = store.company
        company.party.name = "Neuer Name"
        store.saveCompany(company)
        LanguageSettings.shared.select(.en)
        let current = try XCTUnwrap(store.document(doc.id))
        let again = SendFiles.write(doc: current, company: store.issuer(for: current), includeXML: true)
        XCTAssertEqual(again.map(\.lastPathComponent), files.map(\.lastPathComponent))
        XCTAssertEqual(try again.map { try Data(contentsOf: $0) }, sent)
        XCTAssertEqual(SendFiles.pdf(doc: current, company: store.company).data, sent[0], "auch die Vorschau")
    }

    /// Ohne abgelegte Datei (von einer älteren Fassung gesendet) entsteht sie einmal mit den Beträgen vom Versand: 214,20 statt 114,20.
    func testOldSentInvoiceIsRebuiltWithTheAmountsOfItsDay() throws {
        let store = Cases.store()
        let doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        defer { if let kept = SentArchive.directory?.appendingPathComponent(doc.id.uuidString) { try? FileManager.default.removeItem(at: kept) } }
        store.markSent(doc.id, date: Cases.date(2026, 12, 2))
        store.addPayment(Payment(date: Cases.date(2026, 12, 9), amountCents: 10_000), to: doc.id)
        let current = try XCTUnwrap(store.document(doc.id))
        let made = SendFiles.pdf(doc: current, company: store.company).data
        let text = try XCTUnwrap(PDFDocument(data: made)?.string)
        XCTAssertTrue(text.contains("214,20"))
        XCTAssertFalse(text.contains("114,20"))
        XCTAssertEqual(SendFiles.pdf(doc: current, company: store.company).data, made)
    }

    /// P11: Abschlag mit Steuer, Rechnung ohne. Im PDF stehen alle Zahlen, die 115,74 ergeben.
    func testPDFExplainsPartialWithVATBeforeSmallBusiness() throws {
        let text = try text(sample("abschlag-vor-kleinunternehmer"))
        for amount in ["180,00", "54,00", "10,26", "64,26", "126,00", "115,74"] { XCTAssertTrue(text.contains(amount), amount) }
    }

    func testForeignCustomerShowsTheCountry() throws {
        XCTAssertTrue(DocumentPDF.lines(try sample("kunde-oesterreich").document.customer).hasSuffix("Österreich"))
        XCTAssertFalse(DocumentPDF.lines(Cases.customer()).contains("Deutschland"))
    }

    func testDeleteAllAlsoClearsSharedFiles() throws {
        let sample = try sample("standard")
        let files = SendFiles.write(doc: sample.document, company: sample.company, includeXML: true)
        XCTAssertTrue(FileManager.default.fileExists(atPath: files[0].path))
        let store = BillingStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent("handfest-loeschen-\(UUID().uuidString).json"))
        store.saveCompany(Cases.company())
        store.deleteAll()
        XCTAssertFalse(FileManager.default.fileExists(atPath: files[0].path))
        XCTAssertTrue(store.company.party.name.isEmpty)
    }

    /// Jede Antwort ändert etwas: „nur Firmen“ schaltet die XRechnung für neue Rechnungen ein.
    func testAnswerBusinessClientsTurnsOnEInvoice() {
        let store = BillingStore(fileURL: nil)
        AppRecipe.apply(OnboardingAnswers(values: ["clients": "private"]), to: store)
        XCTAssertFalse(store.company.prefersEInvoice)
        XCTAssertNil(store.draft(.invoice).wantsEInvoice)
        AppRecipe.apply(OnboardingAnswers(values: ["clients": "business"]), to: store)
        XCTAssertTrue(store.company.prefersEInvoice)
        XCTAssertEqual(store.draft(.invoice).wantsEInvoice, true)
    }

    // MARK: Beispieldaten

    func testSampleDocumentsForTheShotsExist() throws {
        let data = SampleData.make()
        let final = try XCTUnwrap(data.documents.first { $0.kind == .finalInvoice })
        XCTAssertEqual(final.deductions?.count, 1)
        XCTAssertTrue(data.documents.contains { $0.cancelledByNumber != nil })
        let draft = try XCTUnwrap(data.documents.first { $0.customer.name == SampleData.draftCustomer && $0.kind.isInvoice })
        XCTAssertTrue(Checklist.readyForEInvoice(draft, company: data.company))
        var gap = draft
        gap.customer.email = ""
        XCTAssertFalse(Checklist.readyForEInvoice(gap, company: data.company))
    }

    /// Die Beträge der Bilder: offen 2.823,52 €, davon 1.348,87 € überfällig; Auftrag Öztürk 1.072,41 € noch abzurechnen.
    func testSampleAmountsMatchTheDesign() throws {
        let store = BillingStore(fileURL: nil)
        store.replaceAll(with: SampleData.make())
        XCTAssertEqual(store.openSummary().open, 282_352)
        XCTAssertEqual(store.openSummary().overdue, 134_887)
        XCTAssertEqual(store.invoices(in: .drafts).map(\.totals.grossCents), [120_497])
        XCTAssertEqual(store.offers.filter { store.status(of: $0) == .sent }.reduce(0) { $0 + $1.totals.grossCents }, 507_416)
        let offer = try XCTUnwrap(store.offers.first { $0.customer.name == SampleData.finalCustomer })
        XCTAssertEqual(store.timeline(forOffer: offer.id)?.headline, .unbilled(107_241, paid: 45_960, of: 153_201))
        XCTAssertEqual(offer.workTitle, T("sample.work.backsplash"))
        XCTAssertEqual(SampleData.starter().documents.count, NewDocument.freeDocuments)
    }
}

import PDFKit
import PhotoCore
import XCTest
@testable import Handfest

/// Prüfbericht P3, D3 und D5: Was wirklich im PDF steht, wie der Zollstock teilt und was „Alle Daten löschen“ entfernt.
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

    // MARK: Zollstock

    func testRulerSharesMatchTheAmounts() {
        let widths = RulerBar.widths([75_000, 25_000], width: 360)
        XCTAssertEqual(widths[0], 270, accuracy: 0.001)
        XCTAssertEqual(widths[1], 90, accuracy: 0.001)
        XCTAssertEqual(RulerBar.widths([0, 0], width: 360), [0, 0])
    }

    func testRulerTicksAreFiveHundredEurosUntilTheyGetTooDense() {
        XCTAssertEqual(RulerBar.step(for: 0), 50_000)
        XCTAssertEqual(RulerBar.step(for: 700_000), 50_000)
        XCTAssertEqual(RulerBar.step(for: 2_000_000), 50_000)       // 40 Striche
        XCTAssertGreaterThan(RulerBar.step(for: 9_000_000), 50_000)
        for total in [100, 5_000_000, 90_000_000, 5_000_000_000] {
            XCTAssertLessThanOrEqual(total / RulerBar.step(for: total), 41, "\(total)")
        }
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
        let gap = try XCTUnwrap(data.documents.first { $0.kind.isInvoice && !$0.buyerReference.isEmpty && $0.customer.email.isEmpty })
        XCTAssertFalse(Checklist.readyForEInvoice(gap, company: data.company))
    }
}

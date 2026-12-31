import Foundation
import UIKit
import XCTest
@testable import Handfest

/// Unabhängige Vorprüfung P9–P16 und kleinere Funde. Alle Beträge sind von Hand gerechnet:
/// Angebot 2 × 90,00 = 180,00 netto + 19 % 34,20 = 214,20. Abschlag 30 %: 54,00 + 10,26 = 64,26. Rest 126,00 + 23,94 = 149,94.
@MainActor
final class VorpruefungTests: XCTestCase {
    private typealias Cases = EInvoiceCases
    override func setUp() async throws { LanguageSettings.shared.select(.de) }  // Vergleich mit den deutschen Texten
    override func tearDown() async throws { LanguageSettings.shared.select(.system) }

    private func date(_ m: Int, _ d: Int) -> Date { Cases.date(2026, m, d) }
    private func gaps(_ doc: BillingDocument, _ store: BillingStore) -> [ChecklistItem.Key] {
        store.checks(for: doc).filter { !$0.ok }.map(\.key)
    }
    private func current(_ doc: BillingDocument, _ store: BillingStore) throws -> BillingDocument { try XCTUnwrap(store.document(doc.id)) }

    /// Angebot 214,20 mit gesendetem und bezahltem Abschlag 64,26.
    private func jobWithPartial() throws -> (store: BillingStore, offer: BillingDocument, partial: BillingDocument) {
        let store = Cases.store()
        let offer = Cases.document(.offer, in: store, items: Cases.simpleItems())
        let partial = try XCTUnwrap(store.partialInvoice(from: offer.id, basisPoints: 3_000, date: date(12, 2)))
        store.markSent(partial.id, date: date(12, 2))
        store.markPaid(partial.id, date: date(12, 3))
        return (store, offer, try current(partial, store))
    }

    // MARK: P9 Kopie nach Storno

    func testCopyOfACancelledFinalStillDeductsThePartial() throws {
        let (store, offer, partial) = try jobWithPartial()
        let final = try XCTUnwrap(store.convertToInvoice(offer.id, date: date(12, 5)))
        store.markSent(final.id, date: date(12, 5))
        store.cancel(final.id, date: date(12, 6))
        let copy = try XCTUnwrap(store.duplicate(final.id, date: date(12, 7)))
        XCTAssertEqual(copy.kind, .finalInvoice)
        XCTAssertEqual(copy.deductions?.map(\.number), [partial.number])
        XCTAssertEqual(copy.totals.grossCents, 21_420)
        XCTAssertEqual(copy.totals.dueCents, 14_994)
        XCTAssertEqual(gaps(copy, store), [])
        XCTAssertTrue(XRechnungCII.xml(for: copy, company: store.company).contains("<ram:DuePayableAmount>149.94</ram:DuePayableAmount>"))
        // Umwandeln und noch einmal kopieren öffnen dieselbe Rechnung, statt den Auftrag doppelt abzurechnen.
        XCTAssertEqual(store.convertToInvoice(offer.id, date: date(12, 8))?.id, copy.id)
        XCTAssertEqual(store.duplicate(final.id, date: date(12, 8))?.id, copy.id)
    }

    func testCopyOfACancelledPartialBelongsToTheOffer() throws {
        let store = Cases.store()
        let offer = Cases.document(.offer, in: store, items: Cases.simpleItems())
        let partial = try XCTUnwrap(store.partialInvoice(from: offer.id, basisPoints: 3_000, date: date(12, 2)))
        store.markSent(partial.id, date: date(12, 2))
        store.cancel(partial.id, date: date(12, 3))
        let copy = try XCTUnwrap(store.duplicate(partial.id, date: date(12, 3)))
        XCTAssertEqual(copy.kind, .partialInvoice)
        XCTAssertEqual(copy.totals.dueCents, 6_426)
        store.markSent(copy.id, date: date(12, 4))
        store.markPaid(copy.id, date: date(12, 5))
        let final = try XCTUnwrap(store.convertToInvoice(offer.id, date: date(12, 9)))
        XCTAssertEqual(final.deductions?.map(\.number), [copy.number])
        XCTAssertEqual(final.totals.dueCents, 14_994)
    }

    func testCopyFirstThenCancelAndCopyOfTheStorno() throws {
        let (store, offer, _) = try jobWithPartial()
        let final = try XCTUnwrap(store.convertToInvoice(offer.id, date: date(12, 5)))
        store.markSent(final.id, date: date(12, 5))
        // Die Kopie einer gültigen Rechnung ist eine eigene Rechnung über den vollen Betrag …
        let copy = try XCTUnwrap(store.duplicate(final.id, date: date(12, 6)))
        XCTAssertEqual(copy.kind, .invoice)
        XCTAssertEqual(copy.totals.dueCents, 21_420)
        // … und tritt an die Stelle des Originals, sobald es storniert ist.
        let storno = try XCTUnwrap(store.cancel(final.id, date: date(12, 7)))
        XCTAssertEqual(try current(copy, store).totals.dueCents, 14_994)
        XCTAssertEqual(try current(copy, store).kind, .finalInvoice)
        store.delete(copy.id)
        XCTAssertEqual(try XCTUnwrap(store.duplicate(storno.id, date: date(12, 8))).totals.dueCents, 14_994, "Kopie der Stornorechnung")
    }

    func testPaymentOnTheCancelledInvoiceIsMentionedOnTheCopy() throws {
        let store = Cases.store()
        let doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        store.markSent(doc.id, date: date(12, 1))
        store.addPayment(Payment(date: date(12, 2), amountCents: 10_000), to: doc.id)
        store.cancel(doc.id, date: date(12, 3))
        let copy = try XCTUnwrap(store.duplicate(doc.id, date: date(12, 4)))
        XCTAssertEqual(copy.totals.dueCents, 21_420)
        XCTAssertEqual(store.paidCancelledInvoices(before: copy).map(\.number), [doc.number])
        XCTAssertEqual(store.paidCancelledInvoices(before: copy).first?.paidCents, 10_000)
    }

    // MARK: P10 Abschlag im Entwurf

    func testDraftPartialIsNotDeductedAndCannotFollowTheFinal() throws {
        let store = Cases.store()
        let offer = Cases.document(.offer, in: store, items: Cases.simpleItems())
        let partial = try XCTUnwrap(store.partialInvoice(from: offer.id, basisPoints: 3_000, date: date(12, 2)))
        let final = try XCTUnwrap(store.convertToInvoice(offer.id, date: date(12, 5)))
        XCTAssertEqual(final.totals.dueCents, 21_420)
        XCTAssertNil(final.deductions)
        XCTAssertEqual(store.undeductedPartials(of: final).map(\.id), [partial.id], "der Hinweis nennt den Entwurf")
        XCTAssertTrue(store.markSent(final.id, date: date(12, 5)))
        // Beides zusammen wären 278,46: Der Abschlag darf jetzt nicht mehr raus, wohl aber gelöscht werden.
        XCTAssertEqual(gaps(partial, store), [.partialTooLate])
        XCTAssertFalse(store.markSent(partial.id, date: date(12, 6)))
        XCTAssertNil(try current(partial, store).sentAt)
        XCTAssertTrue(store.delete(partial.id))
        XCTAssertEqual(store.invoices.map(\.totals.dueCents), [21_420], "nichts bleibt unberechnet")
    }

    /// Abschlag von 54,00 auf 90,00 netto geändert: 90,00 + 17,10 = 107,10; Rest 214,20 − 107,10 = 107,10.
    func testPartialChangedAfterConvertingIsDeductedAsSent() throws {
        let store = Cases.store()
        let offer = Cases.document(.offer, in: store, items: Cases.simpleItems())
        var partial = try XCTUnwrap(store.partialInvoice(from: offer.id, basisPoints: 3_000, date: date(12, 2)))
        let final = try XCTUnwrap(store.convertToInvoice(offer.id, date: date(12, 5)))
        partial.items[0].unitPriceCents = 9_000
        store.save(partial)
        store.markSent(partial.id, date: date(12, 6))
        XCTAssertEqual(try current(partial, store).totals.grossCents, 10_710)
        XCTAssertEqual(try current(final, store).prepaidCents, 10_710)
        XCTAssertEqual(try current(final, store).totals.dueCents, 10_710)
        // Eine Ansicht mit älterem Stand der Schlussrechnung kann den Abzug nicht zurückdrehen.
        var stale = final
        stale.note = "Danke"
        store.save(stale)
        XCTAssertEqual(try current(final, store).totals.dueCents, 10_710)
        XCTAssertEqual(try current(final, store).note, "Danke")
        store.markSent(final.id, date: date(12, 7))
        partial.items[0].unitPriceCents = 1
        store.save(partial)
        XCTAssertEqual(try current(partial, store).totals.grossCents, 10_710)
        XCTAssertFalse(store.delete(partial.id))
    }

    /// Dateien älterer Fassungen: Im Entwurf fällt der nie gesendete Abschlag heraus. Hat eine gesendete Schlussrechnung ihn
    /// schon abgezogen, ist er fest (sonst fehlten 64,26) und darf noch raus.
    func testOldFilesWithDeductedDraftPartials() throws {
        for finalWasSent in [false, true] {
            let source = Cases.store()
            let offer = Cases.document(.offer, in: source, items: Cases.simpleItems())
            let partial = try XCTUnwrap(source.partialInvoice(from: offer.id, basisPoints: 3_000, date: date(12, 2)))
            var old = source.data
            var final = Conversion.invoice(from: offer, number: "RE-2026-002", date: date(12, 5), paymentDays: 14)
            final.deduct([partial])
            if finalWasSent { final.sentAt = date(12, 5) }
            old.documents.append(final)
            let store = BillingStore(fileURL: nil)
            store.replaceAll(with: old.migrated())
            if finalWasSent {
                XCTAssertEqual(try current(final, store).totals.dueCents, 14_994)
                XCTAssertEqual(store.rights(for: partial), BillingStore.Rights(edit: false, delete: false, cancel: false, pay: false))
                XCTAssertFalse(store.delete(partial.id))
                XCTAssertTrue(store.markSent(partial.id, date: date(12, 8)))
            } else {
                XCTAssertEqual(try current(final, store).totals.dueCents, 21_420)
            }
        }
    }

    // MARK: P11 Kleinunternehmer umschalten

    /// Artikel 100,00 + Position 180,00 = 280,00 netto, 19 % = 53,20, zusammen 333,20.
    func testLeavingSmallBusinessChargesVATEverywhere() throws {
        let store = Cases.store(Cases.company(smallBusiness: true))
        let offer = Cases.document(.offer, in: store, items: Cases.simpleItems())
        XCTAssertEqual(try current(offer, store).totals.grossCents, 18_000)
        store.saveArticle(Article(item: LineItem(title: "Anfahrt", unitPriceCents: 10_000, tax: .smallBusiness)))
        let sent = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        store.markSent(sent.id, date: date(12, 1))
        store.saveCompany(Cases.company())

        let invoice = try XCTUnwrap(store.convertToInvoice(offer.id, date: date(12, 9)))
        XCTAssertEqual([invoice.totals.taxBasisCents, invoice.totals.taxCents, invoice.totals.dueCents], [18_000, 3_420, 21_420])
        XCTAssertFalse(invoice.note.contains("§ 19"), "kein Satz zum Kleinunternehmer neben berechneter Steuer")
        let mixed = Cases.document(.invoice, in: store, items: [try XCTUnwrap(store.articles.first).item] + Cases.simpleItems())
        let totals = try current(mixed, store).totals
        XCTAssertEqual([totals.taxBasisCents, totals.taxCents, totals.grossCents], [28_000, 5_320, 33_320])
        XCTAssertFalse(XRechnungCII.xml(for: try current(mixed, store), company: store.company).contains("Kleinunternehmer"))
        XCTAssertEqual(gaps(try current(mixed, store), store), [])
        XCTAssertEqual(try current(sent, store).totals.grossCents, 18_000, "gesendet bleibt gesendet")
    }

    func testBecomingSmallBusinessRemovesVATEverywhereAndBack() throws {
        let store = Cases.store()
        let offer = Cases.document(.offer, in: store, items: Cases.simpleItems(tax: .reduced))
        let draft = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        store.saveArticle(Article(item: LineItem(title: "Buch", unitPriceCents: 2_000, tax: .reduced)))
        store.saveCompany(Cases.company(smallBusiness: true))
        let small = try current(draft, store)
        XCTAssertEqual([small.totals.taxBasisCents, small.totals.taxCents, small.totals.dueCents], [18_000, 0, 18_000])
        XCTAssertEqual(try current(offer, store).totals.grossCents, 18_000)
        XCTAssertTrue(small.note.contains("§ 19 UStG"))
        XCTAssertEqual(gaps(small, store), [])
        // Blatt, PDF und XML nennen denselben Betrag.
        XCTAssertEqual(DocumentSums(small).total.cents, 18_000)
        XCTAssertTrue(XRechnungCII.xml(for: small, company: store.company).contains("<ram:DuePayableAmount>180.00</ram:DuePayableAmount>"))
        // Zurück: Der ermäßigte Satz ist wieder da. 180,00 + 7 % 12,60 = 192,60.
        store.saveCompany(Cases.company())
        XCTAssertEqual(try current(offer, store).totals.grossCents, 19_260)
        XCTAssertEqual(store.articles.first?.item.tax, .reduced)
        XCTAssertEqual(try current(draft, store).note, "")
    }

    /// Abschlag noch mit Steuer (54,00 + 10,26), Rechnung ohne: 180,00 − 64,26 = 115,74 = 126,00 − 10,26.
    func testPartialWithVATThenSmallBusinessExplainsTheRest() throws {
        let sample = try XCTUnwrap(Cases.all().first { $0.name == "abschlag-vor-kleinunternehmer" })
        XCTAssertEqual(sample.document.totals.dueCents, 11_574)
        let sums = DocumentSums(sample.document)
        XCTAssertEqual(sums.rest.map(\.cents), [12_600, -1_026], "die Zeilen ergeben die Endsumme")
        XCTAssertEqual(sums.total.cents, 11_574)
        XCTAssertTrue(sample.document.hasMixedTaxStatus)
        XCTAssertTrue(sample.xml.contains("<ram:DuePayableAmount>115.74</ram:DuePayableAmount>"))
        // Umgekehrt: Abschlag 54,00 ohne Steuer, Rechnung 214,20 → 160,20 = 126,00 + 34,20.
        let back = try XCTUnwrap(Cases.all().first { $0.name == "abschlag-vor-regelbesteuerung" })
        XCTAssertEqual(back.document.totals.dueCents, 16_020)
        XCTAssertEqual(DocumentSums(back.document).rest.map(\.cents), [12_600, 3_420])
    }

    func testChecklistReportsWrongRatesAndAContradictingNote() {
        let store = Cases.store()
        var doc = Cases.document(.invoice, in: store, items: Cases.simpleItems(tax: .smallBusiness))
        doc.items[0].tax = .smallBusiness
        XCTAssertEqual(Checklist.check(doc, company: store.company).filter { !$0.ok }.map(\.key), [.taxRate])
        doc.items[0].tax = .full
        doc.note = "Nach § 19 Abs. 1 UStG ohne Steuer, wie besprochen"
        XCTAssertEqual(Checklist.check(doc, company: store.company).filter { !$0.ok }.map(\.key), [.taxNote])
        XCTAssertFalse(Checklist.readyForPDF(doc, company: store.company))
    }

    func testOldFileWithMixedRatesIsAligned() {
        var old = BillingData()
        old.company = Cases.company()
        old.articles = [Article(item: LineItem(title: "Anfahrt", unitPriceCents: 10_000, tax: .smallBusiness))]
        var draft = BillingDocument(kind: .invoice, number: "RE-2026-001", issueDate: date(12, 1))
        draft.items = Cases.simpleItems(tax: .smallBusiness)
        old.documents = [draft]
        XCTAssertEqual(old.migrated().articles[0].item.tax, .full)
        XCTAssertEqual(old.migrated().documents[0].totals.grossCents, 21_420)
    }

    // MARK: P12 Kundenverzeichnis

    func testOldOfferDoesNotOverwriteTheCustomerDirectory() throws {
        let store = Cases.store()
        var offer = Cases.document(.offer, in: store, items: Cases.simpleItems())
        var entry = try XCTUnwrap(store.customers.first)
        entry.party.street = "Neue Str. 9"
        entry.party.email = "neu@berg.example"
        store.saveCustomer(entry)
        offer.note = "nur die Notiz"
        store.save(offer)
        XCTAssertEqual(store.customers.map(\.party.street), ["Neue Str. 9"])
        XCTAssertEqual(store.customers.map(\.party.email), ["neu@berg.example"])
    }

    func testTwoCustomersWithTheSameNameStayApart() throws {
        let store = Cases.store()
        func invoice(_ street: String, _ postcode: String, _ city: String, email: String = "") -> BillingDocument {
            var doc = store.draft(.invoice, date: date(12, 1))
            doc.customer = Party(name: "Müller", street: street, postcode: postcode, city: city, email: email)
            doc.items = Cases.simpleItems()
            store.save(doc)
            return doc
        }
        var kassel = invoice("Weg 1", "34117", "Kassel")
        let berlin = invoice("Allee 2", "10115", "Berlin")
        XCTAssertEqual(Set(store.customers.map(\.party.city)), ["Kassel", "Berlin"])
        let entry = try XCTUnwrap(store.customers.first { $0.party.city == "Berlin" })
        XCTAssertEqual(store.documents(for: entry).map(\.id), [berlin.id])
        // Leeres wird ergänzt, Vorhandenes nicht geändert.
        kassel.customer.email = "mueller@kassel.example"
        store.save(kassel)
        XCTAssertEqual(store.customers.count, 2)
        XCTAssertEqual(store.customers.first { $0.party.city == "Kassel" }?.party.email, "mueller@kassel.example")
        kassel.customer.email = "anders@kassel.example"
        store.save(kassel)
        XCTAssertEqual(store.customers.first { $0.party.city == "Kassel" }?.party.email, "mueller@kassel.example")
    }

    // MARK: P13 Lesefehler und Schreibfehler

    private func folder() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("handfest-lesen-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    func testTwoReadErrorsKeepBothFilesAndSaySo() throws {
        let folder = try folder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appendingPathComponent("daten.json")
        try Data("kaputt".utf8).write(to: url)
        var store = BillingStore(fileURL: url)
        XCTAssertEqual(store.loadProblem, .damaged(backup: BillingStore.backupURL(for: url)))
        store.saveCompany(Cases.company())
        let doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        XCTAssertEqual(doc.number, "RE-2026-001")

        // Zweiter Lesefehler: Eine neuere Fassung schrieb eine unbekannte Dokumentart.
        let second = Data(try String(contentsOf: url, encoding: .utf8)
            .replacingOccurrences(of: "\"kind\":\"invoice\"", with: "\"kind\":\"neueArt\"").utf8)
        try second.write(to: url)
        store = BillingStore(fileURL: url)
        XCTAssertEqual(store.loadProblem, .damaged(backup: BillingStore.backupURL(for: url, number: 2)))
        XCTAssertEqual(try Data(contentsOf: url), second, "nur laden ändert nichts")
        XCTAssertEqual(store.nextNumber(for: .invoice, date: date(12, 5)), "RE-2026-002", "die alte Nummer bleibt vergeben")
        store.saveCompany(Cases.company())
        XCTAssertEqual(try Data(contentsOf: BillingStore.backupURL(for: url)), Data("kaputt".utf8))
        XCTAssertEqual(try Data(contentsOf: BillingStore.backupURL(for: url, number: 2)), second)
        store.acknowledgeLoadProblem()
        XCTAssertNil(store.loadProblem)
        store.deleteAll()
        XCTAssertEqual(BillingStore.backups(for: url), [], "„Alle Daten löschen“ nimmt auch die Kopien mit")
    }

    /// Datei da, aber gerade nicht lesbar (hier: ein Ordner an ihrer Stelle): nichts schreiben, später noch einmal lesen.
    func testUnreachableFileIsNeverOverwritten() throws {
        let folder = try folder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appendingPathComponent("daten.json")
        let before = BillingStore(fileURL: url)
        before.saveCompany(Cases.company())
        let good = try Data(contentsOf: url)
        try FileManager.default.removeItem(at: url)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        let store = BillingStore(fileURL: url)
        XCTAssertEqual(store.loadProblem, .unavailable)
        store.saveCompany(Company())
        XCTAssertTrue(store.saveFailed)
        try FileManager.default.removeItem(at: url)
        try good.write(to: url)
        store.retrySaving()
        XCTAssertEqual(try Data(contentsOf: url), good, "erst lesen, dann schreiben")
        store.retryLoading()
        XCTAssertNil(store.loadProblem)
        XCTAssertEqual(store.company.party.name, "Malerbetrieb Kraus")
    }

    func testFailedSavingIsReportedAndRetried() throws {
        let folder = try folder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let blocker = folder.appendingPathComponent("belegt")
        try Data("x".utf8).write(to: blocker)
        let url = blocker.appendingPathComponent("daten.json")
        let store = BillingStore(fileURL: url)
        store.saveCompany(Cases.company())
        XCTAssertTrue(store.saveFailed)
        try FileManager.default.removeItem(at: blocker)
        store.retrySaving()
        XCTAssertFalse(store.saveFailed)
        XCTAssertEqual(BillingStore(fileURL: url).company.party.name, "Malerbetrieb Kraus")
    }

    /// Speicher in einem eigenen Unterordner. Liegt an dessen Stelle eine Datei (`block`), scheitert jedes Schreiben und Löschen darin.
    private func blockable(in folder: URL) throws -> (store: BillingStore, block: () throws -> Void, free: () throws -> Void) {
        let inner = folder.appendingPathComponent("daten", isDirectory: true)
        let store = BillingStore(fileURL: inner.appendingPathComponent("daten.json"))
        store.saveCompany(Cases.company())
        XCTAssertFalse(store.saveFailed)
        return (store, {
            try FileManager.default.removeItem(at: inner)
            try Data("x".utf8).write(to: folder.appendingPathComponent("daten"))
        }, { try FileManager.default.removeItem(at: folder.appendingPathComponent("daten")) })
    }

    /// Bilder verschwinden erst, wenn die Änderung dazu gesichert ist: Sonst fehlten sie der alten Fassung beim nächsten Start.
    func testPicturesStayUntilTheChangeIsSaved() throws {
        let folder = try folder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let (store, block, free) = try blockable(in: folder)
        let dot = UIGraphicsImageRenderer(size: CGSize(width: 8, height: 8)).image { $0.fill(CGRect(x: 0, y: 0, width: 8, height: 8)) }
        let photo = try XCTUnwrap(ImageStore.save(dot, prefix: "foto-test"))
        defer { ImageStore.delete(photo) }
        var doc = Cases.document(.offer, in: store, items: Cases.simpleItems())
        doc.photoFileNames = [photo]
        doc.hasSignature = ImageStore.saveSignature(dot, for: doc.id)
        let signature = ImageStore.signatureName(for: doc.id)
        defer { ImageStore.delete(signature) }
        store.save(doc)

        // Vorgemerkt, aber noch im Dokument: Nichts verschwindet.
        store.discardImage(photo)
        store.retrySaving()
        XCTAssertNotNil(ImageStore.load(photo))

        try block()
        XCTAssertTrue(store.delete(doc.id))
        XCTAssertTrue(store.saveFailed)
        XCTAssertNotNil(ImageStore.load(photo))
        XCTAssertNotNil(ImageStore.load(signature))

        try free()
        store.retrySaving()
        XCTAssertFalse(store.saveFailed)
        XCTAssertNil(ImageStore.load(photo))
        XCTAssertNil(ImageStore.load(signature))
    }

    /// „Alle Daten löschen“ sagt nur dann „gelöscht“, wenn es stimmt; sonst ist alles noch da.
    func testFailedDeleteAllKeepsEverything() throws {
        let folder = try folder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let (store, block, free) = try blockable(in: folder)
        try block()
        XCTAssertFalse(store.deleteAll())
        XCTAssertTrue(store.saveFailed)
        XCTAssertEqual(store.company.party.name, "Malerbetrieb Kraus")
        try free()
        XCTAssertTrue(store.deleteAll())
        XCTAssertFalse(store.saveFailed)
        XCTAssertTrue(store.company.party.name.isEmpty)
    }

    // MARK: P14 Prüfliste

    /// Diese Grenzfälle sperrt die Prüfliste; alle anderen prüft `qa/e-rechnung-pruefen.sh` gegen das amtliche Regelwerk.
    func testEdgeCasesAreBlockedOrCheckedByTheRules() throws {
        let blocked: [String: [ChecklistItem.Key]] = [
            "ustid-unbekanntes-land": [.buyerVatID], "ustid-mit-text": [.buyerVatID], "titel-nur-steuerzeichen": [.items],
            "titel-unsichtbar": [.items], "ort-nur-steuerzeichen": [.buyerAddress], "kunde-nur-steuerzeichen": [.buyerName],
            "land-unbekannt": [.buyerAddress], "referenz-unsichtbar": [.buyerReference], "nummer-doppelt-mit-leerzeichen": [.number],
            "skonto-null": [.skonto], "skonto-nach-zahlungsziel": [.skonto], "zeitraum-rueckwaerts": [.serviceDate], "ohne-leistungsdatum": [.serviceDate]
        ]
        let edges = Cases.edgeCases()
        XCTAssertEqual(edges.count, 30)
        for edge in edges { XCTAssertEqual(edge.gaps, blocked[edge.sample.name] ?? [], edge.sample.name) }
        let cancelling = try XCTUnwrap(edges.first { $0.sample.name == "rabatt-hebt-sich-auf" })
        XCTAssertTrue(cancelling.sample.xml.contains("<ram:AllowanceTotalAmount>0.00</ram:AllowanceTotalAmount>"))
    }

    /// Eine IBAN mit falscher Prüfziffer (DE03 statt DE02) darf auf kein PDF und in keinen Zahlcode; ganz ohne IBAN geht das PDF.
    func testWrongIBANBlocksThePDFToo() {
        var company = Cases.company()
        let doc = Cases.document(.invoice, in: Cases.store(), items: Cases.simpleItems())
        company.iban = "DE03 1203 0000 0000 2020 51"
        XCTAssertFalse(Checklist.readyForPDF(doc, company: company))
        XCTAssertNil(GiroCode.payload(for: doc, company: company))
        company.iban = ""
        XCTAssertTrue(Checklist.readyForPDF(doc, company: company))
        XCTAssertFalse(Checklist.readyForEInvoice(doc, company: company))
    }

    func testNumberWithTrailingSpaceCountsAsUsed() {
        XCTAssertEqual(Numbering.next(prefix: "RE", year: 2026, existing: ["RE-2026-004 "]), "RE-2026-005")
    }

    // MARK: P1 Weg über den Hauptknopf

    func testMainButtonLeadsToTheGapThenSends() throws {
        let store = Cases.store()
        var doc = Cases.document(.invoice, in: store, items: Cases.simpleItems(tax: .reverseCharge))
        doc.note = T(TaxNote.reverseCharge.textKey)
        doc.customer.email = ""
        store.save(doc)
        func now(_ day: Date? = nil) throws -> SendSituation {
            let doc = try current(doc, store)
            return SendSituation(doc: doc, checks: store.checks(for: doc), today: day ?? date(12, 2))
        }
        XCTAssertEqual(try now().step, .fix(.buyerEmail))
        XCTAssertFalse(try now().shareXML)
        XCTAssertTrue(try now().allowsPDFOnly)
        doc.customer.email = "rechnung@berg.example"
        store.save(doc)
        XCTAssertEqual(try now().step, .fix(.buyerVatID))
        doc.customer.vatID = "DE987654321"
        store.save(doc)
        XCTAssertEqual(try now().step, .send)
        XCTAssertTrue(try now().shareXML)
        store.markSent(doc.id, date: date(12, 2))
        XCTAssertEqual(try now(date(12, 20)).step, .remind)
        // Fehlt etwas, das auch das PDF braucht, geht auch das PDF allein nicht.
        var open = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        open.customer.city = ""
        XCTAssertFalse(SendSituation(doc: open, checks: store.checks(for: open)).allowsPDFOnly)
    }

    // MARK: P4 und P16 Rechte je Dokument

    func testMenuRightsFollowTheState() throws {
        let store = Cases.store()
        let doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        XCTAssertEqual(store.rights(for: doc), BillingStore.Rights(edit: true, delete: true, cancel: false, pay: false), "Entwurf: erst senden, dann bezahlen")
        store.markSent(doc.id, date: date(12, 2))
        XCTAssertEqual(store.rights(for: try current(doc, store)), BillingStore.Rights(edit: false, delete: false, cancel: true, pay: true))
        store.markPaid(doc.id, date: date(12, 3))
        XCTAssertEqual(store.rights(for: try current(doc, store)), BillingStore.Rights(edit: false, delete: false, cancel: true, pay: false))
        store.cancel(doc.id, date: date(12, 4))
        XCTAssertEqual(store.rights(for: try current(doc, store)), BillingStore.Rights(edit: false, delete: false, cancel: false, pay: false))
    }

    /// Bezahlt, aber nie als gesendet markiert (ältere Fassungen): fest, solange die Zahlung dasteht, und die Nummer ist vergeben.
    func testPaidDraftIsLockedAndKeepsItsNumber() throws {
        let store = Cases.store()
        var doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        store.markPaid(doc.id, date: date(12, 3))
        doc = try current(doc, store)
        XCTAssertEqual(DocumentStatus.of(doc), .paid)
        XCTAssertTrue(doc.isLocked)
        XCTAssertFalse(store.delete(doc.id))
        // Lücken werden durch die Zahlung nicht übergangen.
        var gap = doc
        gap.customer.city = ""
        XCTAssertEqual(SendSituation(doc: gap, checks: store.checks(for: gap)).step, .fix(.buyerAddress))
        var changed = doc
        changed.items[0].unitPriceCents = 1
        store.save(changed)
        XCTAssertEqual(try current(doc, store).totals.grossCents, 21_420)
        changed.payments = []
        store.save(changed)
        XCTAssertTrue(store.delete(doc.id), "ohne Zahlung wieder ein Entwurf")
        XCTAssertEqual(store.nextNumber(for: .invoice, date: date(12, 5)), "RE-2026-002")
        let second = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        store.addPayment(Payment(date: date(12, 5), amountCents: 100), to: second.id)
        XCTAssertEqual(store.data.usedNumbers, ["RE-2026-001", "RE-2026-002"], "vergeben, sobald Geld da ist")
    }

    // MARK: P15 Gesendet bleibt gesendet

    func testLaterPaymentsDoNotChangeTheSentInvoice() throws {
        let store = Cases.store()
        var doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        doc.payments = [Payment(date: date(12, 1), amountCents: 5_000)]
        store.save(doc)
        store.markSent(doc.id, date: date(12, 2))
        let before = XRechnungCII.xml(for: try current(doc, store).asIssued, company: store.company)
        XCTAssertTrue(before.contains("<ram:DuePayableAmount>164.20</ram:DuePayableAmount>"))  // 214,20 − 50,00 Anzahlung
        store.addPayment(Payment(date: date(12, 9), amountCents: 10_000), to: doc.id)
        XCTAssertEqual(try current(doc, store).totals.dueCents, 6_420)
        XCTAssertEqual(XRechnungCII.xml(for: try current(doc, store).asIssued, company: store.company), before)
        XCTAssertEqual(DocumentSums(try current(doc, store).asIssued).total.cents, 16_420)
        store.cancel(doc.id, date: date(12, 10))
        XCTAssertEqual(XRechnungCII.xml(for: try current(doc, store).asIssued, company: store.company), before)
    }

    func testSentFilesAreKeptOnceAndNeverReplaced() throws {
        let store = Cases.store()
        let doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        let folder = try folder()
        defer {
            try? FileManager.default.removeItem(at: folder)
            if let kept = SentArchive.directory?.appendingPathComponent(doc.id.uuidString) { try? FileManager.default.removeItem(at: kept) }
        }
        let pdf = folder.appendingPathComponent("Rechnung_1.pdf"), xml = folder.appendingPathComponent("Rechnung_1.xml")
        try Data("PDF wie verschickt".utf8).write(to: pdf)
        try Data("XML wie verschickt".utf8).write(to: xml)
        store.markSent(doc.id, date: date(12, 2), files: [pdf, xml])
        try Data("neu erzeugt".utf8).write(to: pdf)
        store.markSent(doc.id, date: date(12, 9), files: [pdf])
        SentArchive.keep([pdf], for: doc.id)
        XCTAssertEqual(try current(doc, store).sentAt, date(12, 2), "der erste Versand zählt")
        XCTAssertEqual(try Data(contentsOf: XCTUnwrap(SentArchive.file("pdf", for: doc.id))), Data("PDF wie verschickt".utf8))
        XCTAssertEqual(try Data(contentsOf: XCTUnwrap(SentArchive.file("xml", for: doc.id))), Data("XML wie verschickt".utf8))
    }

    func testLogoOfASentInvoiceIsNotDeleted() throws {
        var company = Cases.company()
        company.logoFileName = "logo-alt.png"
        let store = Cases.store(company)
        let doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        XCTAssertFalse(store.isLogoInUse("logo-alt.png"))
        store.markSent(doc.id, date: date(12, 2))
        company.logoFileName = "logo-neu.png"
        store.saveCompany(company)
        XCTAssertTrue(store.isLogoInUse("logo-alt.png"))
        XCTAssertFalse(store.isLogoInUse("logo-neu.png"))
    }

    // MARK: Abschläge über zusammen 100 %

    /// 33 + 33 + 34 % ergäben −0,01 €: Der dritte Abschlag ist keiner mehr, sondern die Schlussrechnung.
    /// 838,25 und 20,00 netto → 159,27 + 1,40 = 1.018,92. 33 %: 276,62 + 52,56 + 6,60 + 0,46 = 336,24, zweimal 672,48; Rest 346,44.
    func testPartialsNeverReachTheWholeAmount() throws {
        let store = Cases.store()
        let offer = Cases.document(.offer, in: store, items: Cases.items())
        for day in [2, 3] {
            let partial = try XCTUnwrap(store.partialInvoice(from: offer.id, basisPoints: 3_300, date: date(12, day)))
            XCTAssertEqual(partial.totals.grossCents, 33_624)
            store.markSent(partial.id, date: date(12, day))
        }
        XCTAssertNil(store.partialInvoice(from: offer.id, basisPoints: 3_400, date: date(12, 4)))
        XCTAssertEqual(try XCTUnwrap(store.convertToInvoice(offer.id, date: date(12, 5))).totals.dueCents, 34_644)
    }
}

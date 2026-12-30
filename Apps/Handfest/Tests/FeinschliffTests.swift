import XCTest
import UIKit
import PhotoCore
@testable import Handfest

/// Zweite Runde nach dem Prüfbericht: Eingabegrenzen, Tageswechsel, Gratis-Grenze, Hinweise für Privatkunden,
/// Löschen, Texte des Kerns und Schrift.
@MainActor
final class FeinschliffTests: XCTestCase {
    private func date(_ year: Int, _ month: Int, _ day: Int, hour: Int = 12) -> Date {
        Calendar.current.date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
    }

    private let labour = LineItem(title: "Arbeitsstunde", quantityMilli: 2_000, unit: .hour, unitPriceCents: 5_000)
    private let material = LineItem(title: "Armatur", unitPriceCents: 10_000)

    private func invoice(_ store: BillingStore, customer: Party = Party(name: "Petra Wagner"), on day: Date) -> BillingDocument {
        var doc = store.draft(.invoice, date: day)
        doc.customer = customer
        doc.items = [labour, material]
        store.save(doc)
        return doc
    }

    // MARK: Eingaben

    func testLineNetRejectsNonsenseAndHugeNumbers() {
        XCTAssertEqual(Input.lineNet(quantity: "2,5", price: "65,00"), 16_250)
        XCTAssertNil(Input.lineNet(quantity: "", price: "65"))
        XCTAssertNil(Input.lineNet(quantity: "zwei", price: "65"))
        XCTAssertNil(Input.lineNet(quantity: "1", price: "999999999999"))
        XCTAssertNil(Input.lineNet(quantity: "99999", price: "9999999"), "einzeln erlaubt, zusammen zu groß")
    }

    func testPaymentAmount() {
        XCTAssertEqual(Input.payment("", dueCents: 5_000), 5_000, "leer = der ganze Rest")
        XCTAssertEqual(Input.payment("12,50", dueCents: 5_000), 1_250)
        XCTAssertNil(Input.payment("abc", dueCents: 5_000))
        XCTAssertNil(Input.payment("0", dueCents: 5_000))
        XCTAssertNil(Input.payment("-3", dueCents: 5_000))
        XCTAssertNil(Input.payment("", dueCents: 0))
    }

    func testPhotoPricesAreLimited() {
        XCTAssertEqual(PhotoItems.cents(79.6), 8_000)
        XCTAssertEqual(PhotoItems.cents(-5), 0)
        XCTAssertEqual(PhotoItems.cents(.nan), 0)
        XCTAssertEqual(PhotoItems.cents(.infinity), 0)
        XCTAssertEqual(PhotoItems.cents(1e30), 100_000_000)
    }

    // MARK: Rückgängig, Maßstab, Datum im Satz

    func testDeletedItemReturnsToItsPlace() {
        let items = ["A", "B", "C"].map { LineItem(title: $0, unitPriceCents: 100) }
        var doc = BillingStore(fileURL: nil).draft(.offer)
        doc.items = [items[0], items[2]]
        doc.restoreItem(items[1], at: 1)
        XCTAssertEqual(doc.items.map(\.title), ["A", "B", "C"])
        doc.restoreItem(items[1], at: 0)
        XCTAssertEqual(doc.items.count, 3, "nie doppelt")
        doc.items = []
        doc.restoreItem(items[2], at: 2)
        XCTAssertEqual(doc.items.map(\.title), ["C"], "inzwischen kürzere Liste")
    }

    func testDeletedArticleReturnsToItsPlace() throws {
        let store = BillingStore(fileURL: nil)
        store.articles.map(\.id).forEach(store.deleteArticle)
        for title in ["A", "B", "C"] { store.saveArticle(Article(item: LineItem(title: title, unitPriceCents: 100))) }
        let middle = try XCTUnwrap(store.articles.first { $0.item.title == "B" })
        store.deleteArticle(middle.id)
        store.restoreArticle(middle, at: 1)
        store.restoreArticle(middle, at: 1)
        XCTAssertEqual(store.articles.map(\.item.title), ["A", "B", "C"])
    }

    func testShareStaysWithinTheScale() {
        let much = JobShare(paid: 1.4, open: 0.5, isOverdue: false)
        XCTAssertEqual(much.paid, 1)
        XCTAssertEqual(much.open, 0)
        XCTAssertEqual(JobShare(paid: 0, open: 0.25, isOverdue: true).open, 0.25)
    }

    /// „bis 27.12.. Bitte prüfen“: Das kurze Datum endet im Deutschen schon auf Punkt.
    func testDateAtTheEndOfASentenceHasOneFullStop() {
        defer { LanguageSettings.shared.select(.de) }
        for language in AppLanguageChoice.allCases where language != .system {
            LanguageSettings.shared.select(language)
            let day = DocumentPDF.date(date(2026, 12, 27))
            for text in [T("pay.how.terms", "2", day), T("pay.skonto.ask.message", 920.euro, "2", day)] {
                XCTAssertTrue(text.contains(day), text)
                XCTAssertFalse(text.contains(".."), text)
            }
        }
    }

    // MARK: Tage

    /// Die App bleibt über Nacht offen: Am nächsten Morgen ist die Rechnung überfällig, ohne dass jemand etwas antippt.
    func testDayChangeMakesInvoiceOverdue() throws {
        let store = BillingStore(fileURL: nil)
        var doc = invoice(store, on: date(2026, 12, 1))
        doc.dueDate = date(2026, 12, 15)
        store.save(doc)
        store.markSent(doc.id, date: date(2026, 12, 1))
        let sent = try XCTUnwrap(store.document(doc.id))
        store.refreshDay(date(2026, 12, 15, hour: 23))
        XCTAssertEqual(store.status(of: sent), .sent)
        XCTAssertEqual(store.openSummary().overdue, 0)
        store.refreshDay(date(2026, 12, 16, hour: 1))
        XCTAssertEqual(store.status(of: sent), .overdue)
        XCTAssertEqual(store.openSummary().overdue, sent.totals.dueCents)
    }

    func testDatesAreStoredAtNoon() throws {
        let store = BillingStore(fileURL: nil)
        let doc = store.draft(.invoice, date: date(2026, 12, 31, hour: 23))
        XCTAssertEqual(Calendar.current.component(.hour, from: doc.issueDate), 12)
        XCTAssertTrue(Calendar.current.isDate(doc.issueDate, inSameDayAs: date(2026, 12, 31)))
        XCTAssertTrue(doc.number.contains("2026"))
        XCTAssertEqual(XRechnungCII.germanDate(doc.issueDate), "31.12.2026")
    }

    func testOfferExpiresOnlyAfterItsLastDayAndWithoutAnswer() throws {
        let store = BillingStore(fileURL: nil)
        var offer = store.draft(.offer, date: date(2026, 11, 1))
        offer.customer = Party(name: "Lenz")
        offer.items = [labour]
        offer.dueDate = date(2026, 12, 1)
        store.save(offer)
        store.refreshDay(date(2026, 12, 2))
        XCTAssertFalse(store.isExpired(try XCTUnwrap(store.document(offer.id))), "ein Entwurf läuft nicht ab")
        store.markSent(offer.id, date: date(2026, 11, 1))
        store.refreshDay(date(2026, 12, 1, hour: 22))
        XCTAssertFalse(store.isExpired(try XCTUnwrap(store.document(offer.id))))
        store.refreshDay(date(2026, 12, 2))
        XCTAssertTrue(store.isExpired(try XCTUnwrap(store.document(offer.id))))
        store.setDecision(.accepted, for: offer.id)
        XCTAssertFalse(store.isExpired(try XCTUnwrap(store.document(offer.id))))
    }

    func testReminderSignatureChangesWithDateAndLanguage() {
        var doc = BillingDocument(kind: .invoice, number: "RE-2026-001", issueDate: date(2026, 12, 1))
        doc.items = [material]
        doc.sentAt = date(2026, 12, 1)
        doc.dueDate = date(2026, 12, 15)
        let before = InvoiceReminders.signature([doc], language: "de")
        XCTAssertNotEqual(before, InvoiceReminders.signature([doc], language: "en"))
        doc.dueDate = date(2026, 12, 20)
        XCTAssertNotEqual(before, InvoiceReminders.signature([doc], language: "de"))
    }

    func testFirstDocumentsComeInTheOrderTheyWereWritten() {
        let store = BillingStore(fileURL: nil)
        _ = invoice(store, customer: Party(name: "Erster"), on: date(2026, 12, 1, hour: 8))
        _ = invoice(store, customer: Party(name: "Zweiter"), on: date(2026, 12, 1, hour: 9))
        XCTAssertEqual(store.firstDocuments(3).map(\.customer.name), ["Erster", "Zweiter"])
    }

    // MARK: Gratis-Grenze

    func testDuplicatesCountButCorrectionsAreAlwaysFree() throws {
        let store = BillingStore(fileURL: nil)
        let first = invoice(store, on: date(2026, 12, 1))
        _ = invoice(store, on: date(2026, 12, 2))
        XCTAssertTrue(NewDocument.isFree(copying: first.id, store: store))
        _ = invoice(store, on: date(2026, 12, 3))
        XCTAssertFalse(NewDocument.isFree(copying: first.id, store: store), "die vierte Rechnung braucht das Abo, auch als Kopie")
        store.markSent(first.id, date: date(2026, 12, 3))
        let storno = try XCTUnwrap(store.cancel(first.id, date: date(2026, 12, 4)))
        XCTAssertEqual(store.documentCount, 3, "eine Stornorechnung zählt nicht")
        XCTAssertTrue(NewDocument.isFree(copying: first.id, store: store), "eine falsche Rechnung lässt sich immer ersetzen")
        XCTAssertTrue(NewDocument.isFree(copying: storno.id, store: store))
        XCTAssertNotNil(store.duplicate(first.id, date: date(2026, 12, 4)))
        XCTAssertFalse(NewDocument.isFree(copying: first.id, store: store), "nur einmal")
    }

    // MARK: Hinweise für Privatkunden

    func testPrivateClientGetsRetentionAndLabourHints() {
        let store = BillingStore(fileURL: nil)
        let doc = invoice(store, on: date(2026, 12, 1))
        XCTAssertEqual(doc.labourGrossCents, 11_900, "2 Std. zu 50 € plus 19 %, ohne Material")
        XCTAssertEqual(doc.homeownerHintTexts, [T("hint.retention"), T("hint.labour", "119,00 €")])
        XCTAssertTrue(XRechnungCII.notes(doc).contains(T("hint.retention")))
    }

    func testBusinessClientsOffersAndSmallBusiness() {
        let store = BillingStore(fileURL: nil)
        var business = invoice(store, on: date(2026, 12, 1))
        business.customer.vatID = "DE123456789"
        XCTAssertTrue(business.homeownerHintTexts.isEmpty)
        business.homeownerHints = true
        XCTAssertFalse(business.homeownerHintTexts.isEmpty, "lässt sich trotzdem einschalten")

        var offer = store.draft(.offer, date: date(2026, 12, 1))
        offer.items = [labour]
        XCTAssertTrue(offer.homeownerHintTexts.isEmpty)

        var small = invoice(store, on: date(2026, 12, 1))
        for index in small.items.indices { small.items[index].setSmallBusiness(true) }
        XCTAssertEqual(small.homeownerHintTexts, [T("hint.labour", "100,00 €")], "Kleinunternehmer: nur die Arbeitskosten")
    }

    func testLabourFollowsUnitUntilChosen() {
        XCTAssertTrue(labour.countsAsLabour)
        XCTAssertFalse(material.countsAsLabour)
        var travel = LineItem(title: "Anfahrt", unit: .lumpSum, unitPriceCents: 3_500)
        XCTAssertFalse(travel.countsAsLabour)
        travel.isLabour = true
        XCTAssertTrue(travel.countsAsLabour)
    }

    /// Was der Kunde bekommen hat, ändert sich nicht mehr; Rechnungen aus älteren Fassungen bekommen keine neuen Sätze.
    func testHintsAreFrozenWhenSent() throws {
        let store = BillingStore(fileURL: nil)
        let doc = invoice(store, on: date(2026, 12, 1))
        store.markSent(doc.id, date: date(2026, 12, 1))
        XCTAssertEqual(store.document(doc.id)?.homeownerHints, true)
        let storno = try XCTUnwrap(store.cancel(doc.id, date: date(2026, 12, 2)))
        XCTAssertTrue(storno.homeownerHintTexts.isEmpty)

        var old = BillingDocument(kind: .invoice, number: "RE-2025-001", issueDate: date(2025, 12, 1))
        old.customer = Party(name: "Petra Wagner")
        old.items = [labour]
        old.sentAt = date(2025, 12, 1)
        XCTAssertTrue(old.homeownerHintTexts.isEmpty)
    }

    func testOldSmallBusinessSentenceIsRemovedToo() throws {
        let store = BillingStore(fileURL: nil)
        var company = store.company
        company.isSmallBusiness = true
        store.saveCompany(company)
        var doc = invoice(store, on: date(2026, 12, 1))
        XCTAssertTrue(doc.note.contains("§ 19 UStG"))
        doc.note = T("note.smallBusiness.old")
        store.save(doc)
        company.isSmallBusiness = false
        store.saveCompany(company)
        XCTAssertEqual(store.document(doc.id)?.note, "")
    }

    // MARK: Löschen

    func testDeleteAllResetsDataSettingsAndPages() async throws {
        let suite = "handfest.tests.reset"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        for key in AppReset.settingKeys { defaults.set(40, forKey: key) }
        let store = BillingStore(fileURL: nil)
        let navigator = Navigator()
        navigator.open(invoice(store, on: date(2026, 12, 1)))
        await AppReset.deleteAll(store: store, navigator: navigator, defaults: defaults).value
        XCTAssertTrue(store.documents.isEmpty)
        XCTAssertTrue(store.customers.isEmpty)
        XCTAssertTrue(navigator.invoicePath.isEmpty)
        for key in AppReset.settingKeys { XCTAssertNil(defaults.object(forKey: key), key) }
        XCTAssertEqual(LanguageSettings.shared.choice, .system)
        XCTAssertNil(UserDefaults.standard.string(forKey: "handfest.language"))
    }

    // MARK: Texte und Schrift

    func testCoreTextsAreCompleteInAllLanguages() throws {
        let german = try XCTUnwrap(CoreTexts.table["de"])
        XCTAssertEqual(Set(CoreTexts.table.keys), Set(AppLanguageChoice.allCases.map(\.rawValue)).subtracting([""]))
        let pattern = try NSRegularExpression(pattern: "%(?:[0-9]\\$)?[@d]")
        func marks(_ text: String) -> [String] {
            pattern.matches(in: text, range: NSRange(text.startIndex..., in: text))
                .compactMap { Range($0.range, in: text).map { String(text[$0]) } }.sorted()
        }
        for (language, table) in CoreTexts.table {
            for (key, text) in table {
                XCTAssertFalse(text.contains("Premium"), "\(language) \(key): Das Abo heißt Plus")
                if let base = german[key] { XCTAssertEqual(marks(base), marks(text), "\(language) \(key)") }
            }
            XCTAssertNotNil(CoreTexts.texts(for: language)["settings.delete.message"])
        }
    }

    func testFontsAreInTheApp() {
        for name in AppFont.all { XCTAssertNotNil(UIFont(name: name, size: 17), name) }
        XCTAssertEqual(AppFont.name(.semibold), AppFont.semibold)
        XCTAssertEqual(AppFont.name(.regular), AppFont.regular)
    }

    func testPaywallNamesWhatStaysFree() {
        XCTAssertEqual(AppRecipe.paywall.freeNote, T("paywall.free"))
        XCTAssertEqual(NewDocument.freeDocuments, 3)
        XCTAssertEqual(AppRecipe.config.freeScans, 3)
    }
}

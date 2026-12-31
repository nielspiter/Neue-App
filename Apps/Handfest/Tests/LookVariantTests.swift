import XCTest
import PhotoCore
@testable import Handfest

/// Neue Gestaltung (`LookVariant.bold`): der Schalter, die Lücken auf dem Blatt und das Foto ohne erkannte Arbeit.
@MainActor
final class LookVariantTests: XCTestCase {
    func testOnlyTestBuildsShowTheNewLook() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
        XCTAssertTrue(AppReset.settingKeys.contains(LookVariant.storageKey))
    }

    // MARK: Lücken auf dem Blatt

    private func draft() throws -> (doc: BillingDocument, company: Company) {
        let data = SampleData.gaps()
        return (try XCTUnwrap(data.documents.last), data.company)
    }

    private func gaps(_ doc: BillingDocument, _ company: Company) -> SendGaps? {
        let checks: [ChecklistItem] = doc.kind.isInvoice ? Checklist.check(doc, company: company) : Checklist.offerChecks(doc, company: company)
        return SendGaps(doc: doc, situation: SendSituation(doc: doc, checks: checks), company: company)
    }

    func testThreeMissingCompanyDetailsAreCountedFromTopToBottom() throws {
        let (doc, company) = try draft()
        let found = try XCTUnwrap(gaps(doc, company))
        XCTAssertEqual(found.all.map(\.key), [.sellerName, .sellerAddress, .sellerTaxID])
        XCTAssertEqual(found.all.map(\.number), [1, 2, 3])
        XCTAssertEqual(found.at(.foot).map(\.key), [.sellerTaxID], "steht auf dem Blatt ganz unten")
        XCTAssertEqual(found.title(isInvoice: true), T("send.gaps.title", 3))
        XCTAssertEqual(found.note, T("send.gaps.once"))
        XCTAssertFalse(found.all.contains(where: \.needsReason))
    }

    func testCountFollowsTheXRechnungSwitch() throws {
        var (doc, company) = try draft()
        let without = try XCTUnwrap(gaps(doc, company))
        doc.wantsEInvoice = true
        let with = try XCTUnwrap(gaps(doc, company))
        let missing = Checklist.check(doc, company: company).filter { !$0.ok }
        XCTAssertGreaterThan(with.count, without.count)
        XCTAssertEqual(Set(with.all.map(\.key)), Set(missing.map(\.key)), "jede Lücke der Prüfung steht da")
        XCTAssertNil(with.note, "was nur für diese Rechnung gilt, steht nicht auf jeder")
        company.party.name = "Becker Ausbau"
        XCTAssertEqual(gaps(doc, company)?.count, with.count - 1)
    }

    func testAWrongEntryNamesItsReason() throws {
        var (doc, company) = try draft()
        company.party = SampleData.company.party
        company.party.vatID = "DE12"
        let found = try XCTUnwrap(gaps(doc, company))
        XCTAssertEqual(found.all.map(\.key), [.sellerTaxID])
        XCTAssertEqual(found.all.first?.needsReason, true)
        XCTAssertEqual(found.title(isInvoice: true), T("send.gaps.one"))
        XCTAssertEqual(found.note, T("send.gaps.once.one"))
        doc.items = []
        XCTAssertEqual(gaps(doc, company)?.all.map(\.key), [.items, .sellerTaxID], "Reihenfolge wie auf dem Blatt")
    }

    func testCompleteLockedAndLatePartialKeepTheUsualPage() throws {
        let (doc, company) = try draft()
        XCTAssertNil(gaps(doc, SampleData.company), "nichts fehlt")
        var sent = doc
        sent.sentAt = doc.issueDate
        XCTAssertNil(gaps(sent, company), "gestellte Rechnung")
        let late = [ChecklistItem(key: .partialTooLate, ok: false, eInvoiceOnly: false)] + Checklist.check(doc, company: company)
        XCTAssertNil(SendGaps(doc: doc, situation: SendSituation(doc: doc, checks: late), company: company))
    }

    func testOfferHasItsOwnWords() throws {
        var (doc, company) = try draft()
        doc.kind = .offer
        let found = try XCTUnwrap(gaps(doc, company))
        XCTAssertEqual(found.all.map(\.key), [.sellerName])
        XCTAssertEqual(found.title(isInvoice: false), T("send.gaps.offer.one"))
        company.party.name = "Becker Ausbau"
        XCTAssertNil(gaps(doc, company))
    }

    /// Jede Prüfung hat ihren Platz auf dem Blatt, sonst fehlte sie in der Zahl.
    func testEveryCheckHasOnePlace() throws {
        let placed = SendGaps.Place.allCases.flatMap(\.keys)
        XCTAssertEqual(placed.count, Set(placed).count)
        var (doc, company) = try draft()
        doc.skonto = Skonto()
        company.iban = ""
        for item in Checklist.check(doc, company: company) { XCTAssertTrue(placed.contains(item.key), item.key.rawValue) }
    }

    // MARK: Foto ohne Arbeit

    func testPhotoWithoutWork() throws {
        let suite = "handfest.tests.foto-ohne-arbeit"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(true, forKey: "shotScan")
        let usual = try JSONDecoder().decode(RepairAnalysis.self, from: XCTUnwrap(AppRecipe.demoResult(defaults: defaults)))
        XCTAssertFalse(usual.showsNoWork)
        defaults.set("photoNone", forKey: "shotOpen")
        let nothing = try JSONDecoder().decode(RepairAnalysis.self, from: XCTUnwrap(AppRecipe.demoResult(defaults: defaults)))
        XCTAssertTrue(nothing.showsNoWork)
        XCTAssertFalse(nothing.isUsable, "zählt nicht als Auswertung")
        XCTAssertTrue(PhotoItems.suggestions(from: nothing).isEmpty)
    }

    /// Erkannte Arbeit ohne Preis ist nicht „keine Arbeit“.
    func testWorkWithoutPriceIsStillWork() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoRepair", withExtension: "json"))
        var analysis = try JSONDecoder().decode(RepairAnalysis.self, from: Data(contentsOf: url))
        analysis.costParts = []
        XCTAssertFalse(analysis.showsNoWork)
        analysis.issue.title = "  "
        XCTAssertTrue(analysis.showsNoWork)
    }
}

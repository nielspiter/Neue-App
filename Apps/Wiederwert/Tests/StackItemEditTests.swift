import XCTest
import PhotoCore
@testable import Wiederwert

/// WW-0041: Teil aus dem Stapel nachträglich ändern (Titel, Preisart; Preis und Kategorie gab es schon), ohne neue Auswertung.
final class StackItemEditTests: XCTestCase {
    override func setUp() {
        super.setUp()
        PlatformCategory.checkedForTests = true  // WW-0273: Pfad-Regeln wie nach der Prüfung
    }

    override func tearDown() {
        PlatformCategory.checkedForTests = false
        super.tearDown()
    }

    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    private func item() throws -> ClosetItem {
        ClosetItem(analysis: try demo(), photo: nil, strategy: .fair)
    }

    // MARK: Titel

    func testFreshItemKeepsSuggestionAndTitleIsNotCustom() throws {
        let item = try item()
        XCTAssertNil(StackItemEdit.customTitle(of: item))
    }

    func testChangedTitleIsStoredAndShownEverywhere() throws {
        let item = try item()
        StackItemEdit.applyTitle("  Blaue Jacke \n warm  ", to: item)
        XCTAssertEqual(StackItemEdit.customTitle(of: item), "Blaue Jacke warm")
        XCTAssertEqual(Selling.safeTitle(of: item), "Blaue Jacke warm")
    }

    func testChangedTitleFlowsIntoTheHandoverOnlyWithNewSurface() throws {
        let item = try item()
        StackItemEdit.applyTitle("Meine Lieblingsjacke", to: item)
        let on = try XCTUnwrap(Selling.handoverPayload(for: item, platform: .kleinanzeigen, newSurface: true))
        XCTAssertEqual(on.title, "Meine Lieblingsjacke")
        let off = try XCTUnwrap(Selling.handoverPayload(for: item, platform: .kleinanzeigen, newSurface: false))
        XCTAssertNotEqual(off.title, "Meine Lieblingsjacke", "alte Oberfläche: Übergabe unverändert")
        let before = ClosetItem(analysis: try demo(), photo: nil, strategy: .fair)
        let plain = try XCTUnwrap(Selling.handoverPayload(for: before, platform: .kleinanzeigen, newSurface: true))
        XCTAssertEqual(plain.title, try XCTUnwrap(Selling.handoverPayload(for: before, platform: .kleinanzeigen, newSurface: false)).title,
                       "ohne Änderung ist der Titel mit und ohne Schalter gleich")
    }

    func testTypedTitleStillFollowsTheEvidenceRule() throws {
        let item = try item()
        let analysis = try XCTUnwrap(item.analysis)
        // Eine unbelegte, unbestätigte Marke darf auch im selbst getippten Titel nicht stehen.
        let backing = Selling.backing(analysis, confirmed: [])
        guard !backing.brand, !analysis.item.brand.isEmpty else { return }
        StackItemEdit.applyTitle("Jacke \(analysis.item.brand)", to: item)
        XCTAssertFalse(Selling.safeTitle(of: item).contains(analysis.item.brand), Selling.safeTitle(of: item))
    }

    func testEmptyOrSuggestionTitleResetsToSuggestion() throws {
        let item = try item()
        let analysis = try XCTUnwrap(item.analysis)
        StackItemEdit.applyTitle("Etwas anderes", to: item)
        XCTAssertNotNil(StackItemEdit.customTitle(of: item))
        StackItemEdit.applyTitle("   ", to: item)
        XCTAssertNil(StackItemEdit.customTitle(of: item))
        XCTAssertEqual(item.title, Selling.safeTitle(analysis))
        StackItemEdit.applyTitle("Etwas anderes", to: item)
        StackItemEdit.applyTitle(Selling.safeTitle(analysis), to: item)
        XCTAssertNil(StackItemEdit.customTitle(of: item))
    }

    func testTitleIsCappedInLength() throws {
        let item = try item()
        StackItemEdit.applyTitle(String(repeating: "a", count: 500), to: item)
        XCTAssertEqual(item.title.count, StackItemEdit.maxTitleLength)
    }

    // MARK: Preisart

    func testKindOnlyWithConfirmedPriceBeforeListing() throws {
        let item = try item()
        XCTAssertFalse(StackItemEdit.canChooseKind(item, showPrice: true), "kein Preis")
        item.askingPrice = 30; item.priceOrigin = PriceOrigin.orientation.rawValue
        XCTAssertFalse(StackItemEdit.canChooseKind(item, showPrice: true), "Orientierung ist nicht bestätigt")
        item.priceOrigin = PriceOrigin.own.rawValue
        XCTAssertTrue(StackItemEdit.canChooseKind(item, showPrice: true))
        XCTAssertFalse(StackItemEdit.canChooseKind(item, showPrice: false), "Preisanzeige aus")
        item.stage = .listed
        XCTAssertFalse(StackItemEdit.canChooseKind(item, showPrice: true), "online")
    }

    func testApplyKindKeepsPriceAndOrigin() throws {
        let item = try item()
        item.askingPrice = 30; item.priceOrigin = PriceOrigin.own.rawValue; item.stage = .priced
        StackItemEdit.applyKind(.negotiable, to: item)
        XCTAssertEqual(item.priceKind, .negotiable)
        XCTAssertEqual(item.askingPrice, 30)
        XCTAssertEqual(item.origin, .own)
        XCTAssertEqual(item.stage, .priced)
        StackItemEdit.applyKind(.fixed, to: item)
        XCTAssertEqual(item.priceKind, .fixed)
        StackItemEdit.applyKind(nil, to: item)
        XCTAssertNil(item.priceKind)
    }

    func testApplyKindWithoutConfirmedPriceChangesNothing() throws {
        let item = try item()
        StackItemEdit.applyKind(.fixed, to: item)
        XCTAssertNil(item.priceKind)
        XCTAssertEqual(item.stage, .valued)
        item.askingPrice = 30; item.priceOrigin = PriceOrigin.orientation.rawValue
        StackItemEdit.applyKind(.negotiable, to: item)
        XCTAssertNil(item.priceKind)
    }

    func testChosenKindShowsInKleinanzeigenTextOnlyWithNewSurface() throws {
        let item = try item()
        item.askingPrice = 30; item.priceOrigin = PriceOrigin.own.rawValue
        StackItemEdit.applyKind(.negotiable, to: item)
        let analysis = try XCTUnwrap(item.analysis)
        let amount = Money.format(30, currency: analysis.price.normalized.currency)
        let on = try XCTUnwrap(Selling.handoverPayload(for: item, platform: .kleinanzeigen, newSurface: true))
        XCTAssertTrue(on.text.contains(T("listing.f.price.negotiable", amount)), on.text)
        let off = try XCTUnwrap(Selling.handoverPayload(for: item, platform: .kleinanzeigen, newSurface: false))
        XCTAssertTrue(off.text.contains(T("listing.f.price", amount)), off.text)
    }

    // MARK: Kategorie (gab es schon: bestätigte Angaben)

    func testCategoryChoiceIsStoredInConfirmedFactsAndReachesTheText() throws {
        let item = try item()
        let analysis = try XCTUnwrap(item.analysis)
        var facts = PlatformCategory.applying(.audience(.women), to: item.confirmedFacts)
        facts = PlatformCategory.applying(.kind(.dress), to: facts)
        item.confirmedFacts = facts
        XCTAssertTrue(item.confirmedFacts.contains(PlatformCategory.kindPrefix + "dress"))
        let line = try XCTUnwrap(PlatformCategory.listingLine(analysis, confirmed: item.confirmedFacts, platform: .vinted))
        let payload = try XCTUnwrap(Selling.handoverPayload(for: item, platform: .vinted, newSurface: true))
        XCTAssertTrue(payload.text.contains(line), payload.text)
        let off = try XCTUnwrap(Selling.handoverPayload(for: item, platform: .vinted, newSurface: false))
        XCTAssertFalse(off.text.contains(line), "alte Oberfläche: keine Kategorie-Zeile")
    }

    // MARK: Keine neue Auswertung, nichts wird gesendet

    /// Alle Änderungen sind gewöhnliche, synchrone Änderungen am gespeicherten Teil: die gespeicherte Auswertung bleibt Byte für Byte gleich.
    func testEditsNeverTouchTheStoredAnalysis() throws {
        let item = try item()
        let before = item.analysisData
        item.askingPrice = 30; item.priceOrigin = PriceOrigin.own.rawValue
        StackItemEdit.applyTitle("Neuer Name", to: item)
        StackItemEdit.applyKind(.fixed, to: item)
        item.confirmedFacts = PlatformCategory.applying(.kind(.dress), to: [])
        XCTAssertEqual(item.analysisData, before)
    }

    /// Bauform-Beleg: Die Dateien der Änderung (Regeln und Karte) kennen keinen Auswertungs- oder Netzweg.
    func testEditFilesHaveNoAnalysisOrNetworkPath() throws {
        let sources = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources")
        let forbidden = ["URLSession", "URLRequest", "Analyz", "AnalysisClient", "Proxy", "async ", "await ", "Task {", "core.analyze", "ScanFlow"]
        for file in ["StackItemEdit.swift", "Views/StackItemEditCard.swift"] {
            let text = try String(contentsOf: sources.appendingPathComponent(file), encoding: .utf8)
            let code = text.components(separatedBy: .newlines).filter { !$0.trimmingCharacters(in: .whitespaces).hasPrefix("//") }.joined(separator: "\n")
            for word in forbidden { XCTAssertFalse(code.contains(word), "\(file) enthält \(word)") }
        }
    }
}

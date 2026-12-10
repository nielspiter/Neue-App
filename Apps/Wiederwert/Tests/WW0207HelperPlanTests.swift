import XCTest
@testable import Wiederwert

/// WW-0207: Die Einstell-Hilfe kopiert nur geprüfte Werte je Börse; sonst zurück zu „Anzeige prüfen“.
final class WW0207HelperPlanTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_796_644_800)
    private func step(_ field: BoerseField, _ value: String) -> BoerseStep {
        BoerseStep(field: field, value: value, source: .boerseWord, copies: true)
    }

    func testOhneAnzeigeJeBoerseWieBisher() {
        let proposal = [step(.title, "A"), step(.price, "15 €")]
        XCTAssertEqual(BoerseHelperPlan.make(proposal: proposal, draft: nil), .legacy(proposal))
    }

    func testNurGepruefteWerte() {
        let proposal = [step(.title, "A"), step(.price, "15 €")]
        var draft = BoerseDrafts.overriding(nil, field: .price, value: "12 €", proposal: proposal)
        XCTAssertEqual(BoerseHelperPlan.make(proposal: proposal, draft: draft), .needsCheck(changed: [.title, .price]),
                       "nie geprüft: alles prüfen")
        draft = BoerseDrafts.checking(draft, steps: BoerseDrafts.applying(proposal, draft: draft), now: now)
        let plan = BoerseHelperPlan.make(proposal: proposal, draft: draft)
        XCTAssertEqual(plan.steps.map(\.value), ["A", "12 €"], "geprüfte Werte mit eigenem Preis")
        // Gemeinsame Angabe ändert sich nach dem Prüfen: nichts kopieren, nur Titel neu prüfen.
        let later = [step(.title, "B"), step(.price, "15 €")]
        XCTAssertEqual(BoerseHelperPlan.make(proposal: later, draft: draft), .needsCheck(changed: [.title]))
        XCTAssertEqual(BoerseHelperPlan.make(proposal: later, draft: draft).steps, [])
    }

    func testAenderungUebernehmenNurGeaenderteFelder() {
        let proposal = [step(.title, "A"), step(.price, "12 €")]
        let draft = BoerseDrafts.checking(nil, steps: proposal, now: now)
        XCTAssertEqual(BoerseHelperPlan.make(proposal: proposal, draft: draft,
                                             onlyChanges: .changed(changed: [.price], removed: [])).steps.map(\.field), [.price])
        XCTAssertEqual(BoerseHelperPlan.make(proposal: proposal, draft: draft, onlyChanges: .unknown).steps.count, 2, "unbekannt: alle")
        XCTAssertEqual(BoerseHelperPlan.make(proposal: proposal, draft: draft, onlyChanges: .unchanged).steps, [])
    }

    func testAnDerSacheMitFestenAngabenDerBoerse() throws {
        let suite = "WW0207HelperPlanTests"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: Data([1]), strategy: .fair)
        item.askingPrice = 30
        item.priceOrigin = PriceOrigin.own.rawValue
        let setup = BoerseSetup(chosen: [.vinted], zip: "", ships: true, negotiable: nil)
        let legacy = item.helperPlan(boerse: .vinted, setup: setup, showPrice: true, defaults: defaults, newSurface: true)
        guard case .legacy(let steps) = legacy else { return XCTFail("ohne Anzeige je Börse: wie bisher") }
        XCTAssertFalse(steps.isEmpty)
        item.setDraft(BoerseDrafts.checking(nil, steps: steps, now: now), on: .vinted, now: now)
        XCTAssertEqual(item.helperPlan(boerse: .vinted, setup: setup, showPrice: true, defaults: defaults, newSurface: true),
                       .ready(steps))
        item.askingPrice = 20  // gemeinsamer Preis ändert sich
        guard case .needsCheck(let changed) = item.helperPlan(boerse: .vinted, setup: setup, showPrice: true, defaults: defaults,
                                                              newSurface: true) else { return XCTFail("neu prüfen") }
        XCTAssertTrue(changed.contains(.price))
        defaults.removePersistentDomain(forName: suite)
    }
}

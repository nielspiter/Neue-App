import XCTest
@testable import Wiederwert

/// WW-0225 (Fix zu WW-0215): Nach „Änderung übernehmen“ merkt die Übergabe ALLE aktuellen Werte, nicht nur die geänderten.
/// Sonst gälten danach alle übrigen Felder als geändert (Fehler in PR 596, nur Vorschau). Logik wie in
/// `BoerseAssistantView.copyAndOpen`: Schnappschuss aus `helperPlan` ohne „nur Geändertes“.
final class WW0225FullHandoverSnapshotTests: XCTestCase {
    private let suite = "WW0225FullHandoverSnapshotTests"
    private let now = Date(timeIntervalSince1970: 1_796_644_800)

    func testNachAenderungUebernehmenIstAllesUnveraendert() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        defer { defaults.removePersistentDomain(forName: suite) }
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        let boerse = Boerse.find(.vinted)
        let setup = BoerseSetup.load(defaults: defaults)
        func plan(_ onlyChanges: Bool) -> BoerseHelperPlan {
            item.helperPlan(boerse: boerse, setup: setup, showPrice: true, onlyChanges: onlyChanges, defaults: defaults,
                            newSurface: true)
        }
        let proposal = BoerseDrafts.proposal(for: item, boerse: boerse, setup: setup,
                                             preferences: BoersePreferences.load(for: .vinted, defaults: defaults),
                                             showPrice: true, confirmed: item.confirmedFacts, newSurface: true)
        XCTAssertGreaterThan(proposal.count, 1, "Beispiel hat mehrere Felder")
        // Anzeige prüfen und übergeben.
        let shown = BoerseDrafts.applying(proposal, draft: nil, boerse: boerse)
        item.setDraft(BoerseDrafts.checking(nil, steps: shown, now: now), on: .vinted, now: now)
        item.recordHandedOver(.vinted, now: now, values: BoerseChanges.snapshot(plan(false).steps))
        XCTAssertEqual(item.handoverKnowledge(plan(false).steps, on: .vinted), .unchanged)
        // Titel nur für diese Anzeige ändern und neu prüfen.
        var draft = BoerseDrafts.overriding(item.draft(on: .vinted), field: .title, value: "Neuer Titel", proposal: proposal)
        draft = BoerseDrafts.checking(draft, steps: BoerseDrafts.applying(proposal, draft: draft, boerse: boerse), now: now)
        item.setDraft(draft, on: .vinted, now: now)
        XCTAssertEqual(plan(true).steps.map(\.field), [.title], "„Änderung übernehmen“ zeigt nur den Titel")
        // Früher (Fehler): nur die angezeigten Felder gemerkt → alle übrigen gälten danach als geändert.
        let partial = BoerseChanges.snapshot(plan(true).steps)
        var broken = item.listing(on: .vinted)
        broken?.handedOverValues = partial
        XCTAssertNotEqual(HandoverKnowledge.of(broken, steps: plan(false).steps), .unchanged, "so sah der Fehler aus")
        // Jetzt (Fix): alle aktuellen Werte merken → danach unverändert.
        item.recordHandedOver(.vinted, now: now, values: BoerseChanges.snapshot(plan(false).steps))
        XCTAssertEqual(item.handoverKnowledge(plan(false).steps, on: .vinted), .unchanged)
        XCTAssertEqual(plan(true).steps, [], "zweites „Änderung übernehmen“: nichts mehr zu tun")
    }

    func testAnsichtNimmtDenVollenSchnappschuss() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        guard let view = try? String(contentsOf: app.appendingPathComponent("Sources/Views/BoerseAssistantView.swift"), encoding: .utf8)
        else { throw XCTSkip("Quelltext nicht lesbar") }
        XCTAssertTrue(view.contains("let full: [BoerseStep] = onlyChanges && plan != nil"))
        XCTAssertTrue(view.contains("? item.helperPlan(boerse: boerse, setup: BoerseSetup.load(), showPrice: showPrice).steps : steps"))
    }
}

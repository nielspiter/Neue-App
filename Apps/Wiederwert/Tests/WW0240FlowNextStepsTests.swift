import XCTest
@testable import Wiederwert

/// WW-0240–0242 (dritte Ablauf-Prüfung, Bündel G): Die Startseite zählt nur, was die Liste dahinter zeigt (eine Quelle),
/// und leere oder fertige Seiten haben einen nächsten Schritt.
final class WW0240FlowNextStepsTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_796_644_800)

    private func item() throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        return ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
    }

    /// Vorbereitet ohne Anzeige je Börse: zählt nicht als „Zu prüfen“ (die Liste zeigt sie nicht) – keine Schleife.
    func testZaehlungFolgtDerListe() throws {
        let thing = try item()
        thing.listings = [BoerseListing(boerse: .vinted, status: .prepared)]
        let counts = FlowSteps.counts(items: [thing], pendingPhotos: 0)
        XCTAssertEqual(counts.toCheck, AdQueue.make(.check, items: [thing]) { _, _ in false }.count)
        XCTAssertEqual(counts.toCheck, 0)
        XCTAssertEqual(counts.unassigned, 0)
        XCTAssertNil(FlowSteps.current(counts), "nichts offen, das keine Liste zeigt")
    }

    /// Verkauf zurückgenommen, nur übergebene Werte: bekommt eine leere Anzeige und steht damit in „Anzeigen prüfen“.
    func testWiedergeoeffnetStehtInDerListe() throws {
        let thing = try item()
        var listing = BoerseListing(boerse: .vinted, status: .removed)
        listing.handedOverValues = ["title": "Pullover"]
        thing.listings = [listing]
        thing.reopenRemovedAfterUnsell(now: now)
        XCTAssertNotNil(thing.draft(on: .vinted))
        let counts = FlowSteps.counts(items: [thing], pendingPhotos: 0)
        XCTAssertEqual(counts.toCheck, 1)
        XCTAssertEqual(AdQueue.make(.check, items: [thing]) { _, _ in false }.count, 1)
    }

    func testQuelltextUndTexte() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        func read(_ path: String) throws -> String {
            guard let text = try? String(contentsOf: app.appendingPathComponent(path), encoding: .utf8) else {
                throw XCTSkip("Quelltext nicht lesbar")
            }
            return text
        }
        let steps = try read("Sources/FlowSteps.swift")
        XCTAssertTrue(steps.contains("result.unassigned = BoerseBoard.eligible(items)"), "„Ohne Börse“ wie die Zuordnung")
        XCTAssertTrue(steps.contains("result.toCheck = AdQueue.make(.check"), "„Zu prüfen“ = Länge des Durchlaufs")
        let stack = try read("Sources/Views/StackView.swift")
        XCTAssertTrue(stack.contains(".sheet(item: $flowSheet)"), "ein Blatt-Zustand für die Schritte")
        XCTAssertFalse(stack.contains("DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { showHandOver = true }"))
        let views = try read("Sources/Views/PreviewFlowViews.swift")
        XCTAssertTrue(views.contains("Button(T(\"ads.queue.back\")) { dismiss() }"), "Ende ohne Geprüftes: zurück")
        XCTAssertTrue(views.contains("if ready > 0, let onHandOver {"), "„Jetzt übergeben“ nur mit Geprüftem")
        XCTAssertTrue(views.contains("Button(T(\"flow.step.check.action\")) { onCheck() }"), "leeres Übergeben: weiter")
        let start = try read("Sources/Views/StartOverviewCard.swift")
        XCTAssertTrue(start.contains("TextButton(T(\"flow.done.next\")"), "„Alles erledigt“ mit Knopf")
        for key in ["ads.queue.handOverCount", "ads.queue.noneChecked", "ads.queue.back", "flow.done.next"] {
            XCTAssertNotEqual(T(key), key, "Text fehlt: \(key)")
        }
    }
}

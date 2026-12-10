import XCTest
@testable import Wiederwert

/// WW-0217–0219 (Ablauf-Prüfung 10.12.): Zuordnung sperrt nicht an Sachen, die schon überall sind; „OK“ zählt nur neue
/// Anzeigen; „Bereit zum Übergeben“ zählt wie der Durchlauf; „eingestellt“ zurücknehmen löscht die Anzeige je Börse nicht.
final class WW0217FlowNoDeadEndTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_796_644_800)

    private func items(_ count: Int) throws -> [ClosetItem] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        return (0..<count).map { _ in ClosetItem(analysis: analysis, photo: nil, strategy: .fair) }
    }

    func testSacheSchonUeberallSperrtOKNicht() throws {
        let things = try items(2)
        things[0].recordListed(.vinted, listed: true, now: now)
        let plan = BoerseAssignment.make(items: things, boersen: [.vinted])
        XCTAssertEqual(plan.assignableItems, [things[1].id])
        XCTAssertEqual(plan.incompleteItems, [])
        XCTAssertTrue(plan.canConfirm, "Sache 1 ist schon überall: sperrt nicht")
        XCTAssertEqual(plan.confirm(on: things, now: now), 1)
    }

    func testOKZaehltNurNeueAnzeigen() throws {
        let things = try items(2)
        BoerseAssignment.make(items: [things[0]], boersen: [.vinted, .ebay]).confirm(on: [things[0]], now: now)
        let plan = BoerseAssignment.make(items: things, boersen: [.vinted, .ebay])
        XCTAssertEqual(plan.adCount, 2, "nur die zwei neuen der zweiten Sache")
        XCTAssertEqual(plan.confirm(on: things, now: now), 2)
        XCTAssertEqual(BoerseAssignment.make(items: things, boersen: [.vinted, .ebay]).adCount, 0, "danach nichts Neues: Knopf „Fertig“")
    }

    func testZaehlungMitPruefRegel() throws {
        let things = try items(1)
        BoerseAssignment.make(items: things, boersen: [.vinted]).confirm(on: things, now: now)
        XCTAssertEqual(FlowSteps.counts(items: things, pendingPhotos: 0).toCheck, 1)
        let counted = FlowSteps.counts(items: things, pendingPhotos: 0) { _, _ in true }
        XCTAssertEqual(counted.toHandOver, 1)
        XCTAssertEqual(counted.toCheck, 0)
    }

    func testHakenZuruecknehmenBehaeltAnzeige() throws {
        let things = try items(1)
        let item = things[0]
        item.setDraft(BoerseDraft(), on: .vinted, now: now)
        item.recordListed(.vinted, listed: true, now: now)
        XCTAssertEqual(item.listing(on: .vinted)?.status, .listed)
        item.recordListed(.vinted, listed: false, now: now)
        XCTAssertEqual(item.listing(on: .vinted)?.status, .prepared, "zurück auf vorbereitet")
        XCTAssertNotNil(item.draft(on: .vinted), "Anzeige je Börse bleibt")
        item.recordListed(.ebay, listed: true, now: now)
        item.recordListed(.ebay, listed: false, now: now)
        XCTAssertNil(item.listing(on: .ebay), "ohne Anzeige je Börse wie bisher entfernt")
    }

    func testEinstiegeImQuelltext() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        guard let views = try? String(contentsOf: app.appendingPathComponent("Sources/Views/PreviewFlowViews.swift"), encoding: .utf8),
              let card = try? String(contentsOf: app.appendingPathComponent("Sources/Views/StartOverviewCard.swift"), encoding: .utf8)
        else { throw XCTSkip("Quelltext nicht lesbar") }
        XCTAssertTrue(views.contains("AdQueue.make(.check"))
        XCTAssertTrue(views.contains("if only, let start { return [start] }"))
        XCTAssertTrue(card.contains("step == .handOver, counts.toHandOver > 0, PreviewFlag.ads.isOn"))
        XCTAssertTrue(card.contains("Text(nothingNew ? T(\"common.done\") : T(\"assign.ok\", plan.adCount))"), "bei 0 neuen: „Fertig“")
        XCTAssertNotEqual(T("common.done"), "common.done")
        for key in ["ads.queue.start", "ads.queue.skip", "ads.queue.done", "ads.queue.allChecked", "ads.queue.handOver", "ads.confirm.next"] {
            XCTAssertNotEqual(T(key), key, key)
        }
    }
}

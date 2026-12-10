import XCTest
@testable import Wiederwert

/// WW-0246–0247 (Koordination 10.12., Entscheidungen 4.5 und 4.7 des Entwurfs „Scharfschalten“): Zeile „Ohne Auswertung“
/// aus derselben Quelle wie die Liste; einmalige Reparatur vorbereiteter Anzeigen ohne Anzeige je Börse.
final class WW0246WithoutAnalysisTests: XCTestCase {
    private func item() throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        return ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
    }

    func testOhneAuswertungEineQuelle() throws {
        let good = try item()
        let broken = try item()
        broken.analysisData = nil
        XCTAssertNil(broken.analysis)
        let list = FlowSteps.withoutAnalysis([good, broken])
        XCTAssertEqual(list.map(\.id), [broken.id])
        let counts = FlowSteps.counts(items: [good, broken], pendingPhotos: 0)
        XCTAssertEqual(counts.withoutAnalysis, list.count, "Zahl = Länge der Liste")
        XCTAssertEqual(counts.unassigned, 1, "nur die brauchbare Sache wartet auf Börsen")
        XCTAssertEqual(FlowSteps.counts(items: [good], pendingPhotos: 0).withoutAnalysis, 0, "Zeile nur mit N > 0")
    }

    func testAltdatenWerdenEinmalRepariert() throws {
        let thing = try item()
        thing.listings = [BoerseListing(boerse: .vinted, status: .prepared),
                          BoerseListing(boerse: .ebay, status: .listed)]
        XCTAssertEqual(FlowSteps.counts(items: [thing], pendingPhotos: 0).toCheck, 0, "vorher unsichtbar")
        XCTAssertEqual(thing.repairMissingDrafts(), 1)
        XCTAssertNotNil(thing.draft(on: .vinted))
        XCTAssertNil(thing.draft(on: .ebay), "nur vorbereitete")
        XCTAssertEqual(thing.listings.count, 2, "nichts gelöscht")
        XCTAssertEqual(FlowSteps.counts(items: [thing], pendingPhotos: 0).toCheck, 1, "sichtbar und gezählt")
        XCTAssertEqual(AdQueue.make(.check, items: [thing]) { _, _ in false }.count, 1)
        let after = thing.listings
        XCTAssertEqual(thing.repairMissingDrafts(), 0, "zweites Laden ändert nichts")
        XCTAssertEqual(thing.listings, after)
    }

    func testQuelltextUndTexte() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        guard let stack = try? String(contentsOf: app.appendingPathComponent("Sources/Views/StackView.swift"), encoding: .utf8),
              let start = try? String(contentsOf: app.appendingPathComponent("Sources/Views/StartOverviewCard.swift"), encoding: .utf8)
        else { throw XCTSkip("Quelltext nicht lesbar") }
        XCTAssertTrue(stack.contains("WithoutAnalysisSheet(items: FlowSteps.withoutAnalysis(items)"), "Liste aus derselben Quelle")
        XCTAssertTrue(stack.contains("items.reduce(0, { $0 + $1.repairMissingDrafts() })"), "Reparatur beim Laden")
        XCTAssertTrue(start.contains("if counts.withoutAnalysis > 0, let onWithoutAnalysis {"), "nur mit N > 0")
        for key in ["flow.withoutAnalysis", "withoutAnalysis.title", "withoutAnalysis.lead", "withoutAnalysis.scan"] {
            XCTAssertNotEqual(T(key), key, "Text fehlt: \(key)")
        }
    }
}

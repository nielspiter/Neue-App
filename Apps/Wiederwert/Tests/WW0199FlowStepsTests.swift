import XCTest
@testable import Wiederwert

/// WW-0199: Welcher Schritt der Schrittliste ist dran?
final class WW0199FlowStepsTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_796_644_800)

    func testReihenfolge() {
        XCTAssertEqual(FlowSteps.current(FlowCounts()), .photos, "nichts da: Fotos machen")
        XCTAssertEqual(FlowSteps.current(FlowCounts(pendingPhotos: 12)), .collect)
        XCTAssertEqual(FlowSteps.current(FlowCounts(pendingPhotos: 3, items: 6, unassigned: 6)), .collect, "erst sammeln")
        XCTAssertEqual(FlowSteps.current(FlowCounts(items: 6, unassigned: 2, toCheck: 4)), .assign)
        XCTAssertEqual(FlowSteps.current(FlowCounts(items: 6, toCheck: 4, toHandOver: 2)), .check)
        XCTAssertEqual(FlowSteps.current(FlowCounts(items: 6, toHandOver: 2)), .handOver)
        XCTAssertNil(FlowSteps.current(FlowCounts(items: 6)), "alles erledigt")
    }

    func testZaehlenAusDemBestand() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let fresh = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        let drafted = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        drafted.setDraft(BoerseDraft(), on: .vinted, now: now)
        drafted.setDraft(BoerseDraft(checkedValues: ["title": "A"], checkedAt: now), on: .ebay, now: now)
        let online = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        online.stage = .listed  // älterer Bestand ohne Börsen-Vermerk
        let sold = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        sold.stage = .sold
        let counts = FlowSteps.counts(items: [fresh, drafted, online, sold], pendingPhotos: 0)
        XCTAssertEqual(counts, FlowCounts(pendingPhotos: 0, items: 3, unassigned: 1, toCheck: 1, toHandOver: 1))
        XCTAssertEqual(FlowSteps.current(counts), .assign)
    }
}

import SwiftData
import UIKit
import XCTest
import PhotoCore
@testable import Entdeckerfuchs

/// Speichern scheitert nicht still, ein Foto für später geht nicht verloren, Daten stehen gregorianisch da.
@MainActor
final class SavingTests: XCTestCase {
    private struct Full: Error {}
    private var container: ModelContainer?

    override func setUp() async throws {
        container = try ModelContainer(for: Find.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    override func tearDown() async throws {
        SaveNotice.shared.isShown = false
    }

    private func demo() throws -> FindAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFind", withExtension: "json"))
        return try JSONDecoder().decode(FindAnalysis.self, from: Data(contentsOf: url)).cleaned
    }

    func testAFindThatCannotBeSavedIsNotShownAsSaved() throws {
        let context = try XCTUnwrap(container).mainContext
        var failed = false
        _ = FindResultView.stick(try demo(), picture: nil, context: context, saving: { _ in throw Full() }, failed: { failed = true })
        XCTAssertTrue(failed)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Find>()), 0)
    }

    func testAPhotoForLaterStaysUntilItIsReallyKept() {
        var kept = 0, failed = 0
        DiscoverFlow.keepForLater(UIImage(), add: { _ in false }, kept: { kept += 1 }, failed: { failed += 1 })
        XCTAssertEqual([kept, failed], [0, 1])
        DiscoverFlow.keepForLater(UIImage(), add: { _ in true }, kept: { kept += 1 }, failed: { failed += 1 })
        XCTAssertEqual([kept, failed], [1, 1])
    }

    func testDatesAreShownGregorian() {
        XCTAssertEqual(Date.dayStyle(.long).calendar.identifier, .gregorian)
    }
}

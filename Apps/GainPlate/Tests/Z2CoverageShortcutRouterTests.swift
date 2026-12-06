import XCTest
@testable import GainPlate

/// DA-0001: Tests für `GainPlateShortcuts.swift` (Übergabe von Siri/Kurzbefehl an die App).
@MainActor
final class Z2CoverageShortcutRouterTests: XCTestCase {
    override func tearDown() {
        ShortcutRouter.shared.request = nil
        super.tearDown()
    }

    func testIntentsSetMatchingRequest() async throws {
        ShortcutRouter.shared.request = nil
        _ = try await OpenScanIntent().perform()
        XCTAssertEqual(ShortcutRouter.shared.request, .scan)
        _ = try await OpenTodayIntent().perform()
        XCTAssertEqual(ShortcutRouter.shared.request, .today)
    }

    func testRequestCanBeClearedAndCompared() {
        ShortcutRouter.shared.request = .weight
        XCTAssertEqual(ShortcutRouter.shared.request, .weight)
        XCTAssertNotEqual(ShortcutRouter.Request.quickAdd, .neutral)
        ShortcutRouter.shared.request = nil
        XCTAssertNil(ShortcutRouter.shared.request)
    }
}

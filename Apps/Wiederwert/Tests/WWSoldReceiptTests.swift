import XCTest
@testable import Wiederwert

/// Kassenzettel „diese Woche verkauft“ auf dem Start (Design Platz 1, 14.12.2026).
final class WWSoldReceiptTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    func testNurDieLetztenSiebenTage() {
        XCTAssertTrue(SoldReceipt.isThisWeek(now.addingTimeInterval(-3600), now: now))
        XCTAssertTrue(SoldReceipt.isThisWeek(now.addingTimeInterval(-6 * 86400), now: now))
        XCTAssertFalse(SoldReceipt.isThisWeek(now.addingTimeInterval(-8 * 86400), now: now))
        XCTAssertFalse(SoldReceipt.isThisWeek(now.addingTimeInterval(3600), now: now))
        XCTAssertFalse(SoldReceipt.isThisWeek(nil, now: now))
    }

    func testBoerseDesVerkaufs() {
        XCTAssertEqual(SoldReceipt.place(soldPlatformRaw: "ebay", marketplace: "vinted"), Boerse.find(.ebay).name)
        XCTAssertEqual(SoldReceipt.place(soldPlatformRaw: "", marketplace: "vinted"), Boerse.find(.vinted).name)
        XCTAssertEqual(SoldReceipt.place(soldPlatformRaw: "", marketplace: ""), "")
    }

    func testOhneTeileLeer() {
        XCTAssertTrue(SoldReceipt.lines([], now: now).isEmpty)
    }
}

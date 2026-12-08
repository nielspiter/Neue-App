import XCTest
@testable import Wiederwert

/// WW-0139: Die Warteschlange von „Fotos sortieren“ hat eine Obergrenze; was nicht passt, wird genannt.
final class WW0139PhotoStackLimitTests: XCTestCase {
    private func entries(_ count: Int) -> [PhotoStack.Entry] {
        (0..<count).map { PhotoStack.Entry(id: UUID(), photos: [Data([UInt8($0 % 255)])], uncertain: false) }
    }

    func testObergrenze() {
        let full = PhotoStack.appendedLimited(entries(38), entries(5))
        XCTAssertEqual(full.entries.count, PhotoStack.maxEntries)
        XCTAssertEqual(full.dropped, 3)
        let none = PhotoStack.appendedLimited(entries(PhotoStack.maxEntries), entries(2))
        XCTAssertEqual(none.entries.count, PhotoStack.maxEntries)
        XCTAssertEqual(none.dropped, 2)
        let fits = PhotoStack.appendedLimited(entries(3), entries(2))
        XCTAssertEqual(fits.entries.count, 5)
        XCTAssertEqual(fits.dropped, 0)
    }

    func testVorhandeneBleibenVorn() {
        let old = entries(2)
        XCTAssertEqual(PhotoStack.appended(old, entries(1)).prefix(2).map(\.id), old.map(\.id))
    }

    func testTexte() throws {
        for lang in ["de", "en"] {
            let bundle = try XCTUnwrap(Bundle(path: try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"))))
            XCTAssertNotEqual(bundle.localizedString(forKey: "photoStack.full", value: "__fehlt__", table: nil), "__fehlt__")
        }
    }
}

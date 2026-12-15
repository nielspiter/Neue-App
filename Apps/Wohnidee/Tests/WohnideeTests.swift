import XCTest
@testable import Wohnidee

final class WohnideeTests: XCTestCase {
    private func demo() throws -> InteriorProposal {
        let url = try XCTUnwrap(Bundle(for: Self.self).url(forResource: "DemoProposal", withExtension: "json")
            ?? Bundle.main.url(forResource: "DemoProposal", withExtension: "json"))
        return try JSONDecoder().decode(InteriorProposal.self, from: Data(contentsOf: url))
    }

    func testDemoDecodesAndSums() throws {
        let p = try demo()
        XCTAssertTrue(p.isUsable)
        XCTAssertEqual(p.changes.count, 5)
        XCTAssertEqual(p.totalMin, 330)
        XCTAssertEqual(p.totalMax, 630)
        XCTAssertEqual(p.keeps.count, 3)
    }

    func testRoomProgressAndNextStep() throws {
        let p = try demo()
        let room = SavedRoom(name: "Wohnzimmer", tool: .room, style: .japandi, budget: 500, photo: nil, proposal: p)
        XCTAssertEqual(room.stepCount, 6)
        XCTAssertEqual(room.nextIndex, 0)
        room.done = [0, 1]
        XCTAssertEqual(room.doneRaw, "0,1")
        XCTAssertEqual(room.nextIndex, 2)
        XCTAssertFalse(room.isFinished)
        room.done = Set(0..<5)
        room.afterPhoto = Data([1])
        XCTAssertTrue(room.isFinished)
        XCTAssertEqual(room.progress, 1, accuracy: 0.001)
    }

    func testToolsAndStylesMatchProxy() {
        // Gleiche Kennungen wie proxy/src/recipes/interior.ts (TOOLS, STYLES).
        XCTAssertEqual(Tool.allCases.map(\.rawValue), ["room", "exterior", "garden", "color", "swap"])
        XCTAssertEqual(Style.allCases.count, 16)
        XCTAssertEqual(Budget.allCases.map(\.rawValue), [100, 200, 300, 500, 800, 1000, 1500, 2000, 0])
    }

    func testEveryLanguageHasAllKeys() throws {
        let base = try XCTUnwrap(Bundle.main.path(forResource: "de", ofType: "lproj"))
        let keys = try XCTUnwrap(NSDictionary(contentsOfFile: base + "/Localizable.strings")).allKeys.count
        for language in AppLanguage.all.map(\.code) {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"), language)
            let dict = try XCTUnwrap(NSDictionary(contentsOfFile: path + "/Localizable.strings"), language)
            XCTAssertEqual(dict.count, keys, language)
        }
    }

    func testHexColourParsing() {
        XCTAssertNotEqual(InteriorProposal.Swatch(name: "", hex: "#9DAA8F", use: "").color, .gray)
        XCTAssertEqual(InteriorProposal.Swatch(name: "", hex: "kaputt", use: "").color, .gray)
    }
}

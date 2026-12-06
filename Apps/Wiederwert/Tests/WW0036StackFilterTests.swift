import XCTest
@testable import Wiederwert

/// Paket WW-0036: Vorlesetexte und Namen der Filter nach Stand, in Deutsch und Englisch (Name und Zahl je Filter).
final class WW0036StackFilterTests: XCTestCase {
    private func spoken(_ key: String, _ lang: String, _ args: [CVarArg] = []) throws -> String {
        let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"), lang)
        let table = try XCTUnwrap(Bundle(path: path), lang)
        let format = table.localizedString(forKey: key, value: "__fehlt__", table: nil)
        XCTAssertNotEqual(format, "__fehlt__", "\(key) fehlt in \(lang)")
        return args.isEmpty ? format : String(format: format, arguments: args)
    }

    func testEveryFilterHasNameInBothLanguages() throws {
        for lang in ["de", "en"] {
            for filter in StackFilter.allCases {
                XCTAssertFalse(try spoken("stack.filter.\(filter)", lang).trimmingCharacters(in: .whitespaces).isEmpty, "\(filter) \(lang)")
            }
            for key in ["stack.filter.hint", "stack.filter.title", "stack.filter.empty"] {
                XCTAssertFalse(try spoken(key, lang).isEmpty, "\(key) \(lang)")
            }
        }
    }

    func testVoiceOverLabelCarriesNameAndCount() throws {
        for lang in ["de", "en"] {
            let one = try spoken("stack.filter.a11y.one", lang, ["Online"])
            XCTAssertTrue(one.hasPrefix("Online"), one)
            XCTAssertTrue(one.contains("1"), one)
            let many = try spoken("stack.filter.a11y.many", lang, ["Online", 37])
            XCTAssertTrue(many.hasPrefix("Online"), many)
            XCTAssertTrue(many.contains("37"), many)
        }
        // Über die App-Sprache: Name des Filters und Zahl stehen im Etikett.
        for filter in StackFilter.allCases {
            let label = filter.accessibilityLabel(count: 12)
            XCTAssertTrue(label.contains(filter.label), label)
            XCTAssertTrue(label.contains("12"), label)
            XCTAssertFalse(label.contains("stack.filter"), "kein roher Schlüssel: \(label)")
            XCTAssertTrue(filter.accessibilityLabel(count: 1).contains(filter.label))
        }
    }

    func testFilterStatusMapping() {
        XCTAssertNil(StackFilter.all.status)
        XCTAssertEqual(StackFilter.allCases.compactMap(\.status), StackStatus.allCases)
    }
}

import XCTest
@testable import Formwerk

/// Ein Textname, eine Bedeutung (N2): In den Sprachdateien steht jeder Name einmal, und ein Knopf teilt seinen Text nie mit einem Hinweis.
final class TextKeysTests: XCTestCase {
    private var app: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }
    private let languages = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    private func matches(_ pattern: String, in text: String) throws -> [[String]] {
        let all = NSRange(text.startIndex..., in: text)
        return try NSRegularExpression(pattern: pattern, options: [.anchorsMatchLines]).matches(in: text, range: all).map { match in
            (1..<match.numberOfRanges).map { Range(match.range(at: $0), in: text).map { String(text[$0]) } ?? "" }
        }
    }

    private func entries(_ language: String) throws -> [(name: String, text: String)] {
        let file = app.appendingPathComponent("Resources/\(language).lproj/Localizable.strings")
        return try matches("^\"([^\"]+)\" = \"(.*)\";$", in: String(contentsOf: file, encoding: .utf8)).map { ($0[0], $0[1]) }
    }

    private func sources() throws -> String {
        let folder = app.appendingPathComponent("Sources")
        let files = FileManager.default.enumerator(at: folder, includingPropertiesForKeys: nil)?.compactMap { $0 as? URL } ?? []
        return try files.filter { $0.pathExtension == "swift" }.map { try String(contentsOf: $0, encoding: .utf8) }.joined(separator: "\n")
    }

    func testEveryNameStandsOnceInEveryLanguage() throws {
        var expected: Set<String>?
        for language in languages {
            let names = try entries(language).map(\.name)
            XCTAssertGreaterThan(names.count, 300)
            let twice = Dictionary(grouping: names, by: { $0 }).filter { $0.value.count > 1 }.keys.sorted()
            XCTAssertEqual(twice, [], language)
            if let expected { XCTAssertEqual(Set(names), expected, language) } else { expected = Set(names) }
        }
    }

    /// `measure.open` hieß einmal „Gewicht oder Taille eintragen“ und zugleich „Noch unsicher …“: Der Knopf war nicht mehr zu finden.
    func testNoButtonSharesItsTextWithANotice() throws {
        let code = try sources()
        let buttons = Set(try matches("Button\\(T\\(\"([^\"]+)\"\\)", in: code).map { $0[0] })
        XCTAssertGreaterThan(buttons.count, 20)
        for language in languages {
            let texts = Dictionary(try entries(language).map { ($0.name, $0.text) }, uniquingKeysWith: { first, _ in first })
            for name in buttons {
                let text = try XCTUnwrap(texts[name], name)
                XCTAssertLessThanOrEqual(text.count, 60, "\(language) \(name): \(text)")
                XCTAssertFalse(text.contains(". ") || text.hasSuffix("."), "\(language) \(name) ist ein Satz, kein Knopf: \(text)")
            }
            let button = try XCTUnwrap(texts["measure.open"]), notice = try XCTUnwrap(texts["measure.waiting"])
            XCTAssertNotEqual(button, notice, language)
        }
        XCTAssertTrue(code.contains("Button(T(\"measure.open\"))"))
        XCTAssertFalse(code.contains("Text(T(\"measure.open\"))"))
    }
}

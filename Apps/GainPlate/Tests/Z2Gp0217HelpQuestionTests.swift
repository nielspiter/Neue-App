import XCTest
@testable import GainPlate

/// Hilfe-Artikel zum Foto-Ergebnis: eine Zahl mit „ca.“, keine Spanne, keine Stufe (Entscheidung 2.12.2026), keine
/// Rückfrage (Entscheidung 28.12.2026).
final class Z2Gp0217HelpQuestionTests: XCTestCase {
    private func value(_ key: String, _ lang: String) throws -> String {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Resources/\(lang).lproj/Localizable.strings")
        let text = try String(contentsOf: url, encoding: .utf8)
        return String(try XCTUnwrap(text.split(separator: "\n").first { $0.hasPrefix("\"\(key)\" = ") }, "\(key) fehlt in \(lang)"))
    }

    func testNoRangeAndNoConfidenceLevelInTheQuestionArticle() throws {
        let banned = ["de": ["Spanne", "„Unsicher“", "Sehr grobe", "überspringen"], "en": ["range", "“Unsure”", "Very rough", "skip"]]
        for (lang, words) in banned {
            let line = try value("help3.question.body", lang)
            for word in words { XCTAssertFalse(line.contains(word), "\(lang): „\(word)“ widerspricht der Entscheidung vom 2.12.") }
        }
    }

    func testArticleNamesApprox() throws {
        let de = try value("help3.question.body", "de")
        let en = try value("help3.question.body", "en")
        XCTAssertTrue(de.contains("„ca.“"))
        XCTAssertTrue(en.contains("“approx.”"))
    }
}

import XCTest
@testable import GainPlate

/// GP-0217 (Textprüfung 8.12., Befund „hoch“): Der Hilfe-Artikel zur Rückfrage nach dem Foto folgt der Entscheidung vom
/// 2.12.2026 (eine Zahl mit „ca.“, keine Spanne, keine Stufe hoch/mittel/niedrig; bei niedriger Sicherheit
/// „Sehr grobe Schätzung“ oder die Rückfrage).
final class Z2Gp0217HelpQuestionTests: XCTestCase {
    private func value(_ key: String, _ lang: String) throws -> String {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Resources/\(lang).lproj/Localizable.strings")
        let text = try String(contentsOf: url, encoding: .utf8)
        return String(try XCTUnwrap(text.split(separator: "\n").first { $0.hasPrefix("\"\(key)\" = ") }, "\(key) fehlt in \(lang)"))
    }

    func testNoRangeAndNoConfidenceLevelInTheQuestionArticle() throws {
        let banned = ["de": ["Spanne", "„Unsicher“"], "en": ["range", "“Unsure”"]]
        for (lang, words) in banned {
            let line = try value("help3.question.body", lang)
            for word in words { XCTAssertFalse(line.contains(word), "\(lang): „\(word)“ widerspricht der Entscheidung vom 2.12.") }
        }
    }

    func testArticleNamesTheShownWordingAndApprox() throws {
        let de = try value("help3.question.body", "de")
        let en = try value("help3.question.body", "en")
        let roughDe = try value("one.rough", "de")
        let roughEn = try value("one.rough", "en")
        XCTAssertTrue(roughDe.contains("Sehr grobe Schätzung") && de.contains("Sehr grobe Schätzung"))
        XCTAssertTrue(roughEn.contains("Very rough estimate") && en.contains("Very rough estimate"))
        XCTAssertTrue(de.contains("„ca.“"))
        XCTAssertTrue(en.contains("“approx.”"))
    }
}

import XCTest
@testable import GainPlate

/// GP-0048 (D218): Häufige Fragen in der Hilfe: nur Stufe 2, Antwort = Artikeltext, höchstens 4 Sätze, DE und EN.
final class HelpFAQTests: XCTestCase {
    private func table(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                subdirectory: nil, localization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
    }

    private func defaults(stage2: Bool) -> UserDefaults {
        let d = UserDefaults(suiteName: "HelpFAQTests.\(stage2)")!
        d.removePersistentDomain(forName: "HelpFAQTests.\(stage2)")
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    func testHiddenWithoutStage2() {
        XCTAssertFalse(HelpFAQ.isVisible(defaults: defaults(stage2: false)))
        XCTAssertTrue(HelpFAQ.items(plan: nil, defaults: defaults(stage2: false)).isEmpty)
    }

    func testShownInStage2() {
        let d = defaults(stage2: true)
        XCTAssertTrue(HelpFAQ.isVisible(defaults: d))
        XCTAssertEqual(HelpFAQ.items(plan: nil, defaults: d).count, HelpFAQ.all.count)
    }

    func testEveryAnswerIsItsArticleAndShort() throws {
        for language in ["de", "en"] {
            let strings = try table(language)
            for item in HelpFAQ.all {
                XCTAssertFalse((strings[item.questionKey] ?? "").isEmpty, "\(language) \(item.questionKey)")
                let key = Stage2Wording.key(item.bodyKey, on: true)
                let body = try XCTUnwrap(strings[key], "\(language) \(key)")
                let n = Z2CoverageHelpLengthTests.sentenceCount(body)
                XCTAssertLessThanOrEqual(n, 4, "\(language) \(key): \(n) Sätze")
            }
        }
        for item in HelpFAQ.all {
            XCTAssertEqual(item.answer, item.article.body, item.id)
            XCTAssertFalse(item.answer.isEmpty, item.id)
        }
    }

    func testHeaderAndOpenTextsExist() throws {
        for language in ["de", "en"] {
            let strings = try table(language)
            for key in ["gp48.faq.header", "gp48.faq.open"] {
                XCTAssertFalse((strings[key] ?? "").isEmpty, "\(language) \(key)")
            }
        }
    }
}

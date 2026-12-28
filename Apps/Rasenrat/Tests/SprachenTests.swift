import XCTest
import PhotoCore
@testable import Rasenrat

/// Alle Texte, Beispiele und Warnungen in den acht Sprachen, dazu die Meldung ohne KI-Adresse und das Datenschutz-Blatt.
final class SprachenTests: XCTestCase {
    private let languages = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    private func table(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
    }

    private func placeholders(_ text: String) throws -> [String] {
        let regex = try NSRegularExpression(pattern: #"%(?:\d\$)?[@d%]"#)
        return regex.matches(in: text, range: NSRange(text.startIndex..., in: text)).compactMap { Range($0.range, in: text).map { String(text[$0]) } }.sorted()
    }

    func testEveryLanguageHasEveryTextWithTheSamePlaceholders() throws {
        let german = try table("de")
        for language in languages {
            let texts = try table(language)
            XCTAssertEqual(Set(texts.keys), Set(german.keys), language)
            for (key, text) in texts {
                XCTAssertFalse(text.trimmingCharacters(in: .whitespaces).isEmpty, "\(language) \(key)")
                XCTAssertEqual(try placeholders(text), try placeholders(german[key] ?? ""), "\(language) \(key)")
            }
        }
    }

    func testNoTextSaysHarmlessOrEdible() throws {
        for language in languages {
            for (key, text) in try table(language) {
                XCTAssertFalse(PlantSafety.isAllClear(text), "\(language) \(key): \(text)")
            }
        }
    }

    /// Jede Pflanze hat in jeder Sprache eigenes Wissen; keine zwei Texte sind gleich.
    func testEveryPlantHasItsOwnTextsInEveryLanguage() throws {
        for language in languages {
            let texts = try table(language)
            for part in ["", ".look", ".soil", ".help"] {
                let all = try PlantGuide.all.map { try XCTUnwrap(texts["plant.\($0.id)\(part)"], "\(language) \($0.id)\(part)") }
                XCTAssertEqual(Set(all).count, PlantGuide.all.count, "\(language) \(part)")
            }
            let codes = PlantSign.allCases.map { "sign.\($0.rawValue)" } + Measure.allCases.map { "measure.\($0.rawValue)" }
                + Evidence.allCases.map { "seen.\($0.rawValue)" } + Cause.kinds.flatMap { ["cause.\($0)", "check.\($0)"] }
                + ProblemKind.allCases.filter { $0 != .fungus }.map { "problem.\($0.rawValue)" }
                + LawnPlace.allCases.map { "place.\($0.rawValue)" } + Cause.unseen.map { "open.\($0)" } + ["season.winter", "plant.unnamed", "feed.block.estimated"]
                + FindingContext.topics.flatMap { topic in [Season.spring, .summer, .autumn].map { "season.\(topic).\($0.rawValue)" } }
                + [DiaryKind.feed, .seed, .water, .mow].map { "diaryline.\($0.rawValue)" }
            for key in codes { XCTAssertNotNil(texts[key], "\(language) \(key)") }
        }
    }

    func testExamplesExistInEveryLanguage() throws {
        let german = try XCTUnwrap(decoded(LawnAnalysis.self, "DemoLawn"))
        for language in languages {
            let name = try XCTUnwrap(try table(language)["demo.file"])
            let scan = try XCTUnwrap(decoded(LawnAnalysis.self, name), name)
            XCTAssertEqual(scan.problems.map(\.kind), german.problems.map(\.kind), name)
            XCTAssertEqual(scan.weeds.map(\.botanical), german.weeds.map(\.botanical), name)
            XCTAssertEqual(scan.weeds.map(\.warning), german.weeds.map(\.warning), "\(name): dieselbe Pflanze, dieselbe Warnung")
            XCTAssertEqual(try XCTUnwrap(decoded([LawnAnalysis].self, name + "Verlauf"), name).count, 3, name)
        }
        XCTAssertEqual(Set(try languages.map { try XCTUnwrap(try table($0)["demo.file"]) }).count, languages.count)
    }

    private func decoded<Value: Decodable>(_ type: Value.Type, _ name: String) throws -> Value? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json") else { return nil }
        return try JSONDecoder().decode(type, from: Data(contentsOf: url))
    }

    // MARK: M8 Gießverbot, M10 Gerätekennung

    func testWateringBanAndDeviceIDAreNamedInEveryLanguage() throws {
        let words = ["de": ("gießverbot", "gerätekennung"), "en": ("watering ban", "device id"), "fr": ("restriction", "identifiant"),
                     "es": ("restricciones", "identificador"), "it": ("diviet", "identificativo"), "pt": ("restrições", "identificador"),
                     "nl": ("sproeiverbod", "toestelnummer"), "pl": ("zakaz", "identyfikator")]
        for language in languages {
            let texts = try table(language)
            let word = try XCTUnwrap(words[language])
            for key in ["care.water.d", "care.overseed.d", "care.overseed.s5", "care.rinse.d", "water.ban"] {
                XCTAssertTrue(texts[key]?.lowercased().contains(word.0) ?? false, "\(language) \(key)")
            }
            XCTAssertTrue(texts["consent.note"]?.lowercased().contains(word.1) ?? false, language)
        }
    }

    // MARK: M1 Ohne Adresse des KI-Dienstes

    @MainActor
    func testWithoutAddressThereIsNoExampleAndAnHonestMessage() throws {
        XCTAssertNil(DemoPhoto.shotResult(), "Ein Beispiel darf nie als eigenes Ergebnis erscheinen")
        XCTAssertEqual(AppRecipe.config.texts["error.notConfigured"], T("core.error.notConfigured"))
        XCTAssertNotEqual(T("core.error.notConfigured"), "core.error.notConfigured")
    }

    func testPrivacySheetNamesDeviceIDAndSettings() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let sheet = try XCTUnwrap(NSDictionary(contentsOf: url))
        let kinds = (sheet["NSPrivacyCollectedDataTypes"] as? [[String: Any]])?.compactMap { $0["NSPrivacyCollectedDataType"] as? String } ?? []
        XCTAssertTrue(kinds.contains("NSPrivacyCollectedDataTypeDeviceID"))
        XCTAssertTrue(kinds.contains("NSPrivacyCollectedDataTypePhotosorVideos"))
        let reasons = (sheet["NSPrivacyAccessedAPITypes"] as? [[String: Any]])?.flatMap { $0["NSPrivacyAccessedAPITypeReasons"] as? [String] ?? [] } ?? []
        XCTAssertTrue(reasons.contains("C617.1"))
    }
}

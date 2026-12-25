import XCTest
@testable import GainPlate

/// GP-0195: Wege in Texten der Stufe 2 zeigen auf die neue Oberfläche (nach GP-0194 „Weitere Einstellungen“ und
/// GP-0180 „Training auf Fortschritt“), nie auf „Plan ›“ der alten Oberfläche.
final class Z2Gp0195StagePathsTests: XCTestCase {
    private func table(_ lang: String) throws -> [String: String] {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Resources/\(lang).lproj/Localizable.strings")
        let text = try String(contentsOf: url, encoding: .utf8)
        var out: [String: String] = [:]
        for line in text.split(separator: "\n") where line.hasPrefix("\"") {
            let parts = line.components(separatedBy: "\" = \"")
            guard parts.count >= 2 else { continue }
            out[String(parts[0].dropFirst())] = parts.dropFirst().joined(separator: "\" = \"")
        }
        return out
    }

    func testEverySwitchedKeyHasAStage2TextInBothLanguages() throws {
        for lang in ["de", "en"] {
            let t = try table(lang)
            for key in Stage2Wording.switched {
                XCTAssertNotNil(t["s2." + key], "s2.\(key) fehlt in \(lang)")
            }
        }
    }

    func testNoStage2TextPointsToTheOldPlanTab() throws {
        for lang in ["de", "en"] {
            for (key, value) in try table(lang) where key.hasPrefix("s2.") {
                XCTAssertFalse(value.contains("Plan ›"), "\(key) (\(lang)) zeigt auf „Plan ›“")
            }
        }
    }

    func testSettingsThatNowHaveAWayNoLongerSayMissing() throws {
        let de = try table("de")
        for key in ["s2.ns.help.programStyles.where", "s2.ns.help.weekBudget.where", "s2.ns.help.weekPlan.where",
                    "s2.ns.help.training.where"] {
            XCTAssertFalse(de[key, default: "nicht"].contains("Gibt es"), key)
            XCTAssertTrue(de[key, default: ""].contains("Weitere Einstellungen"), key)
        }
    }

    /// Der Zustimmungstext wird beim Start einmal in die Kern-Einstellungen geschrieben (`Recipe`, „consent.stays.lead“);
    /// darum ein Wortlaut, der in beiden Oberflächen stimmt (GP-0190: Rücknahme unter Profil › Daten › Export und Sicherung).
    func testConsentTextNamesBothWays() throws {
        let de = try table("de"), en = try table("en")
        XCTAssertTrue(de["kern.consent.local.detail", default: ""].contains("Profil › Daten › Export und Sicherung"))
        XCTAssertTrue(en["kern.consent.local.detail", default: ""].contains("Profile › Data › Export and backup"))
    }

    func testOldSurfaceTextsUnchanged() {
        XCTAssertEqual(Stage2Wording.key("ideas.paused", on: false), "ideas.paused")
        XCTAssertEqual(Stage2Wording.key("ideas.paused", on: true), "s2.ideas.paused")
    }
}

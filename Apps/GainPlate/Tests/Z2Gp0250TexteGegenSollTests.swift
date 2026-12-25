import XCTest
@testable import GainPlate

/// GP-0250 (Freigabe-Prüfung „Texte gegen das Soll“, 8.12.): Texte der Stufe 2 widersprechen Masterplan und Datenblatt nicht.
final class Z2Gp0250TexteGegenSollTests: XCTestCase {
    private func value(_ key: String, _ lang: String) throws -> String {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let text = try String(contentsOf: app.appendingPathComponent("Resources/\(lang).lproj/Localizable.strings"), encoding: .utf8)
        let line = try XCTUnwrap(text.split(separator: "\n").first { $0.hasPrefix("\"\(key)\" = ") }, key)
        return String(line).lowercased()
    }

    /// E10: verbrannte Kalorien zählen nie zum Tagesziel; der Text verspricht keinen Schalter, den es nicht gibt.
    func testBurnedEnergyNeverCountsTowardGoal() throws {
        XCTAssertFalse(Z2Activity.addsToGoal)
        XCTAssertTrue(try value("gp116.health.readEnergy.d", "de").contains("zählt nicht zum tagesziel"))
        XCTAssertTrue(try value("gp116.health.readEnergy.d", "en").contains("does not count"))
    }

    /// A17: Antworten und berichtigte Werte liegen auch in Sicherungen; kein pauschales „bleibt auf deinem iPhone“.
    func testNoBlanketStaysOnIPhone() throws {
        for key in ["q.ed.sub", "nq41.wish.sub", "np11.source.corrected"] {
            XCTAssertFalse(try value(key, "de").contains("bleibt auf deinem iphone"), key)
            XCTAssertFalse(try value(key, "en").contains("stays on your iphone"), key)
            XCTAssertFalse(try value(key, "en").contains("on this iphone only"), key)
            XCTAssertTrue(try value(key, "de").contains("sicherung"), key)
            XCTAssertTrue(try value(key, "en").contains("backup"), key)
        }
    }
}

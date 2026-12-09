import XCTest
@testable import Wiederwert

/// WW-0165: Befunde der Freigabe-Prüfung ohne Gerät (8.12. 19:56): Öffnen gescheitert nicht mehr still, ehrlichere
/// Texte, Datenblatt-Zeilen `mode` und `stream`, Datenschutz-Manifest, „Fotos sortieren“ ohne Sackgasse.
final class WW0165FreigabeBefundeTests: XCTestCase {
    private func file(_ path: String) throws -> String {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent(path)
        return try String(contentsOf: url, encoding: .utf8)
    }

    func testOeffnenGescheitertHatHinweis() throws {
        XCTAssertEqual(PlatformOpening.failed.failure(surfaceOn: true), .openFailed)
        let notice = try XCTUnwrap(ShareFailure.openFailed.notice(platformName: "Vinted", surfaceOn: true))
        XCTAssertTrue(notice.title.contains("Vinted"))
        XCTAssertTrue(notice.body.contains("Vinted"))
        XCTAssertNil(ShareFailure.openFailed.notice(platformName: "Vinted", surfaceOn: false), "alte Oberfläche unverändert")
    }

    func testTexte() {
        XCTAssertFalse(T("q.goal.quick.sub").contains("in wenigen Tagen"), "kein unbelegtes Versprechen")
        XCTAssertFalse(T("profile.boersen.none").contains("ersten Weitergeben"), "passt zu WW-0163")
        for key in ["share.openFailed.title", "share.openFailed.body", "earn.noSalesYet", "photoStack.unreadable"] {
            XCTAssertNotEqual(T(key), key, key)
        }
    }

    func testDatenblattUndManifest() throws {
        let app = try file("APP.md")
        XCTAssertTrue(app.contains("`stream`, Wert true"))  // WW-0171: Schreibweise, die die Datenblatt-Prüfung erkennt
        XCTAssertTrue(app.contains("| Art der Auswertung (`mode` = `check_offer`) | nur bei „Angebot prüfen“ | Vermittler → KI-Dienst |"))
        // WW-0180: Manifest als Eigenschaftsliste gelesen (Aufbau statt Wortsuche).
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Resources/PrivacyInfo.xcprivacy")
        let plist = try XCTUnwrap(try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let apis = try XCTUnwrap(plist["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let timestamp = try XCTUnwrap(apis.first { $0["NSPrivacyAccessedAPIType"] as? String == "NSPrivacyAccessedAPICategoryFileTimestamp" },
                                      "Dateizeit-Zugriff fehlt")
        XCTAssertTrue((timestamp["NSPrivacyAccessedAPITypeReasons"] as? [String] ?? []).contains("C617.1"))
        let collected = try XCTUnwrap(plist["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        let types = Set(collected.compactMap { $0["NSPrivacyCollectedDataType"] as? String })
        XCTAssertTrue(types.isSuperset(of: ["NSPrivacyCollectedDataTypeOtherUserContent", "NSPrivacyCollectedDataTypeDeviceID"]), "\(types)")
    }

    // „Fotos sortieren ohne Sackgasse“ prüft seit WW-0170 das Verhalten (`WW0170LueckenTests.testHinweisNurSolangeArtikelDa`).
}

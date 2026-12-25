import XCTest

/// GP-0169 (D315): Wächter für die geltende Linie „Nutzerdaten nur lokal“. Solange Niels die iCloud-Linie nicht freigibt
/// (Bericht `docs/icloud-ipad-mac.md`), darf keine iCloud-Berechtigung und kein iCloud-Abgleich in GainPlate auftauchen.
/// Mit Niels' Ja wird dieser Test bewusst angepasst (nicht gelöscht): Apple-Health-Werte bleiben dann weiter ausgeschlossen.
final class Z2Gp0169LocalOnlyGuardTests: XCTestCase {
    /// …/Apps/GainPlate/Tests/<Datei> -> …/Apps/GainPlate
    private var appURL: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    }

    func testEntitlementsHaveNoICloud() throws {
        let names = ["GainPlate", "GainPlateWidget", "GainPlateWatch", "GainPlateWatchWidget"]
        for name in names {
            let url = appURL.appendingPathComponent("Config/\(name).entitlements")
            let text = try String(contentsOf: url, encoding: .utf8)
            for key in ["com.apple.developer.icloud", "ubiquity-kvstore", "ubiquity-container"] {
                XCTAssertFalse(text.contains(key), "\(name).entitlements enthält \(key)")
            }
        }
        let project = try String(contentsOf: appURL.appendingPathComponent("project.yml"), encoding: .utf8)
        XCTAssertFalse(project.contains("com.apple.developer.icloud"), "project.yml enthält eine iCloud-Berechtigung")
    }

    func testSourcesUseNoICloudSync() throws {
        let sources = appURL.appendingPathComponent("Sources")
        guard let walker = FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil) else {
            return XCTFail("Sources-Ordner nicht lesbar: \(sources.path)")
        }
        let forbidden = ["cloudKitDatabase", "NSUbiquitousKeyValueStore", "CKContainer", "ubiquityIdentityToken"]
        var checked = 0
        for case let url as URL in walker where url.pathExtension == "swift" {
            checked += 1
            let text = try String(contentsOf: url, encoding: .utf8)
            for word in forbidden {
                XCTAssertFalse(text.contains(word), "\(url.lastPathComponent) nutzt \(word)")
            }
        }
        XCTAssertGreaterThan(checked, 100, "Zu wenige Quelldateien gefunden; Pfad stimmt nicht?")
    }
}

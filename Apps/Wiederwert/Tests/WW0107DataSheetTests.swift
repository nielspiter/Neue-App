import XCTest
@testable import Wiederwert

/// WW-0107: Abfang-Test zusätzlich mit eingeschalteter neuer Oberfläche (Messlatte Fassung 3.0 Nr. 4 und Nr. 17).
extension DataSheetTests {
    func testEverySentFieldHasItsDataSheetRowWithNewSurface() async throws {
        let defaults = UserDefaults.standard
        let saved = defaults.object(forKey: NewSurface.defaultsKey)
        let savedZip = defaults.object(forKey: BoerseSetup.zipKey)
        defer {
            if let saved { defaults.set(saved, forKey: NewSurface.defaultsKey) } else { defaults.removeObject(forKey: NewSurface.defaultsKey) }
            if let savedZip { defaults.set(savedZip, forKey: BoerseSetup.zipKey) } else { defaults.removeObject(forKey: BoerseSetup.zipKey) }
        }
        defaults.set(true, forKey: NewSurface.defaultsKey)
        // Eine gemerkte Postleitzahl darf nichts an der Anfrage ändern (der Test vergleicht den Zusammenhang Feld für Feld).
        defaults.set("10115", forKey: BoerseSetup.zipKey)
        XCTAssertTrue(NewSurface.isOn)
        try await testEverySentFieldHasItsDataSheetRow()
    }
}

/// WW-0107: Datenblatt und Soll stimmen mit dem Code; Englisch vollständig.
final class WW0107DataSheetTests: XCTestCase {
    private func file(_ name: String) throws -> String {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent(name)
        return try String(contentsOf: url, encoding: .utf8)
    }

    func testPostleitzahlImDatenblatt() throws {
        let app = try file("APP.md")
        let line = try XCTUnwrap(app.split(separator: "\n").first { $0.hasPrefix("Postleitzahl (") }, "PLZ-Absatz fehlt")
        XCTAssertTrue(line.contains("BoerseSetup.zipKey"))
        XCTAssertTrue(line.contains("keine Anfrage an den Vermittler"))
        let soll = try file("SOLL.md")
        XCTAssertFalse(soll.contains("Ort/Postleitzahl (K11) wird nie erfasst"), "alter, falscher Satz")
        XCTAssertFalse(app.contains("Die App wählt nie selbst eine Preisart oder einen Preis"), "alter, falscher Satz")
    }

    func testPostleitzahlNurInDenErlaubtenDateien() throws {
        let sources = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources")
        let allowed: Set<String> = ["BoerseSetup.swift", "BoerseAssistant.swift", "BoerseSetupView.swift", "Boerse.swift",
                                    "BoerseAssistantView.swift", "ResultPreselect.swift", "EbaySell.swift",
                                    // WW-0195/0198: feste Angaben je Börse (nur auf diesem iPhone, siehe Datenblatt).
                                    "BoersePreferences.swift", "BoerseDrafts.swift"]
        let walker = try XCTUnwrap(FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil))
        for case let url as URL in walker where url.pathExtension == "swift" {
            let text = try String(contentsOf: url, encoding: .utf8)
            if text.contains("setup.zip") || text.contains("zipKey") {
                XCTAssertTrue(allowed.contains(url.lastPathComponent), "\(url.lastPathComponent) liest die PLZ")
            }
        }
    }

    func testPaeckchenAufEnglisch() throws {
        let path = try XCTUnwrap(Bundle.main.path(forResource: "en", ofType: "lproj"))
        let bundle = try XCTUnwrap(Bundle(path: path))
        for key in ["parcel.small", "parcel.medium"] {
            let text = bundle.localizedString(forKey: key, value: nil, table: nil)
            XCTAssertTrue(text.lowercased().contains("parcel"), "\(key): \(text)")
        }
    }
}

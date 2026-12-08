import XCTest
@testable import Wiederwert

/// WW-0169: Keine „1 Teile“ (Bewertung 22:24 Nr. 8); der Börsen-Assistent sagt vorab, dass er Fotos in die Mediathek legt.
final class WW0169EinzahlTests: XCTestCase {
    private func text(_ key: String, _ lang: String) throws -> String {
        let bundle = try XCTUnwrap(Bundle(path: try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"))))
        return bundle.localizedString(forKey: key, value: "", table: nil)
    }

    func testSicherungEinzahl() {
        XCTAssertFalse(BackupView.makeLabel(count: 1).contains("Teile"))
        XCTAssertFalse(BackupView.makeLabel(count: 1).contains("items"))
        XCTAssertTrue(BackupView.makeLabel(count: 5).contains("5"))
        XCTAssertFalse(BackupView.partialNote(saved: 1).contains("Teile"))
        XCTAssertFalse(BackupView.partialNote(saved: 1).contains("items"))
        XCTAssertTrue(BackupView.partialNote(saved: 40).contains("40"))
    }

    func testEinzahlSchluesselInBeidenSprachen() throws {
        for lang in ["de", "en"] {
            for key in ["backup.make.one", "backup.partial.one"] {
                let s = try text(key, lang)
                XCTAssertFalse(s.isEmpty || s == key, "\(lang) \(key)")
                XCTAssertFalse(s.contains("%d"), "\(lang) \(key)")
            }
        }
    }

    func testGratisZeileOhneNomenNachZahl() throws {
        for lang in ["de", "en"] {
            for key in ["core.capture.freeLeft", "core.settings.freeLeft.banner"] {
                let s = try text(key, lang)
                XCTAssertTrue(s.contains("%d"), "\(lang) \(key)")
                XCTAssertFalse(s.contains("%d Teile") || s.contains("%d items"), "\(lang) \(key)")
            }
        }
    }

    func testAssistentNenntMediathek() throws {
        XCTAssertTrue(try text("boerse.assist.lead", "de").contains("Mediathek"))
        XCTAssertTrue(try text("boerse.assist.lead", "en").contains("photo library"))
    }
}

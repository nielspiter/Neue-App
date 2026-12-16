import XCTest
import PhotoCore
@testable import Wiederwert

/// WW-0083 (Inhaber 14.12.2026): Fenster der Börse in der App für willhaben und Kleinanzeigen; Wiederwert füllt das Formular,
/// abschicken tut der Nutzer. Kein Passwort bei Wiederwert.
final class WW0083MarketWindowTests: XCTestCase {
    func testOnlyWillhabenAndKleinanzeigen() {
        XCTAssertTrue(MarketWindow.supports(.willhaben))
        XCTAssertTrue(MarketWindow.supports(.kleinanzeigen))
        XCTAssertFalse(MarketWindow.supports(.ebay), "eBay bleibt beim vorhandenen Weg")
        XCTAssertFalse(MarketWindow.supports(.vinted))
        XCTAssertEqual(MarketWindow.startURL(.willhaben)?.host, "www.willhaben.at")
        XCTAssertEqual(MarketWindow.startURL(.kleinanzeigen)?.host, "www.kleinanzeigen.de")
    }

    func testKleinanzeigenFixedFieldIDs() {
        XCTAssertEqual(MarketWindow.fieldIDs(.kleinanzeigen)["title"], "ad-title")
        XCTAssertEqual(MarketWindow.fieldIDs(.kleinanzeigen)["description"], "ad-description")
        XCTAssertEqual(MarketWindow.fieldIDs(.kleinanzeigen)["price"], "ad-price-amount")
        XCTAssertTrue(MarketWindow.fieldIDs(.willhaben).isEmpty, "willhaben erst nach dem Gerätetest")
        let payload = MarketWindow.payload(steps: [], photos: [], boerse: .kleinanzeigen)
        XCTAssertTrue(MarketWindow.script(payload).contains("ad-price-amount"))
        XCTAssertEqual(MarketWindow.startURL(.kleinanzeigen)?.path, "/p-anzeige-aufgeben-schritt2.html")
    }

    func testPriceDigits() {
        XCTAssertEqual(MarketWindow.priceDigits("28 €"), "28")
        XCTAssertEqual(MarketWindow.priceDigits("12,50 € VB"), "12,50")
        XCTAssertEqual(MarketWindow.priceDigits("zu verschenken"), "")
    }

    func testScriptCarriesPayloadSafely() {
        let payload = MarketWindow.Payload(title: "Pulli \"rot\"", description: "Zeile 1\nZeile 2 'ok'", price: "28",
                                           photos: [Data([0xFF, 0xD8]).base64EncodedString()])
        let script = MarketWindow.script(payload)
        XCTAssertTrue(script.contains("Pulli \\\"rot\\\""), "Anführungszeichen maskiert")
        XCTAssertTrue(script.contains("Zeile 1\\nZeile 2"), "Zeilenumbruch maskiert")
        XCTAssertTrue(script.contains("input[type=file]"), "Fotos ins Foto-Feld")
        XCTAssertFalse(script.contains(".submit("), "nichts wird von selbst abgeschickt")
        XCTAssertFalse(script.contains(".click("), "nichts wird von selbst angetippt")
        XCTAssertTrue(script.contains(":not([type=password])"), "Passwort-Felder bleiben unberührt")
    }

    func testResultText() {
        let boerse = Boerse.find(.willhaben)
        XCTAssertEqual(MarketWindow.resultText("", boerse: boerse), T("ww.window.none", "willhaben"))
        XCTAssertTrue(MarketWindow.resultText("title,photos", boerse: boerse).contains(T("ww.window.field.photos")))
    }
}

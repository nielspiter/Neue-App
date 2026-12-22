import XCTest
import PhotoCore
@testable import Wiederwert

/// WW-0083 (Inhaber 14.12.2026): Fenster der Börse in der App für willhaben und Kleinanzeigen; Wiederwert füllt das Formular,
/// abschicken tut der Nutzer. Kein Passwort bei Wiederwert.
final class WW0083MarketWindowTests: XCTestCase {
    func testEveryMarketplaceHasAWindow() {
        for boerse in Boerse.all {
            XCTAssertTrue(MarketWindow.supports(boerse.id), boerse.name)
            XCTAssertEqual(MarketWindow.startURL(boerse.id)?.scheme, "https", boerse.name)
        }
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
        XCTAssertEqual(MarketWindow.priceDigits("1.299 €", locale: Locale(identifier: "de_DE")), "1299", "nicht 1,30")
        XCTAssertEqual(MarketWindow.priceDigits("1.299,50", locale: Locale(identifier: "de_DE")), "1299,50")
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

    func testResultNamesWhatIsStillMissing() {
        let payload = MarketWindow.Payload(title: "Pulli", description: "Warm", price: "28", photos: ["AA=="])
        let boerse = Boerse.find(.kleinanzeigen)
        let text = MarketWindow.resultText("title,description", boerse: boerse, payload: payload)
        let open = [T("ww.window.field.price"), T("ww.window.field.photos")].joined(separator: ", ")
        XCTAssertTrue(text.contains(T("ww.window.missing", open)))
        XCTAssertEqual(MarketWindow.resultText("login", boerse: boerse), T("ww.window.login", boerse.name))
    }

    func testResultText() {
        let boerse = Boerse.find(.willhaben)
        XCTAssertEqual(MarketWindow.resultText("", boerse: boerse), T("ww.window.none", "willhaben"))
        XCTAssertTrue(MarketWindow.resultText("title,photos", boerse: boerse).contains(T("ww.window.field.photos")))
    }
}

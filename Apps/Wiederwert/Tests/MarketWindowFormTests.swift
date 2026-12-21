import XCTest
import WebKit
@testable import Wiederwert

/// Das Ausfüllen im Browser des iPhones (WebKit, Simulator) an nachgebauten Formularen. Die echten Seiten der Börsen
/// verlangen eine Anmeldung und sind damit nicht geprüft.
@MainActor
final class MarketWindowFormTests: XCTestCase {
    private final class Loaded: NSObject, WKNavigationDelegate {
        var done: (() -> Void)?
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) { done?() }
    }

    private func page(_ html: String) async -> WKWebView {
        let view = WKWebView(frame: CGRect(x: 0, y: 0, width: 390, height: 700))
        let loaded = Loaded()
        view.navigationDelegate = loaded
        let ready = expectation(description: "geladen")
        loaded.done = { ready.fulfill() }
        view.loadHTMLString("<meta name=viewport content='width=device-width'><body>" + html, baseURL: nil)
        await fulfillment(of: [ready], timeout: 20)
        view.navigationDelegate = nil
        return view
    }

    private var payload: MarketWindow.Payload {
        MarketWindow.Payload(title: "Jeans \"501\"", description: "Zeile 1\nZeile 2", price: "28",
                             photos: [Data([0xFF, 0xD8, 0xFF, 0xD9]).base64EncodedString()],
                             ids: MarketWindow.fieldIDs(.kleinanzeigen))
    }

    func testFillsFormWithFixedFieldIDs() async throws {
        let view = await page("""
        <header><input id=suche placeholder='Suche nach Titel'></header><input id=ad-title><textarea id=ad-description></textarea>
        <input id=ad-price-amount><input type=file multiple accept='image/*'>
        """)
        let raw = try await view.evaluateJavaScript(MarketWindow.script(payload)) as? String
        XCTAssertEqual(Set((raw ?? "").split(separator: ",")), ["title", "description", "price", "photos"])
        let title = try await view.evaluateJavaScript("document.getElementById('ad-title').value") as? String
        XCTAssertEqual(title, "Jeans \"501\"")
        let search = try await view.evaluateJavaScript("document.getElementById('suche').value") as? String
        XCTAssertEqual(search, "", "das Suchfeld bleibt leer")
        let files = try await view.evaluateJavaScript("document.querySelector('input[type=file]').files.length") as? Int
        XCTAssertEqual(files, 1)
    }

    func testFillsFormFoundByLabels() async throws {
        let view = await page("""
        <label>Titel<input id=a></label><label>Beschreibung<textarea id=b></textarea></label><label>Preis<input id=c></label>
        """)
        let raw = try await view.evaluateJavaScript(MarketWindow.script(payload)) as? String
        XCTAssertEqual(Set((raw ?? "").split(separator: ",")), ["title", "description", "price"])
    }

    func testSignInPageStaysUntouched() async throws {
        let view = await page("<input id=mail aria-label='E-Mail oder Titel'><input type=password>")
        let raw = try await view.evaluateJavaScript(MarketWindow.script(payload)) as? String
        XCTAssertEqual(raw, "login")
        let mail = try await view.evaluateJavaScript("document.getElementById('mail').value") as? String
        XCTAssertEqual(mail, "")
    }
}

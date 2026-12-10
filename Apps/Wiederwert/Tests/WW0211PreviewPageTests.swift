import XCTest
@testable import Wiederwert

/// WW-0211: Seite „Vorschau“ nur in Test-Fassungen und nur mit der Konstante im Quelltext; vor Einreichung aus (STORE.md).
final class WW0211PreviewPageTests: XCTestCase {
    func testZweiSperren() {
        XCTAssertFalse(PreviewPage.isAvailable(receipt: nil, allowed: false), "Konstante aus: nie")
        let sandbox = URL(fileURLWithPath: "/tmp/StoreKit/sandboxReceipt")
        XCTAssertFalse(PreviewPage.isAvailable(receipt: sandbox, allowed: false), "Konstante aus: auch nicht in TestFlight")
        #if DEBUG
        XCTAssertTrue(PreviewPage.isAvailable(receipt: nil, allowed: true), "Debug-Bau mit Konstante")
        #else
        XCTAssertTrue(PreviewPage.isAvailable(receipt: sandbox, allowed: true))
        XCTAssertFalse(PreviewPage.isAvailable(receipt: URL(fileURLWithPath: "/tmp/StoreKit/receipt"), allowed: true), "App Store: nie")
        #endif
    }

    func testPunkteAbWerkAusUndBenannt() {
        XCTAssertEqual(PreviewPage.items.first?.defaultsKey, NewFlow.defaultsKey)
        XCTAssertEqual(Set(PreviewPage.items.map(\.defaultsKey)).count, PreviewPage.items.count, "keine doppelten Schlüssel")
        for item in PreviewPage.items {
            XCTAssertNotEqual(T(item.titleKey), item.titleKey)
            XCTAssertNotEqual(T(item.noteKey), item.noteKey)
        }
        let suite = "WW0211PreviewPageTests"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        XCTAssertFalse(NewFlow.enabled(defaults: defaults, surfaceOn: true), "ab Werk aus")
        defaults.removePersistentDomain(forName: suite)
    }

    func testVorEinreichungAusSteht() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        guard let store = try? String(contentsOf: app.appendingPathComponent("STORE.md"), encoding: .utf8) else {
            throw XCTSkip("STORE.md nicht lesbar")
        }
        XCTAssertTrue(store.contains("Vor Einreichung: Vorschau aus"))
        XCTAssertTrue(store.contains("allowedInSource = false"))
    }
}

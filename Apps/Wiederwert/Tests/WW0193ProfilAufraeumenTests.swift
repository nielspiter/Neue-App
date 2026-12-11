import XCTest
@testable import Wiederwert

/// WW-0193 (Inhaber, Video 9.12.2026): Sparziel, Abend-Runde und „Begrüßung neu starten“ raus aus dem Profil; „Wiederwert“
/// oben als Kopfzeile. Eine schon geplante Abend-Erinnerung wird beim Start zurückgenommen.
final class WW0193ProfilAufraeumenTests: XCTestCase {
    private let suite = "WW0193ProfilAufraeumenTests"

    func testAbendRundeWirdZurueckgenommen() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        defaults.set(true, forKey: RetiredSettings.eveningKey)
        var cancelled: [String] = []
        XCTAssertTrue(RetiredSettings.apply(defaults: defaults, cancel: { cancelled += $0 }))
        XCTAssertEqual(cancelled, [RetiredSettings.eveningReminderID])
        XCTAssertNil(defaults.object(forKey: RetiredSettings.eveningKey), "Schalter vergessen")
        XCTAssertFalse(RetiredSettings.apply(defaults: defaults, cancel: { cancelled += $0 }), "nur einmal")
        XCTAssertEqual(cancelled.count, 1)
        defaults.removePersistentDomain(forName: suite)
    }

    func testAusgeschalteteAbendRundeOhneMitteilung() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        defaults.set(false, forKey: RetiredSettings.eveningKey)
        var cancelled: [String] = []
        XCTAssertFalse(RetiredSettings.apply(defaults: defaults, cancel: { cancelled += $0 }))
        XCTAssertTrue(cancelled.isEmpty)
        XCTAssertNil(defaults.object(forKey: RetiredSettings.eveningKey))
        defaults.removePersistentDomain(forName: suite)
    }

    func testKopfzeileUndProfil() throws {
        XCTAssertEqual(T("brand.name"), "Wiederwert")
        let views = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views")
        guard let profile = try? String(contentsOf: views.appendingPathComponent("OtherViews.swift"), encoding: .utf8),
              let stack = try? String(contentsOf: views.appendingPathComponent("StackView.swift"), encoding: .utf8)
        else { throw XCTSkip("Quelltext nicht lesbar") }
        XCTAssertFalse(profile.contains("T(\"profile.goal\")"), "Sparziel raus")
        XCTAssertFalse(profile.contains("T(\"profile.evening\")"), "Abend-Runde raus")
        let redo = try XCTUnwrap(profile.range(of: "T(\"profile.redo\")"))
        let debug = try XCTUnwrap(profile.range(of: "#if DEBUG", options: .backwards, range: profile.startIndex..<redo.lowerBound))
        XCTAssertNil(profile[debug.upperBound..<redo.lowerBound].range(of: "#endif"), "„Begrüßung neu starten“ nur in Test-Bauten")
        // WW-0277 (Video 10.12., A1): Der Name kommt aus einer Stelle (`AppName.display` liest `brand.name`).
        XCTAssertTrue(stack.contains(".navigationTitle(newSurface ? AppName.display : T(\"stack.title\"))"))
        XCTAssertEqual(AppName.display, "Wiederwert")
    }
}

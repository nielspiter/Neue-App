import XCTest
import PhotoCore
@testable import Wiederwert

/// WW-0248 (Soll-Video E2): Reihenfolge im Profil zur Wahl in der Vorschau; ab Werk unverändert; Datenschutz und
/// Rechtliches immer sichtbar.
final class WW0248ProfileOrderTests: XCTestCase {
    private func defaults() -> UserDefaults {
        let name = "WW0248-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        return d
    }

    func testAbWerkWieBisher() {
        let d = defaults()
        XCTAssertNil(ProfileOrder.current(defaults: d), "ab Werk kein eigenes Layout (Kern wie bisher)")
        d.set("unbekannt", forKey: ProfileOrder.defaultsKey)
        XCTAssertNil(ProfileOrder.current(defaults: d))
        d.set(ProfileOrder.dailyFirst.rawValue, forKey: ProfileOrder.defaultsKey)
        XCTAssertEqual(ProfileOrder.current(defaults: d), .dailyFirst)
    }

    func testBoersenZuerstUndPflichtBloeckeSichtbar() {
        for order in ProfileOrder.allCases {
            let resolved = order.layout.resolvedOrder
            XCTAssertEqual(resolved.first, .app, "\(order): Börsen zuerst")
            for block in [CoreSettingsLayout.Block.subscription, .privacy, .help, .legal] {
                XCTAssertTrue(resolved.contains(block), "\(order): \(block) fehlt")
            }
            XCTAssertNotEqual(order.layout.titles[.privacy].map { $0.isEmpty }, true, "\(order): Datenschutz mit Überschrift")
            XCTAssertNotEqual(T(order.titleKey), order.titleKey)
        }
        let grouped = ProfileOrder.aboAfterBoersen.layout.resolvedOrder
        let privacy = grouped.firstIndex(of: .privacy)!
        XCTAssertEqual(grouped[privacy + 1], .legal, "Rechtliches direkt unter der Überschrift „Datenschutz und Rechtliches“")
    }

    func testQuelltext() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        guard let views = try? String(contentsOf: app.appendingPathComponent("Sources/Views/OtherViews.swift"), encoding: .utf8)
        else { throw XCTSkip("Quelltext nicht lesbar") }
        XCTAssertTrue(views.contains("layout: ProfileOrder.current()?.layout"))
        for key in ["labs.profileOrder", "labs.profileOrder.standard", "labs.profileOrder.note", "profile.group.privacyLegal"] {
            XCTAssertNotEqual(T(key), key, "Text fehlt: \(key)")
        }
    }
}

import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0190 (Messlatte A21/A17): Zustimmung zur KI-Auswertung in der neuen Oberfläche zurücknehmbar.
final class Z2Gp0190ConsentLinkTests: XCTestCase {

    func testOnlyStage2OfNewSurface() {
        let d = UserDefaults(suiteName: "z2gp0190-" + UUID().uuidString)!
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2ConsentLink.isOn(defaults: d))
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2ConsentLink.isOn(defaults: d))
    }

    func testShowsOnlyOnTheDataSubpage() {
        XCTAssertTrue(Z2ConsentLink.shows(pages: [.export, .backup], on: true))
        XCTAssertFalse(Z2ConsentLink.shows(pages: [.export, .backup], on: false))
        XCTAssertFalse(Z2ConsentLink.shows(pages: [.units, .widgets, .todayLayout], on: true))
        XCTAssertFalse(Z2ConsentLink.shows(pages: [.goalEditor, .dailyTargets], on: true))
    }

    /// Die Profil-Gruppe „Daten“ führt wirklich auf Export und Sicherung (sonst erschiene der Abschnitt nirgends).
    func testProfileDataGroupContainsExport() throws {
        let source = try String(contentsOf: URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/NewProfileView.swift"), encoding: .utf8)
        XCTAssertTrue(source.contains("case .data: return .pages([.export, .backup"))
        XCTAssertTrue(source.contains("Z2ConsentSection()"))
    }

    /// Der Abschnitt nimmt über den Kern-Weg zurück, nicht über einen eigenen Schlüssel.
    func testWithdrawUsesCoreAPI() throws {
        let source = try String(contentsOf: URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/Z2ConsentSection.swift"), encoding: .utf8)
        XCTAssertTrue(source.contains("core.withdrawAIConsent()"))
        XCTAssertFalse(source.contains("UserDefaults"))
    }

    func testLineNamesServiceAndState() {
        XCTAssertTrue(Z2ConsentLink.line(hasConsent: true, service: "OpenAI").contains("OpenAI"))
        XCTAssertTrue(Z2ConsentLink.line(hasConsent: false, service: "OpenAI").contains("OpenAI"))
        XCTAssertNotEqual(Z2ConsentLink.line(hasConsent: true, service: "X"), Z2ConsentLink.line(hasConsent: false, service: "X"))
    }

    func testTextsExistInBothLanguagesWithoutBlanketClaims() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        for lang in ["de", "en"] {
            let text = try String(contentsOf: root.appendingPathComponent("Resources/\(lang).lproj/Localizable.strings"),
                                  encoding: .utf8)
            for key in Z2ConsentLink.keys {
                let line = text.split(separator: "\n").first { $0.hasPrefix("\"\(key)\" = ") }
                XCTAssertNotNil(line, "\(key) fehlt in \(lang)")
                // MESSLATTE A17: keine Pauschalsätze.
                for word in ["bleibt auf dem iPhone", "stays on your iPhone", "niemand", "nobody"] {
                    XCTAssertNil(line?.range(of: word), "\(key) in \(lang): \(word)")
                }
            }
        }
    }
}

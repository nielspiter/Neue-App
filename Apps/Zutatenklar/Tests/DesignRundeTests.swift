import XCTest
import SwiftUI
import UIKit
@testable import Zutatenklar

/// Design-Runde vom 28.12.2026 (E1, E2, E5, E6): was sich daran rechnen lässt. Jede Prüfung schlägt auf dem Stand davor fehl.
final class DesignRundeTests: XCTestCase {
    /// Die Texte werden auf Deutsch geprüft, egal welche Sprache der Test-Mac hat.
    override func setUp() {
        super.setUp()
        UserDefaults.standard.set("de", forKey: AppLanguageChoice.defaultsKey)
    }

    override func tearDown() {
        UserDefaults.standard.removeObject(forKey: AppLanguageChoice.defaultsKey)
        super.tearDown()
    }

    // MARK: E1

    func testPageAddsOnlyWhatIsMissingAboveTheBar() {
        XCTAssertEqual(ShellSpace.missing(wanted: 83, given: 34), 49)
        XCTAssertEqual(ShellSpace.missing(wanted: 83, given: 83), 0)
        XCTAssertEqual(ShellSpace.missing(wanted: 34, given: 300), 0, "Tastatur offen: nichts dazu")
    }

    // MARK: E5

    func testLockedButtonSaysWhatIsMissing() {
        XCTAssertEqual(QuestionsView.buttonTitle(last: false, answered: false), "Wähle mindestens eine")
        XCTAssertEqual(QuestionsView.buttonTitle(last: true, answered: false), "Wähle eine Möglichkeit")
        XCTAssertEqual(QuestionsView.buttonTitle(last: false, answered: true), T("common.next"))
        XCTAssertEqual(QuestionsView.buttonTitle(last: true, answered: true), T("q.finish"))
    }

    // MARK: Sprache und Region

    func testDatesFollowTheLanguageOfTheTextsAndKeepTheRegion() {
        let polish = AppLanguageChoice.locale(code: "pl", region: "AT")
        XCTAssertEqual(polish.language.languageCode?.identifier, "pl")
        XCTAssertEqual(polish.region?.identifier, "AT")
        XCTAssertEqual(AppLanguageChoice.locale(code: "en", region: nil).identifier, "en")
    }

    // MARK: Farben (nur auf dem Mac)

    @MainActor func testColoursAreReadable() {
        // Wert über ZKStyle: Gegenrechnung nach WCAG, hell und dunkel.
        for style in [UIUserInterfaceStyle.light, .dark] {
            XCTAssertGreaterThanOrEqual(contrast(ZKStyle.mute, ZKStyle.page, style), 4.5, "Nebentext")
            XCTAssertGreaterThanOrEqual(contrast(ZKStyle.mute, ZKStyle.locked, style), 4.5, "gesperrter Knopf")
            XCTAssertGreaterThanOrEqual(contrast(ZKStyle.onMark, Verdict.fits.stroke, style), 7, "Wort auf Grün")
            XCTAssertGreaterThanOrEqual(contrast(ZKStyle.onMark, Verdict.unclear.stroke, style), 7)
            XCTAssertGreaterThanOrEqual(contrast(ZKStyle.onMark, Verdict.conflicts.stroke, style), 7)
        }
    }

    private func contrast(_ a: Color, _ b: Color, _ style: UIUserInterfaceStyle) -> CGFloat {
        func light(_ colour: Color) -> CGFloat {
            var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
            UIColor(colour).resolvedColor(with: UITraitCollection(userInterfaceStyle: style)).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
            func linear(_ part: CGFloat) -> CGFloat { part <= 0.03928 ? part / 12.92 : pow((part + 0.055) / 1.055, 2.4) }
            return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
        }
        let values = [light(a), light(b)].sorted()
        return (values[1] + 0.05) / (values[0] + 0.05)
    }

    // MARK: E6

    @MainActor func testScreenMarkIsNeverOverwrittenFromBelow() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder); ShotScreen.reset() }
        func mark() throws -> String { try String(contentsOf: folder.appendingPathComponent(ShotScreen.fileName), encoding: .utf8) }
        ShotScreen.reset()
        ShotScreen.show("start", layer: .page, in: folder)
        XCTAssertEqual(try mark(), "start/de")
        ShotScreen.show("ergebnis-pizza", layer: .cover, in: folder)
        ShotScreen.show("start", layer: .page, in: folder)
        XCTAssertEqual(try mark(), "ergebnis-pizza/de")
        ShotScreen.show("fragen-pizza", layer: .sheet, in: folder)
        XCTAssertEqual(try mark(), "fragen-pizza/de")
    }

    @MainActor func testEveryDemoProductHasItsOwnScreenName() {
        for sample in ScreenshotSupport.samples {
            XCTAssertEqual(ShotScreen.product(DemoData.title(sample.key)), sample.key)
        }
        XCTAssertEqual(ShotScreen.product("Etwas Eigenes"), "eigenes")
        XCTAssertFalse(ShotScreen.isOn(UserDefaults(suiteName: "zutatenklar.leer")!), "ohne Startargument aus")
    }

    // MARK: Datenschutz-Datei

    func testPrivacyManifestNamesTheDeviceID() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let plist = try XCTUnwrap(try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let types = try XCTUnwrap(plist["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        let device = try XCTUnwrap(types.first { $0["NSPrivacyCollectedDataType"] as? String == "NSPrivacyCollectedDataTypeDeviceID" })
        XCTAssertEqual(device["NSPrivacyCollectedDataTypeLinked"] as? Bool, false)
        XCTAssertEqual(device["NSPrivacyCollectedDataTypeTracking"] as? Bool, false)
        XCTAssertEqual(device["NSPrivacyCollectedDataTypePurposes"] as? [String], ["NSPrivacyCollectedDataTypePurposeAppFunctionality"])
    }
}

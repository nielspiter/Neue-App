import XCTest
import PhotoCore
@testable import Wiederwert

/// WW-0049: Ein Wort für Fotografieren. Mit `NewSurface.isOn` heißen Mittelknopf, Kamera-Titel und Stapel-Knopf
/// einheitlich; `scan.step.3` nennt keinen Wiederverkaufswert mehr. Alte Oberfläche unverändert.
final class WW0049OneWordTests: XCTestCase {
    private let newKeys = ["scan.button.new", "scan.title.new", "scan.step.3.new", "stack.scan.first.new"]

    /// Die neuen Schlüssel gibt es in DE und EN (gleiche Schlüssel, Platzhalter wie in den alten).
    func testNewKeysExistInBothLanguages() {
        for key in newKeys {
            XCTAssertNotEqual(T(key), key, "Text fehlt: \(key)")
        }
        for lang in ["de", "en"] {
            let path = Self.appURL.appendingPathComponent("Resources/\(lang).lproj/Localizable.strings").path
            let text = (try? String(contentsOfFile: path, encoding: .utf8)) ?? ""
            for key in newKeys {
                XCTAssertTrue(text.contains("\"\(key)\" ="), "\(lang): \(key) fehlt")
            }
        }
    }

    /// Kein Preisversprechen mehr im Analyse-Schritt, weder Deutsch noch Englisch.
    func testStepThreeMakesNoResalePromise() {
        let text = T("scan.step.3.new").lowercased()
        XCTAssertFalse(text.contains("wiederverkauf"), "scan.step.3.new")
        XCTAssertFalse(text.contains("resale"), "scan.step.3.new")
        XCTAssertNotEqual(T("scan.step.3.new"), T("scan.step.3"), "Text unverändert")
    }

    /// Schalter aus (so laufen die Tests): alte Titel und alter Analyse-Schritt bleiben.
    func testOldTextsUnchangedWithSwitchOff() throws {
        try XCTSkipIf(NewSurface.isOn, "Schalter an")
        let config = AppRecipe.scanConfig(answers: OnboardingAnswers())
        XCTAssertEqual(config.title, T("scan.title"))
        XCTAssertEqual(config.analyzingSteps, [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")])
    }

    /// Schalter an: Kamera-Titel und Analyse-Schritt nutzen die neuen Schlüssel; Angebots-Prüfung bleibt wie sie ist.
    func testNewSurfaceUsesNewTexts() throws {
        try XCTSkipUnless(NewSurface.isOn, "Schalter aus")
        let config = AppRecipe.scanConfig(answers: OnboardingAnswers())
        XCTAssertEqual(config.title, T("scan.title.new"))
        XCTAssertEqual(config.analyzingSteps[2], T("scan.step.3.new"))
        XCTAssertEqual(AppRecipe.scanConfig(answers: OnboardingAnswers(), checkingOffer: true).title, T("bargain.scan.title"))
    }

    /// Die Stellen (Mittelknopf, Stapel-Knopf, Kamera-Titel) fragen den Schalter nur über `NewSurface.isOn` ab und
    /// nutzen die neuen Schlüssel dahinter. Prüft den Quelltext, weil die Ansichten ohne Oberfläche nicht laufen.
    func testSurfacesUseNewKeysBehindSwitch() throws {
        let root = try source("Views/RootView.swift")
        XCTAssertTrue(root.contains("NewSurface.isOn ? T(\"scan.button.new\") : T(\"scan.button\")"), "Mittelknopf")
        let stack = try source("Views/StackView.swift")
        XCTAssertTrue(stack.contains("NewSurface.isOn ? T(\"stack.scan.first.new\") : T(\"stack.scan.first\")"), "Stapel-Knopf")
        let recipe = try source("Recipe.swift")
        XCTAssertTrue(recipe.contains("NewSurface.isOn ? T(\"scan.title.new\") : T(\"scan.title\")"), "Kamera-Titel")
        XCTAssertTrue(recipe.contains("NewSurface.isOn ? T(\"scan.step.3.new\") : T(\"scan.step.3\")"), "scan.step.3")
    }

    private static var appURL: URL {
        // …/Apps/Wiederwert/Tests/<Datei> -> …/Apps/Wiederwert
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    }

    private func source(_ relative: String) throws -> String {
        try String(contentsOf: Self.appURL.appendingPathComponent("Sources/\(relative)"), encoding: .utf8)
    }
}

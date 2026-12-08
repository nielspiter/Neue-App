import XCTest
@testable import GainPlate

/// GP-0206 (Neubewertung 8.12., Top 2): Belegfoto 4 zeigt das echte Korrektur-Blatt des Ergebnisses (Kern-Schalter
/// `-shotCorrect YES`), nicht mehr die Detailansicht eines Eintrags. Das Blatt geht nur im Fotolauf von selbst auf.
final class Z2Gp0206CorrectionShotTests: XCTestCase {

    func testOpensOnlyWithCoreSwitchAndPhotoRun() {
        let d = UserDefaults(suiteName: "z2gp0206-" + UUID().uuidString)!
        XCTAssertFalse(Z2BelegShots.opensCorrection(true, defaults: d), "ohne -shotStage nie")
        d.set("2", forKey: "shotStage")
        XCTAssertTrue(Z2BelegShots.opensCorrection(true, defaults: d))
        XCTAssertFalse(Z2BelegShots.opensCorrection(false, defaults: d), "ohne -shotCorrect nie")
    }

    func testPhotoFourUsesTheCorrectionSheetLine() throws {
        let entry = try XCTUnwrap(Z2BelegShots.pflichtfotos.first { $0.nummer == 4 })
        XCTAssertEqual(entry.fotos, ["privat-s2-beleg-4-korrigieren"])
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("screenshots.txt")
        let text = try String(contentsOf: url, encoding: .utf8)
        let line = try XCTUnwrap(text.split(separator: "\n").first { $0.hasPrefix("privat-s2-beleg-4-korrigieren ") })
        for arg in ["-shotCorrect YES", "-shotScan YES", "-newSurface YES", "-surfaceStage2 YES", "-shotStage 2"] {
            XCTAssertTrue(line.contains(arg), "Fotozeile ohne \(arg)")
        }
    }

    func testResultViewWiresTheCoreSwitch() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/MealResultView.swift")
        let text = try String(contentsOf: url, encoding: .utf8)
        XCTAssertTrue(text.contains("Z2BelegShots.opensCorrection(scan.opensCorrectionForShot)"))
        XCTAssertTrue(text.contains(".sheet(isPresented: $showCorrection)"))
    }
}

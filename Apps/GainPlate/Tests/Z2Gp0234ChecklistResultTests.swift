import XCTest
@testable import GainPlate

/// GP-0234: Prüfliste für Belegfoto 3 (ganzes Ergebnis). App-Texte stehen in DE und EN und werden im Ergebnis gezeigt;
/// Kern-Texte stehen in den Texten des Kerns und werden vom Kern-Baustein gezeigt.
final class Z2Gp0234ChecklistResultTests: XCTestCase {
    private var repo: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
    }

    func testEveryNumberHasAList() {
        XCTAssertTrue(Z2BelegChecklist.ohneListe.isEmpty)
        XCTAssertEqual(Set(Z2BelegChecklist.mussZeigen.keys), Set(1...8))
        XCTAssertEqual(Z2BelegChecklist.mussZeigen[3], Z2BelegChecklist.ergebnis)
    }

    func testResultTextsAreShownUnconditionallyByTheResultView() throws {
        let view = try String(contentsOf: repo.appendingPathComponent("Apps/GainPlate/Sources/Views/MealResultView.swift"),
                              encoding: .utf8)
        for key in Z2BelegChecklist.ergebnis where !key.hasSuffix(".ns") {
            XCTAssertTrue(view.contains("T(\"\(key)\")"), key)
        }
        // GP-0246: Circa-Hinweis der neuen Oberfläche kommt über `ApproxDisplay.photoHint(kcal:)`.
        for key in Z2BelegChecklist.ergebnis where key.hasSuffix(".ns") {
            XCTAssertEqual(NewSurfaceWording.key(String(key.dropLast(3)), on: true), key)
        }
        XCTAssertTrue(view.contains("ApproxDisplay.photoHint(kcal: scaled.kcal)"))
        XCTAssertTrue(view.contains("itemsCard.id(Z2ResultScrollShot.itemsID)"))
        XCTAssertTrue(view.contains("SourceNote(.estimated, source: Z2ResultSource.source(), asOf: analyzedAt)"))
        XCTAssertTrue(view.contains("MedicalDisclaimer()"))
    }

    func testKernTextsExistInTheKernInBothLanguages() throws {
        let kern = repo.appendingPathComponent("Packages/PhotoCore/Sources/PhotoCore")
        for lang in ["de", "en"] {
            let text = try String(contentsOf: kern.appendingPathComponent("Resources/\(lang).lproj/Localizable.strings"),
                                  encoding: .utf8)
            for (n, keys) in Z2BelegChecklist.kernZeigt {
                for key in keys { XCTAssertTrue(text.contains("\"\(key)\" = "), "Nr. \(n): \(key) fehlt im Kern (\(lang))") }
            }
        }
        let trust = try String(contentsOf: kern.appendingPathComponent("Components/Trust.swift"), encoding: .utf8)
        let safety = try String(contentsOf: kern.appendingPathComponent("Safety/Safety.swift"), encoding: .utf8)
        XCTAssertTrue(trust.contains("L(\"trust.kind.estimated\")"))
        XCTAssertTrue(safety.contains("L(\"disclaimer.medical\")"))
    }
}

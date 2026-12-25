import XCTest
@testable import GainPlate

/// GP-0209: Pflicht-Belegfoto 3 („ganzes Ergebnis bis zum Ende“) in drei Abschnitten: oben, Posten, Ende.
final class Z2Gp0209ResultSectionsShotTests: XCTestCase {
    private var appURL: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }

    func testTargetOnlyInPhotoRunAndOnlyKnownValues() {
        let d = UserDefaults(suiteName: "z2gp0209-" + UUID().uuidString)!
        d.set("end", forKey: Z2ResultScrollShot.defaultsKey)
        XCTAssertNil(Z2ResultScrollShot.target(defaults: d), "ohne -shotStage nie")
        d.set("2", forKey: "shotStage")
        XCTAssertEqual(Z2ResultScrollShot.target(defaults: d), Z2ResultScrollShot.endID)
        d.set("items", forKey: Z2ResultScrollShot.defaultsKey)
        XCTAssertEqual(Z2ResultScrollShot.target(defaults: d), Z2ResultScrollShot.itemsID)
        d.set("unten", forKey: Z2ResultScrollShot.defaultsKey)
        XCTAssertNil(Z2ResultScrollShot.target(defaults: d))
    }

    func testResultViewCarriesBothAnchors() throws {
        let text = try String(contentsOf: appURL.appendingPathComponent("Sources/Views/MealResultView.swift"), encoding: .utf8)
        XCTAssertTrue(text.contains("itemsCard.id(Z2ResultScrollShot.itemsID)"))
        XCTAssertTrue(text.contains("MedicalDisclaimer().id(Z2ResultScrollShot.endID)"))
        XCTAssertTrue(text.contains("Z2ResultScrollShot.target()"))
    }

    func testPhotoThreeHasThreeSectionsInStage2() throws {
        let entry = try XCTUnwrap(Z2BelegShots.pflichtfotos.first { $0.nummer == 3 })
        let prefix = try XCTUnwrap(entry.fotos.first)
        let lines = try String(contentsOf: appURL.appendingPathComponent("screenshots.txt"), encoding: .utf8)
            .split(separator: "\n").map(String.init).filter { $0.hasPrefix(prefix) }
        XCTAssertEqual(lines.count, 3, "oben, Posten, Ende")
        XCTAssertEqual(lines.filter { $0.contains("-shotScrollTo items") }.count, 1)
        XCTAssertEqual(lines.filter { $0.contains("-shotScrollTo end") }.count, 1)
        for line in lines {
            XCTAssertTrue(line.contains("-shotScan YES") && line.contains("-surfaceStage2 YES"), line)
        }
    }
}

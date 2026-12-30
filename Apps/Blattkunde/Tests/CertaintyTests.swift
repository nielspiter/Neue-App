import XCTest
import PhotoCore
@testable import Blattkunde

/// Sicherheit ehrlich zeigen: weitere Kandidaten bei unsicherer Bestimmung, keine Gesundmeldung für Kunstpflanzen.
final class CertaintyTests: XCTestCase {
    private func plant(_ confidence: String, isPlant: Bool = true, tip: String = "") -> PlantID {
        PlantID(isPlant: isPlant, commonName: isPlant ? "Fensterblatt" : "", botanicalName: "", confidence: confidence,
                lookalikes: [Lookalike(commonName: "Baumfreund", botanicalName: "", difference: ""),
                             Lookalike(commonName: "Fensterblatt", botanicalName: "", difference: "")],
                tip: tip)
    }

    func testCandidatesOnlyWhenUnsure() {
        XCTAssertEqual(plant("low").otherCandidates, ["Baumfreund"])
        XCTAssertEqual(plant("medium").otherCandidates, [])
        XCTAssertEqual(plant("high").otherCandidates, [])
    }

    func testArtificialPlantIsNamed() {
        let fake = plant("low", isPlant: false, tip: "Das ist eine künstliche Pflanze.")
        XCTAssertTrue(fake.isArtificial)
        XCTAssertEqual(fake.rejection?.title, T("reject.fake.title"))
        XCTAssertFalse(plant("high", tip: "Nutzen Sie kein künstliches Licht.").isArtificial)
        XCTAssertFalse(plant("low", isPlant: false, tip: "Bitte ein Blatt fotografieren.").isArtificial)
    }

    func testArtificialPlantNeverGetsHealthy() {
        let fake = Diagnosis(isPlant: true, plantName: "Kunstpflanze", problem: "Alles in Ordnung", quickFix: "", causes: [],
                             steps: [], recheckDays: 0, severity: "healthy", tip: "")
        XCTAssertFalse(fake.isUsable)
        XCTAssertEqual(fake.rejection?.title, T("reject.fake.title"))
    }
}

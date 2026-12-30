import XCTest
@testable import Fangbuch

/// Bei unsicherer Art nie nur eine zur Wahl, jede mit Merkmal.
final class ArtwahlTests: XCTestCase {
    private func analysis(_ species: FishSpecies, _ confidence: String, alternatives: [AlternativeSpecies] = [],
                          name: String? = nil) -> CatchAnalysis {
        var result = CatchAnalysis.manual(species: species, name: name ?? species.title, lengthCm: 40)
        result.species.confidence = confidence
        result.alternatives = alternatives
        return result
    }

    func testDoubtOnlyWithoutCertaintyAndWithoutChoice() {
        XCTAssertTrue(SpeciesChoice.isDoubtful(analysis(.pike, "low"), chosen: nil))
        XCTAssertTrue(SpeciesChoice.isDoubtful(analysis(.pike, "medium"), chosen: nil))
        XCTAssertFalse(SpeciesChoice.isDoubtful(analysis(.pike, "high"), chosen: nil))
        XCTAssertFalse(SpeciesChoice.isDoubtful(analysis(.pike, "low"), chosen: .pike))
    }

    /// Auch ohne Verwechslungsart der Auswertung stehen für jede Art zwei bis drei da, jede mit Merkmal.
    func testEverySpeciesOffersTwoOrThree() {
        for species in FishSpecies.selectable {
            let choices = SpeciesChoice.list(for: analysis(species, "low"))
            XCTAssertTrue((2...3).contains(choices.count), "\(species)")
            XCTAssertEqual(choices.first?.species, species)
            XCTAssertEqual(Set(choices.map(\.id)).count, choices.count, "\(species)")
            for choice in choices {
                XCTAssertFalse(choice.trait.isEmpty, "\(choice.species)")
                XCTAssertNotEqual(choice.trait, "species.trait.\(choice.species.rawValue)")
            }
        }
    }

    func testNamedAlternativesComeFirstWithTheirDifference() {
        let other = AlternativeSpecies(speciesID: "rudd", name: "Rotfeder", difference: "Maul nach oben")
        let choices = SpeciesChoice.list(for: analysis(.roach, "medium", alternatives: [other, other]))
        XCTAssertEqual(choices.map(\.species), [.roach, .rudd], "keine Art doppelt")
        XCTAssertEqual(choices.last?.trait, "Maul nach oben")
    }

    func testUnlistedNameStaysVisible() {
        let other = AlternativeSpecies(speciesID: "other", name: "Dorsch", difference: "")
        let choices = SpeciesChoice.list(for: analysis(.pike, "low", alternatives: [other]))
        XCTAssertEqual(choices.map(\.name), [FishSpecies.pike.title, "Dorsch"])
        // Eine Art außerhalb der Liste ohne Alternative: Die Karte hat dazu immer noch „Andere Art wählen“.
        XCTAssertEqual(SpeciesChoice.list(for: analysis(.other, "low", name: "Dorsch")).count, 1)
    }
}

import XCTest
import PhotoCore
@testable import Blattkunde

/// Neue Gestaltung (`LookVariant.bold`): der Schalter und die Seite „Noch nicht sicher“.
final class LookVariantTests: XCTestCase {
    private func plant(_ confidence: String, toxicity: Toxicity = .unknown) -> PlantID {
        PlantID(isPlant: true, commonName: "Fensterblatt", botanicalName: "Monstera deliciosa", confidence: confidence, needMore: "leaf_underside",
                lookalikes: [Lookalike(commonName: "Baumfreund", botanicalName: "", difference: "")], toxicity: toxicity)
    }

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic)
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    func testDeletingSettingsResetsTheLook() throws {
        let suite = "look-test"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set("bold", forKey: LookVariant.storageKey)
        Household.eraseSettings(defaults: defaults)
        XCTAssertNil(defaults.string(forKey: LookVariant.storageKey))
    }

    /// Unsicher: kein Name in der Überschrift, aber alle Kandidaten darunter.
    func testAnUnsureNameIsNeverTheHeadline() throws {
        let low = plant("low")
        XCTAssertEqual(UnsurePlant.headline(low), T("unsure.title"))
        XCTAssertFalse(UnsurePlant.headline(low).contains("Fensterblatt"))
        let guesses = try XCTUnwrap(UnsurePlant.guesses(low))
        XCTAssertTrue(guesses.contains("Fensterblatt") && guesses.contains("Baumfreund"), guesses)
        let medium = plant("medium")
        XCTAssertEqual(UnsurePlant.headline(medium), T("unsure.likely", "Fensterblatt"))
        XCTAssertEqual(UnsurePlant.guesses(medium), "Monstera deliciosa")
    }

    /// Sobald eine Stufe warnt, bleibt das ganze Giftfeld stehen; ein zurückgehaltenes „ungiftig“ zählt als unbekannt.
    func testKnownDangerKeepsTheFullToxicField() {
        XCTAssertTrue(UnsurePlant.showsOneWarning(plant("low").shown.toxicity))
        let safe = Toxicity(humans: .safe, dogs: .safe, cats: .safe, note: "", source: "")
        XCTAssertTrue(UnsurePlant.showsOneWarning(plant("low", toxicity: safe).shown.toxicity))
        for level in [ToxicLevel.mild, .toxic] {
            let tox = Toxicity(humans: .unknown, dogs: .unknown, cats: level, note: "", source: "")
            XCTAssertFalse(UnsurePlant.showsOneWarning(plant("low", toxicity: tox).shown.toxicity))
        }
    }

    #if DEBUG
    func testTheUnsureExampleIsReallyUnsure() throws {
        let data = try JSONEncoder().encode(plant("high"))
        let shown = try JSONDecoder().decode(PlantID.self, from: XCTUnwrap(AppRecipe.unsure(data)))
        XCTAssertTrue(shown.asksForMorePhotos)
        XCTAssertTrue(shown.isUsable)
        XCTAssertEqual(shown.needMore, "leaf_underside")
        XCTAssertEqual(shown.toxicity.worst, .unknown)
    }
    #endif
}

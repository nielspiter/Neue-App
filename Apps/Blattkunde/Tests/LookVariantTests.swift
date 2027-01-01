import XCTest
import UIKit
import PhotoCore
@testable import Blattkunde

/// Neue Gestaltung (`LookVariant.bold`): der Schalter und die Ergebnisseite.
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

    /// Unsicher steht der Name nie allein in der Überschrift, und der andere Kandidat steht dabei.
    func testAnUnsureNameNeverStandsAlone() {
        let low = plant("low")
        XCTAssertEqual(UnsurePlant.headline(low), T("unsure.maybe", "Fensterblatt"))
        XCTAssertNotEqual(UnsurePlant.headline(low), "Fensterblatt")
        XCTAssertEqual(UnsurePlant.others(low), T("result.candidates", "Baumfreund"))
        let medium = plant("medium")
        XCTAssertEqual(UnsurePlant.headline(medium), T("unsure.likely", "Fensterblatt"))
        XCTAssertNotEqual(UnsurePlant.headline(medium), "Fensterblatt")
        XCTAssertEqual(UnsurePlant.headline(plant("high")), "Fensterblatt")
        XCTAssertNil(UnsurePlant.others(plant("high")))
    }

    /// Sobald eine Stufe warnt oder die Bestimmung sicher ist, bleibt das ganze Giftfeld stehen; ein zurückgehaltenes „ungiftig“
    /// zählt als unbekannt.
    func testKnownDangerKeepsTheFullToxicField() {
        XCTAssertTrue(UnsurePlant.showsOneWarning(plant("low").shown))
        XCTAssertFalse(UnsurePlant.showsOneWarning(plant("high").shown))
        let safe = Toxicity(humans: .safe, dogs: .safe, cats: .safe, note: "", source: "")
        XCTAssertTrue(UnsurePlant.showsOneWarning(plant("low", toxicity: safe).shown))
        for level in [ToxicLevel.mild, .toxic] {
            let tox = Toxicity(humans: .unknown, dogs: .unknown, cats: level, note: "", source: "")
            XCTAssertFalse(UnsurePlant.showsOneWarning(plant("low", toxicity: tox).shown))
        }
    }

    /// Die Dreierleiste nennt immer alle drei Gruppen, wer im Haushalt lebt zuerst; mit und ohne Haustiere.
    func testTheWarningNamesEveryone() {
        for members in [[], ["none"], ["cat"], ["dog", "kids"], ["cat", "dog", "kids"]] {
            let groups = UnsurePlant.groups(.unknown, members: members)
            XCTAssertEqual(Set(groups.map { $0.id }), ["cat", "dog", "kids"])
            XCTAssertTrue(groups.allSatisfy { $0.level == .unknown && $0.level.label == T("tox.level.unknown") })
        }
        XCTAssertEqual(UnsurePlant.groups(.unknown, members: ["dog"]).map { $0.id }, ["dog", "cat", "kids"])
        XCTAssertEqual(UnsurePlant.groups(.unknown, members: ["dog"]).filter { $0.isHome }.map { $0.id }, ["dog"])
        let mixed = Toxicity(humans: .mild, dogs: .unknown, cats: .toxic, note: "", source: "")
        XCTAssertEqual(UnsurePlant.groups(mixed, members: []).map { $0.level }, [.toxic, .unknown, .mild])
        // Fernhalten, der Grund dafür, Hilfe holen und ob das Foto zählt: in jeder Sprache da.
        for key in ["unsure.away", "tox.unsure", "tox.band.help", "poison.open", "unsure.free", "unsure.counts", "save.difference",
                    "save.garden.what", "save.herbar.what"] {
            XCTAssertNotEqual(T(key), key)
            XCTAssertFalse(T(key).isEmpty)
        }
    }

    /// Kein Wort bricht: Ein langes Wort macht den ganzen Namen kleiner, ein kurzes behält die volle Größe.
    @MainActor
    func testLongNamesShrinkInsteadOfBreaking() {
        XCTAssertEqual(HeroName.size(for: "Efeu", wanted: 46, width: 335), 46)
        let long = "Vielleicht Drüsenblättrigekugeldistelpflanze"
        let size = HeroName.size(for: long, wanted: 46, width: 335)
        XCTAssertLessThan(size, 46)
        let font = UIFont.systemFont(ofSize: size, weight: .semibold)
        let width = ("Drüsenblättrigekugeldistelpflanze" as NSString).size(withAttributes: [.font: font]).width
        XCTAssertLessThanOrEqual(width, 335)
    }

    /// Drei Felder: gleich breit, und nur ein zu langes Wort bekommt mehr.
    func testToxicFieldsShareTheWidth() {
        XCTAssertEqual(FairRow.widths(ideals: [80, 70, 90], total: 300), [100, 100, 100])
        XCTAssertEqual(FairRow.widths(ideals: [80, 70, 140], total: 300), [80, 80, 140])
        XCTAssertEqual(FairRow.widths(ideals: [150, 150, 150], total: 300), [150, 150, 150])
        XCTAssertEqual(FairRow.widths(ideals: [], total: 300), [])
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

    func testTheOtherExamplesShowTheirState() throws {
        let data = try JSONEncoder().encode(plant("high"))
        func example(_ kind: String) throws -> PlantID {
            try JSONDecoder().decode(PlantID.self, from: XCTUnwrap(AppRecipe.example(kind, from: data)))
        }
        XCTAssertEqual(try example("safe").shown.toxicity.worst, .safe)
        XCTAssertTrue(try example("long").isCertain)
        XCTAssertTrue(try example("longUnsure").asksForMorePhotos)
        XCTAssertFalse(UnsurePlant.showsOneWarning(try example("unsureToxic").shown))
        XCTAssertNotNil(try example("none").rejection)
        XCTAssertNil(AppRecipe.example("quatsch", from: data))
    }
    #endif
}

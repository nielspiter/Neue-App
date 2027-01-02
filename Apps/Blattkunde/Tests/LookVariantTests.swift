import XCTest
import SwiftUI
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

    /// Der andere Kandidat steht schlicht mit seinem deutschen Namen da; der botanische steht erst bei den Doppelgängern.
    func testTheOtherCandidateIsOneShortLine() {
        let named = PlantID(isPlant: true, commonName: "Fensterblatt", botanicalName: "Monstera deliciosa", confidence: "low", needMore: "flower",
                            lookalikes: [Lookalike(commonName: "Baumfreund", botanicalName: "Philodendron", difference: ""),
                                         Lookalike(commonName: "Fensterblatt", botanicalName: "Monstera", difference: "")], toxicity: .unknown)
        XCTAssertEqual(UnsurePlant.others(named), T("result.candidates", "Baumfreund"), "nur der andere, nicht die Vermutung selbst")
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

    /// Die Warnung nennt immer alle drei, wer im Haushalt lebt zuerst; mit und ohne Haustiere.
    func testTheWarningNamesEveryone() {
        for members in [[], ["none"], ["cat"], ["dog", "kids"], ["cat", "dog", "kids"]] {
            let ids: [String] = UnsurePlant.everyone(members: members).map { $0.id }
            XCTAssertEqual(Set(ids), ["cat", "dog", "kids"])
            XCTAssertEqual(ids.count, 3)
        }
        XCTAssertEqual(UnsurePlant.everyone(members: []).map { $0.id }, ["cat", "dog", "kids"])
        XCTAssertEqual(UnsurePlant.everyone(members: ["dog"]).map { $0.id }, ["dog", "cat", "kids"])
        XCTAssertEqual(UnsurePlant.everyone(members: []).map { $0.name }, [T("tox.cat.short"), T("tox.dog.short"), T("tox.kids")])
        // Fernhalten, der Grund dafür, Hilfe holen und ob das Foto zählt: in jeder Sprache da.
        for key in ["unsure.away", "tox.unsure", "tox.band.help", "poison.open", "unsure.free", "unsure.counts", "save.difference",
                    "save.garden.what", "save.herbar.what", "tox.band.maybe", "result.only", "unsure.save", "a11y.open", "a11y.closed"] {
            XCTAssertNotEqual(T(key), key)
            XCTAssertFalse(T(key).isEmpty)
        }
    }

    /// „Sofort Hilfe holen“ steht immer da, direkt über dem Anruf, und nur einmal. Nichts ist zugeklappt.
    @MainActor
    func testGettingHelpIsNeverFoldedAway() {
        XCTAssertEqual(UnsureWarning.alwaysShown, [T("unsure.away"), T("tox.band.help")])
        XCTAssertEqual(UnsureWarning.below, T("tox.unsure"), "der strenge Satz folgt offen darunter")
        XCTAssertFalse(UnsureWarning.below.contains(T("tox.band.help")))
    }

    /// Ein Satz statt dreimal „vielleicht giftig“: In jeder Sprache stehen alle drei in der gebeugten Form darin, jeder genau einmal.
    @MainActor
    func testTheUnsureWarningIsOneSentence() {
        let defaults = UserDefaults.standard
        let before: String? = defaults.string(forKey: PlantLanguage.key)
        defer { defaults.set(before, forKey: PlantLanguage.key) }
        for language in PlantLanguage.options.map({ $0.id }) {
            defaults.set(language, forKey: PlantLanguage.key)
            for members in [[], ["dog"], ["cat", "dog", "kids"]] {
                let text: String = UnsurePlant.warning(members: members)
                XCTAssertFalse(text.contains("%"), language)
                for word in [T("tox.cat"), T("tox.dog"), T("tox.humans")] {
                    XCTAssertEqual(text.components(separatedBy: word).count, 2, language + ": " + text)
                }
            }
        }
        defaults.set("de", forKey: PlantLanguage.key)
        XCTAssertEqual(UnsurePlant.warning(members: []), "Vielleicht giftig für Katze, Hund und Kinder")
        XCTAssertEqual(UnsurePlant.warning(members: ["kids"]), "Vielleicht giftig für Kinder, Katze und Hund")
        XCTAssertEqual(UnsurePlant.homeNote(members: []), "")
        XCTAssertEqual(UnsurePlant.homeNote(members: ["dog"]), "in Ihrem Haushalt: Hund")
        defaults.set("pl", forKey: PlantLanguage.key)
        XCTAssertTrue(UnsurePlant.warning(members: []).hasSuffix("dla kotów, psów i dzieci"))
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

    /// „leicht giftig“ steht auf einer klaren Fläche: Die Schrift hebt sich stark ab, und die Farbe ist weder blass noch das Rot von „giftig“.
    func testSlightlyToxicIsAStrongField() {
        func light(_ color: Color) -> CGFloat {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            UIColor(color).getRed(&r, green: &g, blue: &b, alpha: &a)
            func linear(_ c: CGFloat) -> CGFloat { c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4) }
            return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
        }
        func contrast(_ one: Color, _ two: Color) -> CGFloat {
            let a: CGFloat = light(one), b: CGFloat = light(two)
            return (max(a, b) + 0.05) / (min(a, b) + 0.05)
        }
        XCTAssertGreaterThan(contrast(Herb.mildStrong, Herb.onMildStrong), 7)
        XCTAssertGreaterThan(contrast(Herb.mildStrong, Herb.toxic), 2)
        XCTAssertGreaterThan(contrast(Herb.mildStrong, .white), 1.6)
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

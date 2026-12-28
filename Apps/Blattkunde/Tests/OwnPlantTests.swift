import XCTest
import SwiftData
import PhotoCore
@testable import Blattkunde

/// Einstieg mit einer Frage (FM1) und Pflanzen ohne Bestimmung (FM2).
@MainActor
final class OwnPlantTests: XCTestCase {
    private static var kept: [ModelContainer] = []

    private func memory() throws -> ModelContext {
        let container = try ModelContainer(for: Specimen.self, DoctorCase.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        Self.kept.append(container)
        return container.mainContext
    }

    private func settings() throws -> UserDefaults {
        let suite = "OwnPlantTests"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    // MARK: FM1

    func testOnlyTheHouseholdIsAskedAtTheStart() {
        XCTAssertEqual(AppRecipe.questions.map(\.id), ["household"])
        XCTAssertEqual(AppRecipe.places.map { $0.id }, ["indoor", "balcony", "garden", "walks"])
    }

    /// Ohne Angabe geht nichts über Orte mit; eine Angabe aus dem Profil (oder aus dem früheren Einstieg) wirkt weiter.
    func testPlacesAreOptionalAndStillReachTheIdentification() {
        var answers = OnboardingAnswers()
        XCTAssertTrue(AppRecipe.context(answers: answers).isEmpty)
        answers["places"] = "garden,indoor"
        XCTAssertEqual(AppRecipe.context(answers: answers), ["places": "garden,indoor"])
    }

    // MARK: FM2

    func testOwnPlantStandsInTheGardenWithReminders() async throws {
        let context = try memory(), defaults = try settings(), center = FakeCenter(.sure)
        let plant = Specimen(ownName: "  Farn im Bad ", photo: Data([1, 2]), waterEveryDays: 5)
        XCTAssertTrue(Keep.insert(plant, context: context))
        let saved = try XCTUnwrap(context.fetch(FetchDescriptor<Specimen>()).first)
        XCTAssertTrue(saved.inGarden)
        XCTAssertEqual(saved.displayName, "Farn im Bad")
        XCTAssertEqual(saved.currentPhoto, Data([1, 2]))
        XCTAssertEqual(Watering.daysUntilDue(saved), 5, "Der eigene Abstand gilt das ganze Jahr, ohne Winteraufschlag")
        defaults.set(true, forKey: Household.remindersKey)
        await Watering.scheduleAll(context: context, center: center, defaults: defaults)
        XCTAssertEqual(center.days.count, 3, "Gießtag und zwei Nachfragen, kein Düngen")
        XCTAssertTrue(center.pending.values.contains { $0.body == T("rem.water", "Farn im Bad") })
    }

    func testOwnPlantHasNoInventedCareOrToxicity() {
        let plant = Specimen(ownName: "Farn", photo: nil, waterEveryDays: 0)
        XCTAssertFalse(plant.isIdentified)
        XCTAssertNil(plant.analysis)
        XCTAssertEqual(plant.waterEveryDays, 0, "Ohne Angabe kein Gießplan")
        XCTAssertEqual(plant.fertilizeEveryDays, 0)
        XCTAssertFalse(Watering.needsFeeding(plant))
        XCTAssertEqual(plant.number, 0, "Keine Belegnummer")
        plant.nickname = ""
        XCTAssertEqual(plant.displayName, T("plant.generic"))
    }

    /// Nie eine Entwarnung: Der Filter „giftig oder unbekannt“ zeigt sie, und das Profil sagt nie „nichts als giftig bekannt“.
    func testOwnPlantIsNeverCountedAsHarmless() {
        let plant = Specimen(ownName: "Farn", photo: nil, waterEveryDays: 7)
        for member in ["kids", "dog", "cat"] {
            XCTAssertTrue(Household.needsCaution(plant, members: [member]))
            let check = HouseholdCheck(garden: [plant], members: [member])
            XCTAssertEqual(check.title, TN("profile.unknown", 1, 1))
            XCTAssertEqual(check.plants.count, 1)
            XCTAssertNil(check.detail, "Auch keine Warnung: Die App weiß es nicht")
        }
    }

    func testOwnPlantsDoNotCountAsIdentified() {
        let badges = BadgeStore(badges: AppRecipe.badges, storageKey: "blattkunde-test-\(UUID())")
        badges.reset()
        Achievements.evaluate(specimens: (0..<12).map { Specimen(ownName: "P\($0)", photo: nil, waterEveryDays: 7) }, cases: [], badges: badges)
        XCTAssertFalse(badges.isUnlocked("first_specimen"))
        XCTAssertFalse(badges.isUnlocked("herbar_10"))
        XCTAssertTrue(badges.isUnlocked("garden_5"))
    }
}

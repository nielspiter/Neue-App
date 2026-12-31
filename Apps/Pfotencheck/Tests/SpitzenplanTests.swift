import XCTest
import SwiftData
import PhotoCore
@testable import Pfotencheck

/// Nichts geht still verloren: Rückgängig statt Nachfrage, ehrliches Sichern, alte Gewichte bleiben.
@MainActor
final class SpitzenplanTests: XCTestCase {
    private struct Full: Error {}

    private func makeStore() throws -> ModelContainer {
        try ModelContainer(for: Pet.self, HealthCheck.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func analysis() throws -> PetCheckAnalysis {
        let path = try XCTUnwrap(Bundle.main.path(forResource: "de", ofType: "lproj"))
        let url = try XCTUnwrap(Bundle(path: path)?.url(forResource: "DemoCheck", withExtension: "json"))
        return try JSONDecoder().decode(PetCheckAnalysis.self, from: Data(contentsOf: url))
    }

    private func entry(_ urgency: Urgency = .soon) throws -> HealthCheck {
        HealthCheck(pet: nil, area: .paw, urgency: urgency, analysis: try analysis(), photo: Data([1, 2, 3]))
    }

    private func all(_ context: ModelContext) throws -> [HealthCheck] { try context.fetch(FetchDescriptor<HealthCheck>()) }

    // MARK: Rückgängig

    func testDeletedCheckComesBackComplete() throws {
        let store = try makeStore(), context = store.mainContext
        let check = try entry()
        check.petID = UUID()
        check.petName = "Bello"
        check.note = "Salbe zweimal am Tag"
        check.ownNote = "leckt daran"
        check.sideRaw = "left"
        check.photoSpotJSON = "{}"
        check.flagsRaw = "poison"
        check.sinceRaw = "days"
        check.generalRaw = "quiet"
        check.wantsReminder = true
        check.isResting = true
        check.spotX = 0.2
        check.spotY = 0.4
        context.insert(check)
        try context.save()
        let before = CheckBackup(check)

        XCTAssertTrue(CheckActions.delete(check, context: context))
        XCTAssertEqual(try all(context).count, 0)
        UndoCenter.shared.undo()
        XCTAssertNil(UndoCenter.shared.offer)
        let back = try XCTUnwrap(try all(context).first)
        XCTAssertEqual(CheckBackup(back), before)
    }

    /// Ein neues Feld in `HealthCheck` darf beim Zurückholen nicht vergessen werden.
    func testBackupKnowsEveryField() {
        let stored = Schema([HealthCheck.self]).entities.first { $0.name == "HealthCheck" }
        XCTAssertEqual(stored?.properties.count, 26)
    }

    func testUndoingAFollowUpClosesTheFirstCheckAgain() throws {
        let store = try makeStore(), context = store.mainContext
        let first = try entry(), second = try entry()
        second.followUpOfID = first.id
        first.followUpDone = true
        first.superseded = true
        context.insert(first)
        context.insert(second)
        try context.save()

        CheckActions.delete(second, context: context)
        XCTAssertTrue(first.isOpen, "ohne Kontrollfoto ist der erste Check wieder offen")
        UndoCenter.shared.undo()
        XCTAssertEqual(try all(context).count, 2)
        XCTAssertFalse(first.isOpen)
        XCTAssertTrue(first.superseded)
    }

    func testVetVisitCanBeTakenBack() throws {
        let store = try makeStore(), context = store.mainContext
        let check = try entry(.today)
        context.insert(check)
        try context.save()
        let wasOpen = check.isOpen
        XCTAssertTrue(wasOpen)

        XCTAssertTrue(CheckActions.finish(check, closes: true, context: context))
        XCTAssertFalse(check.isOpen)
        UndoCenter.shared.undo()
        XCTAssertFalse(check.vetVisited)
        XCTAssertFalse(check.followUpDone)
        XCTAssertTrue(check.isOpen)

        CheckActions.finish(check, closes: false, context: context)
        XCTAssertFalse(check.followUpDone, "das Kontrollfoto bleibt offen")
        XCTAssertEqual(UndoCenter.shared.offer?.text, T("undo.vet"))
        UndoCenter.shared.clear()
    }

    func testDeletedCareDateComesBack() throws {
        let store = try makeStore(), context = store.mainContext
        let pet = Pet(name: "Mia", species: .cat, ageGroup: .adult)
        let day = Date(timeIntervalSince1970: 1_790_000_000)
        let vaccination = CareDate(kind: .vaccination, name: "Tollwut", last: day, next: nil, reminds: false)
        let visit = CareDate(kind: .visit, next: day.addingTimeInterval(86_400))
        pet.careDates = [vaccination, visit]
        context.insert(pet)
        try context.save()

        XCTAssertTrue(CheckActions.delete(vaccination, of: pet, context: context))
        XCTAssertEqual(pet.careDates.map(\.id), [visit.id])
        UndoCenter.shared.undo()
        XCTAssertEqual(Set(pet.careDates.map(\.id)), [vaccination.id, visit.id])
        XCTAssertEqual(pet.careDates.first { $0.id == vaccination.id }?.name, "Tollwut")
    }

    /// Wer das Tier löscht, bekommt keinen seiner Checks zurück.
    func testDeletingThePetEndsTheOffer() throws {
        let store = try makeStore(), context = store.mainContext
        let pet = Pet(name: "Mia", species: .cat, ageGroup: .adult)
        let check = try entry()
        check.petID = pet.id
        context.insert(pet)
        context.insert(check)
        try context.save()
        CheckActions.delete(check, context: context)
        XCTAssertNotNil(UndoCenter.shared.offer)
        PetStore.delete(pet, context: context)
        XCTAssertNil(UndoCenter.shared.offer)
    }

    func testFailedUndoKeepsTheOffer() {
        let undo = UndoCenter()
        undo.propose("Check gelöscht") { throw Full() }
        undo.undo()
        XCTAssertTrue(undo.hasFailed)
        XCTAssertNotNil(undo.offer)
    }

    // MARK: Sichern

    func testFailedSavingIsSaidAndTakenBack() throws {
        let store = try makeStore(), context = store.mainContext
        SaveNotice.shared.isShown = false
        context.insert(Pet(name: "Mia", species: .cat, ageGroup: .adult))
        XCTAssertFalse(context.keep(by: { _ in throw Full() }))
        XCTAssertTrue(SaveNotice.shared.isShown)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Pet>()), 0)

        SaveNotice.shared.isShown = false
        XCTAssertFalse(context.keep(tells: false, by: { _ in throw Full() }))
        XCTAssertFalse(SaveNotice.shared.isShown, "das Blatt sagt es selbst")
        XCTAssertTrue(context.keep())
    }

    // MARK: Gewicht

    func testWeeklyWeighingKeepsOldWeights() {
        let pet = Pet(name: "Mia", species: .cat, ageGroup: .adult)
        let start = Date(timeIntervalSince1970: 1_700_000_000)
        var entries: [CheckIn] = []
        for week in 0..<120 {
            let date = start.addingTimeInterval(Double(week) * 7 * 86_400)
            entries = MonthlyCheck.adding(CheckIn(date: date, appetite: "normal", drinking: "normal", energy: "normal", weightKg: 4), to: entries)
        }
        pet.checkIns = entries
        XCTAssertEqual(pet.checkIns.count, 120)
        XCTAssertEqual(pet.checkIns.first?.date, start)
    }

    func testLateEveningAndNextMorningAreTwoEntries() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        let evening = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 29, hour: 23)))
        let morning = evening.addingTimeInterval(9 * 3600)
        let first = CheckIn(date: evening, appetite: "less", drinking: "normal", energy: "normal", weightKg: 4.2)
        let second = CheckIn(date: morning, appetite: "normal", drinking: "normal", energy: "normal", weightKg: 4.1)
        XCTAssertEqual(MonthlyCheck.adding(second, to: [first], calendar: calendar), [first, second])
        let sameDay = CheckIn(date: evening.addingTimeInterval(1800), appetite: "normal", drinking: "normal", energy: "normal", weightKg: 0)
        let corrected = MonthlyCheck.adding(sameDay, to: [first], calendar: calendar)
        XCTAssertEqual(corrected.count, 1)
        XCTAssertEqual(corrected.first?.weightKg, 4.2)
    }

    /// Kleines iPhone: Was über dem festen Knopf nicht mehr ganz passt, beginnt erst darunter.
    @MainActor
    func testNoBlockIsCutAboveTheFixedButton() {
        let cut = WholeBlocks.tops([400, 60, 60, 80], viewport: 500)
        XCTAssertEqual(cut.tops, [0, 400, 500, 560])
        XCTAssertEqual(cut.total, 640)
        XCTAssertEqual(WholeBlocks.tops([300, 200], viewport: 500).tops, [0, 300], "Passt genau")
        XCTAssertEqual(WholeBlocks.tops([300, 900], viewport: 500).tops, [0, 300], "Höher als der Ausschnitt")
        XCTAssertEqual(WholeBlocks.tops([300, 400], viewport: .infinity).tops, [0, 300])
    }
}

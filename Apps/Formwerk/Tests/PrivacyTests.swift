import SwiftData
import UIKit
import XCTest
import PhotoCore
@testable import Formwerk

/// Schutz der Körperfotos: Ablage, Sperre, Löschen, Alter.
@MainActor
final class PrivacyTests: XCTestCase {
    private func memory() throws -> ModelContext {
        let configuration = ModelConfiguration(schema: FormStore.schema, isStoredInMemoryOnly: true)
        return ModelContext(try ModelContainer(for: FormStore.schema, configurations: [configuration]))
    }

    private var picture: UIImage { ExampleBody.picture(size: CGSize(width: 300, height: 400)) }

    func testPhotoFolderIsOutsideOfBackup() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("vault-\(UUID().uuidString)", isDirectory: true)
        defer { PhotoVault.removeAll(in: folder) }
        let data = Data([1, 2, 3])
        let name = try PhotoVault.save(data, in: folder)
        XCTAssertEqual(PhotoVault.load(name, in: folder), data)
        try PhotoVault.prepare(folder, protection: .complete, inBackup: false)
        XCTAssertEqual(try URL(fileURLWithPath: folder.path).resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup, true)
        try PhotoVault.prepare(folder, protection: .complete, inBackup: true)
        XCTAssertEqual(try URL(fileURLWithPath: folder.path).resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup, false)
        PhotoVault.remove([name], in: folder)
        XCTAssertNil(PhotoVault.load(name, in: folder))
    }

    func testVaultNeverLeavesItsFolder() {
        XCTAssertNil(PhotoVault.load("../Verlauf/Formwerk.store"))
        XCTAssertNil(PhotoVault.load(""))
    }

    func testCheckInStoresPhotosAsFilesAndDeletesThem() throws {
        let context = try memory()
        try CheckInStore.add(images: [picture, picture], outline: ExampleBody.template, analysis: nil, in: context)
        let checkIn = try XCTUnwrap(context.fetch(FetchDescriptor<CheckIn>()).first)
        let names = checkIn.allFileNames
        XCTAssertEqual(names.count, 2)
        XCTAssertNil(checkIn.photo, "Fotos gehören nicht in die Datenbank")
        XCTAssertNotNil(checkIn.outline)
        for name in names { XCTAssertNotNil(PhotoVault.load(name)) }

        try FileManager.default.createDirectory(at: PhotoVault.answerCache, withIntermediateDirectories: true)
        let answer = PhotoVault.answerCache.appendingPathComponent("test.json")
        try Data("{}".utf8).write(to: answer)
        let table = FileManager.default.temporaryDirectory.appendingPathComponent("Formwerk.csv")
        try Data("x".utf8).write(to: table)

        CheckInStore.delete(checkIn, in: context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<CheckIn>()), 0)
        for name in names { XCTAssertNil(PhotoVault.load(name)) }
        XCTAssertFalse(FileManager.default.fileExists(atPath: answer.path), "Zwischenspeicher der KI-Antworten")
        XCTAssertFalse(FileManager.default.fileExists(atPath: table.path), "Zwischendatei der Tabelle")
    }

    func testOldAnswersDisappearAfter14Days() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("answers-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { PhotoVault.removeAll(in: folder) }
        let file = folder.appendingPathComponent("a.json")
        try Data("{}".utf8).write(to: file)
        PhotoVault.tidyAnswerCache(now: .now.addingTimeInterval(13 * 86_400), in: folder)
        XCTAssertTrue(FileManager.default.fileExists(atPath: file.path))
        PhotoVault.tidyAnswerCache(now: .now.addingTimeInterval(15 * 86_400), in: folder)
        XCTAssertFalse(FileManager.default.fileExists(atPath: file.path))
    }

    func testDeleteEverythingLeavesNothing() throws {
        let context = try memory()
        try CheckInStore.add(images: [picture], outline: nil, analysis: nil, in: context)
        context.insert(Workout())
        context.insert(BodyMeasure(weightKg: 80))
        try context.save()
        CheckInStore.deleteEverything(in: context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<CheckIn>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Workout>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<BodyMeasure>()), 0)
        XCTAssertFalse(FileManager.default.fileExists(atPath: PhotoVault.folder.path))
    }

    func testStoredPhotoCarriesNoCameraData() throws {
        let context = try memory()
        try CheckInStore.add(images: [picture], outline: nil, analysis: nil, in: context)
        let checkIn = try XCTUnwrap(context.fetch(FetchDescriptor<CheckIn>()).first)
        XCTAssertNil(PhotoDate.taken(try XCTUnwrap(checkIn.photoData)))
        CheckInStore.delete(checkIn, in: context)
    }

    func testLockNeedsProofBothWays() async throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "formwerk.lock.test"))
        defaults.removePersistentDomain(forName: "formwerk.lock.test")
        var allowed = false
        var asked = 0
        let lock = AppLock(defaults: defaults) {
            asked += 1
            return allowed
        }
        let refused = await lock.set(true)
        XCTAssertFalse(refused)
        XCTAssertFalse(lock.isOn)
        allowed = true
        let accepted = await lock.set(true)
        XCTAssertTrue(accepted)
        lock.lockIfNeeded()
        XCTAssertTrue(lock.isLocked)
        // Von selbst fragt die App nur einmal, sonst entstünde nach „Abbrechen“ eine Endlosschleife.
        allowed = false
        asked = 0
        await lock.unlock(automatic: true)
        await lock.unlock(automatic: true)
        XCTAssertEqual(asked, 1)
        XCTAssertTrue(lock.isLocked)
        allowed = true
        await lock.unlock()
        XCTAssertFalse(lock.isLocked)
        XCTAssertTrue(AppLock(defaults: defaults) { true }.isLocked, "Nach einem Neustart ist wieder gesperrt")
        defaults.removePersistentDomain(forName: "formwerk.lock.test")
    }

    /// Der Kern kennt nur das Geburtsjahr. Niemand unter 18 darf durchrutschen, auch nicht am 1. Januar.
    func testNobodyUnder18PassesTheAgeGate() throws {
        let calendar = Calendar.current
        let newYear = try XCTUnwrap(calendar.date(from: DateComponents(year: 2027, month: 1, day: 1)))
        XCTAssertFalse(AgeGate.isOldEnough(birthYear: 2009, minimumAge: BodyPlan.minimumYears, now: newYear))
        XCTAssertTrue(AgeGate.isOldEnough(birthYear: 2008, minimumAge: BodyPlan.minimumYears, now: newYear))
        XCTAssertEqual(AppRecipe.config.minimumAge, BodyPlan.minimumYears)
    }

    /// Zustimmung nennt alles, was wirklich mitgeht.
    func testConsentNamesWhatIsSent() throws {
        let german = LanguageBundles.shared.bundle(for: "de").localizedString(forKey: "kern.consent.what.lead", value: nil, table: nil)
        for word in ["Größe", "Gewicht", "Geschlecht", "Alter", "Ziel", "Trainingserfahrung"] { XCTAssertTrue(german.contains(word), word) }
        let plan = BodyPlan.make(from: OnboardingAnswers(values: ["bodyFeel": "often"]))
        XCTAssertEqual(Set(AppRecipe.analysisContext(plan: plan, previous: nil).keys),
                       ["photos", "sex", "age", "height_cm", "weight_kg", "goal", "experience"])
    }
}

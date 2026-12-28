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

    private var picture: UIImage { ExampleBody.room(size: CGSize(width: 300, height: 400)) }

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
        XCTAssertTrue(german.contains("verdecktem Kopf"))
        // Die Angabe zu Schwangerschaft oder Geburt steht nie in der Anfrage.
        let expecting = BodyPlan.make(from: OnboardingAnswers(values: ["sex": "female", "expecting": "yes", "goal": "muscle"]))
        let context = AppRecipe.analysisContext(plan: expecting, previous: nil)
        XCTAssertFalse("\(context)".lowercased().contains("expect"))
        XCTAssertFalse("\(context)".lowercased().contains("pregnan"))
    }

    // MARK: Kopf verdecken

    func testHeadIsCoveredFromTheLineAlone() throws {
        let line = try XCTUnwrap(ExampleBody.template)
        let area = try XCTUnwrap(FaceCover.areas(faces: [], outline: line).first)
        XCTAssertLessThan(Double(area.minY), line.top)
        XCTAssertEqual(Double(area.maxY), line.top + line.bodyHeight * FaceCover.share, accuracy: 0.001)
        // Jeder Punkt der Linie am Kopf liegt in der Fläche.
        for point in line.points where Double(point.y) < line.top + line.bodyHeight * 0.12 {
            XCTAssertTrue(area.contains(CGPoint(x: point.x / CGFloat(line.aspect), y: point.y)))
        }
    }

    func testFaceIsCoveredWithMargin() throws {
        let face = CGRect(x: 0.4, y: 0.1, width: 0.2, height: 0.1)
        let area = try XCTUnwrap(FaceCover.areas(faces: [face], outline: nil).first)
        XCTAssertTrue(area.contains(face))
        XCTAssertGreaterThan(area.width, face.width * 1.5)
        // Am Bildrand bleibt die Fläche im Bild.
        let edge = try XCTUnwrap(FaceCover.areas(faces: [CGRect(x: 0, y: 0, width: 0.2, height: 0.1)], outline: nil).first)
        XCTAssertGreaterThanOrEqual(edge.minX, 0)
        XCTAssertGreaterThanOrEqual(edge.minY, 0)
    }

    /// Ohne gefundenen Kopf geht nichts hinaus.
    func testNothingIsSentWithoutAHead() async {
        XCTAssertTrue(FaceCover.areas(faces: [], outline: nil).isEmpty)
        let empty = UIGraphicsImageRenderer(size: CGSize(width: 300, height: 400)).image { context in
            UIColor.white.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 300, height: 400))
        }
        let covered = await FaceCover.cover([empty])
        XCTAssertNil(covered)
    }

    // MARK: Plan, Zwischenspeicher, Datenblatt

    func testPlanLivesInTheProtectedFolder() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("plan-\(UUID().uuidString)", isDirectory: true)
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "formwerk.plan.test"))
        defaults.removePersistentDomain(forName: "formwerk.plan.test")
        defer {
            PhotoVault.removeAll(in: folder)
            defaults.removePersistentDomain(forName: "formwerk.plan.test")
        }
        // Frühere Fassungen legten ihn in die Einstellungen: Er zieht einmal um.
        let plan = BodyPlan.make(from: OnboardingAnswers(values: ["weight": "81"]), now: Date(timeIntervalSince1970: 1_800_000_000))
        defaults.set(try JSONEncoder().encode(plan), forKey: "formwerk.plan")
        XCTAssertEqual(PlanStore(folder: folder, defaults: defaults).plan, plan)
        XCTAssertNil(defaults.data(forKey: "formwerk.plan"))
        let file = folder.appendingPathComponent("Plan.json")
        XCTAssertTrue(FileManager.default.fileExists(atPath: file.path))
        let store = PlanStore(folder: folder, defaults: defaults)
        XCTAssertEqual(store.plan, plan)
        store.reset()
        XCTAssertFalse(FileManager.default.fileExists(atPath: file.path))
        XCTAssertNil(PlanStore(folder: folder, defaults: defaults).plan)
    }

    func testAnswerCacheIsOutsideOfBackupFromTheStart() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("answers-\(UUID().uuidString)", isDirectory: true)
        defer { PhotoVault.removeAll(in: folder) }
        PhotoVault.tidyAnswerCache(in: folder)
        XCTAssertEqual(try URL(fileURLWithPath: folder.path).resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup, true)
        PhotoVault.clearCaches()
        XCTAssertEqual(try URL(fileURLWithPath: PhotoVault.answerCache.path).resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup, true)
    }

    func testPrivacyManifestNamesTheDeviceID() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let manifest = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: Any])
        let types = try XCTUnwrap(manifest["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        let device = try XCTUnwrap(types.first { $0["NSPrivacyCollectedDataType"] as? String == "NSPrivacyCollectedDataTypeDeviceID" })
        XCTAssertEqual(device["NSPrivacyCollectedDataTypeTracking"] as? Bool, false)
        XCTAssertEqual(device["NSPrivacyCollectedDataTypeLinked"] as? Bool, false)
    }

    /// Ohne iPhone-Code lässt sich nicht entsperren: Das Sperrbild sagt dann, was zu tun ist.
    func testLockExplainsAMissingPasscode() async throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "formwerk.lock.passcode"))
        defaults.removePersistentDomain(forName: "formwerk.lock.passcode")
        defer { defaults.removePersistentDomain(forName: "formwerk.lock.passcode") }
        defaults.set(true, forKey: AppLock.key)
        var works = false
        let lock = AppLock(defaults: defaults, authenticate: { works }, hasPasscode: { works })
        await lock.unlock()
        XCTAssertTrue(lock.isLocked)
        XCTAssertTrue(lock.needsPasscode)
        works = true
        await lock.unlock()
        XCTAssertFalse(lock.isLocked)
        XCTAssertFalse(lock.needsPasscode)
    }

    /// Der Löschtext nennt, was trotzdem bleibt (F11).
    func testDeleteTextNamesWhatRemains() {
        let german = LanguageBundles.shared.bundle(for: "de").localizedString(forKey: "kern.delete.message", value: nil, table: nil)
        XCTAssertTrue(german.contains("Gratis-Auswertungen"))
        XCTAssertTrue(german.contains("Geräte-Kennung"))
    }

    /// Kleidung nachtragen ändert weder Linie noch Maße.
    func testOutfitCanBeAddedLater() throws {
        let checkIn = CheckIn(outline: ExampleBody.template, analysis: nil)
        checkIn.setOutfit("a")
        XCTAssertEqual(checkIn.outline?.capture?.outfit, "a")
        XCTAssertEqual(checkIn.outline?.points, ExampleBody.template?.points)
        XCTAssertEqual(checkIn.outline?.waist, ExampleBody.template?.waist)
    }
}

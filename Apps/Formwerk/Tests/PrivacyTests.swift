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
        let lock = AppLock(defaults: defaults, check: LockCheck(hasPasscode: { true }, confirm: {
            asked += 1
            return allowed
        }))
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
        XCTAssertTrue(AppLock(defaults: defaults, check: LockCheck(hasPasscode: { true }, confirm: { true })).isLocked, "Nach einem Neustart ist wieder gesperrt")
        defaults.removePersistentDomain(forName: "formwerk.lock.test")
    }

    /// iPhone ohne Code: nichts öffnet sich, nichts wartet, und das System wird gar nicht erst gefragt.
    func testLockWithoutAPasscodeStaysShutAndNeverWaits() async throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "formwerk.lock.none"))
        defaults.removePersistentDomain(forName: "formwerk.lock.none")
        defer { defaults.removePersistentDomain(forName: "formwerk.lock.none") }
        var hasPasscode = false
        var asked = 0
        // Antwortete das System hier, dann mit „ja“: Trotzdem darf ohne Code nichts aufgehen.
        let check = LockCheck(hasPasscode: { hasPasscode }, confirm: {
            asked += 1
            return true
        })
        let off = AppLock(defaults: defaults, check: check)
        let changed = await off.set(true)
        XCTAssertFalse(changed)
        XCTAssertFalse(off.isOn)
        defaults.set(true, forKey: AppLock.key)
        let lock = AppLock(defaults: defaults, check: check)
        await lock.unlock(automatic: true)
        await lock.unlock()
        XCTAssertTrue(lock.isLocked)
        XCTAssertTrue(lock.needsPasscode)
        XCTAssertEqual(asked, 0)
        hasPasscode = true
        await lock.unlock()
        XCTAssertEqual(asked, 1)
        XCTAssertFalse(lock.isLocked)
        XCTAssertFalse(lock.needsPasscode)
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
        // „Ohne dieses Foto auswerten“: Die KI erfährt, welche Fotos wirklich da sind.
        XCTAssertEqual(AppRecipe.analysisContext(plan: plan, previous: nil, sides: [.front, .back])["photos"], "front, back")
        // Die Angabe zu Schwangerschaft oder Geburt steht nie in der Anfrage.
        let expecting = BodyPlan.make(from: OnboardingAnswers(values: ["sex": "female", "expecting": "yes", "goal": "muscle"]))
        let context = AppRecipe.analysisContext(plan: expecting, previous: nil)
        XCTAssertFalse("\(context)".lowercased().contains("expect"))
        XCTAssertFalse("\(context)".lowercased().contains("pregnan"))
    }

    // MARK: Kopf verdecken

    /// Punkte einer ganzen Person von vorn, Kopf bei 10 bis 22 % der Bildhöhe.
    private func marks() -> BodyMarks {
        func mark(_ x: Double, _ y: Double) -> BodyMarks.Mark { BodyMarks.Mark(x: x, y: y, confidence: 0.8) }
        return BodyMarks(marks: [
            .nose: mark(0.5, 0.17), .leftEye: mark(0.515, 0.16), .rightEye: mark(0.485, 0.16), .leftEar: mark(0.54, 0.165), .rightEar: mark(0.46, 0.165),
            .neck: mark(0.5, 0.26), .leftShoulder: mark(0.6, 0.26), .rightShoulder: mark(0.4, 0.26), .leftAnkle: mark(0.54, 0.9), .rightAnkle: mark(0.46, 0.9)
        ])
    }

    /// Die Linie allein genügt nicht mehr: Bei angeschnittenen Fotos läge der Kopf woanders (N1).
    func testLineAloneIsNotEnough() throws {
        let line = try XCTUnwrap(ExampleBody.template)
        XCTAssertEqual(HeadRule.check(faces: [], bodies: [], people: 1, outline: line, aspect: line.aspect), .refused(.unsure))
    }

    func testFaceIsCoveredWithMargin() throws {
        let line = try XCTUnwrap(BodyOutline.trace(ExampleBody.mask()))
        let face = CGRect(x: 0.46, y: 0.13, width: 0.08, height: 0.08)
        guard case .covered(let area) = HeadRule.check(faces: [face], bodies: [marks()], people: 1, outline: line, aspect: 0.75) else {
            return XCTFail("nicht verdeckt")
        }
        // Kante für Kante: `contains` rechnet über die Vereinigung und kann an der letzten Rundungsstelle scheitern.
        XCTAssertLessThanOrEqual(area.minX, face.minX)
        XCTAssertLessThanOrEqual(area.minY, face.minY)
        XCTAssertGreaterThanOrEqual(area.maxX, face.maxX)
        XCTAssertGreaterThanOrEqual(area.maxY, face.maxY)
        XCTAssertGreaterThan(area.width, face.width * 1.5)
        XCTAssertGreaterThanOrEqual(area.minX, 0)
        XCTAssertGreaterThanOrEqual(area.minY, 0)
        // Gesicht am linken Bildrand und knapp unter dem oberen: Es bleibt ganz verdeckt, und die Fläche bleibt im Bild.
        var edgeLine = line
        let left: CGFloat = 0.46, up = CGFloat(line.top) - 0.01
        edgeLine.points = line.points.map { CGPoint(x: $0.x - left * 0.75, y: $0.y - up) }
        edgeLine.top -= Double(up)
        edgeLine.bottom -= Double(up)
        let moved = BodyMarks(marks: marks().marks.mapValues { BodyMarks.Mark(x: $0.x - Double(left), y: $0.y - Double(up), confidence: $0.confidence) })
        let edgeFace = CGRect(x: 0, y: face.minY - up, width: face.width, height: face.height)
        guard case .covered(let edge) = HeadRule.check(faces: [edgeFace], bodies: [moved], people: 1, outline: edgeLine, aspect: 0.75) else {
            return XCTFail("am Rand nicht verdeckt")
        }
        XCTAssertLessThanOrEqual(edge.minX, edgeFace.minX)
        XCTAssertLessThanOrEqual(edge.minY, edgeFace.minY)
        XCTAssertGreaterThanOrEqual(edge.maxX, edgeFace.maxX)
        XCTAssertGreaterThanOrEqual(edge.maxY, edgeFace.maxY)
        XCTAssertGreaterThanOrEqual(edge.minX, 0)
        XCTAssertGreaterThanOrEqual(edge.minY, 0)
        XCTAssertGreaterThan(edge.width, edgeFace.width * 1.2)
    }

    /// Ohne gefundenen Kopf geht nichts hinaus.
    func testNothingIsSentWithoutAHead() async {
        let empty = UIGraphicsImageRenderer(size: CGSize(width: 300, height: 400)).image { context in
            UIColor.white.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 300, height: 400))
        }
        for side in PhotoSide.allCases {
            let outcome = await FaceCover.cover([(side: side, image: empty)])
            guard case .refused(let found, let problem) = outcome else { return XCTFail("gesendet") }
            XCTAssertEqual(found, side)
            XCTAssertEqual(problem, .unsure)
        }
    }

    /// Hochkant aufgenommen, quer gespeichert (so liegen Fotos vom iPhone in der Mediathek): Die Fläche sitzt trotzdem oben.
    func testCoverSitsRightOnATurnedPhoto() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let wide = UIGraphicsImageRenderer(size: CGSize(width: 400, height: 300), format: format).image { context in
            UIColor.white.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 400, height: 300))
        }
        let turned = UIImage(cgImage: try XCTUnwrap(wide.cgImage), scale: 1, orientation: .right)
        XCTAssertEqual(turned.size, CGSize(width: 300, height: 400))
        let covered = Redaction.apply([CGRect(x: 0.4, y: 0.05, width: 0.2, height: 0.2)], to: turned)
        let picture = try XCTUnwrap(covered.cgImage)
        XCTAssertEqual(covered.imageOrientation, .up)
        XCTAssertLessThan(picture.width, picture.height)
        XCTAssertLessThan(try brightness(picture, x: 0.5, y: 0.15), 0.1)
        for (x, y) in [(0.15, 0.15), (0.5, 0.4), (0.5, 0.9), (0.85, 0.5)] { XCTAssertGreaterThan(try brightness(picture, x: x, y: y), 0.9) }
    }

    /// Helligkeit eines Bildpunkts, Ursprung oben links.
    private func brightness(_ picture: CGImage, x: Double, y: Double) throws -> Double {
        let spot = CGRect(x: Int(x * Double(picture.width)), y: Int(y * Double(picture.height)), width: 1, height: 1)
        let point = try XCTUnwrap(picture.cropping(to: spot))
        var value: UInt8 = 0
        let context = try XCTUnwrap(CGContext(data: &value, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 1,
                                              space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue))
        context.draw(point, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        return Double(value) / 255
    }

    // MARK: Sicherung (N3)

    /// Neues iPhone: Die Einstellungen sind da, der geschützte Ordner ist leer.
    func testPlanAndProtectionSurviveANewPhone() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("neu-\(UUID().uuidString)", isDirectory: true)
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "formwerk.restore.test"))
        defaults.removePersistentDomain(forName: "formwerk.restore.test")
        defer {
            PhotoVault.removeAll(in: folder)
            defaults.removePersistentDomain(forName: "formwerk.restore.test")
        }
        var answers = OnboardingAnswers(values: ["goal": "muscle", "sex": "female", "expecting": "no", "birthYear": "1990", "height": "168",
                                                 "weight": "70", "bodyFeel": "good", "numbers": "show"])
        func store(isSetUp: Bool = true) -> PlanStore {
            PlanStore(folder: folder, defaults: defaults, isSetUp: isSetUp, loadAnswers: { answers }, saveAnswers: { answers = $0 })
        }
        XCTAssertNil(store(isSetUp: false).plan, "Vor dem Fragebogen gibt es keinen Plan")
        // Im Profil geändert: Das steht danach auch in den Antworten.
        let first = store()
        XCTAssertFalse(first.needsQuestions)
        first.plan?.isExpecting = true
        first.plan?.hideBodyFat = true
        XCTAssertEqual(answers["expecting"], "yes")
        PhotoVault.removeAll(in: folder)
        let restored = store()
        XCTAssertEqual(restored.plan?.isExpecting, true)
        XCTAssertEqual(restored.plan?.hideBodyFat, true)
        XCTAssertFalse(restored.needsQuestions)
        // Eine Antwort fehlt: neu fragen, bis dahin strengster Schutz.
        PhotoVault.removeAll(in: folder)
        answers["expecting"] = nil
        let incomplete = store()
        XCTAssertNil(incomplete.plan)
        XCTAssertTrue(incomplete.needsQuestions)
        XCTAssertEqual(Care.needed(plan: incomplete.plan, analysis: nil)?.pauses, true)
    }

    /// Ein Foto da, ein älteres eingelesen und „wie am …“ gewählt: Der Vergleich geht (N4).
    func testImportedPhotoCanMatchTheFirstOne() throws {
        let context = try memory()
        var line = try XCTUnwrap(BodyOutline.trace(ExampleBody.mask()))
        line.capture = CaptureInfo(pitch: 0)
        try CheckInStore.add(images: [picture], outline: line, analysis: nil, in: context)
        let mine = try context.fetch(FetchDescriptor<CheckIn>(sortBy: [SortDescriptor(\.date)]))
        let option = try XCTUnwrap(OutfitOption.options(from: mine.map(\.bodyPhoto)).first)
        line.capture = CaptureInfo(outfit: CheckInStore.outfit(for: option, in: mine, context: context))
        try CheckInStore.add(images: [picture], date: .now.addingTimeInterval(-90 * 86_400), outline: line, analysis: nil, in: context)
        let both = try context.fetch(FetchDescriptor<CheckIn>(sortBy: [SortDescriptor(\.date)]))
        XCTAssertEqual(PhotoSeries(both).comparison(from: 0, to: 1).issues, [])
        // Falsch geantwortet: nachträglich zu ändern, in beide Richtungen.
        both[0].setOutfit(OutfitOption.newID())
        XCTAssertEqual(PhotoSeries(both).comparison(from: 0, to: 1).issues, [.clothes])
        both[0].setOutfit(try XCTUnwrap(both[1].outline?.capture?.outfit))
        XCTAssertTrue(PhotoSeries(both).comparison(from: 0, to: 1).isComparable)
        for checkIn in both { CheckInStore.delete(checkIn, in: context) }
    }

    // MARK: Nachträglich auswerten

    private let adult = BodyPlan.make(from: OnboardingAnswers(values: ["sex": "male", "birthYear": "1990", "height": "180", "weight": "80",
                                                                       "bodyFeel": "good", "numbers": "show"]))

    /// Ohne KI gespeichert, später ausgewertet: derselbe Eintrag, Tag, Fotos, Linie und Gewicht bleiben.
    func testStoredCheckInIsAssessedInPlace() throws {
        let context = try memory()
        let day = Date.now.addingTimeInterval(-40 * 86_400)
        try CheckInStore.add(images: [picture, picture], date: day, outline: ExampleBody.template, analysis: nil, weightKg: 82, in: context)
        let checkIn = try XCTUnwrap(context.fetch(FetchDescriptor<CheckIn>()).first)
        let files = checkIn.allFileNames, line = checkIn.outline?.points
        XCTAssertTrue(LateAnalysis.isOffered(for: checkIn, plan: adult))
        XCTAssertEqual(LateAnalysis.photos(of: checkIn).map(\.side), [.front, .side])

        let analysis = try JSONDecoder().decode(PhysiqueAnalysis.self, from: XCTUnwrap(AppRecipe.demoResult))
        try CheckInStore.assess(checkIn, analysis: analysis, in: context)
        let all = try context.fetch(FetchDescriptor<CheckIn>())
        XCTAssertEqual(all.count, 1, "Kein zweiter Eintrag")
        XCTAssertEqual(all.first?.analysis, analysis)
        XCTAssertEqual(all.first?.assessedBodyFat, analysis.bodyFat)
        XCTAssertEqual(checkIn.date, day)
        XCTAssertEqual(checkIn.allFileNames, files)
        XCTAssertEqual(checkIn.outline?.points, line)
        XCTAssertEqual(checkIn.weightKg, 82)
        XCTAssertFalse(LateAnalysis.isOffered(for: checkIn, plan: adult), "Schon ausgewertet")
        CheckInStore.delete(checkIn, in: context)
    }

    /// Wen die Kamera nicht auswertet, den wertet auch dieser Weg nicht aus.
    func testLateAnalysisKeepsEveryProtection() {
        let checkIn = CheckIn(analysis: nil)
        XCTAssertFalse(LateAnalysis.isOffered(for: checkIn, plan: nil))
        var expecting = adult
        expecting.isExpecting = true
        XCTAssertFalse(LateAnalysis.isOffered(for: checkIn, plan: expecting))
        // Damals sehr leicht: Das Gewicht vom Tag des Fotos zählt.
        XCTAssertFalse(LateAnalysis.isOffered(for: CheckIn(analysis: nil, weightKg: 52), plan: adult))
        var young = adult
        young.birthYear = Calendar.current.component(.year, from: .now) - 20
        XCTAssertFalse(LateAnalysis.isOffered(for: CheckIn(date: .now.addingTimeInterval(-5 * 366 * 86_400), analysis: nil), plan: young))
    }

    /// Zu einem alten Foto geht weder das heutige Alter noch das heutige Gewicht mit.
    func testOldPhotoIsNotSentWithTodaysWeight() {
        let old = CheckIn(date: .now.addingTimeInterval(-3 * 366 * 86_400), analysis: nil)
        XCTAssertFalse(LateAnalysis.knowsWeight(for: old))
        XCTAssertTrue(LateAnalysis.knowsWeight(for: CheckIn(analysis: nil)))
        XCTAssertTrue(LateAnalysis.knowsWeight(for: CheckIn(date: old.date, analysis: nil, weightKg: 70)))
        let context = AppRecipe.analysisContext(plan: adult, previous: nil, now: old.date, knowsWeight: false)
        XCTAssertNil(context["weight_kg"])
        XCTAssertEqual(context["age"], String(Calendar.current.component(.year, from: old.date) - 1990))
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
        let lock = AppLock(defaults: defaults, check: LockCheck(hasPasscode: { works }, confirm: { works }))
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

import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// G-30 (Fassung 2; in Fassung 1 G-28): verschlüsselte Sicherung, auf einem zweiten iPhone wieder einlesbar,
/// eine kaputte Sicherung beschädigt nichts, getrennt vom lesbaren Export.
final class BackupTests: XCTestCase {
    private var containers: [ModelContainer] = []
    private var suites: [String] = []
    private var folders: [URL] = []

    override func tearDown() {
        suites.forEach { UserDefaults.standard.removePersistentDomain(forName: $0) }
        folders.forEach { try? FileManager.default.removeItem(at: $0) }
        containers = []
        super.tearDown()
    }

    @MainActor
    private func context(_ name: String) throws -> ModelContext {
        let schema = Schema(GainPlateStore.modelTypes)
        let made = try ModelContainer(for: schema, configurations: [ModelConfiguration(name, isStoredInMemoryOnly: true)])
        containers.append(made)
        return made.mainContext
    }

    private func defaults() -> UserDefaults {
        let suite = "backup-test-\(UUID().uuidString)"
        suites.append(suite)
        return UserDefaults(suiteName: suite)!
    }

    private func photos() -> ProgressPhotoFiles {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("backup-photos-\(UUID().uuidString)")
        folders.append(url)
        return ProgressPhotoFiles(folder: url)
    }

    // MARK: Verschlüsselung

    func testRoundTripEncryptDecrypt() throws {
        let plain = Data("Tagebuch mit Umlauten: Hähnchen, Brötchen".utf8)
        let file = try BackupCrypto.seal(plain, password: "richtig-geheim", rounds: 1_000)
        XCTAssertEqual(Data(file.prefix(8)), BackupCrypto.magic, "Dateikopf mit Kennung")
        XCTAssertEqual(file[8], BackupCrypto.version, "Fassung im Kopf")
        XCTAssertNil(String(data: file, encoding: .utf8).flatMap { $0.contains("Hähnchen") ? $0 : nil },
                     "Inhalt nicht im Klartext")
        XCTAssertEqual(try BackupCrypto.open(file, password: "richtig-geheim"), plain)
        // Zwei Sicherungen desselben Inhalts unterscheiden sich (zufälliges Salz und Nonce).
        XCTAssertNotEqual(try BackupCrypto.seal(plain, password: "richtig-geheim", rounds: 1_000), file)
    }

    /// Liegt ein Foto da, lässt sich aber nicht lesen, gibt es keine Sicherung mit Lücken; ein schon fehlendes hält sie nicht auf.
    @MainActor
    func testUnreadablePhotoStopsTheBackup() throws {
        let source = try context("unreadable")
        let files = photos()
        source.insert(ProgressPhoto(date: .now, fileName: "da.jpg"))
        try source.save()
        _ = try BackupArchive.make(context: source, password: "neues-iphone-2026", rounds: 1_000, photos: files, defaults: defaults())
        // Ein Ordner unter dem Namen des Fotos: vorhanden, aber nicht als Datei lesbar.
        try FileManager.default.createDirectory(at: files.folder.appendingPathComponent("da.jpg"), withIntermediateDirectories: true)
        XCTAssertThrowsError(try BackupArchive.make(context: source, password: "neues-iphone-2026", rounds: 1_000,
                                                    photos: files, defaults: defaults())) { error in
            XCTAssertEqual(error as? BackupError, .notReadable)
        }
    }

    func testDefaultRoundsAreStrongAndStillOpen() throws {
        XCTAssertGreaterThanOrEqual(BackupCrypto.defaultRounds, 300_000)
        let file = try BackupCrypto.seal(Data("x".utf8), password: "langes-passwort")
        XCTAssertEqual(try BackupCrypto.open(file, password: "langes-passwort"), Data("x".utf8))
    }

    func testWrongPasswordAndDamagedFilesFailCleanly() throws {
        let file = try BackupCrypto.seal(Data("Gewicht 70 kg".utf8), password: "richtig-geheim", rounds: 1_000)
        XCTAssertThrowsError(try BackupCrypto.open(file, password: "falsch-geheim")) { error in
            XCTAssertEqual(error as? BackupError, .wrongPassword)
        }
        // Ein verändertes Byte im Inhalt oder im Kopf fällt auf.
        var tampered = file
        tampered[tampered.count - 1] ^= 0xFF
        XCTAssertThrowsError(try BackupCrypto.open(tampered, password: "richtig-geheim")) { error in
            XCTAssertEqual(error as? BackupError, .wrongPassword)
        }
        var header = file
        header[20] ^= 0x01
        XCTAssertThrowsError(try BackupCrypto.open(header, password: "richtig-geheim"))
        // Fremde Datei, abgeschnittene Datei, neuere Fassung, zu kurzes Passwort.
        XCTAssertThrowsError(try BackupCrypto.open(Data("Hallo".utf8), password: "richtig-geheim")) { error in
            XCTAssertEqual(error as? BackupError, .notABackup)
        }
        XCTAssertThrowsError(try BackupCrypto.open(file.prefix(40), password: "richtig-geheim")) { error in
            XCTAssertEqual(error as? BackupError, .notABackup)
        }
        var newer = file
        newer[8] = BackupCrypto.version + 1
        XCTAssertThrowsError(try BackupCrypto.open(newer, password: "richtig-geheim")) { error in
            XCTAssertEqual(error as? BackupError, .newerVersion)
        }
        XCTAssertThrowsError(try BackupCrypto.seal(Data(), password: "kurz")) { error in
            XCTAssertEqual(error as? BackupError, .weakPassword)
        }
        for error in [BackupError.notABackup, .newerVersion, .wrongPassword, .damaged, .weakPassword, .notSaved] {
            XCTAssertFalse(error.message.hasPrefix("bk9."), "Text fehlt für \(error)")
        }
    }

    /// Speicher voll beim Einlesen: Fotos und Einträge auf diesem iPhone bleiben, wie sie sind.
    @MainActor
    func testRestoreThatCannotWritePhotosChangesNothing() throws {
        let target = try context("target-full")
        target.insert(Meal(name: "Alter Eintrag", kcal: 100, protein: 1))
        try target.save()
        let targetPhotos = photos()
        // Wo der Foto-Ordner hingehört, liegt eine Datei: Jedes Schreiben scheitert.
        try Data([1]).write(to: targetPhotos.folder)
        var record = ProgressPhotoRecord()
        record.fileName = "neu.jpg"
        record.fileData = Data([2])
        var payload = BackupPayload()
        payload.progressPhotos = [record]
        XCTAssertThrowsError(try BackupArchive.restore(payload, into: target, photos: targetPhotos, defaults: defaults())) { error in
            XCTAssertEqual(error as? BackupError, .notSaved)
        }
        XCTAssertEqual(try target.fetch(FetchDescriptor<Meal>()).map(\.name), ["Alter Eintrag"])
    }

    /// Nach dem Einlesen liegen genau die Fotos der Sicherung da.
    @MainActor
    func testRestoreReplacesPhotos() throws {
        let target = try context("target-photos")
        let targetPhotos = photos()
        XCTAssertTrue(targetPhotos.write(Data([1]), named: "alt.jpg"))
        var record = ProgressPhotoRecord()
        record.fileName = "neu.jpg"
        record.fileData = Data([2])
        var payload = BackupPayload()
        payload.progressPhotos = [record]
        try BackupArchive.restore(payload, into: target, photos: targetPhotos, defaults: defaults())
        XCTAssertEqual(targetPhotos.names(), ["neu.jpg"])
    }

    // MARK: Vollständigkeit

    /// Jede Art im Speicher der App hat ein Abbild in der Sicherung, mit jedem gespeicherten Feld. Kommt eine Art
    /// oder ein Feld dazu, schlägt dieser Test fehl, bis die Sicherung es mitnimmt.
    @MainActor
    func testAllModelKindsAndFieldsAreCovered() {
        let schema = Schema(GainPlateStore.modelTypes)
        let fields = BackupArchive.recordFields
        XCTAssertEqual(Set(schema.entities.map(\.name)), Set(fields.keys))
        for entity in schema.entities {
            let stored = Set(entity.properties.map(\.name))
            let missing = stored.subtracting(fields[entity.name] ?? [])
            XCTAssertTrue(missing.isEmpty, "\(entity.name): Sicherung fehlt \(missing.sorted())")
        }
        XCTAssertEqual(Set(BackupPayload().counts.keys), Set(fields.keys))
    }

    // MARK: Erstellen und auf einem „zweiten iPhone“ einlesen

    @MainActor
    func testBackupRestoresEverythingOnASecondDevice() throws {
        let source = try context("source")
        let sourceDefaults = defaults()
        let sourcePhotos = photos()
        let day = Date(timeIntervalSince1970: 1_800_000_000)

        let item = MealItem(name: "Reis", grams: 180, kcal: 230, protein: 5, carbs: 50, fat: 1,
                            household: "1 Tasse gekocht", micros: ["fiber": 1.2])
        let meal = Meal(date: day, name: "Hähnchen mit Reis", kcal: 720, protein: 52, carbs: 80, fat: 18,
                        confidence: "medium", items: [item], origin: .photo, kcalLow: 560, kcalHigh: 940,
                        proteinLow: 40, proteinHigh: 64)
        meal.microsData = try JSONEncoder().encode(["fiber": 3.5])
        meal.isFastingDay = false
        source.insert(meal)
        source.insert(WeightEntry(date: day, kg: 66.4))
        source.insert(BodyMeasure(date: day, arm: 33, chest: 98, waist: 80, thigh: 55))
        guard let photoName = sourcePhotos.save(Data([0xFF, 0xD8, 0x01, 0x02])) else { return XCTFail("Foto") }
        source.insert(ProgressPhoto(date: day, fileName: photoName))
        source.insert(OwnDish(name: "Porridge", portions: 2, items: [item], created: day))
        source.insert(FavoriteMeal(from: meal, created: day))
        source.insert(BodyFatEntry(date: day, percent: 14.5, method: .caliper))
        source.insert(CycleDay(day: day))
        source.insert(OwnFood(name: "Skyr", brand: "Hof", per100: Nutrients(kcal: 63, protein: 11, carbs: 4, fat: 0.2),
                              servingGrams: 150, servingName: "1 Becher"))
        source.insert(PlannedMeal(values: MealValues(meal), date: day.addingTimeInterval(86_400)))
        // Von einer Tagessumme ersetzter Eintrag (F7): wird mitgesichert, damit „zurückholen“ auch nach Umzug geht.
        source.insert(ReplacedMeal(meal: Meal(date: day, name: "Ersetzt", kcal: 300, protein: 10), summaryID: nil))
        // Eigene Berichtigung eines Strichcodes (2.12.2026): nur lokal, kommt mit der Sicherung mit.
        source.insert(ProductCorrection(barcode: "4000000000001", per100: Nutrients(kcal: 70, protein: 12, carbs: 4, fat: 0.5),
                                        changedAt: day))
        // Paket P4: Bewegung, auch aus Apple Health übernommen.
        source.insert(ExerciseEntry(date: day, kind: .running, minutes: 40, intensity: .vigorous, kcal: 520,
                                    source: ExerciseEntry.healthSource, healthID: "W-1"))
        try source.save()
        sourceDefaults.set(Data("{\"plan\":1}".utf8), forKey: "gain.plan")
        sourceDefaults.set("kJ", forKey: "gain.units.energy")
        sourceDefaults.set("stage-main", forKey: "core.stage")
        sourceDefaults.set(Data([1, 2]), forKey: "gain.watch.queue")
        sourceDefaults.set(true, forKey: "core.aiConsent.service")
        // GP-0344: Sollbereich und Neu-Berechnung kommen mit.
        sourceDefaults.set(Data("[]".utf8), forKey: "gp.rangeHistory")
        sourceDefaults.set(68.2, forKey: "gp.recalcReferenceKg")
        sourceDefaults.set(1_800_000_000.0, forKey: "gp.recalcReferenceDate")
        sourceDefaults.set(true, forKey: "gp.rangeTargetSynced")

        let file = try BackupArchive.make(context: source, password: "neues-iphone-2026", rounds: 1_000,
                                          photos: sourcePhotos, defaults: sourceDefaults)

        // Zweites Gerät mit eigenem, älterem Bestand: wird nach Rückfrage ersetzt.
        let target = try context("target")
        let targetDefaults = defaults()
        let targetPhotos = photos()
        target.insert(Meal(name: "Alter Eintrag", kcal: 100, protein: 1))
        targetDefaults.set("alt", forKey: "gain.dayNotes")
        // GP-0344: veraltete eigene Grenze des Zielgeräts wird beim Einlesen entfernt, die Vorschau bleibt unberührt.
        targetDefaults.set(120.0, forKey: "gp.range.gain.lower")
        targetDefaults.set(true, forKey: "gp.preview.home")
        try target.save()

        XCTAssertThrowsError(try BackupArchive.read(file, password: "falsches-passwort"))
        XCTAssertEqual(try target.fetchCount(FetchDescriptor<Meal>()), 1, "Falsches Passwort ändert nichts")

        let payload = try BackupArchive.read(file, password: "neues-iphone-2026")
        XCTAssertEqual(payload.format, BackupPayload.currentFormat)
        for (kind, count) in payload.counts { XCTAssertEqual(count, 1, kind) }
        try BackupArchive.restore(payload, into: target, photos: targetPhotos, defaults: targetDefaults)

        XCTAssertEqual(try target.fetchCount(FetchDescriptor<Meal>()), 1)
        XCTAssertEqual(try target.fetchCount(FetchDescriptor<WeightEntry>()), 1)
        XCTAssertEqual(try target.fetchCount(FetchDescriptor<BodyMeasure>()), 1)
        XCTAssertEqual(try target.fetchCount(FetchDescriptor<ProgressPhoto>()), 1)
        XCTAssertEqual(try target.fetchCount(FetchDescriptor<OwnDish>()), 1)
        XCTAssertEqual(try target.fetchCount(FetchDescriptor<FavoriteMeal>()), 1)
        XCTAssertEqual(try target.fetchCount(FetchDescriptor<BodyFatEntry>()), 1)
        XCTAssertEqual(try target.fetchCount(FetchDescriptor<CycleDay>()), 1)
        XCTAssertEqual(try target.fetchCount(FetchDescriptor<OwnFood>()), 1)
        XCTAssertEqual(try target.fetchCount(FetchDescriptor<PlannedMeal>()), 1)
        XCTAssertEqual(try target.fetchCount(FetchDescriptor<ReplacedMeal>()), 1)
        XCTAssertEqual(try target.fetchCount(FetchDescriptor<ProductCorrection>()), 1)
        XCTAssertEqual(try target.fetch(FetchDescriptor<ProductCorrection>()).first?.kcal100, 70)
        XCTAssertEqual(try target.fetch(FetchDescriptor<ProductCorrection>()).first?.changedAt, day)
        XCTAssertEqual(try target.fetchCount(FetchDescriptor<ExerciseEntry>()), 1)
        XCTAssertEqual(try target.fetch(FetchDescriptor<ExerciseEntry>()).first?.healthID, "W-1")

        // Derselbe Eintrag mit Menge, Einheit, Quelle, Spanne und allen bekannten Nährwerten.
        let restored = try XCTUnwrap(target.fetch(FetchDescriptor<Meal>()).first)
        XCTAssertEqual(restored.id, meal.id)
        XCTAssertEqual(restored.name, "Hähnchen mit Reis")
        XCTAssertEqual(restored.date, day)
        XCTAssertEqual(restored.origin, .photo)
        XCTAssertEqual(restored.kcalSpan.low, 560)
        XCTAssertEqual(restored.kcalSpan.high, 940)
        XCTAssertEqual(restored.items.first?.household, "1 Tasse gekocht")
        XCTAssertEqual(restored.items.first?.grams, 180)
        XCTAssertEqual(restored.items.first?.micros?["fiber"], 1.2)
        XCTAssertEqual(restored.microsData, meal.microsData)
        XCTAssertEqual(try target.fetch(FetchDescriptor<BodyMeasure>()).first?.chest, 98)
        XCTAssertEqual(try target.fetch(FetchDescriptor<OwnFood>()).first?.servingName, "1 Becher")
        XCTAssertEqual(try target.fetch(FetchDescriptor<BodyFatEntry>()).first?.method, BodyFatMethod.caliper.rawValue)

        // Fortschrittsfoto samt Bilddatei.
        let photo = try XCTUnwrap(target.fetch(FetchDescriptor<ProgressPhoto>()).first)
        XCTAssertEqual(targetPhotos.load(photo.fileName), Data([0xFF, 0xD8, 0x01, 0x02]))

        // Einstellungen: mitgenommen, Alter Bestand ersetzt; Uhr-Warteschlange und KI-Zustimmung bleiben beim alten Gerät.
        XCTAssertEqual(targetDefaults.data(forKey: "gain.plan"), Data("{\"plan\":1}".utf8))
        XCTAssertEqual(targetDefaults.string(forKey: "gain.units.energy"), "kJ")
        XCTAssertEqual(targetDefaults.string(forKey: "core.stage"), "stage-main")
        XCTAssertNil(targetDefaults.string(forKey: "gain.dayNotes"))
        XCTAssertNil(targetDefaults.data(forKey: "gain.watch.queue"))
        XCTAssertNil(targetDefaults.object(forKey: "core.aiConsent.service"))
        XCTAssertEqual(targetDefaults.data(forKey: "gp.rangeHistory"), Data("[]".utf8))
        XCTAssertEqual(targetDefaults.double(forKey: "gp.recalcReferenceKg"), 68.2)
        XCTAssertEqual(targetDefaults.double(forKey: "gp.recalcReferenceDate"), 1_800_000_000)
        XCTAssertTrue(targetDefaults.bool(forKey: "gp.rangeTargetSynced"))
        XCTAssertNil(targetDefaults.object(forKey: "gp.range.gain.lower"), "alte Grenze des Zielgeräts entfernt")
        XCTAssertTrue(targetDefaults.bool(forKey: "gp.preview.home"), "Vorschau-Schalter gehören zum Gerät")
    }

    // MARK: Fassungen

    /// Eine Sicherung ohne Fassungsnummer (Vorabstand) wird hochgesetzt, fehlende Werte bekommen die Vorgabe des
    /// Modells und werden nicht erfunden.
    @MainActor
    func testOlderFormatIsMigrated() throws {
        let json = Data(#"{"meals":[{"name":"Alt","kcal":500}],"weights":[{"kg":70}]}"#.utf8)
        let file = try BackupCrypto.seal(json, password: "altes-passwort", rounds: 1_000)
        let payload = try BackupArchive.read(file, password: "altes-passwort")
        XCTAssertEqual(payload.format, BackupPayload.currentFormat)
        let meal = try XCTUnwrap(payload.meals.first).model()
        XCTAssertEqual(meal.name, "Alt")
        XCTAssertEqual(meal.kcal, 500)
        XCTAssertEqual(meal.protein, 0)
        XCTAssertEqual(meal.source, "")
        XCTAssertNil(meal.microsData)
        XCTAssertEqual(payload.weights.first?.model().kg, 70)

        let newer = Data(#"{"format":99}"#.utf8)
        let newerFile = try BackupCrypto.seal(newer, password: "altes-passwort", rounds: 1_000)
        XCTAssertThrowsError(try BackupArchive.read(newerFile, password: "altes-passwort")) { error in
            XCTAssertEqual(error as? BackupError, .newerVersion)
        }
        let garbage = try BackupCrypto.seal(Data("kein json".utf8), password: "altes-passwort", rounds: 1_000)
        XCTAssertThrowsError(try BackupArchive.read(garbage, password: "altes-passwort")) { error in
            XCTAssertEqual(error as? BackupError, .damaged)
        }
    }

    @MainActor
    func testSettingsFilterAndFileName() {
        XCTAssertTrue(BackupSettings.includes("gain.plan"))
        XCTAssertTrue(BackupSettings.includes("gain.goal.history"))
        XCTAssertTrue(BackupSettings.includes("core.onboarding.answers"))
        XCTAssertFalse(BackupSettings.includes("gain.watch.queue"))
        XCTAssertFalse(BackupSettings.includes("core.aiConsent.service"))
        XCTAssertFalse(BackupSettings.includes("pack-credits"))
        XCTAssertFalse(BackupSettings.includes("AppleLanguages"))
        // GP-0350: gemerkte Schutztage (neuer und alter Schlüssel) nie in der Sicherung.
        XCTAssertFalse(BackupSettings.includes(Z2OneCount.protectionDaysKey))
        XCTAssertFalse(BackupSettings.includes("gain.z2.protectionDays"))
        XCTAssertTrue(BackupArchive.fileName().hasSuffix(".gainplate-backup"))
        // GP-0344 (Liste „gespeicherte Werte“ 10.12.2026): persönliche Werte außerhalb von „gain.“ kommen mit …
        for key in ["gp.rangeHistory", "gp.recalcReferenceKg", "gp.recalcReferenceDate", "gp.rangeBrakeTarget",
                    "gp.rangeTargetSynced", "gp.range.gain.lower", "gp.range.lose.upper", "gp175.streak.hidden",
                    "z2.appearance", "z2.liveActivity", "ns.kcalShowsEaten", "gp131.entry.unit", "gp131.portion.mode"] {
            XCTAssertTrue(BackupSettings.includes(key), key)
        }
        // … Vorschau-/Test-Schalter, einmalige Meldungen und Gerät/StoreKit nicht.
        for key in ["gp.preview.home", "gp.preview.weekStyle", "gp.look", "gp.targetRangeOn", "gp.rangeTargetSyncNote",
                    NewSurface.defaultsKey, SurfaceStyle.stage2DefaultsKey, "gain.premium.inTrial",
                    "gain.premium.estimateCount", "gain.premium.estimateDay"] {
            XCTAssertFalse(BackupSettings.includes(key), key)
        }
    }

    /// GP-0350c (R5): Die Schutz-Bremse (`gp.rangeBrakeTarget`) und das Tagesziel je Tag mit der Bremse je Tag
    /// (`gp.z2.dayTargets`) kommen mit der Sicherung: die Bremse folgt aus Ziel und Untergrenze, ohne sie würde ein
    /// eingelesener Tag mit angehobenem Ziel fälschlich „über“ gewertet. Die Schutztage mit Datum (neuer und alter
    /// Schlüssel) bleiben auf dem iPhone, auch beim Einlesen.
    func testBrakeAndDayTargetsComeAlongProtectionDaysStay() throws {
        XCTAssertEqual(Z2TargetRange.brakeTargetKey, "gp.rangeBrakeTarget")
        XCTAssertEqual(Z2DayTargets.storageKey, "gp.z2.dayTargets")
        XCTAssertEqual(Z2OneCount.protectionDaysKey, "gp.z2.protectionDays")
        XCTAssertEqual(Z2OneCount.legacyProtectionDaysKey, "gain.z2.protectionDays")
        for key in [Z2TargetRange.brakeTargetKey, Z2DayTargets.storageKey] {
            XCTAssertTrue(BackupSettings.includes(key), key)
            XCTAssertTrue(BackupSettings.extraKeys.contains(key), key)
        }
        for key in [Z2OneCount.protectionDaysKey, Z2OneCount.legacyProtectionDaysKey] {
            XCTAssertFalse(BackupSettings.includes(key), key)
        }

        let name = "gp350c-backup-\(UUID().uuidString)"
        let source = try XCTUnwrap(UserDefaults(suiteName: name))
        source.removePersistentDomain(forName: name)
        let entry = Z2DayTargets.Entry(off: 3_200, on: 3_200, braked: true,
                                       macrosOff: Z2DayTargets.Macros(protein: 140, carbs: 420, fat: 90),
                                       macrosOn: Z2DayTargets.Macros(protein: 140, carbs: 400, fat: 90))
        let stored = try JSONEncoder().encode(["2026-12-01": entry])
        source.set(3_200.0, forKey: Z2TargetRange.brakeTargetKey)
        source.set(stored, forKey: Z2DayTargets.storageKey)
        source.set(["2026-12-02"], forKey: Z2OneCount.protectionDaysKey)
        source.set(["2026-12-03"], forKey: Z2OneCount.legacyProtectionDaysKey)
        let data = BackupSettings.collect(source)
        let values = try XCTUnwrap(try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
                                   as? [String: Any])
        XCTAssertEqual(values[Z2TargetRange.brakeTargetKey] as? Double, 3_200)
        XCTAssertEqual(values[Z2DayTargets.storageKey] as? Data, stored)
        XCTAssertNil(values[Z2OneCount.protectionDaysKey])
        XCTAssertNil(values[Z2OneCount.legacyProtectionDaysKey])

        let targetName = "gp350c-restore-\(UUID().uuidString)"
        let target = try XCTUnwrap(UserDefaults(suiteName: targetName))
        target.removePersistentDomain(forName: targetName)
        BackupSettings.restore(data, into: target)
        XCTAssertEqual(target.double(forKey: Z2TargetRange.brakeTargetKey), 3_200)
        let restored = try XCTUnwrap(target.data(forKey: Z2DayTargets.storageKey))
        let decoded = try JSONDecoder().decode([String: Z2DayTargets.Entry].self, from: restored)
        XCTAssertEqual(decoded["2026-12-01"], entry, "Bremse und Nährwerte je Tag kommen mit")
        XCTAssertTrue(decoded["2026-12-01"]?.braked == true)
        XCTAssertNil(target.object(forKey: Z2OneCount.protectionDaysKey))
        XCTAssertNil(target.object(forKey: Z2OneCount.legacyProtectionDaysKey))
        source.removePersistentDomain(forName: name)
        target.removePersistentDomain(forName: targetName)
    }
}

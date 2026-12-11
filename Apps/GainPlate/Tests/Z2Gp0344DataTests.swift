import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0344 (Bündel 3 „Daten vollständig“, Liste „gespeicherte Werte“ 10.12.2026): „Alle Daten löschen“ entfernt jeden
/// Wert der App außer der Ausnahmeliste (Gratis-Zähler, StoreKit), auch Test- und Vorschau-Schalter und die lesbaren
/// Export-Dateien; die Sicherung nimmt alle persönlichen Werte mit, aber keine Vorschau-Schalter und nichts vom Gerät;
/// Einlesen räumt alte Sollbereich-Werte ab und ändert das wiederhergestellte Tagesziel nie still.
final class Z2Gp0344DataTests: XCTestCase {
    private var suites: [String] = []
    private var folders: [URL] = []

    override func tearDown() {
        suites.forEach { UserDefaults.standard.removePersistentDomain(forName: $0) }
        folders.forEach { try? FileManager.default.removeItem(at: $0) }
        super.tearDown()
    }

    private func suite() -> UserDefaults {
        let name = "gp0344-\(UUID().uuidString)"
        suites.append(name)
        return UserDefaults(suiteName: name)!
    }

    private var year: Int { Calendar.current.component(.year, from: .now) }

    /// Plan mit Startgewicht 66 kg, Starttag 1.1.1970 (älter als jedes Rechen-Gewicht im Test).
    private func gainPlan() -> GainPlan {
        GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year - 25), "height": "182",
            "weight": "66", "target": "74", "edHistory": "no"
        ]), now: Date(timeIntervalSince1970: 0), rangeSurplus: false)
    }

    // MARK: Schlüsselgruppen (Liste Abschnitte 5 und 6)

    /// Persönliche Werte unter „gain.“, auch die bisher nicht gelöschten (Tagebuch-Regeln, Heute-Aufbau, Ansichten).
    private let gainKeys: [String] = [
        "gain.plan", "gain.goal.history", "gain.dayNotes", DiaryPrefs.viewKey, DiaryPrefs.noNegativeKey,
        TodayLayout.storageKey, ProgressDefaults.streaksKey, ProgressDefaults.bodyPhotosKey, "gain.today.showRemaining",
        "gain.insights.range", "gain.nutrients.knownOnly", LogTab.lastKey, "gain.watch.queue", "gain.health.lastSync",
    ]
    /// Sollbereich und Neu-Berechnung.
    private var rangeKeys: [String] {
        Z2TargetRange.userKeys + [Z2TargetRange.syncNoteKey, Z2RangeIntro.seenKey]
    }
    /// Stufe-2-Einstellungen, Merker und Einweisungen.
    private let stage2Keys: [String] = [
        Z2StreakSwitch.hiddenKey, Z2EntryAmount.unitStorageKey, Z2SearchExtras.modeStorageKey, Z2Appearance.defaultsKey,
        Z2LiveActivity.defaultsKey, NewSurfacePrefs.kcalShowsEatenKey, NewSurfacePrefs.photoIntroKey,
        Z2TodayOneCard.openKey, Z2PhotoPrivacy.seenKey, "gainplate.p8.basicsSeen", "gainplate.restore.notice",
        Z2StartName.askedKey,
    ]
    /// Test- und Vorschau-Schalter (auch ohne Präfix) und ein künftiger Schlüssel, der in keiner Liste steht.
    private let switchKeys: [String] = [
        Z2TargetRange.switchKey, "gp.look", "gp.profilePlanCard", "gp.balanceVariant", "gp.calendarYear",
        Z2PreviewFlags.homeKey, Z2PreviewFlags.mealsVariantKey, "gp.preview.weekStyle", "gp.rangePreset",
        NewSurface.defaultsKey, SurfaceStyle.stage2DefaultsKey, "gp.someFutureSwitch",
    ]

    // MARK: Alle Daten löschen

    func testDeleteRemovesEveryGroupAndKeepsTheKeepList() {
        let d = suite()
        let personal: [String] = gainKeys + rangeKeys + stage2Keys + switchKeys
        for key in personal { d.set(true, forKey: key) }
        for key in AppDataWipe.keptKeys { d.set(3, forKey: key) }
        // Nicht Sache dieses Schritts: Kern-Werte (setzt `core.resetOnboarding` zurück bzw. bleiben) und Fremdes.
        let untouched: [String] = ["core.stage", "core.devUnlock", "core.firstOfferShown", "fremd.wert"]
        for key in untouched { d.set(true, forKey: key) }

        AppDataWipe.wipe(defaults: d)

        for key in personal { XCTAssertNil(d.object(forKey: key), "nach dem Löschen noch da: \(key)") }
        for key in AppDataWipe.keptKeys { XCTAssertEqual(d.integer(forKey: key), 3, "Ausnahme muss bleiben: \(key)") }
        for key in untouched { XCTAssertTrue(d.bool(forKey: key), "nicht Sache von AppDataWipe: \(key)") }
    }

    func testKeepListIsOnlyDeviceAndStoreKitCounters() {
        XCTAssertEqual(AppDataWipe.keepPrefixes, ["gain.premium."])
        XCTAssertEqual(Set(AppDataWipe.keptKeys),
                       ["gain.premium.estimateCount", "gain.premium.estimateDay", "gain.premium.inTrial"])
        for key in AppDataWipe.keptKeys {
            XCTAssertTrue(AppDataWipe.isKept(key), key)
            XCTAssertFalse(AppDataWipe.removes(key), key)
            XCTAssertFalse(BackupSettings.includes(key), "gerätebezogen, nicht in die Sicherung: \(key)")
        }
        for prefix in ["gain.", "gp.", "gp131.", "gp175.", "z2.", "ns.", "gainplate."] {
            XCTAssertTrue(AppDataWipe.prefixes.contains(prefix), prefix)
        }
        XCTAssertFalse(AppDataWipe.removes("core.devUnlock"), "Kern-Schlüssel bleiben beim Kern")
    }

    /// Wächter: nichts darf gesichert, aber beim Löschen vergessen werden.
    func testEveryBackedUpKeyIsAlsoDeleted() {
        for key in BackupSettings.extraKeys { XCTAssertTrue(AppDataWipe.removes(key), key) }
        for key in gainKeys + rangeKeys + stage2Keys + switchKeys where BackupSettings.includes(key) {
            XCTAssertTrue(AppDataWipe.removes(key), key)
        }
        for key in AppDataWipe.namedKeys where !BackupSettings.coreKeys.contains(key) {
            XCTAssertTrue(AppDataWipe.removes(key), key)
        }
    }

    /// Fall aus der Liste: bleibt das Rechen-Gewicht nach dem Löschen stehen, rechnet ein neuer Plan mit dem alten Gewicht.
    func testNewPlanAfterDeleteUsesItsStartWeight() {
        let d = suite()
        let plan = gainPlan()
        d.set(80.0, forKey: Z2TargetRange.referenceKgKey)
        d.set(Date.now.timeIntervalSince1970, forKey: Z2TargetRange.referenceDateKey)
        let range = Z2TargetRange.Range(goal: .gain, need: 2_000, low: 2_100, high: 2_300, raisedByFloor: false)
        Z2RangeHistory.record(range, since: .now, previous: nil, defaults: d)
        XCTAssertEqual(Z2TargetRange.effectiveKg(plan: plan, latest: nil, defaults: d), 80, "vorher: altes Rechen-Gewicht")
        XCTAssertFalse(Z2RangeHistory.load(defaults: d).isEmpty)

        AppDataWipe.wipe(defaults: d)

        XCTAssertNil(Z2TargetRange.reference(defaults: d))
        XCTAssertEqual(Z2TargetRange.referenceKg(plan: plan, defaults: d), plan.startWeight)
        XCTAssertEqual(Z2TargetRange.effectiveKg(plan: plan, latest: nil, defaults: d), plan.startWeight)
        XCTAssertEqual(plan.startWeight, 66)
        XCTAssertTrue(Z2RangeHistory.load(defaults: d).isEmpty, "alte Bereiche gelten nicht für neue Tage")
        XCTAssertNil(Z2TargetRange.customOffsets(for: .gain, defaults: d))
        XCTAssertFalse(d.bool(forKey: Z2TargetRange.syncedKey), "neuer Plan wird wieder einmal angeglichen")
    }

    // MARK: Export-Dateien im Zwischenordner

    @MainActor
    func testTemporaryExportsAreRemovedAndNothingElse() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("gp0344-\(UUID().uuidString)")
        folders.append(folder)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let exports: [String] = [
            "GainPlate.csv", "GainPlate-diary-week.csv", "GainPlate-2026-11-01-2026-12-01.csv", "GainPlate-Arztbericht.pdf",
            "GainPlate-Report.pdf", BackupArchive.fileName(), OwnShareFile.fileName("Haferbrei"), "gainplate-tiefe-test.csv",
        ]
        let others: [String] = ["notizen.txt", "fremd.csv", "Bild.pdf", "GainPlate-Foto.jpg"]
        for name in exports + others {
            try Data("x".utf8).write(to: folder.appendingPathComponent(name))
        }
        // Ordner der App (z. B. Ersatzort der Fotos) bleiben, auch mit passendem Namen.
        try FileManager.default.createDirectory(at: folder.appendingPathComponent("GainPlate-Ordner.pdf"),
                                                withIntermediateDirectories: true)

        let removed = AppDataWipe.removeTemporaryExports(in: folder, appNames: AppDataWipe.appNames)

        XCTAssertEqual(Set(removed), Set(exports))
        let left = Set(try FileManager.default.contentsOfDirectory(atPath: folder.path))
        XCTAssertEqual(left, Set(others + ["GainPlate-Ordner.pdf"]))
    }

    func testExportNamePatterns() {
        XCTAssertTrue(AppDataWipe.isAppExport("GainPlate-2026-12-10.gainplate-backup", appNames: ["GainPlate"]))
        XCTAssertTrue(AppDataWipe.isAppExport("Skyr.gainplate.json", appNames: ["GainPlate"]))
        XCTAssertTrue(AppDataWipe.isAppExport("Mein Plan-Arztbericht.pdf", appNames: ["Mein Plan"]))
        XCTAssertFalse(AppDataWipe.isAppExport("fremd.csv", appNames: ["GainPlate"]))
        XCTAssertFalse(AppDataWipe.isAppExport("GainPlate.json", appNames: ["GainPlate"]))
        XCTAssertFalse(AppDataWipe.isAppExport("x.pdf", appNames: [""]), "leerer Name passt auf nichts")
        XCTAssertTrue(AppDataWipe.appNames.contains("GainPlate"))
    }

    // MARK: Sicherung

    func testBackupIncludesPersonalValuesOnly() {
        for key in Z2TargetRange.userKeys + [Z2StreakSwitch.hiddenKey, Z2Appearance.defaultsKey, Z2LiveActivity.defaultsKey,
                                             NewSurfacePrefs.kcalShowsEatenKey, Z2EntryAmount.unitStorageKey,
                                             Z2SearchExtras.modeStorageKey, Z2RangeIntro.seenKey] {
            XCTAssertTrue(BackupSettings.includes(key), key)
        }
        for key in ["gp.range.lose.lower", "gp.range.hold.upper", "gp.range.gain.lower", "gp.rangeHistory",
                    "gp.recalcReferenceKg", "gp.recalcReferenceDate", "gp.rangeTargetSynced", "gp.rangeBrakeTarget"] {
            XCTAssertTrue(BackupSettings.includes(key), key)
        }
        for key in switchKeys + [Z2TargetRange.syncNoteKey, NewSurfacePrefs.photoIntroKey, NewSurfacePrefs.barcodeIntroKey,
                                 Z2TodayOneCard.openKey, Z2PhotoPrivacy.seenKey, "gainplate.restore.notice"]
            + AppDataWipe.keptKeys {
            XCTAssertFalse(BackupSettings.includes(key), key)
        }
    }

    func testRestoreClearsStaleRangeValuesAndKeepsDeviceValues() {
        let source = suite()
        let history = Data("[]".utf8)
        source.set(history, forKey: Z2RangeHistory.storageKey)
        source.set(70.5, forKey: Z2TargetRange.referenceKgKey)
        source.set(1_800_000_000.0, forKey: Z2TargetRange.referenceDateKey)
        source.set(true, forKey: Z2TargetRange.syncedKey)
        source.set(150.0, forKey: Z2TargetRange.upperKey(.gain))
        source.set(50.0, forKey: Z2TargetRange.lowerKey(.gain))
        source.set("dark", forKey: Z2Appearance.defaultsKey)
        source.set(true, forKey: Z2StreakSwitch.hiddenKey)
        source.set(false, forKey: NewSurfacePrefs.kcalShowsEatenKey)
        source.set(true, forKey: Z2PreviewFlags.homeKey)
        source.set(7, forKey: EstimateQuota.countKey)
        let data = BackupSettings.collect(source)

        let target = suite()
        target.set(-300.0, forKey: Z2TargetRange.lowerKey(.lose))
        target.set(2_500.0, forKey: Z2TargetRange.brakeTargetKey)
        target.set(true, forKey: Z2TargetRange.syncNoteKey)
        target.set(true, forKey: Z2PreviewFlags.weightStripKey)
        target.set(2, forKey: EstimateQuota.countKey)

        BackupSettings.restore(data, into: target)

        XCTAssertEqual(target.data(forKey: Z2RangeHistory.storageKey), history)
        XCTAssertEqual(target.double(forKey: Z2TargetRange.referenceKgKey), 70.5)
        XCTAssertEqual(target.double(forKey: Z2TargetRange.referenceDateKey), 1_800_000_000)
        XCTAssertTrue(target.bool(forKey: Z2TargetRange.syncedKey))
        XCTAssertEqual(target.double(forKey: Z2TargetRange.upperKey(.gain)), 150)
        XCTAssertEqual(target.string(forKey: Z2Appearance.defaultsKey), "dark")
        XCTAssertTrue(target.bool(forKey: Z2StreakSwitch.hiddenKey))
        XCTAssertNotNil(target.object(forKey: NewSurfacePrefs.kcalShowsEatenKey))
        // Veraltete Werte des Zielgeräts weg, die Meldung „angepasst“ des alten Plans auch.
        XCTAssertNil(target.object(forKey: Z2TargetRange.lowerKey(.lose)))
        XCTAssertNil(target.object(forKey: Z2TargetRange.brakeTargetKey))
        XCTAssertNil(target.object(forKey: Z2TargetRange.syncNoteKey))
        // Vorschau und Gratis-Zähler: weder mitgebracht noch angefasst.
        XCTAssertNil(target.object(forKey: Z2PreviewFlags.homeKey))
        XCTAssertTrue(target.bool(forKey: Z2PreviewFlags.weightStripKey))
        XCTAssertEqual(target.integer(forKey: EstimateQuota.countKey), 2)
    }

    // MARK: Nach dem Einlesen keine stille Änderung des Tagesziels

    func testRestoredPlanKeepsItsTargetOrShowsTheNote() throws {
        var plan = gainPlan()
        plan.kcalTarget = 2_450
        let range = Z2TargetRange.Range(goal: .gain, need: 2_000, low: 2_100, high: 2_300, raisedByFloor: false)

        // Sicherung mit Merker: wiederhergestellt → keine zweite Angleichung, Tagesziel bleibt.
        let withFlag = suite()
        withFlag.set(true, forKey: Z2TargetRange.syncedKey)
        let target = suite()
        BackupSettings.restore(BackupSettings.collect(withFlag), into: target)
        XCTAssertNil(Z2TargetRange.syncStep(plan: plan, range: range, protection: false,
                                            alreadySynced: target.bool(forKey: Z2TargetRange.syncedKey), isToday: true))

        // Ältere Sicherung ohne Merker auf einem Gerät, das ihn gesetzt hatte: Merker weg, Angleichung nur mit Meldung.
        let old = suite()
        old.set(Data("{}".utf8), forKey: "gain.plan")
        let device = suite()
        device.set(true, forKey: Z2TargetRange.syncedKey)
        BackupSettings.restore(BackupSettings.collect(old), into: device)
        XCTAssertFalse(device.bool(forKey: Z2TargetRange.syncedKey))
        let step = try XCTUnwrap(Z2TargetRange.syncStep(plan: plan, range: range, protection: false,
                                                        alreadySynced: device.bool(forKey: Z2TargetRange.syncedKey),
                                                        isToday: true))
        XCTAssertEqual(step.plan?.kcalTarget, 2_200)
        XCTAssertTrue(step.showsNote, "Angleichung nie ohne Meldung")

        // Ziel schon im Bereich: Merker wird gesetzt, nichts geändert, keine Meldung.
        var inside = plan
        inside.kcalTarget = 2_200
        let quiet = try XCTUnwrap(Z2TargetRange.syncStep(plan: inside, range: range, protection: false,
                                                         alreadySynced: false, isToday: true))
        XCTAssertNil(quiet.plan)
        XCTAssertFalse(quiet.showsNote)
        // Anderer Tag oder kein Plan: nichts tun, Merker nicht setzen.
        XCTAssertNil(Z2TargetRange.syncStep(plan: plan, range: range, protection: false, alreadySynced: false, isToday: false))
        XCTAssertNil(Z2TargetRange.syncStep(plan: nil, range: range, protection: false, alreadySynced: false, isToday: true))
    }

    func testTodayUsesTheExplicitSyncStep() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let today = try String(contentsOf: root.appendingPathComponent("Sources/Views/NewTodayView.swift"), encoding: .utf8)
        XCTAssertTrue(today.contains("Z2TargetRange.syncStep("))
        XCTAssertTrue(today.contains("guard let next = step.plan else { return }"))
        XCTAssertTrue(today.contains("rangeSyncNote = true"))
        let screen = try String(contentsOf: root.appendingPathComponent("Sources/Views/AppDataScreen.swift"), encoding: .utf8)
        XCTAssertTrue(screen.contains("AppDataWipe.wipe(defaults: UserDefaults.standard)"))
        XCTAssertTrue(screen.contains("AppDataWipe.removeTemporaryExports()"))
    }
}

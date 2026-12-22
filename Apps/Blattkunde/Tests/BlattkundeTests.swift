import XCTest
import SwiftData
import PhotoCore
@testable import Blattkunde

final class BlattkundeTests: XCTestCase {
    private func demoData() throws -> Data {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoPlant", withExtension: "json"))
        return try Data(contentsOf: url)
    }

    func testDemoDecodesAsIdentification() throws {
        let plant = try JSONDecoder().decode(PlantID.self, from: demoData())
        XCTAssertTrue(plant.isUsable)
        XCTAssertEqual(plant.botanicalName, "Monstera deliciosa")
        XCTAssertEqual(plant.confidenceLevel, 3)
        XCTAssertEqual(plant.toxicity.cats, .toxic)
        XCTAssertEqual(plant.care.waterEveryDays, 7)
        XCTAssertFalse(plant.asksForMorePhotos)
    }

    func testDemoDecodesAsDiagnosis() throws {
        let diagnosis = try JSONDecoder().decode(Diagnosis.self, from: demoData())
        XCTAssertTrue(diagnosis.isUsable)
        XCTAssertEqual(diagnosis.causes.count, 3)
        XCTAssertEqual(diagnosis.causes.first?.likelihood, "high")
        XCTAssertEqual(diagnosis.recheckDays, 14)
    }

    /// Soll X2/X3: Pilze und Nicht-Pflanzen zählen nie als Bestimmung.
    func testFungusAndNonPlantAreNotUsable() throws {
        let fungus = try JSONDecoder().decode(PlantID.self, from: Data(#"{"is_plant": false, "is_fungus": true, "common_name": ""}"#.utf8))
        XCTAssertFalse(fungus.isUsable)
        let chair = try JSONDecoder().decode(PlantID.self, from: Data(#"{"is_plant": false}"#.utf8))
        XCTAssertFalse(chair.isUsable)
        XCTAssertEqual(chair.toxicity.humans, .unknown)
    }

    /// Unbekannte Gift-Werte dürfen nie als „ungiftig“ gelesen werden.
    func testUnknownToxicityNeverSafe() throws {
        let tox = try JSONDecoder().decode(Toxicity.self, from: Data(#"{"humans": "maybe", "dogs": "safe"}"#.utf8))
        XCTAssertEqual(tox.humans, .unknown)
        XCTAssertEqual(tox.cats, .unknown)
        XCTAssertTrue(tox.humans.warns)
        XCTAssertFalse(tox.dogs.warns)
    }

    /// Soll V1: unter „sicher“ gezielte Foto-Bitte.
    func testUnsureAsksForSpecificPart() {
        let plant = PlantID(isPlant: true, commonName: "Ahorn", botanicalName: "Acer sp.", confidence: "medium", needMore: "fruit")
        XCTAssertTrue(plant.asksForMorePhotos)
        XCTAssertEqual(plant.confidenceLevel, 2)
    }

    func testHouseholdRisk() {
        let tox = Toxicity(humans: .safe, dogs: .toxic, cats: .safe, note: "", source: "")
        XCTAssertTrue(Household.isRisk(tox, members: ["dog"]))
        XCTAssertFalse(Household.isRisk(tox, members: ["cat", "kids"]))
        XCTAssertFalse(Household.isRisk(tox, members: []))
    }

    func testWateringDueAndWeek() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Vienna")!
        // Mittwoch, 16.12.2026
        let now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 16, hour: 10))!
        let watered = calendar.date(byAdding: .day, value: -2, to: now)!
        XCTAssertEqual(Watering.daysUntilDue(lastWatered: watered, everyDays: 3, now: now, calendar: calendar), 1)
        XCTAssertEqual(Watering.daysUntilDue(lastWatered: watered, everyDays: 2, now: now, calendar: calendar), 0)
        XCTAssertNil(Watering.daysUntilDue(lastWatered: watered, everyDays: 0, now: now, calendar: calendar))
        let week = Watering.week(lastWatered: watered, everyDays: 3, now: now, calendar: calendar)
        XCTAssertEqual(week.count, 7)
        // Mo 14. gegossen, dann Do 17. und So 20.
        XCTAssertEqual(week, [true, false, false, true, false, false, true])
        XCTAssertEqual(Watering.weekDays(now: now, calendar: calendar).first.map { calendar.component(.day, from: $0) }, 14)
    }

    func testLedgerNumbers() {
        XCTAssertEqual(Ledger.format(42), "0042")
        XCTAssertEqual(Ledger.nextNumber(existing: []), 1)
        XCTAssertEqual(Ledger.nextNumber(existing: [3, 41, 7]), 42)
    }

    func testDiagnosisClampsAndSorts() throws {
        let json = #"{"is_plant": true, "causes": [{"title": "a", "likelihood": "low", "check": ""}, {"title": "b", "likelihood": "high", "check": ""}], "recheck_days": 90}"#
        let diagnosis = try JSONDecoder().decode(Diagnosis.self, from: Data(json.utf8))
        XCTAssertEqual(diagnosis.causes.first?.title, "b")
        XCTAssertEqual(diagnosis.recheckDays, 30)
    }

    func testLightMath() {
        // Blende 1,8, 1/60 s, ISO 100 → etwa 490 lx (Schatten)
        let lux = LightMath.lux(aperture: 1.8, seconds: 1.0 / 60.0, iso: 100)
        XCTAssertEqual(lux, 486, accuracy: 2)
        XCTAssertEqual(LightMath.level(lux: lux), 1)
        XCTAssertEqual(LightMath.level(lux: 50), 0)
        XCTAssertEqual(LightMath.level(lux: 3_000), 2)
        XCTAssertEqual(LightMath.level(lux: 12_000), 3)
        XCTAssertEqual(LightMath.level(lux: 60_000), 4)
        XCTAssertEqual(LightMath.lux(aperture: 0, seconds: 1, iso: 100), 0)
        XCTAssertEqual(LightMath.rounded(486), 500)
        XCTAssertEqual(LightMath.rounded(12_345), 12_000)
    }

    // MARK: Prüfung 22.12.2026 (koordination/pruefung-apps/Blattkunde.md)

    /// P1: Katze giftig, Hund unbekannt, Haushalt mit Hund → Vorsicht, Hund zuerst genannt bzw. als unbekannt gemeldet.
    func testHouseholdUnknownCountsAsCaution() {
        let tox = Toxicity(humans: .safe, dogs: .unknown, cats: .toxic, note: "", source: "")
        XCTAssertFalse(Household.isRisk(tox, members: ["dog"]))
        XCTAssertTrue(Household.needsCaution(tox, members: ["dog"]))
        XCTAssertFalse(Household.needsCaution(tox, members: ["kids"]))
        XCTAssertNotNil(Household.householdLine(tox, members: ["dog"]))
        XCTAssertNil(Household.householdLine(tox, members: ["kids"]))
        let both = Toxicity(humans: .safe, dogs: .toxic, cats: .toxic, note: "", source: "")
        let title = Household.warningTitle(both, members: ["dog"]) ?? ""
        let dog = T("tox.dog"), cat = T("tox.cat")
        XCTAssertLessThan(title.range(of: dog)!.lowerBound, title.range(of: cat)!.lowerBound, "Haushalt (Hund) steht zuerst")
    }

    private var vienna: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return calendar
    }

    /// P4: Überfällig → morgen früh, dann zwei tägliche Nachfragen; heute noch vor der Stunde → heute.
    func testReminderDatesForOverdueAndToday() {
        let calendar = vienna
        let now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 16, hour: 10))!
        let overdue = calendar.date(byAdding: .day, value: -5, to: now)!
        let dates = Watering.reminderDates(lastWatered: overdue, everyDays: 3, hour: 8, now: now, calendar: calendar)
        XCTAssertEqual(dates.count, 3)
        XCTAssertEqual(calendar.component(.day, from: dates[0]), 17)
        XCTAssertEqual(calendar.component(.hour, from: dates[0]), 8)
        XCTAssertEqual(calendar.component(.day, from: dates[2]), 19)
        let dueToday = calendar.date(byAdding: .day, value: -3, to: now)!
        let later = Watering.reminderDates(lastWatered: dueToday, everyDays: 3, hour: 18, now: now, calendar: calendar)
        XCTAssertEqual(calendar.component(.day, from: later[0]), 16)
        XCTAssertEqual(calendar.component(.hour, from: later[0]), 18)
        XCTAssertTrue(Watering.reminderDates(lastWatered: nil, everyDays: 3, hour: 8, now: now, calendar: calendar).isEmpty)
        XCTAssertEqual(Set(Watering.reminderIDs(7)).count, 4)
    }

    /// P4: zählt die geplanten Mitteilungen je Pflanze und ihre Kennungen (Gießen + 2 Nachfragen + Düngen).
    func testPlannedRemindersCountAndIDs() {
        let calendar = vienna
        let now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 16, hour: 10))!
        let overdue = calendar.date(byAdding: .day, value: -5, to: now)!
        func plan(inGarden: Bool = true, on: Bool = true, neverWatered: Bool = false, fertilize: Int = 14) -> [Watering.PlannedReminder] {
            Watering.plannedReminders(number: 7, displayName: "Fensterblatt", inGarden: inGarden, remindersOn: on, hour: 8,
                                      lastWatered: neverWatered ? nil : overdue, waterEveryDays: 3, fertilizeAnchor: overdue, fertilizeEveryDays: fertilize,
                                      now: now, calendar: calendar)
        }
        let full = plan()
        XCTAssertEqual(full.count, 4)
        XCTAssertEqual(full.map(\.id), Watering.reminderIDs(7))
        XCTAssertEqual(Set(full.map(\.id)).count, 4)
        XCTAssertTrue(full.allSatisfy { $0.date > now })
        XCTAssertEqual(full.filter { $0.id.hasPrefix("pflanzen.water.7") }.count, 3)
        // Ohne Düngebedarf: nur Gießen mit zwei Nachfragen.
        let noFertilizer = plan(fertilize: 0)
        XCTAssertEqual(noFertilizer.count, 3)
        XCTAssertFalse(noFertilizer.contains { $0.id == "pflanzen.fert.7" })
        // Erinnerungen aus oder nur im Herbar: nichts geplant.
        XCTAssertEqual(plan(on: false).count, 0)
        XCTAssertEqual(plan(inGarden: false).count, 0)
        // Noch nie gegossen: nur der Düngetermin.
        XCTAssertEqual(plan(neverWatered: true).map(\.id), ["pflanzen.fert.7"])
        // Alles, was geplant wird, entfernt „Alle Daten löschen“ wieder (gleiche Kennungen).
        XCTAssertTrue(Set(full.map(\.id)).isSubset(of: Set(Watering.reminderIDs(7))))
    }

    /// D13: Bezahlseite, Kamera, Fehler und Profil des Kerns sprechen auf Deutsch „Sie“ (eigene Wortlaute der App).
    func testCoreTextsUseFormalAddress() throws {
        let texts = AppRecipe.config.texts
        for key in ["paywall.trialNote", "paywall.trialNote.ask", "trial.reminder.detail", "trial.reminder.detail.ask", "paywall.calm.free"] {
            XCTAssertNotNil(texts[key], key)
        }
        let path = try XCTUnwrap(Bundle.main.path(forResource: "de", ofType: "lproj"))
        let german = try XCTUnwrap(Bundle(path: path))
        let informal = try NSRegularExpression(pattern: "\\b(du|dich|dir|dein|deine|deinen|deinem|deiner|deines)\\b", options: [.caseInsensitive])
        for key in texts.keys {
            let text = german.localizedString(forKey: "core." + key, value: nil, table: nil)
            XCTAssertNotEqual(text, "core." + key, key)
            XCTAssertEqual(informal.numberOfMatches(in: text, range: NSRange(text.startIndex..., in: text)), 0, "\(key): \(text)")
        }
        XCTAssertTrue(german.localizedString(forKey: "core.paywall.trialNote.ask", value: nil, table: nil).contains("Sie"))
    }

    /// D17: Nummer und Einheit bleiben zusammen (geschütztes Leerzeichen), in Begrüßung, Etikett und Beispiel.
    func testNumbersKeepTheirUnit() throws {
        let path = try XCTUnwrap(Bundle.main.path(forResource: "de", ofType: "lproj"))
        let german = try XCTUnwrap(Bundle(path: path))
        for key in ["q.welcome.l1.d", "label.short", "label.number.full"] {
            let text = german.localizedString(forKey: key, value: nil, table: nil)
            XCTAssertTrue(text.contains("Nr.\u{00A0}"), "\(key): \(text)")
        }
        let demo = try XCTUnwrap(String(data: demoData(), encoding: .utf8))
        XCTAssertTrue(demo.contains("3\u{00A0}cm"))
        XCTAssertFalse(demo.contains("3 cm"))
    }

    /// P4: Überfällig sagt „seit … fällig“ statt „heute“.
    func testOverdueLabel() {
        let now = Date()
        let watered = Calendar.current.date(byAdding: .day, value: -6, to: now)!
        XCTAssertEqual(Watering.dueLabel(lastWatered: watered, everyDays: 3, now: now), T("water.overdue", 3))
    }

    /// P3/P7: „Gegossen“ setzt das Datum und landet im Pflegeverlauf; Verlauf überlebt das Speichern (JSON).
    @MainActor
    func testMarkWateredAndFertilizedWritesCareLog() throws {
        let data = try demoData()
        let analysis = try JSONDecoder().decode(PlantID.self, from: data)
        XCTAssertEqual(analysis.care.fertilizeEveryDays, 14)
        XCTAssertEqual(analysis.care.lightLevel, 2)
        let specimen = Specimen(number: 1, analysis: analysis, photo: nil, inGarden: true)
        let start = specimen.careLog.count
        Watering.markWatered(specimen)
        Watering.markWatered(specimen)
        Watering.markFertilized(specimen)
        XCTAssertEqual(specimen.careLog.count, start + 3)
        XCTAssertEqual(specimen.careLog.filter { $0.kind == .water }.count, 2)
        XCTAssertNotNil(specimen.lastFertilized)
        XCTAssertEqual(specimen.fertilizeEveryDays, 14)
        let copy = try JSONDecoder().decode([CareEvent].self, from: XCTUnwrap(specimen.careLogData))
        XCTAssertEqual(copy.count, start + 3)
    }

    /// P8: Lichtbedarf der Pflanze gegen die gemessene Stufe; unbekannter Bedarf gibt kein Urteil.
    func testLightFitsPlant() {
        XCTAssertEqual(LightMath.fits(level: 1, target: 2), -1)
        XCTAssertEqual(LightMath.fits(level: 2, target: 2), 0)
        XCTAssertEqual(LightMath.fits(level: 3, target: 2), 0)
        XCTAssertEqual(LightMath.fits(level: 4, target: 2), 1)
        XCTAssertNil(LightMath.fits(level: 3, target: -1))
    }

    /// P8: Eigener Name ersetzt den Namen aus der Bestimmung (Garten, Mitteilung).
    func testNicknameIsDisplayName() throws {
        let analysis = try JSONDecoder().decode(PlantID.self, from: demoData())
        let specimen = Specimen(number: 2, analysis: analysis, photo: nil, inGarden: true)
        XCTAssertEqual(specimen.displayName, analysis.commonName)
        specimen.nickname = "Monstera im Flur"
        XCTAssertEqual(specimen.displayName, "Monstera im Flur")
    }

    /// D5: Satz über dem Garten nennt heute fällige Pflanzen.
    func testWaterSummaryCountsToday() throws {
        let analysis = try JSONDecoder().decode(PlantID.self, from: demoData())
        let a = Specimen(number: 3, analysis: analysis, photo: nil, inGarden: true)
        a.waterEveryDaysOverride = 2
        a.lastWatered = Calendar.current.date(byAdding: .day, value: -2, to: .now)
        let b = Specimen(number: 4, analysis: analysis, photo: nil, inGarden: true)
        b.waterEveryDaysOverride = 2
        b.lastWatered = Calendar.current.date(byAdding: .day, value: -4, to: .now)
        XCTAssertEqual(WaterSummary.sentence(for: [a, b]), T("garden.summary.today", 2))
    }

    /// D6: Beispiel-Diagnose hat eine Sofortmaßnahme mit höchstens sechs Wörtern.
    func testDemoQuickFixIsShort() throws {
        let diagnosis = try JSONDecoder().decode(Diagnosis.self, from: demoData())
        XCTAssertLessThanOrEqual(diagnosis.quickFix.split(separator: " ").count, 6)
    }

    // MARK: Lauf 2 (koordination/pruefung-apps/nachpruefung/Blattkunde.md)

    /// D7/P7: Streifen trennt „gegossen“ (vergangen), „fällig“ (ab heute) und „düngen“; Pflanze ohne Düngebedarf hat kein Blatt.
    func testWeekMarksSeparateWateredDueAndFertilize() {
        let calendar = vienna
        // Mittwoch, 16.12.2026; Woche Mo 14. bis So 20.
        let now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 16, hour: 10))!
        func day(_ d: Int) -> Date { calendar.date(from: DateComponents(year: 2026, month: 12, day: d, hour: 9))! }
        let marks = Watering.weekMarks(lastWatered: day(14), everyDays: 3, wateredDates: [day(14)],
                                       fertilizeAnchor: day(5), fertilizeEveryDays: 14, now: now, calendar: calendar)
        XCTAssertEqual(marks.count, 7)
        XCTAssertEqual(marks.map(\.watered), [true, false, false, false, false, false, false])
        XCTAssertEqual(marks.map(\.waterDue), [false, false, false, true, false, false, true], "Do 17. und So 20. fällig, Mo nur gegossen")
        XCTAssertEqual(marks.map(\.fertilizeDue), [false, false, false, false, false, true, false], "Düngen Sa 19.")

        // Überfällig: fällig heute (Mi), dann Sa; vergangene Tage ohne Tropfen.
        let overdue = Watering.weekMarks(lastWatered: day(10), everyDays: 3, fertilizeAnchor: nil, fertilizeEveryDays: 0, now: now, calendar: calendar)
        XCTAssertEqual(overdue.map(\.waterDue), [false, false, true, false, false, true, false])
        XCTAssertFalse(overdue.contains { $0.fertilizeDue })

        // Heute gegossen, nächster Termin nächste Woche (Abnahme „Fensterblatt 29. Dez.“): Punkt heute, kein Tropfen.
        let fresh = Watering.weekMarks(lastWatered: day(16), everyDays: 7, fertilizeAnchor: day(16), fertilizeEveryDays: 0, now: now, calendar: calendar)
        XCTAssertEqual(fresh.map(\.watered), [false, false, true, false, false, false, false])
        XCTAssertFalse(fresh.contains { $0.waterDue })
    }

    /// P7: Ohne Düngebedarf nie „seit … fällig“, sondern „kein Dünger nötig“.
    func testFertilizeLabelWithoutNeed() {
        let created = Calendar.current.date(byAdding: .day, value: -30, to: .now)!
        XCTAssertEqual(Watering.fertilizeLabel(lastFertilized: nil, createdAt: created, everyDays: 0), T("fertilize.none"))
        XCTAssertEqual(Watering.fertilizeLabel(lastFertilized: nil, createdAt: created, everyDays: 14), T("water.overdue", 16))
        XCTAssertNotEqual(T("fertilize.none"), "fertilize.none", "Text vorhanden")
    }

    /// P4: Erstes Garten-Speichern fragt; in iOS verboten → Hinweis mit Weg in die Einstellungen; eigene Wahl „aus“ bleibt.
    func testReminderPermissionStepsAndSettingsHint() {
        XCTAssertTrue(Watering.gardenSaveStep(choice: nil, promise: .ifAllowed).ask)
        XCTAssertTrue(Watering.gardenSaveStep(choice: nil, promise: .none).ask)
        let blocked = Watering.gardenSaveStep(choice: true, promise: .none)
        XCTAssertFalse(blocked.ask)
        XCTAssertTrue(blocked.showsHint)
        let own = Watering.gardenSaveStep(choice: false, promise: .none)
        XCTAssertFalse(own.ask)
        XCTAssertFalse(own.showsHint)
        XCTAssertFalse(Watering.gardenSaveStep(choice: true, promise: .sure).showsHint)
        // Profil: Einschalten fragt erneut; abgelehnt → Schalter aus, Hinweis an.
        let denied = ReminderAccess.afterToggle(granted: false)
        XCTAssertFalse(denied.remindersOn)
        XCTAssertTrue(denied.showsHint)
        XCTAssertTrue(ReminderAccess.afterToggle(granted: true).remindersOn)
        XCTAssertTrue(ReminderAccess.showsHint(promise: .none))
        XCTAssertFalse(ReminderAccess.showsHint(promise: .ifAllowed))
    }

    /// P3: Beispielgarten hat eine heute fällige Pflanze (Bild 3-start); „Gegossen“ nimmt sie aus „Heute“.
    @MainActor
    func testDemoGardenDueTodayAndWateredRemovesIt() throws {
        let container = try ModelContainer(for: Specimen.self, DoctorCase.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        DemoGarden.seed(context: context)
        let plants = try context.fetch(FetchDescriptor<Specimen>())
        let due = Watering.dueToday(plants)
        XCTAssertEqual(due.count, 1)
        let plant = try XCTUnwrap(due.first)
        Watering.markWatered(plant)
        XCTAssertTrue(Watering.dueToday(plants).isEmpty)
        XCTAssertEqual(Watering.daysUntilDue(lastWatered: plant.lastWatered, everyDays: plant.waterEveryDays), plant.waterEveryDays)
        // Farn ohne Düngebedarf (P7).
        XCTAssertTrue(plants.contains { $0.inGarden && $0.fertilizeEveryDays == 0 })
    }

    /// Beispiel-Diagnose nennt die Fingerprobe nur einmal.
    func testDemoStepsMentionFingerTestOnce() throws {
        let diagnosis = try JSONDecoder().decode(Diagnosis.self, from: demoData())
        XCTAssertEqual(diagnosis.steps.filter { $0.contains("Fingerprobe") }.count, 1)
    }
}

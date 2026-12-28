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

    /// Beispielpflanze in allen Sprachen: eigene Texte, aber überall dieselbe Pflanze und dieselbe Gift-Einstufung.
    func testDemoIsTranslatedWithSameToxicity() throws {
        let german = try JSONDecoder().decode(PlantID.self, from: demoData())
        for language in PlantLanguage.options.map(\.id) where language != "de" {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoPlant-\(language)", withExtension: "json"), language)
            let data = try Data(contentsOf: url)
            let plant = try JSONDecoder().decode(PlantID.self, from: data)
            XCTAssertEqual(plant.botanicalName, german.botanicalName, language)
            XCTAssertEqual(plant.toxicity.humans, german.toxicity.humans, language)
            XCTAssertEqual(plant.toxicity.dogs, german.toxicity.dogs, language)
            XCTAssertEqual(plant.toxicity.cats, german.toxicity.cats, language)
            XCTAssertNotEqual(plant.toxicity.note, german.toxicity.note, language)
            let diagnosis = try JSONDecoder().decode(Diagnosis.self, from: data)
            XCTAssertEqual(diagnosis.causes.count, 3, language)
            // Die feste Prüfung der KI-Sätze lässt eine gewöhnliche Antwort in jeder Sprache unverändert.
            XCTAssertEqual(plant.shown, plant, language)
            XCTAssertEqual(diagnosis.shown, diagnosis, language)
            XCTAssertNil(diagnosis.cautionKey, language)
        }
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
        let title = Household.statements(both, members: ["dog"]).first?.text ?? ""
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
    }

    private func plant(_ name: String, watered: Date, every: Int, fed: Date? = nil, feedEvery: Int = 0, pause: Bool = false) -> Watering.ReminderPlant {
        Watering.ReminderPlant(name: name, waterAnchor: watered, waterEveryDays: every, fertilizeAnchor: fed ?? watered,
                               fertilizeEveryDays: feedEvery, winterPause: pause)
    }

    /// P4: höchstens eine Mitteilung am Tag für den ganzen Garten, mit festen Kennungen, die sich alle wieder löschen lassen.
    func testRemindersAreGroupedPerDay() {
        let calendar = vienna
        let now = calendar.date(from: DateComponents(year: 2026, month: 6, day: 17, hour: 10))!
        let overdue = calendar.date(byAdding: .day, value: -5, to: now)!
        // Eine Pflanze: Gießen mit zwei Nachfragen, Düngen am selben Tag wie das Gießen.
        let one = Watering.plannedReminders([plant("Farn", watered: overdue, every: 3, feedEvery: 5)], hour: 8, now: now, region: "AT", calendar: calendar)
        XCTAssertEqual(one.count, 3)
        XCTAssertEqual(one[0].body, T("rem.day.water", "Farn") + " " + T("rem.day.fertilize", "Farn"))
        XCTAssertEqual(one[1].body, T("rem.water.again", "Farn"))
        // Zehn fällige Pflanzen: trotzdem nur eine Mitteilung am Tag.
        let ten = (0..<10).map { plant("P\($0)", watered: overdue, every: 3) }
        let many = Watering.plannedReminders(ten, hour: 8, now: now, region: "AT", calendar: calendar)
        XCTAssertEqual(many.count, 3)
        XCTAssertEqual(many[0].body, T("rem.day.water", "P0, P1, P2 +7"))
        XCTAssertEqual(Set(many.map { calendar.startOfDay(for: $0.date) }).count, 3)
        XCTAssertTrue(many.allSatisfy { $0.date > now })
        // Viele Termine an verschiedenen Tagen: nie mehr als 40 (iOS behält nur 64), und jede Kennung wird beim Löschen entfernt.
        let spread = (1...60).map { plant("S\($0)", watered: now, every: $0) }
        let capped = Watering.plannedReminders(spread, hour: 8, now: now, region: "AT", calendar: calendar)
        XCTAssertEqual(capped.count, Watering.maxReminderDays)
        XCTAssertEqual(capped.map(\.id), Watering.reminderIDs)
        XCTAssertEqual(capped.map(\.date), capped.map(\.date).sorted())
        XCTAssertTrue(Watering.plannedReminders([], hour: 8, now: now, region: "AT", calendar: calendar).isEmpty)
        // Kein Abstand: keine Mitteilung.
        XCTAssertTrue(Watering.plannedReminders([plant("Beet", watered: overdue, every: 0)], hour: 8, now: now, region: "AT", calendar: calendar).isEmpty)
    }

    /// Sommerzeit: Die Erinnerung kommt auch nach der Umstellung zur gewählten Stunde.
    func testReminderKeepsHourAcrossClockChange() {
        let calendar = vienna
        // Umstellung am 28. März 2027.
        let now = calendar.date(from: DateComponents(year: 2027, month: 3, day: 26, hour: 20))!
        let plan = Watering.plannedReminders([plant("Farn", watered: now, every: 3)], hour: 8, now: now, region: "AT", calendar: calendar)
        XCTAssertEqual(plan.count, 3)
        XCTAssertEqual(plan.map { calendar.component(.hour, from: $0.date) }, [8, 8, 8])
        XCTAssertEqual(calendar.component(.day, from: plan[0].date), 29)
    }

    /// Winterpause: Der Vorschlag der App düngt von November bis Februar nicht (Südhalbkugel Mai bis August); eigener Abstand schon.
    func testFeedingPausesInWinter() throws {
        let calendar = vienna
        func day(_ y: Int, _ m: Int, _ d: Int) -> Date { calendar.date(from: DateComponents(year: y, month: m, day: d))! }
        let due = Watering.fertilizeDue(anchor: day(2026, 12, 1), everyDays: 14, winterPause: true, now: day(2026, 12, 10), region: "AT", calendar: calendar)
        XCTAssertEqual(due, day(2027, 3, 1))
        let late = Watering.fertilizeDue(anchor: day(2026, 10, 1), everyDays: 14, winterPause: true, now: day(2026, 11, 20), region: "AT", calendar: calendar)
        XCTAssertEqual(late, day(2027, 3, 1), "Im Winter überfällig heißt: im März")
        let spring = Watering.fertilizeDue(anchor: day(2026, 10, 1), everyDays: 14, winterPause: true, now: day(2027, 3, 5), region: "AT", calendar: calendar)
        XCTAssertEqual(spring, day(2027, 3, 1), "Nach dem Winter zählt der Frühlingsbeginn, nicht der Oktober")
        let summer = Watering.fertilizeDue(anchor: day(2027, 5, 1), everyDays: 14, winterPause: true, now: day(2027, 6, 1), region: "AT", calendar: calendar)
        XCTAssertEqual(summer, day(2027, 5, 15))
        let own = Watering.fertilizeDue(anchor: day(2026, 12, 1), everyDays: 14, winterPause: false, now: day(2026, 12, 10), region: "AT", calendar: calendar)
        XCTAssertEqual(own, day(2026, 12, 15))
        let south = Watering.fertilizeDue(anchor: day(2026, 12, 1), everyDays: 14, winterPause: true, now: day(2026, 12, 10), region: "AU", calendar: calendar)
        XCTAssertEqual(south, day(2026, 12, 15))
        XCTAssertTrue(Watering.isWinter(day(2026, 7, 1), region: "NZ", calendar: calendar))
        // Eigener Abstand hebt die Pause auf.
        let analysis = try JSONDecoder().decode(PlantID.self, from: demoData())
        let specimen = Specimen(number: 1, analysis: analysis, photo: nil, inGarden: true)
        XCTAssertTrue(specimen.pausesFeedingInWinter)
        specimen.fertilizeEveryDaysOverride = 28
        XCTAssertFalse(specimen.pausesFeedingInWinter)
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

    /// D17: Nummer und Einheit bleiben zusammen (geschütztes Leerzeichen), in Herbarblatt, Etikett und Beispiel.
    func testNumbersKeepTheirUnit() throws {
        let path = try XCTUnwrap(Bundle.main.path(forResource: "de", ofType: "lproj"))
        let german = try XCTUnwrap(Bundle(path: path))
        for key in ["label.number.full"] {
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
        // Beide stehen schon länger im Garten; bei einer heute aufgenommenen Pflanze begänne der Gießplan erst heute.
        for plant in [a, b] { plant.gardenSince = Calendar.current.date(byAdding: .day, value: -10, to: .now) }
        XCTAssertEqual(WaterSummary.sentence(for: [a, b]), TN("garden.summary.today", 2, 2))
        // Am nächsten Tag (App blieb offen) zählt der neue Tag.
        a.lastWatered = .now
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: .now)!
        let dayAfter = Calendar.current.date(byAdding: .day, value: 2, to: .now)!
        XCTAssertEqual(Watering.dueToday([a], now: tomorrow).count, 0)
        XCTAssertEqual(Watering.dueToday([a], now: dayAfter).count, 1)
    }

    /// D6: Beispiel-Diagnose hat eine Sofortmaßnahme mit höchstens sechs Wörtern.
    func testDemoQuickFixIsShort() throws {
        let diagnosis = try JSONDecoder().decode(Diagnosis.self, from: demoData())
        XCTAssertLessThanOrEqual(diagnosis.quickFix.split(separator: " ").count, 6)
    }

    // MARK: Lauf 2 (koordination/pruefung-apps/nachpruefung/Blattkunde.md)

    /// EINE Wasserregel für alle Seiten: Es zählen nur die Resttage. Gleiche Resttage = gleiche Höhe, egal wie groß der Abstand ist.
    @MainActor
    func testWaterLevelDependsOnlyOnDaysLeft() throws {
        let now = Date.now
        func day(_ n: Int) -> Date { Calendar.current.date(byAdding: .day, value: n, to: now)! }
        func level(every: Int, wateredDaysAgo: Int) throws -> Double? {
            let specimen = Specimen(number: 1, analysis: try JSONDecoder().decode(PlantID.self, from: demoData()), photo: nil, inGarden: true, createdAt: day(-60))
            specimen.waterEveryDaysOverride = every
            specimen.lastWatered = day(-wateredDaysAgo)
            return Watering.waterLevel(for: specimen, now: now)
        }
        for left in 1...6 {
            let short = try level(every: left + 1, wateredDaysAgo: 1)
            let long = try level(every: left + 20, wateredDaysAgo: 20)
            XCTAssertNotNil(short)
            XCTAssertEqual(short, long, "\(left) Tage übrig")
        }
        // Frisch gegossen ist immer ganz farbig, auch bei täglichem Gießen.
        for every in [1, 2, 7, 30] { XCTAssertEqual(try level(every: every, wateredDaysAgo: 0), 1, "alle \(every) Tage") }
        // Heute oder längst fällig: ganz blass.
        XCTAssertEqual(try level(every: 3, wateredDaysAgo: 3), 0)
        XCTAssertEqual(try level(every: 3, wateredDaysAgo: 9), 0)
        // Kein Gießplan: kein Stand, nicht etwa „trocken“.
        XCTAssertNil(try level(every: -1, wateredDaysAgo: 3))
    }

    func testWaterLevelNeverRisesAsTimePasses() {
        let levels = (0...14).map { Watering.waterLevel(daysLeft: $0, wateredToday: false) ?? -1 }
        XCTAssertEqual(levels, levels.sorted())
        XCTAssertEqual(levels.first, 0)
        XCTAssertGreaterThan(levels[1], 0.3, "Auch einen Tag vorher bleibt Farbe zu sehen")
        XCTAssertLessThan(levels[1], levels[2])
        XCTAssertEqual(levels.last, 1)
        XCTAssertNil(Watering.waterLevel(daysLeft: nil, wateredToday: true))
    }

    /// Text und Farbe widersprechen sich nie: ganz blass heißt „heute“ oder „seit … fällig“, am Gießtag steht „gegossen“.
    @MainActor
    func testDayTextMatchesWaterLevel() throws {
        let now = Date.now
        let specimen = Specimen(number: 1, analysis: try JSONDecoder().decode(PlantID.self, from: demoData()), photo: nil, inGarden: true,
                                createdAt: Calendar.current.date(byAdding: .day, value: -30, to: now)!)
        specimen.waterEveryDaysOverride = 1
        specimen.lastWatered = Calendar.current.date(byAdding: .day, value: -4, to: now)!
        XCTAssertEqual(Watering.waterLevel(for: specimen, now: now), 0)
        XCTAssertEqual(Watering.dayText(for: specimen, now: now), T("water.overdue", 3))
        XCTAssertEqual(Watering.dayText(for: specimen, short: true, now: now), T("water.today"))
        Watering.markWatered(specimen, at: now)
        XCTAssertEqual(Watering.waterLevel(for: specimen, now: now), 1)
        XCTAssertEqual(Watering.dayText(for: specimen, now: now), T("water.done"))
    }

    /// „Zuletzt vor 3 Tagen gegossen“ steht nur da, wenn wirklich gegossen wurde.
    @MainActor
    func testLastWateredText() throws {
        let now = Date.now
        let specimen = Specimen(number: 1, analysis: try JSONDecoder().decode(PlantID.self, from: demoData()), photo: nil, inGarden: true)
        XCTAssertNil(Watering.lastWateredText(for: specimen, now: now))
        specimen.lastWatered = Calendar.current.date(byAdding: .day, value: -3, to: now)
        XCTAssertEqual(Watering.lastWateredText(for: specimen, now: now), T("water.last", 3))
        specimen.lastWatered = Calendar.current.date(byAdding: .day, value: -1, to: now)
        XCTAssertEqual(Watering.lastWateredText(for: specimen, now: now), T("water.last.one"))
        specimen.lastWatered = now
        XCTAssertNil(Watering.lastWateredText(for: specimen, now: now))
    }

    @MainActor private static var keptContainers: [ModelContainer] = []

    /// „Gegossen“ füllt das Foto und hält den Platz; „Rückgängig“ macht es wieder blass.
    @MainActor
    func testWaterDeskKeepsPlaceAndUndoes() throws {
        let container = try ModelContainer(for: Specimen.self, DoctorCase.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        DemoGarden.seed(context: context)
        let plants = try context.fetch(FetchDescriptor<Specimen>())
        // Das Planen der Erinnerungen läuft nach dem Test noch weiter; bis dahin muss der Speicher da sein.
        Self.keptContainers.append(container)
        let desk = WaterDesk()
        let first = try XCTUnwrap(desk.sorted(plants, now: .now).first)
        XCTAssertEqual(first.id, Watering.dueToday(plants).first?.id, "Die fällige Pflanze steht vorn")
        XCTAssertTrue(desk.sorted(plants, now: .now).allSatisfy { $0.inGarden })
        desk.water(first, context: context, stays: true)
        desk.water(first, context: context, stays: true)
        XCTAssertEqual(desk.recent, [first.id], "Zweimal tippen zählt einmal")
        XCTAssertEqual(Watering.waterLevel(for: first), 1)
        XCTAssertEqual(desk.sorted(plants, now: .now).first?.id, first.id)
        desk.undo(among: plants, context: context)
        XCTAssertTrue(desk.recent.isEmpty)
        XCTAssertEqual(Watering.waterLevel(for: first), 0)
    }

    /// Die zwei Fotos je Reihe der Fotowand füllen die Breite genau; die große Seite wechselt von Reihe zu Reihe.
    func testWallRowsFillWidth() {
        for row in 0...3 {
            let widths = WallRow.widths(row: row, total: 393)
            XCTAssertEqual(widths.count, 2)
            XCTAssertEqual(widths.reduce(0, +) + 2, 393, accuracy: 0.01)
            XCTAssertEqual(widths.max(), row.isMultiple(of: 2) ? widths.first : widths.last)
        }
    }

    /// Fallstand auf dem Reiter „Doktor“: geplantes Foto, fällig, erledigt.
    @MainActor
    func testCaseStatusText() {
        let now = Date.now
        let diagnosis = Diagnosis(isPlant: true, plantName: "X", problem: "P", quickFix: "Q", causes: [], steps: [], recheckDays: 7, severity: "mild")
        let item = DoctorCase(number: 1, diagnosis: diagnosis, photo: nil, createdAt: now)
        XCTAssertNotEqual(item.statusText(now: now), T("doc.recheck.due"))
        let later = Calendar.current.date(byAdding: .day, value: 8, to: now) ?? now
        XCTAssertEqual(item.statusText(now: later), T("doc.recheck.due"))
        item.closedAt = now
        XCTAssertEqual(item.statusText(now: later), T("stamp.closed"))
    }

    // MARK: Giftangaben

    /// „giftig“ und „leicht giftig“ werden nie zu einem Satz vermischt; unbekannt wird nie zu „ungiftig“.
    func testToxicStatementsKeepLevelsApart() {
        let tox = Toxicity(humans: .mild, dogs: .toxic, cats: .toxic, note: "", source: "")
        let lines = Household.statements(tox, members: ["kids"])
        XCTAssertEqual(lines.map { $0.level }, [.toxic, .mild])
        XCTAssertEqual(lines.last?.text, T("tox.band.mild", T("tox.humans")))
        XCTAssertFalse(lines[0].text.contains(T("tox.humans")))
        XCTAssertEqual(tox.worst, .toxic)
        let partly = Toxicity(humans: .safe, dogs: .unknown, cats: .safe, note: "", source: "")
        XCTAssertEqual(partly.worst, .unknown)
        XCTAssertEqual(partly.shieldText, T("tox.level.unknown"))
        let mildPartly = Toxicity(humans: .mild, dogs: .unknown, cats: .safe, note: "", source: "")
        XCTAssertEqual(mildPartly.shieldText, T("tox.level.mild.partly"))
        XCTAssertEqual(Toxicity(humans: .safe, dogs: .safe, cats: .safe, note: "", source: "").worst, .safe)
    }

    /// Kopf des Profils: zählt nur, was den Haushalt betrifft, und verschweigt Unbekanntes nicht.
    @MainActor
    func testProfileCountsForHousehold() {
        func plant(_ number: Int, _ tox: Toxicity) -> Specimen {
            Specimen(number: number, analysis: PlantID(isPlant: true, commonName: "P\(number)", botanicalName: "", confidence: "high", toxicity: tox),
                     photo: nil, inGarden: true)
        }
        let cat = plant(1, Toxicity(humans: .safe, dogs: .safe, cats: .toxic, note: "", source: ""))
        let unclear = plant(2, .unknown)
        let safe = plant(3, Toxicity(humans: .safe, dogs: .safe, cats: .safe, note: "", source: ""))
        let check = HouseholdCheck(garden: [safe, unclear, cat], members: ["cat"])
        XCTAssertEqual(check.title, TN("profile.toxic", 1, 1))
        XCTAssertEqual(check.plants.map(\.number), [1, 2])
        XCTAssertEqual(HouseholdCheck(garden: [safe, unclear], members: ["cat"]).title, TN("profile.unknown", 1, 1))
        XCTAssertEqual(HouseholdCheck(garden: [safe], members: ["cat"]).title, T("profile.clear"))
        XCTAssertEqual(HouseholdCheck(garden: [cat], members: ["none"]).title, T("q.household.title"))
    }

    /// Eine Bestimmung per Foto ist nie „sicher“ und in keiner Sprache „ungiftig“ für Unbekanntes.
    func testCertaintyIsNeverAbsolute() throws {
        for code in PlantLanguage.options.map(\.id) {
            let bundle = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)))
            func text(_ key: String) -> String { bundle.localizedString(forKey: key, value: nil, table: nil) }
            XCTAssertFalse(["sicher", "certain", "sûr", "segura", "sicura", "certa", "zeker", "pewne"].contains(text("conf.high")), code)
            XCTAssertNotEqual(text("tox.level.unknown"), text("tox.level.safe"), code)
        }
    }

    // MARK: Aufnahme und Bezahlseite

    /// Höchstens vier Fotos, eines nach dem anderen; die eigene Aufnahme-Seite ist für beide Abläufe gesetzt.
    @MainActor
    func testPhotoSlots() {
        XCTAssertEqual(PhotoSlots.next(shots: 0, slots: 4), 0)
        XCTAssertEqual(PhotoSlots.next(shots: 3, slots: 4), 3)
        XCTAssertNil(PhotoSlots.next(shots: 4, slots: 4))
        XCTAssertNotNil(AppRecipe.scanConfig(answers: OnboardingAnswers()).capturePage)
        XCTAssertNotNil(AppRecipe.doctorConfig(answers: OnboardingAnswers()).capturePage)
    }

    /// Zeitraum, Verlängerung und Kündigung stehen in jeder Sprache da, dazu Wiederherstellen, Bedingungen und Datenschutz.
    func testPaywallTextsInEveryLanguage() throws {
        let keys = ["paywall.per.year", "paywall.per.month", "paywall.link.restore", "paywall.link.terms", "core.paywall.privacy",
                    "core.paywall.fine.trialDate", "core.paywall.fine.plain", "core.paywall.cta.then", "core.paywall.cta.price"]
        for code in PlantLanguage.options.map(\.id) {
            let bundle = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)))
            for key in keys where !key.hasPrefix("core.") || AppRecipe.config.texts[String(key.dropFirst(5))] != nil {
                let text = bundle.localizedString(forKey: key, value: nil, table: nil)
                XCTAssertNotEqual(text, key, code)
                XCTAssertFalse(text.isEmpty, "\(code) \(key)")
            }
        }
    }

    /// P7: Ohne Düngebedarf nie „seit … fällig“, sondern „kein Dünger nötig“; im Winter steht, ab wann es weitergeht.
    func testFertilizeLabelWithoutNeed() {
        let calendar = Calendar.current
        let now = calendar.date(from: DateComponents(year: 2026, month: 9, day: 20, hour: 10))!
        let anchor = calendar.date(byAdding: .day, value: -30, to: now)!
        XCTAssertEqual(Watering.fertilizeLabel(anchor: anchor, everyDays: 0, winterPause: true, now: now), T("fertilize.none"))
        XCTAssertEqual(Watering.fertilizeLabel(anchor: anchor, everyDays: 14, winterPause: false, now: now), T("water.overdue", 16))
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
        XCTAssertEqual(Watering.daysUntilDue(plant), plant.waterEveryDays)
        // Fehlgriff zurücknehmen: Die Pflanze ist wieder heute fällig, der ältere Verlauf bleibt.
        let entries = plant.careLog.count
        Watering.undoLast(.water, plant)
        XCTAssertEqual(plant.careLog.count, entries - 1)
        XCTAssertEqual(Watering.dueToday(plants).map(\.number), [plant.number])
        // Farn ohne Düngebedarf (P7).
        XCTAssertTrue(plants.contains { $0.inGarden && $0.fertilizeEveryDays == 0 })
    }

    /// Beispielfälle: der kranke Fensterblatt-Fall ist der neueste offene, jeder Fall hat ein eigenes Foto und vorsichtige Texte.
    @MainActor
    func testDemoCasesMatchTheirPhotos() throws {
        let container = try ModelContainer(for: Specimen.self, DoctorCase.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        DemoGarden.seed(context: context)
        let cases = try context.fetch(FetchDescriptor<DoctorCase>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)]))
        XCTAssertEqual(cases.map(\.number), [7, 6, 5])
        XCTAssertEqual(cases.map(\.isOpen), [true, true, false])
        XCTAssertEqual(Set(cases.compactMap(\.photo)).count, 3)
        XCTAssertTrue(cases.allSatisfy { !$0.isRecheckDue() })
        // Nur das Fensterblatt hat schon ein Kontrollfoto; jeder Fall zeigt, wo der Schaden sitzt.
        XCTAssertEqual(cases.map(\.followUps.count), [1, 0, 0])
        XCTAssertTrue(cases.allSatisfy { $0.diagnosis?.spot?.checked != nil })
        for item in cases {
            let diagnosis = try XCTUnwrap(item.diagnosis)
            XCTAssertFalse(([diagnosis.problem, diagnosis.quickFix, diagnosis.plantName] + diagnosis.causes.map(\.title)).contains { $0.hasPrefix("demo.") })
        }
        XCTAssertEqual(cases.first?.headline, T("demo.case.progress"))
        // Dieselbe Diagnose im Ergebnis und im gespeicherten Fall.
        let result = try JSONDecoder().decode(Diagnosis.self, from: demoData())
        XCTAssertEqual(result.steps.count, 4)
        XCTAssertEqual(result.spot, cases.first?.diagnosis?.spot)
    }

    /// Dieselbe Pflanze im Verlauf: gesund, krank, erholt; Start und Garten zeigen das neueste Foto, das Herbar das erste.
    @MainActor
    func testPhotoHistoryKeepsFirstAndShowsLatest() throws {
        let container = try ModelContainer(for: Specimen.self, DoctorCase.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        DemoGarden.seed(context: context)
        let plants = try context.fetch(FetchDescriptor<Specimen>(sortBy: [SortDescriptor(\.number)]))
        let plant = try XCTUnwrap(plants.first)
        let first = plant.photo
        XCTAssertEqual(plant.photoHistory.count, 3)
        XCTAssertEqual(plant.photoHistory.map(\.date), plant.photoHistory.map(\.date).sorted())
        XCTAssertEqual(plant.currentPhoto, DemoGarden.photo("garden-0-spaeter"))
        plant.laterPhotos.append(FollowUp(date: .now, photo: Data([1, 2, 3])))
        XCTAssertEqual(plant.currentPhoto, Data([1, 2, 3]))
        plant.laterPhotos.removeAll()
        XCTAssertEqual(plant.currentPhoto, first)
        XCTAssertEqual(plants[1].photoHistory.count, 1)
    }

    /// Markierung: nur brauchbare Angaben zählen, gesunde Pflanzen haben keine, ältere Antworten ohne Feld bleiben lesbar.
    func testDamageSpotIsChecked() throws {
        func spot(_ json: String, severity: String = "mild") throws -> DamageSpot? {
            let text = #"{"is_plant": true, "causes": [], "severity": "\#(severity)"\#(json)}"#
            return try JSONDecoder().decode(Diagnosis.self, from: Data(text.utf8)).spot
        }
        XCTAssertNil(try spot(""))
        XCTAssertNil(try spot(#", "spot": {"x": 0, "y": 0, "r": 0}"#))
        XCTAssertNil(try spot(#", "spot": {"x": 420, "y": 300, "r": 0.1}"#))
        XCTAssertNil(try spot(#", "spot": {"x": 0.5, "y": 0.5, "r": 0.1}"#, severity: "healthy"))
        XCTAssertEqual(try spot(#", "spot": {"x": 0.5, "y": 0.5, "r": 0.8}"#), DamageSpot(x: 0.5, y: 0.5, r: 0.3))
    }

    /// Ausschnitt: füllt die Fläche immer ganz und rückt die markierte Stelle hinein.
    func testPhotoFitFillsAndShowsFocus() {
        let box = CGSize(width: 194, height: 380), image = CGSize(width: 1024, height: 1365)
        for focus in [nil, CGPoint(x: 0.86, y: 0.38), CGPoint(x: 0, y: 1)] {
            let rect = PhotoFit.rect(image: image, in: box, focus: focus)
            XCTAssertLessThanOrEqual(rect.minX, 0.01)
            XCTAssertLessThanOrEqual(rect.minY, 0.01)
            XCTAssertGreaterThanOrEqual(rect.maxX, box.width - 0.01)
            XCTAssertGreaterThanOrEqual(rect.maxY, box.height - 0.01)
        }
        let rect = PhotoFit.rect(image: image, in: box, focus: CGPoint(x: 0.86, y: 0.38))
        XCTAssertTrue((0...box.width).contains(rect.minX + 0.86 * rect.width))
    }

    /// Auf jeder Kachel steht, in wie vielen Tagen gegossen wird; weit weg steht das Datum.
    func testDueLabelCountsDays() {
        let now = Date.now
        func label(_ days: Int) -> String { Watering.dueLabel(lastWatered: now, everyDays: days, now: now) }
        XCTAssertEqual(label(1), T("water.tomorrow"))
        XCTAssertEqual(label(3), T("water.in", 3))
        XCTAssertEqual(label(13), T("water.in", 13))
        XCTAssertNotEqual(label(14), T("water.in", 14))
    }

    /// Beispiel-Diagnose nennt die Fingerprobe nur einmal.
    func testDemoStepsMentionFingerTestOnce() throws {
        let diagnosis = try JSONDecoder().decode(Diagnosis.self, from: demoData())
        XCTAssertEqual(diagnosis.steps.filter { $0.contains("Fingerprobe") }.count, 1)
    }

    // MARK: Abschlussprüfung 24.12.2026

    /// Sicherheit: Bei unsicherer Bestimmung steht nirgends „ungiftig“; Warnungen bleiben.
    func testUncertainPlantIsNeverShownAsSafe() {
        let tox = Toxicity(humans: .safe, dogs: .toxic, cats: .safe, note: "", source: "")
        for level in ["medium", "low"] {
            let unsure = PlantID(isPlant: true, commonName: "X", botanicalName: "", confidence: level, toxicity: tox)
            XCTAssertEqual(unsure.shownToxicity.humans, .unknown)
            XCTAssertEqual(unsure.shownToxicity.cats, .unknown)
            XCTAssertEqual(unsure.shownToxicity.dogs, .toxic)
            XCTAssertTrue(unsure.withholdsSafe)
            XCTAssertTrue(unsure.asksForMorePhotos, "Auch ohne genannten Teil wird nach einem Foto gefragt")
        }
        let sure = PlantID(isPlant: true, commonName: "X", botanicalName: "", confidence: "high", toxicity: tox)
        XCTAssertEqual(sure.shownToxicity, tox)
        XCTAssertFalse(sure.withholdsSafe)
    }

    /// „In meinen Garten“ ist kein Gießen: kein Eintrag, aber der Plan beginnt an diesem Tag.
    @MainActor
    func testAddingToGardenIsNotWatering() throws {
        let analysis = try JSONDecoder().decode(PlantID.self, from: demoData())
        // Fester Sommertag: Im Winter rechnet die App mit größeren Abständen (testWateringIntervalInWinter).
        let start = Calendar.current.date(from: DateComponents(year: 2026, month: 6, day: 10, hour: 10))!
        let specimen = Specimen(number: 1, analysis: analysis, photo: nil, inGarden: true, createdAt: start)
        XCTAssertNil(specimen.lastWatered)
        XCTAssertTrue(specimen.careLog.isEmpty)
        XCTAssertEqual(Watering.daysUntilDue(specimen, now: start, region: "AT"), 7)
        XCTAssertFalse(Watering.wateredToday(specimen, now: start), "Nichts gegossen, also nicht „gegossen“")
        // Lange nur im Herbar, dann wieder im Garten: nicht „seit 90 Tagen fällig“.
        Watering.markWatered(specimen, at: start)
        specimen.setInGarden(false)
        let later = Calendar.current.date(byAdding: .day, value: 90, to: start)!
        specimen.setInGarden(true, at: later)
        XCTAssertEqual(Watering.daysUntilDue(specimen, now: later, region: "AT"), 7)
        // Kurz herausgenommen: Der letzte Gießtag zählt weiter.
        let other = Specimen(number: 2, analysis: analysis, photo: nil, inGarden: true, createdAt: start)
        Watering.markWatered(other, at: start)
        other.setInGarden(false)
        let soon = Calendar.current.date(byAdding: .day, value: 2, to: start)!
        other.setInGarden(true, at: soon)
        XCTAssertEqual(Watering.daysUntilDue(other, now: soon, region: "AT"), 5)
    }

    /// Gieß- und Düngeabstand lassen sich ganz abschalten, obwohl die KI einen vorschlägt.
    func testPlanCanBeSwitchedOff() throws {
        let analysis = try JSONDecoder().decode(PlantID.self, from: demoData())
        let specimen = Specimen(number: 1, analysis: analysis, photo: nil, inGarden: true)
        XCTAssertEqual(specimen.waterEveryDays, 7)
        specimen.waterEveryDaysOverride = -1
        specimen.fertilizeEveryDaysOverride = -1
        XCTAssertEqual(specimen.waterEveryDays, 0)
        XCTAssertEqual(specimen.fertilizeEveryDays, 0)
        XCTAssertEqual(Watering.dueLabel(for: specimen), T("water.noplan"))
        XCTAssertTrue(Watering.dueToday([specimen]).isEmpty)
    }

    /// Einzelne Einträge entfernen: Der jüngste verbleibende Tag gilt.
    @MainActor
    func testRemovingHistoryEntryRestoresPlan() throws {
        let analysis = try JSONDecoder().decode(PlantID.self, from: demoData())
        let specimen = Specimen(number: 1, analysis: analysis, photo: nil, inGarden: true)
        let old = Date(timeIntervalSince1970: 1_790_000_000)
        Watering.markFertilized(specimen, at: old)
        Watering.markFertilized(specimen, at: old.addingTimeInterval(86_400))
        Watering.markWatered(specimen, at: old)
        Watering.remove(try XCTUnwrap(specimen.careLog.first { $0.kind == .fertilize }), from: specimen)
        XCTAssertEqual(specimen.lastFertilized, old)
        XCTAssertEqual(specimen.lastWatered, old)
        Watering.undoLast(.water, specimen)
        XCTAssertNil(specimen.lastWatered)
    }

    /// Jedes Kontrollfoto bleibt erhalten; die nächste Nachkontrolle rückt weiter und wird erst dann fällig.
    func testFollowUpsAreKeptAndRecheckMoves() throws {
        let diagnosis = try JSONDecoder().decode(Diagnosis.self, from: demoData())
        let start = Date.now
        func day(_ n: Int) -> Date { Calendar.current.date(byAdding: .day, value: n, to: start)! }
        let item = DoctorCase(number: 1, diagnosis: diagnosis, photo: nil, createdAt: start)
        XCTAssertFalse(item.isRecheckDue(now: day(13)))
        XCTAssertTrue(item.isRecheckDue(now: day(14)))
        item.addFollowUp(photo: Data([1]), at: day(14))
        XCTAssertFalse(item.isRecheckDue(now: day(20)))
        item.addFollowUp(photo: Data([2]), at: day(28))
        XCTAssertEqual(item.followUps.map(\.photo), [Data([1]), Data([2])])
        XCTAssertTrue(item.isRecheckDue(now: day(42)))
        item.closedAt = day(42)
        XCTAssertFalse(item.isRecheckDue(now: day(50)))
        // Die Überschrift antwortet auf das neueste Foto: mit dem eigenen Satz, sonst mit dem Datum; nie weiter mit dem alten Problem.
        XCTAssertNotEqual(item.headline, diagnosis.problem)
        item.describeLatest("  Neuer Trieb ")
        XCTAssertEqual(item.headline, "Neuer Trieb")
        XCTAssertEqual(item.followUps.map(\.note), [nil, "Neuer Trieb"])
        item.describeLatest(" ")
        XCTAssertNil(item.followUps.last?.note)
        XCTAssertEqual(DoctorCase(number: 3, diagnosis: diagnosis, photo: nil).headline, diagnosis.problem)
        // Foto aus der ersten Fassung bleibt sichtbar.
        let old = DoctorCase(number: 2, diagnosis: diagnosis, photo: nil)
        old.followUpPhoto = Data([9])
        XCTAssertEqual(old.followUps.map(\.photo), [Data([9])])
    }

    /// P2: „Foto ergänzen“ geht einmal und nur, solange noch Platz für ein viertes Foto ist.
    func testAddPhotoRules() {
        XCTAssertTrue(ScanRound<PlantID>.canAdd(isExtra: false, photoCount: 1))
        XCTAssertTrue(ScanRound<PlantID>.canAdd(isExtra: false, photoCount: 3))
        XCTAssertFalse(ScanRound<PlantID>.canAdd(isExtra: false, photoCount: 4))
        XCTAssertFalse(ScanRound<PlantID>.canAdd(isExtra: true, photoCount: 2))
        XCTAssertFalse(ScanRound<PlantID>().isExtra)
        let extra = ScanRound<PlantID>(images: [], kept: (images: [], output: PlantID(isPlant: true, commonName: "X", botanicalName: "", confidence: "low")))
        XCTAssertTrue(extra.isExtra)
    }

    /// Einzahl, Mehrzahl und die polnische Form für 2–4.
    func testPluralForms() {
        XCTAssertEqual(PlantLanguage.pluralSuffix(1, language: "de"), ".one")
        XCTAssertEqual(PlantLanguage.pluralSuffix(2, language: "de"), "")
        XCTAssertEqual(PlantLanguage.pluralSuffix(0, language: "fr"), ".one")
        XCTAssertEqual(PlantLanguage.pluralSuffix(3, language: "pl"), ".few")
        XCTAssertEqual(PlantLanguage.pluralSuffix(13, language: "pl"), "")
        XCTAssertEqual(PlantLanguage.pluralSuffix(24, language: "pl"), ".few")
        XCTAssertEqual(TN("care.every", 1, 1), T("care.every.one"))
        XCTAssertEqual(TN("care.every", 3, 3), T("care.every", 3))
        for key in ["garden.summary.today", "garden.summary.day", "herbar.count", "result.water", "profile.toxic", "doc.more.causes", "start.today.more"] {
            XCTAssertNotEqual(T(key + ".one"), key + ".one", key)
        }
    }

    /// „Alle Daten löschen“ räumt auch die Einstellungen der App weg.
    func testEraseSettings() throws {
        let name = "BlattkundeTests.erase"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let keys = [Household.remindersKey, Household.reminderHourKey, Household.blockedKey, Household.wantedKey, Household.revisionKey]
        for key in keys { defaults.set(1, forKey: key) }
        Household.eraseSettings(defaults: defaults)
        for key in keys { XCTAssertNil(defaults.object(forKey: key), key) }
    }

    /// Die Mitteilung zum Gratis-Test kommt zwei Tage vor dem Ende: nie „morgen“, immer mit dem Weg zum Kündigen.
    func testTrialNotificationIsHonest() throws {
        for code in PlantLanguage.options.map(\.id) {
            let bundle = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)))
            let text = bundle.localizedString(forKey: "core.trial.notification", value: nil, table: nil)
            XCTAssertTrue(text.contains("24"), code)
            XCTAssertTrue(text.contains("iPhone"), code)
        }
    }

    /// Fehlt der Pflanzenname, steht nie eine Lücke in Überschrift oder Mitteilung.
    func testCaseWithoutPlantName() {
        let nameless = Diagnosis(isPlant: true, plantName: " ", problem: "", quickFix: "", causes: [], steps: [], recheckDays: 7, severity: "mild")
        XCTAssertEqual(nameless.shownName, T("plant.generic"))
    }

    /// Beispielgarten: Der Zitronenbaum ist für Hund und Katze giftig (ASPCA), die Lupine nie „ungiftig“.
    @MainActor
    func testDemoToxicity() {
        XCTAssertEqual(DemoGarden.toxicity(2).dogs, .toxic)
        XCTAssertEqual(DemoGarden.toxicity(2).cats, .toxic)
        XCTAssertEqual(DemoGarden.toxicity(3).humans, .unknown)
    }
}

import XCTest
@testable import Bauchgefuehl

/// Termin, Warnzeichen, Ende der Begleitung, Werkzeuge. Feste Zeitpunkte und Zeitzonen, damit nichts vom Tag des Laufs abhängt.
@MainActor
final class BegleitungTests: XCTestCase {
    private var defaults: UserDefaults!
    private let suite = "bauch.begleitung.tests"

    override func setUp() async throws {
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    private func calendar(_ zone: String) throws -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: zone))
        return calendar
    }

    private func date(_ calendar: Calendar, _ y: Int, _ m: Int, _ d: Int, _ h: Int = 12, _ min: Int = 0) throws -> Date {
        try XCTUnwrap(calendar.date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: min)))
    }

    private func item(_ name: String, _ status: String, risk: String = "none", question: String = "", yes: String? = nil, no: String? = nil) -> FoodItem {
        FoodItem(name: name, status: status, risk: risk, reason: "", saferOption: "", question: question, ifYes: yes ?? status, ifNo: no ?? status)
    }

    private func analysis(_ verdict: String, _ items: [FoodItem], dish: String = "Teller") -> FoodCheckAnalysis {
        FoodCheckAnalysis(isFood: true, photoKind: "dish", photoQuality: "good", dishName: dish, verdict: verdict, verdictReason: "",
                          confidence: "medium", labelText: "", items: items, caffeineMg: 0, containsAlcohol: false,
                          makeItSafe: [], checkYourself: [], goodForYou: [], note: "")
    }

    private func bundle(_ code: String) throws -> Bundle {
        try XCTUnwrap(Bundle(path: try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"), code)))
    }

    private func assertTranslated(_ keys: [String], file: StaticString = #filePath, line: UInt = #line) throws {
        for code in AppLanguage.supported {
            let table = try bundle(code)
            for key in keys {
                XCTAssertNotEqual(table.localizedString(forKey: key, value: nil, table: nil), key, "\(code): \(key)", file: file, line: line)
            }
        }
    }

    // MARK: Termin und Woche

    func testDueDayStaysTheSameInEveryTimeZone() throws {
        let berlin = try calendar("Europe/Berlin")
        // Gespeichert ist ein Kalendertag in der Zeitzone des iPhones; gelesen überall derselbe Tag.
        let stored = CalendarDay.string(try date(berlin, 2027, 4, 14, 0, 30), calendar: berlin)
        XCTAssertEqual(stored, "2027-04-14")
        for zone in ["Europe/Berlin", "America/Los_Angeles", "Asia/Tokyo", "Pacific/Auckland"] {
            let local = try calendar(zone)
            let due = try XCTUnwrap(CalendarDay.date(stored, calendar: local))
            XCTAssertEqual(local.dateComponents([.year, .month, .day], from: due), DateComponents(year: 2027, month: 4, day: 14), zone)
            let now = try date(local, 2026, 12, 22, 23, 30)
            XCTAssertEqual(Pregnancy.daysUntilDue(due, now: now, calendar: local), 113, zone)
            let progress = Pregnancy.progress(due: due, now: now, calendar: local)
            XCTAssertEqual("\(progress.week)+\(progress.day)", "23+6", zone)
        }
    }

    func testWeekChangesAtMidnightAlsoWhenTheClocksChange() throws {
        let berlin = try calendar("Europe/Berlin")
        let due = try date(berlin, 2026, 8, 1, 0)
        // 28./29. März 2026: Umstellung auf Sommerzeit (Tag mit 23 Stunden).
        let before = Pregnancy.gestationalDays(due: due, now: try date(berlin, 2026, 3, 28, 23, 59), calendar: berlin)
        let after = Pregnancy.gestationalDays(due: due, now: try date(berlin, 2026, 3, 29, 0, 1), calendar: berlin)
        let next = Pregnancy.gestationalDays(due: due, now: try date(berlin, 2026, 3, 30, 0, 1), calendar: berlin)
        XCTAssertEqual(after - before, 1)
        XCTAssertEqual(next - after, 1)
        // 25. Oktober: Tag mit 25 Stunden.
        let autumn = try date(berlin, 2027, 2, 1, 0)
        XCTAssertEqual(Pregnancy.gestationalDays(due: autumn, now: try date(berlin, 2026, 10, 26, 0, 1), calendar: berlin)
                       - Pregnancy.gestationalDays(due: autumn, now: try date(berlin, 2026, 10, 25, 0, 1), calendar: berlin), 1)
    }

    func testFourWaysLeadToTheSameDueDate() throws {
        let berlin = try calendar("Europe/Berlin")
        let now = try date(berlin, 2026, 12, 22, 9)
        func day(_ input: DueInput) throws -> String {
            CalendarDay.string(try XCTUnwrap(input.due(now: now, calendar: berlin)), calendar: berlin)
        }
        XCTAssertEqual(try day(.dueDate(try date(berlin, 2027, 4, 14, 18))), "2027-04-14")
        // Naegele: erster Tag der letzten Periode + 280 Tage.
        XCTAssertEqual(try day(.lastPeriod(try date(berlin, 2026, 7, 8), cycle: 28)), "2027-04-14")
        XCTAssertEqual(try day(.lastPeriod(try date(berlin, 2026, 7, 8), cycle: 32)), "2027-04-18", "längerer Zyklus: später")
        XCTAssertEqual(try day(.week(23, 6)), "2027-04-14")
        // Tag-5-Embryo: Transfer + 261 Tage.
        XCTAssertEqual(try day(.transfer(try date(berlin, 2026, 7, 27), embryoDay: 5)), "2027-04-14")
        XCTAssertEqual(try day(.transfer(try date(berlin, 2026, 7, 25), embryoDay: 3)), "2027-04-14")
    }

    func testImplausibleDatesAreRefused() throws {
        let berlin = try calendar("Europe/Berlin")
        let now = try date(berlin, 2026, 12, 22)
        func ok(_ days: Int) throws -> Bool {
            DueInput.isPlausible(due: try XCTUnwrap(berlin.date(byAdding: .day, value: days, to: now)), now: now, calendar: berlin)
        }
        XCTAssertTrue(try ok(280))
        XCTAssertFalse(try ok(281), "noch nicht schwanger")
        XCTAssertTrue(try ok(-20), "42+6")
        XCTAssertFalse(try ok(-21))
    }

    func testAfterTheDueDateTheAppKeepsCountingAndAsksGently() throws {
        let berlin = try calendar("Europe/Berlin")
        let due = try date(berlin, 2026, 12, 10)
        func now(_ day: Int) throws -> Date { try date(berlin, 2026, 12, day) }
        XCTAssertEqual(Pregnancy.countdown(due, now: try now(9), calendar: berlin), T("home.daysleft.one"))
        XCTAssertEqual(Pregnancy.countdown(due, now: try now(10), calendar: berlin), T("home.duetoday"))
        XCTAssertEqual(Pregnancy.countdown(due, now: try now(11), calendar: berlin), T("home.daysover.one"))
        XCTAssertEqual(Pregnancy.countdown(due, now: try now(15), calendar: berlin), T("home.daysover", 5))
        let progress = Pregnancy.progress(due: due, now: try now(15), calendar: berlin)
        XCTAssertEqual("\(progress.week)+\(progress.day)", "40+5")
        XCTAssertFalse(Pregnancy.asksHowToContinue(due: due, now: try now(23), calendar: berlin))
        XCTAssertTrue(Pregnancy.asksHowToContinue(due: due, now: try now(24), calendar: berlin))
    }

    func testOldDueDateIsCarriedOver() throws {
        let berlin = try calendar("Europe/Berlin")
        let old = try date(berlin, 2027, 4, 14, 0)
        defaults.set(old.timeIntervalSince1970, forKey: Pregnancy.legacyDueKey)
        Pregnancy.migrate(defaults, calendar: berlin)
        XCTAssertEqual(defaults.string(forKey: Pregnancy.dueDayKey), "2027-04-14")
        XCTAssertNil(defaults.object(forKey: Pregnancy.legacyDueKey))
        // Ein zweiter Start ändert nichts mehr.
        Pregnancy.migrate(defaults, calendar: berlin)
        XCTAssertEqual(defaults.string(forKey: Pregnancy.dueDayKey), "2027-04-14")
    }

    // MARK: Ende der Begleitung

    func testEndingRemovesDueDateAndReminderButKeepsEntries() throws {
        Pregnancy.setDue(try XCTUnwrap(DueInput.week(30, 0).due()), defaults: defaults)
        defaults.set(true, forKey: SupplementLog.reminderKey)
        defaults.set("us1", forKey: CareStep.doneKey)
        SupplementLog.toggle(defaults: defaults)
        PregnancyPhase.close(.loss, defaults: defaults)
        XCTAssertEqual(PregnancyPhase.current(defaults), .loss)
        XCTAssertTrue(PregnancyPhase.current(defaults).isClosed)
        XCTAssertNil(Pregnancy.storedDue(defaults), "ohne Termin zeigt die App keine Woche mehr")
        XCTAssertFalse(defaults.bool(forKey: SupplementLog.reminderKey))
        XCTAssertEqual(SupplementLog.days(defaults).count, 1, "Einträge bleiben")
        // Nur auf Wunsch geht es neu los, ohne alte Haken.
        PregnancyPhase.start(due: try XCTUnwrap(DueInput.week(6, 0).due()), defaults: defaults)
        XCTAssertEqual(PregnancyPhase.current(defaults), .active)
        XCTAssertNotNil(Pregnancy.storedDue(defaults))
        XCTAssertNil(defaults.string(forKey: CareStep.doneKey))
    }

    func testOnlyOwnRemindersAreRemoved() {
        XCTAssertTrue(OwnReminders.isOwn(SupplementLog.reminderID))
        XCTAssertTrue(OwnReminders.isOwn(AppointmentReminder.prefix + UUID().uuidString))
        XCTAssertFalse(OwnReminders.isOwn("core.trial"), "die zugesagte Erinnerung an das Ende des Gratis-Tests bleibt")
    }

    func testClosingTextsExistAndNeverMentionABabyAfterLoss() throws {
        try assertTranslated(["closing.born.title", "closing.born.body", "closing.loss.title", "closing.loss.body",
                              "support.midwife", "support.practice", "support.talk", "support.postnatal", "support.mood", "support.leave.de", "support.phone.de"])
        for (code, word) in [("de", "Baby"), ("en", "baby"), ("fr", "bébé"), ("es", "bebé"), ("it", "bambino"), ("pt", "bebé"), ("nl", "baby"), ("pl", "dzieck")] {
            let table = try bundle(code)
            for key in ["closing.loss.title", "closing.loss.body", "support.midwife", "support.practice", "support.talk"] + Warning.afterwards.map({ "urgent.after.\($0)" }) {
                XCTAssertFalse(table.localizedString(forKey: key, value: nil, table: nil).lowercased().contains(word.lowercased()), "\(code): \(key)")
            }
        }
    }

    // MARK: Warnzeichen

    func testWarningSignsInEveryLanguage() throws {
        XCTAssertTrue(["bleeding", "fluid", "movement", "headache", "fever"].allSatisfy(Warning.callNow.contains))
        XCTAssertFalse(Warning.afterwards.contains("movement"))
        try assertTranslated(Warning.callNow.map { "urgent.call.\($0)" } + Warning.emergency.map { "urgent.sos.\($0)" }
                             + Warning.afterwards.map { "urgent.after.\($0)" })
    }

    func testEmergencyNumberByCountry() {
        XCTAssertEqual(Warning.emergencyNumber(region: "DE"), "112")
        XCTAssertEqual(Warning.emergencyNumber(region: "us"), "911")
        XCTAssertEqual(Warning.emergencyNumber(region: "GB"), "999")
        XCTAssertNil(Warning.emergencyNumber(region: "ZZ"), "unbekannt: keine erfundene Nummer")
    }

    func testPhoneNumberIsReadAsTyped() {
        XCTAssertEqual(Warning.telURL("030 / 123-45")?.absoluteString, "tel:03012345")
        XCTAssertEqual(Warning.telURL("+49 (30) 12345")?.absoluteString, "tel:+493012345")
        XCTAssertNil(Warning.telURL("Hebamme"))
        XCTAssertNil(Warning.telURL(""))
    }

    func testMeasuresCatchTypingErrorsOnly() {
        XCTAssertEqual(MeasureRules.number(" 64,8 "), 64.8)
        XCTAssertTrue(MeasureRules.isPlausible(.weight, value: 64.8))
        XCTAssertFalse(MeasureRules.isPlausible(.weight, value: 648))
        XCTAssertTrue(MeasureRules.isPlausible(.bloodPressure, value: 180, value2: 115), "ein hoher Wert muss sich eintragen lassen")
        XCTAssertFalse(MeasureRules.isPlausible(.bloodPressure, value: 80, value2: 120), "vertauscht")
        XCTAssertTrue(MeasureRules.isPlausible(.glucose, value: 5.1, unit: "mmol/l"))
        XCTAssertFalse(MeasureRules.isPlausible(.glucose, value: 5.1, unit: "mg/dl"))
    }

    func testContractionAdviceBeforeWeek37() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        func wave(_ minutesAgo: Double, _ seconds: Double) -> Contraction {
            let start = now.addingTimeInterval(-minutesAgo * 60)
            return Contraction(start: start, end: start.addingTimeInterval(seconds))
        }
        let four = [50.0, 35, 20, 5].map { wave($0, 40) }
        XCTAssertEqual(ContractionMath.advice(four, week: 32, now: now), .early)
        XCTAssertEqual(ContractionMath.advice(four, week: 38, now: now), .none)
        XCTAssertEqual(ContractionMath.advice(Array(four.prefix(3)), week: 32, now: now), .none)
        let dense = [18.0, 15, 12, 9, 6, 3].map { wave($0, 50) }
        XCTAssertEqual(ContractionMath.advice(dense, week: 39, now: now), .call, "sehr dicht: nicht erst eine Stunde warten")
    }

    // MARK: Nie falsches Grün

    func testStricterOverallVerdictStays() {
        let strict = analysis("avoid", [item("Nudeln", "ok")])
        XCTAssertEqual(SafetyRules.finalVerdict(strict), .avoid)
        XCTAssertEqual(SafetyRules.finalVerdict(strict, answers: ["Nudeln": true]), .avoid, "eine Antwort hebt das strengere Gesamturteil nicht auf")
    }

    func testDishFromTheTableAddsItsQuestion() throws {
        let dish = analysis("ok", [item("Kakao", "ok")], dish: "Tiramisu")
        XCTAssertEqual(SafetyRules.finalVerdict(dish), .caution)
        XCTAssertEqual(try XCTUnwrap(SafetyRules.openQuestion(dish)).item.name, "Tiramisu")
        XCTAssertEqual(SafetyRules.finalVerdict(dish, answers: ["Tiramisu": true]), .caution, "nach dem Ei kommt der Alkohol")
        XCTAssertEqual(SafetyRules.finalVerdict(dish, answers: ["Tiramisu": true, "Tiramisu|boozy": true]), .ok)
        XCTAssertEqual(SafetyRules.finalVerdict(dish, answers: ["Tiramisu": false]), .avoid)
    }

    func testAlcoholInEveryLanguageButNotVinegar() {
        for name in ["Rotwein", "red wine", "vin blanc", "vino tinto", "birra", "vinho tinto", "rode wijn", "czerwone wino"] {
            XCTAssertEqual(SafetyRules.baseVerdict(item(name, "ok")), .avoid, name)
        }
        for name in ["Rotweinessig", "vinaigre de vin", "vinagre de vino", "aceto di vino", "ocet winny", "Weintrauben"] {
            XCTAssertEqual(SafetyRules.baseVerdict(item(name, "ok")), .ok, name)
        }
    }

    func testTableWorksInEveryLanguage() {
        let examples: [(String, String)] = [
            ("saumon fumé", "smokedsalmon"), ("jambon cru", "rawham"), ("œuf mollet", "softegg"),
            ("jamón serrano", "rawham"), ("hígado encebollado", "liver"), ("salmón ahumado", "smokedsalmon"),
            ("salmone affumicato", "smokedsalmon"), ("fegato alla veneziana", "liver"),
            ("salmão fumado", "smokedsalmon"), ("ovo escalfado", "softegg"),
            ("gerookte zalm", "smokedsalmon"), ("leverworst", "liver"),
            ("łosoś wędzony", "smokedsalmon"), ("wątróbka drobiowa", "liver")
        ]
        for (name, id) in examples { XCTAssertEqual(Lexicon.match(name)?.id, id, name) }
        XCTAssertNil(Lexicon.match("pâtes au beurre").flatMap { $0.verdict == .ok ? nil : $0 }, "Nudeln sind keine Leberpastete")
        // Jeder strenge Eintrag hat Stichwörter für alle sechs Sprachen (oder ist überall gleich geschrieben).
        for entry in Lexicon.entries where entry.verdict != .ok && !LexiconWords.international.contains(entry.id) {
            XCTAssertGreaterThanOrEqual(LexiconWords.extra[entry.id]?.count ?? 0, 3, entry.id)
        }
        XCTAssertTrue(LexiconWords.extra.keys.allSatisfy { id in Lexicon.entries.contains { $0.id == id } })
    }

    func testDemoIsNeverSaved() {
        XCTAssertFalse(FoodResultView.canSave(isDemo: true, isScreenshot: false))
        XCTAssertTrue(FoodResultView.canSave(isDemo: false, isScreenshot: false))
    }

    // MARK: Ergebnis (D4)

    func testHeadlineSaysWhatItDependsOn() throws {
        let mince = item("Hackfleisch", "caution", risk: "toxoplasma", question: "innen nicht mehr rosa?", yes: "ok", no: "avoid")
        let result = analysis("caution", [mince])
        XCTAssertEqual(ResultHeadline.key(result, verdict: .caution), "act.wait")
        XCTAssertEqual(ResultHeadline.line(name: "Hackfleisch", question: "innen nicht mehr rosa?"), "Hackfleisch: innen nicht mehr rosa?")
        XCTAssertEqual(ResultHeadline.line(name: "Ei", question: "Ist das Ei durch?"), "Ist das Ei durch?")
        XCTAssertEqual(ResultHeadline.key(result, verdict: .ok), "verdict.ok")
        XCTAssertEqual(ResultHeadline.key(analysis("caution", [item("Camembert", "caution")]), verdict: .caution), "act.wait")
        XCTAssertEqual(ResultHeadline.key(analysis("caution", [item("Etwas", "caution")]), verdict: .caution), "act.wait")
        XCTAssertEqual(try bundle("de").localizedString(forKey: "act.wait", value: nil, table: nil), "Noch nicht essen")
        // Nur wo nichts mehr offen ist, darf die Menge in der Überschrift stehen.
        XCTAssertEqual(ResultHeadline.key(analysis("caution", [item("Thunfisch aus der Dose", "ok")]), verdict: .caution), "act.little")
        XCTAssertEqual(ResultHeadline.key(analysis("caution", [item("Camembert", "ok"), item("Thunfisch aus der Dose", "ok")]), verdict: .caution), "act.wait")
        try assertTranslated(ResultHeadline.all.map { "act.\($0)" })
        XCTAssertTrue(Set(ResultHeadline.byEntry.values).union(ResultHeadline.byRisk.values).isSubset(of: ResultHeadline.all))
        XCTAssertTrue(ResultHeadline.byEntry.keys.allSatisfy { id in Lexicon.entries.contains { $0.id == id } })
    }

    // MARK: Größe und Gewicht

    func testGrowthMatchesThePublishedFormulas() {
        XCTAssertEqual(Growth.crownRumpMm(day: 84), 54, accuracy: 0.5)
        XCTAssertEqual(Growth.crownHeelCm(week: 16), 16)
        XCTAssertEqual(Growth.crownHeelCm(week: 40), 50)
        XCTAssertEqual(Growth.weightG(week: 20), 331, accuracy: 1)
        XCTAssertEqual(Growth.weightG(week: 28), 1210, accuracy: 1)
        XCTAssertEqual(Growth.weightG(week: 40), 3619, accuracy: 2)
        XCTAssertEqual(Growth.rounded(567), 570)
        XCTAssertEqual(WeekInfo.info(for: 23).lengthText, T("unit.cm", 29))
        XCTAssertEqual(WeekInfo.info(for: 42).weightG, WeekInfo.info(for: 40).weightG, "nach dem Termin wird nicht weitergerechnet")
    }

    // MARK: Bauchlinie

    func testBellyGrowsEveryDay() {
        XCTAssertEqual(Growing.share(week: 4), 0)
        XCTAssertEqual(Growing.share(week: 40), 1)
        XCTAssertEqual(Growing.share(week: 42), 1, "nach dem Termin wächst das Bild nicht weiter")
        XCTAssertEqual(Growing.share(week: 1), 0)
        XCTAssertLessThan(Growing.share(week: 23, day: 0), Growing.share(week: 23, day: 1))
        var last: CGFloat = 0
        for week in 5...40 {
            let share = Growing.share(week: Double(week))
            let line = BellyLine(girth: share, apexY: 300, unit: 4, unitX: nil)
            XCTAssertGreaterThan(line.apex.x, last, "Woche \(week)")
            XCTAssertGreaterThan(Fruit.diameter(girth: share, unit: 4), 0)
            last = line.apex.x
        }
    }

    /// Jede Woche hat ihre Zeichnung, und sie bleibt im Bauch.
    func testFruitOfEveryWeekStaysInsideTheBelly() throws {
        for week in 4...40 {
            let share = Growing.share(week: Double(week))
            let line = BellyLine(girth: share, apexY: 300, unit: 4.3, unitX: nil)
            let size = Fruit.diameter(girth: share, unit: 4.3)
            XCTAssertGreaterThan(line.apex.x - size - 5 * 4.3, 0, "Woche \(week)")
        }
        // Kein Teil einer Zeichnung geht beim Lesen verloren.
        let parts = FruitPaths.text.split(separator: "\n").filter { !$0.hasPrefix("#") }.count
        XCTAssertEqual(Fruit.all.values.reduce(0) { $0 + $1.count }, parts)
        for info in WeekInfo.all {
            let layers = try XCTUnwrap(Fruit.all[info.sizeKey], info.sizeKey)
            for layer in layers {
                XCTAssertFalse(layer.path.isEmpty, info.sizeKey)
                XCTAssertTrue(CGRect(x: 0, y: 0, width: 100, height: 100).contains(layer.path.boundingRect), info.sizeKey)
            }
        }
        XCTAssertFalse(BellyLine(girth: 0.5, apexY: 300, unit: 4).path(in: CGRect(x: 0, y: 0, width: 393, height: 600)).isEmpty)
    }

    // MARK: Vorsorge

    func testCareStepsNeverClaimSomethingWasDone() throws {
        let first = try XCTUnwrap(CareStep.all.first { $0.id == "us1" })
        XCTAssertEqual(first.weeks, 8...11)
        XCTAssertEqual(first.state(week: 7, done: []), .upcoming)
        XCTAssertEqual(first.state(week: 11, done: []), .now)
        XCTAssertEqual(first.state(week: 12, done: []), .past, "vorbei heißt nicht erledigt")
        XCTAssertEqual(first.state(week: 12, done: ["us1"]), .done)
        XCTAssertEqual(first.state(week: nil, done: []), .upcoming)
        XCTAssertEqual(CareStep.toggled("us1", in: "glucose"), "glucose,us1")
        XCTAssertEqual(CareStep.toggled("us1", in: "glucose,us1"), "glucose")
        XCTAssertEqual(WeekInfo.milestone(for: 28)?.id, "us3", "die Untersuchung geht dem Meilenstein vor")
        try assertTranslated(CareStep.all.map { "ms.\($0.id)" })
    }

    // MARK: Erinnerungen

    func testAppointmentReminderTimes() throws {
        let berlin = try calendar("Europe/Berlin")
        let visit = try date(berlin, 2027, 1, 12, 9, 30)
        XCTAssertEqual(AppointmentReminder.fireDate(for: visit, now: try date(berlin, 2027, 1, 5), calendar: berlin), try date(berlin, 2027, 1, 11, 18))
        // Vorabend vorbei: zwei Stunden vorher, mit „Heute“ statt „Morgen“.
        let late = try XCTUnwrap(AppointmentReminder.fireDate(for: visit, now: try date(berlin, 2027, 1, 11, 20), calendar: berlin))
        XCTAssertEqual(late, try date(berlin, 2027, 1, 12, 7, 30))
        XCTAssertNil(AppointmentReminder.fireDate(for: visit, now: try date(berlin, 2027, 1, 12, 8), calendar: berlin))
        let time = ClockText.time(visit, calendar: berlin)
        XCTAssertEqual(AppointmentReminder.body(for: visit, fire: late, calendar: berlin), T("appt.reminder.today", time))
        XCTAssertEqual(AppointmentReminder.body(for: visit, fire: try date(berlin, 2027, 1, 11, 18), calendar: berlin), T("appt.reminder.body", time))
    }

    func testAppointmentDistanceInWords() throws {
        let berlin = try calendar("Europe/Berlin")
        let now = try date(berlin, 2027, 1, 11, 23)
        XCTAssertEqual(AppointmentText.days(until: try date(berlin, 2027, 1, 11, 23, 30), now: now, calendar: berlin), T("home.next.today"))
        XCTAssertEqual(AppointmentText.days(until: try date(berlin, 2027, 1, 12, 7), now: now, calendar: berlin), T("home.next.tomorrow"))
        XCTAssertEqual(AppointmentText.days(until: try date(berlin, 2027, 1, 14, 7), now: now, calendar: berlin), T("home.next.in", 3))
    }

    // MARK: Werkzeuge (D3, D5)

    func testContractionsComeFirstFromWeek36() throws {
        XCTAssertFalse(Tool.putsContractionsFirst(week: 35))
        XCTAssertTrue(Tool.putsContractionsFirst(week: 36))
        XCTAssertFalse(Tool.putsContractionsFirst(week: nil))
        let now = try XCTUnwrap(ToolsView.groups.first).tools
        XCTAssertEqual(ToolsView.ordered(now, week: 20), now)
        XCTAssertEqual(ToolsView.ordered(now, week: 37).first, .contractions)
        XCTAssertEqual(Set(ToolsView.ordered(now, week: 37)), Set(now))
        // Jedes Werkzeug steht genau einmal: unter „Werkzeuge“ oder unter „Essen“.
        let listed = ToolsView.groups.flatMap(\.tools) + FoodView.tools
        XCTAssertEqual(listed.count, Tool.allCases.count)
        XCTAssertEqual(Set(listed), Set(Tool.allCases))
    }

    func testOwnEntriesStayOpenWithoutSubscription() {
        XCTAssertTrue(Tool.isLocked(.names, hasAccess: false, hasOwnEntries: false))
        XCTAssertFalse(Tool.isLocked(.names, hasAccess: false, hasOwnEntries: true))
        XCTAssertFalse(Tool.isLocked(.names, hasAccess: true, hasOwnEntries: false))
        XCTAssertFalse(Tool.isLocked(.kicks, hasAccess: false, hasOwnEntries: false), "Zählen ist immer gratis")
        XCTAssertFalse(Checklists.hasOwnEntries([ListItem(list: "plan", key: "plan.1")], list: "plan"), "Vorschläge sind keine eigenen Einträge")
        XCTAssertTrue(Checklists.hasOwnEntries([ListItem(list: "names", custom: "Mia")], list: "names"))
    }

    // MARK: Daten und Sprache

    func testEverythingStoredIsErased() {
        XCTAssertEqual(Set(DataEraser.keys), [Pregnancy.dueDayKey, Pregnancy.legacyDueKey, Pregnancy.dietKey, Pregnancy.toxoKey, PregnancyPhase.key,
                                              SupplementLog.key, SupplementLog.reminderKey, SupplementLog.reminderHourKey, ReminderText.detailsKey, Warning.numberKey,
                                              CareStep.doneKey])
    }

    func testReportFilesAreRemoved() throws {
        try FileManager.default.createDirectory(at: ReportBuilder.folder, withIntermediateDirectories: true)
        let file = ReportBuilder.folder.appendingPathComponent("test.pdf")
        try Data([1]).write(to: file)
        ReportBuilder.cleanUp()
        XCTAssertFalse(FileManager.default.fileExists(atPath: file.path))
    }

    func testReportSaysWhatItLeavesOut() {
        let rounds = (0..<(ReportBuilder.limit + 3)).map { KickSession(start: .now.addingTimeInterval(-Double($0) * 600), end: .now, count: 10) }
        let lines = ReportBuilder.lines(ReportBuilder.Input(due: nil, values: [], kicks: rounds, contractions: [], symptoms: [], appointments: []))
        XCTAssertTrue(lines.contains { $0.text == T("report.more", 3) })
    }

    func testKeysBuiltAtRuntimeExistInEveryLanguage() throws {
        try assertTranslated(Tool.allCases.map { "tool.\($0.rawValue)" } + ToolsView.groups.map(\.id)
                             + DueInput.Way.allCases.map { "due.way.\($0.rawValue)" } + Symptoms.all.map { "sym.\($0)" }
                             + Appointment.kinds.map { "appt.\($0)" } + AppRecipe.ownCoreKeys.map { "core.\($0)" }
                             + Checklists.bag + Checklists.plan)
    }

    func testCoreTextsFollowTheLanguageChosenInTheApp() throws {
        for code in AppLanguage.supported {
            let table = CoreStrings.table(language: code)
            XCTAssertGreaterThan(table.count, 50, "Texte des Kerns fehlen: \(code)")
        }
        XCTAssertNotEqual(CoreStrings.table(language: "pl")["paywall.restore"], CoreStrings.table(language: "de")["paywall.restore"])
        XCTAssertTrue(CoreStrings.table(language: "").isEmpty)
    }
}

import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0355 (Video des Inhabers 10.12.2026, Stufe 1): Archiv-Bereich, Kopfzeile und Kalender auf „Heute“ (B2–B7),
/// Kalorien-Karte „Zugeführt / Verbleibend“ mit eigener Nährwert-Anzeige (C8–C10), Erfassungsstand im Archiv (D12).
final class Z2Gp0355VideoTenTests: XCTestCase {
    private func fresh(_ name: String) -> UserDefaults {
        let suite = "\(name)-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        return d
    }

    private func source(_ path: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    private func block(_ text: String, from start: String, to end: String) throws -> String {
        let begin = try XCTUnwrap(text.range(of: start), start)
        let rest = text[begin.upperBound...]
        let stop = rest.range(of: end)?.lowerBound ?? rest.endIndex
        return String(rest[..<stop])
    }

    /// Fester Kalender (Montag zuerst, UTC), damit die Tests nicht von der Zeitzone des Rechners abhängen.
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        c.firstWeekday = 2
        return c
    }

    private func date(_ y: Int, _ m: Int, _ d: Int, hour: Int = 12) -> Date {
        cal.date(from: DateComponents(year: y, month: m, day: d, hour: hour))!
    }

    // MARK: Archiv

    func testArchiveItemsAreOffByDefaultAndSwitchable() {
        // Stufe 2 (GP-0355b) ergänzt E13, F15, G21, G22; die Reihenfolge der Stufe 1 bleibt vorn.
        // Stufe 3 (GP-0355c) ergänzt H25–H30 und I31–I37; GP-0355f die Nachträge 10 und 11.
        XCTAssertEqual(Z2Archive.Item.allCases, [.streak, .balanceCard, .dayStatus, .mealsFits, .todayIdeas, .searchDescribe,
                                                 .searchSuggestions, .amountNudge, .amountTools, .progressPage, .training,
                                                 .profileOld, .programStyle, .goalHistory, .moreNutrients, .ringsExplained,
                                                 .wishes, .settingsExtras, .settingsNoEffect, .healthBurned,
                                                 .progressTen, .profileTen])  // GP-0356
        let d = fresh("gp355-archive")
        for item in Z2Archive.Item.allCases {
            XCTAssertTrue(item.key.hasPrefix("gp.archive."), item.key)
            XCTAssertFalse(Z2Archive.isOn(item, defaults: d), "ab Werk aus: \(item)")
            d.set(true, forKey: item.key)
            XCTAssertTrue(Z2Archive.isOn(item, defaults: d), "zuschaltbar: \(item)")
            XCTAssertTrue(AppDataWipe.removes(item.key), "„Alle Daten löschen“ entfernt \(item.key)")
        }
        XCTAssertEqual(Set(Z2Archive.Item.allCases.map(\.key)).count, Z2Archive.Item.allCases.count)
    }

    func testArchiveTextsExist() {
        for key in Z2Archive.keys + Z2TodayCalendar.keys + Z2Intake.keys {
            XCTAssertNotEqual(T(key), key, key)
        }
    }

    func testArchiveAreaIsTheFormerPreviewPageInProfile() throws {
        let page = try source("Sources/Views/Z2PreviewPage.swift")
        XCTAssertTrue(page.contains("ForEach(Z2Archive.Item.allCases) { item in\n                    Z2ArchiveRow(item: item)"))
        XCTAssertTrue(page.contains(".navigationTitle(T(\"gp355.archive.title\"))"))
        XCTAssertTrue(page.contains("_isOn = AppStorage(wrappedValue: false, item.key)"), "Schalter ab Werk aus")
        let profile = try source("Sources/Views/NewProfileView.swift")
        XCTAssertTrue(profile.contains("if Z2Preview.isShown {\n                        NavigationLink {\n                            Z2PreviewPage()"),
                      "nur Test-Fassungen")
        XCTAssertTrue(profile.contains("Label(T(\"gp355.archive.title\"), systemImage: \"archivebox\")"))
        XCTAssertEqual(profile.components(separatedBy: "Z2PreviewPage()").count - 1, 1, "ein Bereich, keine zweite Seite")
    }

    func testAppMdListsEveryArchivedItem() throws {
        let app = try source("APP.md")
        let section = try block(app, from: "## Archiv (Video 10.12.)", to: "\n## ")
        for item in Z2Archive.Item.allCases {
            XCTAssertTrue(section.contains(item.key), item.key)
        }
    }

    // MARK: B2–B4 Kopfzeile

    func testHeaderOrderDateCalendar() throws {
        XCTAssertEqual(Z2TodayHeader.order, [.date, .calendar])
        let today = try source("Sources/Views/NewTodayView.swift")
        let bar = try block(today, from: "private var topBar: some View {", to: "private var calendarToggle: some View {")
        let date = try XCTUnwrap(bar.range(of: "dateTitle")).lowerBound
        let calendar = try XCTUnwrap(bar.range(of: "if calendarOn { calendarToggle }")).lowerBound
        XCTAssertLessThan(date, calendar)
        // Darunter die runden Tage (B4): die Kopfzeile steht vor der Wochenleiste.
        XCTAssertTrue(today.contains("topBar\n                        .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)\n                    if !weekOnTop {\n                        calendarRow"))
    }

    func testDateLineLikeApple() {
        let thursday = date(2025, 12, 11)
        XCTAssertEqual(Z2TodayHeader.dateLine(thursday, locale: Locale(identifier: "de_DE"), calendar: cal),
                       "Donnerstag, 11. Dezember")
        XCTAssertEqual(Z2TodayHeader.dateLine(thursday, locale: Locale(identifier: "en_US"), calendar: cal),
                       "Thursday, December 11")
        XCTAssertEqual(Z2TodayHeader.dateTemplate, "EEEEdMMMM", "aus der Vorlage, nicht fest geschrieben")
    }

    func testNameComesFromOnePlace() throws {
        XCTAssertEqual(Z2TodayHeader.appName, AppName.display)
        let mark = try source("Sources/Views/Z2HeaderMark.swift")
        XCTAssertTrue(mark.contains("Text(AppName.display)"))
        XCTAssertFalse(mark.contains("\"GainPlate\""), "kein fest geschriebener Name im Kopf")
    }

    func testStreakLeafOnlyWithArchiveSwitch() throws {
        let today = try source("Sources/Views/NewTodayView.swift")
        let title = try block(today, from: "private var dateTitle: some View {", to: "private var dayLineText: some View {")
        XCTAssertTrue(title.contains("if archiveStreak, showsStreak {\n                Z2StreakChip("))
        let bar = try block(today, from: "private var topBar: some View {", to: "private var calendarToggle: some View {")
        XCTAssertFalse(bar.contains("Z2StreakChip"), "kein Blatt oben rechts")
        XCTAssertTrue(today.contains("@AppStorage(Z2Archive.Item.streak.key) private var archiveStreak = false"))
        XCTAssertFalse(ProtectionGate.shows(.streaks, GateState(protection: true)), "Schutzfall: nie eine Serie")
    }

    // MARK: B5–B7 Kalender

    func testCalendarOpensOnChosenMonthAndOkCloses() {
        let today = date(2026, 12, 10)
        let closed = Z2TodayCalendar.State(selectedDay: date(2026, 11, 20), month: today, isOpen: false)
        let open = Z2TodayCalendar.toggled(closed, today: today, calendar: cal)
        XCTAssertTrue(open.isOpen)
        XCTAssertEqual(open.month, cal.date(from: DateComponents(year: 2026, month: 11, day: 1)), "Monat des gewählten Tages")
        let picked = Z2TodayCalendar.picked(date(2026, 11, 3), in: open, today: today, calendar: cal)
        XCTAssertEqual(picked.selectedDay, cal.startOfDay(for: date(2026, 11, 3)))
        XCTAssertTrue(picked.isOpen, "nach dem Antippen bleibt der Monat offen, bis „OK“")
        let done = Z2TodayCalendar.confirmed(picked)
        XCTAssertFalse(done.isOpen, "„OK“ klappt zu")
        XCTAssertEqual(done.selectedDay, picked.selectedDay, "die Wahl bleibt")
        XCTAssertFalse(Z2TodayCalendar.toggled(open, today: today, calendar: cal).isOpen, "Symbol klappt wieder zu")
    }

    func testFutureDaysCannotBePickedAndTodayMeansNil() {
        let today = date(2026, 12, 10)
        let open = Z2TodayCalendar.State(selectedDay: date(2026, 12, 1), month: today, isOpen: true)
        XCTAssertEqual(Z2TodayCalendar.picked(date(2026, 12, 24), in: open, today: today, calendar: cal), open)
        XCTAssertNil(Z2TodayCalendar.picked(date(2026, 12, 10, hour: 20), in: open, today: today, calendar: cal).selectedDay)
    }

    func testTodayButtonAlwaysReturnsToToday() {
        let today = date(2026, 12, 10)
        let todayClosed = Z2TodayCalendar.State(selectedDay: nil, month: today, isOpen: false)
        XCTAssertFalse(Z2TodayCalendar.showsTodayButton(todayClosed, today: today, calendar: cal), "heute, zu: kein Knopf")
        let otherDay = Z2TodayCalendar.State(selectedDay: date(2026, 12, 2), month: today, isOpen: false)
        XCTAssertTrue(Z2TodayCalendar.showsTodayButton(otherDay, today: today, calendar: cal))
        let openToday = Z2TodayCalendar.State(selectedDay: nil, month: date(2026, 8, 1), isOpen: true)
        XCTAssertTrue(Z2TodayCalendar.showsTodayButton(openToday, today: today, calendar: cal))
        for state in [otherDay, openToday, Z2TodayCalendar.State(selectedDay: date(2025, 1, 5), month: date(2025, 1, 5), isOpen: true)] {
            let back = Z2TodayCalendar.backToToday(state, today: today, calendar: cal)
            XCTAssertNil(back.selectedDay)
            XCTAssertFalse(back.isOpen)
            XCTAssertEqual(back.month, cal.date(from: DateComponents(year: 2026, month: 12, day: 1)))
        }
    }

    func testMonthsPageBackAndForwardButNotIntoTheFuture() {
        let today = date(2026, 12, 10)
        let open = Z2TodayCalendar.State(selectedDay: nil, month: date(2026, 12, 1), isOpen: true)
        XCTAssertFalse(Z2TodayCalendar.canPageForward(open, today: today, calendar: cal))
        let back = Z2TodayCalendar.paged(open, by: -1, today: today, calendar: cal)
        XCTAssertEqual(cal.component(.month, from: back.month), 11)
        XCTAssertTrue(Z2TodayCalendar.canPageForward(back, today: today, calendar: cal))
        let twoBack = Z2TodayCalendar.paged(back, by: -1, today: today, calendar: cal)
        XCTAssertEqual(cal.component(.month, from: twoBack.month), 10)
        let forward = Z2TodayCalendar.paged(twoBack, by: 1, today: today, calendar: cal)
        XCTAssertEqual(cal.component(.month, from: forward.month), 11)
        let capped = Z2TodayCalendar.paged(open, by: 3, today: today, calendar: cal)
        XCTAssertEqual(cal.component(.month, from: capped.month), 12, "nie über den laufenden Monat hinaus")
        XCTAssertTrue(back.isOpen, "Blättern lässt den Kalender offen")
    }

    func testSwipeOnlyCountsWhenClearlySideways() {
        XCTAssertEqual(Z2TodayCalendar.swipeStep(dx: 120, dy: 10), -1, "nach rechts = zurück")
        XCTAssertEqual(Z2TodayCalendar.swipeStep(dx: -120, dy: 10), 1, "nach links = weiter")
        XCTAssertEqual(Z2TodayCalendar.swipeStep(dx: 60, dy: 200), 0, "senkrecht scrollt die Seite")
        XCTAssertEqual(Z2TodayCalendar.swipeStep(dx: 20, dy: 0), 0, "zu kurz")
    }

    /// Ursache des Fehlers aus Video 10: Knöpfe mit der Standard-Form in einer Listenzeile. Alle Knöpfe des offenen
    /// Kalenders haben eine eigene Form; Wischen blättert. GP-0378: „Fertig“ steht im Kopf neben dem Monat, „Heute“ unter dem Kalender.
    func testCalendarButtonsWorkInsideTheList() throws {
        let sheet = try source("Sources/Views/Z2CalendarSheet.swift")
        let row = try block(sheet, from: "private var navigationRow: some View {", to: "private func move(")
        XCTAssertEqual(row.components(separatedBy: "Button { move(").count - 1, 2)
        XCTAssertEqual(row.components(separatedBy: ".buttonStyle(.borderless)").count - 1, 2, "beide Pfeile")
        XCTAssertTrue(row.contains(".buttonStyle(.plain)"), "Überschrift (Jahr) wie bisher")
        XCTAssertTrue(sheet.contains(".simultaneousGesture(DragGesture(minimumDistance: 24).onEnded { value in"))
        XCTAssertTrue(sheet.contains("Z2TodayCalendar.swipeStep(dx: value.translation.width, dy: value.translation.height)"))
        let today = try source("Sources/Views/NewTodayView.swift")
        let actions = try block(today, from: "@ViewBuilder private var calendarActions: some View {", to: "private var topBar: some View {")
        let done = try block(today, from: "private var calendarDone: some View {", to: "private var calendarToggle: some View {")
        XCTAssertTrue(done.contains("Text(T(\"gp355.calendar.ok\"))"))
        XCTAssertTrue(done.contains(".buttonStyle(.borderless)"))
        XCTAssertTrue(done.contains(".frame(minWidth: 44, minHeight: 44)"), "44 pt")
        let arrows = try block(sheet, from: "private func periodArrow(", to: "private var title: String {")
        XCTAssertTrue(arrows.contains(".buttonStyle(.borderless)"))
        XCTAssertTrue(arrows.contains(".frame(minWidth: 44, minHeight: 44)"), "44 pt")
        XCTAssertTrue(actions.contains("Label(T(\"gp355.today\"), systemImage: \"arrow.uturn.backward\")"))
        XCTAssertEqual(actions.components(separatedBy: ".buttonStyle(.borderless)").count - 1, 1)
        XCTAssertEqual(actions.components(separatedBy: ".frame(minWidth: 44, minHeight: 44)").count - 1, 1, "44 pt")
        let toggle = try block(today, from: "private var calendarToggle: some View {", to: "/// Serie sichtbar")
        XCTAssertTrue(toggle.contains(".buttonStyle(.borderless)"))
    }

    // MARK: C8–C10 Kalorien-Karte

    func testCardShowsExactlyEatenAndRemaining() {
        let values = Z2Intake.values(goal: 2_800, eaten: 860, hasEstimates: false)
        XCTAssertEqual(Z2Intake.titleKeys(values), ["gp355.intake.eaten", "gp355.intake.remaining"])
        XCTAssertEqual(values.remaining, 1_940, accuracy: 0.001)
        XCTAssertEqual(Z2Intake.secondNumber(values) ?? -1, 1_940, accuracy: 0.001)
        XCTAssertFalse(values.isOver)
    }

    func testOverTheTargetIsNeverNegative() {
        let values = Z2Intake.values(goal: 2_000, eaten: 2_300, hasEstimates: false)
        XCTAssertTrue(values.isOver)
        XCTAssertEqual(values.remaining, 0)
        XCTAssertEqual(values.over, 300, accuracy: 0.001)
        XCTAssertEqual(Z2Intake.titleKeys(values), ["gp355.intake.eaten", "gp328.over"], "ruhiges „Über dem Tagesziel“")
        XCTAssertEqual(Z2Intake.secondNumber(values) ?? -1, 300, accuracy: 0.001)
        let noGoal = Z2Intake.values(goal: 0, eaten: 500, hasEstimates: false)
        XCTAssertNil(Z2Intake.secondNumber(noGoal), "ohne Tagesziel „–“ statt erfundener Zahl")
        XCTAssertFalse(noGoal.isOver)
    }

    func testEatenUsesTheOneCountRounding() {
        let values = Z2Intake.values(goal: 2_800, eaten: 1_234, hasEstimates: true)
        XCTAssertEqual(values.eaten, Z2OneCount.shownKcal(1_234, hasEstimates: true))
    }

    func testGermanWordsAreGegessenAndVerbleibend() throws {
        let de = try source("Resources/de.lproj/Localizable.strings")
        XCTAssertTrue(de.contains("\"gp355.intake.eaten\" = \"Gegessen\";"))
        XCTAssertTrue(de.contains("\"gp355.intake.remaining\" = \"Verbleibend\";"))
    }

    func testCardHasNoBurnedAndNoSentence() throws {
        let card = try source("Sources/Views/Z2IntakeCard.swift")
        for gone in ["gp291.burned", "gp291.delta", "Z2Balance.deltaText", "flame", "destructiveText"] {
            XCTAssertFalse(card.contains(gone), gone)
        }
        let today = try source("Sources/Views/NewTodayView.swift")
        let intake = try block(today, from: "private var intakeCard: some View {", to: "@ViewBuilder private var balanceCard: some View {")
        let cardAt = try XCTUnwrap(intake.range(of: "Z2IntakeCard(values: Z2Intake.values(summary: summary), plate: dayPlate")).lowerBound
        let macrosAt = try XCTUnwrap(intake.range(of: "Z2MacroInfoCard(summary: summary, isBrief: true)")).lowerBound
        XCTAssertLessThan(cardAt, macrosAt, "Nährwerte als eigene Anzeige darunter")
        XCTAssertFalse(intake.contains("Z2BalanceCard("))
    }

    func testArchiveSwitchRestoresOldCardAndDayStatus() throws {
        let today = try source("Sources/Views/NewTodayView.swift")
        XCTAssertTrue(today.contains("if archiveBalanceCard {\n            balanceCard\n        } else {\n            intakeCard\n        }"))
        XCTAssertTrue(today.contains("@AppStorage(Z2Archive.Item.balanceCard.key) private var archiveBalanceCard = false"))
        // Die bisherige Karte ist unverändert erreichbar (Bilanz-Formen A–F bzw. Sollbereich-Karte).
        let old = try block(today, from: "@ViewBuilder private var balanceCard: some View {", to: "private func syncTarget(")
        XCTAssertTrue(old.contains("Z2RangeCard(range: range"))
        XCTAssertTrue(old.contains("balanceOnlyCard"))
        XCTAssertTrue(today.contains("Z2BalanceCard(values: balanceValues, variant: Z2Balance.variant()"))
        // D12: Erfassungsstand nur mit Archiv-Schalter.
        XCTAssertTrue(today.contains("if archiveDayStatus, Z2DayStatusLink.shows(day: day, now: .now, on: isStage2) {"))
        XCTAssertTrue(today.contains("@AppStorage(Z2Archive.Item.dayStatus.key) private var archiveDayStatus = false"))
    }

    // MARK: Schutz

    func testProtectionCaseUnchanged() throws {
        let today = try source("Sources/Views/NewTodayView.swift")
        let numbers = try XCTUnwrap(today.range(of: "if showsNumbers, Z2Balance.isOn() {")).upperBound
        let stage1 = try XCTUnwrap(today.range(of: "} else if showsNumbers {", range: numbers..<today.endIndex)).lowerBound
        let branch = String(today[numbers..<stage1])
        XCTAssertTrue(branch.contains("calorieCard"), "neue Karte nur im Zweig mit Zahlen")
        let firstUse = try XCTUnwrap(today.range(of: "calorieCard")).lowerBound
        XCTAssertGreaterThan(firstUse, numbers, "nirgends vor der Zahlen-Prüfung")
        XCTAssertTrue(today.contains("} else {\n                    kcalCard\n"), "Schutzfall: ruhige Karte ohne Zahlen wie bisher")
        XCTAssertNotEqual(ProtectionGate.display(.todayDayCard, GateState(protection: true)), .full)
        XCTAssertFalse(ProtectionGate.display(.todayDayCard, GateState(protection: true)).showsNumbers)
        XCTAssertFalse(LoseRules.released, "Abnehmen bleibt gesperrt")
    }
}

import XCTest
import PhotoCore
@testable import Pendelplan

/// Übergabezeit, frühere Pläne, Tausch über mehrere Tage, Ferien, Mehrzahl, Beträge, Speicher, Erinnerung.
/// Erwartete Werte unabhängig nachgerechnet (Python mit datetime, dateutil, Babel).
final class CareLogicTests: XCTestCase {
    private let monday = CivilDay(2027, 3, 1)

    private func plan(_ model: PlanModel = .twoTwoFiveFive, start: CivilDay? = nil) -> CarePlan {
        CarePlan(model: model, start: start ?? monday, starter: .me, handoverMinutes: 990)
    }

    private func weekend(returnsSunday: Bool?) -> CarePlan {
        var plan = self.plan(.alternateWeekends, start: CivilDay(2027, 3, 5))
        plan.validFrom = monday
        plan.weekendReturnsSunday = returnsSunday
        plan.weekendReturnMinutes = returnsSunday == true ? 1080 : nil
        return plan
    }

    // MARK: Uhrzeit

    /// Am Übergabetag bis 16:30 noch beim vorigen Elternteil; am ersten Tag des Plans gilt der gewählte sofort.
    func testCaretakerByTime() {
        let calculator = PlanCalculator(plan: plan())
        let wednesday = CivilDay(2027, 3, 3)
        XCTAssertEqual(calculator.caretaker(on: wednesday, minutes: 989), .me)
        XCTAssertEqual(calculator.caretaker(on: wednesday, minutes: 990), .other)
        XCTAssertEqual(calculator.caretaker(on: monday, minutes: 0), .me)
        XCTAssertTrue(calculator.changeovers(in: DayRange(monday, monday)).isEmpty)
    }

    // MARK: Wochenende

    /// Rückgabe Sonntag 18 Uhr: zwei Nächte (Fr, Sa); ohne Angabe (ältere Pläne) wie bisher bis Montag.
    func testWeekendReturn() {
        let sunday = PlanCalculator(plan: weekend(returnsSunday: true))
        XCTAssertEqual(sunday.share(in: .month(2027, 3)), CareShare(me: 27, other: 4))
        let changes = sunday.changeovers(in: DayRange(monday, CivilDay(2027, 3, 12)))
        XCTAssertEqual(changes.map(\.day), [CivilDay(2027, 3, 5), CivilDay(2027, 3, 7)])
        XCTAssertEqual(changes.map(\.minutes), [990, 1080])
        XCTAssertEqual(changes.map(\.to), [.other, .me])
        let old = PlanCalculator(plan: weekend(returnsSunday: nil))
        XCTAssertEqual(old.share(in: .month(2027, 3)), CareShare(me: 25, other: 6))
        XCTAssertEqual(old.changeovers(in: DayRange(monday, CivilDay(2027, 3, 12))).last?.day, CivilDay(2027, 3, 8))
    }

    // MARK: Frühere Pläne

    /// Ein neuer Plan ab April ändert den März nicht. Ein Plan ab demselben Tag ist eine Korrektur.
    func testNewPlanKeepsPast() {
        var data = AppData()
        data.adopt(plan(.weekly))
        let march = PlanCalculator(plan: plan(.weekly)).share(in: .month(2027, 3))
        let april = CivilDay(2027, 4, 1)
        data.adopt(plan(.twoTwoThree, start: april))
        XCTAssertEqual(data.pastPlans?.count, 1)
        let calculator = PlanCalculator(plan: data.plan!, past: data.pastPlans ?? [])
        XCTAssertEqual(calculator.share(in: .month(2027, 3)), march)
        XCTAssertEqual(calculator.firstDay, monday)
        XCTAssertEqual(calculator.plan(on: april).model, .twoTwoThree)
        XCTAssertEqual(calculator.plan(on: april.adding(days: -1)).model, .weekly)
        data.adopt(plan(.twoTwoFiveFive, start: april))
        XCTAssertEqual(data.pastPlans?.count, 1, "gleicher Beginn ersetzt den Plan")
        data.adopt(plan(.twoTwoFiveFive))
        XCTAssertNil(data.pastPlans, "ein früherer Beginn löst alles davor ab")
    }

    /// Vor dem ersten Plan wird nichts gezählt.
    func testCoveredShare() {
        let calculator = PlanCalculator(plan: plan(.weekly, start: CivilDay(2027, 3, 29)))
        XCTAssertEqual(calculator.coveredShare(in: .month(2027, 3)), CareShare(me: 3, other: 0))
        XCTAssertEqual(calculator.coveredShare(in: .month(2027, 2)).total, 0)
        XCTAssertNil(calculator.covered(.month(2027, 2)))
    }

    func testReportBeforePlanHasNoDays() {
        let calculator = PlanCalculator(plan: plan())
        let report = CareReport(range: .month(2027, 2), sections: [.plan], data: AppData(), calculator: calculator,
                                names: ParentNames(me: "ich", other: "Jana"))
        let text = report.lines().map(\.text)
        XCTAssertTrue(text.contains(T("report.beforeplan", Fmt.day(monday))))
        XCTAssertFalse(text.contains { $0.contains(Fmt.monthYear(CivilDay(2027, 2, 1)) + ":") })
    }

    // MARK: Tausch

    func testSwapOverSeveralDays() {
        var swap = SwapRequest(day: CivilDay(2027, 3, 5), newCaretaker: .other, response: .accepted)
        swap.endDay = CivilDay(2027, 3, 7)
        let calculator = PlanCalculator(plan: plan(), swaps: [swap])
        XCTAssertEqual(swap.range.count, 3)
        XCTAssertEqual(calculator.caretaker(on: CivilDay(2027, 3, 7)), .other)
        XCTAssertEqual(calculator.caretaker(on: CivilDay(2027, 3, 8)), .me)
        XCTAssertEqual(SwapRequest.proposal(on: CivilDay(2027, 3, 8), calculator: calculator).newCaretaker, .other)
    }

    // MARK: Ferien und Feiertage

    func testHolidayFile() throws {
        let file = try XCTUnwrap(SchoolHolidayFile.load())
        for state in GermanState.allCases {
            XCTAssertTrue(file.ranges(for: state).allSatisfy { $0.count >= SchoolHolidayFile.shortestSplit })
            for period in file.periods(for: state) {
                XCTAssertNotEqual(T("vacation.\(period.kind)"), "vacation.\(period.kind)")
            }
        }
        let bavaria = try XCTUnwrap(file.period(on: CivilDay(2027, 8, 20), state: .BY))
        XCTAssertEqual(bavaria.kind, "summer")
    }

    func testEveryHolidayHasAName() {
        for year in 2026...2030 {
            for state in GermanState.allCases {
                for day in PublicHolidays.list(year: year, state: state) {
                    XCTAssertNotEqual(T("holiday.\(day.key)"), "holiday.\(day.key)")
                }
            }
        }
        XCTAssertEqual(PublicHolidays.holiday(on: CivilDay(2028, 6, 17), state: .BE)?.key, "uprising_1953")
        XCTAssertNil(PublicHolidays.holiday(on: CivilDay(2027, 6, 17), state: .BE))
    }

    /// Die Übergabezeit bleibt an Tagen der Zeitumstellung 16:30 Uhr Ortszeit.
    func testDaylightSavingKeepsLocalTime() {
        var berlin = Calendar(identifier: .gregorian)
        berlin.timeZone = TimeZone(identifier: "Europe/Berlin")!
        for day in [CivilDay(2027, 3, 28), CivilDay(2027, 10, 31)] {
            let date = day.date(minutes: 990, calendar: berlin)
            XCTAssertEqual(berlin.component(.hour, from: date), 16)
            XCTAssertEqual(berlin.component(.minute, from: date), 30)
            XCTAssertEqual(CivilDay(date, calendar: berlin), day)
        }
        XCTAssertEqual(CivilDay.calendar.identifier, .gregorian)
    }

    // MARK: Mehrzahl

    func testPluralForms() {
        XCTAssertEqual([0, 1, 2, 5, 12, 22, 25, 101].map { Plural.suffix($0, language: "pl") },
                       ["", ".one", ".few", "", "", ".few", "", ""])
        XCTAssertEqual([0, 1, 2].map { Plural.suffix($0, language: "fr") }, [".one", ".one", ""])
        XCTAssertEqual([0, 1, 2].map { Plural.suffix($0, language: "de") }, ["", ".one", ""])
    }

    // MARK: Beträge

    func testMoneyInput() {
        XCTAssertEqual(Money2.parse("1.234"), 123_400)
        XCTAssertEqual(Money2.parse("1,234.50"), 123_450)
        XCTAssertEqual(Money2.parse("59,9"), 5990)
        XCTAssertNil(Money2.parse("-5"))
    }

    func testCategoryShareAndCurrency() throws {
        var data = AppData()
        XCTAssertEqual(data.share(for: .school), 50)
        data.categoryShares = ["school": 60]
        XCTAssertEqual(data.share(for: .school), 60)
        let json = """
        {"document_kind":"receipt","title":"Bon","events":[],"note":"","expense":{"present":true,"merchant":"","date":"",
        "total":20,"currency":"CHF","category":"school","items":[],"child_hint":"","uncertain":false,"uncertain_reason":""}}
        """
        let analysis = try JSONDecoder().decode(DocumentAnalysis.self, from: Data(json.utf8))
        XCTAssertEqual(analysis.proposedExpense(children: [], today: monday, shares: data.categoryShares ?? [:])?.myShare, 60)
        XCTAssertEqual(analysis.foreignCurrency(own: "EUR"), "CHF")
        XCTAssertNil(analysis.foreignCurrency(own: "CHF"))
    }

    // MARK: Foto-Prüfung

    /// Ohne lesbares Datum bleibt der Termin zum Prüfen stehen, statt still zu fehlen.
    func testEventWithoutDateMustBeChecked() {
        let event = DocumentAnalysis.Event(title: "Ausflug", date: "", startTime: "09:00", endTime: "08:00", allDay: false, kind: "trip",
                                           bring: ["Brotdose"], cost: 8, currency: "EUR", quote: "", uncertain: false, uncertainReason: "")
        var draft = EventDraft(event, today: monday)
        XCTAssertTrue(draft.missingDay)
        XCTAssertFalse(draft.isReady)
        XCTAssertNil(draft.savedEnd, "Ende vor Beginn")
        XCTAssertEqual(draft.bringWithCost.count, 2)
        draft.confirm()
        XCTAssertTrue(draft.isReady)
    }

    // MARK: Dateien

    func testCalendarLinesFoldByBytes() {
        let line = "SUMMARY:" + String(repeating: "Übergabe 😀 ", count: 20)
        let folded = CalendarExport.fold(line)
        XCTAssertTrue(folded.components(separatedBy: "\r\n").allSatisfy { $0.utf8.count <= 75 })
        XCTAssertEqual(folded.replacingOccurrences(of: "\r\n ", with: ""), line)
    }

    /// Datei aus der ersten Fassung (Kennung …1, AES-GCM mit HKDF-Schlüssel, Python `cryptography`), Kennwort „geheim123“.
    func testFirstBackupVersionStillOpens() throws {
        let file = try XCTUnwrap(Data(base64Encoded: "UEVOREVMUExBTjEAAQIDBAUGBwgJCgsMDQ4PAAECAwQFBgcICQoLonBA6d5WCc2IhjqM1HIyFMuUK+abCGcNhEeWCVrpZsA57dW4ghtiejKCBg3bTYRS0SKRMuz+nvUymaa6LNKfqNGYfFZz7CXFxz1xm2/2NqoaiVG2rMZsM+dpzAo3zHMtjn+BMK0zKafaXkRVvIvLlTFtak0PeLNdPgADAsQb0NvUPWLyq4STUQP8Fx0Y0Ev1A5cc9KfxPy/uAZqJ1LCqSZraWfkX98PAIHdKxu8tSTbtOzVzhDEpRDz6ajYtqgfbYDyECoOKzPRLGQ=="))
        XCTAssertEqual(try Backup.open(file, password: "geheim123").otherParentName, "Jana")
        XCTAssertThrowsError(try Backup.open(Data("kein Backup".utf8), password: "x"))
        XCTAssertEqual(try Backup.seal(AppData(), password: "geheim123").prefix(Backup.magic.count), Backup.magic)
    }

    // MARK: Speicher

    private func folder() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    }

    /// Eine unlesbare Datei wird nie überschrieben; eine beschädigte liegt danach als Kopie daneben.
    @MainActor
    func testStoreNeverOverwritesUnreadableFile() throws {
        let place = folder()
        defer { try? FileManager.default.removeItem(at: place) }
        // Ein Ordner statt einer Datei: vorhanden, aber nicht lesbar (wie bei gesperrtem iPhone).
        let blocked = place.appendingPathComponent(DataStore.fileName, isDirectory: true)
        try FileManager.default.createDirectory(at: blocked, withIntermediateDirectories: true)
        let store = DataStore(folder: place, holidayFile: nil)
        XCTAssertEqual(store.loadState, .waiting)
        store.update { $0.otherParentName = "Jana" }
        XCTAssertEqual(store.data.otherParentName, "")
        XCTAssertTrue(store.saveFailed)

        try FileManager.default.removeItem(at: blocked)
        try Data("{kaputt".utf8).write(to: place.appendingPathComponent(DataStore.fileName))
        let second = DataStore(folder: place, holidayFile: nil)
        XCTAssertTrue(second.foundDamagedFile)
        let names = try FileManager.default.contentsOfDirectory(atPath: place.path)
        XCTAssertTrue(names.contains { $0.hasPrefix("beschaedigt-") })
        second.deleteAll()
        XCTAssertFalse(try FileManager.default.contentsOfDirectory(atPath: place.path).contains { $0.hasPrefix("beschaedigt-") })
    }

    @MainActor
    func testReceiptPhotoGoesWithItsExpense() throws {
        let place = folder()
        defer { try? FileManager.default.removeItem(at: place) }
        let store = DataStore(folder: place, holidayFile: nil)
        let image = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4)).image { $0.fill(CGRect(x: 0, y: 0, width: 4, height: 4)) }
        let name = try XCTUnwrap(store.saveReceipt(image))
        var expense = Expense(title: "Jacke", amountCents: 100, day: monday, category: .clothing)
        expense.receiptFile = name
        store.update { $0.expenses = [expense] }
        store.removeOrphanReceipts()
        XCTAssertNotNil(store.receiptImage(name))
        store.deleteExpense(expense.id)
        XCTAssertNil(store.receiptImage(name))
        // Eine Sicherung ohne Fotos: der Verweis fällt weg, die Ausgabe bleibt.
        var backup = AppData()
        backup.expenses = [expense]
        store.replace(with: backup)
        XCTAssertEqual(store.data.expenses.count, 1)
        XCTAssertNil(store.data.expenses.first?.receiptFile)
    }

    // MARK: Erinnerung

    @MainActor
    func testRemindersComeTheEveningBefore() {
        let calculator = PlanCalculator(plan: plan())
        let morning = HandoverReminders.items(calculator, today: CivilDay(2027, 3, 2), nowMinutes: 600)
        XCTAssertEqual(morning.first?.day, CivilDay(2027, 3, 2))
        XCTAssertEqual(morning.count, HandoverReminders.limit)
        XCTAssertEqual(Set(morning.map(\.id)).count, morning.count)
        let evening = HandoverReminders.items(calculator, today: CivilDay(2027, 3, 2), nowMinutes: 1081)
        XCTAssertEqual(evening.first?.day, CivilDay(2027, 3, 4))
    }

    // MARK: Zeitband

    @MainActor
    func testBandSegments() {
        let calculator = PlanCalculator(plan: plan())
        let list = BandCanvas.segments(calculator, DayRange(CivilDay(2027, 3, 3), CivilDay(2027, 3, 6)))
        XCTAssertEqual(list.map(\.role), [.me, .other, .me])
        XCTAssertEqual(list[0].end, 990.0 / 1440.0, accuracy: 0.001)
        XCTAssertEqual(list.last?.end, 4)
        let first = BandCanvas.segments(calculator, DayRange(monday, monday.adding(days: 1)))
        XCTAssertEqual(first.map(\.role), [.me])
        XCTAssertEqual(RangeBand.runs(calculator, DayRange(monday.adding(days: -2), monday)).map(\.role), [nil, .me])
    }

    /// Am Übergabetag brennt das Licht bis zur Uhrzeit noch in der vorigen Nacht, danach im neuen Zuhause.
    @MainActor
    func testLitNightFollowsTheHandoverTime() {
        let calculator = PlanCalculator(plan: plan())
        let wednesday = CivilDay(2027, 3, 3)
        XCTAssertEqual(LitNight.day(calculator, today: wednesday, nowMinutes: 600), CivilDay(2027, 3, 2))
        XCTAssertEqual(LitNight.day(calculator, today: wednesday, nowMinutes: 16 * 60 + 30), wednesday)
        XCTAssertNil(LitNight.day(calculator, today: monday.adding(days: -1), nowMinutes: 600), "vor dem ersten Plan kein Licht")
        // Die Zeile beginnt im heutigen Haus, nie vor dem Plan und höchstens zwei Nächte zurück.
        XCTAssertEqual(LitNight.streetStart(calculator, today: wednesday, nowMinutes: 600), monday)
        XCTAssertEqual(LitNight.streetStart(calculator, today: wednesday, nowMinutes: 1000), wednesday)
        XCTAssertEqual(LitNight.streetStart(calculator, today: monday.adding(days: -5), nowMinutes: 600), monday)
    }
}

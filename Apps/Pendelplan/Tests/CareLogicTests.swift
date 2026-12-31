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
        XCTAssertNotNil(SwapRequest.proposal(on: CivilDay(2027, 3, 8), calculator: calculator).returnDay, "dafür kommt ein Tag zurück")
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

    /// Die beschädigte Datei liegt danach unverändert daneben, nicht mehr an ihrer alten Stelle.
    @MainActor
    func testDamagedFileIsMovedAsItWas() throws {
        let place = folder()
        defer { try? FileManager.default.removeItem(at: place) }
        try FileManager.default.createDirectory(at: place, withIntermediateDirectories: true)
        let file = place.appendingPathComponent(DataStore.fileName)
        try Data("{kaputt".utf8).write(to: file)
        let store = DataStore(folder: place, holidayFile: nil)
        XCTAssertTrue(store.foundDamagedFile)
        XCTAssertFalse(FileManager.default.fileExists(atPath: file.path))
        let kept = try XCTUnwrap(try FileManager.default.contentsOfDirectory(atPath: place.path).first { $0.hasPrefix("beschaedigt-") })
        XCTAssertEqual(try Data(contentsOf: place.appendingPathComponent(kept)), Data("{kaputt".utf8))
    }

    /// Ist der neue Stand nicht gesichert, bleibt das Foto, auch wenn der Hinweis schon weggetippt ist.
    @MainActor
    func testReceiptStaysWhileTheFileIsOld() throws {
        let place = folder()
        defer { try? FileManager.default.removeItem(at: place) }
        let store = DataStore(folder: place, holidayFile: nil)
        let image = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4)).image { $0.fill(CGRect(x: 0, y: 0, width: 4, height: 4)) }
        let name = try XCTUnwrap(store.saveReceipt(image))
        var expense = Expense(title: "Jacke", amountCents: 100, day: monday, category: .clothing)
        expense.receiptFile = name
        store.update { $0.expenses = [expense] }
        // Ein voller Ordner an der Stelle der Datei: Schreiben scheitert.
        try FileManager.default.removeItem(at: store.fileURL)
        try FileManager.default.createDirectory(at: store.fileURL.appendingPathComponent("x"), withIntermediateDirectories: true)
        store.deleteExpense(expense.id)
        XCTAssertTrue(store.saveFailed)
        store.saveFailed = false
        store.removeOrphanReceipts()
        XCTAssertNotNil(store.receiptImage(name))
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

    // MARK: Straße

    @MainActor
    func testStreetRuns() {
        let calculator = PlanCalculator(plan: plan())
        let runs = RangeBand.runs(calculator, DayRange(monday, CivilDay(2027, 3, 14)))
        XCTAssertEqual(runs.map(\.role), [.me, .other, .me, .other])
        XCTAssertEqual(runs.map(\.count), [2, 2, 5, 5])
        XCTAssertEqual(RangeBand.runs(calculator, DayRange(monday.adding(days: -2), monday)).map(\.role), [nil, .me])
        XCTAssertEqual(RangeBand.runs([true, true, false]).map(\.count), [2, 1])
        XCTAssertEqual(calculator.changeovers(in: DayRange(CivilDay(2027, 3, 3), CivilDay(2027, 3, 6))).map(\.minutes), [990, 990])
    }

    /// Das Licht brennt in der Nacht, die heute beginnt: am Wechseltag also schon im neuen Zuhause.
    @MainActor
    func testLitNightIsTonight() {
        let calculator = PlanCalculator(plan: plan())
        XCTAssertEqual(LitNight.day(calculator, today: CivilDay(2027, 3, 3)), CivilDay(2027, 3, 3), "Wechseltag")
        XCTAssertEqual(LitNight.day(calculator, today: monday), monday, "erster Tag des Plans")
        XCTAssertNil(LitNight.day(calculator, today: monday.adding(days: -1)), "vor dem ersten Plan kein Licht")
    }

    /// Im Haus eines Tages steht für jede Nacht des Aufenthalts ein Fenster: 19. bis 23. März sind fünf.
    @MainActor
    func testStayCoversAllItsNights() {
        let calculator = PlanCalculator(plan: plan(start: CivilDay(2027, 1, 4)))
        let stay = RangeBand.stay(calculator, around: CivilDay(2027, 3, 20))
        XCTAssertEqual(stay, DayRange(CivilDay(2027, 3, 19), CivilDay(2027, 3, 23)))
        XCTAssertEqual(stay.count, 5)
        let first = CivilDay(2027, 1, 4)
        XCTAssertEqual(RangeBand.stay(calculator, around: first), DayRange(first, first.adding(days: 1)), "nicht vor den Plan")
        XCTAssertEqual(RangeBand.stay(calculator, around: CivilDay(2027, 3, 20), limit: 3).count, 1, "sehr lang: nur dieser Tag")
        XCTAssertEqual(StayHouse.windowWidth(nights: 5), 24)
        let narrow = StayHouse.windowWidth(nights: 31)
        XCTAssertLessThanOrEqual(narrow * 31 + narrow / 3 * 30, 270)
    }

    /// Jahresübersicht: Die Häuser eines Monats sind so breit wie seine Nächte, Tage vor dem Plan bleiben leer.
    @MainActor
    func testYearRowHousesAreAsWideAsTheirNights() {
        XCTAssertEqual(YearShareSheet.runs(CareShare(me: 16, other: 15), days: 31), [.init(role: .me, count: 16), .init(role: .other, count: 15)])
        XCTAssertEqual(YearShareSheet.runs(CareShare(me: 6, other: 7), days: 28).map(\.count), [15, 6, 7])
        XCTAssertNil(YearShareSheet.runs(CareShare(me: 6, other: 7), days: 28)[0].role)
        XCTAssertEqual(YearShareSheet.runs(CareShare(me: 0, other: 30), days: 30), [.init(role: .other, count: 30)])
    }

    /// Häuser einer Kalenderwoche als ganze Aufenthalte: Sie laufen über den Rand der Woche, aber nie vor den Plan.
    func testWeekHouses() {
        let calculator = PlanCalculator(plan: plan())
        func week(_ first: CivilDay) -> [WeekHouses.Stay] {
            WeekHouses.stays((0..<7).map { first.adding(days: $0) }, calculator: calculator)
        }
        XCTAssertEqual(week(monday), [WeekHouses.Stay(id: 0, role: .me, days: 2), WeekHouses.Stay(id: 2, role: .other, days: 2),
                                      WeekHouses.Stay(id: 4, role: .me, days: 5)])
        XCTAssertEqual(week(monday.adding(days: 7)), [WeekHouses.Stay(id: -3, role: .me, days: 5), WeekHouses.Stay(id: 2, role: .other, days: 5)])
        XCTAssertEqual(week(monday.adding(days: -7)), [])
    }

    // MARK: Heute

    /// Vor dem Wechseltag, am Wechseltag vor und nach der Uhrzeit, vor dem Plan.
    func testTodaySentence() {
        let calculator = PlanCalculator(plan: plan())
        func words(_ day: CivilDay, _ minutes: Int) -> TodaySentence {
            TodaySentence(calculator: calculator, today: day, nowMinutes: minutes, kids: ["Leo", "Mia"], other: "Jana")
        }
        let tuesday = words(CivilDay(2027, 3, 2), 581)
        XCTAssertEqual(tuesday.role, .me)
        XCTAssertEqual(tuesday.highlight, T("at.you"))
        XCTAssertTrue(tuesday.detail.contains(Fmt.time(990)))
        let before = words(CivilDay(2027, 3, 3), 581)
        XCTAssertEqual(before.role, .other, "der Titel nennt, wohin es heute geht")
        XCTAssertTrue(before.title.contains(Fmt.time(990)))
        XCTAssertTrue(before.title.contains(T("to.other", "Jana")))
        XCTAssertTrue(before.detail.contains(T("at.you")), "bis dahin noch hier")
        let after = words(CivilDay(2027, 3, 3), 1000)
        XCTAssertEqual(after.highlight, T("at.other", "Jana"))
        XCTAssertFalse(words(monday.adding(days: -3), 581).title.hasSuffix(".."))
    }

    // MARK: Assistent

    /// Der Satz unter der Vorschau kommt aus denselben Nächten wie die Häuser.
    func testPatternSentence() {
        func place(_ role: ParentRole) -> String { role == .me ? T("at.you") : T("at.other", "Jana") }
        XCTAssertEqual(PatternText.nights(plan()), PlanModel.pattern(.twoTwoFiveFive))
        let sentence = PatternText.sentence(plan(), place: place)
        XCTAssertTrue(sentence.hasPrefix(T("wizard.weekend.every2", T("at.you"))))
        XCTAssertTrue(sentence.contains(T("wizard.segment", PatternText.days([2, 3]), T("at.other", "Jana"))), sentence)
        XCTAssertTrue(sentence.contains(T("wizard.segment.mixed", PatternText.days([4]))))
        // Fünf Tage langes Muster: kein Wochensatz, der nicht stimmt.
        var custom = plan(.custom)
        custom.customPattern = [true, true, true, false, false]
        XCTAssertEqual(PatternText.sentence(custom, place: place), TN("wizard.repeats", 5))
    }

    // MARK: Namen, Ausgleich, Briefe

    /// Was Dritte lesen, nennt nie „ich“.
    @MainActor
    func testPublicNames() {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = DataStore(folder: folder, holidayFile: nil)
        store.update { $0.otherParentName = "Jana" }
        XCTAssertEqual(store.publicNames.me, T("report.parent.me"))
        XCTAssertNotEqual(store.publicNames.me, T("parent.me"))
        store.update { $0.ownName = " Alex " }
        XCTAssertEqual(store.publicNames, ParentNames(me: "Alex", other: "Jana"))
    }

    @MainActor
    func testDemoDataAddsUpAndSettles() {
        var data = ScreenshotSupport.demoData()
        XCTAssertEqual(ExpenseBalance(data.expenses).cents, 7795)
        XCTAssertEqual(ExpenseBalance.share(data.expenses, of: .me), 10195)
        XCTAssertEqual(ExpenseBalance.share(data.expenses, of: .other), 7795)
        XCTAssertEqual(data.children.map { EmergencyCard.contacts($0).count }, [3, 3], "gleiche Kontakte bei beiden")
        let today = CivilDay(2027, 3, 9)
        data.settleOpenExpenses(on: today)
        XCTAssertEqual(ExpenseBalance(data.expenses).openCount, 0)
        XCTAssertEqual(data.expenses.filter { $0.statusDay == today }.count, 2, "schon Erledigtes behält sein Datum")
    }

    /// Das Beispiel ersetzt alles, was da ist, statt sich darunterzumischen.
    @MainActor
    func testDemoReplacesExistingData() {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer {
            UserDefaults.standard.removeObject(forKey: "seedDemo")
            try? FileManager.default.removeItem(at: folder)
        }
        let store = DataStore(folder: folder, holidayFile: nil)
        store.update { $0.children = [Child(name: "Ben")] }
        ScreenshotSupport.seedIfRequested(store)
        XCTAssertEqual(store.childNames, ["Ben"], "ohne Startargument bleibt alles")
        UserDefaults.standard.set(true, forKey: "seedDemo")
        ScreenshotSupport.seedIfRequested(store)
        XCTAssertEqual(store.childNames, ["Leo", "Mia"])
        XCTAssertEqual(store.today, ScreenshotSupport.demoDay)
        store.tick()
        XCTAssertEqual(store.today, ScreenshotSupport.demoDay, "die Uhr bleibt stehen")
    }

    func testLetterFindsTheChildByClass() {
        var leo = Child(name: "Leo")
        leo.school = "Grundschule am Park, 2b"
        var mia = Child(name: "Mia")
        mia.school = "Kita Sonnenblume"
        XCTAssertEqual(EventDraft.matchingChild(in: "Elternbrief Klasse 2b", children: [leo, mia]), leo.id)
        XCTAssertNil(EventDraft.matchingChild(in: "Elternbrief Klasse 3a", children: [leo, mia]))
        mia.school = "Vorschule 2b"
        XCTAssertNil(EventDraft.matchingChild(in: "Klasse 2b", children: [leo, mia]), "nicht eindeutig")
    }

    /// Wer hingeht und um wen es geht, kommt im Termin an; ältere Termine ohne diese Angaben bleiben lesbar.
    func testAttendanceReachesTheEvent() throws {
        var draft = EventDraft(title: "Elternabend", day: monday, hasTime: true, minutes: 1140, endMinutes: nil, bring: [],
                               quote: "", uncertainReason: nil)
        XCTAssertEqual(draft.event.attending, [])
        XCTAssertNil(draft.event.childIDs)
        let old = try JSONEncoder.store.encode(draft.event)
        XCTAssertFalse(String(decoding: old, as: UTF8.self).contains("childIDs"))
        XCTAssertNil(try JSONDecoder.store.decode(FamilyEvent.self, from: old).childIDs)
        draft.attendance = .me
        XCTAssertEqual(draft.event.attending, [.me])
        let child = UUID()
        draft.childIDs = [child]
        draft.attendance = .both
        XCTAssertEqual(draft.event.attending, [.me, .other])
        XCTAssertEqual(draft.event.childIDs, [child])
    }
}

import XCTest
@testable import Pendelplan

/// Nachprüfung vom 27.12.2026, Rechnung: Planwechsel, Ferienteilung, Tausch, Geld. Ganze Jahre Tag für Tag;
/// feste Zahlen unabhängig in Python (datetime) nachgerechnet.
final class NachpruefungRechnungTests: XCTestCase {
    private let january = CivilDay(2027, 1, 4)
    private let year = DayRange(CivilDay(2027, 1, 4), CivilDay(2027, 12, 31))

    private func plan(_ model: PlanModel, start: CivilDay, starter: ParentRole = .me) -> CarePlan {
        var plan = CarePlan(model: model, start: start, starter: starter, handoverMinutes: 990)
        plan.validFrom = start
        return plan
    }

    private func calculator(_ data: AppData) -> PlanCalculator {
        PlanCalculator(plan: data.plan!, swaps: data.swaps, past: data.pastPlans ?? [])
    }

    // MARK: N3 Planwechsel

    /// Neuer Rhythmus ohne den Beginn anzufassen: Er gilt ab dem nächsten Wechsel, jede Nacht davor bleibt.
    func testNewRhythmStartsAtTheNextChangeover() {
        let today = CivilDay(2027, 6, 16)
        var data = AppData()
        data.adopt(plan(.weekly, start: january))
        let before = calculator(data)
        var draft = PlanDraft(plan: data.plan!, today: today)
        XCTAssertEqual(draft.start, CivilDay(2027, 6, 21), "vorbelegt: nächster Wechsel")
        draft.model = .twoTwoThree
        let new = draft.plan()
        data.adopt(new)
        let after = calculator(data)
        for day in year.days {
            XCTAssertEqual(after.caretaker(on: day), day < draft.start ? before.caretaker(on: day) : new.baseCaretaker(on: day), day.iso)
        }
        XCTAssertEqual(after.share(in: year).me, 182)
        XCTAssertEqual(before.changedNights(comparedTo: after, before: today), 0)
        XCTAssertEqual(new.baseCaretaker(on: draft.start), before.caretaker(on: draft.start), "wer beginnt, folgt dem bisherigen Plan")
    }

    /// Wechselt es heute, gilt der neue Plan ab heute. Ein Plan, der erst noch beginnt, behält seinen Beginn.
    func testPresetBeginning() {
        let old = plan(.weekly, start: january)
        XCTAssertEqual(PlanDraft(plan: old, today: CivilDay(2027, 6, 21)).start, CivilDay(2027, 6, 21))
        XCTAssertEqual(PlanDraft(plan: old, today: CivilDay(2026, 12, 28)).start, january)
        XCTAssertEqual(PlanDraft(today: january).start, january)
    }

    /// Nur Uhrzeit oder Ort neu, an jedem möglichen Tag des Jahres: Die Reihenfolge der Tage läuft weiter.
    func testSameRhythmKeepsItsOrder() {
        for model in [PlanModel.weekly, .twoTwoThree, .twoTwoFiveFive, .threeFourFourThree, .alternateWeekends] {
            var old = plan(model, start: january)
            if model == .alternateWeekends {
                old.start = CivilDay(2027, 1, 8)
                old.weekendReturnsSunday = true
            }
            for offset in stride(from: 1, to: 360, by: 5) {
                var draft = PlanDraft(plan: old, today: january)
                draft.begin(on: january.adding(days: offset))
                draft.minutes = 1020
                XCTAssertTrue(draft.continuesRhythm)
                var data = AppData()
                data.adopt(old)
                data.adopt(draft.plan())
                let new = calculator(data)
                XCTAssertTrue(year.days.allSatisfy { new.caretaker(on: $0) == old.baseCaretaker(on: $0) }, "\(model) \(offset)")
                XCTAssertEqual(new.plan(on: draft.start).handoverMinutes, 1020)
                XCTAssertEqual(new.plan(on: draft.start.adding(days: -1)).handoverMinutes, 990)
            }
        }
        // Auf Wunsch beginnt derselbe Rhythmus am gewählten Tag von vorn.
        var draft = PlanDraft(plan: plan(.weekly, start: january), today: january)
        draft.begin(on: CivilDay(2027, 6, 16))
        draft.keepsRhythm = false
        XCTAssertEqual(draft.plan().start, CivilDay(2027, 6, 16))
    }

    /// Wer bewusst früher beginnt, bekommt die Zahl der Nächte genannt: 7/7 wird ab 1. Juni 2-2-3, heute ist der 16. Juni.
    func testEarlierBeginningCountsChangedNights() {
        var data = AppData()
        data.adopt(plan(.weekly, start: january))
        let before = calculator(data)
        data.adopt(plan(.twoTwoThree, start: CivilDay(2027, 6, 1)))
        XCTAssertEqual(before.changedNights(comparedTo: calculator(data), before: CivilDay(2027, 6, 16)), 9)
        // Beginnt der Plan vor dem bisherigen, zählen auch Nächte, für die es vorher keinen gab.
        var earlier = AppData()
        earlier.adopt(plan(.weekly, start: january.adding(days: -14)))
        XCTAssertEqual(before.changedNights(comparedTo: calculator(earlier), before: CivilDay(2027, 6, 16)), 14)
    }

    // MARK: K4 Ferienteilung

    private func calculator(_ data: AppData, _ file: SchoolHolidayFile) -> PlanCalculator {
        func ranges(_ rule: HolidayRule) -> [DayRange] { rule.own + (rule.state.map { file.ranges(for: $0) } ?? []) }
        return PlanCalculator(plan: data.plan!, holidays: ranges(data.holidayRule), split: data.holidaySplit, past: data.pastPlans ?? [],
                              pastHolidays: (data.pastHolidays ?? []).map {
                                  PastHolidays(split: $0.rule.split, holidays: ranges($0.rule), until: $0.until)
                              })
    }

    /// Beispiel der Nachprüfung: NRW, 7/7, Januar bis August 2027. Am 1. Juli eingeschaltet, ändert sich nur, was danach kommt.
    func testHolidaySplitStartsToday() throws {
        let file = try XCTUnwrap(SchoolHolidayFile.load())
        let today = CivilDay(2027, 7, 1)
        let range = DayRange(CivilDay(2027, 1, 1), CivilDay(2027, 8, 31))
        var data = AppData()
        data.adopt(plan(.weekly, start: CivilDay(2027, 1, 1)))
        data.state = .NW
        let without = calculator(data, file)
        XCTAssertEqual(without.share(in: range), CareShare(me: 124, other: 119))
        data.changeHolidays(on: today) { $0.holidaySplit.enabled = true }
        let mixed = calculator(data, file)
        XCTAssertEqual(mixed.share(in: range), CareShare(me: 123, other: 120))
        XCTAssertEqual(without.changedNights(comparedTo: mixed, before: today), 0)
        var whole = mixed
        whole.pastHolidays = []
        XCTAssertEqual(whole.share(in: range), CareShare(me: 117, other: 126), "so rechnete die App vorher rückwirkend")
        XCTAssertTrue(DayRange(today, range.end).days.allSatisfy { mixed.caretaker(on: $0) == whole.caretaker(on: $0) })

        // Am selben Tag wieder aus: alles wie vorher. Später aus: Die geteilten Ferien dazwischen bleiben.
        var undone = data
        undone.changeHolidays(on: today) { $0.holidaySplit.enabled = false }
        XCTAssertNil(undone.pastHolidays)
        let later = CivilDay(2027, 9, 10)
        data.changeHolidays(on: later) { $0.holidaySplit.enabled = false }
        XCTAssertEqual(data.pastHolidays?.count, 2)
        XCTAssertEqual(mixed.changedNights(comparedTo: calculator(data, file), before: later), 0)
        data.changeHolidays(on: later.adding(days: 20)) { $0.state = .BY }
        XCTAssertEqual(data.pastHolidays?.count, 2, "ohne Teilung ändert das Bundesland keine Nacht")
    }

    // MARK: K5 Tausch

    /// Vier Tage über Neujahr, drei davon wechseln wirklich: Drei kommen zurück, nicht vier.
    func testNewYearSwapGivesBackThreeNights() {
        let base = PlanCalculator(plan: plan(.weekly, start: CivilDay(2026, 12, 19)))
        var swap = SwapRequest(day: CivilDay(2026, 12, 30), newCaretaker: .me, response: .accepted)
        swap.endDay = CivilDay(2027, 1, 2)
        XCTAssertEqual(base.changingDays(swap), [CivilDay(2026, 12, 30), CivilDay(2026, 12, 31), CivilDay(2027, 1, 1)])
        swap.returnDay = base.returnSuggestion(for: swap)
        let settled = base.settled(swap)
        XCTAssertEqual(settled.movedNights, 3)
        XCTAssertEqual(settled.returnRange?.count, 3)
        var after = base
        after.swaps = [settled]
        let window = DayRange(CivilDay(2026, 12, 19), CivilDay(2027, 12, 31))
        XCTAssertEqual(after.share(in: window), base.share(in: window))
    }

    /// Jeder Tag des Jahres, ein bis neun Tage, alle Rhythmen, beide Richtungen: Die Nächte im Ganzen bleiben gleich.
    func testEverySwapIsBalanced() {
        let window = DayRange(january, january.adding(days: 800))
        for model in [PlanModel.weekly, .twoTwoThree, .twoTwoFiveFive, .threeFourFourThree, .alternateWeekends] {
            let base = PlanCalculator(plan: plan(model, start: january))
            let nights = Dictionary(uniqueKeysWithValues: window.days.map { ($0, base.caretaker(on: $0)) })
            for offset in stride(from: 0, to: 365, by: 3) {
                for length in [1, 2, 3, 4, 7, 9] {
                    for role in ParentRole.allCases {
                        let day = january.adding(days: offset)
                        var swap = SwapRequest(day: day, newCaretaker: role, response: .accepted)
                        swap.endDay = length > 1 ? day.adding(days: length - 1) : nil
                        swap.returnDay = base.returnSuggestion(for: swap)
                        let settled = base.settled(swap)
                        let there = settled.range.days.filter { nights[$0] != role }.count
                        let back = settled.returnRange?.days.filter { nights[$0] == role }.count ?? 0
                        XCTAssertEqual(there, back, "\(model) \(day.iso) \(length) \(role)")
                        XCTAssertEqual(settled.movedNights, there)
                        XCTAssertNil(settled.returnRange.flatMap { $0.intersection(settled.range) })
                        if there == 0 { XCTAssertNil(settled.returnDay) }
                    }
                }
            }
        }
    }

    // MARK: Ältere Daten

    /// Eine Datei ohne die neuen Felder wird gelesen wie bisher und rechnet genauso.
    func testOlderDataReadsWithoutLoss() throws {
        var data = AppData()
        data.adopt(plan(.weekly, start: january))
        var swap = SwapRequest(day: CivilDay(2027, 3, 1), newCaretaker: .other, response: .accepted)
        swap.endDay = CivilDay(2027, 3, 4)
        swap.returnDay = CivilDay(2027, 3, 8)
        data.swaps = [swap]
        data.events = [FamilyEvent(title: "Ausflug", day: CivilDay(2027, 3, 9))]
        let file = try JSONEncoder().encode(data)
        let text = String(decoding: file, as: UTF8.self)
        for key in ["pastHolidays", "\"nights\"", "returnEnd", "endDay\":null"] { XCTAssertFalse(text.contains(key), key) }
        let read = try JSONDecoder().decode(AppData.self, from: file)
        XCTAssertEqual(read.swaps[0].movedNights, 4)
        XCTAssertEqual(read.swaps[0].returnRange, DayRange(CivilDay(2027, 3, 8), CivilDay(2027, 3, 11)))
        XCTAssertEqual(read.events[0].range.count, 1)
        XCTAssertNil(read.pastHolidays)
        XCTAssertEqual(calculator(read).share(in: year), calculator(data).share(in: year))
    }

    // MARK: K1 Geld

    /// Eingabe (`Expense.parts`), Saldo und Anteile stimmen auf den Cent überein, für jeden Betrag und jeden Anteil.
    func testPartsAndBalanceAgreeToTheCent() {
        for cents in Array(1...400) + [999, 1999, 5995, 10001, 123_457] {
            for share in stride(from: 0, through: 100, by: 5) {
                for payer in ParentRole.allCases {
                    let expense = Expense(title: "", amountCents: cents, day: january, category: .other, myShare: share, paidBy: payer)
                    let parts = Expense.parts(cents, myShare: share, paidBy: payer)
                    XCTAssertEqual(parts.me + parts.other, cents)
                    XCTAssertEqual(expense.balanceCents, payer == .me ? parts.other : -parts.me)
                    XCTAssertEqual(ExpenseBalance.share([expense], of: .me), parts.me)
                    XCTAssertEqual(ExpenseBalance.share([expense], of: .other), parts.other)
                }
            }
        }
        // 0,05 € zur Hälfte: Der andere überweist 3 Cent, also stehen bei mir 2.
        XCTAssertTrue(Expense.parts(5, myShare: 50, paidBy: .me) == (2, 3))
        XCTAssertTrue(Expense.parts(5, myShare: 50, paidBy: .other) == (3, 2))
    }

    func testAmountsAreWholeCents() {
        for cents in 0...30_000 where Money2.cents(from: Double(cents) / 100) != cents { XCTFail("\(cents)") }
        XCTAssertEqual(Money2.cents(from: 1.005), 101)
        XCTAssertEqual(Money2.parse("0,29"), 29)
        XCTAssertEqual(Money2.parse("1.234,56"), 123_456)
        XCTAssertNil(Money2.parse(","))
    }

    // MARK: K2 und K3 Beleg

    private func receipt(date: String, currency: String) throws -> DocumentAnalysis {
        let json = """
        {"document_kind":"receipt","title":"Kassenbon","events":[],"note":"",
         "expense":{"present":true,"merchant":"Sport Huber","date":"\(date)","total":59.9,"currency":"\(currency)",
         "category":"clothing","items":[],"child_hint":"","uncertain":false,"uncertain_reason":""}}
        """
        return try JSONDecoder().decode(DocumentAnalysis.self, from: Data(json.utf8))
    }

    func testReceiptAsksForMissingDayAndForeignAmount() throws {
        let normal = try XCTUnwrap(receipt(date: "2027-01-02", currency: "EUR").receiptDraft(children: [], today: january, own: "EUR"))
        XCTAssertFalse(normal.needsDay)
        XCTAssertNil(normal.foreign)
        XCTAssertEqual(normal.expense.amountCents, 5990)
        XCTAssertEqual(normal.expense.day, CivilDay(2027, 1, 2))

        let undated = try XCTUnwrap(receipt(date: "", currency: "EUR").receiptDraft(children: [], today: january, own: "EUR"))
        XCTAssertTrue(undated.needsDay, "heute wird nicht still eingetragen")

        let swiss = try XCTUnwrap(receipt(date: "2027-01-02", currency: "CHF").receiptDraft(children: [], today: january, own: "EUR"))
        XCTAssertEqual(swiss.foreign, ReceiptDraft.Foreign(cents: 5990, code: "CHF"))
        XCTAssertEqual(swiss.expense.amountCents, 0, "59,90 CHF sind nicht 59,90 €")
    }

    // MARK: K8 Mehrere Tage

    func testLastDayIsReadFromTheTitle() {
        let first = CivilDay(2027, 2, 1)
        let fifth = CivilDay(2027, 2, 5)
        for (code, title) in [("de", "Schulfrei bis 5.2."), ("de", "Winterferien 1.–5.2."), ("de", "Ferien bis Fr., 5. Februar"),
                              ("en", "No school until Feb 5"), ("en", "No school until 2/5"), ("fr", "Pas d'école jusqu'au 5 février"),
                              ("es", "Sin clase hasta el 5/2"), ("it", "Niente scuola fino al 5 febbraio"), ("pt", "Sem aulas até 5/2"),
                              ("nl", "Geen school t/m 5-2"), ("pl", "Wolne do 5.02")] {
            XCTAssertEqual(EventDays.last(in: title, from: first, locale: Locale(identifier: code)), fifth, title)
        }
        for title in ["Schulfrei", "Betreuung bis 12.30 Uhr", "Abgabe bis 1.2."] {
            XCTAssertNil(EventDays.last(in: title, from: first, locale: Locale(identifier: "de")), title)
        }
        XCTAssertEqual(EventDays.last(in: "Ferien bis 8.1.", from: CivilDay(2026, 12, 24), locale: Locale(identifier: "de")),
                       CivilDay(2027, 1, 8), "über den Jahreswechsel")
    }

    // MARK: Schulferien

    /// Beim zweiten Abgleich ergänzte freie Tage; sie sind zu kurz, um geteilt zu werden.
    func testSingleDaysFromTheSecondCheck() throws {
        let file = try XCTUnwrap(SchoolHolidayFile.load())
        for (state, day) in [(GermanState.BW, CivilDay(2027, 3, 25)), (.BW, CivilDay(2028, 4, 13)), (.BE, CivilDay(2027, 5, 7)),
                             (.BE, CivilDay(2028, 5, 26)), (.SN, CivilDay(2027, 5, 7)), (.MV, CivilDay(2028, 2, 18))] {
            XCTAssertEqual(file.period(on: day, state: state)?.range?.count, 1, "\(state) \(day.iso)")
        }
    }
}

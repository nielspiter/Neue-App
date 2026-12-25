import XCTest
import PhotoCore
@testable import Pendelplan

/// Neue Logik aus den Platz-1-Entwürfen: Mitgabe, Änderungsspur, Anteile, Foto-Prüfung, Bezahlseite, Schrift.
final class DesignLogicTests: XCTestCase {
    func testPackItemIsCheckedOnlyForOneHandover() {
        var item = PackItem(title: "Rucksack")
        let wednesday = CivilDay(2026, 12, 16)
        XCTAssertFalse(item.isChecked(for: wednesday))
        item.checkedFor = wednesday
        XCTAssertTrue(item.isChecked(for: wednesday))
        XCTAssertFalse(item.isChecked(for: CivilDay(2026, 12, 23)), "bei der nächsten Übergabe wieder offen")
    }

    func testChildChangeTrailAndMeasuredDay() {
        var old = Child(name: "Mia")
        old.clothingSize = "104"
        old.shoeSize = "27"
        old.allergies = "Erdnuss"
        var new = old
        new.clothingSize = "110"
        new.shoeSize = "28"
        new.medications = "Adrenalin-Pen"
        let today = CivilDay(2026, 12, 2)
        let saved = old.recordingChanges(to: new, at: Date(timeIntervalSince1970: 0), today: today)
        let fields = Set(saved.history.map(\.field))
        XCTAssertEqual(fields, ["clothing", "shoes", "medications"])
        XCTAssertEqual(saved.history.first { $0.field == "clothing" }?.old, "104")
        XCTAssertEqual(saved.history.first { $0.field == "clothing" }?.new, "110")
        XCTAssertEqual(saved.sizesMeasured, today)
        // Ohne Änderung keine neuen Einträge, Messdatum bleibt.
        let again = saved.recordingChanges(to: saved, at: Date(timeIntervalSince1970: 60), today: CivilDay(2026, 12, 3))
        XCTAssertEqual(again.history.count, 3)
        XCTAssertEqual(again.sizesMeasured, today)
    }

    func testSharesAddUpToBalance() {
        let expenses = [
            Expense(title: "Winterjacke Leo", amountCents: 5990, day: CivilDay(2026, 12, 14), category: .clothing,
                    myShare: 50, paidBy: .me),
            Expense(title: "Schwimmkurs Leo", amountCents: 2640, day: CivilDay(2026, 12, 10), category: .activities,
                    myShare: 50, paidBy: .me),
            Expense(title: "Kita-Beitrag", amountCents: 18200, day: CivilDay(2026, 12, 1), category: .childcare,
                    myShare: 0, paidBy: .other, status: .paid),
            Expense(title: "Brille Mia", amountCents: 12000, day: CivilDay(2026, 12, 8), category: .health,
                    myShare: 60, paidBy: .me, status: .declined)
        ]
        XCTAssertEqual(ExpenseBalance.share(expenses, of: .me), 4315, "nur offene Posten")
        XCTAssertEqual(ExpenseBalance.share(expenses, of: .other), 4315)
        XCTAssertEqual(ExpenseBalance(expenses).cents, 4315)
        XCTAssertEqual(ExpenseBalance.advanced(expenses, by: .me), 8630)
        XCTAssertEqual(ExpenseBalance.advanced(expenses, by: .other), 0)
    }

    func testUncertainEventIsNotPreselected() {
        let sure = EventDraft(title: "Schulfrei", day: CivilDay(2027, 1, 22), hasTime: false, minutes: 480, endMinutes: nil,
                              bring: [], quote: "Am Freitag, 22. Januar ist schulfrei", uncertainReason: nil)
        var unsure = EventDraft(title: "Elternabend", day: CivilDay(2027, 1, 7), hasTime: true, minutes: 19 * 60,
                                endMinutes: nil, bring: [], quote: "7. Januar, um 19 Uhr", uncertainReason: "Uhrzeit unsicher")
        XCTAssertTrue(sure.selected)
        XCTAssertFalse(unsure.selected)
        XCTAssertEqual(EventDraft.counts([sure, unsure]).take, 1)
        XCTAssertEqual(EventDraft.counts([sure, unsure]).check, 1)
        unsure.confirm()
        XCTAssertTrue(unsure.selected)
        XCTAssertEqual(EventDraft.counts([sure, unsure]).take, 2)
        XCTAssertEqual(EventDraft.counts([sure, unsure]).check, 0)
    }

    /// Der Kern erinnert zwei Tage vor Ende des Gratis-Tests, also an Tag 5 von 7.
    func testTrialReminderTwoDaysBeforeEnd() {
        XCTAssertEqual(Reminders.trialReminderDay(trialDays: AppRecipe.config.subscriptions.trialDays), 5)
    }

    /// Die Häuser zeigen den Anteil, lassen beiden Seiten aber Platz für Name und Zahl.
    func testShareHousesKeepRoomForBoth() {
        XCTAssertEqual(ShareHouses.leftWidth(total: 354, me: 0, other: 0), 175)
        XCTAssertEqual(ShareHouses.leftWidth(total: 354, me: 15, other: 15), 175)
        XCTAssertEqual(ShareHouses.leftWidth(total: 354, me: 60, other: 40), 210, accuracy: 0.01)
        XCTAssertEqual(ShareHouses.leftWidth(total: 354, me: 30, other: 0), 254)
        XCTAssertEqual(ShareHouses.leftWidth(total: 354, me: 1, other: 30), 96)
    }

    /// Die Straße gibt Höhe ab, damit „Heute“ ganz auf den Bildschirm passt, wird aber nie zu flach.
    func testStreetMakesRoom() {
        XCTAssertEqual(StreetLook.weekHeight(room: 0, rest: 0), 192, "noch nicht gemessen")
        XCTAssertEqual(StreetLook.weekHeight(room: 728, rest: 566.4), 161)
        XCTAssertEqual(StreetLook.weekHeight(room: 900, rest: 566), 192)
        XCTAssertEqual(StreetLook.weekHeight(room: 560, rest: 566), 128)
        XCTAssertEqual(StreetLook.fitted(height: 192).roof, 60)
    }

    /// Die Linie über dem Hauptknopf steht nur, solange Inhalt darunter liegt.
    @MainActor
    func testFooterRuleOnlyOverContent() {
        XCTAssertFalse(FooterEdges(contentEnd: 600, barTop: 700).isCovering)
        XCTAssertTrue(FooterEdges(contentEnd: 760, barTop: 700).isCovering)
        XCTAssertFalse(FooterEdges(contentEnd: 760).isCovering)
        var both = FooterEdges(contentEnd: 760)
        FooterEdges.reduce(value: &both) { FooterEdges(barTop: 700) }
        XCTAssertEqual(both, FooterEdges(contentEnd: 760, barTop: 700))
    }

    /// Kalenderwochen: März 2027 beginnt an einem Montag, Mai 2027 an einem Samstag.
    @MainActor
    func testMonthWeeks() {
        let march = MonthGrid.days(first: CivilDay(2027, 3, 1), leading: 0, count: 31, row: 0)
        XCTAssertEqual(march.first, CivilDay(2027, 3, 1))
        XCTAssertEqual(march.last, CivilDay(2027, 3, 7))
        let may = MonthGrid.days(first: CivilDay(2027, 5, 1), leading: 5, count: 31, row: 0)
        XCTAssertEqual(may.filter { $0 == nil }.count, 5)
        XCTAssertEqual(may[5], CivilDay(2027, 5, 1))
        XCTAssertEqual(MonthGrid.days(first: CivilDay(2027, 5, 1), leading: 5, count: 31, row: 5)[0], CivilDay(2027, 5, 31))
    }

    /// Unter dem Kaufknopf stehen Tag der ersten Abbuchung und Preis; ohne Gratis-Tage kein Datum.
    @MainActor
    func testPlusFinePrint() {
        let today = CivilDay(2026, 12, 25)
        XCTAssertEqual(PlusPlan.chargeDay(after: 7, from: today), CivilDay(2027, 1, 1))
        let trial = PlusPlan.finePrint(priceLine: "29,99 € im Jahr", trialDays: 7, today: today)
        XCTAssertTrue(trial.contains(Fmt.day(CivilDay(2027, 1, 1))))
        XCTAssertTrue(trial.contains("29,99 € im Jahr"))
        let plain = PlusPlan.finePrint(priceLine: "3,99 € im Monat", trialDays: 0, today: today)
        XCTAssertTrue(plain.contains("3,99 € im Monat"))
        XCTAssertFalse(plain.contains("2027"))
    }

    /// Eine Erinnerung wird nur zugesagt, wenn sie kommen kann.
    @MainActor
    func testReminderIsOnlyPromisedWhenPossible() {
        XCTAssertNotNil(PlusPlan.reminderText(trialDays: 7, promise: .sure))
        XCTAssertNotNil(PlusPlan.reminderText(trialDays: 7, promise: .ifAllowed))
        XCTAssertNil(PlusPlan.reminderText(trialDays: 7, promise: .none))
        XCTAssertNil(PlusPlan.reminderText(trialDays: 0, promise: .sure))
    }

    /// Das Beispiel auf Ausgaben- und Bezahlseite: Klassenfahrt für 180 €, 60 zu 40, von mir bezahlt.
    @MainActor
    func testSampleAddsUp() {
        let sample = ExpenseSample.items(today: CivilDay(2026, 12, 25))
        XCTAssertEqual(ExpenseBalance(sample).cents, 7200)
        XCTAssertEqual(ExpenseBalance(sample).debtor, .other)
        XCTAssertEqual(ExpenseBalance.advanced(sample, by: .me), 18000)
        XCTAssertEqual(ExpenseBalance.share(sample, of: .me), 10800)
        XCTAssertEqual(ExpenseBalance.share(sample, of: .other), 7200)
    }

    /// Glatte Beträge stehen ohne Nachkommastellen, krumme immer mit.
    func testShortAmounts() {
        XCTAssertFalse(Money2.short(18000).contains("00"))
        XCTAssertEqual(Money2.short(10195), Money2.format(10195))
    }

    /// Lange Wörter begrenzen die Schrift, kurze nicht.
    func testLongWordsLimitTheType() {
        XCTAssertEqual(Style.largestType(for: "Du und Jana", kind: .body), .accessibility3)
        XCTAssertLessThan(Style.largestType(for: "Kalenderdatei", kind: .title), .accessibility3)
        XCTAssertLessThan(Style.largestType(for: "Aufteilungsvereinbarung", kind: .body), .accessibility2)
    }

    func testDatesStayInOneLine() {
        XCTAssertEqual(Fmt.glued("Mi., 16. Dez. 2026"), "Mi., 16.\u{00A0}Dez.\u{00A0}2026")
        XCTAssertEqual(Fmt.glued("Wed, Dec 16, 2026"), "Wed, Dec\u{00A0}16, 2026")
    }

    /// Monatskürzel enden in manchen Sprachen auf einen Punkt: nie zwei Punkte hintereinander.
    func testNoDoubleFullStopInAnyLanguage() {
        let before = UserDefaults.standard.string(forKey: LanguageSettings.storageKey) ?? ""
        defer { LanguageSettings.select(before) }
        for code in LanguageSettings.codes {
            LanguageSettings.select(code)
            for month in 1...12 {
                let day = CivilDay(2027, month, 9)
                for text in [T("today.starts", Fmt.dayShort(day)), Fmt.dayLong(day), Fmt.dayMonth(day)] {
                    let sentence = Fmt.sentence(text)
                    XCTAssertTrue(sentence.hasSuffix("."), sentence)
                    XCTAssertFalse(sentence.contains(".."), sentence)
                }
            }
        }
    }

    /// „Brille, für Mia“, aber nie „Brille Mia, für Mia“.
    func testExpenseTitleNamesChildOnce() {
        XCTAssertEqual(AppData.title("Brille Mia", kids: ["Mia"]), "Brille Mia")
        XCTAssertEqual(AppData.title("Brille", kids: []), "Brille")
        let named = AppData.title("Brille", kids: ["Mia"])
        XCTAssertEqual(named, T("expenses.for", "Brille", "Mia"))
        XCTAssertEqual(named.components(separatedBy: "Mia").count, 2)
        XCTAssertFalse(AppData.title("Schuhe Leo", kids: ["Leo", "Mia"]).hasSuffix("Leo"))
    }

    /// Bei großer Schrift beginnt die Straße mit dem heutigen Haus. 2-2-5-5 ab Mo, 4. Januar 2027.
    func testLargeStreetStartsWithTodaysHouse() {
        let start = CivilDay(2027, 1, 4)
        let calculator = PlanCalculator(plan: CarePlan(model: .twoTwoFiveFive, start: start, starter: .me, handoverMinutes: 990))
        XCTAssertEqual(WeekStreet.largeStart(calculator, today: CivilDay(2027, 3, 9)), CivilDay(2027, 3, 8), "Dienstag: Haus ab Montag")
        XCTAssertEqual(WeekStreet.largeStart(calculator, today: CivilDay(2027, 3, 10)), CivilDay(2027, 3, 10), "Wechseltag")
        XCTAssertEqual(WeekStreet.largeStart(calculator, today: CivilDay(2027, 3, 14)), CivilDay(2027, 3, 14),
                       "mehr als zwei Tage im selben Haus: Die Straße beginnt heute")
        XCTAssertEqual(WeekStreet.largeStart(calculator, today: start.adding(days: 1)), start)
        XCTAssertEqual(WeekStreet.largeStart(calculator, today: start.adding(days: -5)), start, "vor dem Plan: der erste Tag")
    }

    /// Nach dem Foto stehen nur die Wochen mit Terminen da, jede einmal, auch über den Monatswechsel.
    func testWeeksOfNewEvents() {
        let days = [CivilDay(2027, 4, 1), CivilDay(2027, 3, 16), CivilDay(2027, 3, 18), CivilDay(2027, 3, 21)]
        XCTAssertEqual(MonthGrid.mondays(of: days), [CivilDay(2027, 3, 15), CivilDay(2027, 3, 29)])
        XCTAssertEqual(MonthGrid.mondays(of: []), [])
        let turn = MonthMarks(range: DayRange(CivilDay(2026, 12, 28), CivilDay(2027, 1, 3)), state: .BY, events: [], requests: [])
        XCTAssertEqual(turn.feasts, [CivilDay(2027, 1, 1)])
    }

    /// Eine offene Anfrage rahmt nur ihre Tage im gezeigten Bereich, in der Farbe des gewünschten Zuhauses.
    func testRequestMarksItsDays() {
        var swap = SwapRequest(day: CivilDay(2027, 3, 30), newCaretaker: .other)
        swap.endDay = CivilDay(2027, 4, 2)
        let marks = MonthMarks(range: .month(2027, 3), state: nil, events: [], requests: [swap])
        XCTAssertEqual(marks.requests, [CivilDay(2027, 3, 30): .other, CivilDay(2027, 3, 31): .other])
    }

    /// „Jana möchte Sa., 20. März tauschen“: Name und Tag, ohne Jahr, in jeder Sprache.
    func testWishNamesPersonAndDay() {
        let before = UserDefaults.standard.string(forKey: LanguageSettings.storageKey) ?? ""
        defer { LanguageSettings.select(before) }
        let swap = SwapRequest(day: CivilDay(2027, 3, 20), newCaretaker: .other, requestedBy: .other)
        for code in LanguageSettings.codes {
            LanguageSettings.select(code)
            let text = SwapText.wish(swap, other: "Jana")
            XCTAssertTrue(text.contains("Jana"), text)
            XCTAssertTrue(text.contains(Fmt.dayShort(swap.day)), text)
            XCTAssertFalse(text.contains("2027"), text)
        }
    }

    /// Steht der Betrag schon in der Mitgabe, kommt er nicht noch einmal.
    func testCostIsNamedOnce() {
        func draft(_ bring: [String]) -> EventDraft {
            EventDraft(title: "Ausflug", day: CivilDay(2027, 3, 16), hasTime: false, minutes: 480, endMinutes: nil, bring: bring,
                       cost: 800, quote: "", uncertainReason: nil)
        }
        XCTAssertEqual(draft(["8 € Eintritt", "Brotzeit"]).bringWithCost, ["8 € Eintritt", "Brotzeit"])
        XCTAssertEqual(draft(["8,00 Euro"]).bringWithCost.count, 1)
        XCTAssertEqual(draft(["8 Stifte"]).bringWithCost.count, 2, "keine Währung, also kein Betrag")
        XCTAssertEqual(draft(["5 € Eintritt"]).bringWithCost.count, 2, "anderer Betrag")
        XCTAssertEqual(draft([]).bringWithCost.count, 1)
    }

    /// „bei dir“ und „zu Jana“ brechen nicht um.
    func testPlacesStayTogether() {
        let before = UserDefaults.standard.string(forKey: LanguageSettings.storageKey) ?? ""
        defer { LanguageSettings.select(before) }
        for code in LanguageSettings.codes {
            LanguageSettings.select(code)
            for text in [T("at.you"), T("at.other", "Jana"), T("to.other", "Jana")] {
                let last = text.split(separator: " ").last.map(String.init) ?? ""
                XCTAssertNotEqual(last, "Jana", "\(code): \(text)")
                XCTAssertNotEqual(last, "dir", "\(code): \(text)")
            }
        }
    }
}

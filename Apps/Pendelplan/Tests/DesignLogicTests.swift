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

    /// Auf „Heute“ stehen die offenen Sachen oben, sonst bleibt die eigene Reihenfolge.
    func testOpenThingsComeFirst() {
        let day = CivilDay(2027, 3, 10)
        var bag = PackItem(title: "Rucksack")
        bag.checkedFor = day
        var bear = PackItem(title: "Teddy")
        bear.checkedFor = CivilDay(2027, 3, 3)
        let items = [bag, PackItem(title: "Turnbeutel"), bear]
        XCTAssertEqual(PackItem.openFirst(items, for: day).map(\.title), ["Turnbeutel", "Teddy", "Rucksack"])
        XCTAssertEqual(PackItem.openFirst(items, for: CivilDay(2027, 3, 17)).map(\.title), ["Rucksack", "Turnbeutel", "Teddy"])
    }

    /// iPhone SE: Satz, Häuser, Tage, zwei Sachen zum Einpacken und die Anfrage mit ihren Knöpfen sind zusammen im ersten Bild.
    func testLowStreetLeavesRoomForPackingAndRequest() {
        let look = StreetLook.low
        let street: CGFloat = look.height + Style.ground + look.days
        let packing: CGFloat = Style.tap + CGFloat(PackItem.lowLimit) * Style.tap
        XCTAssertLessThanOrEqual(76 + street + packing + 136, 490)
        XCTAssertLessThan(look.days, DayRow.height)
        XCTAssertGreaterThanOrEqual(look.days, 52, "Wochentag und Zahl ganz im Band")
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
        XCTAssertEqual(ShareHouses.leftWidth(total: 354, me: 0, other: 0), 171)
        XCTAssertEqual(ShareHouses.leftWidth(total: 354, me: 15, other: 15), 171)
        XCTAssertEqual(ShareHouses.leftWidth(total: 354, me: 60, other: 40), 205.2, accuracy: 0.01)
        XCTAssertEqual(ShareHouses.leftWidth(total: 354, me: 30, other: 0), 246)
        XCTAssertEqual(ShareHouses.leftWidth(total: 354, me: 1, other: 30), 96)
    }

    /// Auf niedrigen Bildschirmen ist die Straße flacher, damit „Heute“ ganz ins Bild passt.
    func testStreetMakesRoom() {
        XCTAssertEqual(StreetLook.today(room: 0), .week, "noch nicht gemessen")
        XCTAssertEqual(StreetLook.today(room: 700), .week)
        XCTAssertEqual(StreetLook.today(room: 520), .compact)
        XCTAssertEqual(StreetLook.today(room: 510, hasRequest: true), .low, "iPhone SE: Anfrage und Packliste im ersten Bild")
        XCTAssertLessThan(StreetLook.low.height, StreetLook.compact.height)
        let taller: StreetLook = StreetLook.low.taller(by: 25)
        XCTAssertEqual(taller.height, StreetLook.low.height + 25)
        XCTAssertLessThan(taller.windowCenter + taller.windowHeight / 2, taller.nameCenter - taller.nameSize / 2, "Name über den Fenstern")
        XCTAssertLessThan(taller.nameCenter + taller.nameSize / 2, taller.height - taller.roof + 10, "Name unter dem Dach")
        XCTAssertEqual(StreetLook.low.taller(by: 0), .low)
        XCTAssertLessThan(StreetLook.low.taller(by: StreetLook.lowStretch).height, StreetLook.compact.height)
        XCTAssertTrue(StreetLook.hasSmallTitle(room: 510, hasRequest: false))
        XCTAssertFalse(StreetLook.hasSmallTitle(room: 655, hasRequest: true))
        XCTAssertFalse(StreetLook.hasSmallTitle(room: 0, hasRequest: true), "noch nicht gemessen")
        XCTAssertEqual(StreetLook.today(room: 655, hasRequest: true), .compact, "Platz für die Antwort")
        XCTAssertEqual(StreetLook.today(room: 0, hasRequest: true), .week, "noch nicht gemessen")
        XCTAssertLessThan(StreetLook.large.height, StreetLook.compact.height)
    }

    /// Fenster und Tage stehen gleichmäßig in ihrem Haus; zwischen den Häusern ist eine Lücke.
    func testStreetLayout() {
        let runs = [RangeBand.Run(role: .me, count: 2), RangeBand.Run(role: .other, count: 3)]
        let look = StreetLook.week
        let layout = StreetLayout(runs: runs, width: 212, look: look)
        XCTAssertEqual(layout.night, 40)
        XCTAssertEqual(layout.houses.map(\.x), [0, 92])
        XCTAssertEqual(layout.houses.map(\.width), [80, 120])
        XCTAssertEqual(layout.centers.count, 5)
        XCTAssertEqual(layout.centers[0] + layout.centers[1], 80, accuracy: 0.01, "mittig im Haus")
        XCTAssertEqual(layout.centers[3], 152, accuracy: 0.01)
        XCTAssertEqual(layout.roofLine(at: 3, look: look) ?? 0, look.height - look.roof / 2, accuracy: 0.01, "Mitte des Pultdachs")
        XCTAssertNil(layout.roofLine(at: 9, look: look))
        let gap = StreetLayout(runs: [RangeBand.Run(role: nil, count: 1), RangeBand.Run(role: .me, count: 1)], width: 100, look: look)
        XCTAssertEqual(gap.houses.count, 1, "ohne Plan kein Haus")
        XCTAssertNil(gap.roofLine(at: 0, look: look))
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
    func testMonthWeeks() {
        let march = MonthGrid.weeks(of: CivilDay(2027, 3, 9))
        XCTAssertEqual(march.count, 5)
        XCTAssertEqual(march[0].first, CivilDay(2027, 3, 1))
        XCTAssertEqual(march[4].last, CivilDay(2027, 4, 4), "Tage des Nachbarmonats füllen die Woche")
        let may = MonthGrid.weeks(of: CivilDay(2027, 5, 1))
        XCTAssertEqual(may.count, 6)
        XCTAssertEqual(may[0].first, CivilDay(2027, 4, 26))
        XCTAssertEqual(may[5].first, CivilDay(2027, 5, 31))
        XCTAssertTrue(may.allSatisfy { $0.count == 7 })
        XCTAssertEqual(MonthGrid.weeks(of: CivilDay(2027, 2, 1)).count, 4)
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

    /// „Heute“ zeigt den laufenden und den nächsten Aufenthalt ganz. 2-2-5-5 ab Mo, 4. Januar 2027.
    func testStayPages() {
        let start = CivilDay(2027, 1, 4)
        let calculator = PlanCalculator(plan: CarePlan(model: .twoTwoFiveFive, start: start, starter: .me, handoverMinutes: 990))
        let pages = StayPages.make(calculator, today: CivilDay(2027, 3, 9), count: 3)
        XCTAssertEqual(pages[0], DayRange(CivilDay(2027, 3, 5), CivilDay(2027, 3, 14)))
        XCTAssertEqual(pages[1], DayRange(CivilDay(2027, 3, 15), CivilDay(2027, 3, 18)))
        XCTAssertEqual(pages[2].start, CivilDay(2027, 3, 19))
        XCTAssertEqual(StayPages.make(calculator, today: start.adding(days: -5), count: 1)[0].start, start, "vor dem Plan")
        // Lange Aufenthalte: höchstens 14 Nächte, die erste Seite ab heute.
        var long = CarePlan(model: .custom, start: start, starter: .me, handoverMinutes: 990)
        long.customPattern = Array(repeating: true, count: 20) + Array(repeating: false, count: 8)
        let wide = StayPages.make(PlanCalculator(plan: long), today: start.adding(days: 3), count: 4)
        XCTAssertEqual(wide[0].start, start.adding(days: 3))
        XCTAssertTrue(wide.allSatisfy { $0.count <= StayPages.limit })
        for (page, next) in zip(wide, wide.dropFirst()) { XCTAssertEqual(next.start, page.end.adding(days: 1), "ohne Lücke") }
    }

    func testFeastsOverTheYearEnd() {
        let turn = MonthMarks(range: DayRange(CivilDay(2026, 12, 28), CivilDay(2027, 1, 3)), state: .BY, events: [], requests: [])
        XCTAssertEqual(turn.feasts, [CivilDay(2027, 1, 1)])
    }

    /// Die Straße unter dem Brief: ganze Aufenthalte, höchstens 14 Nächte; Linien nur, wenn rechts Platz für den Titel ist.
    func testLetterStreet() {
        let plan = CarePlan(model: .twoTwoFiveFive, start: CivilDay(2027, 1, 4), starter: .me, handoverMinutes: 990)
        let calculator = PlanCalculator(plan: plan)
        let days = [CivilDay(2027, 3, 16), CivilDay(2027, 3, 18), CivilDay(2027, 3, 19)]
        let range = LetterStreet.range(of: days, calculator: calculator)
        XCTAssertEqual(range, DayRange(CivilDay(2027, 3, 15), CivilDay(2027, 3, 23)))
        XCTAssertTrue(LetterStreet.hasRoom(for: days, in: DayRange(CivilDay(2027, 3, 15), CivilDay(2027, 3, 23))))
        XCTAssertFalse(LetterStreet.hasRoom(for: days + [CivilDay(2027, 3, 17)], in: DayRange(CivilDay(2027, 3, 15), CivilDay(2027, 3, 23))),
                       "vier Termine als Zeilen")
        XCTAssertFalse(LetterStreet.hasRoom(for: [days[0], days[0]], in: DayRange(CivilDay(2027, 3, 15), CivilDay(2027, 3, 23))))
        XCTAssertNil(LetterStreet.range(of: [days[0], CivilDay(2027, 5, 2)], calculator: calculator), "zu weit auseinander")
        XCTAssertNil(LetterStreet.range(of: [CivilDay(2026, 12, 1)], calculator: calculator), "vor dem Plan")
        XCTAssertNil(LetterStreet.range(of: [], calculator: calculator))
        // Letzte Nacht des Aufenthalts: Der nächste kommt dazu, damit der Titel Platz hat.
        XCTAssertEqual(LetterStreet.range(of: [CivilDay(2027, 3, 16)], calculator: calculator), DayRange(CivilDay(2027, 3, 15), CivilDay(2027, 3, 18)))
    }

    func testShortEventTitle() {
        let club = EventDraft.split("Elternabend Klasse 2b", letter: "Elternbrief Klasse 2b")
        XCTAssertEqual(club.title, "Elternabend")
        let free = EventDraft.split("Schulfrei (Lehrerfortbildung)", letter: "Elternbrief Klasse 2b")
        XCTAssertEqual(free.title, "Schulfrei")
        XCTAssertEqual(free.extra, "Lehrerfortbildung")
        XCTAssertEqual(EventDraft.split("Elternabend", letter: "Elternabend").title, "Elternabend", "nie leer")
        XCTAssertEqual(EventDraft.split("", letter: "").title, "")
    }

    // MARK: Stelle im Brief

    /// Die Zeile mit der Uhrzeit, auch wenn die Erkennung sie verschmiert liest.
    func testLetterLine() {
        let quote = "Elternabend am Donnerstag, 18. März, um 19 Uhr im Klassenzimmer."
        let pattern = LetterFinder.timePattern(minutes: 19 * 60)
        var lines = ["Ausflug in den Tierpark am Dienstag, 16. März,", "um 8 Uhr. Bitte 8 € mitgeben.", "Elternabend",
                     "Elternabend am Donnerstag, 18. März, um 19 Uhr", "im Klassenzimmer.", "Am Freitag, 19. März, findet kein Unterricht statt."]
        XCTAssertEqual(LetterFinder.bestLine(quote: quote, pattern: pattern, lines: lines), 3)
        lines[3] = "Elternabend am Donnerstag, 18. März, um I9 Uhr"
        XCTAssertEqual(LetterFinder.bestLine(quote: quote, pattern: pattern, lines: lines), 3, "ohne lesbare Uhrzeit die ganze Zeile")
        XCTAssertNil(LetterFinder.bestLine(quote: "Sommerfest am Samstag", pattern: pattern, lines: ["Liebe Eltern,", "viele Grüße"]))
        XCTAssertNil(LetterFinder.bestLine(quote: "", pattern: pattern, lines: lines))
    }

    /// Verwischte Uhrzeit: Der Rahmen steht hinter „um“, nicht um die ganze Zeile.
    func testUnreadableValueStandsBehindTheWordBeforeIt() throws {
        let quote = "Elternabend am Donnerstag, 18. März, um 19 Uhr im Klassenzimmer."
        let pattern = LetterFinder.timePattern(minutes: 19 * 60)
        func tail(_ line: String) -> String? { LetterFinder.gap(in: line, quote: quote, pattern: pattern).map { String(line[$0.start...]) } }
        XCTAssertEqual(tail("Elternabend am Donnerstag, 18. März, um"), "")
        XCTAssertEqual(tail("Elternabend am Donnerstag, 18. März, um I9 Uhr"), " I9 Uhr")
        XCTAssertNil(tail("im Klassenzimmer."))
        XCTAssertEqual(LetterFinder.gap(in: "18. März, um", quote: quote, pattern: pattern)?.count, 6)
        let line = CGRect(x: 0.1, y: 0.5, width: 0.6, height: 0.02)
        let spot = LetterFinder.extended(line: line, length: 40, count: 6, rise: 0)
        let value = try XCTUnwrap(spot.value)
        XCTAssertGreaterThan(value.minX, line.maxX)
        XCTAssertLessThanOrEqual(value.maxX, 1)
        XCTAssertEqual(spot.line.maxX, value.maxX, accuracy: 0.001, "die Zeile reicht bis zur Uhrzeit, also schneidet der Ausschnitt sie nicht ab")
        XCTAssertNil(LetterFinder.extended(line: CGRect(x: 0, y: 0, width: 1, height: 0.02), length: 40, count: 6, rise: 0).value)
    }

    func testValueInLine() {
        func hit(_ line: String, _ pattern: String) -> String? { LetterFinder.valueRange(in: line, pattern: pattern).map { String(line[$0]) } }
        let evening = LetterFinder.timePattern(minutes: 19 * 60)
        XCTAssertEqual(hit("am 18. März, um 19 Uhr im", evening), "19 Uhr")
        XCTAssertEqual(hit("ab 19.00 Uhr", evening), "19.00 Uhr")
        XCTAssertEqual(hit("at 7:00 pm", evening), "7:00 pm")
        XCTAssertEqual(hit("à 19h00", evening), "19h00")
        XCTAssertNil(hit("Am Freitag, 19. März", evening), "ein Datum ist keine Uhrzeit")
        XCTAssertNil(hit("Raum 119", evening))
        XCTAssertEqual(hit("Beginn 8:15 Uhr", LetterFinder.timePattern(minutes: 495)), "8:15 Uhr")
        XCTAssertNil(hit("um 8 Uhr", LetterFinder.timePattern(minutes: 495)))
        let day = LetterFinder.dayPattern(CivilDay(2027, 3, 18), month: "März")
        XCTAssertEqual(hit("Donnerstag, 18. März, um", day), "18. März")
        XCTAssertEqual(hit("Do 18.03. um", day), "18.03")
        XCTAssertNil(hit("um 18 Uhr", day))
        XCTAssertEqual(hit("on March 18 at", LetterFinder.dayPattern(CivilDay(2027, 3, 18), month: "March")), "March 18")
    }

    /// Drei schiefe Zeilen aus Balken statt Wörtern; die mittlere endet mit zwei kurzen Wörtern wie „19 Uhr“.
    private func slantedLetter(_ degrees: Double, lines: [[ClosedRange<Double>]]) throws -> GrayPhoto {
        let angle = degrees * .pi / 180
        var pixels = [UInt8](repeating: 210, count: 800 * 600)
        for y in 0..<600 {
            for x in 0..<800 {
                let across = Double(x) - 400
                let down = Double(y) - 300
                let column = across * cos(angle) + down * sin(angle)
                let row = down * cos(angle) - across * sin(angle)
                for (index, line) in lines.enumerated() {
                    let middle = Double(index - 1) * 40
                    if abs(row - middle) <= 10, line.contains(where: { $0.contains(column) }) { pixels[y * 800 + x] = 50 }
                }
            }
        }
        return try XCTUnwrap(GrayPhoto(width: 800, height: 600, pixels: pixels))
    }

    /// Mit mehr Platz stehen zwei ganze Zeilen darüber und darunter; gibt es keine weitere, bleibt es bei einer.
    func testLetterStripShowsMoreOfTheLetter() throws {
        let middle: [ClosedRange<Double>] = [-200 ... -80, -70 ... 90, 100 ... 130, 140 ... 190]
        let spot = LetterSpot(line: CGRect(x: 0.25, y: 0.45, width: 0.4875, height: 0.1), value: nil)
        let few = try slantedLetter(0, lines: [[-200 ... -50], middle, [-200 ... 20]])
        let one = try XCTUnwrap(LetterStrip(photo: few, spot: spot))
        XCTAssertEqual(try XCTUnwrap(LetterStrip(photo: few, spot: spot, lines: 2)).height, one.height)
        let many = try slantedLetter(0, lines: [[-200 ... -50], middle, [-200 ... 20], [-200 ... 150]])
        let two = try XCTUnwrap(LetterStrip(photo: many, spot: spot, lines: 2))
        XCTAssertEqual(Double(two.height - one.height), 40, accuracy: 4)
    }

    /// Der Ausschnitt steht gerade, und die Markierung umschließt die Angabe ganz, auch wenn die Texterkennung daneben liegt.
    func testLetterStripIsStraightAndFramesWholeWords() throws {
        let middle: [ClosedRange<Double>] = [-200 ... -80, -70 ... 90, 100 ... 130, 140 ... 190]
        let photo = try slantedLetter(-3, lines: [[-200 ... -50], middle, [-200 ... 20]])
        let line = CGRect(x: 0.25, y: 0.45, width: 0.4875, height: 0.1)
        for shift in [-0.012, 0, 0.012] {
            let value = CGRect(x: 0.625 + shift, y: 0.47, width: 0.1125, height: 0.04)
            let strip = try XCTUnwrap(LetterStrip(photo: photo, spot: LetterSpot(line: line, value: value)))
            XCTAssertEqual(strip.angle, -3, accuracy: 0.5)
            XCTAssertEqual(strip.lineHeight, 21, accuracy: 4)
            XCTAssertGreaterThan(strip.height, 90, "die Zeilen darüber und darunter ganz")
            XCTAssertLessThan(strip.height, 115)
            // Der linke Rand liegt etwas vor dem ersten Wort bei -200.
            let start = strip.mark.minX - 200 - 0.35 * strip.lineHeight
            XCTAssertGreaterThan(start, 90, "schneidet das Wort davor nicht an")
            XCTAssertLessThan(start, 100)
            XCTAssertGreaterThan(start + strip.mark.width, 190, "umschließt das letzte Wort")
            XCTAssertLessThanOrEqual(strip.mark.maxX, CGFloat(strip.width) + 1)
            XCTAssertEqual(strip.pixels.count, strip.width * strip.height)
        }
        XCTAssertNotNil(LetterStrip(photo: photo, spot: LetterSpot(line: line, value: nil)))
        let blank = try slantedLetter(0, lines: [])
        XCTAssertNil(LetterStrip(photo: blank, spot: LetterSpot(line: line, value: nil)), "ohne Schrift zeigt die Seite Foto und Satz")
    }

    /// Die vergrößerte Stelle: nur die gefragte Zeile, weniger Wörter, dieselbe Angabe ganz markiert, blasse Schrift kräftiger.
    func testCloseUpShowsOnlyTheAskedPlace() throws {
        let middle: [ClosedRange<Double>] = [-200 ... -80, -70 ... 90, 100 ... 130, 140 ... 190]
        let photo = try slantedLetter(0, lines: [[-200 ... -50], middle, [-200 ... 20]])
        let line = CGRect(x: 0.25, y: 0.45, width: 0.4875, height: 0.1)
        let spot = LetterSpot(line: line, value: CGRect(x: 0.625, y: 0.47, width: 0.1125, height: 0.04))
        let page = try XCTUnwrap(StraightPage(photo: photo, line: line))
        let whole = try XCTUnwrap(LetterStrip(page: page, spot: spot, reach: 25, lines: 1))
        let close = try XCTUnwrap(LetterStrip(page: page, spot: spot, reach: 6, lines: 0, isStrong: true))
        XCTAssertLessThan(close.height, whole.height / 2, "ohne die Zeilen darüber und darunter")
        XCTAssertLessThan(close.width, whole.width)
        XCTAssertEqual(close.mark.width, whole.mark.width, accuracy: 1, "dieselbe Angabe")
        XCTAssertGreaterThanOrEqual(close.mark.minX, -1)
        XCTAssertLessThanOrEqual(close.mark.maxX, CGFloat(close.width) + 1)
        XCTAssertTrue(LetterCut.isWorthIt(whole: 24, close: 10))
        XCTAssertFalse(LetterCut.isWorthIt(whole: 12, close: 10), "fast gleich groß: nicht doppelt zeigen")
    }

    /// Lange Zeile: ganze Wörter um die Angabe, zuerst die davor.
    func testLongLineKeepsWholeWords() {
        let words = [0, 100, 200, 300, 400].map { StraightPage.Span(start: $0, end: $0 + 90) }
        let mark = LetterStrip.marked(words, value: StraightPage.Span(start: 310, end: 380))
        XCTAssertEqual(mark, StraightPage.Span(start: 300, end: 390))
        XCTAssertEqual(LetterStrip.shortened(words, around: mark, most: 200), StraightPage.Span(start: 200, end: 390))
        XCTAssertEqual(LetterStrip.shortened(words, around: mark, most: 400), StraightPage.Span(start: 0, end: 390))
        XCTAssertEqual(LetterFinder.flipped(CGRect(x: 0, y: 0.75, width: 0.5, height: 0.25)).minY, 0)
    }

    func testAllergyFillsTheWidthButKeepsWords() {
        XCTAssertGreaterThan(AllergyBox.size(for: "Erdnuss"), 70)
        XCTAssertLessThan(AllergyBox.size(for: "Hühnereiweißallergie"), 34)
        XCTAssertLessThanOrEqual(AllergyBox.size(for: "Erdnuss, Milch, Haselnuss, Ei"), 40)
    }

    func testCountWord() {
        let before = UserDefaults.standard.string(forKey: LanguageSettings.storageKey) ?? ""
        defer { LanguageSettings.select(before) }
        LanguageSettings.select("de")
        XCTAssertEqual(Fmt.countWord(3), "Drei")
        XCTAssertEqual(Fmt.countWord(14), "14")
    }

    // MARK: Tausch

    /// Ein Tausch bringt genauso viele Nächte zurück; erst die Zustimmung ändert den Plan.
    func testSwapGivesTheDayBack() throws {
        let plan = CarePlan(model: .twoTwoFiveFive, start: CivilDay(2027, 1, 4), starter: .me, handoverMinutes: 990)
        let calculator = PlanCalculator(plan: plan)
        var swap = SwapRequest(day: CivilDay(2027, 3, 20), newCaretaker: .other, requestedBy: .other)
        XCTAssertEqual(calculator.returnSuggestion(for: swap), CivilDay(2027, 3, 27), "eine Woche später, sonst wäre es dort")
        swap.returnDay = CivilDay(2027, 3, 27)
        XCTAssertEqual(swap.caretaker(on: CivilDay(2027, 3, 20)), .other)
        XCTAssertEqual(swap.caretaker(on: CivilDay(2027, 3, 27)), .me)
        XCTAssertNil(swap.caretaker(on: CivilDay(2027, 3, 21)))
        XCTAssertEqual(SwapHouses.parts(swap).map(\.role), [.other, .me])
        let before = calculator.share(in: .month(2027, 3))
        XCTAssertEqual(PlanCalculator(plan: plan, swaps: [swap]).share(in: .month(2027, 3)), before)
        swap.response = .accepted
        let changed = PlanCalculator(plan: plan, swaps: [swap])
        XCTAssertEqual(changed.caretaker(on: CivilDay(2027, 3, 20)), .other)
        XCTAssertEqual(changed.caretaker(on: CivilDay(2027, 3, 27)), .me)
        XCTAssertEqual(changed.share(in: .month(2027, 3)), before, "Die Nächte gleichen sich aus")
        // Ältere Einträge ohne Ausgleich bleiben lesbar.
        swap.returnDay = nil
        let old = try JSONEncoder.store.encode(swap)
        XCTAssertFalse(String(decoding: old, as: UTF8.self).contains("returnDay"))
        XCTAssertNil(try JSONDecoder.store.decode(SwapRequest.self, from: old).returnDay)
    }

    /// Die Anfrage zeigt ganze Wochenenden, vorher und nachher, auch wenn der Tausch schon im Plan steht.
    func testSwapShowsWeekendsBeforeAndAfter() {
        let plan = CarePlan(model: .twoTwoFiveFive, start: CivilDay(2027, 1, 4), starter: .me, handoverMinutes: 990)
        var swap = SwapRequest(day: CivilDay(2027, 3, 20), newCaretaker: .other, requestedBy: .other)
        swap.returnDay = CivilDay(2027, 3, 27)
        let windows = SwapHouses.windows(swap)
        XCTAssertEqual(windows, [DayRange(CivilDay(2027, 3, 19), CivilDay(2027, 3, 21)), DayRange(CivilDay(2027, 3, 26), CivilDay(2027, 3, 28))])
        for response in [SwapResponse.pending, .accepted] {
            swap.response = response
            let calculator = PlanCalculator(plan: plan, swaps: [swap])
            XCTAssertEqual(SwapHouses.roles(swap, calculator: calculator, in: windows[0], after: false), [.me, .me, .me])
            XCTAssertEqual(SwapHouses.roles(swap, calculator: calculator, in: windows[0], after: true), [.me, .other, .me])
            XCTAssertEqual(SwapHouses.roles(swap, calculator: calculator, in: windows[1], after: true), [.other, .me, .other])
        }
        // Am selben Wochenende: nur ein Zeitraum.
        swap.returnDay = CivilDay(2027, 3, 21)
        XCTAssertEqual(SwapHouses.windows(swap).count, 1)
    }

    /// Vergangene Tage und der Nachbarmonat bekommen je einen eigenen Schleier.
    func testVeilsJoinEqualDays() {
        XCTAssertEqual(WeekHouses.veils([0.7, 0, 0, 0.86, 0.86, 0.86, 0.86]),
                       [WeekHouses.Veil(id: 0, last: 0, strength: 0.7), WeekHouses.Veil(id: 3, last: 6, strength: 0.86)])
        XCTAssertTrue(WeekHouses.veils([0, 0, 0]).isEmpty)
    }

    /// Eine Zeile, die halb unter dem Knopf läge, beginnt erst unter der Kante.
    func testFoldNeverCutsARow() {
        XCTAssertEqual(FoldLayout.gaps(heights: [100, 60, 60], takesSlack: [false, true, false], fold: 190), [0, 30, 0])
        XCTAssertEqual(FoldLayout.gaps(heights: [100, 60, 60], takesSlack: [false, true, false], fold: 160), [0, 0, 0], "passt genau")
        XCTAssertEqual(FoldLayout.gaps(heights: [100, 60, 60], takesSlack: [false, true, false], fold: 0), [0, 0, 0], "nicht gemessen")
    }

    /// Die Nachricht an den anderen Elternteil nennt beide Tage, aber nie die eigene Notiz.
    func testSwapMessage() {
        let before = UserDefaults.standard.string(forKey: LanguageSettings.storageKey) ?? ""
        defer { LanguageSettings.select(before) }
        var swap = SwapRequest(day: CivilDay(2027, 3, 20), newCaretaker: .other, requestedBy: .other, note: "Geheim")
        swap.returnDay = CivilDay(2027, 3, 27)
        for code in LanguageSettings.codes {
            LanguageSettings.select(code)
            swap.response = .accepted
            for text in [SwapText.question(swap), SwapText.reply(swap)] {
                XCTAssertTrue(text.contains(Fmt.dayShort(swap.day)), text)
                XCTAssertTrue(text.contains(Fmt.dayShort(CivilDay(2027, 3, 27))), text)
                XCTAssertFalse(text.contains("Geheim"), text)
                XCTAssertFalse(text.contains("%"), text)
            }
            XCTAssertTrue(SwapText.summary(swap, other: "Jana").contains(Fmt.dayShort(CivilDay(2027, 3, 27))))
            swap.response = .declined
            XCTAssertTrue(SwapText.reply(swap).contains(Fmt.dayShort(swap.day)))
        }
    }

    /// Eine offene Anfrage rahmt nur ihre Tage im gezeigten Bereich, in der Farbe des gewünschten Zuhauses.
    func testRequestMarksItsDays() {
        var swap = SwapRequest(day: CivilDay(2027, 3, 30), newCaretaker: .other)
        swap.endDay = CivilDay(2027, 4, 2)
        let marks = MonthMarks(range: .month(2027, 3), state: nil, events: [], requests: [swap])
        XCTAssertEqual(marks.requests, [CivilDay(2027, 3, 30): .other, CivilDay(2027, 3, 31): .other])
        swap.endDay = nil
        swap.returnDay = CivilDay(2027, 3, 24)
        let both = MonthMarks(range: .month(2027, 3), state: nil, events: [], requests: [swap])
        XCTAssertEqual(both.requests, [CivilDay(2027, 3, 30): .other, CivilDay(2027, 3, 24): .me], "auch der Tag, der zurückkommt")
    }

    /// „Jana möchte die Kinder am Sa., 20. März“: Name und Tag, ohne Jahr, in jeder Sprache.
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

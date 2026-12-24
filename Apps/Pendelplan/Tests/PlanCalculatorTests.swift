import XCTest
@testable import Pendelplan

/// Plan-Rechner gegen Hand-Rechnung: März 2027 (31 Tage), Start Montag 1.3.2027.
/// Rechenweg je Modell steht im Kommentar; Prozent kaufmännisch gerundet, zusammen 100.
final class PlanCalculatorTests: XCTestCase {
    private let march = DayRange.month(2027, 3)
    private let monday = CivilDay(2027, 3, 1)

    private func plan(_ model: PlanModel, starter: ParentRole = .me, start: CivilDay? = nil) -> CarePlan {
        CarePlan(model: model, start: start ?? monday, starter: starter, handoverMinutes: 16 * 60 + 30)
    }

    func testCivilDayBasics() {
        XCTAssertEqual(CivilDay(1970, 1, 1).ordinal, 0)
        XCTAssertEqual(CivilDay(2027, 3, 1).ordinal, 20_878)
        XCTAssertEqual(CivilDay(ordinal: 20_878), CivilDay(2027, 3, 1))
        XCTAssertEqual(CivilDay(2027, 3, 1).isoWeekday, 1) // Montag
        XCTAssertEqual(CivilDay(2027, 3, 5).isoWeekday, 5) // Freitag
        XCTAssertEqual(CivilDay(2024, 2, 28).adding(days: 1), CivilDay(2024, 2, 29))
        XCTAssertEqual(CivilDay(2026, 12, 31).adding(days: 1), CivilDay(2027, 1, 1))
        XCTAssertEqual(CivilDay(iso: "2027-05-27"), CivilDay(2027, 5, 27))
        XCTAssertNil(CivilDay(iso: "2027-02-30"))
        XCTAssertEqual(march.count, 31)
    }

    /// 7/7: Tage 0–6 ich, 7–13 andere, 14–20 ich, 21–27 andere, 28–30 ich → 17 : 14 → 55 % : 45 %.
    func testWeekly() {
        let share = PlanCalculator(plan: plan(.weekly)).share(in: march)
        XCTAssertEqual(share, CareShare(me: 17, other: 14))
        XCTAssertEqual(share.percentMe, 55)
        XCTAssertEqual(share.percentOther, 45)
    }

    /// 2-2-3 (A A B B A A A | B B A A B B B): je 14 Tage 7:7, Rest 29.–31.3. = Index 0,1,2 = ich, ich, andere → 16 : 15.
    func testTwoTwoThree() {
        let share = PlanCalculator(plan: plan(.twoTwoThree)).share(in: march)
        XCTAssertEqual(share, CareShare(me: 16, other: 15))
        XCTAssertEqual(share.percentMe, 52)
        XCTAssertEqual(share.percentOther, 48)
    }

    /// 2-2-5-5 (A A B B A A A A A B B B B B): 28 Tage 14:14, Rest Index 0,1,2 = ich, ich, andere → 16 : 15.
    func testTwoTwoFiveFive() {
        let calculator = PlanCalculator(plan: plan(.twoTwoFiveFive))
        let share = calculator.share(in: march)
        XCTAssertEqual(share, CareShare(me: 16, other: 15))
        XCTAssertEqual(share.percentMe, 52)
        XCTAssertEqual(calculator.caretaker(on: CivilDay(2027, 3, 3)), .other) // Mittwoch
        XCTAssertEqual(calculator.caretaker(on: CivilDay(2027, 3, 6)), .me)    // erstes Wochenende bei mir
        XCTAssertEqual(calculator.caretaker(on: CivilDay(2027, 3, 13)), .other) // zweites Wochenende beim anderen
        // Übergaben im März (der 1. ist der erste Tag des Plans, keine Übergabe): 3., 5., 10., 15., 17., 19., 24., 29., 31.
        let days = calculator.changeovers(in: march).map(\.day.day)
        XCTAssertEqual(days, [3, 5, 10, 15, 17, 19, 24, 29, 31])
    }

    /// 3-4-4-3 (A A A B B B B A A A A B B B): je 14 Tage 7:7, Rest 29.–31.3. = Index 0,1,2 = ich → 17 : 14.
    func testThreeFourFourThree() {
        let model = plan(.threeFourFourThree)
        let calculator = PlanCalculator(plan: model)
        XCTAssertEqual(calculator.share(in: DayRange(monday, monday.adding(days: 13))), CareShare(me: 7, other: 7))
        let share = calculator.share(in: march)
        XCTAssertEqual(share, CareShare(me: 17, other: 14))
        XCTAssertEqual(share.percentMe, 55)
        XCTAssertEqual(calculator.caretaker(on: CivilDay(2027, 3, 3)), .me)
        XCTAssertEqual(calculator.caretaker(on: CivilDay(2027, 3, 4)), .other)
        XCTAssertEqual(calculator.caretaker(on: CivilDay(2027, 3, 11)), .me)
        XCTAssertEqual(calculator.caretaker(on: CivilDay(2027, 3, 12)), .other)
        // Übergaben im März: 4., 8., 12., 15., 18., 22., 26., 29.
        XCTAssertEqual(calculator.changeovers(in: march).map(\.day.day), [4, 8, 12, 15, 18, 22, 26, 29])
        // Abschnitte für den Satz im Assistenten: 3 – 4 – 4 – 3 Tage.
        let segments = model.cycleSegments()
        XCTAssertEqual(segments.map(\.days), [3, 4, 4, 3])
        XCTAssertEqual(segments.map(\.role), [.me, .other, .me, .other])
        XCTAssertEqual(segments[1].first, CivilDay(2027, 3, 4))
        XCTAssertEqual(segments[1].last, CivilDay(2027, 3, 7))
        XCTAssertEqual(PlanModel.templates.count, 6)
        XCTAssertTrue(PlanModel.templates.contains(.threeFourFourThree))
        XCTAssertFalse(PlanModel.templates.contains(.nest), "Nest ist ein Zusatz, kein Rhythmus")
    }

    /// Nest als Zusatz: Rhythmus 2-2-5-5 bleibt, Ort „Nest“.
    func testNestHomeWithAnyRhythm() {
        var nest = plan(.twoTwoFiveFive)
        XCTAssertFalse(nest.isNest)
        nest.nestHome = true
        XCTAssertTrue(nest.isNest)
        XCTAssertEqual(PlanCalculator(plan: nest).share(in: march), CareShare(me: 16, other: 15))
    }

    /// Jedes 2. Wochenende, Wohnsitz bei mir, erstes Wochenende Fr 5.3.: beim anderen 5.–7.3. und 19.–21.3. → 25 : 6.
    func testAlternateWeekends() {
        var weekend = plan(.alternateWeekends, start: CivilDay(2027, 3, 5))
        weekend.residence = .me
        let calculator = PlanCalculator(plan: weekend)
        let share = calculator.share(in: march)
        XCTAssertEqual(share, CareShare(me: 25, other: 6))
        XCTAssertEqual(share.percentMe, 81)
        XCTAssertEqual(share.percentOther, 19)
        XCTAssertEqual(calculator.caretaker(on: CivilDay(2027, 3, 4)), .me)
        XCTAssertEqual(calculator.caretaker(on: CivilDay(2027, 3, 7)), .other)
        XCTAssertEqual(calculator.caretaker(on: CivilDay(2027, 3, 8)), .me)
        XCTAssertEqual(calculator.caretaker(on: CivilDay(2027, 3, 14)), .me) // dazwischen kein Wochenende
    }

    /// Nestmodell wie 7/7, der andere Elternteil beginnt → 14 : 17 → 45 % : 55 %; Ort „Nest“.
    func testNest() {
        let nest = plan(.nest, starter: .other)
        let share = PlanCalculator(plan: nest).share(in: march)
        XCTAssertEqual(share, CareShare(me: 14, other: 17))
        XCTAssertEqual(share.percentMe, 45)
        XCTAssertTrue(nest.isNest)
    }

    /// Eigenes Muster [ich, ich, ich, andere]: Index 3 jeden 4. Tag beim anderen → 7 Tage (4., 8., … 28.3.) → 24 : 7.
    func testCustomPattern() {
        var custom = plan(.custom)
        custom.customPattern = [true, true, true, false]
        let calculator = PlanCalculator(plan: custom)
        let share = calculator.share(in: march)
        XCTAssertEqual(share, CareShare(me: 24, other: 7))
        XCTAssertEqual(share.percentMe, 77)
        XCTAssertEqual(calculator.caretaker(on: CivilDay(2027, 3, 4)), .other)
        // Tage vor dem Start laufen rückwärts im selben Muster weiter.
        XCTAssertEqual(calculator.caretaker(on: CivilDay(2027, 2, 28)), .other)
    }

    func testDecemberExampleFromDraft() {
        // „bei mir 15 Tage (48 %) · bei Jana 16 Tage (52 %)“
        let share = CareShare(me: 15, other: 16)
        XCTAssertEqual(share.percentMe, 48)
        XCTAssertEqual(share.percentOther, 52)
    }

    func testYearShareAddsUp() {
        let calculator = PlanCalculator(plan: plan(.weekly))
        let year = calculator.share(year: 2027)
        XCTAssertEqual(year.total, 365)
        let months = (1...12).map { calculator.share(year: 2027, month: $0) }
        XCTAssertEqual(months.reduce(0) { $0 + $1.me }, year.me)
    }

    /// Zugestimmter Tausch überschreibt den Plan; offene und abgelehnte Wünsche nicht.
    func testSwapOverridesPlan() {
        let day = CivilDay(2027, 3, 3) // bei 7/7: ich
        var swap = SwapRequest(day: day, newCaretaker: .other, requestedBy: .other)
        var calculator = PlanCalculator(plan: plan(.weekly), swaps: [swap])
        XCTAssertEqual(calculator.caretaker(on: day), .me, "offener Wunsch ändert nichts")
        swap.response = .declined
        calculator.swaps = [swap]
        XCTAssertEqual(calculator.caretaker(on: day), .me, "abgelehnter Wunsch ändert nichts")
        swap.response = .accepted
        swap.respondedOn = CivilDay(2027, 3, 1)
        calculator.swaps = [swap]
        XCTAssertEqual(calculator.caretaker(on: day), .other)
        XCTAssertEqual(calculator.share(in: march), CareShare(me: 16, other: 15))
        // Tausch mitten im Abschnitt erzeugt zwei zusätzliche Übergaben (hin und zurück).
        let changes = calculator.changeovers(in: DayRange(CivilDay(2027, 3, 2), CivilDay(2027, 3, 5)))
        XCTAssertEqual(changes.map(\.day), [CivilDay(2027, 3, 3), CivilDay(2027, 3, 4)])
    }

    /// Ferienhälften: 10 Ferientage, 2027 ungerade → erste Hälfte beim anderen, zweite bei mir; Tausch geht vor.
    func testHolidaySplit() {
        let period = DayRange(CivilDay(2027, 8, 2), CivilDay(2027, 8, 11))
        let split = HolidaySplit(enabled: true, firstHalfInEvenYears: .me)
        var calculator = PlanCalculator(plan: plan(.weekly), holidays: [period], split: split)
        XCTAssertEqual(calculator.caretaker(on: CivilDay(2027, 8, 2)), .other)
        XCTAssertEqual(calculator.caretaker(on: CivilDay(2027, 8, 6)), .other)
        XCTAssertEqual(calculator.caretaker(on: CivilDay(2027, 8, 7)), .me)
        XCTAssertEqual(calculator.caretaker(on: CivilDay(2027, 8, 11)), .me)
        XCTAssertEqual(calculator.share(in: period), CareShare(me: 5, other: 5))
        // Gerades Jahr: umgekehrt.
        let even = DayRange(CivilDay(2028, 8, 1), CivilDay(2028, 8, 10))
        calculator.holidays = [even]
        XCTAssertEqual(calculator.caretaker(on: CivilDay(2028, 8, 1)), .me)
        // Zugestimmter Tausch vor Ferienaufteilung.
        calculator.holidays = [period]
        calculator.swaps = [SwapRequest(day: CivilDay(2027, 8, 2), newCaretaker: .me, response: .accepted)]
        XCTAssertEqual(calculator.caretaker(on: CivilDay(2027, 8, 2)), .me)
    }

    func testNextChangeoverRespectsTime() {
        let calculator = PlanCalculator(plan: plan(.twoTwoFiveFive))
        // 3.3. ist eine Übergabe um 16:30: um 10 Uhr noch kommend, um 17 Uhr schon vorbei.
        XCTAssertEqual(calculator.nextChangeover(after: CivilDay(2027, 3, 3), nowMinutes: 600)?.day, CivilDay(2027, 3, 3))
        XCTAssertEqual(calculator.nextChangeover(after: CivilDay(2027, 3, 3), nowMinutes: 17 * 60)?.day, CivilDay(2027, 3, 5))
    }
}

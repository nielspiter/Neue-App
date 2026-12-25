import XCTest
import PDFKit
import PhotoCore
@testable import Pulsbuch

final class PulsbuchTests: XCTestCase {
    private var calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = .current
        return c
    }()

    private func date(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private func r(_ day: Int, _ hour: Int, _ s: Int, _ d: Int, _ p: Int = 70, tags: Set<ReadingTag> = []) -> ReadingValue {
        ReadingValue(date: date(day, hour), systolic: s, diastolic: d, pulse: p, tags: tags)
    }

    func testPlausibility() {
        XCTAssertEqual(Insights.check(systolic: 132, diastolic: 84, pulse: 68), .ok)
        XCTAssertEqual(Insights.check(systolic: nil, diastolic: 84, pulse: 68), .missing)
        XCTAssertEqual(Insights.check(systolic: 84, diastolic: 132, pulse: 68), .implausible)
        XCTAssertEqual(Insights.check(systolic: 400, diastolic: 84, pulse: 68), .implausible)
        XCTAssertEqual(Insights.check(systolic: 132, diastolic: 84, pulse: 10), .implausible)
        // Puls ist freiwillig.
        XCTAssertEqual(Insights.check(systolic: 132, diastolic: 84, pulse: nil), .ok)
    }

    func testAverageRounds() {
        let avg = Insights.average([r(14, 7, 130, 80, 70), r(14, 19, 133, 85, 71)])
        XCTAssertEqual(avg, Average(exactSystolic: 131.5, exactDiastolic: 82.5, pulse: 71, count: 2))
        XCTAssertEqual(avg?.systolic, 132)
        XCTAssertEqual(avg?.diastolic, 83)
        XCTAssertEqual(avg?.text, "132/83")
        XCTAssertNil(Insights.average([]))
    }

    /// An der Grenze: Verglichen wird das ungerundete Mittel, und die Zahl widerspricht dem Urteil nie.
    @MainActor
    func testMeanJustBelowTarget() throws {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        func mean(_ values: [(Int, Int)]) throws -> Average { try XCTUnwrap(Insights.average(values.map { r(7, 7, $0.0, $0.1) })) }
        let half = 134.5.oneDecimal
        // Montagmorgen der Beispielwoche.
        let monday = try mean([(137, 86), (132, 83)])
        XCTAssertTrue(target.check(monday).isUnder)
        XCTAssertEqual(monday.shown(target).text, "\(half)/\(84.5.oneDecimal)")
        XCTAssertEqual(monday.shown(nil).text, "135/85")
        // Genau auf dem Ziel und knapp darüber: nicht darunter, ganze Zahl.
        let exact = try mean([(137, 86), (133, 84)])
        XCTAssertEqual(target.check(exact), TargetCheck(isUpperOver: true, isLowerOver: true))
        XCTAssertEqual(exact.shown(target).text, "135/85")
        let above = try mean([(137, 80), (134, 80)])
        XCTAssertTrue(target.check(above).isUpperOver)
        XCTAssertEqual(above.shown(target).text, "136/80")
        // Weiter weg vom Ziel bleibt es bei ganzen Zahlen, und nur die betroffene Zahl bekommt eine Stelle.
        XCTAssertEqual(try mean([(133, 82), (132, 81)]).shown(target).text, "133/82")
        XCTAssertEqual(try mean([(137, 82), (132, 82)]).shown(target).text, "\(half)/82")
        // 134,97 darf nicht als 135,0 dastehen.
        let close = try mean([(134, 80)] + [(Int, Int)](repeating: (135, 80), count: 32))
        XCTAssertTrue(target.check(close).isUnder)
        XCTAssertEqual(close.shown(target).text, "\(134.9.oneDecimal)/80")
        // Jede Zahl knapp unter dem Ziel: Zahl und Urteil passen immer zusammen.
        for sum in 1330...1360 {
            let value = Average(exactSystolic: Double(sum) / 10, exactDiastolic: 80, pulse: 0, count: 10)
            XCTAssertEqual(value.shown(target).systolic >= 135, target.check(value).isUpperOver, "\(sum)")
        }
    }

    /// Heute, Verlauf, Bericht und PDF fragen dieselbe Funktion.
    @MainActor
    func testMeanIsTheSameEverywhere() throws {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        let readings = [r(14, 7, 137, 86), r(14, 8, 132, 83)]
        let mean = try XCTUnwrap(Insights.average(readings))
        let text = mean.shown(target).text
        let rows = DoctorReport.summary(readings, target: target)
        XCTAssertTrue(rows.contains { $0.0 == T("report.avg.all") && $0.1.hasPrefix(text) })
        XCTAssertTrue(rows.contains { $0.0 == Daypart.morning.title && $0.1.hasPrefix(text) })
        XCTAssertTrue(rows.contains { $0.0 == T("report.pp") && $0.1 == "50 mmHg" })
        let spoken = MeasureColumn.spokenMean(mean, target: target, meta: "")
        XCTAssertTrue(spoken.contains(134.5.oneDecimal))
        XCTAssertTrue(spoken.contains(T("spoken.under", 135)))
        XCTAssertFalse(BarSpan(mean, width: 6, target: target) { CGFloat(180 - $0) }.isMarked)
        // Der Vergleich rechnet mit den gezeigten Zahlen.
        let change = try XCTUnwrap(Insights.comparison(readings + [r(7, 7, 137, 86)], days: 7, target: target, now: date(14, 22), calendar: calendar))
        XCTAssertEqual(change.systolicChange, -2.5, accuracy: 0.001)
        XCTAssertEqual(Insights.signed(change.systolicChange), "−\(2.5.oneDecimal)")
        // Große Ziffern: nur die Stelle hinter dem Komma ist kleiner.
        XCTAssertEqual(InkNumber.pieces(134.5, size: 50, color: .black).map(\.size), [50, 30])
        XCTAssertEqual(InkNumber.pieces(134, size: 50, color: .black).map(\.text), ["134"])
    }

    /// Messungen ohne Puls drücken das Puls-Mittel nicht.
    func testAverageIgnoresMissingPulse() {
        XCTAssertEqual(Insights.average([r(14, 7, 130, 80, 70), r(14, 19, 130, 80, 0)])?.pulse, 70)
        XCTAssertEqual(Insights.average([r(14, 7, 130, 80, 0)])?.pulse, 0)
    }

    func testDaypart() {
        XCTAssertEqual(Daypart(date: date(14, 7), calendar: calendar), .morning)
        XCTAssertEqual(Daypart(date: date(14, 13), calendar: calendar), .daytime)
        XCTAssertEqual(Daypart(date: date(14, 19), calendar: calendar), .evening)
        XCTAssertEqual(Daypart(date: date(14, 2), calendar: calendar), .night)
    }

    func testMorningEveningLast7Days() {
        let readings = [r(14, 7, 130, 80), r(13, 7, 134, 86), r(14, 19, 120, 78), r(1, 7, 180, 110)]
        let week = Insights.within(readings, days: 7, now: date(14, 22), calendar: calendar)
        XCTAssertEqual(Insights.average(week, .morning)?.text, "132/83")
        XCTAssertEqual(Insights.average(week, .morning)?.count, 2)
        XCTAssertEqual(Insights.average(week, .evening)?.text, "120/78")
        XCTAssertNil(Insights.average(week, .night))
    }

    func testWithinCountsTodayAndKeepsAll() {
        let readings = [r(14, 7, 130, 80), r(8, 0, 130, 80), r(7, 23, 130, 80)]
        XCTAssertEqual(Insights.within(readings, days: 7, now: date(14, 22), calendar: calendar).count, 2)
        XCTAssertEqual(Insights.within(readings, days: nil, now: date(14, 22), calendar: calendar).count, 3)
    }

    /// Vergleich: gleich langer Zeitraum direkt davor, je Tageszeit.
    func testComparison() throws {
        let readings = [r(14, 7, 130, 80), r(8, 7, 132, 82), r(7, 7, 140, 90), r(1, 7, 138, 88), r(14, 19, 125, 79)]
        let morning = try XCTUnwrap(Insights.comparison(readings, days: 7, daypart: .morning, now: date(14, 22), calendar: calendar))
        XCTAssertEqual(morning.current.text, "131/81")
        XCTAssertEqual(morning.previous.text, "139/89")
        XCTAssertEqual(morning.systolicChange, -8)
        XCTAssertEqual(morning.diastolicChange, -8)
        XCTAssertNil(Insights.comparison(readings, days: 7, daypart: .evening, now: date(14, 22), calendar: calendar))
        XCTAssertNil(Insights.comparison(readings, days: nil, now: date(14, 22), calendar: calendar))
        XCTAssertEqual([4, 0, -3].map(Insights.signed), ["+4", "±0", "−3"])
    }

    func testWeekCountsPerDay() {
        let week = Insights.week([r(14, 7, 130, 80), r(14, 8, 130, 80), r(14, 13, 130, 80), r(8, 19, 130, 80)],
                                 now: date(14, 22), calendar: calendar)
        XCTAssertEqual(week.count, 7)
        XCTAssertEqual(week.first, WeekDay(day: date(8, 0), morning: 0, evening: 1))
        XCTAssertEqual(week.last, WeekDay(day: date(14, 0), morning: 2, evening: 0))
    }

    /// Zweite Messung nach einer Minute; nach zwei Werten oder zehn Minuten ist nichts mehr offen.
    func testSecondReading() {
        let first = date(14, 7)
        XCTAssertNil(Insights.secondReadingDue(dates: [], now: first))
        XCTAssertEqual(Insights.secondReadingDue(dates: [first], now: first), first.addingTimeInterval(60))
        XCTAssertNil(Insights.secondReadingDue(dates: [first, first.addingTimeInterval(60)], now: first.addingTimeInterval(90)))
        XCTAssertNil(Insights.secondReadingDue(dates: [first], now: first.addingTimeInterval(600)))
        // Die Messung vom Vorabend zählt nicht mit.
        XCTAssertNotNil(Insights.secondReadingDue(dates: [date(13, 19), first], now: first))
    }

    func testWeight() {
        XCTAssertEqual(Insights.weight(""), .success(nil))
        XCTAssertEqual(Insights.weight("72,5"), .success(72.5))
        XCTAssertEqual(Insights.weight("72.5"), .success(72.5))
        XCTAssertEqual(Insights.weight("7"), .failure(Insights.WeightError()))
        XCTAssertEqual(Insights.weight("abc"), .failure(Insights.WeightError()))
    }

    func testTargetRange() {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        XCTAssertTrue(target.contains(r(14, 7, 132, 84)))
        XCTAssertFalse(target.contains(r(14, 7, 135, 80)))
        XCTAssertFalse(target.contains(r(14, 7, 120, 85)))
        XCTAssertEqual(Insights.shareInTarget([r(14, 7, 132, 84), r(14, 19, 141, 89)], target: target), 0.5)
        XCTAssertNil(Insights.shareInTarget([r(14, 7, 132, 84)], target: nil))
    }

    /// Schwelle nach dem Patientenblatt der Nationalen VersorgungsLeitlinie: 180 oder 110.
    func testVeryHighIsOnlyFlag() {
        XCTAssertTrue(Insights.isVeryHigh(systolic: 180, diastolic: 95))
        XCTAssertTrue(Insights.isVeryHigh(systolic: 150, diastolic: 110))
        XCTAssertFalse(Insights.isVeryHigh(systolic: 179, diastolic: 109))
    }

    func testTagToggleKeepsOnePerGroup() {
        var tags: Set<ReadingTag> = [.leftArm, .sitting]
        tags = ReadingTag.toggle(.rightArm, in: tags)
        XCTAssertEqual(tags, [.rightArm, .sitting])
        tags = ReadingTag.toggle(.medication, in: tags)
        XCTAssertTrue(tags.contains(.medication))
        XCTAssertEqual(ReadingTag.decode(ReadingTag.encode(tags)), tags)
        // Noch einmal antippen nimmt die Angabe weg.
        XCTAssertFalse(ReadingTag.toggle(.rightArm, in: tags).contains(.rightArm))
    }

    func testCSV() {
        let csv = Insights.csv([.init(name: "", readings: [r(14, 7, 132, 84, 68), r(14, 19, 130, 80, 0)])], calendar: calendar)
        XCTAssertTrue(csv.hasPrefix("\u{FEFF}"))
        let lines = csv.split(separator: "\n")
        XCTAssertEqual(lines.count, 3)
        XCTAssertTrue(lines[1].hasPrefix("2026-12-14;07:00;132;84;68;"))
        XCTAssertTrue(lines[2].hasPrefix("2026-12-14;19:00;130;80;;"))
    }

    func testCSVWithSeveralPeople() {
        let csv = Insights.csv([.init(name: "Ich", readings: [r(14, 7, 132, 84)]), .init(name: "Helga; Oma", readings: [r(14, 8, 140, 90)])],
                               calendar: calendar)
        let lines = csv.split(separator: "\n")
        XCTAssertEqual(lines.count, 3)
        XCTAssertTrue(lines[1].hasPrefix("Ich;2026-12-14;07:00;132"))
        XCTAssertTrue(lines[2].hasPrefix("\"Helga; Oma\";2026-12-14;08:00;140"))
    }

    func testCSVFieldIsSafe() {
        XCTAssertEqual(Insights.field("ruhig"), "ruhig")
        XCTAssertEqual(Insights.field("a;b"), "\"a;b\"")
        XCTAssertEqual(Insights.field("sagt \"gut\""), "\"sagt \"\"gut\"\"\"")
        XCTAssertEqual(Insights.field("a\nb"), "\"a\nb\"")
        XCTAssertEqual(Insights.field("=1+1"), "'=1+1")
    }

    func testPulsePressure() {
        XCTAssertEqual(r(14, 7, 132, 84).pulsePressure, 48)
    }

    /// 7:30 in New York bleibt 7:30, auch wenn das iPhone wieder in Berlin ist.
    func testWallTimeSurvivesTravel() throws {
        let berlin = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        let newYork = try XCTUnwrap(TimeZone(identifier: "America/New_York"))
        var there = Calendar(identifier: .gregorian); there.timeZone = newYork
        var here = Calendar(identifier: .gregorian); here.timeZone = berlin
        let measured = try XCTUnwrap(there.date(from: DateComponents(year: 2026, month: 12, day: 14, hour: 7, minute: 30)))
        let wall = Reading.wall(measured, offset: newYork.secondsFromGMT(for: measured), zone: berlin)
        XCTAssertEqual(here.dateComponents([.day, .hour, .minute], from: wall), DateComponents(day: 14, hour: 7, minute: 30))
        XCTAssertEqual(Reading.wall(measured, offset: nil, zone: berlin), measured)
    }

    // MARK: Personen

    private func freshDefaults() throws -> UserDefaults {
        let name = "pulsbuch.tests"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    @MainActor
    func testPeopleAddSwitchRemove() throws {
        let defaults = try freshDefaults()
        let people = People(defaults: defaults)
        XCTAssertFalse(people.hasSeveral)
        XCTAssertNil(people.add(name: "   "))
        let mother = try XCTUnwrap(people.add(name: " Helga "))
        XCTAssertEqual(mother.name, "Helga")
        XCTAssertEqual(people.activeID, mother.id)
        people.setTarget(TargetRange(systolicBelow: 140, diastolicBelow: 90), for: mother.id)

        let again = People(defaults: defaults)
        XCTAssertEqual(again.active.target?.systolicBelow, 140)
        XCTAssertNil(again.list.first { $0.isMain }?.target)

        again.remove(Person.mainID)
        XCTAssertTrue(again.hasSeveral, "Die Hauptperson bleibt")
        again.remove(mother.id)
        XCTAssertEqual(again.activeID, Person.mainID)
        XCTAssertFalse(again.hasSeveral)
    }

    @MainActor
    func testPeopleTakeOverOldTargetAndReset() throws {
        let defaults = try freshDefaults()
        let old = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        defaults.set(try JSONEncoder().encode(old), forKey: TargetRange.legacyKey)
        let people = People(defaults: defaults)
        XCTAssertEqual(people.active.target, old)
        people.add(name: "Helga")
        people.reset()
        XCTAssertFalse(people.hasSeveral)
        XCTAssertNil(People(defaults: defaults).active.target)
    }

    // MARK: Apple Health

    private func candidate(_ id: String, _ date: Date, _ s: Int = 132, _ d: Int = 84, _ p: Int = 70) -> HealthMerge.Candidate {
        HealthMerge.Candidate(id: id, date: date, systolic: s, diastolic: d, pulse: p, utcOffset: nil)
    }

    func testHealthImportSkipsWhatIsThere() {
        let known = [HealthMerge.Known(healthID: "a", date: date(14, 7), systolic: 120, diastolic: 80),
                     HealthMerge.Known(healthID: "", date: date(14, 19), systolic: 132, diastolic: 84)]
        let result = HealthMerge.toImport([
            candidate("a", date(14, 7)),                        // schon übernommen
            candidate("b", date(13, 7)),                        // vom Nutzer gelöscht
            candidate("c", date(14, 19, 5)),                    // von Hand eingetragen
            candidate("d", date(14, 19, 5), 140, 90),           // andere Werte: neu
            candidate("d", date(14, 19, 5), 140, 90),           // doppelt geliefert
            candidate("e", date(12, 7), 84, 132),               // unmöglich
            candidate("f", date(12, 7), 132, 84, 0)             // ohne Puls: neu
        ], known: known, ignored: ["b"])
        XCTAssertEqual(result.map(\.id), ["d", "f"])
    }

    @MainActor
    func testAutoAdvance() {
        XCTAssertFalse(EntryView.isComplete("13", field: .systolic))
        XCTAssertTrue(EntryView.isComplete("132", field: .systolic))
        XCTAssertTrue(EntryView.isComplete("95", field: .systolic))
        XCTAssertFalse(EntryView.isComplete("29", field: .systolic))
        XCTAssertTrue(EntryView.isComplete("84", field: .diastolic))
        XCTAssertFalse(EntryView.isComplete("12", field: .diastolic))
    }

    func testDigits() {
        XCTAssertEqual(EntryView.digits("12a34"), "123")
        XCTAssertEqual(EntryView.digits("٣"), "")
    }

    // MARK: Erinnerungen

    /// Ohne Auswahl keine Erinnerung; gespeicherte Zeiten kommen unverändert zurück.
    func testReminderPlan() throws {
        let defaults = try freshDefaults()
        XCTAssertEqual(ReminderPlan.load(defaults), .off)
        XCTAssertFalse(ReminderPlan.off.isOn)
        var plan = AppRecipe.reminders(for: "morning")
        XCTAssertTrue(plan.morningOn)
        XCTAssertFalse(plan.eveningOn)
        XCTAssertNotNil(plan.timeText(.morning))
        XCTAssertNil(plan.timeText(.evening))
        plan.morningHour = 6
        plan.save(defaults)
        XCTAssertEqual(ReminderPlan.load(defaults), plan)
        XCTAssertTrue(AppRecipe.reminders(for: "both").eveningOn)
        XCTAssertEqual(AppRecipe.reminders(for: "none"), .off)
        XCTAssertEqual(AppRecipe.reminders(for: nil), .off)
    }

    /// Frage nach dem Ziel: drei übliche Paare, ein eigenes oder keines.
    @MainActor
    func testGoalChoice() {
        XCTAssertEqual(GoalQuestionView.presets.map(\.systolicBelow), [130, 135, 140])
        XCTAssertEqual(GoalQuestionView.presets.map(\.diastolicBelow), [80, 85, 90])
        let own = TargetRange(systolicBelow: 125, diastolicBelow: 75)
        XCTAssertEqual(GoalQuestionView.Choice.other(own).target, own)
        XCTAssertNil(GoalQuestionView.Choice.later.target)
        // Der Kern fragt nur noch Begrüßung und Zeiten; die dritte Seite ist die eigene.
        XCTAssertEqual(AppRecipe.questions.map(\.id), ["welcome", "times"])
        XCTAssertEqual(AppRecipe.theme.onboardingExtraSteps, 1)
    }

    // MARK: Heute

    @MainActor
    func testTodayStatus() {
        XCTAssertEqual(TodayView.status(.morning, today: [r(14, 7, 130, 80)], plan: .off).text, T("count.of", 1, 2))
        XCTAssertEqual(TodayView.status(.morning, today: [r(14, 7, 130, 80), r(14, 8, 130, 80)], plan: .off).text, T("today.done"))
        XCTAssertEqual(TodayView.status(.evening, today: [r(14, 7, 130, 80)], plan: .off).text, T("today.open"))
        // Sichtbar steht nur die Uhrzeit der Erinnerung, VoiceOver sagt dazu, was sie bedeutet.
        let plan = AppRecipe.reminders(for: "evening")
        let evening = TodayView.status(.evening, today: [r(14, 7, 130, 80)], plan: plan)
        XCTAssertEqual(evening.text, plan.timeText(.evening))
        XCTAssertEqual(evening.spoken, T("today.reminderAt", evening.text))
        // Heute heißt „Heute“, eine alte Messung nennt den Tag.
        let time = date(13, 7).shown(date: .omitted, time: .shortened)
        XCTAssertEqual(TodayView.when(date(13, 7), now: date(13, 9), calendar: calendar), "\(T("tab.today"))\u{00A0}\(time)")
        XCTAssertFalse(TodayView.when(date(13, 7), now: date(14, 9), calendar: calendar).contains(T("tab.today")))
        XCTAssertFalse(TodayView.caption(r(14, 7, 130, 80, 0), now: date(14, 9)).contains(T("today.pulse", 0)))
        XCTAssertTrue(TodayView.caption(r(14, 7, 130, 80, 68), now: date(14, 9)).contains(T("today.pulse", 68)))
    }

    /// Der Zähler läuft ab der ersten Messung und endet bei 0:00.
    @MainActor
    func testSecondReadingClock() {
        let due = date(14, 7, 1)
        XCTAssertEqual(SecondReadingBlock.remaining(until: due, now: date(14, 7)), 60)
        XCTAssertEqual(SecondReadingBlock.remaining(until: due, now: due.addingTimeInterval(-47.4)), 48)
        XCTAssertEqual(SecondReadingBlock.remaining(until: due, now: due.addingTimeInterval(5)), 0)
        XCTAssertEqual(SecondReadingBlock.clock(48), "0:48")
        XCTAssertEqual(SecondReadingBlock.clock(60), "1:00")
    }

    @MainActor
    func testColumnScaleGrows() {
        XCTAssertEqual(MeasureColumn.scale([]), 60...180)
        XCTAssertEqual(MeasureColumn.scale([.init(systolic: 132, diastolic: 84)]), 60...180)
        XCTAssertEqual(MeasureColumn.scale([.init(systolic: 215, diastolic: 45)]), 40...220)
    }

    // MARK: Der Strich

    /// Sieben Tage morgens und abends; heute darf noch fehlen, eine Lücke dazwischen nicht.
    func testFullWeek() {
        let full = (8...14).flatMap { [r($0, 7, 130, 80), r($0, 19, 128, 79)] }
        XCTAssertTrue(Insights.hasFullWeek(full, now: date(14, 22), calendar: calendar))
        XCTAssertTrue(Insights.hasFullWeek(full, now: date(15, 6), calendar: calendar))
        XCTAssertFalse(Insights.hasFullWeek(full, now: date(16, 6), calendar: calendar))
        let gap = full.filter { $0.date != date(11, 19) }
        XCTAssertFalse(Insights.hasFullWeek(gap, now: date(14, 22), calendar: calendar))
        XCTAssertFalse(Insights.hasFullWeek([], now: date(14, 22), calendar: calendar))
    }

    func testWeekColumnsKeepEveryReading() {
        let columns = Insights.weekColumns([r(14, 19, 120, 78), r(14, 7, 130, 80), r(14, 13, 140, 90), r(1, 7, 150, 95)],
                                           now: date(14, 22), calendar: calendar)
        XCTAssertEqual(columns.count, 7)
        XCTAssertEqual(columns.last?.readings.map(\.systolic), [130, 140, 120])
        XCTAssertEqual(columns.first?.readings.count, 0)
    }

    /// Der große Strich bleibt im Feld, seine Länge ist der echte Abstand, und die Ziel-Linie liegt maßstäblich dazu.
    func testColumnLayout() throws {
        for reading in [(132, 84), (139, 87), (290, 40), (100, 96), (105, 65)] {
            let layout = ColumnLayout(systolic: reading.0, diastolic: reading.1, goal: 135, height: 278, digit: 79)
            XCTAssertEqual(layout.bottom - layout.top, CGFloat(reading.0 - reading.1) * layout.unit, accuracy: 0.01)
            XCTAssertGreaterThanOrEqual(layout.top, -0.01)
            XCTAssertLessThanOrEqual(layout.bottom, 278.01)
            let goal = try XCTUnwrap(layout.goalY)
            XCTAssertEqual(goal, layout.top + CGFloat(reading.0 - 135) * layout.unit, accuracy: 0.01)
            XCTAssertGreaterThanOrEqual(goal, -ColumnLayout.headroom - 0.01)
        }
        XCTAssertNil(ColumnLayout(systolic: 132, diastolic: 84, goal: nil, height: 278, digit: 79).goal)
        // Weit über dem Ziel liegt die Linie dort, wo der Satz steht: nur ein kurzer Strich.
        guard case .tick? = ColumnLayout(systolic: 200, diastolic: 90, goal: 135, height: 278, digit: 79).goal else {
            return XCTFail("Linie läuft durch den Satz")
        }
    }

    /// Nur was nicht unter dem Ziel liegt, ragt über die Linie, dann aber sichtbar.
    func testBarSpan() {
        let under = BarSpan(top: 20, bottom: 100, width: 6, goal: 10, isOver: false)
        XCTAssertEqual(under, BarSpan(top: 20, bottom: 100, width: 6, goal: nil, isOver: false))
        XCTAssertEqual(under.over, 0)
        let exact = BarSpan(top: 20, bottom: 100, width: 6, goal: 20, isOver: true)
        XCTAssertEqual(exact.over, 4)
        XCTAssertEqual(exact.top, 16)
        XCTAssertEqual(exact.height, 84)
        XCTAssertEqual(BarSpan(top: 5, bottom: 100, width: 6, goal: 20, isOver: true).over, 15)
    }

    /// Eine Regel überall: Was nicht mitgezählt wird, hat am Strich ein gefärbtes Ende, und umgekehrt. In Woche, Tag, Bericht und PDF.
    @MainActor
    func testOneRuleForTarget() throws {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        XCTAssertEqual(target.check(systolic: 134, diastolic: 84), TargetCheck())
        XCTAssertEqual(target.check(systolic: 135, diastolic: 84), TargetCheck(isUpperOver: true, isLowerOver: false))
        XCTAssertEqual(target.check(systolic: 133, diastolic: 85), TargetCheck(isUpperOver: false, isLowerOver: true))

        let now = try XCTUnwrap(AppClock.parse("2026-12-10T09:41:00"))
        let all = DemoData.samples(now: now, isFixed: true, calendar: calendar).map(\.value)
        let week = Insights.within(all, days: 7, now: now, calendar: calendar)
        let hits = Insights.countInTarget(week, target: target)
        for unit in [0.6, 1.2, 5.4] as [CGFloat] {
            let marked = week.filter { item in
                BarSpan(systolic: item.systolic, diastolic: item.diastolic, width: 4.5, target: target) { CGFloat(180 - $0) * unit }.isMarked
            }
            XCTAssertEqual(marked, week.filter { !target.contains($0) })
            XCTAssertEqual(marked.count, week.count - hits)
        }
        let pieces = ChartPiece.pieces(week, target: target).filter(\.isOver)
        XCTAssertEqual(Set(pieces.map(\.date)), Set(week.filter { !target.contains($0) }.map(\.date)))
        XCTAssertTrue(pieces.allSatisfy { $0.from < $0.to })
        XCTAssertTrue(ChartPiece.pieces(week, target: nil).allSatisfy { !$0.isOver })
        let spoken = MeasureColumn.spoken(.init(systolic: 133, diastolic: 85), target: target, meta: "")
        XCTAssertTrue(spoken.contains(T("spoken.under", 135)))
        XCTAssertTrue(spoken.contains(T("spoken.notunder", 85)))
    }

    /// Unter dem Ziel reicht der Strich sichtbar über die untere Linie, sonst endet er sichtbar davor. Auch bei 1 mmHg und kleiner Skala.
    func testLowerEndNeverSitsOnTheLine() {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        for unit in [0.6, 1.2, 5.4] as [CGFloat] {
            func y(_ value: Int) -> CGFloat { CGFloat(180 - value) * unit }
            func end(_ systolic: Int, _ diastolic: Int) -> CGFloat {
                let span = BarSpan(systolic: systolic, diastolic: diastolic, width: 6, target: target, y: y)
                return span.top + span.height
            }
            for value in [80, 82, 84] { XCTAssertGreaterThanOrEqual(end(130, value), y(85) + BarSpan.clearance - 0.01) }
            for value in [85, 87, 95] { XCTAssertLessThanOrEqual(end(139, value), y(85) - BarSpan.clearance + 0.01) }
            let under = BarSpan(systolic: 134, diastolic: 80, width: 6, target: target, y: y)
            XCTAssertGreaterThanOrEqual(under.top, y(135) + BarSpan.clearance - 0.01)
        }
        let low = BarSpan(systolic: 133, diastolic: 85, width: 6, target: target) { CGFloat(180 - $0) }
        XCTAssertEqual(low.over, 0)
        // Die Farbe sitzt am Ende des Strichs selbst, darunter ist nichts: sichtbar, aber nie mehr als seine halbe Länge.
        XCTAssertEqual(low.top + low.height, 91, accuracy: 0.01)
        for width in [2.5, 4.5, 6, 12, 22] as [CGFloat] {
            let span = BarSpan(systolic: 133, diastolic: 87, width: width, target: target) { CGFloat(180 - $0) }
            XCTAssertGreaterThanOrEqual(span.low, max(width / 2, 4))
            XCTAssertLessThanOrEqual(span.low, span.height / 2)
        }
        // Beide Enden verfehlt: Die Kappen überdecken sich nicht.
        let both = BarSpan(systolic: 150, diastolic: 130, width: 6, target: target) { CGFloat(180 - $0) }
        XCTAssertLessThanOrEqual(both.over + both.low, both.height + 0.01)
        XCTAssertTrue(ChartPiece.pieces([r(14, 7, 133, 85)], target: target).filter(\.isOver).allSatisfy { $0.from >= 85 && $0.to < 133 })
    }

    /// Wo Mittel und Messungen nicht dasselbe sagen, steht dabei, wie viele Messungen das Ziel verfehlen.
    func testMeanTellsAboutSingleReadings() throws {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        func hidden(_ readings: [ReadingValue]) throws -> Int {
            Insights.hiddenByMean(readings, mean: try XCTUnwrap(Insights.average(readings)), target: target)
        }
        XCTAssertEqual(try hidden([r(5, 8, 136, 85), r(5, 8, 131, 82)]), 1)
        XCTAssertEqual(try hidden([r(5, 8, 132, 84), r(5, 8, 131, 82)]), 0)
        // Montag der Beispielwoche: morgens und abends dieselbe Regel.
        XCTAssertEqual(try hidden([r(7, 7, 137, 86), r(7, 7, 132, 83)]), 1)
        XCTAssertEqual(try hidden([r(7, 19, 133, 85), r(7, 19, 128, 82)]), 1)
        XCTAssertEqual(try hidden([r(5, 8, 139, 87), r(5, 8, 131, 84)]), 1, "Das Mittel ist darüber, aber nicht jede Messung")
        XCTAssertEqual(try hidden([r(5, 8, 136, 80), r(5, 8, 130, 86)]), 2, "Beide darüber, das Mittel nicht")
        XCTAssertEqual(try hidden([r(5, 8, 141, 89), r(5, 8, 139, 87)]), 0, "Mittel und beide Messungen sagen dasselbe")
    }

    /// Im Bild über 90 Tage steht jeder Monat am Platz seines ersten Tages.
    @MainActor
    func testLongViewMonths() throws {
        let start = Insights.start(days: 90, now: date(10, 9), calendar: calendar)
        let months = LongView.months(from: start, count: 90, calendar: calendar)
        XCTAssertEqual(months.count, 3)
        let last = try XCTUnwrap(months.last)
        XCTAssertEqual(last, LongView.Month(index: 80, name: date(1, 0).monthShort))
        XCTAssertTrue(LongView.months(from: date(2, 0), count: 5, calendar: calendar).isEmpty)
    }

    func testLastTwoWordsStayTogether() {
        XCTAssertEqual("zum Termin mit.".withoutWidow, "zum Termin\u{00A0}mit.")
        XCTAssertEqual("Fertig.".withoutWidow, "Fertig.")
    }

    /// Beide Ziel-Linien liegen im Maßstab des großen Strichs und bleiben in Reichweite des Felds.
    func testColumnLayoutLowerGoal() throws {
        for reading in [(132, 84), (139, 87), (129, 82), (160, 100), (290, 40), (100, 96), (105, 65), (150, 130)] {
            let layout = ColumnLayout(systolic: reading.0, diastolic: reading.1, goal: 135, lowerGoal: 85, height: 278, digit: 79)
            XCTAssertGreaterThanOrEqual(layout.top, -0.01)
            XCTAssertLessThanOrEqual(layout.bottom, 278.01)
            let lower = try XCTUnwrap(layout.lowerGoalY)
            XCTAssertEqual(lower, layout.bottom + CGFloat(reading.1 - 85) * layout.unit, accuracy: 0.01)
            XCTAssertEqual(lower < layout.bottom, reading.1 < 85)
            XCTAssertLessThanOrEqual(lower, 278 + ColumnLayout.footroom + 0.01)
            XCTAssertGreaterThanOrEqual(try XCTUnwrap(layout.goalY), -ColumnLayout.headroom - 0.01)
        }
    }

    /// Im Tagesblatt stehen die Zahlen an den Enden und nie übereinander.
    @MainActor
    func testDayNumbersKeepApart() {
        let long = DaySheet.places(BarSpan(top: 10, bottom: 150, width: 12, goal: nil, isOver: false), digit: 18, height: 168)
        XCTAssertEqual(long.upper, 10)
        XCTAssertEqual(long.lower, 132)
        let short = DaySheet.places(BarSpan(top: 150, bottom: 162, width: 12, goal: nil, isOver: false), digit: 18, height: 168)
        XCTAssertGreaterThanOrEqual(short.lower - short.upper, 26)
        XCTAssertLessThanOrEqual(short.lower + 18, 168)
    }

    /// Der Satz zur Messwoche nennt nur dann eine Lücke, wenn genau eine Messung fehlt.
    @MainActor
    func testWeekSentence() throws {
        let sunday = try XCTUnwrap(AppClock.parse("2026-12-13T19:36:30"))
        let values = DemoData.samples(now: sunday, isFixed: true, calendar: calendar).map(\.value)
        let columns = Insights.weekColumns(values, now: sunday, calendar: calendar)
        XCTAssertEqual(Insights.missing(columns), [WeekGap(day: date(8, 0), part: .evening)])
        XCTAssertTrue(WeekDoneView.sentence(columns).contains(date(8, 0).weekdayLong))
        let full = Insights.weekColumns(values + [r(8, 20, 128, 80)], now: sunday, calendar: calendar)
        XCTAssertTrue(WeekDoneView.sentence(full).hasPrefix(T("week.done.all", Insights.weekGoal)))
        XCTAssertEqual(WeekDoneView.sentence(Insights.weekColumns([], now: sunday, calendar: calendar)), T("week.done.text"))
    }

    /// Mehr als zwei Messungen je Tageszeit füllen keine Lücke an einem anderen Tag.
    func testWeekCount() {
        let columns = Insights.weekColumns([r(14, 7, 130, 80), r(14, 8, 130, 80), r(14, 9, 130, 80), r(13, 19, 128, 79), r(13, 13, 128, 79)],
                                           now: date(14, 22), calendar: calendar)
        XCTAssertEqual(Insights.weekCount(columns), 3)
        XCTAssertEqual(Insights.weekGoal, 28)
        XCTAssertEqual(Insights.firstWeek(now: date(14, 9), calendar: calendar).first?.day, date(14, 0))
    }

    func testFullWeekEnd() throws {
        let full = (8...14).flatMap { [r($0, 7, 130, 80), r($0, 19, 128, 79)] }
        let end = try XCTUnwrap(Insights.fullWeekEnd(full, now: date(15, 6), calendar: calendar))
        XCTAssertTrue(calendar.isDate(end, inSameDayAs: date(14, 12)))
        XCTAssertNil(Insights.fullWeekEnd(full, now: date(16, 6), calendar: calendar))
    }

    /// Je Person einmal, frühestens nach sieben Tagen wieder.
    func testWeekMilestone() throws {
        let defaults = try freshDefaults()
        XCTAssertTrue(WeekMilestone.isDue(person: "", now: date(14, 20), defaults: defaults))
        WeekMilestone.mark(person: "", now: date(14, 20), defaults: defaults)
        XCTAssertFalse(WeekMilestone.isDue(person: "", now: date(15, 20), defaults: defaults))
        XCTAssertTrue(WeekMilestone.isDue(person: "helga", now: date(15, 20), defaults: defaults))
        XCTAssertTrue(WeekMilestone.isDue(person: "", now: date(21, 20), defaults: defaults))
        WeekMilestone.reset(defaults)
        XCTAssertTrue(WeekMilestone.isDue(person: "", now: date(15, 20), defaults: defaults))
    }

    @MainActor
    func testWeekGrowsDayByDay() {
        XCTAssertEqual(WeekStrokes.growth(0, day: 0, of: 7), 0)
        XCTAssertEqual(WeekStrokes.growth(1, day: 6, of: 7), 1, accuracy: 0.001)
        XCTAssertGreaterThan(WeekStrokes.growth(0.3, day: 0, of: 7), WeekStrokes.growth(0.3, day: 3, of: 7))
    }

    // MARK: Verlauf

    @MainActor
    func testFilterTitle() {
        XCTAssertEqual(HistoryView.filterTitle(daypart: nil, tag: nil), T("history.filter.none"))
        XCTAssertEqual(HistoryView.filterTitle(daypart: .morning, tag: nil), Daypart.morning.title)
        XCTAssertEqual(HistoryView.filterTitle(daypart: nil, tag: .stressed), ReadingTag.stressed.title)
        XCTAssertEqual(HistoryView.filterTitle(daypart: .morning, tag: .stressed), T("history.filter.two"))
    }

    /// Alle Zeilen auf einer Skala: gleicher Wert, gleiche Höhe; auch weit gestreute Werte bleiben im Feld.
    func testHistoryScale() {
        let days = HistoryDay.days([r(14, 7, 200, 120), r(13, 7, 100, 60)], calendar: calendar)
        XCTAssertEqual(days.map(\.day), [date(14, 0), date(13, 0)])
        let scale = HistoryScale(days, target: nil, isLarge: false)
        XCTAssertEqual(scale.top, 200)
        XCTAssertLessThanOrEqual(scale.y(60), scale.height)
        XCTAssertLessThan(scale.y(200), scale.y(100))
    }

    // MARK: Beispielwerte für Bildschirmfotos

    @MainActor
    func testDemoWeek() throws {
        let now = try XCTUnwrap(AppClock.parse("2026-12-10T09:41:00"))
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        let week = Insights.within(DemoData.samples(now: now, isFixed: true, calendar: calendar).map(\.value), days: 7, now: now, calendar: calendar)
        XCTAssertEqual(week.count, 23)
        XCTAssertEqual(Insights.countInTarget(week, target: target), 17)
        XCTAssertEqual(Insights.average(week)?.text, "133/83")
        XCTAssertEqual(Insights.average(week, .morning)?.text, "134/84")
        XCTAssertEqual(Insights.average(week, .evening)?.text, "130/82")
        let sunday = try XCTUnwrap(AppClock.parse("2026-12-13T19:36:30"))
        let columns = Insights.weekColumns(DemoData.samples(now: sunday, isFixed: true, calendar: calendar).map(\.value), now: sunday, calendar: calendar)
        XCTAssertEqual(Insights.weekCount(columns), 27)
        XCTAssertNil(AppClock.parse("morgen"))
    }

    func testDailyAverages() {
        let days = Insights.dailyAverages([r(14, 7, 130, 80), r(14, 19, 120, 70), r(12, 7, 140, 90)], days: 3,
                                          now: date(14, 22), calendar: calendar)
        XCTAssertEqual(days.map { $0?.text }, ["140/90", nil, "125/75"])
    }

    /// Die Premium-Seite zeigt eigene Werte erst, wenn sie weiter zurückreichen als die Gratis-Ansicht. Sonst das Beispiel.
    @MainActor
    func testLongViewUsesOwnValuesOnlyWhenOldEnough() throws {
        let now = date(14, 22)
        func reading(daysAgo: Int) throws -> ReadingValue {
            let day = try XCTUnwrap(calendar.date(byAdding: .day, value: -daysAgo, to: now))
            return ReadingValue(date: day, systolic: 130, diastolic: 80, pulse: 70)
        }
        let recent = try (0..<20).map { try reading(daysAgo: $0) }
        XCTAssertNil(LongView.own(recent, now: now, calendar: calendar))
        let old = try (40..<50).map { try reading(daysAgo: $0) }
        XCTAssertEqual(LongView.own(recent + old, now: now, calendar: calendar)?.count, LongView.total)
        XCTAssertEqual(LongView.example.count, LongView.total)
    }

    // MARK: Eintragen

    @MainActor
    func testKeypadTyping() {
        XCTAssertEqual(EntryView.typed("13", digit: 2, replacing: false), "132")
        XCTAssertEqual(EntryView.typed("132", digit: 5, replacing: false), "132", "Nach drei Ziffern ist Schluss")
        XCTAssertEqual(EntryView.typed("132", digit: 1, replacing: true), "1", "Angetippte Zahl beginnt neu")
    }

    /// Im Verlauf steht nur, was besonders war; Arm und Haltung nicht.
    func testRemarks() {
        XCTAssertEqual(Insights.remarks(r(14, 7, 130, 80, tags: [.leftArm, .sitting])), "")
        XCTAssertEqual(Insights.remarks(r(14, 7, 130, 80, tags: [.leftArm, .stressed])), ReadingTag.stressed.title)
    }

    // MARK: Premium-Seite

    /// Betrag und Probetage stehen da; ohne Probezeit wird keine genannt. Eine Erinnerung nur, wenn sie kommen kann.
    @MainActor
    func testOfferTerms() {
        AppRecipe.applyLanguage()
        let trial = OfferView.Offer(id: "y", isYearly: true, price: "39,99 €", perMonth: nil, trialDays: 7)
        let plain = OfferView.Offer(id: "m", isYearly: false, price: "6,99 €", perMonth: nil, trialDays: 0)
        let text = OfferView.terms(trial, promise: .none, today: date(14, 9))
        XCTAssertTrue(text.contains("39,99 €"))
        XCTAssertTrue(text.contains(date(21, 9).dayMonthLong))
        for key in ["paywall.fine.sample", "paywall.pending.title", "paywall.error.title"] { XCTAssertFalse(coreText(key).contains("'"), key) }
        XCTAssertGreaterThan(OfferView.terms(trial, promise: .sure, today: date(14, 9)).count, text.count)
        XCTAssertEqual(OfferView.terms(plain, promise: .sure, today: date(14, 9)), OfferView.terms(plain, promise: .none))
    }

    // MARK: Bericht

    /// Das Diagramm steht im PDF, seine Zielzahlen auch, und ein leerer Zeitraum bricht nichts ab.
    func testReportPDFHasChart() throws {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        let readings = (8...14).flatMap { [r($0, 7, 130, 80), r($0, 13, 128, 79), r($0, 19, 126, 78)] }
        let full = DoctorReport.pdf(readings: readings, period: .month, target: target, name: "", now: date(14, 22))
        let text = try XCTUnwrap(PDFDocument(data: full)?.string)
        XCTAssertTrue(text.contains("mmHg"))
        XCTAssertTrue(text.contains(Daypart.evening.title))
        let empty = DoctorReport.pdf(readings: [], period: .week, target: nil, name: "", now: date(14, 22))
        XCTAssertNotNil(PDFDocument(data: empty))
    }

    /// „Alle Messungen“ steht nie mit nur einer Zeile unten auf einer Seite.
    @MainActor
    func testReportListStartsWithSeveralRows() throws {
        let now = try XCTUnwrap(AppClock.parse("2026-12-10T09:41:00"))
        let readings = DemoData.samples(now: now, isFixed: true, calendar: calendar).map(\.value)
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        let data = DoctorReport.pdf(readings: readings, period: .week, target: target, name: "", now: now)
        let document = try XCTUnwrap(PDFDocument(data: data))
        let pages = (0..<document.pageCount).compactMap { document.page(at: $0)?.string }
        let start = try XCTUnwrap(pages.first { $0.contains(T("report.list")) })
        // Uhrzeiten stehen im PDF nur in dieser Tabelle.
        let times = try NSRegularExpression(pattern: "[0-9]{1,2}:[0-9]{2}").numberOfMatches(in: start, range: NSRange(start.startIndex..., in: start))
        XCTAssertGreaterThanOrEqual(times, 3)
    }

    func testReportSummaryAndPDF() throws {
        let readings = [r(14, 7, 130, 80), r(14, 13, 140, 90)]
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        let rows = DoctorReport.summary(readings, target: target)
        XCTAssertTrue(rows.contains { $0.0 == Daypart.daytime.title }, "Auch Werte vom Tag stehen im Bericht")
        XCTAssertTrue(rows.contains { $0.0 == T("report.pp") && $0.1 == "50 mmHg" })
        XCTAssertTrue(rows.contains { $0.0 == T("report.inTarget") && $0.1 == "50 %" })
        let data = DoctorReport.pdf(readings: readings, period: .week, target: target, name: "Helga", now: date(14, 22))
        let text = try XCTUnwrap(PDFDocument(data: data)?.string)
        XCTAssertTrue(text.contains("130/80"))
        XCTAssertTrue(text.contains("Helga"))
    }

    /// In der Woche hat jeder Tag zwei Plätze morgens und zwei abends, fehlende bleiben leer; keine Messung fällt weg.
    func testReportChartSlots() {
        let readings = [r(14, 19, 126, 78), r(14, 7, 130, 80), r(14, 13, 128, 79)]
        XCTAssertEqual(ReportChart.slots(readings, fillsGaps: true).map { $0?.systolic }, [130, nil, 128, 126, nil])
        XCTAssertEqual(ReportChart.slots(readings, fillsGaps: false).count, 3)
        XCTAssertEqual(ReportChart.slots([], fillsGaps: true).count, 4)
    }

    func testReportRange() {
        let text = DoctorReport.range(from: date(4, 0), to: date(10, 9))
        for part in ["4", "10", "2026"] { XCTAssertTrue(text.contains(part), text) }
        XCTAssertFalse(DoctorReport.range(from: date(10, 9), to: date(10, 9)).isEmpty)
    }

    func testShareFilesAreCleared() throws {
        let url = try ShareFiles.write(Data("a".utf8), name: "probe.csv")
        XCTAssertTrue(FileManager.default.fileExists(atPath: url.path))
        ShareFiles.clear()
        XCTAssertFalse(FileManager.default.fileExists(atPath: url.path))
    }

    // MARK: Sprache

    func testPlural() {
        XCTAssertEqual(Plural(1, language: "de"), .one)
        XCTAssertEqual(Plural(0, language: "de"), .other)
        XCTAssertEqual(Plural(0, language: "fr"), .one)
        XCTAssertEqual([1, 2, 5, 12, 22, 25].map { Plural($0, language: "pl") }, [.one, .few, .other, .other, .few, .other])
    }

    func testLocaleKeepsRegionOfDevice() {
        let locale = LanguageChoice.locale(code: "fr", device: Locale(identifier: "de_AT"))
        XCTAssertEqual(locale.language.languageCode?.identifier, "fr")
        XCTAssertEqual(locale.region?.identifier, "AT")
    }

    /// Jede Sprache hat jeden Text, auch die Wortlaute für die Kern-Seiten.
    func testEveryLanguageIsComplete() throws {
        func table(_ code: String) throws -> [String: String] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: code))
            return try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
        }
        let german = try table("de")
        for key in AppRecipe.coreKeys { XCTAssertNotNil(german["core.\(key)"], key) }
        for code in LanguageChoice.codes {
            let other = try table(code)
            XCTAssertEqual(Set(other.keys), Set(german.keys), code)
            XCTAssertFalse(other.values.contains(""), code)
        }
    }

    /// Premium nennt nur, was es freischaltet: Diagramm ab 90 Tagen.
    func testPremiumPeriods() {
        XCTAssertEqual(Period.allCases.filter(\.needsPremiumForChart), [.quarter, .all])
        XCTAssertFalse(AppRecipe.config.usesAI)
    }
}

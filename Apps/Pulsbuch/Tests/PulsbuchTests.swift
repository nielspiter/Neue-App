import XCTest
import PDFKit
import SwiftData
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

    /// An der Grenze: Verglichen wird das ungerundete Mittel, gezeigt werden ganze Zahlen, und sie widersprechen dem Urteil nie.
    func testMeanJustBelowTarget() throws {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        func mean(_ values: [(Int, Int)]) throws -> Average { try XCTUnwrap(Insights.average(values.map { r(7, 7, $0.0, $0.1) })) }
        let half = try mean([(137, 86), (132, 83)])
        XCTAssertTrue(target.check(half).isUnder)
        XCTAssertEqual(half.shown(target).text, "134/84")
        XCTAssertEqual(half.shown(nil).text, "135/85")
        // Genau auf dem Ziel und knapp darüber: nicht im Ziel.
        let exact = try mean([(137, 86), (133, 84)])
        XCTAssertEqual(target.check(exact), TargetCheck(isUpperOver: true, isLowerOver: true))
        XCTAssertEqual(exact.shown(target).text, "135/85")
        let above = try mean([(137, 80), (134, 80)])
        XCTAssertTrue(target.check(above).isUpperOver)
        XCTAssertEqual(above.shown(target).text, "136/80")
        // Weiter weg vom Ziel wird wie üblich gerundet.
        XCTAssertEqual(try mean([(133, 82), (132, 81)]).shown(target).text, "133/82")
        // 134,97 steht als 134 da, nie als 135.
        let close = try mean([(134, 80)] + [(Int, Int)](repeating: (135, 80), count: 32))
        XCTAssertTrue(target.check(close).isUnder)
        XCTAssertEqual(close.shown(target).text, "134/80")
        for tenth in 1330...1360 {
            let value = Average(exactSystolic: Double(tenth) / 10, exactDiastolic: 80, pulse: 0, count: 10)
            XCTAssertEqual(value.shown(target).systolic >= 135, target.check(value).isUpperOver, "\(tenth)")
        }
        for tenth in 830...870 {
            let value = Average(exactSystolic: 120, exactDiastolic: Double(tenth) / 10, pulse: 0, count: 10)
            XCTAssertEqual(value.shown(target).diastolic >= 85, target.check(value).isLowerOver, "\(tenth)")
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
        XCTAssertTrue(rows.contains { $0.0 == T("report.avg.every") && $0.1.hasPrefix(text) })
        XCTAssertTrue(rows.contains { $0.0 == T("report.pp") && $0.1 == "50 mmHg" })
        let spoken = Spoken.mean(mean, target: target)
        XCTAssertTrue(spoken.contains("134"))
        XCTAssertTrue(spoken.contains(T("spoken.under", 135)))
        XCTAssertFalse(BarSpan(mean, width: 6, target: target) { CGFloat(180 - $0) }.isOver)
        // Der Vergleich rechnet mit den gezeigten Zahlen.
        let change = try XCTUnwrap(Insights.comparison(readings + [r(7, 7, 137, 86)], days: 7, target: target, now: date(14, 22), calendar: calendar))
        XCTAssertEqual(change.systolicChange, -3)
        XCTAssertEqual(change.diastolicChange, -2)
        XCTAssertEqual(ComparisonSheet.text(change), "−3\u{00A0}/\u{00A0}−2")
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

    /// Unter den Zahlen steht, wann gemessen wurde und aus wie vielen Messungen das Mittel ist.
    @MainActor
    func testTodayCaption() throws {
        let one = try XCTUnwrap(Insights.newestSitting([r(13, 19, 128, 79), r(14, 7, 130, 80, 0)], calendar: calendar))
        XCTAssertEqual(TodayView.when(one, now: date(14, 9), calendar: calendar), Daypart.morning.title)
        XCTAssertEqual(TodayView.countText(one), T("count.readings.of", 1, 2))
        XCTAssertEqual(TodayView.unitText(one), "mmHg", "Ohne Puls steht keiner da")
        let two = try XCTUnwrap(Insights.newestSitting([r(14, 7, 130, 80, 68), r(14, 8, 134, 84, 70)], calendar: calendar))
        XCTAssertEqual(TodayView.countText(two), TN("today.meanof", 2))
        XCTAssertEqual(TodayView.unitText(two), "mmHg, \(T("today.pulse", 69))")
        // Tagsüber gehört eine einzelne Messung zu keinem Paar.
        let noon = try XCTUnwrap(Insights.newestSitting([r(14, 13, 130, 80)], calendar: calendar))
        XCTAssertEqual(TodayView.countText(noon), "")
        XCTAssertEqual(TodayView.details(two), [TN("today.meanof", 2), T("today.pulse", 69)])
        XCTAssertEqual(TodayView.details(one), [T("count.readings.of", 1, 2)])
        // Heute heißt „Heute“, eine alte Messung nennt den Tag.
        XCTAssertTrue(TodayView.when(two, now: date(15, 9), calendar: calendar).hasPrefix(date(14, 8).weekdayDay))
        let time = date(13, 7).shown(date: .omitted, time: .shortened)
        XCTAssertEqual(TodayView.when(date(13, 7), now: date(13, 9), calendar: calendar), "\(T("tab.today"))\u{00A0}\(time)")
        XCTAssertFalse(TodayView.when(date(13, 7), now: date(14, 9), calendar: calendar).contains(T("tab.today")))
    }

    /// Groß auf „Heute“ steht die neueste Tageszeit eines Tages, nicht der ganze Tag und nichts von gestern.
    func testNewestSitting() throws {
        let readings = [r(13, 7, 150, 95), r(14, 7, 134, 84), r(14, 8, 132, 84)]
        let morning = try XCTUnwrap(Insights.newestSitting(readings, calendar: calendar))
        XCTAssertEqual(morning.part, .morning)
        XCTAssertEqual(morning.mean.text, "133/84")
        XCTAssertEqual(morning.date, date(14, 8))
        let evening = try XCTUnwrap(Insights.newestSitting(readings + [r(14, 19, 128, 80)], calendar: calendar))
        XCTAssertEqual(evening.part, .evening)
        XCTAssertEqual(evening.mean.count, 1)
        XCTAssertNil(Insights.newestSitting([], calendar: calendar))
    }

    /// „Nächste Messung“: die Uhrzeit nur, solange die Erinnerung noch kommt.
    @MainActor
    func testNextReading() throws {
        let plan = AppRecipe.reminders(for: "both")
        let morning = try XCTUnwrap(plan.timeText(.morning))
        let evening = try XCTUnwrap(plan.timeText(.evening))
        func next(_ readings: [ReadingValue], _ plan: ReminderPlan, _ now: Date) -> String {
            TodayView.next(readings, plan: plan, now: now, calendar: calendar)
        }
        XCTAssertEqual(next([r(14, 7, 130, 80)], plan, date(14, 9)), T("next.today", evening))
        XCTAssertEqual(next([r(13, 7, 130, 80)], plan, date(14, 6)), T("next.today", morning))
        XCTAssertEqual(next([r(13, 7, 130, 80)], plan, date(14, 9)), T("next.today.morning"))
        XCTAssertEqual(next([r(14, 7, 130, 80)], plan, date(14, 21)), T("next.today.evening"))
        XCTAssertEqual(next([r(14, 7, 130, 80), r(14, 19, 130, 80)], plan, date(14, 21)), T("next.tomorrow", morning))
        XCTAssertEqual(next([r(14, 7, 130, 80)], .off, date(14, 9)), T("next.today.evening"))
        XCTAssertEqual(next([r(14, 19, 130, 80)], .off, date(14, 21)), T("next.tomorrow.morning"))
        // Nur abends gewünscht: vom Morgen ist nie die Rede.
        let late = AppRecipe.reminders(for: "evening")
        XCTAssertEqual(next([r(13, 19, 130, 80)], late, date(14, 9)), T("next.today", evening))
        XCTAssertEqual(next([r(14, 19, 130, 80)], late, date(14, 21)), T("next.tomorrow", evening))
    }

    /// Der Hinweis bei sehr hohem Wert prüft jede Messung für sich. Eine zweite gleich danach oder das Mittel nimmt ihn nicht weg.
    func testVeryHighLooksAtEveryReading() {
        func at(_ hour: Int, _ minute: Int, _ s: Int, _ d: Int) -> ReadingValue {
            ReadingValue(date: date(14, hour, minute), systolic: s, diastolic: d, pulse: 70)
        }
        let high = at(7, 0, 182, 100)
        let second = at(7, 1, 160, 92)
        XCTAssertFalse(Insights.isVeryHigh(systolic: 171, diastolic: 96), "Das Mittel allein sagt es nicht")
        XCTAssertEqual(Insights.veryHigh([high], now: date(14, 7, 5)), high)
        XCTAssertEqual(Insights.veryHigh([high, second], now: date(14, 7, 5)), high)
        XCTAssertEqual(Insights.veryHigh([second, at(7, 2, 150, 112)], now: date(14, 7, 5)), at(7, 2, 150, 112))
        // Nach der Ruhezeit ein Wert darunter: Der Hinweis hat seinen Dienst getan.
        XCTAssertNil(Insights.veryHigh([high, second, at(7, 32, 150, 90)], now: date(14, 7, 33)))
        XCTAssertEqual(Insights.veryHigh([high, at(7, 32, 184, 99)], now: date(14, 7, 33)), at(7, 32, 184, 99))
        XCTAssertNil(Insights.veryHigh([second], now: date(14, 7, 5)))
        XCTAssertNil(Insights.veryHigh([high], now: date(15, 9)))
    }

    /// Leerer Umriss nur, wo die Messung noch kommen kann.
    func testOpenOrMissed() {
        let now = date(14, 9)
        XCTAssertTrue(Insights.isOpen(.morning, on: date(14, 0), now: now, calendar: calendar))
        XCTAssertFalse(Insights.isOpen(.morning, on: date(14, 0), now: date(14, 13), calendar: calendar))
        XCTAssertTrue(Insights.isOpen(.evening, on: date(14, 0), now: date(14, 21), calendar: calendar))
        XCTAssertFalse(Insights.isOpen(.evening, on: date(13, 0), now: now, calendar: calendar))
        XCTAssertTrue(Insights.isOpen(.morning, on: date(15, 0), now: now, calendar: calendar))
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

    /// Beide Tageszeiten des Berichts liegen auf einer Skala: Jeder Punkt steht im Feld, für jeden Zeitraum, und „heute“ ganz im Bild.
    func testBandLayout() {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        for reading in [(132, 84), (160, 100), (290, 40), (100, 96), (105, 65)] {
            let mean = Average(systolic: reading.0, diastolic: reading.1)
            for count in [1, 7, 30, 90, 400] {
                let plan = BandLayout([mean], target: target, count: count, width: 300, height: 74)
                for track in Track.allCases {
                    for value in [track.value(mean), Double(track.limit(target))] {
                        XCTAssertGreaterThanOrEqual(plan.tracks.y(value, track), -0.01)
                        XCTAssertLessThanOrEqual(plan.tracks.y(value, track), 74.01)
                    }
                }
                XCTAssertGreaterThanOrEqual(plan.x(0) - plan.radius, 0)
                XCTAssertLessThanOrEqual(plan.x(count - 1) + plan.radius, 300.01, "Heute steht ganz im Bild")
                for wanted in [1, 2, 3, 6] { XCTAssertTrue(plan.labelled(wanted).allSatisfy { (0..<count).contains($0) }) }
            }
        }
        XCTAssertEqual(BandLayout([], target: nil, count: 7, width: 300, height: 74).labelled(3), Array(0..<7))
        // Datumsmarken in gleichen Abständen, die letzte lässt Platz für „heute“.
        XCTAssertEqual(BandLayout([], target: nil, count: 30, width: 300, height: 74).labelled(3), [0, 10, 20])
        XCTAssertEqual(BandLayout([], target: nil, count: 30, width: 300, height: 74).labelled(2), [0, 15])
        XCTAssertEqual(BandLayout([], target: nil, count: 90, width: 300, height: 74).labelled(3), [0, 30, 60])
        // An einem Tag ohne Messung ist die Linie unterbrochen.
        let plan = BandLayout([], target: nil, count: 7, width: 300, height: 74)
        let dot = TrackLayout.Dot(y: 20, isOver: false)
        var starts = 0
        plan.path([dot, dot, nil, dot, dot]).applyWithBlock { if $0.pointee.type == .moveToPoint { starts += 1 } }
        XCTAssertEqual(starts, 2)
    }

    /// Zwei Spuren, ein Maßstab: Die Linie liegt in beiden gleich hoch, und 10 mmHg sind oben so hoch wie unten.
    func testTrackLayout() {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        let means = [Average(systolic: 142, diastolic: 88), Average(systolic: 121, diastolic: 72)]
        let plan = TrackLayout(means, target: target, height: 80)
        XCTAssertEqual(plan.y(135, .upper), plan.line, accuracy: 0.001)
        XCTAssertEqual(plan.y(85, .lower), plan.line, accuracy: 0.001)
        XCTAssertEqual(plan.y(120, .upper) - plan.y(130, .upper), plan.y(70, .lower) - plan.y(80, .lower), accuracy: 0.001)
        XCTAssertEqual(plan.y(142, .upper), 0, accuracy: 0.001, "Der höchste Wert steht ganz oben")
        XCTAssertEqual(plan.y(121, .upper), 80, accuracy: 0.001, "Der tiefste ganz unten")
        // Kleine Schwankungen sehen klein aus.
        let calm = TrackLayout([Average(systolic: 134, diastolic: 84)], target: target, height: 80)
        XCTAssertEqual(calm.above, TrackLayout.leastAbove)
        XCTAssertEqual(calm.below, TrackLayout.leastBelow)
        // Ohne Ziel: Hilfslinien an vollen Zehnern, die oberste über dem höchsten Wert, und nie ein Urteil.
        let open = TrackLayout([Average(systolic: 141, diastolic: 79), Average(systolic: 118, diastolic: 64)], target: nil, height: 80)
        XCTAssertEqual(open.grid(.upper, spacing: 1), [150, 140, 130, 120])
        XCTAssertEqual(open.grid(.lower, spacing: 1), [80, 70, 60, 50])
        XCTAssertEqual(open.grid(.upper, spacing: 40), [150, 130])
        XCTAssertFalse(open.dot(Average(systolic: 141, diastolic: 79), .upper, target: nil, radius: 5).isOver)
        XCTAssertEqual(TrackLayout([], target: nil, height: 80).grid(.lower, spacing: 1).first, 90)
    }

    /// Die Skala beim Eintragen: Strich und beide Ziele liegen immer im Feld, auch bevor etwas eingetippt ist.
    func testScaleLayout() {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        for mean in [nil, Average(systolic: 129, diastolic: 82), Average(systolic: 200, diastolic: 120), Average(systolic: 100, diastolic: 60)] {
            for goal in [target, nil] {
                let plan = ScaleLayout(mean: mean, target: goal, height: 180)
                let values = [mean?.exactSystolic, mean?.exactDiastolic, goal.map { Double($0.systolicBelow) }, goal.map { Double($0.diastolicBelow) }]
                for value in values.compactMap({ $0 }) {
                    XCTAssertGreaterThanOrEqual(plan.y(value), -0.01)
                    XCTAssertLessThanOrEqual(plan.y(value), 180.01)
                }
                XCTAssertTrue(plan.ticks(target: goal, label: 15).allSatisfy { (0...180).contains(plan.y(Double($0.value))) })
            }
        }
    }

    /// Im Vergleich steht jede Zahl auf ihrer Seite der Grenze, und Zahlen berühren sich nie.
    func testCompareLayout() {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        for goal in [target, TargetRange(systolicBelow: 120, diastolicBelow: 100), nil] {
            for reading in [(131, 82), (141, 88), (141, 82), (131, 88), (190, 120), (100, 60)] {
                let mean = Average(systolic: reading.0, diastolic: reading.1)
                let plan = CompareLayout([mean, Average(systolic: 133, diastolic: 84)], target: goal, digit: 36, label: 15, unit: 1.1)
                let upper = plan.number(mean, isUpper: true)
                let lower = plan.number(mean, isUpper: false)
                XCTAssertGreaterThanOrEqual(upper, -0.01, "\(reading)")
                XCTAssertGreaterThanOrEqual(lower - upper, 36 + 8 - 0.01, "\(reading)")
                guard let goal else { continue }
                XCTAssertLessThanOrEqual(lower + 36, plan.height + 0.01, "\(reading)")
                let check = goal.check(mean)
                XCTAssertEqual(upper + 36 <= plan.y(Double(goal.systolicBelow)), check.isUpperOver)
                XCTAssertEqual(lower + 36 <= plan.y(Double(goal.diastolicBelow)), check.isLowerOver)
            }
        }
    }

    /// Himbeere ist nur die Strecke zwischen Wert und Ziellinie: oben das Stück über der Linie, unten die Verbindung vom Strichende zur Linie.
    func testBarSpan() {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        func span(_ systolic: Int, _ diastolic: Int, _ target: TargetRange?) -> BarSpan {
            BarSpan(systolic: systolic, diastolic: diastolic, width: 6, target: target) { CGFloat(140 - $0) * 2 }
        }
        let under = span(133, 84, target)
        XCTAssertFalse(under.isOver)
        XCTAssertEqual(under.top, 14)
        XCTAssertEqual(under.height, 98)
        XCTAssertEqual(under.pieces, [BarSpan.Piece(top: 0, height: 98, isOver: false)])
        let over = span(139, 87, target)
        XCTAssertTrue(over.isOver)
        XCTAssertEqual(over.top, 2)
        XCTAssertEqual(over.height, 104)
        XCTAssertEqual(over.pieces.map(\.isOver), [true, false])
        // Die Stücke zusammen reichen ohne Lücke genau vom oberen bis zum unteren Wert.
        XCTAssertEqual(over.pieces.map(\.height).reduce(0, +), 104, accuracy: 0.01)
        XCTAssertEqual(over.pieces.last?.top, over.pieces.first?.height)
        XCTAssertEqual(over.top + (over.pieces.last.map { $0.top + $0.height } ?? 0), 106, accuracy: 0.01, "87 liegt bei 106: Der Strich endet am Wert")
        XCTAssertEqual(over.pieces.first?.height, 8, "139 liegt 4 über 135: genau bis zur Grenze, nicht darunter")
        XCTAssertEqual(over.link, BarSpan.Piece(top: 104, height: 4, isOver: true), "87 liegt 2 über 85: genau bis zur Linie")
        XCTAssertEqual(over.linkRect(x: 10)?.maxY ?? 0, 110, accuracy: 0.01, "Die Linie von 85 liegt bei 110")
        // Gezeichnet wird genau, was gerechnet ist: gleiche Breite, gleiche Höhe.
        for (piece, outline) in zip(over.pieces, over.outlines(x: 10)) {
            let box = outline.path.boundingBoxOfPath
            XCTAssertEqual(box.minX, 10, accuracy: 0.01)
            XCTAssertEqual(box.width, 6, accuracy: 0.01)
            XCTAssertEqual(box.minY, over.top + piece.top, accuracy: 0.01)
            XCTAssertEqual(box.height, piece.height, accuracy: 0.01)
        }
        // Nur einer der zwei Werte zu hoch: nur dieses Zeichen.
        let lower = span(133, 85, target)
        XCTAssertEqual(lower.pieces.map(\.isOver), [false])
        XCTAssertEqual(lower.height, 96 - BarSpan.least)
        XCTAssertEqual(lower.link?.height ?? 0, BarSpan.least, accuracy: 0.01, "Genau 85 ist nicht unter 85 und bleibt zu sehen")
        XCTAssertNil(under.link)
        XCTAssertNil(span(139, 80, target).link)
        XCTAssertEqual(span(135, 80, target).pieces.map(\.isOver), [true, false])
        XCTAssertEqual(span(135, 80, target).pieces.first?.height, BarSpan.least, "Genau auf der Grenze bleibt ein schmales Stück zu sehen")
        // Die Kappe steht auf der Linie von 135 (bei 10) und ragt nicht in die Zone darunter. Das untere Ende bleibt am Wert.
        for near in [135, 136] {
            let edge = span(near, 80, target)
            XCTAssertEqual(edge.top + (edge.pieces.first?.height ?? 0), 10, accuracy: 0.01, "\(near)")
            XCTAssertEqual(edge.top + edge.height, 120, accuracy: 0.01, "\(near)")
            XCTAssertEqual(edge.pieces.map(\.height).reduce(0, +), edge.height, accuracy: 0.01, "\(near)")
        }
        // Auch der kürzeste Strich behält ein Stück in der Farbe seiner Tageszeit.
        for short in [span(139, 137, target), span(136, 86, target)] {
            XCTAssertTrue(short.pieces.allSatisfy { $0.height > 0 })
            XCTAssertEqual(short.pieces.map(\.height).reduce(0, +), short.height, accuracy: 0.01)
        }
        XCTAssertFalse(span(200, 120, nil).isOver)
        XCTAssertEqual(span(200, 120, nil).pieces.count, 1)
    }

    /// Unten zu hoch: Die Verbindung schließt in jeder Breite ohne Lücke an den Strich an und endet genau auf der Ziellinie.
    func testLinkReachesTheGoalLine() throws {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        for width in [CGFloat(4.5), 11, 12, 16, 22, 24, 32] {
            for reading in [(140, 88), (133, 85), (133, 86), (120, 110)] {
                let name = "\(reading.0)/\(reading.1), \(width)"
                let span = BarSpan(systolic: reading.0, diastolic: reading.1, width: width, target: target) { CGFloat(160 - $0) * 3 }
                let link = try XCTUnwrap(span.link, name)
                let rect = try XCTUnwrap(span.linkRect(x: 0), name)
                XCTAssertEqual(link.top, span.height, accuracy: 0.01, name)
                XCTAssertGreaterThanOrEqual(link.height, BarSpan.least - 0.01, name)
                XCTAssertEqual(rect.maxY, 225, accuracy: 0.01, name)
                XCTAssertLessThan(rect.minY, span.top + span.height, name)
                XCTAssertEqual(rect.width, width, name)
                // Strich und Verbindung sind eine Form: der Strich endet gerade, die Verbindung unten rund. Nichts steht seitlich vor.
                let below = try XCTUnwrap(span.linkOutline(x: 0), name)
                XCTAssertEqual(below.boundingBoxOfPath.maxY, 225, accuracy: 0.01, name)
                let last = try XCTUnwrap(span.outlines(x: 0).last, name)
                let corner = CGPoint(x: 0.05, y: span.top + span.height - 0.05)
                XCTAssertTrue(last.path.contains(corner), "\(name): gerades Strichende")
                XCTAssertFalse(below.contains(CGPoint(x: 0.05, y: 224.95)), "\(name): rund an der Linie")
            }
        }
    }

    /// „3 über Ziel“ kommt aus den gezeigten Zahlen. Im Ziel und genau auf der Grenze steht nichts.
    @MainActor
    func testExcess() {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        func excess(_ systolic: Int, _ diastolic: Int) -> Excess { Excess(Average(systolic: systolic, diastolic: diastolic), target: target) }
        XCTAssertEqual(excess(139, 88).upper, 4)
        XCTAssertEqual(excess(139, 88).lower, 3)
        XCTAssertEqual(excess(139, 88).lines.count, 2)
        XCTAssertEqual(excess(131, 88).upper, 0)
        XCTAssertEqual(excess(131, 88).lines, [T("goal.over.named", T("value.bottom"), 3)])
        XCTAssertTrue(excess(134, 84).lines.isEmpty)
        XCTAssertTrue(excess(135, 85).lines.isEmpty)
    }

    /// Über einem Tag, der das Ziel verfehlt, steht der höchste verfehlte Wert, in jeder Spur für sich; an allen anderen nichts.
    @MainActor
    func testWeekNamesMissedDays() {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        func missed(_ readings: [ReadingValue], _ track: Track) -> Int? {
            WeekTracks.missed(WeekColumn(day: date(9, 0), readings: readings), track, target: target).map { track.number($0.shown(target)) }
        }
        XCTAssertEqual(missed([r(9, 7, 140, 88), r(9, 19, 128, 79)], .upper), 140)
        XCTAssertEqual(missed([r(9, 7, 140, 88), r(9, 19, 128, 79)], .lower), 88)
        XCTAssertEqual(missed([r(9, 7, 138, 82), r(9, 19, 141, 80)], .upper), 141, "Der höhere von zweien")
        XCTAssertNil(missed([r(9, 7, 131, 82), r(9, 19, 133, 85)], .upper))
        XCTAssertEqual(missed([r(9, 7, 131, 82), r(9, 19, 133, 85)], .lower), 85)
        for track in Track.allCases {
            XCTAssertNil(missed([r(9, 7, 131, 82), r(9, 19, 128, 79)], track))
            XCTAssertNil(missed([], track))
        }
    }

    /// Der Strich selbst zeigt nur die Strecke vom oberen bis zum unteren Wert, auch wenn einer nicht im Ziel ist.
    func testBarSpanEndsAtItsValues() {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        func y(_ value: Double) -> CGFloat { CGFloat(160 - value) * 2 }
        for reading in [(132, 82), (152, 88), (128, 88), (145, 80), (105, 62), (134, 84)] {
            let name = "\(reading.0)/\(reading.1)"
            let span = BarSpan(systolic: reading.0, diastolic: reading.1, width: 24, target: target, y: y)
            let boxes = span.outlines(x: 0).map { $0.path.boundingBoxOfPath }
            XCTAssertEqual(boxes.map(\.minY).min() ?? 0, y(Double(reading.0)), accuracy: 0.05, name)
            XCTAssertEqual(boxes.map(\.maxY).max() ?? 0, y(Double(reading.1)), accuracy: 0.05, name)
            XCTAssertEqual(span.pieces.contains(where: \.isOver), reading.0 >= 135, name)
            XCTAssertEqual(span.link != nil, reading.1 >= 85, name)
        }
    }

    /// Eine Regel in jedem Bild: Ein Wert liegt genau dann in seiner Fläche, wenn er im Ziel ist, und nur sonst ist er Himbeere.
    /// Geprüft am Strich von „Heute“ und an den Punkten in Woche, Bericht und PDF.
    func testEndsLieInTheirZones() {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        for reading in [(134, 84), (135, 84), (134, 85), (135, 85), (141, 89), (118, 70), (160, 110)] {
            let name = "\(reading.0)/\(reading.1)"
            let mean = Average(systolic: reading.0, diastolic: reading.1)
            let today = ScaleLayout(mean: mean, target: target, height: 170)
            let span = BarSpan(mean, width: 24, target: target, y: today.y)
            let zones = GoalZones(target, spans: [span], bottom: 194, y: today.y)
            let end = span.top + span.height
            XCTAssertEqual(span.top > zones.upper + 0.001, reading.0 < 135, name)
            XCTAssertEqual(end > zones.lower + 0.001, reading.1 < 85, name)
            XCTAssertLessThanOrEqual(end, zones.bottom + 0.01, name)
            XCTAssertEqual(span.pieces.first?.isOver, reading.0 >= 135, name)
            XCTAssertEqual(span.link != nil, reading.1 >= 85, name)
            // Woche klein und groß, Bericht, PDF: Der ganze Punkt steht auf seiner Seite der Linie, auch einen mmHg daneben.
            for (height, radius) in [(21, 4), (42, 5), (86, 6.5), (88, 5), (40, 1.2), (26, 2.3)] as [(CGFloat, CGFloat)] {
                let plan = TrackLayout([mean], target: target, height: height)
                for (track, isOver) in [(Track.upper, reading.0 >= 135), (Track.lower, reading.1 >= 85)] {
                    let dot = plan.dot(mean, track, target: target, radius: radius)
                    XCTAssertEqual(dot.isOver, isOver, name)
                    if isOver {
                        XCTAssertLessThanOrEqual(dot.y + radius, plan.line + 0.01, name)
                    } else {
                        XCTAssertGreaterThanOrEqual(dot.y - radius, plan.line, name)
                        XCTAssertLessThanOrEqual(dot.y + radius, height + TrackLayout.tail, "\(name) bleibt in der Fläche")
                    }
                }
            }
        }
    }

    /// Prüfregel für alle Diagramme: Ein Wert über der Grenze wird über der Grenzlinie gezeichnet, oben wie unten.
    /// Woche, Messwoche, Bericht und PDF als Punkte, Heute, Eintragen und Vergleich als Strich.
    func testValuesOverTheLimitAreDrawnAboveTheLine() {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        for reading in [(136, 86), (142, 88), (128, 86), (131, 88), (136, 80), (160, 110)] {
            let name = "\(reading.0)/\(reading.1)"
            let mean = Average(systolic: reading.0, diastolic: reading.1)
            let means = [mean, Average(systolic: 124, diastolic: 76)]
            let week = TrackLayout(means, target: target, height: 42)
            let report = BandLayout(means, target: target, count: 30, width: 300, height: 88)
            for (tracks, radius) in [(week, CGFloat(5)), (report.tracks, report.radius)] {
                for track in Track.allCases where track.value(mean) > Double(track.limit(target)) {
                    let dot = tracks.dot(mean, track, target: target, radius: radius)
                    XCTAssertTrue(dot.isOver, name)
                    XCTAssertLessThanOrEqual(dot.y + radius, tracks.line + 0.01, name)
                }
            }
            let today = ScaleLayout(mean: mean, target: target, height: 170)
            let compare = CompareLayout(means, target: target, digit: 36, label: 15, unit: 1.1)
            let scales: [(Double) -> CGFloat] = [today.y, compare.y]
            for y in scales {
                let span = BarSpan(mean, width: 24, target: target, y: y)
                if reading.0 > 135 { XCTAssertLessThan(span.top, y(135), name) }
                if reading.1 > 85 { XCTAssertLessThan(span.top + span.height, y(85), name) }
            }
        }
    }

    /// Zwei getrennte Zonen: Himbeere liegt nie in einer Fläche, auch wenn mehrere Striche im selben Bild stehen, und jedes obere Ende im Ziel
    /// liegt in der oberen, solange dort kein unteres Ende in Himbeere steht.
    func testRedNeverLiesInAZone() {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        // Alle Striche eines Bilds auf einer Skala, 120 Punkte hoch.
        func scale(_ means: [Average]) -> (Double) -> CGFloat {
            let top = max(means.map(\.exactSystolic).max() ?? 135, 135)
            let bottom = min(means.map(\.exactDiastolic).min() ?? 85, 85)
            return { CGFloat((top - $0) / (top - bottom)) * 120 }
        }
        let sets = [[(133, 84), (140, 88), (131, 82)], [(135, 85), (134, 84)], [(118, 88), (126, 79)], [(160, 125), (112, 70)], [(108, 62)]]
        for days in sets {
            let means = days.map { Average(systolic: $0.0, diastolic: $0.1) }
            let y = scale(means)
            let spans = means.map { BarSpan($0, width: 11, target: target, y: y) }
            let zones = GoalZones(target, spans: spans, bottom: 130, y: y)
            XCTAssertLessThan(zones.upperEnd, zones.lower, "Zwischen beiden Zonen bleibt Platz")
            for span in spans {
                var red = span.pieces.filter(\.isOver)
                if let link = span.link { red.append(link) }
                for piece in red {
                    let top = span.top + piece.top
                    let end = top + piece.height
                    XCTAssertTrue(end <= zones.upper + 0.01 || (top >= zones.upperEnd && end <= zones.lower + 0.01), "\(days)")
                }
            }
        }
        let calm = [Average(systolic: 134, diastolic: 84), Average(systolic: 121, diastolic: 74)]
        let y = scale(calm)
        let zones = GoalZones(target, spans: calm.map { BarSpan($0, width: 11, target: target, y: y) }, bottom: 130, y: y)
        for mean in calm { XCTAssertLessThan(y(mean.exactSystolic), zones.upperEnd) }
    }

    /// Der Bericht zeigt ein Diagramm. Ohne Wahl ist es die erste gemessene Tageszeit, und eine Wahl ohne Messungen führt nie ins Leere.
    @MainActor
    func testReportSwitch() {
        let both = ReportView.parts([r(14, 19, 128, 79), r(14, 7, 131, 82)])
        XCTAssertEqual(both, [.morning, .evening])
        XCTAssertEqual(ReportView.chosen(nil, in: both), .morning)
        XCTAssertEqual(ReportView.chosen(.evening, in: both), .evening)
        XCTAssertEqual(ReportView.chosen(.night, in: both), .morning)
        XCTAssertEqual(ReportView.chosen(.morning, in: ReportView.parts([r(14, 19, 128, 79)])), .evening)
        XCTAssertNil(ReportView.chosen(.morning, in: ReportView.parts([])))
        XCTAssertEqual(ReportView.parts([r(14, 13, 128, 79), r(14, 2, 128, 79), r(14, 7, 131, 82)]), [.morning, .daytime, .night], "Keine Tageszeit fällt weg")
    }

    /// Ein kommender Tag zeigt morgens und abends als offen. Was gemessen oder vorbei ist, ist es nicht mehr.
    @MainActor
    func testOpenDayShowsMorningAndEvening() {
        let now = date(8, 20)
        let week = Insights.firstWeek(now: now)
        XCTAssertEqual(week.count, 7)
        for day in week.dropFirst() { XCTAssertEqual(WeekTracks.openParts(day, now: now), [.morning, .evening]) }
        let measured = WeekColumn(day: date(9, 0), readings: [r(9, 7, 130, 80)])
        XCTAssertEqual(WeekTracks.openParts(measured, now: now), [.evening])
        XCTAssertEqual(WeekTracks.openParts(WeekColumn(day: date(7, 0), readings: []), now: now), [], "Vorbei ist nicht offen")
    }

    /// Eine Regel überall: Was nicht mitgezählt wird, ist Himbeere, und umgekehrt. In Woche, Tag, Bericht und PDF.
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
                BarSpan(systolic: item.systolic, diastolic: item.diastolic, width: 4.5, target: target) { CGFloat(180 - $0) * unit }.isOver
            }
            XCTAssertEqual(marked, week.filter { !target.contains($0) })
            XCTAssertEqual(marked.count, week.count - hits)
            for item in week {
                let span = BarSpan(systolic: item.systolic, diastolic: item.diastolic, width: 4.5, target: target) { CGFloat(180 - $0) * unit }
                let isRed = span.pieces.contains(where: \.isOver) || span.link != nil
                XCTAssertEqual(span.isOver, isRed)
            }
        }
        // Bericht und PDF: je Tag ein Mittel; so viele Tage im Ziel, wie Tage ohne Himbeere in beiden Spuren.
        let days = Insights.chartDays(week, period: .week, now: now, calendar: calendar)
        XCTAssertEqual(days.count, 7)
        for part in [Daypart.morning, .evening] {
            let means = Insights.dailyMeans(week, part, first: days.first, count: days.count, calendar: calendar).compactMap { $0 }
            let layout = TrackLayout(means, target: target, height: 60)
            let plain = means.filter { mean in !Track.allCases.contains { layout.dot(mean, $0, target: target, radius: 5).isOver } }
            let found = Insights.daysInTarget(week, part, target: target, calendar: calendar)
            XCTAssertEqual(found.hits, plain.count)
            XCTAssertEqual(found.days, means.count)
        }
        let spoken = Spoken.mean(Average(systolic: 133, diastolic: 85), target: target)
        XCTAssertTrue(spoken.contains(T("spoken.under", 135)))
        XCTAssertTrue(spoken.contains(T("spoken.notunder", 85)))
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

    func testLastTwoWordsStayTogether() {
        XCTAssertEqual("zum Termin mit.".withoutWidow, "zum Termin\u{00A0}mit.")
        XCTAssertEqual("Fertig.".withoutWidow, "Fertig.")
    }

    /// Im Tagesblatt stehen die Zahlen an den Enden und nie übereinander.
    @MainActor
    func testDayNumbersKeepApart() {
        let long = DaySheet.places(BarSpan(top: 10, bottom: 150, width: 12), digit: 18, height: 168)
        XCTAssertEqual(long.upper, 10)
        XCTAssertEqual(long.lower, 132)
        let short = DaySheet.places(BarSpan(top: 150, bottom: 162, width: 12), digit: 18, height: 168)
        XCTAssertGreaterThanOrEqual(short.lower - short.upper, 26)
        XCTAssertLessThanOrEqual(short.lower + 18, 168)
    }

    /// Im Tagesblatt sitzt keine Zahl auf einer Grenze: im Ziel steht sie ganz darunter, sonst ganz darüber.
    @MainActor
    func testDayNumbersKeepOffGoalLines() {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        for reading in [(131, 83), (129, 81), (137, 86), (140, 88), (134, 84), (135, 85), (118, 70), (160, 100)] {
            let name = "\(reading.0)/\(reading.1)"
            for digit in [CGFloat(18), 29] {
                let span = BarSpan(systolic: reading.0, diastolic: reading.1, width: 12, target: target) { CGFloat(140 - $0) * 3 }
                let places = DaySheet.places(span, digit: digit, height: 168)
                for (top, line, isOver) in [(places.upper, CGFloat(15), reading.0 >= 135), (places.lower, CGFloat(165), reading.1 >= 85)] {
                    if isOver {
                        XCTAssertLessThanOrEqual(top + digit, line - DaySheet.lineGap + 0.01, name)
                    } else {
                        XCTAssertGreaterThanOrEqual(top, line + DaySheet.lineGap - 0.01, name)
                    }
                }
                XCTAssertGreaterThanOrEqual(places.lower - places.upper, digit + 8, name)
            }
        }
        // Ziele dicht beieinander: Die Zahlen berühren sich trotzdem nie.
        let narrow = TargetRange(systolicBelow: 100, diastolicBelow: 90)
        let tight = DaySheet.places(BarSpan(systolic: 98, diastolic: 92, width: 12, target: narrow) { CGFloat(110 - $0) * 2 }, digit: 18, height: 168)
        XCTAssertGreaterThanOrEqual(tight.lower - tight.upper, 26)
    }

    /// Beide Bilder liegen in der App, und die Hinweise zeigen auf Stellen im Bild.
    @MainActor
    func testPosturePictures() throws {
        let person = try XCTUnwrap(UIImage(named: "haltung"))
        XCTAssertEqual(person.size.width / person.size.height, PostureFigure.size.width / PostureFigure.size.height, accuracy: 0.002)
        let arm = try XCTUnwrap(UIImage(named: "manschette"))
        XCTAssertEqual(arm.size.width / arm.size.height, CuffPhoto.size.width / CuffPhoto.size.height, accuracy: 0.002)
        for spot in [PostureGuide.Spot.back, PostureGuide.Spot.cuff, PostureGuide.Spot.arm, PostureGuide.Spot.foot] {
            XCTAssertTrue(CGRect(origin: .zero, size: PostureGuide.size).contains(PostureGuide.place(spot)))
        }
    }

    /// Der Satz zur Messwoche nennt nur dann eine Lücke, wenn genau eine Messung fehlt.
    @MainActor
    func testWeekSentence() throws {
        let sunday = try XCTUnwrap(AppClock.parse("2026-12-13T19:36:30"))
        let values = DemoData.samples(now: sunday, isFixed: true, calendar: calendar).map(\.value)
        let full = Insights.weekColumns(values, now: sunday, calendar: calendar)
        XCTAssertTrue(Insights.missing(full).isEmpty)
        XCTAssertEqual(WeekDoneView.sentence(full), T("week.done.text"))
        let missed = Insights.weekColumns(values.filter { $0.date != date(8, 19, 34) }, now: sunday, calendar: calendar)
        XCTAssertEqual(Insights.missing(missed), [WeekGap(day: date(8, 0), part: .evening)])
        XCTAssertTrue(WeekDoneView.sentence(missed).contains(date(8, 0).weekdayLong))
        let empty = Insights.weekColumns([], now: sunday, calendar: calendar)
        XCTAssertEqual(WeekDoneView.sentence(empty), T("week.done.text"), "Ohne Messungen wird nichts gezählt")
        let gaps = Insights.weekColumns(values.filter { $0.date != date(8, 19, 34) && $0.date != date(8, 19, 32) }, now: sunday, calendar: calendar)
        let left = gaps.flatMap(\.readings).filter { $0.daypart == .morning || $0.daypart == .evening }.count
        XCTAssertEqual(WeekDoneView.sentence(gaps), TN("week.mean", left) + ".", "Fehlen mehrere, steht da, aus wie vielen das Mittel ist")
    }

    /// Der Satz zur eigenen Woche zählt Morgen und Abende wie der Bericht.
    @MainActor
    func testWeekOwnSentence() {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        let readings = (8...14).flatMap { [r($0, 7, $0 == 9 ? 140 : 131, 82), r($0, 19, 128, 79)] }
        XCTAssertEqual(WeekDoneView.days(readings, .morning, target: target), T("week.days.morning", 6, 7))
        XCTAssertEqual(WeekDoneView.days(readings, .evening, target: target), T("week.days.evening", 7, 7))
        XCTAssertEqual(WeekDoneView.days(readings, .morning, target: nil), Daypart.morning.title, "Ohne Ziel wird nichts gezählt")
    }

    /// Mehr als zwei Messungen je Tageszeit füllen keine Lücke an einem anderen Tag.
    @MainActor
    func testWeekCount() {
        let columns = Insights.weekColumns([r(14, 7, 130, 80), r(14, 8, 130, 80), r(14, 9, 130, 80), r(13, 19, 128, 79), r(13, 13, 128, 79)],
                                           now: date(14, 22), calendar: calendar)
        XCTAssertEqual(Insights.weekCount(columns), 3)
        XCTAssertEqual(Insights.weekGoal, 28)
        XCTAssertEqual(Insights.firstWeek(now: date(14, 9), calendar: calendar).first?.day, date(14, 0))
    }

    /// Der Kreis auf „Heute“ beginnt am Tag der ersten Messung, füllt sich und macht nach sieben Tagen den letzten sieben Platz.
    func testFirstWeekGrowsFromDayOne() throws {
        let empty = try XCTUnwrap(Insights.firstWeekColumns([], now: date(8, 9), calendar: calendar))
        XCTAssertEqual(empty.map(\.day), (8...14).map { date($0, 0) })
        XCTAssertEqual(Insights.weekCount(empty), 0)
        let readings = [r(8, 19, 130, 80), r(9, 7, 131, 81), r(9, 13, 128, 79), r(9, 19, 129, 80)]
        let second = try XCTUnwrap(Insights.firstWeekColumns(readings, now: date(9, 20), calendar: calendar))
        XCTAssertEqual(second.first?.day, date(8, 0))
        XCTAssertEqual(Insights.weekCount(second), 3, "Gezählt wird nur morgens und abends")
        XCTAssertNotNil(Insights.firstWeekColumns(readings, now: date(14, 23), calendar: calendar))
        XCTAssertNil(Insights.firstWeekColumns(readings, now: date(15, 0), calendar: calendar))
    }

    /// Der Kreis gilt für die laufende Messwoche. Danach stehen die letzten sieben Tage da; nach einer langen Pause beginnt er neu.
    func testMeasuringWeekEndsAndStartsAgain() throws {
        let start = try XCTUnwrap(Insights.measuringWeek([], now: date(8, 9), calendar: calendar))
        XCTAssertEqual(start.map(\.day), (8...14).map { date($0, 0) })
        let readings = (1...9).flatMap { [r($0, 7, 130, 80), r($0, 7, 131, 81), r($0, 13, 128, 79), r($0, 19, 129, 80)] }
        let running = try XCTUnwrap(Insights.measuringWeek(readings.filter { $0.date < date(8, 0) }, now: date(7, 21), calendar: calendar))
        XCTAssertEqual(running.map(\.day), (1...7).map { date($0, 0) })
        XCTAssertTrue(running.flatMap(\.readings).allSatisfy { $0.daypart != .daytime })
        XCTAssertNil(Insights.measuringWeek(readings, now: date(9, 21), calendar: calendar), "Die erste Woche ist vorbei")
        let rolling = Insights.weekColumns(readings, now: date(9, 21), calendar: calendar)
        XCTAssertEqual(rolling.map(\.day), (3...9).map { date($0, 0) })
        XCTAssertEqual(Insights.weekCount(rolling), 21, "Sieben Tage, je zwei morgens und eine abends")
        XCTAssertNil(Insights.measuringWeek(readings, now: date(15, 9), calendar: calendar))
        // Sieben Tage ohne Messung: Die nächste Messwoche beginnt mit der nächsten Messung, vorher heute.
        XCTAssertEqual(Insights.measuringWeek(readings, now: date(16, 9), calendar: calendar)?.first?.day, date(16, 0))
        let again = try XCTUnwrap(Insights.measuringWeek(readings + [r(18, 7, 130, 80)], now: date(19, 9), calendar: calendar))
        XCTAssertEqual(again.first?.day, date(18, 0))
        XCTAssertEqual(Insights.weekCount(again), 1)
    }

    /// Der Klartext unter der Woche zählt wie der Bericht und wählt Einzahl und Mehrzahl.
    @MainActor
    func testWeekSentences() throws {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        let now = try XCTUnwrap(AppClock.parse("2026-12-10T09:41:00"))
        let week = Insights.weekColumns(DemoData.samples(now: now, isFixed: true).map(\.value), now: now).flatMap(\.readings)
        XCTAssertEqual(WeekSentences.text(week, .morning, target: target), T("week.days.morning", 5, 7), "Immer „im Ziel“ gezählt, nie im Wechsel")
        XCTAssertEqual(WeekSentences.text(week, .evening, target: target), T("week.days.evening", 5, 5))
        XCTAssertEqual(WeekSentences.text([r(9, 7, 140, 80)], .morning, target: target), T("week.days.morning.one", 0, 1))
        XCTAssertEqual(WeekSentences.text([r(9, 7, 130, 80)], .morning, target: target), T("week.days.morning.one", 1, 1))
        XCTAssertEqual(WeekSentences.text([r(9, 19, 130, 85)], .evening, target: target), T("week.days.evening.one", 0, 1))
        XCTAssertNil(WeekSentences.text([r(9, 7, 130, 80)], .evening, target: target), "Nicht gemessen: kein Satz")
        XCTAssertEqual(WeekSentences.text([r(9, 7, 130, 80)], .morning, target: nil), Daypart.morning.title)
    }

    /// Die eine Zeile unter der Woche zählt genau wie die Sätze der größten Schrift, und keine Tageszeit fällt weg.
    @MainActor
    func testWeekLine() {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        let week = [r(8, 7, 140, 80), r(9, 7, 130, 80), r(9, 13, 128, 79), r(9, 19, 129, 80)]
        XCTAssertEqual(WeekLine.parts(week), [.morning, .evening, .daytime])
        XCTAssertTrue(WeekLine.text(week, .morning, target: target).hasSuffix(T("week.hits", 1, 2)))
        XCTAssertTrue(WeekLine.text(week, .evening, target: target).hasSuffix(T("week.hits", 1, 1)))
        XCTAssertEqual(WeekLine.text(week, .morning, target: nil), Daypart.morning.title)
    }

    /// Größte Schrift: neuester Tag zuerst, Tage, die noch kommen, fehlen.
    @MainActor
    func testWeekListShowsNewestFirst() {
        let days = Insights.firstWeek(now: date(8, 9), calendar: calendar)
        XCTAssertEqual(WeekList.shown(days, now: date(10, 9)).map(\.day), [date(10, 0), date(9, 0), date(8, 0)])
        XCTAssertEqual(WeekList.shown(days, now: date(14, 9)).count, 7)
    }

    /// „Mein Ziel“ öffnet mit jedem gespeicherten Ziel, auch mit einem ungewöhnlichen: Eine leere Spanne bräche die App ab.
    @MainActor
    func testTargetEditorNeverHasEmptyRange() {
        for upper in stride(from: 0, through: 300, by: 5) {
            XCTAssertTrue(TargetEditor.lowers(upper).contains(60))
            for lower in [0, 60, 85, 200] {
                let start = TargetEditor.start(TargetRange(systolicBelow: upper, diastolicBelow: lower))
                XCTAssertTrue(TargetEditor.uppers.contains(start.systolicBelow))
                XCTAssertTrue(TargetEditor.lowers(start.systolicBelow).contains(start.diastolicBelow))
            }
        }
        let usual = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        XCTAssertEqual(TargetEditor.start(usual), usual)
        XCTAssertEqual(TargetEditor.start(nil), TargetRange(systolicBelow: 130, diastolicBelow: 80))
    }

    /// Gerade gelöschte Messungen werden nicht mehr gelesen.
    @MainActor
    func testDeletedReadingsAreSkipped() throws {
        let container = try ModelContainer(for: Reading.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let kept = Reading(systolic: 130, diastolic: 80, pulse: 0)
        let gone = Reading(systolic: 140, diastolic: 90, pulse: 0)
        context.insert(kept)
        context.insert(gone)
        try context.save()
        let list = [kept, gone]
        context.delete(gone)
        XCTAssertEqual(list.alive.map(\.systolic), [130])
        try context.save()
        XCTAssertEqual(list.alive.map(\.systolic), [130])
    }

    /// Der Strich von heute ist immer größer als die Woche darunter, auf jedem iPhone.
    @MainActor
    func testTodayComesFirst() {
        for page in stride(from: CGFloat(300), through: 900, by: 20) {
            let plan = TodayView.heights(page)
            XCTAssertGreaterThan(plan.hero, plan.week)
            if page >= 430 { XCTAssertLessThanOrEqual(plan.hero + plan.week + TodayView.around, page + 0.01) }
        }
        XCTAssertLessThanOrEqual(TodayView.around + TodayView.leastHero + TodayView.leastWeek, 431, "Auch auf dem iPhone SE ohne Rollen")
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

    /// Die Woche wächst Punkt für Punkt und ist am Ende ganz da.
    @MainActor
    func testWeekGrowsDotByDot() {
        XCTAssertEqual(WeekTracks.growth(0, place: 0), 0)
        XCTAssertEqual(WeekTracks.growth(1, place: WeekTracks.places - 1), 1, accuracy: 0.001)
        XCTAssertGreaterThan(WeekTracks.growth(0.3, place: 0), WeekTracks.growth(0.3, place: 4))
    }

    // MARK: Verlauf

    @MainActor
    func testFilterTitle() {
        XCTAssertEqual(HistoryView.filterTitle(daypart: nil, tag: nil), T("history.filter.none"))
        XCTAssertEqual(HistoryView.filterTitle(daypart: .morning, tag: nil), Daypart.morning.title)
        XCTAssertEqual(HistoryView.filterTitle(daypart: nil, tag: .stressed), ReadingTag.stressed.title)
        XCTAssertEqual(HistoryView.filterTitle(daypart: .morning, tag: .stressed), T("history.filter.two"))
    }

    /// Neuester Tag zuerst. Die Legende „Nicht im Ziel“ steht nur da, wenn es ein solches Mittel gibt.
    func testHistoryDays() {
        let days = HistoryDay.days([r(13, 7, 100, 60), r(14, 7, 200, 120)], calendar: calendar)
        XCTAssertEqual(days.map(\.day), [date(14, 0), date(13, 0)])
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        XCTAssertEqual(days.map { $0.misses(target) }, [true, false])
    }

    /// Neue Gestaltung: „3 von 4 im Ziel“ zählt jede gemessene Tageszeit einmal, ohne Ziel oder Messung steht nichts da.
    func testHistoryHeadline() {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        let days = HistoryDay.days([r(13, 7, 140, 88), r(13, 13, 130, 80), r(13, 19, 129, 82), r(14, 7, 133, 84), r(14, 7, 131, 82)],
                                   calendar: calendar)
        XCTAssertEqual(HistoryDay.headline(days, target: target), T("history.single", 3, 4))
        XCTAssertNil(HistoryDay.headline(days, target: nil))
        XCTAssertNil(HistoryDay.headline([], target: target))
    }

    /// Der Hinweis nennt 184/100, die Zeile das Mittel: Darunter steht, woraus es besteht und welche Messung sehr hoch war.
    func testThePeakIsNamedUnderItsMean() {
        XCTAssertEqual(HistoryDay.peak([r(14, 7, 133, 84), r(14, 7, 131, 82), r(14, 9, 184, 100)]), T("history.peak", 3, "184/100"))
        XCTAssertEqual(HistoryDay.peak([r(14, 7, 184, 100), r(14, 7, 150, 112)]), T("history.peak", 2, "184/100, 150/112"))
        XCTAssertNil(HistoryDay.peak([r(14, 7, 184, 100)]), "eine einzelne Messung steht selbst in der Zeile")
        XCTAssertNil(HistoryDay.peak([r(14, 7, 140, 88), r(14, 7, 130, 80)]))
        XCTAssertNil(HistoryDay.peak([]))
    }

    /// Die Linie erst ab drei gemessenen Tagen einer Tageszeit, nie bei einer sehr hohen Messung, über 30 Tage nur mit Premium.
    func testTheTrendNeedsThreeDays() {
        let now = date(14, 12)
        let three = [r(12, 7, 130, 80), r(13, 7, 132, 81), r(14, 7, 134, 82), r(14, 7, 136, 84), r(13, 19, 128, 79)]
        let trend = HistoryTrend.of(three, period: .week, now: now, calendar: calendar)
        XCTAssertEqual(trend?.count, 7)
        XCTAssertEqual(trend?.means.first?.compactMap { $0?.exactSystolic }, [130, 132, 135])
        XCTAssertEqual(trend?.means.last?.count, 0, "ein Abend ist keine Linie")
        XCTAssertNil(HistoryTrend.of(Array(three.prefix(2)), period: .week, now: now, calendar: calendar))
        XCTAssertNil(HistoryTrend.of(three + [r(14, 9, 184, 100)], period: .week, now: now, calendar: calendar))
        XCTAssertNil(HistoryTrend.of(three, period: .quarter, now: now, calendar: calendar))
        XCTAssertEqual(HistoryTrend.of(three, period: .quarter, isUnlocked: true, now: now, calendar: calendar)?.count, 90)
        XCTAssertNil(HistoryTrend.of([], period: .week, now: now, calendar: calendar))
    }

    /// Keine Zeile endet halb an der Menüleiste: ganz da oder noch gar nicht. Sehr lange Texte bleiben immer sichtbar.
    func testALineIsNeverCutAtTheEdge() {
        XCTAssertEqual(WholeLine.opacity(height: 40, edge: 300, page: 600), 1)
        XCTAssertEqual(WholeLine.opacity(height: 40, edge: 40, page: 600), 1)
        XCTAssertEqual(WholeLine.opacity(height: 40, edge: 38, page: 600), 1, "nur Luft unter der Schrift fehlt")
        XCTAssertEqual(WholeLine.opacity(height: 40, edge: 30, page: 600), 0)
        XCTAssertEqual(WholeLine.opacity(height: 40, edge: -100, page: 600), 0)
        XCTAssertEqual(WholeLine.opacity(height: 400, edge: 100, page: 600), 1, "passt nie ganz hinein")
        XCTAssertEqual(WholeLine.opacity(height: 40, edge: nil, page: 0), 1)
    }

    /// „5 von 7 im Ziel“ bleibt in einer Zeile: erst voll, dann etwas kleiner, zuletzt nur die Zahlen in voller Größe.
    @MainActor
    func testTheCountStaysOnOneLine() {
        let hits: [(hits: Int, days: Int)] = [(hits: 5, days: 7), (hits: 5, days: 5)]
        let wide: (String, CGFloat) -> CGFloat = { _, size in size * 7 }
        XCTAssertEqual(HistoryView.countPlan(hits, room: 120, full: 15, width: wide).size, 15)
        let smaller = HistoryView.countPlan(hits, room: 105, full: 15, width: wide)
        XCTAssertEqual(smaller.size, 14, accuracy: 0.001)
        XCTAssertFalse(smaller.isShort)
        let short = HistoryView.countPlan(hits, room: 80, full: 15, width: wide)
        XCTAssertEqual(short.size, 15)
        XCTAssertTrue(short.isShort)
    }

    // MARK: Das Bild über der Liste

    private static let home = TargetRange(systolicBelow: 135, diastolicBelow: 85)

    @MainActor
    private func picture(_ readings: [ReadingValue], period: Period = .week, target: TargetRange? = PulsbuchTests.home,
                         isUnlocked: Bool = false) -> HistoryBars? {
        HistoryBars.of(readings, period: period, target: target, isUnlocked: isUnlocked, now: date(14, 12), calendar: calendar)
    }

    @MainActor
    private func layout(_ picture: HistoryBars) -> HistoryBarsLayout {
        HistoryBarsLayout(picture, plot: 336, height: 244, size: 15, measure: { text, size in CGFloat(text.count) * size * 0.6 })
    }

    /// Mehrere Messungen einer Tageszeit sind ein Strich, eine fehlende ist keiner. Himbeere genau dort, wo auch die Liste ihren Punkt hat.
    @MainActor
    func testThePictureShowsOneStrokePerSitting() throws {
        let week = [r(13, 7, 140, 88), r(13, 19, 129, 82), r(14, 7, 134, 84), r(14, 7, 132, 84)]
        let shown = try XCTUnwrap(picture(week))
        XCTAssertEqual(shown.count, 7)
        XCTAssertEqual(shown.today, 6)
        XCTAssertEqual(shown.bars.map(\.day), [5, 5, 6])
        XCTAssertEqual(shown.bars.map(\.isOver), [true, false, false])
        XCTAssertEqual(shown.bars.map(\.place), [-0.5, 0.5, -0.5])
        XCTAssertEqual([0, 1, 2].map { shown.upperText($0) }, [140, nil, 133], "nicht im Ziel und heute")
        XCTAssertEqual([0, 1, 2].map { shown.lowerText($0) }, [88, nil, 84])
        XCTAssertEqual(try XCTUnwrap(picture([r(14, 7, 130, 80)])).bars.map(\.place), [0], "nur morgens: in der Mitte")
        XCTAssertNil(picture([]))
    }

    /// Ohne verglichenes Ziel keine Linien und kein Himbeere.
    @MainActor
    func testThePictureWithoutATargetJudgesNothing() throws {
        let shown = try XCTUnwrap(picture([r(13, 7, 160, 98), r(14, 7, 133, 84)], target: nil))
        XCTAssertFalse(shown.bars.contains { $0.isOver })
        let plan = layout(shown)
        XCTAssertTrue(plan.lines.isEmpty)
        XCTAssertFalse(plan.labels.contains { $0.isOver })
    }

    /// 7 und 30 Tage sind frei, mehr gehört wie im Bericht zu Premium. Ab 46 Tagen gibt es keine einzelnen Striche.
    @MainActor
    func testThePictureKeepsTheFreePeriods() {
        let few = [r(13, 7, 130, 80), r(14, 7, 131, 81)]
        XCTAssertEqual(picture(few, period: .month)?.count, 30)
        XCTAssertNil(picture(few, period: .all))
        XCTAssertEqual(picture(few, period: .all, isUnlocked: true)?.count, 2)
        XCTAssertNil(picture(few, period: .quarter, isUnlocked: true))
    }

    /// Steckt eine sehr hohe Messung in einem Mittel, zeigt der Strich genau diese Messung: 184/100 wie im Hinweis, nie 184 über dem
    /// unteren Wert des Mittels.
    @MainActor
    func testThePictureNamesAVeryHighReading() throws {
        let shown = try XCTUnwrap(picture([r(13, 7, 130, 80), r(14, 7, 133, 84), r(14, 7, 131, 82), r(14, 9, 184, 100)]))
        XCTAssertEqual(shown.bars.last?.value.shown(Self.home).text, "184/100")
        XCTAssertEqual(shown.singles, ["184/100"])
        XCTAssertEqual(shown.upperText(1), 184)
        XCTAssertEqual(shown.lowerText(1), 100)
        XCTAssertTrue(HistoryBarsView.spoken(shown).contains("184/100"))
        let plan = layout(shown)
        XCTAssertEqual(plan.high, 184)
        XCTAssertTrue(plan.labels.contains { $0.text == "184" && $0.isOver })
        XCTAssertTrue(plan.labels.contains { $0.text == "100" && $0.isOver })
        let low = try XCTUnwrap(picture([r(14, 7, 130, 112), r(14, 7, 110, 60), r(14, 7, 110, 60)]))
        XCTAssertEqual(low.singles, ["130/112"], "auch ein sehr hoher unterer Wert steht mit seinem oberen da")
        XCTAssertEqual(low.lowerText(0), 112)
        XCTAssertEqual(low.upperText(0), 130)
        let two = try XCTUnwrap(picture([r(14, 7, 190, 100), r(14, 9, 184, 98)]))
        XCTAssertEqual(two.singles, ["184/98"], "die neueste, wie im Hinweis")
        XCTAssertEqual(picture([r(14, 7, 184, 100)])?.singles, [], "nur eine Messung: da ist nichts zu erklären")
        XCTAssertEqual(picture([r(14, 7, 140, 88), r(14, 7, 138, 86)])?.singles, [])
    }

    /// Abends hohl, morgens gefüllt. Innen bleibt auch im Monat auf dem kleinen iPhone ein Spalt.
    @MainActor
    func testEveningStrokesAreHollow() throws {
        let days = [r(13, 7, 130, 80), r(13, 19, 129, 82)]
        XCTAssertEqual(try XCTUnwrap(picture(days)).bars.map(\.isHollow), [false, true])
        let longest = try XCTUnwrap(picture(days + [r(1, 7, 131, 81)], period: .all, isUnlocked: true))
        XCTAssertEqual(longest.count, HistoryBars.mostPairedDays)
        XCTAssertNil(longest.mix)
        let plan = HistoryBarsLayout(longest, plot: 290, height: 140, size: 15, measure: { text, size in CGFloat(text.count) * size * 0.6 })
        XCTAssertGreaterThan(plan.barWidth - 2 * plan.rim, 1)
    }

    /// Im Monat ein Strich je Tag: das Mittel aus Morgen- und Abendmittel, gleich gewichtet, gefüllt und in der Mitte seines Tages.
    @MainActor
    func testTheMonthShowsOneStrokePerDay() throws {
        let days = [r(12, 7, 142, 88), r(12, 7, 138, 88), r(12, 19, 132, 84), r(13, 7, 136, 84), r(13, 19, 128, 80), r(14, 7, 133, 84)]
        let shown = try XCTUnwrap(picture(days, period: .month))
        XCTAssertEqual(shown.mix, .morningEvening)
        XCTAssertEqual(shown.bars.map(\.day), [27, 28, 29])
        XCTAssertEqual(shown.bars.map { $0.value.text }, ["136/86", "132/82", "133/84"])
        XCTAssertEqual(shown.bars.map(\.isOver), [true, true, false], "132/82 im Mittel, aber morgens 136: Der Tag ist nicht im Ziel")
        XCTAssertNil(shown.upperText(1), "keine rote Zahl, die unter dem Ziel liegt")
        XCTAssertFalse(try XCTUnwrap(picture(days, period: .month, target: nil)).bars.contains { $0.isOver })
        XCTAssertEqual(shown.bars.map(\.place), [0, 0, 0])
        XCTAssertFalse(shown.bars.contains { $0.isHollow || $0.isSingle || $0.part != nil })
        XCTAssertEqual(picture(days + [r(13, 13, 130, 80)], period: .month)?.mix, .everyPart)
        XCTAssertEqual(picture(days)?.bars.count, 5, "in der Woche bleiben es zwei je Tag")
        let evenings = try XCTUnwrap(picture(days.filter { $0.daypart == .evening }, period: .month))
        XCTAssertNil(evenings.mix, "nur eine Tageszeit: nichts zu mitteln")
        XCTAssertEqual(evenings.bars.map(\.part), [.evening, .evening])
    }

    /// Eine sehr hohe Messung steht auch im Monat allein da, mit ihren beiden Zahlen, auch wenn sie die einzige ihrer Tageszeit ist.
    @MainActor
    func testTheMonthKeepsAVeryHighReadingAlone() throws {
        let days = [r(12, 7, 130, 80), r(12, 19, 128, 79), r(13, 7, 120, 70), r(13, 19, 184, 100)]
        let shown = try XCTUnwrap(picture(days, period: .month))
        XCTAssertEqual(shown.bars.map { $0.value.text }, ["129/80", "184/100"])
        XCTAssertEqual(shown.bars.map(\.isOver), [false, true])
        XCTAssertEqual(shown.singles, ["184/100"])
        XCTAssertEqual(shown.upperText(1), 184)
        XCTAssertEqual(shown.lowerText(1), 100)
        XCTAssertEqual(picture([r(13, 7, 120, 70), r(13, 19, 120, 112)], period: .month)?.singles, ["120/112"])
    }

    /// Genau auf der Grenze ist nicht im Ziel, auch wenn die Mittel Drittel enthalten.
    @MainActor
    func testTheDayMeanHasNoRoundingRest() throws {
        let morning = [r(14, 7, 135, 80), r(14, 7, 135, 80), r(14, 7, 136, 81)]
        let evening = [r(14, 19, 135, 80), r(14, 19, 135, 80), r(14, 19, 134, 79)]
        let mean = try XCTUnwrap(HistoryBars.dayMean([morning, evening]))
        XCTAssertEqual(mean.exactSystolic, 135)
        XCTAssertTrue(Self.home.check(mean).isUpperOver)
        XCTAssertEqual(mean.count, 6)
        XCTAssertNil(HistoryBars.dayMean([]))
    }

    /// Zwischen den Strichen bleibt auch auf dem kleinen iPhone so viel Luft, wie sie breit sind, und keine Zahl verdeckt eine andere.
    @MainActor
    func testTheMonthIsNotABarcode() throws {
        let days: [ReadingValue] = (1...14).flatMap { [r($0, 7, 141, 90), r($0, 19, 131, 82)] }
        let shown = try XCTUnwrap(picture(days, period: .month))
        let plan = HistoryBarsLayout(shown, plot: 290, height: 140, size: 15, measure: { text, size in CGFloat(text.count) * size * 0.6 })
        XCTAssertGreaterThan(plan.barWidth, 4)
        XCTAssertLessThanOrEqual(plan.barWidth, plan.cell / 2 + 0.001)
        for (index, label) in plan.labels.enumerated() {
            XCTAssertFalse(plan.labels.dropFirst(index + 1).contains { $0.rect.intersects(label.rect) })
        }
    }

    /// Im Monat zählt die Überschrift weiter Messzeiten und sagt es; vorgelesen werden die Tage des Bilds getrennt davon.
    @MainActor
    func testTheMonthSaysWhatItCounts() throws {
        let days = [r(12, 7, 142, 90), r(12, 19, 132, 84), r(13, 7, 131, 82), r(13, 19, 128, 80)]
        let found = HistoryDay.days(days, calendar: calendar)
        XCTAssertEqual(HistoryDay.headline(found, target: Self.home, isDaily: true), T("history.single.times", 3, 4))
        let text = HistoryBarsView.spoken(try XCTUnwrap(picture(days, period: .month)))
        XCTAssertTrue(text.contains(T("history.chart.daily")))
        XCTAssertTrue(text.contains(T("history.chart.days", 1, 2)))
        XCTAssertTrue(text.contains(date(12, 7).dayMonth()))
        XCTAssertFalse(text.contains("137/87"), "nur der Tag: Sein Mittel könnte im Ziel liegen")
        let high = HistoryBarsView.spoken(try XCTUnwrap(picture(days + [r(13, 20, 184, 100)], period: .month)))
        XCTAssertTrue(high.contains("184/100"))
        for code in LanguageChoice.codes {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            let number = bundle.localizedString(forKey: "week.hits", value: nil, table: nil)
            let title = bundle.localizedString(forKey: "history.single.times", value: nil, table: nil)
            XCTAssertTrue(title.hasPrefix(number), "\(code): Die Zahl steht groß am Anfang")
        }
    }

    /// Keine Zahl verdeckt eine andere oder verlässt das Bild, auch wenn morgens und abends jeden Tag nicht im Ziel sind.
    @MainActor
    func testTheNumbersInThePictureNeverOverlap() throws {
        let days: [ReadingValue] = (8...14).flatMap { [r($0, 7, 141, 90), r($0, 19, 138, 87)] }
        let plan = layout(try XCTUnwrap(picture(days)))
        XCTAssertEqual(plan.labels.count, 28)
        for (index, label) in plan.labels.enumerated() {
            XCTAssertGreaterThanOrEqual(label.rect.minY, 0)
            XCTAssertLessThanOrEqual(label.rect.maxY, 244)
            XCTAssertFalse(plan.labels.dropFirst(index + 1).contains { $0.rect.intersects(label.rect) })
        }
    }

    @MainActor
    func testATapFindsItsDay() throws {
        let week = try XCTUnwrap(picture([r(13, 7, 130, 80), r(14, 7, 131, 81)]))
        XCTAssertEqual(week.day(at: 69, plot: 70), 6)
        XCTAssertEqual(week.day(at: 51, plot: 70), 5)
        XCTAssertNil(week.day(at: 5, plot: 70), "an diesem Tag wurde nicht gemessen")
        XCTAssertNil(week.day(at: 75, plot: 70), "neben dem Bild")
        let month = try XCTUnwrap(picture([r(13, 7, 130, 80)], period: .month))
        XCTAssertEqual(month.day(at: 265, plot: 300), 28, "der nächste Tag mit einer Messung")
        XCTAssertNil(month.day(at: 10, plot: 300))
    }

    /// Vorgelesen werden Zeitraum, Ziel und was nicht im Ziel war.
    @MainActor
    func testThePictureIsSpoken() throws {
        let shown = try XCTUnwrap(picture([r(13, 7, 140, 88), r(14, 7, 131, 81)]))
        let text = HistoryBarsView.spoken(shown)
        XCTAssertTrue(text.contains("140/88"))
        XCTAssertFalse(text.contains("131/81"))
        XCTAssertTrue(text.contains(T("goal.limit", 135)))
        XCTAssertLessThan(HistoryBarsView.height(screen: 667, isTight: false), HistoryBarsView.height(screen: 852, isTight: false))
    }

    /// Eine sehr hohe Messung zählt nie als im Ziel, auch wenn das Mittel darunter liegt.
    func testHistoryHeadlineWithVeryHighReading() {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        let days = HistoryDay.days([r(14, 7, 182, 84), r(14, 7, 110, 70), r(14, 7, 110, 70)], calendar: calendar)
        XCTAssertEqual(HistoryDay.headline(days, target: target), T("history.single", 0, 1))
    }

    // MARK: Beispielwerte für Bildschirmfotos

    @MainActor
    func testDemoWeek() throws {
        let now = try XCTUnwrap(AppClock.parse("2026-12-10T09:41:00"))
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        let week = Insights.within(DemoData.samples(now: now, isFixed: true, calendar: calendar).map(\.value), days: 7, now: now, calendar: calendar)
        XCTAssertEqual(week.count, 24)
        XCTAssertEqual(Insights.countInTarget(week, target: target), 17)
        XCTAssertEqual(Insights.average(week)?.text, "132/83")
        XCTAssertEqual(Insights.average(week, .morning)?.text, "134/84")
        XCTAssertEqual(Insights.average(week, .evening)?.text, "130/82")
        let sunday = try XCTUnwrap(AppClock.parse("2026-12-13T19:36:30"))
        let columns = Insights.weekColumns(DemoData.samples(now: sunday, isFixed: true, calendar: calendar).map(\.value), now: sunday, calendar: calendar)
        XCTAssertEqual(Insights.weekCount(columns), 28)
        XCTAssertNil(AppClock.parse("morgen"))
        // Jedes Tagesmittel ist glatt: Wer nachrechnet, kommt auf dieselbe Zahl.
        for day in columns {
            for part in [Daypart.morning, .evening] {
                let mean = try XCTUnwrap(Insights.average(day.readings, part))
                XCTAssertEqual(mean.exactSystolic, mean.exactSystolic.rounded())
                XCTAssertEqual(mean.exactDiastolic, mean.exactDiastolic.rounded())
            }
        }
    }

    func testDailyAverages() {
        let days = Insights.dailyAverages([r(14, 7, 130, 80), r(14, 19, 120, 70), r(12, 7, 140, 90)], days: 3,
                                          now: date(14, 22), calendar: calendar)
        XCTAssertEqual(days.map { $0?.text }, ["140/90", nil, "125/75"])
    }

    /// Die Premium-Seite zeigt eigene Werte erst, wenn beide Zeiträume Messungen haben. Sonst das Beispiel, das so benannt ist.
    @MainActor
    func testOfferUsesOwnValuesOnlyWhenBothPeriodsHaveSome() throws {
        let now = try XCTUnwrap(AppClock.parse("2026-12-10T09:41:00"))
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        let week = DemoData.samples(now: now, isFixed: true, calendar: calendar).map(\.value)
        XCTAssertNil(OfferView.own(week, target: target, now: now, calendar: calendar))
        let long = week + DemoData.older(now: now, calendar: calendar).map(\.value)
        let own = try XCTUnwrap(OfferView.own(long, target: target, now: now, calendar: calendar))
        XCTAssertEqual(own.part, .morning)
        // Dieselben Zahlen wie im Vergleich selbst.
        let sheet = try XCTUnwrap(Insights.comparison(long, days: 90, daypart: .morning, target: target, now: now, calendar: calendar))
        XCTAssertEqual(own.result, sheet)
        XCTAssertEqual(own.result.previous.shown(target).text, "139/87")
        XCTAssertEqual(own.result.current.shown(target).text, "133/83")
        // Werden die Werte höher, steht das genauso da. Nur abends gemessen: dann der Abend.
        let evenings = [r(10, 7, 150, 95), r(10, 19, 140, 90),
                        ReadingValue(date: date(10, 19).addingTimeInterval(-100 * 86_400), systolic: 130, diastolic: 80, pulse: 70)]
        let higher = try XCTUnwrap(OfferView.own(evenings, target: target, now: now, calendar: calendar))
        XCTAssertEqual(higher.part, .evening)
        XCTAssertEqual(higher.result.systolicChange, 10)
        XCTAssertEqual(OfferView.example.current.shown(OfferView.example.target).text, "131/82")
        // Der gewählte Zeitraum zählt: Für 30 Tage davor gibt es in derselben Reihe Werte, für die Woche allein nicht.
        let month = try XCTUnwrap(OfferView.own(long, target: target, period: .month, now: now, calendar: calendar))
        XCTAssertEqual(month.result, Insights.comparison(long, days: 30, daypart: .morning, target: target, now: now, calendar: calendar))
        XCTAssertNotEqual(month.result, own.result)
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
        XCTAssertTrue(text.contains("7"), "Die Probetage stehen da")
        XCTAssertTrue(text.contains("24"), "Bis wann man kündigen kann, steht da")
        XCTAssertGreaterThan(OfferView.terms(trial, promise: .sure, today: date(14, 9)).count, text.count)
        XCTAssertEqual(OfferView.terms(trial, promise: .ifAllowed, today: date(14, 9)), text, "Nur zusagen, was sicher kommt")
        XCTAssertEqual(OfferView.terms(plain, promise: .sure, today: date(14, 9)), OfferView.terms(plain, promise: .none))
        // Große Schrift: Diese Zeile bleibt fest am Knopf.
        for offer in [trial, plain] {
            let line = OfferView.renewal(offer)
            XCTAssertTrue(line.contains(offer.price) && line.contains(offer.period), line)
            XCTAssertTrue(line.hasSuffix(T("paywall.renewsLine", "")), line)
            XCTAssertFalse(line.contains("%"), line)
        }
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
        XCTAssertTrue(rows.contains { $0.0 == T("report.inTarget") && $0.1.contains("50") })
        XCTAssertTrue(rows.contains { $0.0 == T("report.mark", DoctorReport.missedMark) }, "Das Zeichen in der Tabelle ist erklärt")
        let calm = DoctorReport.summary([r(14, 7, 130, 80)], target: target)
        XCTAssertFalse(calm.contains { $0.0 == T("report.mark", DoctorReport.missedMark) }, "Ohne Zeichen keine Erklärung")
        XCTAssertEqual(DoctorReport.pressure(r(14, 7, 130, 80), target: target), "130/80")
        XCTAssertTrue(DoctorReport.pressure(r(14, 7, 130, 85), target: target).hasPrefix(DoctorReport.missedMark))
        XCTAssertEqual(DoctorReport.pressure(r(14, 7, 200, 110), target: nil), "200/110", "Ohne Ziel kein Zeichen")
        let data = DoctorReport.pdf(readings: readings, period: .week, target: target, name: "Helga", now: date(14, 22))
        let text = try XCTUnwrap(PDFDocument(data: data)?.string)
        XCTAssertTrue(text.contains("130/80"))
        XCTAssertTrue(text.contains("Helga"))
    }

    /// Das Diagramm zeigt jede gemessene Tageszeit, auch tagsüber und nachts, und keinen Tag außerhalb des Zeitraums.
    func testReportChartKeepsEveryDaypart() {
        let readings = [r(14, 19, 126, 78), r(14, 7, 130, 80), r(14, 13, 128, 79), r(12, 7, 140, 90), r(12, 8, 136, 86)]
        let days = Insights.chartDays(readings, period: .week, now: date(14, 22), calendar: calendar)
        XCTAssertEqual(days.first, date(8, 0))
        XCTAssertEqual(days.count, 7)
        XCTAssertEqual(ReportChart(readings: readings, first: days.first, count: days.count, target: nil).parts, [.morning, .daytime, .evening])
        let means = Insights.dailyMeans(readings, .morning, first: days.first, count: days.count, calendar: calendar)
        XCTAssertEqual(means.map { $0?.text }, [nil, nil, nil, nil, "138/88", nil, "130/80"])
        // „Alles“ beginnt mit der ersten Messung. Eine Messung nach einer Reise scheinbar morgen fällt nicht weg.
        XCTAssertEqual(Insights.chartDays(readings, period: .all, now: date(14, 22), calendar: calendar).count, 3)
        XCTAssertEqual(Insights.chartDays([r(15, 1, 130, 80)], period: .week, now: date(14, 22), calendar: calendar).count, 8)
        XCTAssertEqual(Insights.chartDays([], period: .all, now: date(14, 22), calendar: calendar).count, 1)
    }

    /// Die Zahlen des Entwurfs: 30 Tage der Beispielwerte, „20 von 28 Tagen im Ziel“ morgens, abends alle.
    @MainActor
    func testReportMonth() throws {
        let now = try XCTUnwrap(AppClock.parse("2026-12-10T09:41:00"))
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        let all = (DemoData.samples(now: now, isFixed: true, calendar: calendar)
                   + DemoData.older(from: DemoData.monthIndex, now: now, calendar: calendar)).map(\.value)
        let month = Insights.within(all, days: 30, now: now, calendar: calendar)
        XCTAssertEqual(month.count, all.count)
        XCTAssertEqual(Insights.average(month, .morning)?.shown(target).text, "133/84")
        XCTAssertEqual(Insights.average(month, .evening)?.shown(target).text, "130/82")
        let morning = Insights.daysInTarget(month, .morning, target: target, calendar: calendar)
        XCTAssertEqual(morning.hits, 20)
        XCTAssertEqual(morning.days, 28)
        let evening = Insights.daysInTarget(month, .evening, target: target, calendar: calendar)
        XCTAssertEqual(evening.hits, 26)
        XCTAssertEqual(evening.days, 26)
        XCTAssertEqual(Insights.daysText((hits: 1, days: 1)), T("report.days.one", 1, 1))
        XCTAssertEqual(Insights.daysText(morning), T("report.days.other", 20, 28))
    }

    /// Bericht und Bezahlseite sagen: Das PDF ist gratis. Das gilt für jeden Zeitraum. Es enthält darum immer jede Messung, nur das Diagramm in der
    /// App gehört ab 90 Tagen zu Premium.
    func testReportPDFIsCompleteForEveryPeriod() throws {
        let now = date(14, 22)
        let old = ReadingValue(date: try XCTUnwrap(calendar.date(byAdding: .day, value: -60, to: now)), systolic: 171, diastolic: 99, pulse: 70)
        let older = ReadingValue(date: try XCTUnwrap(calendar.date(byAdding: .day, value: -200, to: now)), systolic: 173, diastolic: 97, pulse: 70)
        let readings = [r(14, 7, 130, 80), old, older]
        func text(_ period: Period) throws -> String {
            let data = DoctorReport.pdf(readings: readings, period: period, target: nil, name: "", now: now)
            return try XCTUnwrap(PDFDocument(data: data)?.string)
        }
        XCTAssertFalse(try text(.month).contains("171/99"))
        XCTAssertTrue(Period.quarter.needsPremiumForChart)
        XCTAssertTrue(try text(.quarter).contains("171/99"))
        XCTAssertFalse(try text(.quarter).contains("173/97"))
        XCTAssertTrue(try text(.all).contains("173/97"))
    }

    /// Name und Geburtsdatum: nur, was selbst eingetragen wurde, nur auf dem iPhone gespeichert, sonst eine leere Linie.
    @MainActor
    func testReportPerson() throws {
        let defaults = try freshDefaults()
        let people = People(defaults: defaults)
        XCTAssertNil(people.active.birthDate, "Nichts vorausgefüllt")
        let day = try XCTUnwrap(AppClock.parse("1958-03-04T12:00:00"))
        people.setBorn(day, for: people.activeID)
        let again = People(defaults: defaults)
        XCTAssertEqual(again.active.born, "1958-03-04")
        XCTAssertEqual(again.active.birthDate, day)

        func text(_ name: String, _ born: Date?) throws -> String {
            let data = DoctorReport.pdf(readings: [r(14, 7, 130, 80)], period: .week, target: nil, name: name, born: born, now: date(14, 22))
            return try XCTUnwrap(PDFDocument(data: data)?.string)
        }
        let filled = try text("Helga", day)
        XCTAssertTrue(filled.contains("Helga"))
        XCTAssertTrue(filled.contains("1958") || filled.contains("58"))
        let blank = try text("", nil)
        XCTAssertTrue(blank.contains(T("report.name")))
        XCTAssertTrue(blank.contains(T("report.born")))
        XCTAssertFalse(blank.contains("58"))

        again.setBorn(nil, for: again.activeID)
        XCTAssertNil(People(defaults: defaults).active.born, "Wieder gelöscht heißt gelöscht")
        // Gespeichertes aus älteren Fassungen kennt das Feld noch nicht.
        let old = try JSONDecoder().decode(Person.self, from: Data(#"{"id":"","name":"Helga"}"#.utf8))
        XCTAssertNil(old.born)
        XCTAssertEqual(old.name, "Helga")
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

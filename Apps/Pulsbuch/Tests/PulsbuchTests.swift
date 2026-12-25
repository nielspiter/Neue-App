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
        XCTAssertEqual(avg, Average(systolic: 132, diastolic: 83, pulse: 71, count: 2))
        XCTAssertNil(Insights.average([]))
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

    func testTargetFromAnswer() {
        XCTAssertEqual(AppRecipe.target(for: "135_85"), TargetRange(systolicBelow: 135, diastolicBelow: 85))
        XCTAssertNil(AppRecipe.target(for: "unknown"))
        XCTAssertNil(AppRecipe.target(for: nil))
    }

    // MARK: Heute

    @MainActor
    func testTodayStatus() {
        let morning = TodayView.status(.morning, today: [r(14, 7, 130, 80)], plan: .off)
        XCTAssertTrue(morning.contains(date(14, 7).shown(date: .omitted, time: .shortened)))
        XCTAssertEqual(TodayView.status(.evening, today: [r(14, 7, 130, 80)], plan: .off), T("today.open"))
        // Eine alte Messung nennt den Tag, eine von heute nur die Uhrzeit.
        let time = date(13, 7).shown(date: .omitted, time: .shortened)
        XCTAssertEqual(TodayView.when(date(13, 7), now: date(13, 9), calendar: calendar), time)
        XCTAssertNotEqual(TodayView.when(date(13, 7), now: date(14, 9), calendar: calendar), time)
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

    /// Der Ausschnitt zeigt Werte und Ziel immer ganz.
    func testFocusHoldsReadingAndTarget() {
        let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        for reading in [(systolic: 132, diastolic: 84), (systolic: 290, diastolic: 40), (systolic: 100, diastolic: 96)] {
            let range = Insights.focus(reading, target: target)
            for value in [reading.systolic, reading.diastolic, 135, 85] { XCTAssertTrue(range.contains(Double(value))) }
            XCTAssertGreaterThanOrEqual(range.upperBound - range.lowerBound, 64)
        }
        XCTAssertFalse(Insights.focus((systolic: 100, diastolic: 60), target: nil).contains(135))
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
        XCTAssertTrue(text.contains(date(21, 9).shown(date: .long, time: .omitted)))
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

import XCTest
import PhotoCore
@testable import Haltungscheck

/// Nachprüfung 28.12.2026 (N1 bis N5, K1 bis K9): je Punkt eine Prüfung, die ohne die Änderung scheitert.
@MainActor
final class NachpruefungTests: XCTestCase {
    override func tearDown() {
        AppLanguage.chosen = ""
        WorkoutSession().discard()
        super.tearDown()
    }

    private func calendar(_ zone: String, firstWeekday: Int) throws -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: zone))
        calendar.firstWeekday = firstWeekday
        calendar.minimumDaysInFirstWeek = firstWeekday == 2 ? 4 : 1
        return calendar
    }

    private func set(_ kg: Double?, _ reps: Int?, done: Bool = true, kind: SetKind = .normal, rpe: Double? = nil) -> LoggedSet {
        LoggedSet(kind: kind, kg: kg, reps: reps, done: done, rpe: rpe)
    }

    private func workout(_ start: Date, _ sets: [LoggedSet], feeling: Int = 3) -> Workout {
        Workout(start: start, end: start.addingTimeInterval(3_000), title: "A", feeling: feeling,
                entries: [LoggedExercise(liftID: "squat", sets: sets, targetReps: 8)])
    }

    private func daysAgo(_ days: Double) -> Date { Date.now.addingTimeInterval(-days * 86_400) }

    // MARK: N1, K9, K2: eine Rechnung für alle Seiten

    /// Beispiel des Prüfers: Sonntag, 25.10. mit 1440 kg, heute Montag, 28.12. mit 520 kg.
    func testAllTimeStartsWithTheFirstWorkout() throws {
        let calendar = try calendar("Europe/Vienna", firstWeekday: 2)
        let first = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 10, day: 25, hour: 18)))
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 28, hour: 12)))
        let all = [workout(first, [set(60, 8), set(60, 8), set(60, 8)]), workout(now.addingTimeInterval(-3_600), [set(65, 8)])]
        let weeks = StatsPeriod.all.weeks(first: first, now: now, calendar: calendar)
        XCTAssertEqual(weeks, 11)
        let sum = LogMath.weeklyMetric(all, metric: .volume, weeks: weeks, now: now, calendar: calendar, unit: .kg).reduce(0.0) { $0 + $1.value }
        XCTAssertEqual(sum, 1_960)
        XCTAssertEqual(sum, WeightUnit.kg.moved(all))
    }

    /// Zufällige Tagebücher über Wochen-, Jahres- und Zeitumstellungen: „Alles“ = Summe auf „Ich“, die Woche ist überall dieselbe.
    func testStatsMeAndHistoryAgreeEverywhere() throws {
        var dice = Dice(state: 20_261_228)
        for zone in ["Europe/Vienna", "America/New_York", "Pacific/Auckland", "Asia/Kolkata", "America/Santiago", "Pacific/Kiritimati", "Africa/Cairo", "Asia/Tehran"] {
            for firstWeekday in [1, 2, 7] {
                let calendar = try calendar(zone, firstWeekday: firstWeekday)
                for round in 0..<14 {
                    // Jede zweite Runde liegt „heute“ in den Tagen um Neujahr, sonst irgendwo in drei Jahren.
                    let newYear = try XCTUnwrap(calendar.date(from: DateComponents(year: 2025 + round % 3, month: 1, day: 1)))
                    let now = round.isMultiple(of: 2) ? newYear.addingTimeInterval(Double.random(in: -6...6, using: &dice) * 86_400)
                        : newYear.addingTimeInterval(Double.random(in: 0...1_000, using: &dice) * 86_400)
                    // Bis über sieben Jahre zurück; auch genau zum Beginn einer Woche.
                    let reach = [20.0, 90, 400, 2_700][round % 4]
                    var starts = (0..<Int.random(in: 1...25, using: &dice)).map { _ in now.addingTimeInterval(-Double.random(in: 0...reach, using: &dice) * 86_400) }
                    if let week = calendar.dateInterval(of: .weekOfYear, for: starts[0])?.start { starts.append(week) }
                    let all = starts.map { workout($0, [set(Double(Int.random(in: 8...40, using: &dice)) * 2.5, 8)]) }
                    let text = "\(zone) \(firstWeekday) \(now)"

                    let weeks = StatsPeriod.all.weeks(first: starts.min(), now: now, calendar: calendar)
                    let volume = LogMath.weeklyMetric(all, metric: .volume, weeks: weeks, now: now, calendar: calendar, unit: .kg)
                    XCTAssertEqual(volume.reduce(0.0) { $0 + $1.value }, WeightUnit.kg.moved(all), accuracy: 0.001, text)
                    let counts = LogMath.weeklyMetric(all, metric: .workouts, weeks: weeks, now: now, calendar: calendar).map(\.value)
                    XCTAssertEqual(counts.reduce(0, +), Double(all.count), text)
                    XCTAssertEqual(LogMath.muscleSets(all, custom: [], weeks: weeks, now: now, calendar: calendar).reduce(0) { $0 + $1.sets }, all.count, text)

                    // Diese Woche: Statistik = Wochenziel auf „Ich“ = Haken im Verlauf.
                    XCTAssertEqual(counts.last, Double(WeeklyGoal.doneThisWeek(all, now: now, calendar: calendar)), text)
                    let days = LogMath.weekDays(all, now: now, calendar: calendar).filter(\.trained).count
                    XCTAssertEqual(days, Set(LogMath.thisWeek(all, now: now, calendar: calendar).map { calendar.startOfDay(for: $0.start) }).count, text)
                    // Serie im Verlauf = Wochen in Folge mit einem Balken in der Statistik.
                    let bars = (counts.last ?? 0) > 0 ? counts : Array(counts.dropLast())
                    XCTAssertEqual(LogMath.weekStreak(all, now: now, calendar: calendar), bars.reversed().prefix { $0 > 0 }.count, text)
                    // Vier Wochen: Muskeln zählen dieselben Trainings wie die Summen daneben.
                    XCTAssertEqual(LogMath.muscleSets(all, custom: [], weeks: 4, now: now, calendar: calendar).reduce(0) { $0 + $1.sets },
                                   Int(counts.suffix(4).reduce(0, +)), text)
                }
            }
        }
    }

    /// Der erste Augenblick der neuen Woche gehört nur zu ihr.
    func testWeekEndsBeforeTheNextOne() throws {
        let calendar = try calendar("Europe/Vienna", firstWeekday: 2)
        let monday = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 28)))
        let all = [workout(monday, [set(60, 8)])]
        XCTAssertEqual(WeeklyGoal.doneThisWeek(all, now: monday.addingTimeInterval(-60), calendar: calendar), 0)
        XCTAssertEqual(WeeklyGoal.doneThisWeek(all, now: monday, calendar: calendar), 1)
    }

    /// K2: Nach Mitternacht und beim Zurückkommen wechselt der Tag, am selben Tag bleibt er stehen.
    func testNewDayIsNoticed() throws {
        let calendar = Calendar.current
        let day = calendar.startOfDay(for: .now)
        var clock = day.addingTimeInterval(23 * 3_600)
        let center = NotificationCenter()
        let watch = DayWatch(center: center) { clock }
        let evening = watch.today
        clock = day.addingTimeInterval(23 * 3_600 + 600)
        watch.refresh()
        XCTAssertEqual(watch.today, evening)
        clock = try XCTUnwrap(calendar.date(byAdding: .day, value: 1, to: day)).addingTimeInterval(1)
        center.post(name: .NSCalendarDayChanged, object: nil)
        XCTAssertEqual(watch.today, clock)
        clock = try XCTUnwrap(calendar.date(byAdding: .day, value: 7, to: clock))
        watch.refresh()
        XCTAssertEqual(watch.today, clock)
        // Damit steht am Montag die neue Woche da.
        let all = [workout(day, [set(60, 8)])]
        XCTAssertEqual(WeeklyGoal.doneThisWeek(all, now: day), 1)
        XCTAssertEqual(WeeklyGoal.doneThisWeek(all, now: watch.today), 0)
    }

    // MARK: N2: Gewicht gilt weiter

    /// Hakt alle offenen Sätze so ab wie „Satz eintragen“.
    private func checkAll(_ session: WorkoutSession, previous: [LoggedSet] = []) {
        for entry in session.current?.entries ?? [] {
            for index in entry.sets.indices {
                guard let now = session.current?.entries.first(where: { $0.id == entry.id }), !now.sets[index].done else { continue }
                let before = LogMath.previousSet(at: index, in: now.sets, previous: previous, fallbackToLast: true)
                let ready = FocusSetValues.filled(now.sets[index], previous: before, lift: LiftLibrary.lift(now.liftID), target: now.targetReps)
                session.toggleDone(ready, in: now.id, rest: false)
            }
        }
    }

    private func started(_ liftID: String = "squat", last: [LoggedSet] = [], sets: Int = 3) -> WorkoutSession {
        let session = WorkoutSession()
        session.discard()
        session.start(title: "R", routineID: nil, items: [RoutineItem(liftID: liftID, sets: sets, reps: 8)]) { _ in last }
        return session
    }

    private func sets(_ session: WorkoutSession) -> [LoggedSet] { session.current?.entries.last?.sets ?? [] }

    private func enter(_ kg: Double?, at index: Int, _ session: WorkoutSession) {
        guard let entry = session.current?.entries.last else { return XCTFail("kein Eintrag") }
        var changed = entry.sets[index]
        changed.kg = kg
        session.update(changed, in: entry.id)
    }

    func testWeightOfTheFirstSetHoldsForAll() {
        let session = started()
        // Getippt: erst „6“, dann „60“.
        enter(6, at: 0, session)
        enter(60, at: 0, session)
        checkAll(session)
        XCTAssertEqual(sets(session).map(\.kg), [60, 60, 60])
        XCTAssertEqual(session.makeWorkout(title: "", note: "", feeling: 0)?.volume, 1_440)
        session.discard()

        let later = started(last: [set(60, 8), set(60, 8), set(60, 8)])
        enter(70, at: 0, later)
        XCTAssertEqual(sets(later).map(\.kg), [70, 70, 70])
        enter(65, at: 1, later)
        XCTAssertEqual(sets(later).map(\.kg), [70, 65, 65], "bis es geändert wird")
        later.discard()
    }

    func testWeightLeavesOtherSetsAlone() {
        // Mit Absicht schwerere Sätze bleiben, auch wenn der erste beim Hochzählen an ihnen vorbeikommt.
        let session = started(last: [set(60, 8), set(70, 8), set(80, 8)])
        for kg in stride(from: 62.5, through: 75, by: 2.5) { enter(kg, at: 0, session) }
        XCTAssertEqual(sets(session).map(\.kg), [75, 70, 80])
        session.discard()

        // Erledigte, Aufwärm- und Dropsätze werden nie still geändert.
        let mixed = started(sets: 4)
        guard let entry = mixed.current?.entries.first else { return XCTFail("kein Eintrag") }
        mixed.toggleDone(LoggedSet(id: entry.sets[1].id, reps: 8), in: entry.id, rest: false)
        mixed.update(LoggedSet(id: entry.sets[2].id, kind: .drop), in: entry.id)
        enter(60, at: 0, mixed)
        XCTAssertEqual(sets(mixed).map(\.kg), [60, nil, nil, 60])
        mixed.discard()
    }

    func testMissingWeightIsAskedOnce() {
        let session = started()
        guard let entry = session.current?.entries.first else { return XCTFail("kein Eintrag") }
        let squat = LiftLibrary.lift("squat")
        XCTAssertFalse(session.asksForWeight(set(60, 8, done: false), in: entry.id, lift: squat))
        XCTAssertFalse(session.asksForWeight(set(nil, 30, done: false), in: entry.id, lift: LiftLibrary.lift("plank")))
        XCTAssertFalse(session.asksForWeight(set(nil, 8, done: false), in: entry.id, lift: LiftLibrary.lift("push_up")))
        XCTAssertTrue(session.asksForWeight(set(nil, 8, done: false), in: entry.id, lift: squat))
        XCTAssertFalse(session.asksForWeight(set(nil, 8, done: false), in: entry.id, lift: squat), "nur einmal")
        session.discard()
    }

    /// K10: „Ohne Gewicht“ vom letzten Mal gilt weiter, aber nur, wo das Gerät auch fehlen kann.
    func testWithoutWeightIsRemembered() {
        let session = started("lunge")
        defer { session.discard() }
        guard let entry = session.current?.entries.first else { return XCTFail("kein Eintrag") }
        let open = set(nil, 10, done: false)
        XCTAssertFalse(session.asksForWeight(open, in: entry.id, lift: LiftLibrary.lift("lunge"), previous: [set(nil, 10), set(nil, 10)]))
        XCTAssertTrue(session.asksForWeight(open, in: UUID(), lift: LiftLibrary.lift("lunge")), "beim ersten Mal")
        XCTAssertTrue(session.asksForWeight(open, in: UUID(), lift: LiftLibrary.lift("lunge"), previous: [set(10, 10), set(nil, 10)]))
        XCTAssertTrue(session.asksForWeight(open, in: UUID(), lift: LiftLibrary.lift("squat"), previous: [set(nil, 8)]), "Langhantel hat immer ein Gewicht")
        // K16: Bei Bizepscurl und Bankdrücken war „ohne Gewicht“ eher ein Versehen.
        for id in ["db_curl", "db_bench_press", "goblet_squat", "kettlebell_swing"] {
            XCTAssertTrue(session.asksForWeight(open, in: UUID(), lift: LiftLibrary.lift(id), previous: [set(nil, 10)]), id)
        }
        for id in ["walking_lunge", "reverse_lunge", "bulgarian_split_squat", "step_up"] {
            XCTAssertFalse(session.asksForWeight(open, in: UUID(), lift: LiftLibrary.lift(id), previous: [set(nil, 10)]), id)
        }
    }

    /// K11: Angegebene Schmerzen bremsen, bis die Person neu antwortet; gefragt wird nach zwei Wochen wieder.
    func testPainIsAskedAgain() throws {
        let calendar = Calendar.current
        let start = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 10, day: 20, hour: 18)))
        func day(_ days: Int) throws -> Date { try XCTUnwrap(calendar.date(byAdding: .day, value: days, to: start)) }
        var plan = TechniquePlan.make(from: OnboardingAnswers(values: ["pain": "sometimes"]), now: start)
        XCTAssertFalse(plan.asksAboutPain(now: try day(13)))
        XCTAssertTrue(plan.asksAboutPain(now: try day(14)))
        XCTAssertTrue(plan.painCaution, "ohne neue Antwort bleibt die Bremse")
        plan.answerPain(true, now: try day(14))
        XCTAssertFalse(plan.asksAboutPain(now: try day(20)))
        XCTAssertTrue(plan.asksAboutPain(now: try day(28)))
        plan.answerPain(false, now: try day(28))
        XCTAssertFalse(plan.painCaution)
        XCTAssertFalse(plan.asksAboutPain(now: try day(400)))
        XCTAssertFalse(TechniquePlan.make(from: OnboardingAnswers(values: ["pain": "no"]), now: start).asksAboutPain(now: try day(400)))

        // Pläne aus älteren Fassungen kennen das Datum nicht.
        plan.painCaution = true
        plan.painAsked = nil
        let old = try JSONDecoder().decode(TechniquePlan.self, from: JSONEncoder().encode(plan))
        XCTAssertTrue(old.asksAboutPain(now: try day(14)))
    }

    // MARK: N4: Steigern nur als Vorschlag

    /// Startet wie auf der Startseite und liefert, was beide Seiten zeigen.
    private func today(_ last: Workout, pain: Bool = false) throws -> (bar: [Double?], offer: Double?, brake: LogMath.Brake?, page: PlannedLift) {
        let session = WorkoutSession()
        session.discard()
        defer { session.discard() }
        let item = RoutineItem(liftID: "squat", sets: 3, reps: 8)
        NextUp.start(title: "R", routineID: nil, items: [item], session: session, workouts: [last], custom: [])
        let advice = TodayAdvice(lift: LiftLibrary.lift("squat"), target: 8, workouts: [last], pain: pain, now: .now, unit: .kg)
        let page = try XCTUnwrap(PlannedLift.list([item], workouts: [last], custom: [], pain: pain, unit: .kg).first)
        XCTAssertEqual(page.todayKg, sets(session).first?.kg, "Startseite und Training zeigen dasselbe Gewicht")
        XCTAssertEqual(page.offer, advice.offer.map { T("next.offer", $0.amount) }, "und denselben Vorschlag")
        XCTAssertEqual(page.note, advice.brake.map(AdviceText.brake))
        return (sets(session).map(\.kg), advice.offer?.kg, advice.brake, page)
    }

    func testMoreWeightIsOnlyOffered() throws {
        let full = [set(100, 8), set(100, 8), set(100, 8)]
        let soon = try today(workout(daysAgo(3), full))
        XCTAssertEqual(soon.bar, [100, 100, 100], "nie ungefragt mehr auf der Stange")
        XCTAssertEqual(soon.offer, 105)
        XCTAssertNil(soon.brake)
        XCTAssertEqual(soon.page.number, "100")
        XCTAssertNotNil(soon.page.offer)

        let long = try today(workout(daysAgo(120), full))
        XCTAssertEqual(long.bar, [100, 100, 100])
        XCTAssertNil(long.offer)
        XCTAssertEqual(long.brake, .pause)
        XCTAssertEqual(long.page.note, T("advice.brake.pause"))
        XCTAssertEqual(try today(workout(daysAgo(21), full)).offer, 105)
        XCTAssertNil(try today(workout(daysAgo(22), full)).offer)

        for rpe in [9.0, 9.5, 10] {
            let hard = try today(workout(daysAgo(3), [set(100, 8, rpe: 8), set(100, 8, rpe: rpe), set(100, 8)]))
            XCTAssertNil(hard.offer, "RPE \(rpe)")
            XCTAssertEqual(hard.brake, .effort)
        }
        XCTAssertEqual(try today(workout(daysAgo(3), [set(100, 8, rpe: 8.5), set(100, 8, rpe: 8)])).offer, 105)
        XCTAssertNil(try today(workout(daysAgo(3), full, feeling: 1)).offer, "„sehr schwer“")
        let pain = try today(workout(daysAgo(3), full), pain: true)
        XCTAssertNil(pain.offer)
        XCTAssertEqual(pain.brake, .pain)
        // Nicht alles geschafft: Der bisherige Grund steht da, kein zweiter.
        let short = TodayAdvice(lift: LiftLibrary.lift("squat"), target: 8, workouts: [workout(daysAgo(3), [set(100, 8), set(100, 6)])],
                                pain: true, now: .now, unit: .kg)
        XCTAssertEqual(short.advice, .hold(setNumber: 2, got: 6, target: 8))
        XCTAssertNil(short.brake)
    }

    func testAcceptedOfferGoesOnTheBar() {
        let session = started(last: [set(100, 8), set(100, 8), set(100, 8)])
        guard let entry = session.current?.entries.first else { return XCTFail("kein Eintrag") }
        session.applyAdvice(kg: 105, reps: nil, to: entry.id)
        XCTAssertEqual(sets(session).map(\.kg), [105, 105, 105])
        session.applyAdvice(kg: 100, reps: nil, to: entry.id)
        XCTAssertEqual(sets(session).map(\.kg), [100, 100, 100])
        session.discard()
    }

    // MARK: K3, K4

    /// Was die App eingesetzt hat, ist nichts Eingetragenes und wird beim Beenden nicht mitgezählt.
    func testOnlyOwnEntriesCountAsFilled() {
        let last = [set(nil, 12), set(nil, 12), set(nil, 12)]
        let session = started("push_up", last: last)
        guard let entry = session.current?.entries.first else { return XCTFail("kein Eintrag") }
        XCTAssertEqual(session.current?.openFilledCount, 0)
        session.applyAdvice(kg: nil, reps: 13, to: entry.id)
        XCTAssertEqual(sets(session).map(\.reps), [13, 13, 13])
        XCTAssertEqual(session.current?.openFilledCount, 0)
        XCTAssertEqual(session.current?.hasNothingToSave, true)

        var own = sets(session)[1]
        own.reps = 11
        session.update(own, in: entry.id)
        XCTAssertEqual(session.current?.openFilledCount, 1)
        session.toggleDone(sets(session)[0], in: entry.id, rest: false)
        session.removeSet(sets(session)[2].id, from: entry.id)
        session.removeSet(sets(session)[1].id, from: entry.id)
        session.addSet(to: entry.id)
        XCTAssertEqual(session.current?.openFilledCount, 0, "aus dem erledigten Satz übernommen")
        session.completeFilledSets()
        let saved = session.makeWorkout(title: "", note: "", feeling: 0)?.entries.first?.sets ?? []
        XCTAssertEqual(saved.map(\.reps), [13])
        XCTAssertTrue(saved.allSatisfy { $0.isSuggested == nil })
        session.discard()
    }

    /// Entwürfe und Sicherungen ohne das neue Feld bleiben lesbar.
    func testOlderSetsStayReadable() throws {
        let old = Data(#"{"id":"6F9619FF-8B86-D011-B42D-00CF4FC964FF","kind":"normal","kg":60,"reps":8,"done":true}"#.utf8)
        XCTAssertNil(try JSONDecoder().decode(LoggedSet.self, from: old).isSuggested)
    }

    func testSwapKeepsTheGoalOnlyForTheSameCount() {
        func goal(_ from: String, _ to: String) -> Int? {
            let session = started(from)
            defer { session.discard() }
            guard let entry = session.current?.entries.first else { return nil }
            session.replace(entry: entry.id, with: to)
            return session.current?.entries.first?.targetReps
        }
        XCTAssertNil(goal("squat", "plank"), "8 Wiederholungen sind keine 8 Sekunden")
        XCTAssertNil(goal("plank", "running"))
        XCTAssertNil(goal("plank", "squat"))
        XCTAssertEqual(goal("squat", "db_bench_press"), 8)
        XCTAssertEqual(goal("bench_press", "push_up"), 8)
    }

    // MARK: K1, K8, N5

    func testBigNumbersSurviveTheInputField() {
        for code in ["de", "en", "es", "fr", "it", "nl", "pl", "pt"] {
            AppLanguage.chosen = code
            for value in [1_050.0, 1_000, 9_999.75, 999.5, 62.5, 0] {
                XCTAssertEqual(NumberCell.parse(NumberCell.format(value, decimals: true)), value, "\(code) \(value)")
            }
            let kg = WeightUnit.lb.kilograms(from: 1_050)
            XCTAssertEqual(NumberCell.parse(NumberCell.format(WeightUnit.lb.value(kg), decimals: true)) ?? 0, 1_050, accuracy: 0.001, code)
        }
    }

    /// K15: „1.050“ von Hand getippt ist tausendfünfzig, ein Komma bleibt ein Komma.
    func testTypedThousandsAreUnderstood() {
        for (code, thousands, decimal) in [("de", "1.050", "1,05"), ("en", "1,050", "1.05"), ("nl", "1.050", "1,05"), ("pt", "1.050", "1,05")] {
            AppLanguage.chosen = code
            XCTAssertEqual(NumberCell.parse(thousands), 1_050, code)
            XCTAssertEqual(NumberCell.parse(decimal), 1.05, code)
            XCTAssertEqual(NumberCell.parse("62.5"), 62.5, code)
            XCTAssertEqual(NumberCell.parse("62,5"), 62.5, code)
            XCTAssertEqual(NumberCell.parse("0.125"), 0.125, code)
        }
    }

    /// K13: Vor der Aufnahme steht, was nötig ist.
    func testFilmingHintNamesTheRules() throws {
        for code in ["de", "en", "es", "fr", "it", "nl", "pl", "pt"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))
            let text = try XCTUnwrap(Bundle(path: path)).localizedString(forKey: "setup.3.video", value: "", table: nil)
            XCTAssertTrue(text.contains("20"), code)
        }
    }

    func testPlateRackHas25() {
        XCTAssertEqual(WeightUnit.kg.plates, [25, 20, 15, 10, 5, 2.5, 1.25])
        XCTAssertEqual(LogMath.platesPerSide(target: 100, bar: 20).plates, [25, 15])
        XCTAssertEqual(LoadBarMath.plates(load: 70, previous: nil, bar: 20), [LoadPlate(25)])
    }

    func testPrivacyFileNamesBothReasons() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let plist = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let types = try XCTUnwrap(plist["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let reasons = Dictionary(uniqueKeysWithValues: types.compactMap { item -> (String, [String])? in
            guard let type = item["NSPrivacyAccessedAPIType"] as? String else { return nil }
            return (type, item["NSPrivacyAccessedAPITypeReasons"] as? [String] ?? [])
        })
        XCTAssertEqual(reasons["NSPrivacyAccessedAPICategoryUserDefaults"], ["CA92.1", "1C8F.1"])
        XCTAssertEqual(reasons["NSPrivacyAccessedAPICategoryFileTimestamp"], ["C617.1"])
    }

    // MARK: K7

    /// Der Vergleich ist in Schritte zerlegt, damit er sich schnell übersetzen lässt; die Reihenfolge bleibt: Gewicht, dann Wiederholungen.
    func testBestSetIsTheHeaviestThenTheLongest() {
        let sets = [set(80, 8), set(100, 3), set(100, 5), set(nil, 20)]
        XCTAssertEqual(LogMath.bestSet(sets)?.id, sets[2].id)
        XCTAssertEqual(LogMath.bestSet([sets[2], sets[1]])?.id, sets[2].id)
        XCTAssertNil(LogMath.bestSet([]))
    }

    func testVideoEstimatesAreNotCalledFaults() throws {
        let words = ["de": "Fehler", "en": "fault", "es": "fallo", "fr": "erreur", "it": "errori", "nl": "fouten", "pl": "błęd", "pt": "erros"]
        for (code, word) in words {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))
            let text = try XCTUnwrap(Bundle(path: path)).localizedString(forKey: "faults.intro", value: "#fehlt#", table: nil)
            XCTAssertNotEqual(text, "#fehlt#")
            XCTAssertFalse(text.localizedCaseInsensitiveContains(word), code)
        }
    }
}

/// N3 und K6: Nur die eigentliche Übung zählt. Körperpunkte sind gerechnet, kein echtes Video.
@MainActor
final class VideoPartTests: XCTestCase {
    private func timed(_ angles: [[Joint: Double]]) -> [FrameSample] {
        angles.enumerated().map { FrameSample(time: Double($0.offset) * 0.15, pose: BodyPose(), angles: $0.element) }
    }

    private func pose(_ p: [(Double, Double)]) -> [Joint: Double] {
        let points = p.map { PosePoint(x: $0.0, y: $0.1) }
        return AngleMath.measure(BodyPose(shoulder: points[0], elbow: points[1], wrist: points[2], hip: points[3], knee: points[4], ankle: points[5]),
                                 aspect: 0.75)
    }

    private var plank: [Joint: Double] { pose([(0.25, 0.70), (0.25, 0.82), (0.33, 0.82), (0.50, 0.715), (0.65, 0.725), (0.80, 0.74)]) }
    private var kneeling: [Joint: Double] { pose([(0.35, 0.55), (0.34, 0.69), (0.33, 0.82), (0.60, 0.56), (0.60, 0.82), (0.80, 0.83)]) }
    private var standing: [Joint: Double] { pose([(0.5, 0.3), (0.5, 0.42), (0.5, 0.52), (0.5, 0.55), (0.5, 0.72), (0.5, 0.9)]) }

    private func knee(_ degrees: Double) -> [Joint: Double] { [.knee: degrees, .hip: degrees * 0.95, .trunkLean: (180 - degrees) * 0.4] }

    /// 0 am Anfang und Ende einer Bewegung aus `count` Bildern, 1 in der Mitte.
    private func depth(_ step: Int, of count: Int) -> Double {
        let angle: Double = Double(step) / Double(count) * 2 * Double.pi
        return (1 - cos(angle)) / 2
    }

    private func squats(_ lowest: [Double]) -> [[Joint: Double]] {
        var frames: [[Joint: Double]] = []
        for low in lowest {
            for step in 0..<20 { frames.append(knee(175 - (175 - low) * depth(step, of: 20))) }
        }
        frames.append(knee(175))
        return frames
    }

    private func pushups(_ count: Int, line: (Int) -> Double = { _ in 175 }) -> [[Joint: Double]] {
        (0...(count * 20)).map { step -> [Joint: Double] in
            let elbow: Double = 170 - 80 * depth(step, of: 20)
            return [.elbow: elbow, .bodyLine: line(step), .trunkLean: 80, .knee: 172]
        }
    }

    func testGettingUpDoesNotCountForThePlank() throws {
        let hold = Array(repeating: plank, count: 70)
        let calm = try XCTUnwrap(MotionRules.part(timed(hold), exercise: .plank))
        XCTAssertTrue(calm.findings.isEmpty)
        let around = Array(repeating: standing, count: 6) + Array(repeating: kneeling, count: 5) + hold + Array(repeating: kneeling, count: 5)
            + Array(repeating: standing, count: 5)
        let whole = try XCTUnwrap(MotionRules.part(timed(around), exercise: .plank))
        XCTAssertEqual(whole.findings, calm.findings)
        XCTAssertEqual(whole.angles, calm.angles)
        XCTAssertNil(MotionRules.part(timed(Array(repeating: kneeling, count: 70)), exercise: .plank), "nicht sicher zu beurteilen")
        XCTAssertNil(MotionRules.part(timed(Array(repeating: standing, count: 30) + Array(repeating: plank, count: 6)), exercise: .plank))
    }

    func testCrouchToTheIPhoneDoesNotCountForTheSquat() throws {
        let shallow = squats([115, 115, 115])
        let alone = try XCTUnwrap(MotionRules.part(timed(shallow), exercise: .squat))
        XCTAssertEqual(alone.reps, 3)
        XCTAssertEqual(alone.angles[.knee] ?? 0, 115, accuracy: 1)
        XCTAssertTrue(alone.findings.contains { $0.code == "angle_knee_high" })
        for tail in [[170, 150, 110, 70, 70, 110, 170], [170, 150, 110, 70, 70, 70], [165, 172]] as [[Double]] {
            let whole = try XCTUnwrap(MotionRules.part(timed(tail.reversed().map(knee) + shallow + tail.map(knee)), exercise: .squat))
            XCTAssertEqual(whole.reps, 3, "\(tail)")
            XCTAssertEqual(whole.angles, alone.angles, "\(tail)")
            XCTAssertEqual(whole.findings, alone.findings, "\(tail)")
        }
        // Hocke fast wie eine Wiederholung: Die mittlere zählt, nicht die tiefste.
        let near = try XCTUnwrap(MotionRules.part(timed(squats([112, 110, 92])), exercise: .squat))
        XCTAssertGreaterThan(near.angles[.knee] ?? 0, 100)
    }

    func testTooFewClearRepsAreNotJudged() {
        XCTAssertNil(MotionRules.part(timed(squats([90])), exercise: .squat), "eine einzige")
        XCTAssertNil(MotionRules.part(timed(squats([115, 70])), exercise: .squat), "welche ist die Übung?")
        XCTAssertNil(MotionRules.part(timed(squats([115, 115, 70, 70])), exercise: .squat), "zwei gleich große Gruppen")
        XCTAssertNil(MotionRules.part(timed(Array(repeating: knee(170), count: 60)), exercise: .squat))
        // Gehen: Knie beugt sich, Hüfte kaum.
        let steps = (0..<60).map { step -> [Joint: Double] in
            let bent: Double = 175 - 60 * depth(step, of: 8)
            return [.knee: bent, .hip: 165, .trunkLean: 5]
        }
        XCTAssertNil(MotionRules.part(timed(steps), exercise: .squat))
        XCTAssertEqual(MotionRules.part(timed(squats([90, 92])), exercise: .squat)?.reps, 2)
        XCTAssertFalse(VideoReportView.failTitle(.unclear) == VideoReportView.failTitle(.tooFewFrames))
        XCTAssertTrue(VideoReportView.failText(.unclear, exercise: .squat).contains(T("video.first20")))
        XCTAssertEqual(VideoReportView.failText(.unreadable, exercise: .squat), T("video.fail.read.d"), "Unlesbare Datei: kein Tipp zum Filmen")
        XCTAssertEqual(VideoReportView.failText(.tooFewFrames, exercise: .squat), T("video.fail.tip"))
        // K12: Beim Liegestütz steht dabei, welche Ausführung beurteilt werden kann.
        XCTAssertTrue(VideoReportView.failText(.unclear, exercise: .pushup).contains(T("video.fail.pushup")))
        XCTAssertFalse(VideoReportView.failText(.unclear, exercise: .squat).contains(T("video.fail.pushup")))
        XCTAssertEqual(VideoAnalyzer.longest, 20)
    }

    func testOneBadFrameChangesNothing() throws {
        // Einmal oben im Stand, einmal am tiefsten Punkt.
        for (index, degrees) in [(20, 60.0), (10, 45), (30, 45)] {
            var frames = squats([95, 95, 95])
            frames[index] = knee(degrees)
            let part = try XCTUnwrap(MotionRules.part(timed(frames), exercise: .squat))
            XCTAssertEqual(part.angles[.knee] ?? 0, 95, accuracy: 1.5)
            XCTAssertEqual(part.reps, 3)
        }
    }

    func testPushupShowsTheFrameThatSags() throws {
        let clean = try XCTUnwrap(MotionRules.part(timed(pushups(3)), exercise: .pushup))
        XCTAssertTrue(clean.findings.isEmpty)
        // Aufstehen ohne und mit erkannten Knien.
        let up: [[Joint: Double]] = [[.elbow: 165, .bodyLine: 150], [.elbow: 165, .bodyLine: 95], [.elbow: 170, .bodyLine: 100]]
        XCTAssertEqual(try XCTUnwrap(MotionRules.part(timed(pushups(3) + up), exercise: .pushup)).findings, [])
        XCTAssertEqual(try XCTUnwrap(MotionRules.part(timed(pushups(3) + Array(repeating: kneeling, count: 6)), exercise: .pushup)).findings, [])
        XCTAssertEqual(try XCTUnwrap(MotionRules.part(timed(pushups(3) { $0 == 30 ? 140 : 175 }), exercise: .pushup)).findings, [], "ein Bild")

        // Hängt oben zwischen zwei Wiederholungen durch: Bild und Wert stammen von dort, der Ellbogen aus dem tiefsten Punkt.
        let sag = try XCTUnwrap(MotionRules.part(timed(pushups(3) { (18...23).contains($0) ? 145 : 175 }), exercise: .pushup))
        XCTAssertEqual(sag.findings.map(\.code), ["angle_body_line_low"])
        XCTAssertEqual(sag.angles[.bodyLine], 145)
        XCTAssertEqual(sag.shown.angles[.bodyLine], 145)
        XCTAssertEqual(sag.angles[.elbow] ?? 0, 90, accuracy: 1)
    }

    /// Hängende Arme vor und nach dem Drücken sind keine Wiederholung.
    func testHangingArmsAreNoPress() throws {
        func arm(_ elbow: Double, _ shoulder: Double) -> [Joint: Double] { [.elbow: elbow, .shoulder: shoulder, .trunkLean: 4] }
        let press = (0...40).map { step -> [Joint: Double] in
            let up: Double = depth(step, of: 20)
            return arm(60 + 100 * up, 40 + 130 * up)
        }
        let hang = Array(repeating: arm(172, 15), count: 5) + [arm(120, 25), arm(80, 35)]
        let part = try XCTUnwrap(MotionRules.part(timed(hang + press + hang.reversed()), exercise: .overheadPress))
        XCTAssertEqual(part.reps, 2)
        XCTAssertGreaterThan(part.shown.angles[.shoulder] ?? 0, 150)
    }

    // MARK: Jede Übung, jede Ansicht, mit Weg zum iPhone

    /// Jede Übung, die die App per Video prüft, in allen Ansichten und Abläufen: Gehen vorher und nachher, eine oder zwei schwere,
    /// acht normale und zwei sehr langsame Wiederholungen. Geurteilt wird nur über die Übung selbst, nie über das Gehen.
    func testEveryExerciseSurvivesWalkingAndEveryView() {
        for exercise in Exercise.allCases {
            for view in SideView.all(for: exercise) {
                for walk in [0.0, 2, 4.5] {
                    for plan in [Reps(count: 1, seconds: 4), Reps(count: 2, seconds: 4), Reps(count: 8, seconds: 1.8), Reps(count: 2, seconds: 6.5)] {
                        var dice = Dice(state: 77)
                        var unclear = 0, wrong = 0
                        let truth = view.key(exercise)
                        let joint = MotionRules.key(for: exercise).joint
                        for _ in 0..<20 {
                            let film = Film.of(exercise, view: view, walk: walk, reps: plan, dice: &dice)
                            guard let part = MotionRules.part(film, exercise: exercise) else { unclear += 1; continue }
                            if abs((part.angles[joint] ?? 0) - truth) > 15 { wrong += 1 }
                        }
                        let text = "\(exercise) \(view) Gang \(walk) s, \(plan.count) × \(plan.seconds) s"
                        XCTAssertLessThanOrEqual(wrong, 1, "falsch beurteilt: " + text)
                        // Eine einzige Wiederholung reicht nicht für ein Urteil; nur beim Kreuzheben kommt das Bücken nach der Stange dazu.
                        if plan.count > 1 || exercise == .plank || exercise == .deadlift {
                            XCTAssertLessThanOrEqual(unclear, 2, "nicht beurteilt: " + text)
                        }
                    }
                }
            }
        }
    }

    /// Nur Gehen, seitlich oder schräg zur Kamera, ist nie eine Übung.
    func testWalkingAloneIsNeverJudged() {
        for exercise in Exercise.allCases {
            for slant in [1.0, 0.7] {
                var dice = Dice(state: 5)
                var judged = 0
                for _ in 0..<40 {
                    let film = Film.record([(8, { SideView.front.walking($0, slant: slant) })], dice: &dice)
                    if MotionRules.part(film, exercise: exercise) != nil { judged += 1 }
                }
                XCTAssertLessThanOrEqual(judged, 1, "\(exercise) \(slant)")
            }
        }
    }

    /// N6: Schritte zur Stange beugen die Hüfte auf etwa 146 Grad; beurteilt wird die Hebung.
    func testStepsToTheBarAreNoDeadlift() throws {
        func hip(_ degrees: Double) -> [Joint: Double] { [.hip: degrees, .knee: 150, .trunkLean: (180 - degrees) * 0.5] }
        let walk = (0..<30).map { hip(177 - 31 * depth($0, of: 8)) }
        let bend = (0...10).map { hip(170 - Double($0) * 10.4) }
        let lift = bend + bend.reversed() + bend + bend.reversed()
        XCTAssertNil(MotionRules.part(timed(walk), exercise: .deadlift))
        let part = try XCTUnwrap(MotionRules.part(timed(walk + lift), exercise: .deadlift))
        XCTAssertLessThan(part.angles[.hip] ?? 180, 80)
    }

    /// K14: Im Schritt bleibt das Becken fast auf einer Höhe. Dieselben Winkel (Knie 116, Hüfte 138) hat auch eine flache Wiederholung mit
    /// aufrechtem Rumpf; dort sinkt das Becken, und sie zählt. Darum trägt der Test jetzt Körperpunkte.
    func testStepsKeepTheHipsUp() {
        func frames(drop: Double, knee: Double = 116, hip: Double = 138) -> [FrameSample] {
            (0...60).map { step -> FrameSample in
                let down: Double = depth(step, of: 12)
                let height: Double = 0.5 + 0.4 * drop * down
                let kneeNow: Double = 175 - (175 - knee) * down
                let hipNow: Double = 176 - (176 - hip) * down
                let pose = BodyPose(hip: PosePoint(x: 0.5, y: height), ankle: PosePoint(x: 0.5, y: 0.9))
                return FrameSample(time: Double(step) * 0.15, pose: pose, angles: [.knee: kneeNow, .hip: hipNow, .trunkLean: 8])
            }
        }
        for exercise in [Exercise.squat, .lunge] {
            XCTAssertNil(MotionRules.part(frames(drop: 0.05), exercise: exercise), "Gehen wippt")
            XCTAssertEqual(MotionRules.part(frames(drop: 0.15), exercise: exercise)?.reps, 5, "flache Wiederholung")
            XCTAssertNotNil(MotionRules.part(frames(drop: 0.05, knee: 135, hip: 138), exercise: exercise), "Hüfte beugt sich gleich weit mit")
        }
    }

    /// N8: Eine zu flache, halbe, sehr tiefe oder sonst fehlerhafte Ausführung wird beurteilt, und der Fehler wird genannt.
    /// Sie endet nie als „zu wenige klare Wiederholungen“.
    func testEveryKnownFaultIsNamed() {
        for form in Form.faults {
            for view in [SideView(backLeg: form.backLeg), SideView(mirrored: true, backLeg: form.backLeg)] {
                for walk in [0.0, 3] {
                    var dice = Dice(state: 21)
                    var unclear = 0, missed: [String: Int] = [:], invented = 0
                    let truth = AngleMath.measure(view.pose(form, 1), aspect: SideView.aspect)
                    for _ in 0..<20 {
                        let film = Film.of(form.exercise, view: view, form: form, walk: walk, reps: Reps(count: 5, seconds: 2.4), dice: &dice)
                        guard let part = MotionRules.part(film, exercise: form.exercise) else { unclear += 1; continue }
                        for check in form.exercise.checks {
                            guard let degrees = truth[check.joint] else { continue }
                            let side = degrees > check.target.upperBound ? "high" : "low"
                            let found = part.findings.contains { $0.code == "angle_\(check.joint.rawValue)_\(side)" }
                            // Mit Abstand zur Grenze, damit das Zittern der Punkte nichts entscheidet.
                            if check.status(for: degrees) == .fix, !found { missed[check.joint.rawValue, default: 0] += 1 }
                            if check.status(for: degrees) == .ok, part.findings.contains(where: { $0.joint == check.joint && $0.status == .fix }) { invented += 1 }
                        }
                    }
                    let text = "\(form.exercise) \(form.name), \(view), Gang \(walk) s"
                    XCTAssertLessThanOrEqual(unclear, 1, "nicht beurteilt: " + text)
                    XCTAssertTrue(missed.values.allSatisfy { $0 <= 2 }, "nicht genannt \(missed): " + text)
                    XCTAssertLessThanOrEqual(invented, 1, "erfunden: " + text)
                }
            }
        }
    }

    /// Hebungen vom Boden mit etwas davor und danach; wie viele Videos ohne Urteil bleiben und wie viele falsch beurteilt sind.
    private func judgeLifts(_ count: Int, before: [Film.Scene], after: [Film.Scene] = []) -> (unclear: Int, wrong: Int) {
        var dice = Dice(state: 41)
        let truth: Double = SideView.front.key(.deadlift)
        let trueKnee: Double = AngleMath.measure(SideView.front.pose(.deadlift, 1), aspect: SideView.aspect)[.knee] ?? 0
        var unclear = 0, wrong = 0
        for _ in 0..<20 {
            let still: Film.Scene = (0.6, { _ in SideView.front.standing })
            var scenes: [Film.Scene] = before
            scenes.append(still)
            scenes += Film.lifts(Reps(count: count, seconds: 4), in: .standard(.deadlift), view: .front)
            scenes.append(still)
            scenes += after
            guard let part = MotionRules.part(Film.record(scenes, dice: &dice), exercise: .deadlift) else { unclear += 1; continue }
            let hipOff: Double = abs((part.angles[.hip] ?? 0) - truth)
            let kneeOff: Double = abs((part.angles[.knee] ?? trueKnee) - trueKnee)
            if (hipOff > 15) || (kneeOff > 20) { wrong += 1 }
        }
        return (unclear, wrong)
    }

    /// K19: Stark vorgebeugtes Gehen vor und nach der Hebung ist keine halbe Hebung.
    func testWalkingBentForwardIsNoDeadlift() {
        for lean in [15.0, 20] {
            let before: [Film.Scene] = [(4.5, { SideView.front.walking($0, slant: 1, lean: lean) })]
            let after: [Film.Scene] = [(3, { SideView.front.walking($0, slant: 1, lean: lean) })]
            for count in [1, 2] {
                let result = judgeLifts(count, before: before, after: after)
                XCTAssertLessThanOrEqual(result.wrong, 1, "falsch: \(lean) Grad, \(count) Hebungen")
                XCTAssertLessThanOrEqual(result.unclear, 2, "nicht beurteilt: \(lean) Grad, \(count) Hebungen")
            }
        }
    }

    /// K18: Zweimal in die Hocke (Scheiben auflegen), dann eine oder zwei Hebungen. Nie wird die Hocke als Hebung beurteilt.
    /// Bei einer Hebung stehen zwei Hocken gegen Greifen und Ablegen, dann ist „nicht sicher“ richtig.
    func testCrouchesBeforeTheLiftAreNotJudged() {
        let start = Form.standard(.deadlift).start
        for end in [Form.Limbs(30, -80, 35, 180, 180), Form.Limbs(25, -75, 20, 180, 180), Form.Limbs(30, -75, 60, 180, 180)] {
            let crouch = Form(name: "Hocke", exercise: .deadlift, start: start, end: end)
            var before: [Film.Scene] = []
            for _ in 0..<2 {
                before.append(Film.move(crouch, .front, from: 0, to: 1, seconds: 0.9))
                before.append((0.8, { _ in SideView.front.pose(crouch, 1) }))
                before.append(Film.move(crouch, .front, from: 1, to: 0, seconds: 0.9))
                before.append((0.6, { _ in SideView.front.standing }))
            }
            for count in [1, 2] {
                let result = judgeLifts(count, before: before)
                XCTAssertLessThanOrEqual(result.wrong, 1, "Hocke beurteilt: \(end), \(count) Hebungen")
                if count == 2 { XCTAssertLessThanOrEqual(result.unclear, 2, "nicht beurteilt: \(end)") }
            }
        }
    }

    /// K17: Beim Kreuzheben steht keine Zahl da, die um das erste Bücken zu hoch wäre.
    func testDeadliftShowsNoWrongCount() throws {
        var dice = Dice(state: 3)
        let lift = Film.of(.deadlift, view: .front, walk: 0, reps: Reps(count: 1, seconds: 4), dice: &dice)
        XCTAssertNil(MotionRules.shownReps(try XCTUnwrap(MotionRules.part(lift, exercise: .deadlift)), exercise: .deadlift))
        let squat = try XCTUnwrap(MotionRules.part(timed(squats([95, 95, 95])), exercise: .squat))
        XCTAssertEqual(MotionRules.shownReps(squat, exercise: .squat), 3)
    }

    /// N7: Hinteres Bein zur Kamera, Hüfte fast gestreckt.
    func testLungeWithTheBackLegInFrontIsJudged() throws {
        let frames = (0...160).map { step -> [Joint: Double] in
            let down: Double = depth(step, of: 20)
            let kneeNow: Double = 172 - 82 * down
            let hipNow: Double = 176 - 5 * down
            return [.knee: kneeNow, .hip: hipNow, .trunkLean: 4]
        }
        let part = try XCTUnwrap(MotionRules.part(timed(frames), exercise: .lunge))
        XCTAssertGreaterThanOrEqual(part.reps, 2)
        XCTAssertEqual(part.angles[.knee] ?? 0, 90, accuracy: 1)
    }

    /// Das Beispiel für Bildschirmfotos geht durch dieselben Regeln.
    func testDemoVideoUsesTheSameRules() throws {
        guard case let .done(output) = DemoVideo.phase("deviation") else { return XCTFail("nicht ausgewertet") }
        XCTAssertEqual(output.part.reps, 2)
        XCTAssertEqual(output.part.angles[.knee] ?? 0, 110, accuracy: 0.5)
        XCTAssertNotNil(output.part.start)
        guard case let .done(clean) = DemoVideo.phase("clean") else { return XCTFail("nicht ausgewertet") }
        XCTAssertTrue(clean.part.findings.isEmpty)
    }
}

/// Immer dieselbe Folge, damit ein Fehler wiederkommt.
struct Dice: RandomNumberGenerator {
    var state: UInt64
    mutating func next() -> UInt64 {
        state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        var x = state
        x ^= x >> 33
        x = x &* 0xff51_afd7_ed55_8ccd
        return x ^ (x >> 33)
    }
}

/// Wie oft und wie langsam.
struct Reps {
    let count: Int
    /// Dauer einer ganzen Wiederholung.
    let seconds: Double
}

/// Einfaches Körpermodell von der Seite (Nachbau des Prüfers): Gliedlängen als Anteil der Bildhöhe, Winkel in Grad gegen die Senkrechte.
/// `mirrored`: Die andere Körperseite ist der Kamera näher. `backLeg`: Beim Ausfallschritt ist das hintere Bein näher.
struct SideView: CustomStringConvertible {
    var mirrored = false
    var backLeg = false

    static let front = SideView()
    static let aspect = 0.5625
    var description: String { (mirrored ? "rechts" : "links") + (backLeg ? ", hinteres Bein" : "") }

    static func all(for exercise: Exercise) -> [SideView] {
        let both = [SideView(), SideView(mirrored: true)]
        return exercise == .lunge ? both + [SideView(backLeg: true), SideView(mirrored: true, backLeg: true)] : both
    }

    /// `hipHeight`: feste Höhe des Beckens (Gehen); sonst steht der Knöchel fest.
    private func body(shank: Double, thigh: Double, trunk: Double, upper: Double, fore: Double, ankle: (Double, Double) = (0.5, 0.9),
                      hipHeight: Double? = nil) -> BodyPose {
        func step(_ from: (Double, Double), _ degrees: Double, _ length: Double) -> (Double, Double) {
            (from.0 + sin(degrees * .pi / 180) * length, from.1 - cos(degrees * .pi / 180) * length)
        }
        let knee = step((0, ankle.1), shank, 0.17), hip = step(knee, thigh, 0.17), shoulder = step(hip, trunk, 0.21)
        let elbow = step(shoulder, upper, 0.12), wrist = step(elbow, fore, 0.11)
        let shift = hipHeight.map { $0 - hip.1 } ?? 0
        func point(_ p: (Double, Double)) -> PosePoint {
            let x = ankle.0 + p.0 / Self.aspect
            return PosePoint(x: mirrored ? 1 - x : x, y: p.1 + shift)
        }
        return BodyPose(shoulder: point(shoulder), elbow: point(elbow), wrist: point(wrist), hip: point(hip), knee: point(knee),
                        ankle: point((0, ankle.1)))
    }

    var standing: BodyPose { body(shank: 2, thigh: 0, trunk: 3, upper: 182, fore: 178) }
    /// Zwischen Stehen und Liegen.
    var kneeling: BodyPose { body(shank: 88, thigh: -5, trunk: 40, upper: 178, fore: 178, ankle: (0.2, 0.85)) }

    /// Gehen nach Lehrbuch: Hüfte 30 Grad gebeugt bis 10 Grad gestreckt, Knie bis 60 Grad, Becken wippt um gut 4 cm. `slant` unter 1: schräg.
    /// `lean`: so weit ist der Rumpf zusätzlich vorgebeugt.
    func walking(_ time: Double, slant: Double, lean: Double = 0) -> BodyPose {
        let phase = time / 1.1 * 2 * .pi
        let thigh = -(10 + 20 * cos(phase)) * slant
        let knee = (12 + 48 * max(0, sin(phase + 2.5))) * slant
        let swing: Double = 15 * sin(phase) * slant
        return body(shank: thigh + knee, thigh: thigh, trunk: 4 + lean, upper: 180 + swing, fore: 172 + swing,
                    hipHeight: 0.562 + 0.009 * cos(2 * phase))
    }

    /// `depth` 0 = Ausgangsstellung, 1 = entscheidender Moment.
    func pose(_ exercise: Exercise, _ depth: Double) -> BodyPose { pose(.standard(exercise, backLeg: backLeg), depth) }

    func pose(_ form: Form, _ depth: Double) -> BodyPose {
        func mix(_ part: KeyPath<Form.Limbs, Double>) -> Double {
            form.start[keyPath: part] + (form.end[keyPath: part] - form.start[keyPath: part]) * depth
        }
        let lies = form.exercise == .pushup || form.exercise == .plank
        return body(shank: mix(\.shank), thigh: mix(\.thigh), trunk: mix(\.trunk), upper: mix(\.upper), fore: mix(\.fore),
                    ankle: lies ? (0.1, 0.8) : (0.5, 0.9))
    }

    /// Der Winkel, an dem die Übung beurteilt wird, ohne Messfehler.
    func key(_ exercise: Exercise) -> Double {
        AngleMath.measure(pose(exercise, 1), aspect: Self.aspect)[MotionRules.key(for: exercise).joint] ?? 0
    }
}

/// Eine Ausführung: Richtung der Glieder am Anfang und im entscheidenden Moment (Grad gegen die Senkrechte, nach vorn positiv).
/// Kniewinkel = 180 − (Unterschenkel − Oberschenkel), Hüftwinkel = 180 − (Rumpf − Oberschenkel).
struct Form {
    struct Limbs {
        var shank: Double, thigh: Double, trunk: Double, upper: Double, fore: Double
        init(_ shank: Double, _ thigh: Double, _ trunk: Double, _ upper: Double, _ fore: Double) {
            (self.shank, self.thigh, self.trunk, self.upper, self.fore) = (shank, thigh, trunk, upper, fore)
        }
    }
    let name: String
    let exercise: Exercise
    var backLeg = false
    let start: Limbs
    let end: Limbs

    static func standard(_ exercise: Exercise, backLeg: Bool = false) -> Form {
        func form(_ start: Limbs, _ end: Limbs) -> Form { Form(name: "richtig", exercise: exercise, backLeg: backLeg, start: start, end: end) }
        switch exercise {
        case .squat: return form(Limbs(3, -4, 4, 200, 20), Limbs(30, -60, 38, 215, 20))
        case .lunge where backLeg: return form(Limbs(20, 12, 3, 185, 175), Limbs(85, -3, 6, 185, 175))
        case .lunge: return form(Limbs(5, -5, 3, 185, 175), Limbs(8, -82, 8, 185, 175))
        case .deadlift: return form(Limbs(2, -6, 3, 180, 180), Limbs(12, -48, 62, 180, 180))
        case .overheadPress: return form(Limbs(0, 0, 3, 135, 15), Limbs(0, 0, 3, 8, 0))
        case .pushup: return form(Limbs(68, 68, 68, 180, 192), Limbs(80, 80, 80, 155, 245))
        case .plank: return form(Limbs(80, 80, 80, 175, 90), Limbs(80, 80, 80, 175, 90))
        }
    }

    /// Was die App an Winkeln melden kann, dazu „Knie vor“ und „runder Rücken“: Dafür hat sie keine eigene Meldung, urteilen muss sie trotzdem.
    static let faults: [Form] = {
        func form(_ exercise: Exercise, _ name: String, _ end: Limbs, backLeg: Bool = false) -> Form {
            // Unterarmstütz: die ganze Zeit in dieser Haltung.
            Form(name: name, exercise: exercise, backLeg: backLeg, start: exercise == .plank ? end : standard(exercise, backLeg: backLeg).start, end: end)
        }
        return [
            form(.squat, "zu flach", Limbs(22, -43, 30, 215, 20)),
            form(.squat, "zu flach und aufrecht", Limbs(33, -27, 13, 215, 20)),
            form(.squat, "halb", Limbs(18, -27, 22, 215, 20)),
            form(.squat, "sehr tief", Limbs(35, -88, 36, 215, 20)),
            form(.squat, "weit vorgebeugt", Limbs(25, -65, 66, 215, 20)),
            form(.squat, "Knie weit vor", Limbs(48, -42, 18, 215, 20)),
            form(.lunge, "zu flach", Limbs(8, -52, 6, 185, 175)),
            form(.lunge, "zu flach, Knie vor", Limbs(25, -35, 5, 185, 175)),
            form(.lunge, "halb", Limbs(15, -35, 5, 185, 175)),
            form(.lunge, "sehr tief", Limbs(15, -110, 8, 185, 175)),
            form(.lunge, "vorgebeugt", Limbs(8, -80, 42, 185, 175)),
            form(.lunge, "zu flach", Limbs(60, 0, 5, 185, 175), backLeg: true),
            form(.lunge, "halb", Limbs(52, 5, 5, 185, 175), backLeg: true),
            form(.lunge, "sehr tief", Limbs(100, -15, 6, 185, 175), backLeg: true),
            form(.lunge, "vorgebeugt", Limbs(85, -3, 42, 185, 175), backLeg: true),
            form(.deadlift, "halb", Limbs(3, -18, 26, 180, 180)),
            form(.deadlift, "Hüfte zu hoch, Rumpf aufrecht", Limbs(5, -28, 20, 180, 180)),
            form(.deadlift, "Beine steif", Limbs(2, -8, 80, 180, 180)),
            form(.deadlift, "zu tief in der Hocke", Limbs(28, -76, 32, 180, 180)),
            form(.deadlift, "runder Rücken", Limbs(12, -48, 84, 180, 180)),
            form(.pushup, "halb", Limbs(74, 74, 74, 168, 218)),
            form(.pushup, "sehr tief", Limbs(84, 84, 84, 130, 255)),
            form(.pushup, "Hüfte hängt", Limbs(92, 92, 58, 155, 245)),
            form(.pushup, "Po hoch", Limbs(58, 58, 98, 155, 245)),
            form(.plank, "Hüfte hängt", Limbs(92, 92, 60, 175, 90)),
            form(.plank, "Hüfte hängt stark", Limbs(96, 96, 54, 175, 90)),
            form(.plank, "Po hoch", Limbs(55, 55, 100, 175, 90)),
            form(.plank, "Schultern weit hinter dem Ellbogen", Limbs(80, 80, 80, 125, 90)),
            form(.overheadPress, "nicht durchgestreckt", Limbs(0, 0, 3, 35, -20)),
            form(.overheadPress, "halb", Limbs(0, 0, 3, 80, 10)),
            form(.overheadPress, "Arme nach vorn", Limbs(0, 0, 3, 52, 45)),
            form(.overheadPress, "zurückgelehnt", Limbs(0, 0, -30, 5, 0))
        ]
    }()
}

/// Ein gerechnetes Video: Abschnitte mit Dauer und Haltung, abgetastet wie in `VideoAnalyzer`, mit Zittern, fehlenden und falschen Punkten.
enum Film {
    typealias Scene = (seconds: Double, pose: (Double) -> BodyPose)

    static func of(_ exercise: Exercise, view: SideView, form: Form? = nil, walk: Double, reps: Reps, dice: inout Dice) -> [FrameSample] {
        let form = form ?? .standard(exercise, backLeg: view.backLeg)
        func move(_ from: Double, _ to: Double, _ seconds: Double) -> Scene { Self.move(form, view, from: from, to: to, seconds: seconds) }
        let half = reps.seconds * 0.45, rest = reps.seconds * 0.1
        var scenes: [Scene] = []
        if walk > 0 { scenes.append((walk, { view.walking($0, slant: 1) })) }
        scenes.append((0.8, { _ in view.standing }))
        switch exercise {
        case .plank:
            scenes += [(0.8, { _ in view.kneeling }), (Double(reps.count) * reps.seconds, { _ in view.pose(form, 1) }), (0.8, { _ in view.kneeling })]
        case .deadlift:
            scenes += lifts(reps, in: form, view: view)
        default:
            if exercise == .pushup { scenes.append((0.8, { _ in view.kneeling })) }
            scenes.append((0.5, { _ in view.pose(form, 0) }))
            for _ in 0..<reps.count { scenes += [move(0, 1, half), (rest, { _ in view.pose(form, 1) }), move(1, 0, half), (rest, { _ in view.pose(form, 0) })] }
            if exercise == .pushup { scenes.append((0.8, { _ in view.kneeling })) }
        }
        scenes.append((0.8, { _ in view.standing }))
        if walk > 0 { scenes.append((3, { view.walking($0, slant: 1) })) }
        return record(scenes, dice: &dice)
    }

    /// Bewegung von einer Tiefe zur anderen.
    static func move(_ form: Form, _ view: SideView, from: Double, to: Double, seconds: Double) -> Scene {
        (seconds, { time in
            let done: Double = (1 - cos(time / seconds * Double.pi)) / 2
            return view.pose(form, from + (to - from) * done)
        })
    }

    /// Kreuzheben vom Boden: bücken, je Hebung hoch und wieder ablegen, zum Schluss aufrichten.
    static func lifts(_ reps: Reps, in form: Form, view: SideView) -> [Scene] {
        let half: Double = reps.seconds * 0.45, rest: Double = reps.seconds * 0.1
        let top: Scene = (rest, { _ in view.pose(form, 0) })
        let floor: Scene = (rest, { _ in view.pose(form, 1) })
        var scenes: [Scene] = [move(form, view, from: 0, to: 1, seconds: 1), (0.8, { _ in view.pose(form, 1) })]
        for _ in 0..<reps.count {
            scenes.append(move(form, view, from: 1, to: 0, seconds: half))
            scenes.append(top)
            scenes.append(move(form, view, from: 0, to: 1, seconds: half))
            scenes.append(floor)
        }
        scenes.append(move(form, view, from: 1, to: 0, seconds: 1))
        return scenes
    }

    static func record(_ scenes: [Scene], dice: inout Dice) -> [FrameSample] {
        let length = min(scenes.reduce(0) { $0 + $1.seconds }, VideoAnalyzer.longest)
        let step = max(length / 80, 0.08)
        var samples: [FrameSample] = []
        for time in stride(from: 0, to: length, by: step) {
            var left = time
            for scene in scenes {
                guard left >= scene.seconds else {
                    let pose = blurred(scene.pose(left), dice: &dice)
                    if pose.jointCount >= 4 {
                        samples.append(FrameSample(time: time, pose: pose, angles: AngleMath.measure(pose, aspect: SideView.aspect)))
                    }
                    break
                }
                left -= scene.seconds
            }
        }
        return samples
    }

    private static func blurred(_ pose: BodyPose, dice: inout Dice) -> BodyPose {
        func moved(_ point: PosePoint?) -> PosePoint? {
            guard let point, Double.random(in: 0...1, using: &dice) >= 0.02 else { return nil }
            let far = Double.random(in: 0...1, using: &dice) < 0.01 ? 0.08 : 0.010
            return PosePoint(x: point.x + Double.random(in: -far...far, using: &dice) / SideView.aspect,
                             y: point.y + Double.random(in: -far...far, using: &dice))
        }
        return BodyPose(shoulder: moved(pose.shoulder), elbow: moved(pose.elbow), wrist: moved(pose.wrist), hip: moved(pose.hip),
                        knee: moved(pose.knee), ankle: moved(pose.ankle))
    }
}

import XCTest
import UserNotifications
import PhotoCore
@testable import Rasenrat

/// Nachprüfung vom Dezember 2026: je Mangel mindestens ein Test, der ohne die Änderung scheitert.
@MainActor
final class NachpruefungTests: XCTestCase {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        return calendar
    }()

    override func setUp() {
        super.setUp()
        SpotArea.reset()
        PackValue.reset()
    }

    override func tearDown() {
        SpotArea.reset()
        PackValue.reset()
        super.tearDown()
    }

    private func day(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12)) ?? .distantPast
    }

    private func profile(_ values: [String: String] = [:]) -> LawnProfile { LawnProfile(answers: OnboardingAnswers(values: values)) }

    private func cause(_ kind: String?, _ level: String = "likely") -> Cause {
        var cause = Cause(name: "x", likelihood: level, seen: "", check: "Probe")
        cause.kind = kind
        return cause
    }

    private func finding(_ problems: [(String, [Cause])], share: String = "small", weeds: [Weed] = []) -> LawnAnalysis {
        let good = Trait(level: .good, reason: "")
        return LawnAnalysis(isLawn: true, view: "spot", photoQuality: "good", rejectReason: "none", headline: "Befund",
                            traits: LawnTraits(density: good, color: good, moss: good, weeds: good), shareAffected: share,
                            problems: problems.map { LawnProblem(kind: $0.0, severity: "medium", title: "Stelle", causes: $0.1) },
                            weeds: weeds, notFromPhoto: [], note: "", marks: nil)
    }

    private func check(_ analysis: LawnAnalysis, _ date: Date, spot: String = "", answer: SpotAnswer? = nil) -> LawnCheck {
        let check = LawnCheck(analysis: analysis, mode: .lawn, spot: spot, photo: nil)
        check.date = date
        check.answerRaw = answer?.rawValue ?? ""
        return check
    }

    private func book(_ checks: [LawnCheck] = [], marks: [CareMark] = [], entries: [DiaryEntry] = [], _ values: [String: String] = [:],
                      now: Date, southern: Bool = false) -> LawnBook {
        LawnBook(checks: checks, marks: marks, entries: entries, profile: profile(values), now: now, southern: southern, calendar: calendar)
    }

    private func step(_ analysis: LawnAnalysis, month: Int, southern: Bool = false, answer: SpotAnswer? = nil, fed: Bool = false) -> MainStep? {
        MainStep.make(analysis: analysis, profile: profile(), month: month, southern: southern, answer: answer, recentlyFed: fed)
    }

    private func weed(_ name: String, _ botanical: String = "", toxic: String? = nil, indicator: String = "") -> Weed {
        Weed(name: name, botanical: botanical, confidence: "likely", spread: "single", indicator: indicator,
             solutions: [WeedSolution(method: "by_hand", step: "Ausstechen")], toxic: toxic)
    }

    // MARK: M2 Düngen nur bei wahrscheinlichem Nährstoffmangel

    func testYellowLawnAsksBeforeFeeding() {
        let yellow = finding([("yellowing", [cause("nutrients", "possible"), cause("drought", "possible")])])
        XCTAssertTrue(Diagnosis.make(yellow, answer: nil).asks)
        XCTAssertNil(step(yellow, month: 6), "Ohne Antwort kein Rat zum Düngen")
        XCTAssertEqual(step(yellow, month: 6, answer: .pale)?.task.id, "feed_summer")
        XCTAssertEqual(step(yellow, month: 6, answer: .dry)?.task.id, "water")
        XCTAssertNil(step(yellow, month: 6, answer: .fed))
        XCTAssertNil(step(yellow, month: 6, answer: .unsure))
        XCTAssertNil(step(yellow, month: 6, answer: .pale, fed: true), "Frisch gedüngt wird nie noch einmal gedüngt")
        for answer in SpotAnswer.allCases where answer != .pale {
            for month in 1...12 {
                XCTAssertFalse(step(yellow, month: month, answer: answer)?.task.id.hasPrefix("feed") ?? false, "\(answer) \(month)")
            }
        }
    }

    func testClearCauseNeedsNoQuestion() {
        let dry = finding([("yellowing", [cause("drought"), cause("nutrients", "less_likely")])])
        XCTAssertFalse(Diagnosis.make(dry, answer: nil).asks)
        XCTAssertEqual(step(dry, month: 7)?.task.id, "water")
        let dog = finding([("brown_patches", [cause("animals")])])
        XCTAssertEqual(step(dog, month: 7)?.task.id, "rinse")
        XCTAssertEqual(step(dog, month: 9)?.task.id, "overseed")
        let sick = finding([("brown_patches", [cause("disease")])])
        XCTAssertNil(step(sick, month: 7), "Krankheit klärt erst die Probe")
    }

    func testBrownPatchesDoNotPutFeedingInFront() throws {
        let tasks = CareCalendar.tasks(profile: profile(["worries": "patches"]), problems: ["brown_patches"], southern: false)
        XCTAssertFalse(try XCTUnwrap(tasks.first { $0.id == "feed_spring" }).isFocus)
    }

    func testDryLawnBlocksFeedingInPlan() throws {
        let now = day(2027, 6, 10)
        let dry = book([check(finding([("drought", [cause("drought")])]), now)], now: now)
        let feed = try XCTUnwrap(dry.tasks.first { $0.id == "feed_summer" })
        XCTAssertEqual(dry.block(feed), .dry)
        XCTAssertNil(dry.plan(feed, wholeLawn: false))
        XCTAssertEqual(dry.agenda.now?.id, "water")
    }

    // MARK: M2 Tagebuch zählt mit

    func testDiaryFeedingBlocksAndTicks() throws {
        let entry = DiaryEntry(kind: .feed, date: day(2027, 5, 20), note: "")
        let book = book(entries: [entry], now: day(2027, 6, 5))
        let feed = try XCTUnwrap(book.tasks.first { $0.id == "feed_summer" })
        guard case .recent(let last, let until) = book.block(feed) else { return XCTFail("Sperre fehlt") }
        XCTAssertEqual(last, entry.date)
        XCTAssertEqual(calendar.dateComponents([.day], from: last, to: until).day, Nitrogen.pauseDays)
        XCTAssertNil(book.plan(feed, wholeLawn: false))

        let april = DiaryEntry(kind: .feed, date: day(2027, 4, 12), note: "")
        let later = self.book(entries: [april], now: day(2027, 4, 14))
        let spring = try XCTUnwrap(later.tasks.first { $0.id == "feed_spring" })
        XCTAssertTrue(CareCalendar.isDone(spring, marks: later.markKeys, year: 2027, month: 4))
        XCTAssertTrue(later.isByDiary(spring, month: 4, year: 2027))
    }

    /// Kommt eine Erinnerung, während die App offen ist, zeigt iOS sie nur, wenn die App es ausdrücklich erlaubt.
    func testRemindersShowWhileTheAppIsOpen() {
        XCTAssertTrue(UNUserNotificationCenter.current().delegate is OpenAppReminders)
    }

    /// „Bitte nicht vor dem 12. Oktober“: Am 12. Oktober morgens ist die Sperre vorbei, auch wenn abends gedüngt wurde.
    func testFeedingPauseEndsOnTheNamedDay() throws {
        let fed = try XCTUnwrap(calendar.date(from: DateComponents(year: 2027, month: 8, day: 31, hour: 20)))
        let eve = try XCTUnwrap(calendar.date(from: DateComponents(year: 2027, month: 10, day: 11, hour: 23)))
        let morning = try XCTUnwrap(calendar.date(from: DateComponents(year: 2027, month: 10, day: 12, hour: 8)))
        XCTAssertNotNil(FeedBlock.recent([fed], now: eve, calendar: calendar))
        XCTAssertNil(FeedBlock.recent([fed], now: morning, calendar: calendar))
    }

    /// Kurz nach Mitternacht steht der eigene Tag im Namen der Sicherung, nicht der vorige aus Greenwich.
    func testBackupFileCarriesTheLocalDay() throws {
        let night = try XCTUnwrap(calendar.date(from: DateComponents(year: 2027, month: 9, day: 11, hour: 0, minute: 30)))
        XCTAssertEqual(Backup.fileName(night, calendar: calendar), "Rasenrat-2027-09-11.json")
    }

    /// „Beim Wiederherstellen kommt dazu, was fehlt“: Ein eigener Packungswert wird nicht überschrieben.
    func testRestoreKeepsOwnPackValue() {
        PackValue.save(35, for: .seedRepair)
        PackValue.restore(["seedRepair": 12, "lime": 200])
        XCTAssertEqual(PackValue.own(.seedRepair), 35)
        XCTAssertEqual(PackValue.own(.lime), 200)
    }

    func testDiarySeedingAndMowingTickTheCalendar() {
        let tasks = CareCalendar.tasks(profile: profile(["worries": "bare"]), problems: [], southern: false)
        XCTAssertEqual(DiaryWork.markKey(.seed, date: day(2027, 9, 3), tasks: tasks, calendar: calendar), "overseed-w1-2027")
        XCTAssertEqual(DiaryWork.markKey(.mow, date: day(2027, 3, 28), tasks: tasks, calendar: calendar), "first_mow-2027")
        XCTAssertNil(DiaryWork.markKey(.feed, date: day(2027, 12, 1), tasks: tasks, calendar: calendar))
        XCTAssertNil(DiaryWork.markKey(.water, date: day(2027, 7, 1), tasks: tasks, calendar: calendar))
    }

    // MARK: M2 Stickstoff

    func testNitrogenLimits() throws {
        // Ohne Angabe zur Packung: vorsichtig 28 % angenommen, höchstens 5 g N/m².
        let plain = FeedYear.make(limit: 20, packs: [:])
        XCTAssertEqual(plain.doses.map(\.grams), [17, 17, 17])
        XCTAssertTrue(plain.doses.allSatisfy(\.isAssumed))
        // 60 g eines 28er-Düngers wären 16,8 g N auf einmal: geht nicht.
        let greedy = FeedYear.make(limit: 20, packs: [.spring: FeedPack(percent: 28, grams: 60)])
        XCTAssertEqual(greedy.dose(.spring)?.grams, 17)
        // Organisch bis 10 g je Gabe, aber zusammen nie über der Jahresgrenze.
        let organic = Dictionary(uniqueKeysWithValues: FeedSlot.allCases.map { ($0, FeedPack(percent: 10, isOrganic: true, grams: 100)) })
        let full = FeedYear.make(limit: 20, packs: organic)
        XCTAssertEqual(full.doses.map(\.grams), [100, 100, 0])
        XCTAssertLessThanOrEqual(full.total, 20.0001)
        // Schatten: die Hälfte.
        XCTAssertEqual(Nitrogen.perYear(.shade), 10)
        XCTAssertLessThanOrEqual(FeedYear.make(limit: 10, packs: [:]).total, 10)
        // Vier Düngungen neben dem Kalender: Das Jahr ist voll.
        XCTAssertTrue(FeedYear.make(limit: 20, packs: [:], extras: 4).doses.allSatisfy { $0.grams == 0 })
    }

    /// Zufallsfälle: keine Eingabe führt über die Grenze, auch nicht in der angezeigten Gesamtmenge.
    func testNitrogenNeverAboveLimitForRandomInput() {
        var random = SeededRandom(seed: 27)
        for _ in 0..<20_000 {
            var packs: [FeedSlot: FeedPack] = [:]
            for slot in FeedSlot.allCases where Bool.random(using: &random) {
                packs[slot] = FeedPack(percent: Bool.random(using: &random) ? Double(Int.random(in: 3...46, using: &random)) : nil,
                                       isOrganic: Bool.random(using: &random),
                                       grams: Bool.random(using: &random) ? Double.random(in: 0...500, using: &random) : nil)
            }
            let limit: Double = Bool.random(using: &random) ? 20 : 10
            let extras = Int.random(in: 0...5, using: &random)
            let year = FeedYear.make(limit: limit, packs: packs, done: Set(FeedSlot.allCases.filter { _ in Bool.random(using: &random) }), extras: extras)
            XCTAssertLessThanOrEqual(year.doses.map(\.nitrogen).reduce(0, +), max(limit - year.extra, 0) + 0.0001)
            let area = Double(Int.random(in: 5...20_000, using: &random))
            for dose in year.doses {
                XCTAssertLessThanOrEqual(dose.nitrogen, Nitrogen.perDose(organic: dose.isOrganic) + 0.0001)
                let plan = StepPlan(material: .fertilizer, spot: nil, area: area, perSquareMeter: dose.grams, dose: dose)
                XCTAssertLessThanOrEqual(plan.result.total, dose.grams * area + 0.0001)
            }
        }
    }

    func testExtraFeedingLowersTheRest() {
        let extra = [2, 5, 7].map { DiaryEntry(kind: .feed, date: day(2027, $0, 10), note: "", nitrogen: 5) }
        let year = book(entries: extra, now: day(2027, 9, 20)).feed
        XCTAssertEqual(year.extra, 15)
        XCTAssertLessThanOrEqual(year.total, 20.0001)
        // Haken und Eintrag am selben Tag sind eine Düngung.
        let mark = CareMark(key: "feed_spring-2027", date: day(2027, 4, 12))
        let both = book(marks: [mark], entries: [DiaryEntry(kind: .feed, date: day(2027, 4, 12), note: "")], now: day(2027, 6, 20))
        XCTAssertEqual(both.feed.extra, 0)
    }

    func testLateTickIsNotAFreshFeeding() throws {
        let mark = CareMark(key: "feed_spring-2027", date: day(2027, 9, 3))
        let book = book(marks: [mark], now: day(2027, 9, 5))
        XCTAssertNil(book.recentFeed)
    }

    // MARK: M3 Monat und Halbkugel

    func testAdviceFitsMonthAndHemisphere() throws {
        let dry = finding([("drought", [cause("drought")])])
        let mowing = finding([("mowing", [cause("mowing")])])
        let weeds = finding([], weeds: [weed("Löwenzahn", "Taraxacum officinale")])
        for southern in [false, true] {
            for month in 1...12 {
                let growing = CareCalendar.isGrowing(month, southern: southern)
                for (analysis, ids) in [(dry, ["water", "water_dry"]), (mowing, ["mow_right"])] {
                    let step = step(analysis, month: month, southern: southern)
                    XCTAssertEqual(step != nil, growing, "\(month) \(southern)")
                    if let step {
                        XCTAssertEqual(step.monthsAway, 0)
                        XCTAssertTrue(ids.contains(step.task.id))
                        XCTAssertTrue(step.task.months.contains(month))
                    }
                }
                if growing { XCTAssertEqual(step(weeds, month: month, southern: southern)?.monthsAway, 0) }
            }
        }
        XCTAssertTrue(CareCalendar.isGrowing(1, southern: true))
        XCTAssertFalse(CareCalendar.isGrowing(1, southern: false))
    }

    func testOldFindingNoLongerWaters() {
        let analysis = finding([("drought", [cause("drought")])])
        let old = check(analysis, day(2027, 5, 1))
        XCTAssertNil(book([old], now: day(2027, 8, 1)).step)
        XCTAssertEqual(book([old], now: day(2027, 5, 10)).step?.task.id, "water_dry")
    }

    // MARK: M4 Nachsaat nur für die betroffene Fläche

    func testSeedingCoversAffectedAreaOnly() throws {
        let now = day(2027, 9, 10)
        let bare = finding([("bare_patches", [cause("wear")])], share: "quarter")
        let whole = book([check(bare, now)], ["area": "200"], now: now)
        let task = try XCTUnwrap(whole.tasks.first { $0.id == "overseed" })
        XCTAssertEqual(whole.plan(task, wholeLawn: false)?.area, 50, "Ein Viertel von 200 m²")
        XCTAssertEqual(whole.plan(task, wholeLawn: true)?.area, 200)

        SpotArea.save(4, for: "Am Zaun")
        let two = book([check(bare, now, spot: "Am Zaun"), check(bare, day(2027, 9, 9), spot: "Am Haus")], ["area": "200"], now: now)
        let plan = try XCTUnwrap(two.plan(task, wholeLawn: false))
        XCTAssertEqual(plan.spotParts.map(\.area), [4, 10])
        XCTAssertEqual(plan.area, 14)

        let none = book(["area": "200", "worries": "bare"], now: now)
        XCTAssertEqual(none.plan(task, wholeLawn: false)?.area, 10, "Ohne Befund eine kleine Annahme, nie der ganze Rasen")
    }

    private func book(_ values: [String: String], now: Date) -> LawnBook { book([], values, now: now) }

    func testNewLawnIsNotSownAgain() {
        let fresh = CareCalendar.tasks(profile: profile(["use": "new"]), problems: [], southern: false)
        XCTAssertFalse(fresh.contains { $0.id == "overseed" })
        let gaps = CareCalendar.tasks(profile: profile(["use": "new", "worries": "bare"]), problems: [], southern: false)
        XCTAssertEqual(gaps.first { $0.id == "overseed" }?.material, .seedRepair)
    }

    // MARK: M5 Geteilter Plan

    func testSharedPlanNamesEachAmountOnce() throws {
        let book = book(now: day(2027, 3, 1))
        let text = PlanText.make(tasks: book.tasks, profile: book.profile, year: 2027) { book.plan($0, wholeLawn: false) }
        let autumn = try XCTUnwrap(book.feed.dose(.autumn))
        let amount = StepPlan(material: .fertilizer, spot: nil, area: 150, perSquareMeter: autumn.grams, dose: autumn).text
        let lines = text.split(separator: "\n").map(String.init).filter { $0.contains(T("care.feed_autumn")) }
        XCTAssertEqual(lines.count, 2)
        XCTAssertTrue(lines[0].contains(amount))
        XCTAssertFalse(lines[1].contains(amount))
        XCTAssertTrue(lines[1].contains(T("share.ifOpen")))
        XCTAssertTrue(text.contains(T("water.ban")))
    }

    // MARK: M6 Erinnerungen

    func testRemindersCoverTwoYearsAndSkipDone() {
        let tasks = CareCalendar.tasks(profile: profile(["use": "ornamental", "sun": "shady", "worries": "moss,bare"]),
                                       problems: ["moss", "grubs", "compaction"], southern: false)
        let now = day(2027, 4, 10)
        let plan = CareReminders.plan(tasks, done: ["feed_summer-2027"], after: now, calendar: calendar) { _ in [] }
        XCTAssertLessThanOrEqual(plan.count, 60)
        XCTAssertEqual(Set(plan.map(\.id)).count, plan.count)
        let summer = plan.filter { $0.titleKey == "care.feed_summer" }.map { calendar.component(.year, from: $0.date) }
        XCTAssertEqual(summer, [2028], "2027 ist erledigt, 2028 kommt trotzdem")
        XCTAssertTrue(plan.contains { calendar.component(.year, from: $0.date) == 2028 && $0.titleKey == "care.leaves" })
        XCTAssertTrue(plan.allSatisfy { $0.date > now })
    }

    // MARK: M7 Giftpflanzen und Pilze

    func testPoisonousPlantsWarnInEveryLanguage() {
        let names = ["Jakobskreuzkraut", "Meadow buttercup", "Colchique d’automne", "Ranúnculo", "Ranuncolo comune", "Tasneira",
                     "Sint-Jacobskruiskruid", "Starzec jakubek", "Herbstzeitlose", "Scharfer Hahnenfuß", "Barszcz Sosnowskiego"]
        for name in names { XCTAssertEqual(weed(name, toxic: "unknown").warning, .toxic, name) }
        XCTAssertEqual(weed("Pflanze", "Jacobaea vulgaris").warning, .toxic)
        XCTAssertEqual(weed("Pflanze", toxic: "possible").warning, .possible)
        for name in ["Hexenring-Pilz", "Mushroom", "Champignon", "Seta", "Fungo", "Cogumelo", "Paddenstoel", "Grzyb"] {
            XCTAssertEqual(weed(name).warning, .fungus, name)
        }
        XCTAssertEqual(weed("Borstenhirse", "Setaria viridis").warning, .possible, "Gras ist kein Pilz")
        XCTAssertEqual(weed("Weißklee", "Trifolium repens").warning, .possible)
        for warning in [PlantWarning.toxic, .possible, .fungus] {
            XCTAssertNotNil(warning.text)
            XCTAssertNotNil(warning.short)
        }
    }

    func testNoAllClearReachesTheUser() {
        for text in ["Die Blätter sind essbar.", "This plant is harmless.", "Plante comestible.", "Es inofensiva.", "È una pianta commestibile.",
                     "É comestível.", "Deze plant is eetbaar.", "Roślina jadalna.", "Ungiftig für Hunde."] {
            XCTAssertTrue(PlantSafety.isAllClear(text), text)
            XCTAssertEqual(PlantSafety.cleaned(text), "")
        }
        let analysis = finding([("fungus", [cause("disease")])], weeds: [weed("Wiesenchampignon", "Agaricus campestris", indicator: "Essbar.")]).cleaned
        XCTAssertEqual(analysis.weeds.first?.name, T("fungus.name"))
        XCTAssertEqual(analysis.weeds.first?.botanical, "")
        XCTAssertEqual(analysis.weeds.first?.indicator, "")
        XCTAssertTrue(analysis.showsFungus)
        let shared = FindingText.make(analysis, date: day(2027, 9, 1), spot: "")
        XCTAssertTrue(shared.contains(T("safety.never")))
        XCTAssertFalse(shared.contains("Agaricus"))
    }

    func testOldAnswerWithoutToxicFieldDecodes() throws {
        let json = #"{"name":"a","botanical":"","confidence":"sure","spread":"some","indicator":"","solutions":[]}"#
        XCTAssertNil(try JSONDecoder().decode(Weed.self, from: Data(json.utf8)).toxic)
    }

    // MARK: M9 Entwicklung je Stelle

    func testCoursesDoNotMixSpots() {
        let analysis = finding([])
        let all = [check(analysis, day(2027, 4, 1), spot: "Am Zaun"), check(analysis, day(2027, 5, 1), spot: "am zaun"),
                   check(analysis, day(2027, 6, 1), spot: "Am Haus")]
        let courses = Spots.courses(all)
        XCTAssertEqual(courses.count, 1)
        XCTAssertEqual(courses.first?.checks.count, 2)
    }

    func testPlanUsesEverySpot() {
        let now = day(2027, 9, 10)
        let all = [check(finding([]), now, spot: "Am Haus"), check(finding([("bare_patches", [cause("wear")])]), day(2027, 9, 1), spot: "Am Zaun")]
        XCTAssertEqual(book(all, now: now).step?.task.id, "overseed", "Ein guter Befund an anderer Stelle löscht den Rat nicht")
    }

    // MARK: Kleine Mängel

    func testJanuaryBelongsToWinterThatBeganInDecember() {
        let winter = CareTask(id: "winter_rest", months: [12, 1], symbol: "", material: nil)
        XCTAssertEqual(CareCalendar.markKey(winter, year: 2028, month: 1), CareCalendar.markKey(winter, year: 2027, month: 12))
        XCTAssertNotEqual(CareCalendar.markKey(winter, year: 2027, month: 1), CareCalendar.markKey(winter, year: 2027, month: 12))
    }

    func testSoilChangesTheCalendar() {
        XCTAssertTrue(CareCalendar.tasks(profile: profile(["use": "ornamental", "soil": "clay"]), problems: [], southern: false).contains { $0.id == "aerate" })
        XCTAssertFalse(CareCalendar.tasks(profile: profile(["use": "ornamental", "soil": "sand"]), problems: [], southern: false).contains { $0.id == "aerate" })
    }

    func testBackupKeepsAnswersAndFeedPacks() throws {
        var backup = Backup()
        backup.feedPacks = ["feed_spring.n": 12]
        backup.checks = [Backup.Check(id: UUID(), date: day(2027, 5, 1), mode: "lawn", spot: "", headline: "", analysis: nil, photo: nil, answer: "dry")]
        let back = try Backup.decode(Backup.encoder.encode(backup))
        XCTAssertEqual(back.feedPacks, backup.feedPacks)
        XCTAssertEqual(back.checks.first?.answer, "dry")
        XCTAssertEqual(Backup.merged(own: ["area": "150"], backup: ["area": "420"], isFresh: true)["area"], "420")
        XCTAssertEqual(Backup.merged(own: ["area": "150"], backup: ["area": "420"], isFresh: false)["area"], "150")
    }
}

/// Immer dieselbe Zufallsfolge, damit ein Fehler wiederholbar ist.
struct SeededRandom: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

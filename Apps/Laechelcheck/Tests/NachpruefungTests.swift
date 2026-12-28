import XCTest
import SwiftData
import PhotoCore
@testable import Laechelcheck

/// Punkte der Nachprüfung vom Dezember 2026. Jeder Test scheitert am Stand davor.
final class NachpruefungTests: XCTestCase {
    /// Merkt sich, was wirklich geplant wäre.
    private final class Desk: @unchecked Sendable {
        var pending: [String: Date] = [:]
        var bodies: [String: String] = [:]
        var isAllowed = true
        var asked = 0

        var desk: ReminderDesk {
            ReminderDesk(ask: { self.asked += 1; return self.isAllowed }, isAllowed: { self.isAllowed },
                         add: { id, date, _, body in self.pending[id] = date; self.bodies[id] = body },
                         cancel: { ids in ids.forEach { self.pending[$0] = nil } }, isDenied: { !self.isAllowed })
        }
    }

    private var desk = Desk()
    private var savedAnswers = OnboardingAnswers()

    override func setUp() {
        super.setUp()
        desk = Desk()
        ReminderDesk.current = desk.desk
        savedAnswers = OnboardingStore.load()
        resetPlans()
        answer(birthYear: 1992)
    }

    override func tearDown() {
        resetPlans()
        OnboardingStore.save(savedAnswers)
        ReminderDesk.current = .live
        super.tearDown()
    }

    private func resetPlans() {
        DentistPlan.reset()
        WhiteningPlan.reset()
        PhotoRhythm.reset()
        WindowReminder.cancel()
        Restorations.reset()
    }

    @discardableResult
    private func answer(birthYear: Int, _ more: [String: String] = [:]) -> OnboardingAnswers {
        let answers = OnboardingAnswers(values: more.merging(["birthYear": "\(birthYear)"]) { $1 })
        OnboardingStore.save(answers)
        return answers
    }

    private func analysis(_ nearest: Int = 9, lighting: String = "daylight") throws -> SmileAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoSmile", withExtension: "json"))
        var result = try JSONDecoder().decode(SmileAnalysis.self, from: Data(contentsOf: url))
        result.shade.nearest = ShadeScale.code(of: nearest)
        result.shade.lighterBound = ShadeScale.code(of: nearest - 1)
        result.shade.darkerBound = ShadeScale.code(of: nearest + 1)
        result.photo.lighting = lighting
        return result
    }

    private let neutral = LightCheck.Result(warmth: 0, cast: .neutral)

    private func check(_ stage: Int, _ date: Date, lighting: String = "daylight") throws -> SmileCheck {
        SmileCheck(analysis: try analysis(stage, lighting: lighting), photo: nil, date: date, light: neutral)
    }

    private var containers: [ModelContainer] = []

    private func makeContext() throws -> ModelContext {
        let container = try ModelContainer(for: SmileCheck.self, StainEntry.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        containers.append(container)
        return ModelContext(container)
    }

    // MARK: N1

    private struct Dice: RandomNumberGenerator {
        var state: UInt64
        mutating func next() -> UInt64 {
            state &+= 0x9E37_79B9_7F4A_7C15
            var z = state
            z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
            z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
            return z ^ (z >> 31)
        }

        mutating func gauss() -> Double {
            let u = Double.random(in: 1e-9..<1, using: &self), v = Double.random(in: 0..<1, using: &self)
            return (-2 * log(u)).squareRoot() * cos(2 * .pi * v)
        }
    }

    /// Gleiche Zähne, zwei Fotos, Schätzfehler wie angenommen: höchstens 5 von 100 Vergleichen melden fälschlich eine Veränderung.
    func testFalseAlarmsStayBelowFivePercent() {
        var dice = Dice(state: 7)
        func reading(_ truth: Double, _ quality: Comparability) -> ShadeReading {
            let stage = min(16, max(1, Int((truth + dice.gauss() * ShadeUncertainty.perPhoto(quality)).rounded())))
            let width = quality == .good ? Int.random(in: 1...2, using: &dice) : Int.random(in: 3...4, using: &dice)
            return ShadeReading(stage: stage, range: max(1, stage - width)...min(16, stage + width), quality: quality)
        }
        func isChange(_ trend: ShadeTrend) -> Bool {
            switch trend {
            case .brighter, .darker: return true
            case .withinNoise, .notComparable: return false
            }
        }
        for quality in [Comparability.good, .fair] {
            let alarms = (0..<20_000).filter { _ in isChange(.between(reading(9, quality), reading(9, quality))) }.count
            XCTAssertLessThan(alarms, 1_000, quality.rawValue)
        }
    }

    // MARK: N3

    func testExampleOnlyForScreenshots() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "laechelcheck.test"))
        defaults.removePersistentDomain(forName: "laechelcheck.test")
        XCTAssertNil(ScreenshotSupport.demoData(defaults), "ohne KI-Adresse darf kein Beispiel als Ergebnis erscheinen")
        XCTAssertFalse(ScreenshotSupport.canScan(isConfigured: false, defaults))
        XCTAssertTrue(ScreenshotSupport.canScan(isConfigured: true, defaults))
        defaults.set(true, forKey: "shotScan")
        XCTAssertNotNil(ScreenshotSupport.demoData(defaults))
        defaults.removePersistentDomain(forName: "laechelcheck.test")
    }

    // MARK: N4

    private var berlin: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }

    private func day(_ day: Int, _ month: Int, _ hour: Int = 12) -> Date {
        berlin.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour))!
    }

    func testPhotoRemindersFollowTheRhythm() {
        let dates = PhotoRhythm.reminderDates(last: day(1, 9), hasPhotos: true, days: 7, now: day(3, 9), calendar: berlin)
        XCTAssertEqual(dates.first, day(8, 9, 10))
        XCTAssertEqual(dates.count, PhotoRhythm.ahead)
        XCTAssertEqual(dates[1], day(15, 9, 10))
        // Längst fällig: morgen, nicht nie.
        XCTAssertEqual(PhotoRhythm.reminderDates(last: day(1, 8), hasPhotos: true, days: 7, now: day(3, 9), calendar: berlin).first, day(4, 9, 10))
        // Heute fällig, 10 Uhr ist vorbei.
        XCTAssertEqual(PhotoRhythm.reminderDates(last: day(27, 8), hasPhotos: true, days: 7, now: day(3, 9), calendar: berlin).first, day(4, 9, 10))
        // Nur Fotos, die nicht zählen: morgen. Gar keine Fotos: nichts.
        XCTAssertEqual(PhotoRhythm.reminderDates(last: nil, hasPhotos: true, days: 28, now: day(3, 9), calendar: berlin).first, day(4, 9, 10))
        XCTAssertTrue(PhotoRhythm.reminderDates(last: nil, hasPhotos: false, days: 7, now: day(3, 9), calendar: berlin).isEmpty)
        // Am Tag von „Jetzt ans Fenster“ kommt keine zweite Mitteilung.
        let window = PhotoRhythm.reminderDates(last: nil, hasPhotos: true, days: 7, window: day(4, 9, 10), now: day(3, 9), calendar: berlin)
        XCTAssertEqual(window.first, day(11, 9, 10))
    }

    /// Ein Foto, das nicht zählt, verschiebt den Termin nicht; Löschen und Takt planen neu.
    @MainActor
    func testRemindersFollowTheStoredPhotos() async throws {
        let context = try makeContext()
        let calendar = Calendar.current
        let good = try check(9, try XCTUnwrap(calendar.date(byAdding: .day, value: -3, to: .now)))
        let lamp = try check(9, .now, lighting: "too_warm")
        context.insert(good)
        context.insert(lamp)
        PhotoRhythm.choose(7)
        await PhotoRhythm.replan(context).value
        let first = try XCTUnwrap(desk.pending[PhotoRhythm.reminderID])
        XCTAssertEqual(calendar.dateComponents([.day], from: calendar.startOfDay(for: good.date), to: calendar.startOfDay(for: first)).day, 7)
        XCTAssertEqual(desk.asked, 0, "ohne Anlass keine Nachfrage")

        PhotoRhythm.choose(28)
        await PhotoRhythm.replan(context).value
        let later = try XCTUnwrap(desk.pending[PhotoRhythm.reminderID])
        XCTAssertEqual(calendar.dateComponents([.day], from: calendar.startOfDay(for: good.date), to: calendar.startOfDay(for: later)).day, 28)

        context.delete(good)
        context.delete(lamp)
        await PhotoRhythm.replan(context).value
        XCTAssertTrue(PhotoRhythm.reminderIDs.allSatisfy { desk.pending[$0] == nil })
    }

    func testDentistEstimateIsMarkedAndReallyPlanned() async throws {
        DentistPlan.seedFromAnswers(answer(birthYear: 1992, ["dentist": "recent"]))
        XCTAssertTrue(DentistPlan.isEstimate)
        let due = try XCTUnwrap(DentistPlan.upcoming)
        XCTAssertEqual(DentistPlan.monthText(due, isEstimate: true), T("dentist.approx", DentistPlan.monthText(due, isEstimate: false)))
        let isPlanned = await DentistPlan.scheduleReminder(asks: true)
        XCTAssertTrue(isPlanned)
        let date = try XCTUnwrap(desk.pending[DentistPlan.reminderID])
        XCTAssertTrue(Calendar.current.isDate(date, inSameDayAs: due))
        XCTAssertEqual(desk.bodies[DentistPlan.reminderID], T("reminder.dentist.body.approx"))

        desk.isAllowed = false
        let isDenied = await !DentistPlan.scheduleReminder(asks: true)
        XCTAssertTrue(isDenied, "abgelehnt: Die Seite muss es sagen können")
    }

    /// Schon fällig: morgen einmal, danach nicht jeden Tag neu.
    func testOverdueDentistRemindsOnce() {
        let due = day(1, 8), now = day(3, 9)
        let first = DentistPlan.reminderDate(due: due, planned: nil, now: now, calendar: berlin)
        XCTAssertEqual(first, day(4, 9, 10))
        XCTAssertEqual(DentistPlan.reminderDate(due: due, planned: (due, day(4, 9, 10)), now: now, calendar: berlin), day(4, 9, 10))
        XCTAssertNil(DentistPlan.reminderDate(due: due, planned: (due, day(4, 9, 10)), now: day(5, 9), calendar: berlin))
        XCTAssertEqual(DentistPlan.reminderDate(due: day(1, 10), planned: (due, day(4, 9, 10)), now: day(5, 9), calendar: berlin), day(1, 10, 10))
    }

    // MARK: N5

    func testNoWhiteningBelowEighteen() throws {
        let year = Calendar.current.component(.year, from: .now)
        let question = try XCTUnwrap(AppRecipe.questions.first { $0.id == "whitening" })
        let ids = AppRecipe.questions.map(\.id)
        XCTAssertLessThan(try XCTUnwrap(ids.firstIndex(of: "birthYear")), try XCTUnwrap(ids.firstIndex(of: "whitening")))
        // 18 im laufenden Jahr heißt: vielleicht noch 17.
        for age in [16, 17, 18] {
            let answers = answer(birthYear: year - age, ["whitening": "home_kit"])
            XCTAssertFalse(question.isVisible(answers), "\(age)")
            WhiteningPlan.seedFromAnswers(answers)
            UserDefaults.standard.set("home_kit", forKey: WhiteningPlan.methodKey)
            XCTAssertEqual(WhiteningPlan.method, .none, "\(age)")
            XCTAssertNil(WhiteningPlan.start)
        }
        XCTAssertFalse(Adult.isAdult(OnboardingAnswers()), "unbekannt gilt nicht als volljährig")
        let adult = answer(birthYear: year - 19, ["whitening": "home_kit"])
        XCTAssertTrue(question.isVisible(adult))
        WhiteningPlan.seedFromAnswers(adult)
        XCTAssertEqual(WhiteningPlan.method, .homeKit)
    }

    // MARK: N6

    func testPrivacyFileNamesReasonsAndData() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let file = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let apis = try XCTUnwrap(file["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let reasons = apis.flatMap { $0["NSPrivacyAccessedAPITypeReasons"] as? [String] ?? [] }
        XCTAssertEqual(Set(reasons), ["CA92.1", "C617.1"])
        let data = try XCTUnwrap(file["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        XCTAssertEqual(Set(data.compactMap { $0["NSPrivacyCollectedDataType"] as? String }),
                       ["NSPrivacyCollectedDataTypePhotosorVideos", "NSPrivacyCollectedDataTypeDeviceID", "NSPrivacyCollectedDataTypeOtherUserContent"])
        for entry in data {
            XCTAssertEqual(entry["NSPrivacyCollectedDataTypeLinked"] as? Bool, false)
            XCTAssertEqual(entry["NSPrivacyCollectedDataTypeTracking"] as? Bool, false)
        }
    }

    // MARK: N7

    func testEightLanguagesAreComplete() throws {
        func table(_ language: String) throws -> [String: String] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: language), language)
            return try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
        }
        let german = try table("de")
        for language in ["en", "fr", "es", "it", "pt", "nl", "pl"] {
            let other = try table(language)
            XCTAssertEqual(Set(other.keys), Set(german.keys), language)
            XCTAssertNotEqual(other["whitening.care"], german["whitening.care"], language)
            XCTAssertNotNil(Bundle.main.path(forResource: "InfoPlist", ofType: "strings", inDirectory: nil, forLocalization: language), language)
        }
    }

    // MARK: K1, K6, K7, K8, K5

    /// In Kairo beginnt der 30. April 2027 erst um 1 Uhr. Das Foto von diesem Tag liegt eine Woche später trotzdem acht Tage breit.
    func testDaysCountAcrossMidnightClockChange() throws {
        var cairo = Calendar(identifier: .gregorian)
        cairo.timeZone = try XCTUnwrap(TimeZone(identifier: "Africa/Cairo"))
        let photo = try XCTUnwrap(cairo.date(from: DateComponents(year: 2027, month: 4, day: 30, hour: 12)))
        let now = try XCTUnwrap(cairo.date(from: DateComponents(year: 2027, month: 5, day: 7, hour: 10)))
        XCTAssertEqual(DiaryPhotos.dayCount(since: photo, now: now, calendar: cairo), 8)
    }

    func testBalanceStartsWithTheLastPhotoBeforeWhitening() throws {
        let start = Date(timeIntervalSince1970: 1_765_000_000)
        func at(_ days: Double) -> Date { start.addingTimeInterval(days * 86_400) }
        let old = try check(14, at(-30)), before = try check(12, at(-1)), week = try check(9, at(7)), newest = try check(7, at(20))
        let pair = try XCTUnwrap(WhiteningPlan.pair(checks: [newest, week, before, old], since: start))
        XCTAssertEqual(pair.first.id, before.id)
        XCTAssertEqual(pair.last.id, newest.id)
        XCTAssertEqual(WhiteningPlan.balance(checks: [newest, week, before, old], since: start), .brighter(5))
        XCTAssertNil(WhiteningPlan.pair(checks: [before, old], since: start), "ohne Foto seit dem Beginn keine Bilanz")
    }

    func testNewAnswersReplaceOldOnes() throws {
        WhiteningPlan.seedFromAnswers(answer(birthYear: 1992, ["whitening": "none"]))
        DentistPlan.seedFromAnswers(answer(birthYear: 1992, ["dentist": "unknown"]))
        XCTAssertNil(DentistPlan.lastVisit)
        let begin = Date.now.addingTimeInterval(-20 * 86_400)
        WhiteningPlan.seedFromAnswers(answer(birthYear: 1992, ["whitening": "dentist_home"]), now: begin)
        XCTAssertEqual(WhiteningPlan.method, .dentistHome)
        WhiteningPlan.seedFromAnswers(answer(birthYear: 1992, ["whitening": "dentist_home"]))
        XCTAssertEqual(WhiteningPlan.start, begin, "dieselbe Methode behält ihren Beginn")
        DentistPlan.seedFromAnswers(answer(birthYear: 1992, ["dentist": "longer"]))
        XCTAssertEqual(DentistPlan.answer(for: try XCTUnwrap(DentistPlan.lastVisit)), "longer")
        // Selbst eingetragen und passend zur Antwort: bleibt.
        let exact = Date.now.addingTimeInterval(-40 * 86_400)
        DentistPlan.lastVisit = exact
        DentistPlan.isEstimate = false
        DentistPlan.seedFromAnswers(answer(birthYear: 1992, ["dentist": "recent"]))
        XCTAssertEqual(DentistPlan.lastVisit, exact)
        XCTAssertFalse(DentistPlan.isEstimate)
        // Selbst gewählter Takt bleibt, der vorgeschlagene richtet sich nach der Aufhellung.
        PhotoRhythm.applyDefault(for: .none)
        XCTAssertEqual(PhotoRhythm.intervalDays, 28)
        PhotoRhythm.choose(14)
        PhotoRhythm.applyDefault(for: .dentistHome)
        XCTAssertEqual(PhotoRhythm.intervalDays, 14)
    }

    @MainActor
    func testSamePhotoIsSavedOnce() throws {
        let context = try makeContext()
        let capture = UUID()
        let first = SmileSaver.save(try analysis(9), photo: nil, light: neutral, captureID: capture, in: context)
        let second = SmileSaver.save(try analysis(7), photo: nil, light: neutral, captureID: capture, in: context)
        XCTAssertEqual(first, second)
        let saved = try context.fetch(FetchDescriptor<SmileCheck>())
        XCTAssertEqual(saved.map(\.stage), [7])
        _ = SmileSaver.save(try analysis(7), photo: nil, light: neutral, captureID: UUID(), in: context)
        XCTAssertEqual(try context.fetch(FetchDescriptor<SmileCheck>()).count, 2)
    }

    func testRestorationNoteIsRemembered() {
        XCTAssertEqual(Restorations.line, T("whitening.restorations"))
        Restorations.note = " Krone oben links "
        XCTAssertEqual(Restorations.note, "Krone oben links")
        XCTAssertTrue(Restorations.line.contains("Krone oben links"))
        Restorations.reset()
        XCTAssertEqual(Restorations.note, "")
    }

    /// Die Hinweise vor dem Aufhellen und der Satz zum Rauchen (deutscher Text).
    func testSafetyTextsNameTheImportantPoints() throws {
        let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: "de"))
        let texts = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
        for word in ["Schwangerschaft", "Stillzeit", "länger", "Schmerzen"] { XCTAssertTrue(texts["whitening.care"]?.contains(word) == true, word) }
        XCTAssertTrue(texts["stain.smoking.tip"]?.contains("aufzuhören") == true)
        for word in ["Sprache", "Land", "zufällige Kennung", "Ergänzen"] { XCTAssertTrue(texts["kt.consent.send.detail"]?.contains(word) == true, word) }
    }

    // MARK: Zweite Runde, M1

    /// Weißes Blatt im Tageslicht vor einer Wand: neutral oder „nicht gemessen“, nie „gelb statt weiß“.
    /// Je sechs Abstände zwischen Wange und Blatt vor cremefarbener und hellcremefarbener Wand sind die zwölf Fälle der Nachprüfung.
    func testWallIsNeverTheYellowPaper() {
        for (name, wall) in [("creme", SelfieGrid.cream), ("hellcreme", SelfieGrid.lightCream), ("grau", SelfieGrid.grey),
                             ("blau", SelfieGrid.blue), ("weiß", SelfieGrid.white)] {
            for start in [0.62, 0.66, 0.70, 0.74, 0.78, 0.82] {
                XCTAssertEqual(SelfieGrid(wall: wall, sheet: start...0.99).cast, .neutral, "\(name), Blatt ab \(start)")
            }
            for start in [0.90, 0.94, 0.97] {
                let cast = SelfieGrid(wall: wall, sheet: start...1).cast
                XCTAssertTrue(cast == nil || cast == .neutral, "\(name), Blatt halb im Bild ab \(start)")
            }
            let none = SelfieGrid(wall: wall, paper: nil).cast
            XCTAssertTrue(none == nil || none == .neutral, "\(name), kein Blatt")
        }
        XCTAssertNil(SelfieGrid(wall: SelfieGrid.cream, paper: nil).cast, "die Wand allein ist kein Blatt")
        XCTAssertNil(SelfieGrid(wall: SelfieGrid.cream, paper: (1, 1, 1)).cast, "überbelichtetes Blatt vor Creme: unklar")
        XCTAssertNil(SelfieGrid(wall: SelfieGrid.cream, paper: (0.68, 0.68, 0.68)).cast, "Blatt im Schatten vor Creme: unklar")
    }

    /// Eine echte Lampe wird weiter erkannt, wenn das Blatt eindeutig ist.
    func testYellowPaperIsStillFound() {
        for wall in [SelfieGrid.dark, SelfieGrid.grey] {
            XCTAssertEqual(SelfieGrid(wall: wall, light: SelfieGrid.lamp).cast, .warm)
        }
        // Fenster auf Mundhöhe hinter gelbem Blatt: Widerspruch, also keine Aussage und höchstens „mittel“.
        XCTAssertNil(SelfieGrid(wall: SelfieGrid.dark, light: SelfieGrid.lamp, window: 0...0.2).cast)
        // Neutrales Blatt vor Fenster bleibt neutral.
        XCTAssertEqual(SelfieGrid(wall: SelfieGrid.dark, sheet: 0.64...0.84, window: 0.86...1).cast, .neutral)
    }

    // MARK: M2

    /// Acht Wochen lang jeden Tag neu gestartet: Die Erinnerung kommt im Takt, egal wann die App aufgeht.
    func testWeeklyReminderSurvivesDailyRestarts() async {
        let calendar = Calendar.current
        let begin = calendar.date(from: DateComponents(year: 2026, month: 3, day: 10))!
        for hour in [0, 8, 9, 10, 12, 23] {
            for age in [nil, 0, 3, 9, 40] as [Int?] {
                PhotoRhythm.reset()
                desk.pending = [:]
                PhotoRhythm.choose(7)
                let last = age.map { calendar.date(byAdding: .day, value: -$0, to: calendar.date(byAdding: .hour, value: -1, to: begin)!)! }
                var came: [Date] = []
                for day in 0..<56 {
                    let start = calendar.date(byAdding: .day, value: day, to: begin)!
                    let now = calendar.date(bySettingHour: hour, minute: 30, second: 0, of: start)!
                    came += deliver(until: now)
                    await PhotoRhythm.schedule(last: last, hasPhotos: true, asks: false, now: now)
                }
                came += deliver(until: calendar.date(byAdding: .day, value: 56, to: begin)!)
                let label = "Start \(hour) Uhr, letztes Foto vor \(age.map(String.init) ?? "–") Tagen"
                XCTAssertTrue((7...8).contains(came.count), "\(label): \(came.count) Mitteilungen")
                for (one, next) in zip(came, came.dropFirst()) {
                    XCTAssertEqual(calendar.dateComponents([.day], from: calendar.startOfDay(for: one), to: calendar.startOfDay(for: next)).day, 7, label)
                }
            }
        }
    }

    /// Was bis `now` fällig war, ist gekommen.
    private func deliver(until now: Date) -> [Date] {
        let due = desk.pending.filter { $0.value <= now }
        due.keys.forEach { desk.pending[$0] = nil }
        return due.values.sorted()
    }

    /// Ein neues zählendes Foto beginnt die Reihe neu, ein nicht zählendes nicht.
    func testNewPhotoStartsANewSeries() {
        let old = PhotoRhythm.series(last: day(1, 8), days: 7, now: day(3, 9), calendar: berlin)
        XCTAssertEqual(old.start, day(4, 9, 10), "überfällig: einmal nachgeholt")
        XCTAssertEqual(PhotoRhythm.series(last: day(1, 8), days: 7, planned: old, now: day(6, 9), calendar: berlin), old)
        XCTAssertEqual(PhotoRhythm.series(last: day(6, 9), days: 7, planned: old, now: day(6, 9), calendar: berlin).start, day(13, 9, 10))
    }

    // MARK: M3

    /// Die gezeigten Stufen sind die an den Bildern gemessenen: mittlere Schneidezähne im Verhältnis zum Blatt, gegen die Farbleiste.
    @MainActor
    func testDemoStagesAreMeasured() throws {
        let teeth: [Sample: (x: ClosedRange<Double>, y: ClosedRange<Double>)] = [
            .first: (0.547...0.686, 0.463...0.566), .second: (0.55...0.693, 0.459...0.573), .lamplit: (0.547...0.70, 0.427...0.549),
            .fourth: (0.561...0.707, 0.439...0.556), .today: (0.561...0.71, 0.434...0.549)
        ]
        func measured(_ sample: Sample) throws -> Double {
            let grid = try XCTUnwrap(ColorGrid(try XCTUnwrap(sample.picture).image)), spot = try XCTUnwrap(teeth[sample])
            return ToothMeter.stage(grid, x: spot.x, y: spot.y)
        }
        let checks = DemoSeries.checks { _ in .now }
        for (item, check) in zip(DemoSeries.items, checks) {
            XCTAssertEqual(Double(check.stage), try measured(item.sample), accuracy: 0.8, item.sample.rawValue)
        }
        // Das Ergebnis-Beispiel gehört zum neuesten Bild, das Lampen-Beispiel zum Lampenbild.
        XCTAssertEqual(try analysisFile("DemoSmile").stage, checks[4].stage)
        XCTAssertEqual(try analysisFile("DemoSmileLamp").stage, checks[2].stage)
    }

    private func analysisFile(_ name: String) throws -> SmileAnalysis {
        try JSONDecoder().decode(SmileAnalysis.self, from: Data(contentsOf: try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "json"))))
    }

    // MARK: M4 und die offenen Hinweise

    func testLimitsAreNamedInEveryLanguage() throws {
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: language))
            let texts = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
            for key in ["paywall.limits", "whitening.care", "whitening.minor.detail", "source.trend.mean", "cond.cast.none"] {
                XCTAssertFalse(texts[key]?.isEmpty ?? true, "\(language): \(key)")
            }
        }
    }

    func testCareShowsWhereWhiteningIsMeant() throws {
        let year = Calendar.current.component(.year, from: .now)
        XCTAssertTrue(WhiteningPlan.needsCare(answer(birthYear: 1992, ["whitening": "home_kit"])))
        XCTAssertTrue(WhiteningPlan.needsCare(answer(birthYear: 1992, ["goal": "whitening", "whitening": "none"])))
        XCTAssertFalse(WhiteningPlan.needsCare(answer(birthYear: 1992, ["goal": "care", "whitening": "none"])))
        // Unter 18 sagt der Fragebogen gleich nach dem Geburtsjahr, dass das Ziel wegfällt.
        let minor = answer(birthYear: year - 17, ["goal": "whitening"])
        XCTAssertFalse(WhiteningPlan.needsCare(minor))
        let ids = AppRecipe.questions.map(\.id)
        XCTAssertEqual(try XCTUnwrap(ids.firstIndex(of: "minor")), try XCTUnwrap(ids.firstIndex(of: "birthYear")) + 1)
        let page = try XCTUnwrap(AppRecipe.questions.first { $0.id == "minor" })
        XCTAssertTrue(page.isVisible(minor))
        XCTAssertFalse(page.isVisible(answer(birthYear: 1992, ["goal": "whitening"])))
        XCTAssertFalse(page.isVisible(answer(birthYear: year - 17, ["goal": "care"])))
        XCTAssertFalse(page.isVisible(OnboardingAnswers(values: ["goal": "whitening"])), "vor dem Geburtsjahr")
    }

    /// Eine andere Methode bekommt nicht die Zeit der alten gutgeschrieben, außer der Nutzer will es so.
    func testNewMethodStartsItsOwnTime() {
        let begin = Date.now.addingTimeInterval(-30 * 86_400), today = Date.now
        WhiteningPlan.choose(.homeKit, now: begin)
        WhiteningPlan.choose(.inOffice, keepsStart: true, now: today)
        XCTAssertEqual(WhiteningPlan.start, begin)
        WhiteningPlan.choose(.toothpaste, now: today)
        XCTAssertEqual(WhiteningPlan.start, today)
    }

    // MARK: Vergleich aus je zwei Fotos

    func testMeansOfTwoDecideFromFourPhotos() {
        func good(_ stages: [Int]) -> [ShadeReading] { stages.map { ShadeReading(stage: $0, range: max($0 - 1, 1)...min($0 + 1, 16), quality: .good) } }
        XCTAssertNil(ShadeTrend.overall(good([9])))
        XCTAssertEqual(ShadeTrend.overall(good([9, 8, 5])), .brighter(4), "unter vier Fotos: erstes gegen neuestes")
        XCTAssertEqual(ShadeTrend.overall(good([9, 8, 5, 5])), .brighter(3), "3,5 Stufen, genannt werden nur volle")
        XCTAssertEqual(ShadeTrend.overall(good([9, 8, 5, 6])), .withinNoise(-3))
        XCTAssertEqual(ShadeTrend.overall(good([12, 7, 7, 7, 7])), .withinNoise(-3), "ein Ausreißer am Anfang reicht nicht")
        XCTAssertEqual(ShadeTrend.overall(good([5, 5, 9, 9])), .darker(4))
        var fair = good([9, 9, 5, 5])
        fair[1].quality = .fair
        XCTAssertEqual(ShadeTrend.overall(fair), .withinNoise(-4), "ein mittleres Foto: erst ab 5")
        fair[2].stage = 4
        fair[3].stage = 4
        XCTAssertEqual(ShadeTrend.overall(fair), .brighter(5))
    }

    /// Acht Wochen, gleich gebliebene Zähne: In der letzten Woche melden höchstens 5 von 100 Reihen fälschlich eine Veränderung.
    func testFalseAlarmsOfTheWholeSeries() {
        var dice = Dice(state: 11)
        for (quality, share) in [(Comparability.good, 0.02), (.fair, 0.05)] {
            let alarms = (0..<10_000).filter { _ in
                let series = (0..<9).map { _ -> ShadeReading in
                    let stage = min(16, max(1, Int((9 + dice.gauss() * ShadeUncertainty.perPhoto(quality)).rounded())))
                    return ShadeReading(stage: stage, range: stage...stage, quality: quality)
                }
                if case .withinNoise? = ShadeTrend.overall(series) { return false }
                return true
            }.count
            XCTAssertLessThan(Double(alarms) / 10_000, share, quality.rawValue)
        }
    }
}

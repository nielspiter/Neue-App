import XCTest
import SwiftData
import PhotoCore
@testable import Rasenrat

/// Neue Gestaltung der Startseite (`LookVariant.bold`): Schalter, Reihenfolge, Sperren, ein fetter Hinweis, Schilder im Foto, Winterruhe und der Weg zurück.
@MainActor
final class MowPageTests: XCTestCase {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        return calendar
    }()

    override func setUp() {
        super.setUp()
        FeedPacks.reset()
    }

    override func tearDown() async throws {
        FeedPacks.reset()
        UndoCenter.shared.clear()
    }

    private func day(_ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: 2027, month: month, day: day, hour: 12)) ?? .distantPast
    }

    private func analysis(_ kinds: [String], toxic: Bool = false) -> LawnAnalysis {
        let good = Trait(level: .good, reason: ""), weak = Trait(level: .weak, reason: "")
        let weeds = toxic ? [Weed(name: "Ranunculus repens", botanical: "Ranunculus repens", confidence: "sure", spread: "single", indicator: "",
                                  solutions: [], toxic: "yes")] : []
        return LawnAnalysis(isLawn: true, view: "spot", photoQuality: "good", rejectReason: "none", headline: "Satz",
                            traits: LawnTraits(density: weak, color: good, moss: good, weeds: good), shareAffected: "small",
                            problems: kinds.map { LawnProblem(kind: $0, severity: "medium", title: "Satz", causes: []) },
                            weeds: weeds, notFromPhoto: [], note: "", marks: nil)
    }

    private func book(_ found: LawnAnalysis? = nil, marks: [CareMark] = [], entries: [DiaryEntry] = [], now: Date) -> LawnBook {
        let checks = [found].compactMap { $0 }.map { analysis -> LawnCheck in
            let check = LawnCheck(analysis: analysis, mode: .lawn, spot: "", photo: nil)
            check.date = now
            return check
        }
        return LawnBook(checks: checks, marks: marks, entries: entries, profile: LawnProfile(answers: OnboardingAnswers(values: ["sun": "sunny"])),
                        now: now, southern: false, calendar: calendar)
    }

    // MARK: Schalter

    func testOldLookStaysTheDefaultAndTheStoreNeverShowsTheNewOne() {
        XCTAssertEqual(LookVariant.shown("", testBuild: true), .classic)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic)
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: true, enabled: false), "zweite Sperre")
    }

    func testDeletingEverythingResetsTheLook() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "MowPageTests"))
        defer { defaults.removePersistentDomain(forName: "MowPageTests") }
        defaults.set("bold", forKey: LookVariant.storageKey)
        LookVariant.reset(defaults)
        XCTAssertNil(defaults.object(forKey: LookVariant.storageKey))
    }

    // MARK: Aufbau

    /// Erst das Moos, dann das Nachsäen mit Menge; gezählt wird wie im Kalender.
    func testMossComesFirstAndTheAmountStandsInOneLine() throws {
        let book = book(analysis(["moss", "bare_patches"]), now: day(9, 10))
        let page = MowPage.make(book, wholeLawn: false)
        XCTAssertEqual(page.step?.prep, "advice.rake")
        XCTAssertEqual(page.current?.title, T("advice.rake.now"))
        XCTAssertNil(page.current?.line)
        XCTAssertTrue(page.canFinish)
        XCTAssertTrue(page.showsPhoto)
        let seeding = try XCTUnwrap(page.open.first)
        XCTAssertEqual(seeding.taskID, "overseed")
        let task = try XCTUnwrap(book.agenda.now), plan = try XCTUnwrap(book.plan(task, wholeLawn: false))
        let area = T("home.onArea", Int(plan.area)).replacingOccurrences(of: " m²", with: "\u{00A0}m²")
        XCTAssertTrue(seeding.line?.hasSuffix(area) ?? false, seeding.line ?? "")
        XCTAssertEqual(page.total, book.monthSteps(9, year: 2027, wholeLawn: false).count)
        XCTAssertEqual(Set(page.open.map(\.id)).count, page.open.count)
    }

    /// Ort, Arbeit danach, Menge und Bedingung in einem kurzen Text, in dieser Reihenfolge.
    func testLeadNamesPlaceNextWorkAmountAndCondition() throws {
        let next = MowPage.Row(id: "a", taskID: "overseed", title: "Danach Nachsäen", line: "200 g auf 10 m²", hint: "Nur bei Sonne")
        XCTAssertEqual(MowText.follow(next), "Danach Nachsäen, 200\u{00A0}g auf 10\u{00A0}m². Nur bei Sonne.")
        let blocked = MowPage.Row(id: "b", taskID: "feed_autumn", title: "Danach Herbstdünger", line: "Erst wässern.", hint: nil)
        XCTAssertEqual(MowText.follow(blocked), "Danach Herbstdünger. Erst wässern.")
        XCTAssertEqual(MowText.sentences([nil, "", "Am Zaun"]), "Am Zaun.")
        let page = MowPage.make(book(analysis(["moss", "bare_patches", "too_much_shade"]), now: day(9, 10)), wholeLawn: false)
        let follow = try XCTUnwrap(page.follow)
        XCTAssertTrue(page.joinsFollow)
        XCTAssertEqual(page.lead(place: "Am Zaun"), "Am Zaun. " + MowText.follow(follow))
        if let hint = follow.hint { XCTAssertTrue(page.lead(place: nil).contains(hint), "Die Bedingung bleibt sichtbar") }
    }

    /// Eine Giftwarnung zur jetzigen Arbeit steht vor der nächsten Arbeit.
    func testWarningStandsBeforeTheNextWork() {
        for month in 3...10 {
            let page = MowPage.make(book(analysis(["weeds"], toxic: true), now: day(month, 10)), wholeLawn: false)
            guard page.current?.isAlarm == true else { continue }
            XCTAssertFalse(page.joinsFollow, "\(month)")
        }
    }

    func testEveryCurrentWorkHasItsOwnSentence() {
        for key in ["advice.rake.now", "advice.loosen.now", "advice.overseed.shade.now"] { XCTAssertNotEqual(T(key), key) }
    }

    /// Uhr und weiße Fläche verdecken kein Schild und keine Fundstelle.
    func testLabelsStayClearOfClockAndSheet() {
        let marks = Array(demoMarks.dropFirst()), pill: CGFloat = 34
        let cases: [(frame: CGSize, clock: CGFloat)] = [(CGSize(width: 375, height: 300), 20), (CGSize(width: 393, height: 470), 59),
                                                        (CGSize(width: 440, height: 560), 62)]
        for (frame, clock) in cases {
            let rect = MowMarks.imageRect(CGSize(width: 1024, height: 1024), in: frame, marks: marks, pill: pill, top: clock, bottom: 28)
            XCTAssertLessThanOrEqual(rect.minY, 0)
            XCTAssertGreaterThanOrEqual(rect.maxY, frame.height - 0.01)
            let tag = CGRect(x: frame.width - 106, y: clock + MowMarks.tagTop, width: 90, height: 30)
            let placed = MowMarks.place(marks, image: rect, in: frame, pill: pill, blocked: [tag], top: clock, bottom: 28) { _ in 96 }
            XCTAssertEqual(placed.count, 2, "\(frame)")
            for item in placed {
                XCTAssertGreaterThanOrEqual(item.frame.minY, clock)
                XCTAssertLessThanOrEqual(item.frame.maxY, frame.height - 28)
                XCTAssertTrue(item.spot.y > clock && item.spot.y < frame.height - 28)
            }
        }
    }

    /// Ohne Fundstellen auf dem Foto steht der Befund im Text. Ausgerechtes Moos verschwindet daraus, der Rest bleibt.
    func testVerdictNamesWhatIsStillOpen() throws {
        var found = analysis(["moss", "bare_patches"])
        found.problems = [LawnProblem(kind: "moss", severity: "medium", title: "Moos", causes: []),
                          LawnProblem(kind: "bare_patches", severity: "medium", title: "Kahle Stellen", causes: [])]
        let before = MowPage.make(book(found, now: day(9, 10)), wholeLawn: false)
        XCTAssertEqual(before.verdict(found), LawnProblem.list(found.problems))
        let step = try XCTUnwrap(before.step)
        let mark = CareMark(key: MowFinish.key(step, month: 9, year: 2027), date: day(9, 11))
        let after = MowPage.make(book(found, marks: [mark], now: day(9, 10)), wholeLawn: false)
        XCTAssertNil(after.step?.prep)
        XCTAssertEqual(after.verdict(found), "Kahle Stellen")
        XCTAssertNil(after.verdict(analysis([])), "Ohne Problem steht unter der Arbeit kein Befund")
    }

    func testPhotoIsLeftOutWhenItBelongsToOtherWork() {
        XCTAssertFalse(MowPage.make(book(now: day(9, 10)), wholeLawn: false).showsPhoto, "Ohne Befund kein Foto")
    }

    /// Gift steht rot, aber nur einmal; die Warnung zum Dünger bleibt im Wortlaut stehen und ist nie rot.
    func testOnlyOneAlarmAndTheFeedWarningStays() {
        let page = MowPage.make(book(analysis(["weeds"], toxic: true), now: day(9, 10)), wholeLawn: false)
        let rows = [page.current].compactMap { $0 } + page.open
        XCTAssertEqual(rows.filter(\.isAlarm).count, 1)
        XCTAssertTrue(rows.first(where: \.isAlarm)?.notes.first?.contains(T("safety.dig")) ?? false)
        let feeding = rows.filter { $0.taskID == "feed_autumn" }
        XCTAssertFalse(feeding.isEmpty)
        for row in feeding {
            XCTAssertTrue(row.notes.contains(T("safety.pets.short")))
            XCTAssertFalse(row.isAlarm)
            XCTAssertTrue(row.isCalm, "Später ruhig, im gleichen Wortlaut")
        }
        XCTAssertFalse(rows.contains { $0.taskID.hasPrefix("weeds_dig") && $0.isCalm }, "Die Warnung vor einer Pflanze bleibt immer laut")
    }

    /// Was nicht ganz über den Knopf passt, ist nicht zu sehen, bleibt aber für VoiceOver da.
    func testCutLinesAreInvisible() {
        XCTAssertEqual(BarFit.opacity(CGRect(x: 0, y: 500, width: 300, height: 50), edge: 560), 1)
        let cut = BarFit.opacity(CGRect(x: 0, y: 530, width: 300, height: 50), edge: 560)
        XCTAssertGreaterThan(cut, 0)
        XCTAssertLessThan(cut, 0.015)
    }

    func testFeedingWaitsForTheQuestionInsteadOfTheMower() throws {
        // Im April kommt zuerst der erste Schnitt. Er ist abgehakt, also ist der Dünger dran.
        let mowing = try XCTUnwrap(self.book(now: day(4, 14)).tasks.first { $0.id == "first_mow" })
        let mark = CareMark(key: CareCalendar.markKey(mowing, year: 2027, month: 4), date: day(4, 3))
        let book = self.book(marks: [mark], now: day(4, 14))
        XCTAssertEqual(book.agenda.now?.id, FeedSlot.spring.rawValue)
        let task = try XCTUnwrap(book.agenda.now)
        XCTAssertEqual(book.asksPack(task), .spring)
        let page = MowPage.make(book, wholeLawn: false)
        XCTAssertEqual(page.step?.task.id, FeedSlot.spring.rawValue)
        XCTAssertEqual(page.hold, .pack(.spring))
        XCTAssertFalse(page.canFinish)
        XCTAssertNil(page.current?.line, "Vor der Antwort keine Menge")
    }

    func testEmptyMonthHasNothingToMow() {
        let book = book(now: day(8, 11))
        guard book.agenda.now == nil else { return }
        let page = MowPage.make(book, wholeLawn: false)
        XCTAssertNil(page.current)
        XCTAssertFalse(page.canFinish)
    }

    /// Ein Monat mit nur einer Arbeit endet nicht leer: Darunter steht, was der Kalender als Nächstes neu bringt.
    func testNextMonthFillsThePageOnlyWhenNothingElseIsOpen() throws {
        for month in 1...12 {
            let book = book(now: day(month, 11))
            let page = MowPage.make(book, wholeLawn: false)
            guard page.open.isEmpty else {
                XCTAssertNil(page.next, "\(month)")
                continue
            }
            let next = try XCTUnwrap(page.next, "\(month)")
            XCTAssertNotEqual(next.month, month)
            XCTAssertTrue((1...3).contains(next.rows.count))
            let planned = Set(CareCalendar.tasks(in: next.month, of: book.tasks).map(\.id))
            XCTAssertTrue(planned.isSuperset(of: next.rows.map(\.taskID)), "nur Arbeiten aus dem Kalender")
            // Was diesen Monat schon läuft, steht im Ausblick nicht noch einmal.
            let running = Set(CareCalendar.tasks(in: month, of: book.tasks).map { CareCalendar.markKey($0, year: 2027, month: month) })
            for task in book.tasks where next.rows.contains(where: { $0.taskID == task.id }) {
                XCTAssertFalse(running.contains(CareCalendar.markKey(task, year: next.year, month: next.month)), "\(month)")
            }
            for row in next.rows {
                guard FeedSlot(rawValue: row.taskID) != nil, let task = book.tasks.first(where: { $0.id == row.taskID }), book.block(task) == nil else { continue }
                XCTAssertTrue(row.notes.contains(T("safety.pets.short")), "Schutzhinweis auch im Ausblick")
            }
        }
    }

    // MARK: Foto, Schilder, Ruhe

    /// „Danach“ steht nur vor der nächsten Arbeit; die Frist jeder weiteren steht in ihrem Namen.
    func testOnlyTheNextWorkIsCalledNext() {
        for month in 1...12 {
            let book = book(analysis(["moss", "bare_patches"]), now: day(month, 11))
            let page = MowPage.make(book, wholeLawn: false)
            for (index, row) in page.open.enumerated() {
                guard let task = book.tasks.first(where: { $0.id == row.taskID }) else { return XCTFail(row.taskID) }
                let names = [T(task.titleKey), T("advice.overseed.shade"), T("advice.loosen"), T("advice.rake")]
                let isNext = names.contains { row.title == T("home.later", $0) }
                XCTAssertEqual(isNext, index == 0, "\(month) \(row.title)")
                guard index > 0, row.id.hasPrefix("later-"), book.block(task) == nil else { continue }
                guard let end = CareCalendar.windowEnd(task, month: month), end != month else { continue }
                XCTAssertEqual(row.title, T("home.titleUntil", T(task.titleKey), MonthName.inText(end)))
                XCTAssertNil(row.line, "Die Frist steht nicht zweimal da")
            }
        }
    }

    /// Alles gemacht oder Pause: kein Foto als Aufmacher, denn es gibt keine Arbeit, zu der es gehört.
    func testNoWorkShowsNoPhoto() {
        for month in 1...12 {
            let found = analysis(["moss"])
            let all = book(found, now: day(month, 11)).tasks.flatMap { task in
                CareCalendar.tasks(in: month, of: [task]).map { CareMark(key: CareCalendar.markKey($0, year: 2027, month: month), date: day(month, 11)) }
            }
            let page = MowPage.make(book(found, marks: all, now: day(month, 11)), wholeLawn: false)
            XCTAssertNil(page.step, "\(month)")
            XCTAssertTrue(page.isQuiet)
            XCTAssertEqual(page.current != nil, page.isResting, "nur die Winterruhe steht oben, auch wenn sie früher abgehakt wurde")
            XCTAssertFalse(page.showsPhoto)
            XCTAssertTrue(page.open.isEmpty)
        }
    }

    /// Winterruhe ist ein Zustand: nichts abzuhaken, nichts gezählt, im Rasenjahr nie versäumt.
    func testWinterRestHasNothingToTickOff() throws {
        for month in [12, 1] {
            let book = book(analysis(["moss"]), now: day(month, 11))
            let page = MowPage.make(book, wholeLawn: false)
            XCTAssertTrue(page.isResting, "\(month)")
            XCTAssertNil(page.step)
            XCTAssertFalse(page.canFinish)
            XCTAssertEqual(page.total, 0)
            XCTAssertEqual(page.current?.title, T("care.winter_rest.now"))
            XCTAssertEqual(page.current?.hint, T("care.winter_rest.d"))
            XCTAssertNotNil(page.next)
            XCTAssertEqual(book.progress(ticksRest: false), 1)
            XCTAssertEqual(book.shares(ticksRest: false)[month - 1], 1)
            XCTAssertEqual(book.shares(ticksRest: true), book.shares, "Bisher bleibt es beim Abhaken")
        }
        let autumn = book(now: day(9, 10))
        XCTAssertEqual(autumn.shares(ticksRest: false)[11], 0, "Der kommende Dezember sieht nicht gemacht aus")
        XCTAssertFalse(MowPage.make(autumn, wholeLawn: false).isResting)
    }

    /// Danach wird eine Arbeit genannt; eine giftige Pflanze geht dabei vor.
    func testOnlyOneWorkFollowsAndPoisonGoesFirst() {
        for kinds in [["moss", "bare_patches"], ["moss", "bare_patches", "weeds"]] {
            let page = MowPage.make(book(analysis(kinds, toxic: kinds.contains("weeds")), now: day(5, 10)), wholeLawn: false)
            let alarm = ([page.current].compactMap { $0 } + page.open).first(where: \.isAlarm)
            XCTAssertEqual(alarm != nil, kinds.contains("weeds"))
            if let alarm { XCTAssertTrue(page.current == alarm || page.follow == alarm) } else { XCTAssertEqual(page.follow, page.open.first) }
        }
    }

    /// Ohne eigenes Foto steht ein mitgeliefertes da, das zur Arbeit passt; in der Winterruhe keines.
    func testExamplePhotoFitsTheWork() throws {
        XCTAssertEqual(MowExample.photo(task: "overseed"), "demo-verlauf-1", "lückiger Rasen zum Nachsäen")
        XCTAssertEqual(MowExample.photo(task: "weeds_dig_now"), "demo-loewenzahn")
        // Neben dem Namen einer giftigen Pflanze steht nie das Foto einer anderen.
        func weed(_ name: String, _ botanical: String) -> Weed {
            Weed(name: name, botanical: botanical, confidence: "sure", spread: "single", indicator: "", solutions: [], toxic: "yes")
        }
        XCTAssertEqual(MowExample.photo(task: "weeds_dig_now", plant: weed("Ranunculus repens", "Ranunculus repens")), "demo-hahnenfuss")
        XCTAssertEqual(MowExample.photo(task: "weeds_dig_now", plant: weed("Taraxacum officinale", "Taraxacum officinale")), "demo-loewenzahn")
        XCTAssertNil(MowExample.photo(task: "weeds_dig_now", plant: weed("Senecio jacobaea", "Senecio jacobaea")))
        XCTAssertNil(MowExample.photo(task: "first_mow"), "zum Mähen gehört der Mäher")
        for month in 1...12 {
            let page = MowPage.make(book(now: day(month, 11)), wholeLawn: false)
            let name = MowExample.photo(page)
            if page.isResting { XCTAssertNil(name, "\(month)") }
            if let name { XCTAssertNotNil(DemoPhoto.data(name), name) }
        }
    }

    /// Zur Warnung gehört das jüngste eigene Foto genau dieser Pflanze; Fotos ohne sie oder ohne Bild zählen nicht.
    func testWarningShowsItsOwnPlant() throws {
        func check(_ found: LawnAnalysis, _ date: Date, photo: Data?) -> LawnCheck {
            let check = LawnCheck(analysis: found, mode: .weed, spot: "", photo: photo)
            check.date = date
            return check
        }
        let image = Data([1, 2, 3]), toxic = analysis(["weeds"], toxic: true)
        let old = check(toxic, day(8, 1), photo: image), right = check(toxic, day(8, 20), photo: image)
        let other = check(analysis([]), day(9, 5), photo: image), blank = check(toxic, day(9, 8), photo: nil)
        let profile = LawnProfile(answers: OnboardingAnswers(values: ["sun": "sunny"]))
        let book = LawnBook(checks: [old, other, blank, right], marks: [], entries: [], profile: profile, now: day(9, 10), southern: false,
                            calendar: calendar)
        XCTAssertEqual(try XCTUnwrap(book.warnedPlant).warning, .toxic)
        XCTAssertEqual(book.warnedPlantCheck?.id, right.id)
        let none = LawnBook(checks: [other], marks: [], entries: [], profile: profile, now: day(9, 10), southern: false, calendar: calendar)
        XCTAssertNil(none.warnedPlant, "Ohne Fund keine Pflanze")
        XCTAssertNil(none.warnedPlantCheck)
    }

    func testPhotoDayNamesTheYearOnlyWhenItIsAnother() {
        let taken = day(9, 9)
        XCTAssertFalse(MowPhotoDay.title(taken, year: 2027).contains("2027"))
        XCTAssertTrue(MowPhotoDay.title(taken, year: 2028).contains("2027"))
    }

    func testButtonNamesTheWork() throws {
        let step = try XCTUnwrap(MowPage.make(book(analysis(["moss", "bare_patches"]), now: day(9, 10)), wholeLawn: false).step)
        XCTAssertEqual(MowFinish.message(step), T("home.finish", T("advice.rake")))
        XCTAssertTrue(MowFinish.message(step).contains(T("advice.rake")))
    }

    private let demoMarks = [PhotoMark(kind: "shade", x: 0.545, y: 0.5), PhotoMark(kind: "moss", x: 0.245, y: 0.375), PhotoMark(kind: "thin", x: 0.43, y: 0.7)]

    func testLabelsComeOnlyFromTheFinding() {
        var found = analysis(["moss", "bare_patches"])
        XCTAssertTrue(MowMarks.shown(found).isEmpty, "Ohne Fundstellen keine Schilder")
        found.marks = demoMarks + [PhotoMark(kind: "etwas Neues", x: 0.5, y: 0.5)]
        XCTAssertEqual(MowMarks.shown(found).map(\.kind), ["moss", "thin"])
        found.problems.append(LawnProblem(kind: "too_much_shade", severity: "medium", title: "", causes: []))
        XCTAssertEqual(MowMarks.shown(found).map(\.kind), ["shade", "moss", "thin"])
    }

    /// Der Ring liegt auf der Fundstelle, das Schild daneben: Es verdeckt keine Stelle, ragt nicht hinaus und liegt nicht auf „Beispiel“.
    func testLabelsSitOnTheirSpots() {
        let marks = Array(demoMarks.dropFirst()), pill: CGFloat = 34
        for frame in [CGSize(width: 420, height: 440), CGSize(width: 420, height: 345), CGSize(width: 375, height: 285), CGSize(width: 375, height: 226), CGSize(width: 375, height: 205)] {
            for image in [CGSize(width: 1024, height: 1024), CGSize(width: 768, height: 1024)] {
                let rect = MowMarks.imageRect(image, in: frame, marks: marks, pill: pill)
                XCTAssertLessThanOrEqual(rect.minX, 0)
                XCTAssertLessThanOrEqual(rect.minY, 0)
                XCTAssertGreaterThanOrEqual(rect.maxX, frame.width - 0.01)
                XCTAssertGreaterThanOrEqual(rect.maxY, frame.height - 0.01)
                let tag = CGRect(x: frame.width - 102, y: 12, width: 90, height: 30)
                let placed = MowMarks.place(marks, image: rect, in: frame, pill: pill, blocked: [tag]) { _ in 96 }
                for item in placed {
                    XCTAssertFalse(item.frame.intersects(tag))
                    XCTAssertTrue(CGRect(origin: .zero, size: frame).contains(item.frame))
                    XCTAssertEqual(item.spot.x, rect.minX + CGFloat(item.mark.x) * rect.width, accuracy: 0.01)
                    XCTAssertEqual(item.spot.y, rect.minY + CGFloat(item.mark.y) * rect.height, accuracy: 0.01)
                    let radius: CGFloat = MowMarks.ring(pill: pill) / 2
                    for other in placed {
                        let ring = CGRect(x: other.spot.x - radius, y: other.spot.y - radius, width: 2 * radius, height: 2 * radius)
                        XCTAssertFalse(item.frame.intersects(ring), "Das Schild liegt neben jedem Ring")
                    }
                }
                if image.width == image.height { XCTAssertEqual(placed.count, 2, "\(frame)") }
            }
        }
    }

    /// Rechts kein Platz: Das Schild steht links, in einem schmalen Bild unter dem Ring.
    func testLabelMovesWhenThereIsNoRoom() throws {
        func spot(_ x: Double, _ width: CGFloat) throws -> MowMarks.Placed {
            let frame = CGSize(width: width, height: 300)
            let mark = PhotoMark(kind: "moss", x: x, y: 0.4)
            return try XCTUnwrap(MowMarks.place([mark], image: CGRect(origin: .zero, size: frame), in: frame, pill: 34, blocked: []) { _ in 96 }.first)
        }
        let left = try spot(0.8, 375)
        XCTAssertLessThan(left.frame.maxX, left.spot.x)
        let below = try spot(0.5, 200)
        XCTAssertGreaterThan(below.frame.minY, below.spot.y)
    }

    /// Das Foto gibt nach, bevor ein Schutzhinweis unter den Knopf rutscht.
    func testPhotoMakesRoomForTheWork() {
        XCTAssertEqual(MowPhotoHeight.fit(viewport: 690, needed: 290, least: 240, most: 345), 345)
        XCTAssertEqual(MowPhotoHeight.fit(viewport: 510, needed: 300, least: 170, most: 224), 210)
        XCTAssertEqual(MowPhotoHeight.fit(viewport: 510, needed: 480, least: 170, most: 224), 170)
    }

    func testTitleShrinksOnlyForLongWords() {
        XCTAssertEqual(MowTitle.size("Moos", room: 250, base: 34), 34)
        let long = MowTitle.size("Schattenrasennachsaatmischung", room: 250, base: 34)
        XCTAssertLessThan(long, 34)
        XCTAssertGreaterThanOrEqual(long, 20)
    }

    /// Fast passende Überschriften werden etwas kleiner, statt nach zwei Wörtern umzubrechen.
    func testTitlePrefersOneLine() {
        let text = "Jetzt Unkraut ausstechen"
        func width(_ size: CGFloat) -> CGFloat {
            (text as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: size, weight: .semibold)]).width
        }
        let full = width(34)
        XCTAssertEqual(MowTitle.size(text, room: full + 1, base: 34), 34)
        let fitted = MowTitle.size(text, room: full * 0.9, base: 34)
        XCTAssertLessThan(fitted, 34)
        XCTAssertGreaterThanOrEqual(fitted, 28)
        XCTAssertLessThanOrEqual(width(fitted), full * 0.92)
        XCTAssertEqual(MowTitle.size(text, room: full * 0.7, base: 34), 34, "sonst groß in zwei Zeilen")
    }

    // MARK: Der Weg zurück

    func testTakingBackRestoresTheOlderTick() throws {
        let store = try ModelContainer(for: LawnCheck.self, CareMark.self, DiaryEntry.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = store.mainContext
        let old = CareMark(key: "rake-w1-2027", date: day(9, 1))
        let before = [Backup.Mark(old)]
        context.insert(CareMark(key: "rake-w1-2027", date: day(9, 10)))
        context.insert(CareMark(key: "aerate-2027", date: day(9, 4)))
        try context.save()
        try MowFinish.takeBack("rake-w1-2027", before: before, context: context)
        let marks = try context.fetch(FetchDescriptor<CareMark>())
        XCTAssertEqual(Set(marks.map(\.key)), ["rake-w1-2027", "aerate-2027"])
        XCTAssertEqual(marks.first { $0.key == "rake-w1-2027" }?.date, day(9, 1))
        try MowFinish.takeBack("rake-w1-2027", before: [], context: context)
        XCTAssertEqual(try context.fetch(FetchDescriptor<CareMark>()).map(\.key), ["aerate-2027"])
    }
}

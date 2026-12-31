import XCTest
import PhotoCore
@testable import Rasenrat

final class RasenratTests: XCTestCase {
    private func demo() throws -> LawnAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoLawn", withExtension: "json"))
        return try JSONDecoder().decode(LawnAnalysis.self, from: Data(contentsOf: url))
    }

    private func profile(_ values: [String: String] = [:]) -> LawnProfile {
        LawnProfile(answers: OnboardingAnswers(values: values))
    }

    func testDemoDecodes() throws {
        let analysis = try demo().cleaned
        XCTAssertTrue(analysis.isUsable)
        XCTAssertFalse(analysis.isWeedPhoto)
        XCTAssertEqual(analysis.weeds.count, 2)
        XCTAssertEqual(analysis.problems.first?.problemKind, .moss)
        XCTAssertEqual(analysis.problems.first?.causes.count, 3)
        XCTAssertEqual(analysis.problems.first?.causes.first?.kind, "light")
        XCTAssertEqual(analysis.traits.moss.level, .weak)
        XCTAssertEqual(analysis.traits.weeds.level, .good)
        XCTAssertFalse(analysis.traits.allGood)
    }

    func testEnglishDemoMatchesGerman() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoLawnEN", withExtension: "json"))
        let english = try JSONDecoder().decode(LawnAnalysis.self, from: Data(contentsOf: url))
        let german = try demo()
        XCTAssertEqual(english.problems.map(\.kind), german.problems.map(\.kind))
        XCTAssertEqual(english.problems.flatMap(\.causes).map(\.kind), german.problems.flatMap(\.causes).map(\.kind))
        XCTAssertEqual(english.weeds.map(\.botanical), german.weeds.map(\.botanical))
    }

    /// Beispiel-Verlauf: drei Fotos derselben Stelle im Frühjahr, etwa fünf Wochen auseinander, in beiden Sprachen gleich eingestuft.
    @MainActor
    func testDemoCourseMatchesPhotosAndSeason() throws {
        func course(_ name: String) throws -> [LawnAnalysis] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "json"), name)
            return try JSONDecoder().decode([LawnAnalysis].self, from: Data(contentsOf: url))
        }
        let german = try course("DemoLawnVerlauf"), english = try course("DemoLawnENVerlauf")
        XCTAssertEqual(german.count, DemoYear.courseDays.count)
        XCTAssertEqual(german.map { $0.traits.all.map(\.trait.level) }, english.map { $0.traits.all.map(\.trait.level) })
        XCTAssertFalse(german[0].traits.allGood)
        XCTAssertTrue(german[2].traits.allGood)
        XCTAssertEqual(DemoYear.courseDays.map(\.month), [4, 5, 6])
        for index in 1...3 { XCTAssertNotNil(DemoPhoto.data("demo-verlauf-\(index)"), "\(index)") }
    }

    /// Fundstellen: höchstens drei, jede Art einmal, nur bekannte Arten im Bild; alte Befunde ohne das Feld bleiben lesbar.
    func testMarksAreCleanedAndOptional() throws {
        var analysis = try demo()
        XCTAssertEqual(analysis.cleaned.marks?.compactMap(\.known), [.shade, .moss, .thin])
        analysis.marks = [PhotoMark(kind: "gnome", x: 0.5, y: 0.5), PhotoMark(kind: "moss", x: 1.4, y: 0.5),
                          PhotoMark(kind: "moss", x: 0.2, y: 0.2), PhotoMark(kind: "moss", x: 0.3, y: 0.3)]
        XCTAssertEqual(analysis.cleaned.marks, [PhotoMark(kind: "moss", x: 0.2, y: 0.2)])
        analysis.marks = nil
        let old = try JSONDecoder().decode(LawnAnalysis.self, from: JSONEncoder().encode(analysis))
        XCTAssertNil(old.cleaned.marks)
        for kind in PhotoMark.Kind.allCases { XCTAssertNotEqual(T("mark.\(kind.rawValue)"), "mark.\(kind.rawValue)") }
    }

    /// Schilder verdecken weder einander noch die Punkte noch das Schild „Beispiel“ und liegen im sichtbaren Teil.
    func testMarkLabelsDoNotOverlap() throws {
        let marks = try XCTUnwrap(demo().cleaned.marks)
        let frame = CGSize(width: 393, height: 330), tag = CGRect(x: 0, y: 290, width: 120, height: 40)
        let image = MarkLayout.imageRect(CGSize(width: 1024, height: 1024), in: frame, marks: marks, clearTop: 112)
        XCTAssertLessThanOrEqual(image.minY, 0)
        XCTAssertGreaterThanOrEqual(image.maxY, frame.height)
        let placed = MarkLayout.place(marks, image: image, in: frame, clearTop: 112, blocked: [tag]) { _ in 84 }
        XCTAssertEqual(placed.count, 3)
        for (index, item) in placed.enumerated() {
            XCTAssertGreaterThanOrEqual(item.label.minY, 112)
            XCTAssertFalse(item.label.intersects(tag))
            for other in placed.dropFirst(index + 1) { XCTAssertFalse(item.label.intersects(other.label)) }
            for other in placed { XCTAssertFalse(item.label.contains(other.point)) }
        }
        let outside = MarkLayout.place([PhotoMark(kind: "moss", x: 0.5, y: 0)], image: image, in: frame, clearTop: 112) { _ in 84 }
        XCTAssertTrue(outside.isEmpty, "Unter den Knöpfen steht kein Schild")
    }

    func testUnknownLevelIsNotVisible() throws {
        let json = #"{"level":"excellent","reason":""}"#
        let trait = try JSONDecoder().decode(Trait.self, from: Data(json.utf8))
        XCTAssertEqual(trait.level, .notVisible)
    }

    func testCausesSortedLikelyFirstAndLimited() throws {
        var analysis = try demo()
        var causes = analysis.problems[0].causes
        causes.reverse()
        causes.append(Cause(name: "Extra", likelihood: "possible", seen: "", check: ""))
        analysis.problems[0].causes = causes
        let cleaned = analysis.cleaned
        XCTAssertEqual(cleaned.problems[0].causes.count, 3)
        XCTAssertEqual(cleaned.problems[0].causes.first?.level, .likely)
        XCTAssertFalse(cleaned.problems[0].causes.contains { $0.level == .lessLikely })
    }

    /// Erst der eigene Rat zur Pflanze, dann in der Reihenfolge der Arbeit: entfernen, Boden vorbereiten, nachsäen, pflegen.
    func testOwnAdviceComesFirstThenTheOrderOfWork() throws {
        let clover = try demo().cleaned.weeds[0]
        XCTAssertEqual(clover.steps.first?.text, clover.guide?.help)
        XCTAssertEqual(Measure.inOrder([.mowHigher, .overseed, .feed, .digOut, .aerate]), [.digOut, .aerate, .overseed, .feed, .mowHigher])
        for guide in PlantGuide.all { XCTAssertEqual(Measure.inOrder(guide.also).count, Set(guide.also).count, guide.id) }
    }

    func testNotALawnIsNotUsable() throws {
        var analysis = try demo()
        analysis.isLawn = false
        XCTAssertFalse(analysis.isUsable)
        analysis.isLawn = true
        analysis.view = "none"
        XCTAssertFalse(analysis.isUsable)
    }

    func testHemisphereShift() {
        XCTAssertEqual(Hemisphere.shift(3, southern: false), 3)
        XCTAssertEqual(Hemisphere.shift(3, southern: true), 9)
        XCTAssertEqual(Hemisphere.shift(12, southern: true), 6)
        XCTAssertTrue(Hemisphere.isSouthern("AU"))
        XCTAssertFalse(Hemisphere.isSouthern("DE"))
    }

    func testClimateShiftsSpringAndAutumn() {
        XCTAssertEqual(CareCalendar.adjust([4], climate: .cold), [5])
        XCTAssertEqual(CareCalendar.adjust([9, 10], climate: .cold), [8, 9])
        XCTAssertEqual(CareCalendar.adjust([4, 5], climate: .mild), [3, 4])
        XCTAssertEqual(CareCalendar.adjust([6, 7, 8], climate: .cold), [6, 7, 8])
        XCTAssertEqual(CareCalendar.adjust([3, 4], climate: .normal), [3, 4])
    }

    func testCalendarAdaptsToProblems() {
        let plain = CareCalendar.tasks(profile: profile(["use": "family"]), problems: [], southern: false)
        XCTAssertFalse(plain.contains { $0.id == "scarify" })
        XCTAssertTrue(plain.contains { $0.id == "aerate" })
        let mossy = CareCalendar.tasks(profile: profile(["use": "family"]), problems: ["moss", "grubs"], southern: false)
        XCTAssertTrue(mossy.contains { $0.id == "scarify" && $0.isFocus })
        XCTAssertTrue(mossy.contains { $0.id == "nematodes" })
        XCTAssertTrue(mossy.contains { $0.id == "soil_test" && $0.isFocus })
        let fresh = CareCalendar.tasks(profile: profile(["use": "new", "worries": "moss"]), problems: [], southern: false)
        XCTAssertFalse(fresh.contains { $0.id == "scarify" }, "Neuer Rasen wird im ersten Jahr nicht vertikutiert")
    }

    func testCalendarSouthernAndMonths() {
        let north = CareCalendar.tasks(profile: profile(), problems: [], southern: false)
        let south = CareCalendar.tasks(profile: profile(), problems: [], southern: true)
        XCTAssertEqual(north.first { $0.id == "feed_spring" }?.months, [4])
        XCTAssertEqual(south.first { $0.id == "feed_spring" }?.months, [10])
        XCTAssertTrue(CareCalendar.tasks(in: 7, of: north).contains { $0.id == "water" })
        XCTAssertGreaterThanOrEqual((1...12).filter { !CareCalendar.tasks(in: $0, of: north).isEmpty }.count, 10)
        let feed = north.first { $0.id == "feed_autumn" }!
        XCTAssertEqual(CareCalendar.monthsUntil(feed, from: 9), 0)
        XCTAssertEqual(CareCalendar.monthsUntil(feed, from: 11), 10)
    }

    func testCalculatorIsStableAndWarns() {
        let a = Calculator.compute(.fertilizer, perSquareMeter: 25, area: 150)
        let b = Calculator.compute(.fertilizer, perSquareMeter: 25, area: 150)
        XCTAssertEqual(a, b)
        XCTAssertEqual(a.total, 3750)
        XCTAssertFalse(a.warns)
        XCTAssertEqual(Calculator.format(.fertilizer, total: a.total), 3.75.formatted(.number.precision(.fractionLength(1)).locale(AppLocale.current)) + " kg")
        XCTAssertTrue(Calculator.compute(.fertilizer, perSquareMeter: 60, area: 150).warns)
        XCTAssertTrue(Calculator.compute(.lime, perSquareMeter: 300, area: 50).warns)
        XCTAssertEqual(Calculator.format(.seedRepair, total: 400), "400 g")
        XCTAssertEqual(Calculator.format(.water, total: 900), "900 l")
        XCTAssertEqual(Calculator.format(.water, total: 1500), 1500.formatted(.number.locale(AppLocale.current)) + " l")
    }

    func testMainStepFromProblem() throws {
        let analysis = try demo().cleaned
        // Im September: Moos → Nachsäen ist jetzt dran (Vertikutieren erst im Frühjahr).
        let autumn = try XCTUnwrap(MainStep.make(analysis: analysis, profile: profile(["use": "family", "area": "100"]), month: 9, southern: false))
        XCTAssertEqual(autumn.task.id, "overseed")
        XCTAssertEqual(autumn.monthsAway, 0)
        XCTAssertEqual(StepPlan.make(autumn.task, lawnArea: 100, spot: "", wholeLawn: false)?.text, Calculator.format(.seedRepair, total: 2000))
        // Im März: zuerst der Bodentest (Kalk nur danach, deshalb ohne Menge).
        let spring = try XCTUnwrap(MainStep.make(analysis: analysis, profile: profile(["use": "family"]), month: 3, southern: false))
        XCTAssertEqual(spring.task.id, "soil_test")
        XCTAssertEqual(spring.monthsAway, 0)
        XCTAssertNil(StepPlan.make(spring.task, lawnArea: 100, spot: "", wholeLawn: false))
        // Im Juli: Vertikutieren erst im April, Nachsäen im September; der nähere Termin gewinnt.
        let summer = try XCTUnwrap(MainStep.make(analysis: analysis, profile: profile(["use": "family"]), month: 7, southern: false))
        XCTAssertEqual(summer.task.id, "overseed")
        XCTAssertEqual(summer.monthsAway, 2)
    }

    func testMainStepForWeedsOnly() throws {
        var analysis = try demo().cleaned
        analysis.problems = []
        let step = try XCTUnwrap(MainStep.make(analysis: analysis, profile: profile(), month: 5, southern: false))
        XCTAssertEqual(step.task.id, "weeds_dig")
    }

    func testReminderDate() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 11, day: 28)))
        let spring = CareTask(id: "feed_spring", months: [4], symbol: "leaf", material: nil)
        let date = try XCTUnwrap(CareCalendar.reminderDates(for: spring, after: now, calendar: calendar).first)
        XCTAssertEqual(calendar.component(.year, from: date), 2027)
        XCTAssertEqual(calendar.component(.month, from: date), 4)
        XCTAssertEqual(calendar.component(.day, from: date), 1)
        XCTAssertEqual(calendar.component(.hour, from: date), 9)
        let winter = CareTask(id: "winter_rest", months: [12, 1], symbol: "snowflake", material: nil)
        let next = try XCTUnwrap(CareCalendar.reminderDates(for: winter, after: now, calendar: calendar).first)
        XCTAssertEqual(calendar.component(.month, from: next), 12)
        XCTAssertEqual(calendar.component(.year, from: next), 2026)
    }

    func testEveryTaskHasTextsAndReminderID() {
        let everything = CareCalendar.tasks(
            profile: profile(["use": "ornamental", "sun": "shady", "worries": "moss,bare"]),
            problems: ["moss", "grubs", "compaction"], southern: false
        )
        XCTAssertEqual(Set(everything.map(\.id)), Set(CareReminders.allTaskIDs))
        for task in everything {
            XCTAssertNotEqual(T(task.titleKey), task.titleKey, "Text fehlt: \(task.titleKey)")
            XCTAssertNotEqual(T(task.detailKey), task.detailKey, "Text fehlt: \(task.detailKey)")
            XCTAssertNotEqual(T(task.nowKey), task.nowKey, "Text fehlt: \(task.nowKey)")
        }
        var keys = ["method.natural", "method.by_hand", "method.care", "use.shade", "spread.many", "confidence.unsure",
                    "severity.high", "share.quarter", "likelihood.less_likely", "reject.snow", "compare.better", "compare.worse",
                    "compare.same", "climate.cold", "climate.mild.sub"]
        keys += Material.allCases.flatMap { ["material.\($0.rawValue)", "calc.warn.\($0.rawValue)", "calc.hint.\($0.rawValue)", "step.source.\($0.rawValue)"] }
        keys += ["good", "fair", "weak", "not_visible"].map { "level.\($0)" }
        keys += ["density", "color", "moss", "weeds"].flatMap { ["trait.\($0)", "trend.\($0)"] }
        keys += ["advice.rake", "advice.loosen", "advice.sun", "advice.cause", "advice.overseed.shade"]
        for key in keys {
            XCTAssertNotEqual(T(key), key, "Text fehlt: \(key)")
        }
    }

    func testProfileDefaultsAndRoundTrip() {
        let empty = profile()
        XCTAssertEqual(empty.use, .family)
        XCTAssertEqual(empty.area, 150)
        XCTAssertEqual(empty.climate, .normal)
        var changed = profile(["use": "shade", "area": "420.0", "worries": "moss,none", "climate": "cold"])
        XCTAssertEqual(changed.worries, ["moss"])
        changed.mower = .robot
        var answers = OnboardingAnswers()
        changed.apply(to: &answers)
        let back = LawnProfile(answers: answers)
        XCTAssertEqual(back.use, .shade)
        XCTAssertEqual(back.area, 420)
        XCTAssertEqual(back.mower, .robot)
        XCTAssertEqual(back.climate, .cold)
    }

    func testBackupRoundTrip() throws {
        var backup = Backup()
        backup.answers = ["use": "family", "area": "120"]
        backup.marks = [Backup.Mark(key: "feed_spring-2026", date: Date(timeIntervalSince1970: 1_780_000_000))]
        backup.entries = [Backup.Entry(id: UUID(), date: Date(timeIntervalSince1970: 1_780_000_000), kind: "mow", note: "4 cm")]
        backup.packValues = ["fertilizer": 30]
        let data = try Backup.encoder.encode(backup)
        let back = try Backup.decode(data)
        XCTAssertEqual(back.answers, backup.answers)
        XCTAssertEqual(back.marks, backup.marks)
        XCTAssertEqual(back.entries, backup.entries)
        XCTAssertEqual(back.packValues, backup.packValues)
        XCTAssertNil(back.spotAreas, "Ältere Sicherungen ohne Flächen der Stellen bleiben lesbar")
        XCTAssertThrowsError(try Backup.decode(Data(#"{"app":"andere","version":1,"created":"2026-01-01T00:00:00Z","answers":{},"checks":[],"marks":[],"entries":[],"packValues":{}}"#.utf8)))
    }

    /// Rasen: gleich auswerten, zwei weitere Fotos bleiben möglich. Unkraut: erst Blatt und Wuchsform.
    func testLawnPhotoIsJudgedAtOnce() {
        for isFollowUp in [false, true] {
            let lawn = AppRecipe.scanConfig(mode: .lawn, profile: profile(), isFollowUp: isFollowUp)
            XCTAssertTrue(lawn.autoAnalyzeAfterFirstShot)
            XCTAssertTrue(lawn.checksPhotoQuality, "Ein unscharfes Foto darf nicht ungefragt losgehen")
            XCTAssertEqual(lawn.extraShots.count, 2)
        }
        let weed = AppRecipe.scanConfig(mode: .weed, profile: profile(), isFollowUp: false)
        XCTAssertFalse(weed.autoAnalyzeAfterFirstShot)
        XCTAssertEqual(weed.extraShots.count, 2)
    }

    /// Jede Seite des Fragebogens stellt eine Frage; die Zusagen sind übersetzt und stehen auf der Planseite.
    func testQuestionnaireHasNoPageWithoutAQuestion() {
        XCTAssertEqual(AppRecipe.questions.map(\.id), ["use", "sun", "worries", "area", "climate"])
        XCTAssertEqual(AppRecipe.promises.count, 3)
        XCTAssertTrue(AppRecipe.promises.allSatisfy { !$0.isEmpty && !$0.hasPrefix("q.promise") })
    }

    func testTaskIDFromMarkKey() {
        XCTAssertEqual(CareMark.taskID(of: CareMark.key("feed_spring", 2026)), "feed_spring")
        XCTAssertEqual(CareMark.taskID(of: CareMark.key("last_mow", 2027)), "last_mow")
        XCTAssertEqual(CareMark.taskID(of: CareMark.key("overseed", 2027, window: 1)), "overseed")
    }

    func testOwnPackValueIsRememberedAndReset() {
        PackValue.reset()
        XCTAssertEqual(PackValue.value(.fertilizer), Material.fertilizer.perSquareMeter)
        PackValue.save(32, for: .fertilizer)
        XCTAssertEqual(PackValue.value(.fertilizer), 32)
        PackValue.save(500, for: .fertilizer)
        XCTAssertEqual(PackValue.value(.fertilizer), Material.fertilizer.range.upperBound)
        PackValue.save(Material.fertilizer.perSquareMeter, for: .fertilizer)
        XCTAssertNil(PackValue.own(.fertilizer))
        PackValue.reset()
    }

    /// Kleines iPhone: Was über dem festen Knopf nicht mehr ganz passt, beginnt erst darunter.
    @MainActor
    func testNoBlockIsCutAboveTheFixedButton() {
        let cut = WholeBlocks.tops([400, 60, 60, 80], viewport: 500)
        XCTAssertEqual(cut.tops, [0, 400, 500, 560])
        XCTAssertEqual(cut.total, 640)
        XCTAssertEqual(WholeBlocks.tops([300, 200], viewport: 500).tops, [0, 300], "Passt genau")
        XCTAssertEqual(WholeBlocks.tops([300, 900], viewport: 500).tops, [0, 300], "Höher als der Ausschnitt")
        XCTAssertEqual(WholeBlocks.tops([300, 400], viewport: .infinity).tops, [0, 300])
    }
}

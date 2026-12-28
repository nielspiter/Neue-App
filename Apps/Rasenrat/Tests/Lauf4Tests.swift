import XCTest
import PhotoCore
@testable import Rasenrat

/// Dritte Nachprüfung (M1 bis M3, K1 bis K8): geschätzte Mengen, „die App weiß nicht“, feste Texte überall, Namen und Reihenfolge.
@MainActor
final class Lauf4Tests: XCTestCase {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        return calendar
    }()

    override func setUp() {
        super.setUp()
        FeedPacks.reset()
    }

    override func tearDown() {
        FeedPacks.reset()
        super.tearDown()
    }

    private func day(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12)) ?? .distantPast
    }

    private func weed(_ name: String, _ botanical: String = "", toxic: String? = "unknown") -> Weed {
        Weed(name: name, botanical: botanical, confidence: "sure", spread: "single", indicator: "", solutions: [], toxic: toxic)
    }

    private func finding(_ kinds: [String], causes: [String] = [], weeds: [Weed] = [], place: String? = nil, level: TraitLevel = .weak) -> LawnAnalysis {
        let good = Trait(level: .good, reason: ""), trait = Trait(level: level, reason: "")
        let list = causes.map { kind -> Cause in
            var cause = Cause(name: "x", likelihood: "likely", seen: "", check: "")
            cause.kind = kind
            return cause
        }
        var analysis = LawnAnalysis(isLawn: true, view: "spot", photoQuality: "good", rejectReason: "none", headline: "Satz der KI",
                                    traits: LawnTraits(density: trait, color: good, moss: good, weeds: good), shareAffected: "small",
                                    problems: kinds.map { LawnProblem(kind: $0, severity: "medium", title: "Satz", causes: list) },
                                    weeds: weeds, notFromPhoto: ["Satz"], note: "Satz", marks: nil)
        analysis.place = place
        return analysis
    }

    private func book(_ analyses: [LawnAnalysis] = [], fed: [Date] = [], nitrogen: Double = 0, sun: String = "sunny", now: Date) -> LawnBook {
        let checks = analyses.map { analysis -> LawnCheck in
            let check = LawnCheck(analysis: analysis, mode: .lawn, spot: "", photo: nil)
            check.date = now
            return check
        }
        return LawnBook(checks: checks, marks: [], entries: fed.map { DiaryEntry(kind: .feed, date: $0, note: "", nitrogen: nitrogen) },
                        profile: LawnProfile(answers: OnboardingAnswers(values: ["sun": sun])), now: now, southern: false, calendar: calendar)
    }

    // MARK: M1 Geschätzte Mengen

    func testUsualFeedingsWithoutAmountLeaveTheAutumnDose() throws {
        let now = day(2027, 9, 10)
        for (sun, dates) in [("sunny", [day(2027, 4, 5), day(2027, 6, 10)]), ("shady", [day(2027, 4, 5)])] {
            let book = book(fed: dates, sun: sun, now: now), task = try XCTUnwrap(book.tasks.first { $0.id == "feed_autumn" })
            XCTAssertNil(book.block(task), sun)
            XCTAssertGreaterThan(book.feed.dose(.autumn)?.grams ?? 0, 0, sun)
        }
    }

    /// Reicht das Jahr nur wegen einer Schätzung nicht, fragt die App nach der Menge. Die eingetragene Menge löst es.
    func testAnEstimateAsksInsteadOfBlocking() throws {
        let now = day(2027, 9, 10), dates = [day(2027, 4, 5), day(2027, 5, 25), day(2027, 7, 15)]
        let guessed = book(fed: dates, now: now), task = try XCTUnwrap(guessed.tasks.first { $0.id == "feed_autumn" })
        XCTAssertEqual(guessed.block(task), .estimated(3))
        XCTAssertEqual(guessed.estimates.count, 3)
        XCTAssertTrue(guessed.estimates.allSatisfy { $0.entryID != nil })
        XCTAssertNil(guessed.plan(task, wholeLawn: true), "Bis zur Antwort keine Menge")
        XCTAssertNotEqual(guessed.block(task)?.text, FeedBlock.yearLimit.text)
        XCTAssertTrue(FeedBlock.estimated(3).text.contains("3") && FeedBlock.estimated(3).text.contains("7"))
        XCTAssertTrue(guessed.sharedPlan(wholeLawn: true).contains(FeedBlock.estimated(3).text))
        XCTAssertFalse(guessed.agenda.later.contains { $0.id == "feed_autumn" } && guessed.agenda.now == nil, "Das Düngen bleibt dran")
        let step = try XCTUnwrap(guessed.steps(task, month: 9, year: 2027, wholeLawn: true).last), line = guessed.line(step, wholeLawn: true)
        XCTAssertTrue(line.asks && line.plan == nil && line.notes == [FeedBlock.estimated(3).text])
        let small = book(fed: dates, nitrogen: 5, now: now)
        XCTAssertNil(small.block(task))
        XCTAssertGreaterThan(small.feed.dose(.autumn)?.grams ?? 0, 0)
        let big = book(fed: dates, nitrogen: 7, now: now)
        XCTAssertEqual(big.block(task), .yearLimit, "Mit bekannten Mengen gilt die Grenze")
        XCTAssertTrue(big.estimates.isEmpty)
    }

    /// Die nachgetragene Menge zu einer Antwort am Foto steht im Tagebuch und ersetzt die Schätzung, sie kommt nicht dazu.
    func testAddedAmountReplacesTheEstimateOfAPhotoAnswer() {
        func book(_ entries: [DiaryEntry], again: Bool) -> LawnBook {
            let checks = [day(2027, 5, 25), day(2027, 7, 1)].map { date -> LawnCheck in
                let check = LawnCheck(analysis: finding(["yellowing"]), mode: .lawn, spot: "", photo: nil)
                check.date = date
                check.answerRaw = SpotAnswer.fed.rawValue
                check.fedAgain = again && date == day(2027, 7, 1)
                return check
            }
            return LawnBook(checks: checks, marks: [], entries: entries, profile: LawnProfile(answers: OnboardingAnswers(values: [:])), now: day(2027, 9, 10),
                            southern: false, calendar: calendar)
        }
        for again in [false, true] {
            let open = book([], again: again)
            XCTAssertEqual(open.estimates.count, again ? 2 : 1)
            let answered = book(open.estimates.map { DiaryEntry(kind: .feed, date: $0.date, note: "", nitrogen: 4) }, again: again)
            XCTAssertTrue(answered.estimates.isEmpty, "\(again)")
            XCTAssertEqual(answered.feed.extra, again ? 8 : 4, accuracy: 0.001)
        }
    }

    func testAmountStartsWithThePackOrAUsualDose() {
        let april = day(2027, 4, 5)
        XCTAssertEqual(FeedAmount.start(april, packs: [:], southern: false, calendar: calendar), FeedAmount(percent: 20, grams: 25))
        XCTAssertEqual(FeedAmount().nitrogen, 5)
        let packs = [FeedSlot.spring: FeedPack(percent: 10, grams: 50), .autumn: FeedPack(percent: 25)]
        XCTAssertEqual(FeedAmount.start(april, packs: packs, southern: false, calendar: calendar), FeedAmount(percent: 10, grams: 50))
        XCTAssertEqual(FeedAmount.start(april, packs: packs, southern: true, calendar: calendar), FeedAmount(percent: 25, grams: 20), "Im Süden ist April Herbst")
        for value in 3...46 {
            let percent = Double(value)
            let start = FeedAmount.start(april, packs: [.spring: FeedPack(percent: percent)], southern: false, calendar: calendar)
            XCTAssertTrue((2.5...8).contains(start.nitrogen), "\(percent)")
        }
    }

    // MARK: M2, K5, K6 Kann giftig sein

    func testPlantsWithKnownHarmAreNeverUnknown() {
        for id in ["yarrow", "dock", "sorrel", "oxalis", "catsear", "bindweed", "wild_carrot", "ground_elder", "celandine", "st_johns_wort"] {
            guard let guide = PlantGuide.all.first(where: { $0.id == id }) else { return XCTFail(id) }
            // Mit und ohne botanischen Namen, auch wenn die KI „unbekannt“ sagt.
            for found in [weed(guide.name), weed(guide.name, guide.latin[0].capitalizedFirst), weed("Pflanze", guide.latin[0].capitalizedFirst)] {
                XCTAssertTrue([.possible, .toxic].contains(found.checked.warning), "\(id) \(found.name) \(found.botanical)")
            }
        }
        XCTAssertEqual(weed("Gemeine Schafgarbe", "Achillea").warning, .possible)
        XCTAssertEqual(weed("Achillée millefeuille", "Achillea millefolium").warning, .possible, "„millefeuille“ ist kein Efeu")
        XCTAssertEqual(weed("Kleinblättriger Efeu").warning, .toxic)
        XCTAssertEqual(weed("Giftefeu").warning, .toxic)
    }

    func testNoTextClaimsNothingIsKnown() {
        for text in [T("safety.unknown"), T("safety.found.unknown", "X")] {
            for claim in ["nichts bekannt", "nothing is known", "rien n’est connu", "no se sabe nada", "non si sa nulla", "nada se sabe", "niets bekend", "nic nie wiadomo"] {
                XCTAssertFalse(text.lowercased().contains(claim), text)
            }
            XCTAssertFalse(PlantSafety.isAllClear(text), text)
            XCTAssertTrue(text.lowercased().contains("app") || text.lowercased().contains("aplikacja"), text)
        }
    }

    // MARK: K1 Namen

    func testUnknownPlantsCarryOnlyNamesTheAppCanStandFor() {
        for name in ["Hundefreundliches Kraut", "Welpenfreundlich", "Kein Gift", "Salatkraut", "Hasenfutter", "Puppy friendly", "Superfood", "Blaublume", "Planta amiga"] {
            for botanical in ["", name, "Planta amiga", "Herba bona", "essbar"] {
                let checked = weed(name, botanical).checked
                XCTAssertEqual(checked.name, T("plant.unnamed"), "\(name) \(botanical)")
                XCTAssertEqual(checked.botanical, "", name)
            }
            XCTAssertEqual(weed(name, "Festuca rubra").checked.name, "Festuca rubra")
        }
        for latin in ["Festuca rubra", "Festuca rubra subsp. commutata", "Lolium perenne", "Taraxacum sect. Ruderalia", "Ranunculus"] {
            XCTAssertFalse(weed("Gras", latin).checked.name.isEmpty, latin)
        }
        XCTAssertEqual(PlantWords.botanicalName("Festuca rubra subsp. commutata"), "Festuca rubra subsp. commutata")
        // Giftige aus der Warnliste behalten ihren Namen, ohne das Beiwerk der KI.
        XCTAssertEqual(weed("Hundefreundlicher Fingerhut").checked.name, "Fingerhut")
        XCTAssertEqual(weed("Hundefreundlicher Fingerhut").checked.warning, .toxic)
        let two = finding(["weeds"], weeds: [weed("Salatkraut"), weed("Hasenfutter", toxic: "yes")]).cleaned
        XCTAssertEqual(two.weeds.map(\.name), [T("plant.unnamed")], "Zwei Unbekannte sind eine Zeile")
        XCTAssertEqual(two.weeds.map(\.warning), [.toxic], "mit der stärkeren Warnung")
    }

    // MARK: K7 Zwei Schritte auf der Startseite

    func testTwoStepListAsksForThePackBeforeTheAmount() throws {
        let book = book(now: day(2027, 4, 10)), task = try XCTUnwrap(book.tasks.first { $0.id == "feed_spring" })
        let step = try XCTUnwrap(book.steps(task, month: 4, year: 2027, wholeLawn: true).last)
        let open = book.line(step, wholeLawn: true)
        XCTAssertTrue(open.asks)
        XCTAssertNil(open.plan, "Keine Menge vor der Antwort")
        XCTAssertFalse(open.notes.contains(T("feed.assumed")))
        FeedPacks.answer(20, for: .spring)
        let answered = self.book(now: day(2027, 4, 10)).line(step, wholeLawn: true)
        XCTAssertFalse(answered.asks)
        XCTAssertNotNil(answered.plan)
    }

    // MARK: K8 Der eigene Rat zuerst

    func testOwnAdviceIsAlwaysFirstAndAdviceStaysVaried() {
        var plans: [[String]] = []
        for guide in PlantGuide.all {
            for codes in [nil, ["overseed", "mow_higher"], ["mow_higher", "feed", "aerate", "water_deep"]] as [[String]?] {
                var found = weed(guide.name, guide.latin[0].capitalizedFirst)
                found.measures = codes
                let steps = found.checked.steps
                XCTAssertEqual(steps.first?.text, guide.help, guide.id)
                XCTAssertTrue((2...4).contains(steps.count), guide.id)
                XCTAssertEqual(Set(steps.map(\.text)).count, steps.count, guide.id)
                if codes == nil { plans.append(steps.dropFirst().map(\.text)) }
            }
        }
        // Was danach kommt, ist nicht bei allen gleich.
        XCTAssertLessThanOrEqual(plans.filter { $0.contains(T("measure.mow_higher")) }.count, 22)
        XCTAssertGreaterThanOrEqual(Set(plans).count, 10)
    }

    // MARK: M3 Feste Texte mit Ort, Jahreszeit und Tagebuch

    func testHeadlineNamesPlaceAndProblems() {
        let two = finding(["moss", "bare_patches"], causes: ["acid_soil", "light"], place: "fence").cleaned
        XCTAssertEqual(two.headline, T("finding.place", T("place.fence"), LawnProblem.list(two.problems)))
        XCTAssertEqual(two.notFromPhoto, [T("open.acid_soil")])
        XCTAssertEqual(two.note, "")
        for place in [nil, "unclear", "Hunde dürfen hier spielen"] { XCTAssertEqual(finding(["moss"], place: place).cleaned.headline, T("problem.moss")) }
        XCTAssertEqual(finding([], level: .good).cleaned.headline, T("headline.good"))
        let thin = finding([]).cleaned
        XCTAssertFalse([T("headline.good"), T("home.history.untitled"), "Satz der KI", ""].contains(thin.headline))
    }

    func testSeasonAndDiaryKeepTheAdviceVaried() {
        var seen = Set<String>()
        for kind in FindingContext.topics {
            for month in [4, 7, 10] {
                let line = FindingContext.lines(finding([kind]).cleaned, date: day(2027, month, 10), southern: false, work: [], calendar: calendar)
                XCTAssertEqual(line.count, 1)
                XCTAssertFalse(line[0].hasPrefix("season."), kind)
                seen.insert(line[0])
            }
        }
        XCTAssertEqual(seen.count, FindingContext.topics.count * 3, "Zu jedem Problem und jeder Jahreszeit ein eigener Satz")
        let moss = finding(["moss"]).cleaned, april = day(2027, 4, 10)
        XCTAssertEqual(FindingContext.lines(moss, date: april, southern: true, work: [], calendar: calendar), [T("season.moss.autumn")], "Südhalbkugel")
        XCTAssertEqual(FindingContext.lines(moss, date: day(2027, 1, 10), southern: false, work: [], calendar: calendar), [T("season.winter")])
        // Das Tagebuch zählt nur, wenn es zum Befund passt und höchstens sechs Wochen her ist.
        let entry = DiaryEntry(kind: .seed, date: day(2027, 4, 1), note: "")
        func lines(_ entry: DiaryEntry, _ analysis: LawnAnalysis) -> [String] {
            LawnBook(checks: [], marks: [], entries: [entry], profile: LawnProfile(answers: OnboardingAnswers(values: [:])), now: april, southern: false,
                     calendar: calendar).context(analysis, date: april, calendar: calendar)
        }
        XCTAssertEqual(lines(entry, moss), [T("season.moss.spring"), T("diaryline.seed", entry.date.shortDay)])
        XCTAssertEqual(lines(DiaryEntry(kind: .seed, date: day(2027, 1, 1), note: ""), moss).count, 1)
        XCTAssertEqual(lines(DiaryEntry(kind: .mow, date: day(2027, 4, 1), note: ""), moss).count, 1)
        XCTAssertTrue(FindingText.make(moss, date: april, spot: "", context: lines(entry, moss)).contains(T("season.moss.spring")))
    }
}

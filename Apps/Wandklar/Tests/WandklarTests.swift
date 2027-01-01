import XCTest
import SwiftData
import PhotoCore
@testable import Wandklar

final class WandklarTests: XCTestCase {
    private func demo() throws -> MoldAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoMold", withExtension: "json"))
        return try JSONDecoder().decode(MoldAnalysis.self, from: Data(contentsOf: url))
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.kind, .mold)
        XCTAssertEqual(analysis.aiUrgency, .actSoon)
        XCTAssertFalse(analysis.causes.isEmpty)
        XCTAssertTrue(Rules.diyRemovalAllowed(analysis, sensitive: false))
    }

    /// Große Fläche, empfindliche Personen, tiefer Befall, Leck: nie selbst entfernen, auch wenn die KI es erlaubt.
    func testSafetyRulesOverrideTheAI() throws {
        var large = try demo()
        large.areaCm2 = 6000
        XCTAssertTrue(Rules.needsProfessional(large, sensitive: false))
        XCTAssertFalse(Rules.diyRemovalAllowed(large, sensitive: false))
        XCTAssertEqual(Rules.urgency(large, sensitive: false), .actNow)

        let normal = try demo()
        XCTAssertFalse(Rules.diyRemovalAllowed(normal, sensitive: true))
        XCTAssertEqual(Rules.urgency(normal, sensitive: true), .actSoon)

        var deep = try demo()
        deep.depth = "into_material"
        XCTAssertFalse(Rules.diyRemovalAllowed(deep, sensitive: false))

        var leak = try demo()
        leak.causes = [CauseEstimate(cause: "leak", likelihood: 60, reason: ""), CauseEstimate(cause: "ventilation", likelihood: 40, reason: "")]
        XCTAssertTrue(Rules.needsProfessional(leak, sensitive: false))

        var noSteps = try demo()
        noSteps.removal.steps = []
        XCTAssertFalse(Rules.diyRemovalAllowed(noSteps, sensitive: false))
    }

    func testUrgencyIsNeverLoweredAndRecheckIsBounded() throws {
        var analysis = try demo()
        analysis.urgency = "act_now"
        XCTAssertEqual(Rules.urgency(analysis, sensitive: false), .actNow)
        analysis.recheckDays = 14
        XCTAssertEqual(Rules.recheckDays(analysis, sensitive: false), 3)
        analysis.urgency = "observe"
        analysis.recheckDays = 90
        XCTAssertEqual(Rules.recheckDays(analysis, sensitive: false), 30)
        analysis.recheckDays = 0
        XCTAssertEqual(Rules.recheckDays(analysis, sensitive: false), 7)
    }

    func testSensitiveHousehold() {
        XCTAssertFalse(Rules.isSensitive(OnboardingAnswers(values: [:])))
        XCTAssertFalse(Rules.isSensitive(OnboardingAnswers(values: ["household": "none"])))
        XCTAssertTrue(Rules.isSensitive(OnboardingAnswers(values: ["household": "kids,lungs"])))
    }

    private func trend(_ before: Double, _ now: Double, measured: (Bool, Bool) = (false, false)) -> Growth.Trend {
        Growth.compare(Growth.Sample(areaCm2: before, measured: measured.0), Growth.Sample(areaCm2: now, measured: measured.1)).trend
    }

    func testMeasuredTrend() {
        // Selbst gemessen: ab 20 % Unterschied größer oder kleiner, mit Prozent.
        XCTAssertEqual(trend(500, 650, measured: (true, true)), .growing)
        XCTAssertEqual(trend(500, 540, measured: (true, true)), .stable)
        XCTAssertEqual(trend(500, 300, measured: (true, true)), .shrinking)
        XCTAssertEqual(Growth.percentChange(.init(areaCm2: 400, measured: true), .init(areaCm2: 500, measured: true)), 25)
        XCTAssertNil(Growth.percentChange(.init(areaCm2: 0, measured: true), .init(areaCm2: 500, measured: true)))
        // Ohne Messung keine Zahl in cm², nur Worte.
        XCTAssertFalse(AreaText.label(560, measured: false).contains("cm"))
        XCTAssertTrue(AreaText.label(560, measured: true).contains("560"))
    }

    /// Dieselbe Wand, zweimal fotografiert: Die Schätzung schwankt. Kleine Unterschiede sind kein Wachstum.
    func testEstimatesNeedClearChange() {
        XCTAssertEqual(trend(120, 140), .unclear) // über die alte Klassengrenze, aber nichts passiert
        XCTAssertEqual(trend(650, 750), .unclear)
        XCTAssertEqual(trend(500, 900), .unclear)
        XCTAssertEqual(trend(20, 60), .unclear) // das Dreifache, aber winzig
        XCTAssertEqual(trend(500, 1500), .growing)
        XCTAssertEqual(trend(500, 100), .shrinking)
        XCTAssertEqual(trend(500, 0), .gone)
        XCTAssertEqual(trend(0, 0), .unknown)
        XCTAssertNil(Growth.percentChange(.init(areaCm2: 400), .init(areaCm2: 500)))
        XCTAssertEqual(Growth.compare(.init(areaCm2: 500), .init(areaCm2: 1500)).basis, .estimate)
    }

    private func circle(_ radius: Double, aspect: Double = 0.75) -> Outline {
        Outline(points: (0..<24).map { step in
            let angle = Double(step) / 24 * 2 * .pi
            return CGPoint(x: 0.5 + cos(angle) * radius, y: 0.5 + sin(angle) * radius)
        }, aspect: aspect)
    }

    /// Zwei gezogene Umrisse schlagen die Schätzung der KI, eigene Messungen schlagen die Umrisse.
    func testOutlinesDecideTheTrend() {
        let small = circle(0.1), same = circle(0.11), big = circle(0.15)
        func compare(_ a: Outline, _ b: Outline) -> Growth.Comparison {
            Growth.compare(.init(areaCm2: 900, outline: a), .init(areaCm2: 100, outline: b))
        }
        XCTAssertEqual(compare(small, big), .init(trend: .growing, basis: .outlines))
        XCTAssertEqual(compare(big, small), .init(trend: .shrinking, basis: .outlines))
        XCTAssertEqual(compare(small, same), .init(trend: .stable, basis: .outlines))
        // Anderer Ausschnitt (hoch statt quer): kein Vergleich der Umrisse.
        XCTAssertNotEqual(compare(small, circle(0.15, aspect: 1.33)).basis, .outlines)
        XCTAssertEqual(Growth.compare(.init(areaCm2: 400, measured: true, outline: small), .init(areaCm2: 400, measured: true, outline: big)),
                       .init(trend: .stable, basis: .measured))
        // Beispielbilder: Der Fleck ist auf dem neueren Foto deutlich größer eingekreist.
        XCTAssertGreaterThan(DemoOutline.cornerToday.share / DemoOutline.cornerSecond.share, Growth.outlineFactor)
        XCTAssertGreaterThan(DemoOutline.cornerSecond.share / DemoOutline.cornerFirst.share, Growth.outlineFactor)
    }

    func testOutlineIsStoredAndBlended() throws {
        let outline = circle(0.2)
        let stored = try XCTUnwrap(Outline(encoded: outline.encoded))
        XCTAssertEqual(stored.share, outline.share, accuracy: 0.001)
        XCTAssertEqual(stored.aspect, 0.75, accuracy: 0.001)
        XCTAssertNil(Outline(encoded: nil))
        XCTAssertNil(Outline(encoded: "kaputt"))
        // Ein Tupfer ist kein Umriss.
        XCTAssertNil(Outline.fromStroke([CGPoint(x: 0.5, y: 0.5), CGPoint(x: 0.51, y: 0.5)], aspect: 1))
        XCTAssertNotNil(Outline.fromStroke(outline.points, aspect: 0.75))
        let middle = circle(0.1).blended(to: circle(0.2), amount: 0.5)
        XCTAssertGreaterThan(middle.share, circle(0.12).share)
        XCTAssertLessThan(middle.share, circle(0.18).share)
        let check = SpotCheck(analysis: try demo(), photo: nil, outline: outline)
        XCTAssertNotNil(check.sample.outline)
    }

    func testCauseCheckShiftsTheEstimate() {
        let ai = [CauseEstimate(cause: "ventilation", likelihood: 50, reason: ""), CauseEstimate(cause: "leak", likelihood: 50, reason: "")]
        let photoOnly = CauseCheck.rank(ai: ai, answers: [:])
        XCTAssertEqual(photoOnly.map(\.percent).reduce(0, +), 100)
        let rainy = CauseCheck.rank(ai: ai, answers: ["after_rain": .yes, "water_above": .yes, "windows_wet": .no])
        XCTAssertEqual(rainy.first?.cause, .leak)
        let humid = CauseCheck.rank(ai: ai, answers: ["windows_wet": .yes, "laundry": .yes, "after_rain": .no])
        XCTAssertEqual(humid.first?.cause, .ventilation)
        let total = humid.map(\.percent).reduce(0, +)
        XCTAssertTrue((99...101).contains(total))
        XCTAssertTrue(CauseCheck.rank(ai: [], answers: [:]).isEmpty)
    }

    func testCauseAnswersRoundTrip() {
        let answers: [String: CauseCheck.Answer] = ["laundry": .yes, "outer_wall": .no, "summer_too": .unknown]
        let raw = CauseCheck.encode(answers)
        XCTAssertEqual(raw, "laundry:y,outer_wall:n,summer_too:u")
        XCTAssertEqual(CauseCheck.decode(raw), answers)
        XCTAssertEqual(CauseCheck.answeredCount(answers), 2)
        XCTAssertTrue(CauseCheck.decode("kaputt,x:z").isEmpty)
    }

    func testClimateMath() {
        // 20 °C und 50 % ergeben einen Taupunkt von etwa 9,3 °C.
        XCTAssertEqual(Climate.dewPoint(temperature: 20, humidity: 50), 9.3, accuracy: 0.2)
        // An einer 5 Grad kälteren Ecke steigt die Feuchte von 60 % auf etwa 82 %.
        XCTAssertEqual(Climate.surfaceHumidity(temperature: 20, humidity: 60), 82, accuracy: 2)
        XCTAssertEqual(Climate.rating(temperature: 21, humidity: 45), .good)
        XCTAssertEqual(Climate.rating(temperature: 20, humidity: 35), .dry)
        XCTAssertEqual(Climate.rating(temperature: 20, humidity: 62), .elevated)
        XCTAssertEqual(Climate.rating(temperature: 20, humidity: 75), .high)
    }

    func testAiringPlan() {
        let winter = AiringPlan.make(people: 1, laundryInside: false, month: 1)
        XCTAssertEqual(winter.hours, [7, 14, 21])
        XCTAssertEqual(winter.minutes, 5)
        let busy = AiringPlan.make(people: 4, laundryInside: true, month: 7)
        XCTAssertEqual(busy.perDay, 5)
        XCTAssertEqual(busy.minutes, 20) // Umweltbundesamt: im Sommer 10 bis 20 Minuten

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        let morning = calendar.date(from: DateComponents(year: 2026, month: 1, day: 10, hour: 9, minute: 30))!
        XCTAssertEqual(calendar.component(.hour, from: winter.next(after: morning, calendar: calendar)!), 14)
        let late = calendar.date(from: DateComponents(year: 2026, month: 1, day: 10, hour: 22, minute: 0))!
        let next = winter.next(after: late, calendar: calendar)!
        XCTAssertEqual(calendar.component(.day, from: next), 11)
        XCTAssertEqual(calendar.component(.hour, from: next), 7)
    }

    func testAiringLogCountsFullDays() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "wandklar.tests"))
        defaults.removePersistentDomain(forName: "wandklar.tests")
        let plan = AiringPlan(hours: [7, 21], minutes: 5)
        AiringLog.toggle(hour: 7, plan: plan, defaults: defaults)
        XCTAssertTrue(AiringLog.fullDays(defaults: defaults).isEmpty)
        AiringLog.toggle(hour: 21, plan: plan, defaults: defaults)
        XCTAssertEqual(AiringLog.fullDays(defaults: defaults).count, 1)
        AiringLog.toggle(hour: 21, plan: plan, defaults: defaults)
        XCTAssertTrue(AiringLog.fullDays(defaults: defaults).isEmpty)
        defaults.removePersistentDomain(forName: "wandklar.tests")
    }

    func testPlannerSteps() {
        var facts = SpotPlanner.Facts(checkCount: 1, causeAnswered: 0, topCause: .ventilation, airingActive: false,
                                      diyAllowed: true, needsPro: false, isTenant: true, landlordNotified: false,
                                      manualDone: [], isResolved: false)
        XCTAssertEqual(SpotPlanner.steps(facts), ["photo", "cause", "air", "remove", "landlord", "recheck", "resolve"])
        XCTAssertEqual(SpotPlanner.current(facts), "cause")
        facts.causeAnswered = 6
        facts.airingActive = true
        facts.manualDone = ["remove"]
        XCTAssertEqual(SpotPlanner.current(facts), "landlord")

        let leak = SpotPlanner.Facts(checkCount: 2, causeAnswered: 5, topCause: .leak, airingActive: false,
                                     diyAllowed: false, needsPro: true, isTenant: false, landlordNotified: false,
                                     manualDone: ["pro"], isResolved: false)
        XCTAssertEqual(SpotPlanner.steps(leak), ["photo", "cause", "pro", "recheck", "resolve"])
        XCTAssertEqual(SpotPlanner.current(leak), "resolve")
        XCTAssertEqual(SpotPlanner.progress(leak), 0.8, accuracy: 0.001)
    }

    func testDefectLetterContainsTheFacts() {
        let text = DefectLetter.text(DefectLetter.Input(
            roomTitle: "Schlafzimmer", label: "Ecke", description: "Dunkle Flecken auf der Tapete.",
            firstSeen: Date(timeIntervalSince1970: 1_780_000_000), photoCount: 3, areaCm2: 600
        ))
        XCTAssertTrue(text.contains("Schlafzimmer (Ecke)"))
        XCTAssertTrue(text.contains("Dunkle Flecken auf der Tapete."))
        XCTAssertTrue(text.contains("3"))
        XCTAssertFalse(text.contains("%@"))
        // Nr. 37: Kein Text geht ohne Vorbehalt hinaus. Verdacht statt Tatsache, Fläche ohne Scheinzahl.
        XCTAssertTrue(text.contains(T("letter.reservation")))
        XCTAssertTrue(text.contains(T("letter.subject")))
        XCTAssertFalse(text.contains("600"))
        let measured = DefectLetter.text(DefectLetter.Input(
            roomTitle: "Bad", label: "", description: "", firstSeen: .now, photoCount: 1,
            areaCm2: 600, areaMeasured: true))
        XCTAssertTrue(measured.contains("600"))
        XCTAssertTrue(measured.contains(T("letter.reservation")))
        for kind in FindingKind.allCases where kind != .other {
            XCTAssertNotEqual(kind.suspectedTitle, kind.title, "\(kind) braucht einen Vorbehalt")
        }
    }

    func testAreaTexts() {
        XCTAssertEqual(AreaText.shareOfLimit(2500), 0.5, accuracy: 0.001)
        XCTAssertEqual(AreaText.shareOfLimit(9000), 1)
        XCTAssertNotEqual(AreaText.comparison(100), AreaText.comparison(6000))
    }

    func testContextHasNoPersonalData() {
        let context = AppRecipe.context(answers: OnboardingAnswers(values: ["housing": "rent", "household": "kids,none"]))
        XCTAssertEqual(Set(context.keys), ["housing", "sensitive"])
        XCTAssertEqual(context["sensitive"], "baby or small children")
    }

    // MARK: Runde 1: ehrlicher Befund

    func testAlternativesExcludeTheMainFinding() throws {
        var analysis = try demo()
        XCTAssertEqual(analysis.alternatives.count, 2)
        analysis.alternativesRaw?.append(Alternative(kind: "mold", tellApart: "gleich"))
        XCTAssertEqual(analysis.alternatives.count, 2)
        analysis.alternativesRaw = nil
        XCTAssertTrue(analysis.alternatives.isEmpty)
    }

    func testCausesAreCoarseLevels() {
        XCTAssertEqual(CauseCheck.Likelihood(percent: 70), .likely)
        XCTAssertEqual(CauseCheck.Likelihood(percent: 30), .possible)
        XCTAssertEqual(CauseCheck.Likelihood(percent: 5), .unlikely)
    }

    func testDemoTitleNamesNoSpecies() throws {
        XCTAssertFalse(try demo().finding.title.localizedCaseInsensitiveContains("schwarz"))
    }

    func testAreaRange() {
        let b = AreaText.bounds(600)
        XCTAssertEqual(b.low, 420)
        XCTAssertEqual(b.high, 840)
        XCTAssertTrue(AreaText.mayExceedLimit(4000))
        XCTAssertFalse(AreaText.mayExceedLimit(1000))
        XCTAssertFalse(AreaText.mayExceedLimit(6000))
    }

    /// Freigabetest: Eine geschätzte Fläche knapp unter der Grenze gibt keine Entwarnung, eine fehlende auch nicht.
    func testEstimatedAreaNearLimitNeverAllowsDIY() throws {
        var near = try demo()
        near.areaCm2 = 4000
        XCTAssertTrue(Rules.needsProfessional(near, sensitive: false))
        XCTAssertFalse(Rules.diyRemovalAllowed(near, sensitive: false))
        var unknown = try demo()
        unknown.areaCm2 = 0
        XCTAssertFalse(Rules.diyRemovalAllowed(unknown, sensitive: false))
    }

    /// Nachgemessen: Dann zählt die Zahl, nicht die Spanne, und alte Befunde ohne Feld bleiben lesbar.
    func testMeasuredAreaReplacesEstimate() throws {
        var spot = try demo()
        XCTAssertFalse(spot.isMeasured)
        spot.setMeasured(widthCm: 60, heightCm: 60) // 3600 cm²: geschätzt wäre das "könnte über 0,5 m² sein"
        XCTAssertTrue(spot.isMeasured)
        XCTAssertEqual(spot.areaCm2, 3600)
        XCTAssertFalse(spot.mayExceedAreaLimit)
        XCTAssertTrue(Rules.diyRemovalAllowed(spot, sensitive: false))
        let data = try JSONEncoder().encode(spot)
        XCTAssertTrue(try JSONDecoder().decode(MoldAnalysis.self, from: data).isMeasured)
        spot.setMeasured(widthCm: 80, heightCm: 70)
        XCTAssertTrue(Rules.needsProfessional(spot, sensitive: false))
    }

    /// Bei 20 °C und 5 Grad kälterer Ecke darf die Raumluft höchstens etwa 58 % haben.
    func testMaxRoomHumidityAndAiring() {
        XCTAssertEqual(Climate.maxRoomHumidity(temperature: 20), 58)
        XCTAssertTrue(Climate.airingHelps(insideTemperature: 20, insideHumidity: 60, outsideTemperature: 5, outsideHumidity: 85))
        XCTAssertFalse(Climate.airingHelps(insideTemperature: 20, insideHumidity: 40, outsideTemperature: 22, outsideHumidity: 70))
    }

    /// Messlatte Nr. 37: „wird kleiner“ nur bei zwei Flächen gleicher Herkunft, sonst „nicht vergleichbar“.
    func testTrendNeedsTheSameAreaSource() throws {
        XCTAssertEqual(trend(900, 400, measured: (false, false)), .shrinking)
        XCTAssertEqual(trend(900, 400, measured: (true, true)), .shrinking)
        XCTAssertEqual(trend(900, 400, measured: (false, true)), .notComparable)
        XCTAssertEqual(trend(400, 900, measured: (true, false)), .notComparable)
        XCTAssertNil(Growth.percentChange(.init(areaCm2: 900), .init(areaCm2: 400, measured: true)))
        // Nichts mehr zu sehen bleibt „nicht mehr sichtbar“, egal woher die alte Zahl stammt.
        XCTAssertEqual(trend(900, 0, measured: (true, false)), .gone)

        // Am gespeicherten Verlauf einer Stelle: zweites Foto nachgemessen, also kein Trend.
        let estimated = try demo()
        var measured = estimated
        measured.setMeasured(widthCm: 20, heightCm: 20)
        let container = try ModelContainer(for: Spot.self, SpotCheck.self, ClimateReading.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        let spot = Spot(room: .bedroom, label: "Ecke", kind: .mold)
        context.insert(spot)
        for (analysis, date) in [(estimated, Date.now.addingTimeInterval(-7 * 86_400)), (measured, Date.now)] {
            let check = SpotCheck(analysis: analysis, photo: nil, date: date)
            context.insert(check)
            check.spot = spot
        }
        try context.save()
        XCTAssertEqual(spot.trend, .notComparable)
        XCTAssertNotEqual(spot.timeline[0].areaSource, spot.timeline[1].areaSource)
    }

    /// Dringlichkeit und Entwicklung widersprechen sich nicht: ein Satz verbindet beides.
    func testUrgencyExplainsItselfAndTheTrend() throws {
        let analysis = try demo()
        XCTAssertFalse(Rules.urgencyReason(analysis, sensitive: false).isEmpty)
        var calm = analysis
        calm.urgency = Urgency.observe.rawValue
        XCTAssertEqual(Rules.urgency(calm, sensitive: true), .actSoon)
        XCTAssertEqual(Rules.urgencyReason(calm, sensitive: true), T("urg.reason.sensitive"))
        XCTAssertEqual(Rules.urgencyReason(calm, sensitive: false), Urgency.observe.detail)
        XCTAssertNotNil(Rules.urgencyTrendNote(.actSoon, trend: .shrinking))
        XCTAssertNotNil(Rules.urgencyTrendNote(.observe, trend: .growing))
        XCTAssertNil(Rules.urgencyTrendNote(.observe, trend: .shrinking))
        XCTAssertNil(Rules.urgencyTrendNote(.actNow, trend: .stable))
    }

    // MARK: Sicherheit beim Selbst-Entfernen

    /// Ohne Antwort auf „Wer wohnt bei Ihnen?“ nimmt die App nicht an, dass niemand betroffen ist.
    func testUnansweredHouseholdBlocksGuide() throws {
        XCTAssertFalse(Rules.householdKnown(OnboardingAnswers(values: [:])))
        XCTAssertFalse(Rules.householdKnown(OnboardingAnswers(values: ["household": ""])))
        XCTAssertTrue(Rules.householdKnown(OnboardingAnswers(values: ["household": "none"])))
        XCTAssertFalse(Rules.diyRemovalAllowed(try demo(), sensitive: false, householdKnown: false))
        XCTAssertTrue(Rules.diyRemovalAllowed(try demo(), sensitive: false, householdKnown: true))
    }

    func testGuideNeedsClearSurfaceCase() throws {
        var unsure = try demo()
        unsure.confidence = "low"
        XCTAssertFalse(Rules.diyRemovalAllowed(unsure, sensitive: false))
        var depth = try demo()
        depth.depth = "unknown"
        XCTAssertFalse(Rules.diyRemovalAllowed(depth, sensitive: false))
    }

    /// Feuer, empfindliche Menschen und Mischen von Reinigern stehen immer dabei, auch wenn die KI nichts dazu sagt.
    func testGuideAlwaysCarriesSafetyNotes() {
        XCTAssertEqual(Rules.removalSafetyNotes.count, 5)
        XCTAssertEqual(Set(Rules.removalSafetyNotes), [T("guide.safety.gear"), T("guide.safety.fire"), T("guide.safety.people"), T("guide.safety.mix"), T("guide.material")])
        XCTAssertFalse(Rules.removalSafetyNotes.contains { $0.hasPrefix("guide.") })
    }

    /// Profil: Der Schutz fällt nie still weg, „Nichts davon“ und die anderen Antworten schließen sich aus.
    @MainActor
    func testHouseholdAnswerIsNeverEmpty() {
        XCTAssertEqual(AnswerPage.selection(["kids"], tapping: "kids", multiple: true), ["kids"])
        XCTAssertEqual(AnswerPage.selection(["kids"], tapping: "lungs", multiple: true), ["kids", "lungs"])
        XCTAssertEqual(AnswerPage.selection(["kids", "lungs"], tapping: "none", multiple: true), ["none"])
        XCTAssertEqual(AnswerPage.selection(["none"], tapping: "kids", multiple: true), ["kids"])
        XCTAssertEqual(AnswerPage.selection(["rent"], tapping: "own_flat", multiple: false), ["own_flat"])
    }

    // MARK: Mängelanzeige

    private func letter(_ comparison: Growth.Comparison?) -> String {
        DefectLetter.text(DefectLetter.Input(roomTitle: "Bad", label: "", description: "", firstSeen: Date(timeIntervalSince1970: 1_780_000_000),
                                             photoCount: 2, comparison: comparison, lastSeen: Date(timeIntervalSince1970: 1_780_600_000), areaCm2: 600))
    }

    func testLetterClaimsOnlyWhatPhotosShow() {
        let first = Date(timeIntervalSince1970: 1_780_000_000).longDay, last = Date(timeIntervalSince1970: 1_780_600_000).longDay
        let grown = T("letter.trend.growing", first, last), still = T("letter.trend.still", last)
        XCTAssertTrue(letter(.init(trend: .growing, basis: .outlines)).contains(grown))
        XCTAssertTrue(letter(.init(trend: .growing, basis: .measured)).contains(T("letter.trend.measured", first, last)))
        XCTAssertTrue(letter(.init(trend: .unclear, basis: .estimate)).contains(still))
        XCTAssertFalse(letter(nil).contains(still))
        XCTAssertFalse(letter(.init(trend: .notComparable, basis: .none)).contains(grown))
        // Aus zwei groben Schätzungen wird im Brief kein Wachstum.
        XCTAssertFalse(letter(.init(trend: .growing, basis: .estimate)).contains(grown))
    }

    func testDeadlineKeepsOwnText() {
        let today = Date(timeIntervalSince1970: 1_780_000_000)
        let old = DefectLetter.deadline(from: today, days: 14).longDay, new = DefectLetter.deadline(from: today, days: 21).longDay
        var text = DefectLetter.text(DefectLetter.Input(roomTitle: "Bad", label: "", description: "", firstSeen: today, photoCount: 1,
                                                        areaCm2: 0, deadlineDays: 14, today: today))
        XCTAssertTrue(text.contains(old))
        text += "\nEigener Satz."
        text = DefectLetter.replacing(old, with: new, in: text)
        XCTAssertTrue(text.contains(new))
        XCTAssertFalse(text.contains(old))
        XCTAssertTrue(text.hasSuffix("Eigener Satz."))
        // Der Name ersetzt den Platzhalter und lässt sich weiter ändern.
        text = DefectLetter.replacingLine(DefectLetter.signature(""), with: DefectLetter.signature("M"), in: text)
        text = DefectLetter.replacingLine(DefectLetter.signature("M"), with: DefectLetter.signature("Mika Muster"), in: text)
        XCTAssertTrue(text.contains("\nMika Muster\n"))
        XCTAssertFalse(text.contains(T("letter.name")))
    }

    // MARK: Lüften

    func testOutsideCheckNeedsBothValues() {
        XCTAssertNil(Climate.outsideAnswer(insideTemperature: 20, insideHumidity: 60, outsideTemperature: nil, outsideHumidity: nil))
        XCTAssertNil(Climate.outsideAnswer(insideTemperature: 20, insideHumidity: 60, outsideTemperature: 5, outsideHumidity: nil))
        XCTAssertEqual(Climate.outsideAnswer(insideTemperature: 20, insideHumidity: 60, outsideTemperature: 5, outsideHumidity: 85), true)
        XCTAssertEqual(Climate.outsideAnswer(insideTemperature: 20, insideHumidity: 40, outsideTemperature: 22, outsideHumidity: 70), false)
    }

    // MARK: Prüfrunde 24.12.2026

    /// Die KI nennt Schimmel nur als Art, nicht im Ja/Nein-Feld: Die Schutzregeln gelten trotzdem.
    func testEitherMoldSignalCounts() throws {
        var analysis = try demo()
        analysis.moldLikely = false
        XCTAssertTrue(Rules.moldSuspected(analysis))
        XCTAssertTrue(Rules.needsProfessional(analysis, sensitive: true))
        analysis.urgency = Urgency.observe.rawValue
        XCTAssertEqual(Rules.urgency(analysis, sensitive: true), .actSoon)
        analysis.finding.kind = FindingKind.crack.rawValue
        XCTAssertFalse(Rules.moldSuspected(analysis))
    }

    /// Ein harmloser wirkendes neues Foto öffnet die Selbst-Anleitung nicht, eine eigene Messung schon.
    func testEarlierPhotoKeepsProfessionals() throws {
        var large = try demo()
        large.areaCm2 = 6000
        let small = try demo()
        XCTAssertTrue(Rules.diyRemovalAllowed(small, sensitive: false))
        XCTAssertFalse(Rules.diyRemovalAllowed(small, sensitive: false, earlier: [large]))
        var measured = small
        measured.setMeasured(widthCm: 20, heightCm: 20)
        XCTAssertTrue(Rules.diyRemovalAllowed(measured, sensitive: false, earlier: [large]))
        // War die große Fläche selbst gemessen oder das Material befallen, bleibt es bei Fachleuten.
        var measuredLarge = large
        measuredLarge.setMeasured(widthCm: 80, heightCm: 80)
        XCTAssertFalse(Rules.diyRemovalAllowed(measured, sensitive: false, earlier: [measuredLarge]))
        var deep = small
        deep.depth = "into_material"
        XCTAssertFalse(Rules.diyRemovalAllowed(measured, sensitive: false, earlier: [deep]))
    }

    func testGrowingOrDueSpotIsNotReadyToClose() {
        var facts = SpotPlanner.Facts(checkCount: 2, causeAnswered: 5, topCause: .leak, airingActive: false,
                                      diyAllowed: false, needsPro: true, isTenant: false, landlordNotified: false,
                                      manualDone: ["pro"], isResolved: false)
        XCTAssertEqual(SpotPlanner.current(facts), "resolve")
        facts.growing = true
        XCTAssertEqual(SpotPlanner.current(facts), "recheck")
        facts.growing = false
        facts.checkDue = true
        XCTAssertEqual(SpotPlanner.current(facts), "recheck")
    }

    @MainActor
    func testReopenAndSinglePhotoDelete() throws {
        let container = try ModelContainer(for: Spot.self, SpotCheck.self, ClimateReading.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        let spot = Spot(room: .bathroom, label: "Fuge", kind: .mold)
        context.insert(spot)
        var stain = try demo()
        stain.finding.kind = FindingKind.dampStain.rawValue
        for (analysis, days) in [(stain, 7.0), (try demo(), 0.0)] {
            let check = SpotCheck(analysis: analysis, photo: nil, date: Date.now.addingTimeInterval(-days * 86_400))
            context.insert(check)
            check.spot = spot
        }
        try context.save()
        XCTAssertEqual(spot.earlierAnalyses.count, 1)
        spot.remove(try XCTUnwrap(spot.latest), from: context)
        try context.save()
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<SpotCheck>()), 1)
        XCTAssertEqual(spot.kind, .dampStain)
        spot.remove(try XCTUnwrap(spot.latest), from: context)
        XCTAssertEqual(spot.checks.count, 1, "das letzte Foto bleibt")

        spot.doneSteps = ["remove", "pro"]
        spot.reopen()
        XCTAssertEqual(spot.doneSteps, ["remove", "pro"], "offene Stelle: nichts zurücksetzen")
        spot.resolvedAt = .now
        spot.reopen()
        XCTAssertFalse(spot.isResolved)
        XCTAssertTrue(spot.doneSteps.isEmpty)
    }

    /// Kringel und Messung gelten für dieselben Fotos weiter, für neue nicht.
    @MainActor
    func testDraftSurvivesAQuestionButNotANewPhoto() throws {
        let draft = FindingDraft(), photo = UUID()
        var measured = try demo()
        measured.setMeasured(widthCm: 30, heightCm: 10)
        draft.keep(outline: circle(0.2), analysis: measured, for: photo)
        let answer = try demo()
        XCTAssertEqual(draft.applied(to: answer, for: photo).areaCm2, 300)
        XCTAssertTrue(draft.applied(to: answer, for: photo).isMeasured)
        XCTAssertNotNil(draft.outline(for: photo))
        let next = UUID()
        XCTAssertEqual(draft.applied(to: answer, for: next), answer)
        XCTAssertNil(draft.outline(for: next))
    }

    func testMeasureFieldAcceptsOnlyRealSizes() {
        XCTAssertEqual(MeasureSheet.centimeters("12,5"), 12.5)
        XCTAssertEqual(MeasureSheet.centimeters(" 40 "), 40)
        for bad in ["", "0", "-3", "abc", "5000", "nan"] { XCTAssertNil(MeasureSheet.centimeters(bad), bad) }
    }

    func testLetterSubjectAndPhotoCount() {
        func text(photos: Int, mold: Bool) -> String {
            DefectLetter.text(DefectLetter.Input(roomTitle: "Flur", label: "", description: "", firstSeen: .now, photoCount: photos,
                                                 areaCm2: 0, moldSuspected: mold))
        }
        XCTAssertTrue(text(photos: 1, mold: false).contains(T("letter.subject.other")))
        XCTAssertFalse(text(photos: 1, mold: false).contains(T("letter.subject")))
        XCTAssertTrue(text(photos: 1, mold: true).contains(T("letter.seen.one", Date.now.longDay)))
        XCTAssertTrue(text(photos: 4, mold: true).contains(T("letter.seen", Date.now.longDay, "4")))
    }

    func testOldReadingIsNotNow() {
        XCTAssertTrue(Climate.isCurrent(.now))
        XCTAssertFalse(Climate.isCurrent(Date.now.addingTimeInterval(-2 * 86_400)))
        for month in 1...12 { XCTAssertTrue((5...20).contains(AiringPlan.minutes(month: month))) }
    }

    // MARK: Alles löschen

    @MainActor
    func testDeleteAllRemovesEverything() throws {
        let container = try ModelContainer(for: Spot.self, SpotCheck.self, ClimateReading.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        let spot = Spot(room: .bedroom, label: "Ecke", kind: .mold)
        context.insert(spot)
        let check = SpotCheck(analysis: try demo(), photo: Data([1, 2, 3]))
        context.insert(check)
        check.spot = spot
        context.insert(ClimateReading(room: .bedroom, humidity: 60, temperature: 20))
        try context.save()
        let suite = "wandklar.tests.delete"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        for key in [DefectPDF.senderNameKey, DefectPDF.senderAddressKey, AiringLog.activeKey, AiringLog.peopleKey] { defaults.set("x", forKey: key) }
        Wandklar.AppLanguage.choose("fr", defaults: defaults)
        let url = try XCTUnwrap(DefectPDF.make(senderName: "Mika", senderAddress: "", text: "Text", photos: [], fileName: "Test"))
        XCTAssertTrue(FileManager.default.fileExists(atPath: url.path))
        let fake = FakeReminders(.sure)

        LocalData.deleteAll(context: context, badges: BadgeStore(badges: AppRecipe.badges, storageKey: "tests.badges"),
                            reminders: ReminderCenter(system: fake), defaults: defaults)

        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Spot>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<SpotCheck>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<ClimateReading>()), 0)
        XCTAssertTrue((defaults.persistentDomain(forName: suite) ?? [:]).isEmpty)
        XCTAssertFalse(FileManager.default.fileExists(atPath: url.path))
        XCTAssertTrue(Set(CheckReminder.ids(for: spot.id) + AiringLog.reminderIDs).isSubset(of: Set(fake.cancelled)))
        XCTAssertEqual(fake.deliveredCleared, 1, "zugestellte Mitteilungen nennen die Stelle")
    }
}

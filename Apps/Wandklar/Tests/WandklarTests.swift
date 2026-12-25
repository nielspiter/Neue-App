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

    func testGrowthTrend() {
        // Selbst gemessen: ab 20 % Unterschied größer oder kleiner, mit Prozent.
        XCTAssertEqual(Growth.trend(previous: 500, latest: 650, previousMeasured: true, latestMeasured: true), .growing)
        XCTAssertEqual(Growth.trend(previous: 500, latest: 540, previousMeasured: true, latestMeasured: true), .stable)
        XCTAssertEqual(Growth.trend(previous: 500, latest: 300, previousMeasured: true, latestMeasured: true), .shrinking)
        XCTAssertEqual(Growth.percentChange(previous: 400, latest: 500, previousMeasured: true, latestMeasured: true), 25)
        // Aus Fotos geschätzt: nur ein Wechsel der Größenklasse zählt, nie eine Prozentzahl.
        XCTAssertEqual(Growth.trend(previous: 500, latest: 650), .stable) // beide etwa DIN A4
        XCTAssertEqual(Growth.trend(previous: 500, latest: 1500), .growing)
        XCTAssertEqual(Growth.trend(previous: 500, latest: 100), .shrinking)
        XCTAssertNil(Growth.percentChange(previous: 400, latest: 500))
        XCTAssertEqual(Growth.trend(previous: 500, latest: 0), .gone)
        XCTAssertEqual(Growth.trend(previous: 0, latest: 0), .unknown)
        XCTAssertNil(Growth.percentChange(previous: 0, latest: 500, previousMeasured: true, latestMeasured: true))
        // Ohne Messung keine Zahl in cm², nur Worte.
        XCTAssertFalse(AreaText.label(560, measured: false).contains("cm"))
        XCTAssertTrue(AreaText.label(560, measured: true).contains("560"))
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
        XCTAssertEqual(busy.minutes, 25)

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
            firstSeen: Date(timeIntervalSince1970: 1_780_000_000), photoCount: 3, trend: .growing, areaCm2: 600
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
            roomTitle: "Bad", label: "", description: "", firstSeen: .now, photoCount: 1, trend: .unknown,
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
        XCTAssertEqual(Growth.trend(previous: 900, latest: 400, previousMeasured: false, latestMeasured: false), .shrinking)
        XCTAssertEqual(Growth.trend(previous: 900, latest: 400, previousMeasured: true, latestMeasured: true), .shrinking)
        XCTAssertEqual(Growth.trend(previous: 900, latest: 400, previousMeasured: false, latestMeasured: true), .notComparable)
        XCTAssertEqual(Growth.trend(previous: 400, latest: 900, previousMeasured: true, latestMeasured: false), .notComparable)
        XCTAssertNil(Growth.percentChange(previous: 900, latest: 400, previousMeasured: false, latestMeasured: true))
        // Nichts mehr zu sehen bleibt „nicht mehr sichtbar“, egal woher die alte Zahl stammt.
        XCTAssertEqual(Growth.trend(previous: 900, latest: 0, previousMeasured: true, latestMeasured: false), .gone)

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
}

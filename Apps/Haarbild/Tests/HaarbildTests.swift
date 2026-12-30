import XCTest
import SwiftData
import PhotoCore
@testable import Haarbild

final class HaarbildTests: XCTestCase {
    /// Zu jeder Haarstruktur auf der Pflege-Seite liegt ein Foto im Paket.
    @MainActor
    func testEveryHairTypeHasAPhoto() {
        XCTAssertEqual(AppRecipe.hairTypes.count, 4)
        for type in AppRecipe.hairTypes {
            XCTAssertNotNil(Bundle.main.url(forResource: "haartyp-\(type.id)", withExtension: "jpg"), type.id)
        }
    }

    private func demo() throws -> HairAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoHairCheck", withExtension: "json"))
        return try JSONDecoder().decode(HairAnalysis.self, from: Data(contentsOf: url))
    }

    private func plan(_ values: [String: String]) -> HairPlan {
        HairPlan.make(from: OnboardingAnswers(values: values))
    }

    @MainActor
    func testPaywallNamesOnlyAComingCheckDate() {
        var p = plan([:])
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        p.startDate = start
        let next = p.nextCheck(after: start)
        XCTAssertEqual(HairPaywall.nextDate(plan: p, last: start, now: start), next)
        XCTAssertNil(HairPaywall.nextDate(plan: p, last: nil, now: start))
        XCTAssertNil(HairPaywall.nextDate(plan: p, last: start, now: next.addingTimeInterval(86_400)))
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.hairScale, .norwood)
        XCTAssertEqual(analysis.stageText, "2–3")
        XCTAssertEqual(analysis.visibleZones.map(\.zone), ["hairline", "top", "crown"])
        XCTAssertEqual(analysis.density(.top), 6.5)
        XCTAssertEqual(analysis.carePlan.count, 4)
    }

    func testUnusableAndMissingZones() throws {
        var analysis = try demo()
        analysis.issue = "looks_underage"
        XCTAssertFalse(analysis.isUsable)
        analysis.issue = "none"
        analysis.zones = analysis.zones.map { ZoneRating(zone: $0.zone, density: 0, comment: "") }
        analysis.scalp = "not_visible"
        analysis.hairCondition = nil
        XCTAssertFalse(analysis.isUsable, "Ohne Zone, Kopfhaut und Haarzustand kein Ergebnis")
        XCTAssertNil(analysis.density(.crown))
    }

    /// Nahaufnahme von Kopfhaut oder Längen: Ergebnis ja, aber zählt nicht für den Verlauf.
    func testCloseUpIsUsableButNotForTrend() throws {
        var analysis = try demo()
        XCTAssertNil(analysis.answer, "Ältere Checks ohne Antwort-Feld lesen sich weiter")
        analysis.zones = analysis.zones.map { ZoneRating(zone: $0.zone, density: 0, comment: "") }
        analysis.scalp = "flaky"
        analysis.answer = "Das sieht nach trockenen Schuppen aus."
        XCTAssertTrue(analysis.isUsable)
        XCTAssertFalse(analysis.hasZones)

        let container = try ModelContainer(for: HairCheck.self, Treatment.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        let full = HairCheck(date: .now.addingTimeInterval(-86_400 * 30), photo: nil, analysis: try demo())
        let closeUp = HairCheck(photo: nil, analysis: analysis)
        context.insert(full)
        context.insert(closeUp)
        XCTAssertTrue([closeUp, full].latestReliable === full)
    }

    func testIndexFallsBackToZones() throws {
        var analysis = try demo()
        analysis.densityIndex = 0
        XCTAssertEqual(analysis.index, (5.5 + 6.5 + 6.5) / 3, accuracy: 0.001)
    }

    func testLudwigLabels() {
        XCTAssertEqual(HairScale.ludwig.label(2), "II")
        XCTAssertEqual(HairScale.ludwig.label(9), "III")
        XCTAssertEqual(HairScale.norwood.maxStage, 7)
    }

    func testPlanFromAnswers() {
        let year = Calendar.current.component(.year, from: .now) - 40
        let p = plan(["concern": "top", "sex": "female", "birthYear": String(year), "onset": "sudden",
                      "hairType": "curly", "washes": "2", "care": "doctor,massage", "rhythm": "6"])
        XCTAssertEqual(p.age, 40)
        XCTAssertEqual(p.expectedScale, .ludwig)
        XCTAssertTrue(p.suggestsDoctor)
        XCTAssertEqual(p.rhythmWeeks, 6)
        XCTAssertEqual(p.checkDates.count, 5) // Woche 0, 6, 12, 18, 24
        let ids = p.routine.map(\.id)
        XCTAssertTrue(ids.contains("moisture"))
        XCTAssertTrue(ids.contains("loose"))
        XCTAssertTrue(ids.contains("doctor"))
        XCTAssertEqual(p.routine.first { $0.id == "wash" }?.timesPerWeek, 2)
    }

    func testPlanDefaults() {
        let p = plan([:])
        XCTAssertEqual(p.rhythmWeeks, 4)
        XCTAssertEqual(p.age, 30)
        XCTAssertEqual(p.expectedScale, .none)
        XCTAssertFalse(p.suggestsDoctor)
        XCTAssertEqual(p.checkDates.count, 7)
    }

    /// Vor dem ersten Ergebnis stehen nur noch vier Fragen; Haar und Pflege haben Vorgaben.
    func testQuestionnaireAsksOnlyWhatChangesTheFirstResult() {
        XCTAssertEqual(AppRecipe.questions.map(\.id), ["concern", "sex", "birthYear", "onset"])
        let p = plan(["concern": "temples", "sex": "male"])
        XCTAssertEqual(p.routine.map(\.id), ["massage", "wash", "heat"])
        // Eine Vorgabe geht nie als Angabe zur Auswertung.
        let context = AppRecipe.analysisContext(plan: p, previous: nil)
        XCTAssertNil(context["hair_type"])
        XCTAssertNil(context["washes_per_week"])
    }

    /// Antworten auf der Pflege-Seite ändern die Routine; Gelöschtes bleibt weg, Vorschläge aus Checks bleiben.
    func testCarePageAnswersChangeTheRoutine() {
        var p = plan(["concern": "temples", "sex": "male"])
        p.routine.removeAll { $0.id == "massage" }
        p.adopt([CareSuggestion(title: "Neu", detail: "", reason: "", frequency: "weekly")])
        p.answer { $0.hairType = "curly" }
        p.answer { plan in
            plan.washesPerWeek = 2
            plan.hasWashes = true
        }
        p.answer { $0.currentCare = ["doctor"] }
        XCTAssertEqual(p.routine.map(\.id), ["wash", "moisture", "heat", "doctor", "ai.neu"])
        XCTAssertEqual(p.routine.first?.timesPerWeek, 2)
        let context = AppRecipe.analysisContext(plan: p, previous: nil)
        XCTAssertEqual(context["hair_type"], "curly")
        XCTAssertEqual(context["washes_per_week"], "2")
        // Fragebogen wiederholt: Die Angaben bleiben.
        let again = plan(["concern": "crown", "sex": "male"]).keeping(p)
        XCTAssertEqual(again.hairType, "curly")
        XCTAssertEqual(again.washesPerWeek, 2)
        XCTAssertTrue(again.washesAnswered)
        XCTAssertEqual(again.currentCare, ["doctor"])
        XCTAssertTrue(again.routine.contains { $0.id == "doctor" })
    }

    /// Übernommene Vorschläge verschwinden nicht, wenn eine Antwort Grundschritte ergänzt, und bleiben auch nach neuem Fragebogen.
    func testAnswersNeverDropAdoptedSuggestions() {
        var p = plan(["concern": "temples", "sex": "male"])
        p.adopt(["Eins", "Zwei", "Drei", "Vier"].map { CareSuggestion(title: $0, detail: "", reason: "", frequency: "weekly") })
        let adopted = p.routine.filter(\.fromCheck).map(\.title)
        XCTAssertEqual(adopted, ["Eins", "Zwei", "Drei"], "Beim Übernehmen gilt die Höchstzahl")
        p.answer { $0.hairType = "curly" }
        p.answer { $0.currentCare = ["doctor"] }
        XCTAssertEqual(p.routine.filter(\.fromCheck).map(\.title), adopted)
        XCTAssertTrue(p.routine.contains { $0.id == "moisture" })
        XCTAssertEqual(plan(["concern": "crown", "sex": "male"]).keeping(p).routine.filter(\.fromCheck).map(\.title), adopted)
        p.answer { $0.hairType = "straight" }
        XCTAssertEqual(p.routine.filter(\.fromCheck).map(\.title), adopted)
    }

    /// Plan einer früheren Fassung: kein neues Feld, alle Antworten zählen weiter.
    func testOldPlanStillLoadsAndCountsAsAnswered() throws {
        let old = plan(["hairType": "wavy", "washes": "4", "care": "massage"])
        var fields = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(old)) as? [String: Any])
        fields["hasWashes"] = nil
        let loaded = try JSONDecoder().decode(HairPlan.self, from: JSONSerialization.data(withJSONObject: fields))
        XCTAssertTrue(loaded.washesAnswered)
        XCTAssertEqual(AppRecipe.analysisContext(plan: loaded, previous: nil)["washes_per_week"], "4")
    }

    func testAdoptReplacesOldSuggestions() throws {
        var p = plan(["sex": "male", "washes": "3"])
        let baseCount = p.routine.count
        let analysis = try demo()
        p.adopt(analysis.carePlan)
        XCTAssertLessThanOrEqual(p.routine.count, HairPlan.maxRoutine)
        // Gleicher Titel wird nicht doppelt übernommen.
        p.adopt([CareSuggestion(title: p.routine[0].title, detail: "", reason: "", frequency: "daily")])
        XCTAssertEqual(p.routine.filter { $0.title == p.routine[0].title }.count, 1)
        p.adopt(analysis.carePlan)
        XCTAssertTrue(p.routine.contains { $0.fromCheck })
        p.adopt([CareSuggestion(title: "Neu", detail: "", reason: "", frequency: "weekly")])
        XCTAssertEqual(p.routine.filter(\.fromCheck).map(\.title), ["Neu"])
        XCTAssertEqual(p.routine.count, baseCount + 1)
        XCTAssertEqual(p.routine.last?.timesPerWeek, 1)
    }

    func testFrequencyMapping() {
        let p = plan(["washes": "5"])
        XCTAssertEqual(p.timesPerWeek(for: "daily"), 7)
        XCTAssertEqual(p.timesPerWeek(for: "weekly"), 1)
        XCTAssertEqual(p.timesPerWeek(for: "per_wash"), 5)
    }

    func testTrendAndDeltas() throws {
        let before = try demo()
        var after = before
        after.zones = [ZoneRating(zone: "hairline", density: 4, comment: ""), ZoneRating(zone: "top", density: 7, comment: "")]
        let deltas = HairMath.zoneDeltas(from: before, to: after)
        XCTAssertEqual(deltas.map(\.zone), [.hairline, .top])
        XCTAssertEqual(HairMath.trend(deltas[0].change), .down)
        XCTAssertEqual(HairMath.trend(deltas[1].change), .stable)
        XCTAssertEqual(HairMath.trend(1.5), .up)
    }

    func testTooSoon() {
        XCTAssertFalse(HairMath.isTooSoon(last: nil))
        XCTAssertTrue(HairMath.isTooSoon(last: Date().addingTimeInterval(-5 * 24 * 3600)))
        XCTAssertFalse(HairMath.isTooSoon(last: Date().addingTimeInterval(-20 * 24 * 3600)))
    }

    func testContextHasNoPersonalNames() {
        let p = plan(["sex": "male", "concern": "temples"])
        let context = AppRecipe.analysisContext(plan: p, previous: nil)
        XCTAssertEqual(context["concern"], "receding temples")
        XCTAssertEqual(context["sex"], "male")
        XCTAssertNil(context["previous_density"])
    }

    func testDemoIsFirstComparison() throws {
        let analysis = try demo()
        XCTAssertEqual(analysis.comparable, "first")
        XCTAssertFalse(analysis.weakComparison)
    }

    @MainActor
    func testTreatmentsAndOldValuesStayOnDevice() throws {
        let container = try ModelContainer(for: Treatment.self, HairCheck.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        var components = DateComponents()
        components.year = 2026; components.month = 10; components.day = 1
        let start = Calendar(identifier: .gregorian).date(from: components)!
        let item = Treatment(name: "Shampoo", start: start)
        container.mainContext.insert(item)
        let check = HairCheck(photo: nil, analysis: try demo())
        container.mainContext.insert(check)
        let context = AppRecipe.analysisContext(plan: nil, previous: check, treatments: [item])
        XCTAssertNil(context["treatments"], "Behandlungen färben das Urteil und bleiben auf dem iPhone")
        XCTAssertNil(context["previous_density"])
        XCTAssertNil(context["previous_stage"])
        XCTAssertEqual(context["has_previous"], "yes")
    }

    /// Die Zustimmung zur KI-Auswertung wird nur im Bildschirmfoto-Werkzeug übersprungen, nie in der echten App.
    @MainActor
    func testCameraShotNeedsAllScreenshotArguments() throws {
        let name = "haarbild.test.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        XCTAssertFalse(ScreenshotSupport.showCamera(defaults: defaults))
        defaults.set(true, forKey: "shotCamera")
        XCTAssertFalse(ScreenshotSupport.showCamera(defaults: defaults), "ohne Bildschirmfoto-Lauf nie")
        defaults.set(true, forKey: "shotScan")
        XCTAssertFalse(ScreenshotSupport.showCamera(defaults: defaults))
        defaults.set(true, forKey: "shotConsent")
        XCTAssertTrue(ScreenshotSupport.showCamera(defaults: defaults))
        XCTAssertFalse(UserDefaults.standard.bool(forKey: "shotCamera"), "Testlauf startet ohne Bildschirmfoto-Argumente")
    }

    func testDensityLevelsInWords() {
        XCTAssertEqual(DensityLevel(8), .dense)
        XCTAssertEqual(DensityLevel(6.5), .medium)
        XCTAssertEqual(DensityLevel(4), .thin)
        XCTAssertEqual(DensityLevel(2), .veryThin)
        XCTAssertTrue(DensityLevel.thin < DensityLevel.dense)
    }

    func testVerdictIsHonest() throws {
        let before = try demo()
        XCTAssertEqual(HairMath.verdict(from: nil, to: before), .first)
        var same = before
        same.comparable = "yes"
        XCTAssertEqual(HairMath.verdict(from: before, to: same), .unchanged, "Gleiche Werte heißen unverändert")
        var slightly = same
        slightly.zones = before.zones.map { ZoneRating(zone: $0.zone, density: $0.density + 1, comment: "") }
        XCTAssertEqual(HairMath.verdict(from: before, to: slightly), .unchanged, "Kleine Schwankung ist keine Veränderung")
        var thinner = same
        thinner.zones = before.zones.map { ZoneRating(zone: $0.zone, density: $0.density - 2, comment: "") }
        XCTAssertEqual(HairMath.verdict(from: before, to: thinner), .thinner)
        thinner.comparable = "no"
        XCTAssertEqual(HairMath.verdict(from: before, to: thinner), .notComparable)
    }

    @MainActor
    func testCorrectedCheckIsNotCompared() throws {
        let container = try ModelContainer(for: HairCheck.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let analysis = try demo()
        let older = HairCheck(date: .now.addingTimeInterval(-86_400 * 30), photo: nil, analysis: analysis)
        let newer = HairCheck(photo: nil, analysis: analysis)
        container.mainContext.insert(older)
        container.mainContext.insert(newer)
        XCTAssertEqual([newer, older].latestReliable?.id, newer.id)
        newer.correction = CheckCorrection.wet.rawValue
        XCTAssertTrue(newer.isCorrected)
        XCTAssertEqual(newer.analysis?.comparable, "no")
        XCTAssertEqual([newer, older].latestReliable?.id, older.id)
        XCTAssertEqual(HairMath.verdict(from: older.analysis, to: try XCTUnwrap(newer.analysis)), .notComparable)
        newer.correction = ""
        XCTAssertFalse(newer.isCorrected)
    }

    /// Messlatte Nr. 37: ein nicht vergleichbarer Check erscheint nirgends als belastbar.
    /// Verlauf (Basis), Diagramm, Abzeichen und Bericht lesen dieselbe Grundmenge `forTrend`.
    func testUncertainCheckNeverCountsAsReliable() throws {
        let container = try ModelContainer(for: HairCheck.self, Treatment.self, CareLog.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        let good = HairCheck(date: .now.addingTimeInterval(-86_400 * 60), photo: nil, analysis: try demo())
        var wet = try demo()
        wet.comparable = "no"
        let notComparable = HairCheck(date: .now.addingTimeInterval(-86_400 * 30), photo: nil, analysis: wet)
        let corrected = HairCheck(photo: nil, analysis: try demo())
        corrected.correction = CheckCorrection.wet.rawValue
        let imported = HairCheck(importedOn: .now.addingTimeInterval(-86_400 * 90), photos: [.hairline: Data([1])])
        for check in [good, notComparable, corrected, imported] { context.insert(check) }

        let newestFirst = [corrected, notComparable, good, imported]
        XCTAssertTrue(newestFirst.latestReliable === good, "Basis für den nächsten Vergleich ist nur ein belastbarer Check")
        XCTAssertEqual(newestFirst.forTrend.count, 1, "Diagramm, Abzeichen und Bericht zählen dieselbe Grundmenge")
        XCTAssertFalse(notComparable.countsForTrend)
        XCTAssertNotNil(notComparable.trendExclusion, "Zeile und Bericht nennen den Grund")
        XCTAssertNotNil(corrected.trendExclusion)
        XCTAssertNotNil(imported.trendExclusion)
        XCTAssertNil(good.trendExclusion)
    }

    /// Messlatte Nr. 37/38: Diagramm und Ergebnis widersprechen sich nie.
    /// Kleine Schwankung (unter 1,5) = „Kein Unterschied“ im Ergebnis und keine neue Stufe im Diagramm.
    func testChartNeverContradictsResult() throws {
        func check(_ days: Int, _ density: Double, comparable: String = "yes") throws -> HairCheck {
            var analysis = try demo()
            analysis.zones = HairZone.allCases.map { ZoneRating(zone: $0.rawValue, density: density, comment: "") }
            analysis.comparable = comparable
            return HairCheck(date: .now.addingTimeInterval(Double(-86_400 * days)), photo: nil, analysis: analysis)
        }
        let container = try ModelContainer(for: HairCheck.self, Treatment.self, CareLog.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        let first = try check(90, 5.0)         // licht
        let small = try check(60, 6.0)         // +1,0: DensityLevel wäre „mittel“, Ergebnis sagt aber „kein Unterschied“
        let wet = try check(45, 8.0, comparable: "no")
        let clear = try check(30, 7.6)         // +1,6 gegenüber dem letzten belastbaren Check: noch nicht bestätigt
        let again = try check(15, 8.6)
        let proof = try check(0, 8.6)          // drei Checks in Folge deutlich dichter: jetzt wechselt die Stufe
        for item in [first, small, wet, clear, again, proof] { context.insert(item) }

        XCTAssertEqual(HairMath.verdict(from: first.analysis, to: small.analysis!), .unchanged)
        let hairline = HairMath.chartPoints([first, small, wet, clear, again, proof]).filter { $0.zone == .hairline }
        XCTAssertEqual(hairline.map(\.level), [.thin, .thin, .thin, .thin, .thin, .dense])
        XCTAssertEqual(hairline.map(\.counts), [true, true, false, true, true, true], "Nicht vergleichbar: grau, ändert keine Stufe")
        XCTAssertEqual(HairMath.verdict(from: small.analysis, to: clear.analysis!), .denser)

        // Dasselbe Wort im Ergebnis (noch nicht gespeichert), in Liste/Arzt-Blatt (gespeichert) und im Fahrplan.
        let all = [first, small, wet, clear, again, proof]
        for item in all {
            let history = all.filter { $0 !== item }
            let inResult = HairMath.heldLevels(new: item.analysis!, date: item.date, history: history)[.hairline]
            let inList = HairMath.heldLevels(of: item, in: all)[.hairline]
            let inChart = hairline.first { $0.date == item.date }?.level
            XCTAssertEqual(inResult, inChart, "Ergebnis und Fahrplan zeigen dasselbe Wort")
            XCTAssertEqual(inList, inChart, "Liste, Arzt-Blatt und Fahrplan zeigen dasselbe Wort")
        }
        // Der rohe Wert von „small“ wäre „mittel“, gezeigt wird die gehaltene Stufe „licht“.
        XCTAssertEqual(DensityLevel(6.0), .medium)
        XCTAssertEqual(HairMath.heldLevels(new: small.analysis!, date: small.date, history: [first])[.hairline], .thin)
    }
}

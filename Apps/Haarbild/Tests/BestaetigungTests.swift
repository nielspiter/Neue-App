import XCTest
import SwiftData
import PhotoCore
@testable import Haarbild

/// Prüfung vom 28.12.2026: Eine Veränderung zählt erst, wenn passende Checks sie bestätigen (N1 bis N4), dazu die kleinen Mängel K1 bis K9.
@MainActor
final class BestaetigungTests: XCTestCase {
    private let calendar = Calendar.current

    private func day(_ offset: Int, from date: Date = .now) -> Date { calendar.date(byAdding: .day, value: offset, to: date) ?? date }

    private func rated(_ values: [Double], confidence: String = "medium", comparable: String = "yes", capture: String? = "good",
                       issues: [String] = []) -> HairAnalysis {
        HairAnalysis(usable: true, issue: "none", confidence: confidence, scale: "norwood", stageLow: 2, stageHigh: 3, densityIndex: 0,
                     zones: zip(HairZone.allCases, values).map { ZoneRating(zone: $0.rawValue, density: $1, comment: "") },
                     pattern: "", hairType: "", scalp: "healthy", scalpNote: "", carePlan: [], changeVsPrevious: "",
                     comparable: comparable, comparableNote: "", seeDoctor: false, doctorReason: "", summary: "", note: "",
                     capture: capture, captureIssues: issues)
    }

    /// Reihe alle vier Wochen; nur der Ansatz ändert sich.
    private func hairline(_ values: [Double]) -> [HairMath.State] {
        HairMath.states(values.enumerated().map { index, value in
            HairMath.LevelEntry(date: day(index * 28), analysis: rated([value, 7, 7]), counts: true)
        })
    }

    private func check(_ offset: Int, _ values: [Double], confidence: String = "medium", comparable: String = "yes",
                       capture: String? = "good", issues: [String] = []) -> HairCheck {
        HairCheck(date: day(offset), photo: Data([1]), extraPhotos: [Data([1]), Data([1])],
                  analysis: rated(values, confidence: confidence, comparable: comparable, capture: capture, issues: issues))
    }

    private func store() throws -> (ModelContainer, ModelContext) {
        let container = try ModelContainer(for: HairCheck.self, Treatment.self, CareLog.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        return (container, container.mainContext)
    }

    private func plan(_ values: [String: String] = [:], start: Date = .now) -> HairPlan {
        HairPlan.make(from: OnboardingAnswers(values: values), now: start)
    }

    // MARK: N1 Bestätigen

    func testOneOutlierIsNeverThinner() {
        let states = hairline([7, 7, 7, 4, 7, 7])
        XCTAssertEqual(states.map(\.change.verdict), [.first, .unchanged, .unchanged, .pending, .unchanged, .unchanged])
        XCTAssertEqual(states[3].change.trends[.hairline], .unsure)
        XCTAssertEqual(states[3].change.title, T("verdict.pending"))
        XCTAssertEqual(Set(states.compactMap { $0.levels[.hairline] }), [.medium], "auch die Stufe bleibt stehen")
    }

    func testTwoMatchingChecksInARowConfirm() {
        let states = hairline([7, 7, 7, 4, 4])
        XCTAssertEqual(states.map(\.change.verdict), [.first, .unchanged, .unchanged, .pending, .thinner])
        XCTAssertEqual(states[4].change.zone, .hairline)
        XCTAssertEqual(states[4].levels[.hairline], .thin)
        XCTAssertEqual(hairline([4, 4, 4, 7, 7]).last?.change.verdict, .denser, "dieselbe Regel in beide Richtungen")
    }

    func testUncertainPhotosNeverConfirm() {
        for weak in [rated([5, 7, 7], comparable: "partly"), rated([5, 7, 7], confidence: "low"), rated([5, 7, 7], capture: "partly")] {
            let list = [rated([7, 7, 7]), weak, weak, weak].enumerated().map {
                HairMath.LevelEntry(date: day($0.offset * 28), analysis: $0.element, counts: $0.element.countsForTrend)
            }
            let states = HairMath.states(list)
            XCTAssertEqual(states.map(\.change.verdict), [.first, .pending, .pending, .pending])
            XCTAssertEqual(states.last?.levels[.hairline], .medium)
            XCTAssertNotNil(weak.weakReason, "der Grund steht dabei")
        }
        XCTAssertTrue(rated([5, 7, 7], capture: "partly", issues: ["wet"]).weakReason?.contains(T("capture.wet")) == true)
    }

    /// Zwei Fotos innerhalb von zwei Wochen sind ein Termin, keine Bestätigung.
    func testAProbeAfterAFewDaysConfirmsNothing() {
        let entries = [(0, 7.0), (28, 7), (56, 4), (59, 4)].map {
            HairMath.LevelEntry(date: day($0.0), analysis: rated([$0.1, 7, 7]), counts: true)
        }
        let states = HairMath.states(entries)
        XCTAssertEqual(states.last?.change.verdict, .pending)
        XCTAssertEqual(states.last?.appointments, 3)
    }

    /// Feste Zufallsreihe mit unverändertem Haar unter der größten Streuung des Prüfers (0,75 je Bereich, 0,5 gemeinsames Licht).
    /// Mit der alten Regel meldeten 98 % der Halbjahre mindestens einmal etwas Falsches.
    func testFixedRandomSeriesStaysUnderTenPercent() {
        var random = Noise(state: 28_122_026)
        let rounds = 3_000
        for start in [7.0, 6.5] {
            var wrong = 0
            for _ in 0..<rounds {
                let states = HairMath.states((0..<7).map { index in
                    let light = random.next() * 0.5
                    let values = HairZone.allCases.map { _ in min(max((start + light + random.next() * 0.75).rounded(), 1), 10) }
                    return HairMath.LevelEntry(date: day(index * 28), analysis: rated(values), counts: true)
                })
                if states.contains(where: { $0.change.verdict == .thinner || $0.change.verdict == .denser }) { wrong += 1 }
            }
            XCTAssertLessThan(Double(wrong) / Double(rounds), 0.10, "Start bei \(start)")
        }
        // Gegenprobe: Ein echter Rückgang um drei Punkte ab dem vierten Check wird meist erkannt.
        var found = 0
        for _ in 0..<rounds {
            let states = HairMath.states((0..<7).map { index in
                let light = random.next() * 0.5
                let values = [index < 3 ? 7.0 : 4.0, 7, 7].map { min(max(($0 + light + random.next() * 0.5).rounded(), 1), 10) }
                return HairMath.LevelEntry(date: day(index * 28), analysis: rated(values), counts: true)
            })
            if states.last?.tracks[.hairline]?.trend == .down { found += 1 }
        }
        XCTAssertGreaterThan(Double(found) / Double(rounds), 0.85)
    }

    private struct Noise {
        var state: UInt64

        private mutating func unit() -> Double {
            state &+= 0x9E37_79B9_7F4A_7C15
            var z = state
            z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
            z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
            return Double((z ^ (z >> 31)) >> 11) / Double(UInt64(1) << 53)
        }

        /// Normalverteilt mit Streuung 1.
        mutating func next() -> Double {
            let a = max(unit(), 1e-12), b = unit()
            return (-2 * log(a)).squareRoot() * cos(2 * .pi * b)
        }
    }

    // MARK: N1 Geschnitten, gefärbt, rasiert

    func testChangedHairIsNotCompared() throws {
        let (container, context) = try store()
        let old = [check(-84, [7, 7, 7]), check(-56, [7, 7, 7])]
        old.forEach { context.insert($0) }
        let short = rated([4, 4, 4])
        let apart = HairMath.story(new: short, date: .now, history: old, changed: true)
        XCTAssertEqual(apart.verdict, .notComparable)
        let fresh = HairMath.story(new: short, date: .now, history: old, changed: true, restarts: true)
        XCTAssertEqual(fresh.verdict, .first)
        XCTAssertEqual(fresh.title, T("verdict.newStart"))
        XCTAssertNil(fresh.previousCheck, "Älteres gehört nicht mehr zur Reihe")
        XCTAssertEqual(fresh.levels[.hairline], .thin)
        withExtendedLifetime(container) {}
    }

    func testAMarkedHaircutCanBecomeTheNewStart() throws {
        let (container, context) = try store()
        let cut = check(-28, [4, 4, 4]), after = check(0, [4, 4, 4])
        let all = [check(-84, [7, 7, 7]), check(-56, [7, 7, 7]), cut, after]
        all.forEach { context.insert($0) }
        cut.correction = CheckCorrection.cut.rawValue
        XCTAssertFalse(cut.countsForTrend)
        XCTAssertTrue(cut.canStartNew)
        cut.startNew()
        XCTAssertTrue(cut.startsNew)
        XCTAssertFalse(cut.canStartNew)
        XCTAssertEqual(HairMath.story(of: after, in: all)?.verdict, .unchanged, "verglichen wird mit dem neuen Startbild")
        XCTAssertTrue(HairMath.crossesNewStart(all[0], after, in: all))
        XCTAssertNil(HairMath.pairTrend(all[0], after, zone: .hairline, in: all), "über den Schnitt hinweg kein Urteil")
        let pair = try XCTUnwrap(HairMath.comparePair(all, zone: .hairline))
        XCTAssertTrue(pair.before === cut && pair.after === after, "der Vorschlag bleibt in der laufenden Reihe")

        let wet = check(0, [4, 4, 4])
        context.insert(wet)
        wet.changes = HairChange.coloured.rawValue
        XCTAssertEqual(wet.trendExclusion, T("exclude.changed"))
        wet.correction = CheckCorrection.wet.rawValue
        XCTAssertFalse(wet.canStartNew, "ein nasses Foto wird kein Startbild")
        withExtendedLifetime(container) {}
    }

    // MARK: N2 Startbild

    func testTheStartPhotoIsCheckedAsStrictly() throws {
        let wet = rated([5, 4, 5], comparable: "first", capture: "poor", issues: ["wet"])
        XCTAssertTrue(wet.isTooWeakForStart(hasStart: false))
        XCTAssertTrue(rated([5, 4, 5], confidence: "low", comparable: "first").isTooWeakForStart(hasStart: false))
        XCTAssertTrue(rated([5, 4, 5], capture: "partly").isTooWeakForStart(hasStart: true, restarts: true))
        XCTAssertFalse(rated([5, 4, 5], capture: "partly").isTooWeakForStart(hasStart: true), "später zählt es, bestätigt aber nichts")
        XCTAssertFalse(rated([5, 4, 5], comparable: "first").isTooWeakForStart(hasStart: false))
        XCTAssertFalse(rated([0, 0, 0], capture: "poor").isTooWeakForStart(hasStart: false), "eine Nahaufnahme wird nie Startbild")

        let (container, context) = try store()
        let first = check(-28, [5, 4, 5], comparable: "first", capture: "poor", issues: ["wet"])
        context.insert(first)
        XCTAssertFalse(HairMath.hasStart([first]))
        let dry = HairMath.story(new: rated([7, 7, 7]), date: .now, history: [first])
        XCTAssertEqual(dry.verdict, .first, "früher hieß das „Etwas dichter“")

        let kept = check(-28, [5, 4, 5], confidence: "low")
        kept.role = HairCheck.Role.noStart.rawValue
        context.insert(kept)
        XCTAssertFalse(kept.countsForTrend)
        XCTAssertEqual(kept.trendExclusion, T("exclude.noStart"))
        XCTAssertNil(HairMath.scheduleDate([kept]), "das Startbild steht noch aus")
        withExtendedLifetime(container) {}
    }

    // MARK: N3 Langsamer Rückgang

    func testSlowLossChangesTheLevelTheBadgeAndTheReport() throws {
        let (container, context) = try store()
        let values: [Double] = [8, 7, 7, 6, 6, 5, 5]
        let all = values.enumerated().map { check(-168 + $0.offset * 28, [$0.element, 7, 7]) }
        all.forEach { context.insert($0) }
        let last = try XCTUnwrap(all.last)
        let story = try XCTUnwrap(HairMath.story(of: last, in: all))
        XCTAssertEqual(story.verdict, .thinner)
        XCTAssertEqual(story.change.zone, .hairline)
        XCTAssertTrue(story.previousCheck === all[0], "verglichen mit dem Startbild")
        XCTAssertEqual(HairMath.heldLevels(of: all[0], in: all)[.hairline], .dense)
        XCTAssertEqual(story.levels[.hairline], .thin)
        XCTAssertFalse(Achievements.isSteady(all))
        for index in 3..<7 { XCTAssertFalse(Achievements.isSteady(Array(all[0...index])), "auch vorher kein „Gleich geblieben“") }
        let report = try XCTUnwrap(HairReportPage.verdict(last, story))
        XCTAssertTrue(report.hasPrefix(story.title), "der Bericht sagt denselben Satz")
        XCTAssertTrue(report.contains(all[0].date.shortDay))
        XCTAssertEqual(HairMath.pairTrend(all[0], last, zone: .hairline, in: all), .down, "auch der große Vergleich")
        withExtendedLifetime(container) {}
    }

    /// Erst nach sechs sicheren Checks: Vorher ist ein langsamer Rückgang noch gar nicht erkennbar (N6).
    func testSteadyBadgeForCalmSeries() throws {
        let (container, context) = try store()
        let all = [7.0, 6, 7, 7, 6, 7].enumerated().map { check(-140 + $0.offset * 28, [$0.element, 7, 7]) }
        all.forEach { context.insert($0) }
        XCTAssertTrue(Achievements.isSteady(all))
        for count in 1..<6 { XCTAssertFalse(Achievements.isSteady(Array(all.prefix(count))), "\(count) Checks") }
        let open = [7.0, 6, 7, 7, 6, 5].enumerated().map { check(-140 + $0.offset * 28, [$0.element, 7, 7]) }
        open.forEach { context.insert($0) }
        XCTAssertEqual(HairMath.story(of: open[5], in: open)?.verdict, .pending)
        XCTAssertFalse(Achievements.isSteady(open), "„noch nicht sicher“ ist nicht „gleich geblieben“")
        withExtendedLifetime(container) {}
    }

    func testLevelAndVerdictNeverContradict() {
        for series in [[9.0, 8, 7, 6, 5, 4, 3], [8, 7, 7, 6, 6, 5, 5], [4, 4, 5, 6, 7, 8, 8], [9, 3, 3, 3, 3, 3, 3]] {
            let states = hairline(series)
            let start = states[0].levels[.hairline] ?? .medium
            for state in states {
                guard let level = state.levels[.hairline] else { return XCTFail("Stufe fehlt") }
                if level < start { XCTAssertEqual(state.change.verdict, .thinner) }
                if level > start { XCTAssertEqual(state.change.verdict, .denser) }
            }
            XCTAssertNotEqual(states.last?.levels[.hairline], start, "\(series)")
        }
    }

    // MARK: N4 Datenschutz-Angaben

    func testPrivacyFileNamesEverythingThatIsSent() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let file = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: Any])
        XCTAssertEqual(file["NSPrivacyTracking"] as? Bool, false)
        let types = try XCTUnwrap(file["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        let prefix = "NSPrivacyCollectedDataType"
        XCTAssertEqual(Set(types.compactMap { $0[prefix] as? String }),
                       Set(["PhotosorVideos", "DeviceID", "Health", "OtherUserContent", "OtherDataTypes"].map { prefix + $0 }))
        for type in types {
            XCTAssertEqual(type[prefix + "Linked"] as? Bool, false)
            XCTAssertEqual(type[prefix + "Tracking"] as? Bool, false)
            XCTAssertEqual(type[prefix + "Purposes"] as? [String], [prefix + "PurposeAppFunctionality"])
        }
        let reasons = try XCTUnwrap(file["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
            .flatMap { $0["NSPrivacyAccessedAPITypeReasons"] as? [String] ?? [] }
        XCTAssertEqual(Set(reasons), ["CA92.1", "1C8F.1", "C617.1"])
    }

    // MARK: K1 Nachfragen

    /// Der Kern verbindet „Name: Text; Name: Text“ und schneidet bei 280 Zeichen still ab. Beide Felder müssen ganz ankommen.
    func testBothFieldsArriveInEveryLanguage() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            let sent = AskSheet.additions(question: String(repeating: "a", count: 296), fact: String(repeating: "b", count: 296))
            XCTAssertEqual(sent.count, 2)
            let text = sent.sorted { $0.key < $1.key }.map { "\($0.key): \($0.value)" }.joined(separator: "; ")
            XCTAssertLessThanOrEqual(text.count, 280, code)
            XCTAssertGreaterThan(AskSheet.limit, 100, code)
        }
    }

    // MARK: K2 Beschwerden

    func testTypedSymptomsAreFoundInEightLanguages() {
        let cases: [(String, String, [Symptom])] = [
            ("de", "Die Stelle schmerzt und da ist eine Narbe", [.pain, .scar]), ("de", "Mir fallen plötzlich ganze Büschel aus", []),
            ("de", "eine kreisrunde Stelle", [.patchy]),
            ("en", "It hurts and there is a scar", [.pain, .scar]), ("en", "sudden loss, a round patch", [.patchy]),
            ("fr", "J’ai mal, il y a une cicatrice", [.pain, .scar]), ("fr", "chute soudaine, une plaque", [.patchy]),
            ("es", "Me duele y tengo una cicatriz", [.pain, .scar]), ("es", "de repente, una calva redonda", [.patchy]),
            ("it", "Mi fa male, c’è una cicatrice", [.pain, .scar]), ("it", "caduta improvvisa, una chiazza", [.patchy]),
            ("pt", "Tenho dor e uma cicatriz", [.pain, .scar]), ("pt", "de repente, uma falha redonda", [.patchy]),
            ("nl", "Het doet pijn, een litteken", [.pain, .scar]), ("nl", "plotseling een kale plek", [.patchy]),
            ("pl", "Boli mnie, mam bliznę", [.pain, .scar]), ("pl", "nagle okrągły placek", [.patchy])
        ]
        // Haarausfall wird nie aus dem Text zur Beschwerde (N9), die App macht nur auf den Schalter aufmerksam.
        for (language, text, _) in cases where ["plötzlich", "sudden", "soudaine", "repente", "improvvisa", "plotseling", "nagle"].contains(where: text.contains) {
            XCTAssertTrue(Symptom.mentionsLoss(text), "\(language): \(text)")
        }
        for (language, text, expected) in cases { XCTAssertEqual(Symptom.found(in: text, language: language), expected, text) }
        for (language, text) in [("de", "Sind das Schuppen?"), ("de", "Keine Schmerzen, frisch gewaschen"), ("en", "No pain, it is not sudden"),
                                 ("fr", "Je n’ai pas de douleur"), ("es", "Sin dolor"), ("it", "Senza dolore"), ("pt", "sem dor"),
                                 ("nl", "geen pijn"), ("pl", "bez bólu"), ("de", "Ich habe rote Haare")] {
            XCTAssertEqual(Symptom.found(in: text, language: language), [], text)
        }
        XCTAssertEqual(Symptom.found(in: "Nicht nur Schmerzen", language: "de"), [.pain])
    }

    func testTheHintIsShownWithoutTheAI() throws {
        let calm = rated([7, 7, 7])
        XCTAssertNil(DoctorHint.text(calm, symptoms: []))
        let hint = try XCTUnwrap(DoctorHint.text(calm, symptoms: [.pain, .scar]))
        XCTAssertTrue(hint.contains(T("symptom.pain")) && hint.contains(T("symptom.scar")))
        XCTAssertNotNil(DoctorHint.text(nil, symptoms: [.sudden]), "auch ohne brauchbares Foto")
        var irritated = calm
        irritated.scalp = "irritated"
        XCTAssertEqual(DoctorHint.text(irritated, symptoms: []), T("doctor.irritated"))

        let (container, context) = try store()
        let saved = check(0, [7, 7, 7])
        context.insert(saved)
        saved.symptoms = Symptom.raw([.scar, .pain])
        XCTAssertEqual(saved.symptoms, "pain,scar", "gespeichert wird nur die Art, nie der Text")
        XCTAssertEqual(DoctorHint.text(saved), hint)
        withExtendedLifetime(container) {}
    }

    // MARK: K3 Nachfrage

    func testAPureQuestionKeepsTheAssessment() {
        var memory = ScanMemory()
        let old = rated([7, 7, 7])
        var new = rated([4, 5, 5])
        new.answer = "Nein."
        new.seeDoctor = true
        new.doctorReason = "Grund"
        memory.ask([T("ask.question"): "Ist das eine Narbe?"], about: old)
        let shown = memory.output(new)
        XCTAssertEqual(shown.zones, old.zones, "eine reine Frage schätzt die Dichte nicht neu")
        XCTAssertEqual(shown.answer, "Nein.")
        XCTAssertTrue(shown.seeDoctor, "ein neuer Hinweis auf die Praxis geht nicht verloren")
        memory.ask([T("ask.fact"): "Haar war nass"], about: old)
        XCTAssertEqual(memory.output(new).zones, new.zones, "eine Ergänzung darf die Einschätzung ändern")
        memory.shown = old
        memory.retake()
        XCTAssertNil(memory.shown)
        XCTAssertNil(memory.base)
    }

    // MARK: K4 Stufe

    func testAStageIsAlwaysARange() {
        var one = rated([6, 6, 6])
        one.stageHigh = 2
        XCTAssertEqual(one.stageText, "2–3")
        one.stageLow = 7; one.stageHigh = 7
        XCTAssertEqual(one.stageText, "6–7")
        XCTAssertEqual(one.stageNotes.count, 2, "beide Enden werden beschrieben")
        var hairlineOnly = rated([6])
        XCTAssertEqual(hairlineOnly.stageText, "2–3")
        hairlineOnly.stageLow = 5; hairlineOnly.stageHigh = 6
        XCTAssertFalse(hairlineOnly.hasStage, "nur mit dem Ansatz keine hohe Stufe")
        XCTAssertEqual(hairlineOnly.stageLine, T("scale.needsPhotos"))
        hairlineOnly.scale = "ludwig"; hairlineOnly.stageLow = 1; hairlineOnly.stageHigh = 2
        XCTAssertFalse(hairlineOnly.hasStage, "Ludwig beschreibt den Oberkopf")
        var none = rated([6, 6, 6])
        none.scale = "none"; none.stageLow = 0; none.stageHigh = 0
        XCTAssertEqual(none.stageLine, T("scale.none"))
    }

    // MARK: K5 Erinnerungen

    func testRemindersDoNotFallSilent() throws {
        let noon = try XCTUnwrap(calendar.date(bySettingHour: 12, minute: 0, second: 0, of: .now))
        let later = CareReminder.later(now: noon)
        XCTAssertEqual(later.count, CareReminder.laterWeeks)
        XCTAssertEqual(later.first.map { HairMath.daysUntil($0.1, now: noon) }, 13)
        XCTAssertTrue(later.allSatisfy { calendar.component(.hour, from: $0.1) == 21 })
        let dates = CheckReminder.dates(plan: plan(start: noon), lastCheck: noon, now: noon)
        XCTAssertEqual(dates.map { HairMath.daysUntil($0.1, now: noon) }, [28, 31, 35, 42])
        XCTAssertEqual(Set(dates.map(\.0)).count, 4)
        XCTAssertEqual(Set(dates.map(\.0)), Set(CheckReminder.ids()), "alle lassen sich wieder abbestellen")
        XCTAssertLessThanOrEqual(CheckReminder.ids().count + CareReminder.ids().count, 64, "mehr plant iOS nicht")
    }

    // MARK: K6 Termine

    func testBeingLateDoesNotSkipAPlace() {
        let start = Date(timeIntervalSince1970: 1_790_000_000)
        let p = plan(start: start)
        var last = start
        for place in 1...6 {
            last = day(4, from: p.nextCheck(after: last))
            XCTAssertEqual(p.place(of: last), place, "jedes Mal vier Tage zu spät")
        }
        XCTAssertGreaterThanOrEqual(HairMath.daysUntil(p.nextCheck(after: day(20, from: start)), now: day(20, from: start)), 14)
        XCTAssertEqual(p.starting(at: day(25, from: start)).place(of: day(25, from: start)), 0, "ein spätes Startbild steht auf Start")
    }

    func testATripDoesNotMoveATickedDay() throws {
        var berlin = Calendar(identifier: .gregorian), newYork = berlin
        berlin.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        newYork.timeZone = try XCTUnwrap(TimeZone(identifier: "America/New_York"))
        let (container, context) = try store()
        // 2 Uhr nachts in Berlin ist in New York noch der Vortag.
        let night = try XCTUnwrap(berlin.date(from: DateComponents(year: 2026, month: 12, day: 28, hour: 2)))
        let log = CareLog(date: night, itemID: "a", calendar: berlin)
        context.insert(log)
        let noon = try XCTUnwrap(newYork.date(from: DateComponents(year: 2026, month: 12, day: 28, hour: 12)))
        XCTAssertTrue(log.isOn(noon, newYork))
        XCTAssertFalse(newYork.isDate(night, inSameDayAs: noon), "ohne den gemerkten Tag wäre er verschoben")
        withExtendedLifetime(container) {}
    }

    func testSuddenIsNotRecentForever() {
        let start = Date(timeIntervalSince1970: 1_790_000_000)
        let p = plan(["onset": "sudden"], start: start)
        XCTAssertEqual(p.onsetNote(now: day(20, from: start)), T("doctor.sudden"))
        XCTAssertEqual(p.onsetNote(now: day(90, from: start)), T("doctor.sudden.past"))
        XCTAssertNotEqual(p.onsetPrompt(now: day(90, from: start)), p.onsetPrompt(now: start))
        XCTAssertNil(plan(["onset": "years"], start: start).onsetNote(now: start))
        // Auf der Ergebnisseite: allein ja, neben einem anderen Hinweis nicht doppelt.
        XCTAssertEqual(DoctorHint.onsetNote(beside: nil, plan: p, now: start), T("doctor.sudden"))
        XCTAssertNil(DoctorHint.onsetNote(beside: DoctorHint(nil, symptoms: [.pain]), plan: p, now: start))
        XCTAssertNil(DoctorHint.onsetNote(beside: nil, plan: nil, now: start))
    }

    // MARK: K7 Löschen

    func testDeletingClearsTheCachedAnswers() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("haarbild-test-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data("{}".utf8).write(to: folder.appendingPathComponent("antwort.json"))
        AnswerCache.clear(in: folder)
        XCTAssertFalse(FileManager.default.fileExists(atPath: folder.path))
        XCTAssertEqual(AnswerCache.folder?.lastPathComponent, "PhotoCoreResults", "Ordner des Kerns (ResultCache)")
    }

    // MARK: K8 Alter

    func testTheYearOfThe18thBirthdayIsAsked() throws {
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 28)))
        XCTAssertTrue(HairQuestions.needsBirthday(birthYear: 2008, minimumAge: 18, now: now))
        XCTAssertFalse(HairQuestions.needsBirthday(birthYear: 2007, minimumAge: 18, now: now))
    }

    // MARK: K9 Behandlung

    func testTreatmentNoteOnlyWhenItMatters() throws {
        let (container, context) = try store()
        let running = Treatment(name: "A", start: day(-40)), ended = Treatment(name: "B", start: day(-40), end: day(-3))
        [running, ended].forEach { context.insert($0) }
        XCTAssertTrue(HairMath.showsTreatmentNote(.thinner, treatments: [running], plan: nil))
        XCTAssertTrue(HairMath.showsTreatmentNote(.pending, treatments: [], plan: plan(["care": "doctor"])))
        XCTAssertFalse(HairMath.showsTreatmentNote(.thinner, treatments: [ended], plan: plan()))
        XCTAssertFalse(HairMath.showsTreatmentNote(.unchanged, treatments: [running], plan: nil))
        // Noch nicht gefragt: im Zweifel mit Rat. Ausdrücklich „noch nichts“: ohne.
        XCTAssertTrue(HairMath.showsTreatmentNote(.thinner, treatments: [], plan: plan()))
        XCTAssertFalse(HairMath.showsTreatmentNote(.unchanged, treatments: [], plan: plan()))
        XCTAssertFalse(HairMath.showsTreatmentNote(.thinner, treatments: [], plan: plan(["care": "nothing"])))
        withExtendedLifetime(container) {}
    }
}

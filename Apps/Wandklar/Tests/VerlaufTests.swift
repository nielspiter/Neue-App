import PhotoCore
import SwiftData
import UIKit
import XCTest
@testable import Wandklar

/// Mängel P1 bis P7 und W1 bis W5 aus den Prüfungen vom 28.12.: ganze Verläufe statt einzelner Befunde. Jeder Test scheitert am Stand davor.
@MainActor
final class VerlaufTests: XCTestCase {
    private func demo(_ change: (inout MoldAnalysis) -> Void = { _ in }) throws -> MoldAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoMold", withExtension: "json"))
        var analysis = try JSONDecoder().decode(MoldAnalysis.self, from: Data(contentsOf: url))
        analysis.areaCm2 = 400
        change(&analysis)
        return analysis
    }

    private func memory() throws -> ModelContext {
        ModelContext(try ModelContainer(for: Spot.self, SpotCheck.self, ClimateReading.self,
                                        configurations: ModelConfiguration(isStoredInMemoryOnly: true)))
    }

    private func day(_ offset: Int) -> Date { Calendar.current.date(byAdding: .day, value: offset, to: .now) ?? .now }

    /// Ursachen in Prozent; was fehlt, ist „andere“.
    private func causes(_ ventilation: Int, _ leak: Int, _ rising: Int) -> [CauseEstimate] {
        [CauseEstimate(cause: "ventilation", likelihood: ventilation, reason: ""), CauseEstimate(cause: "leak", likelihood: leak, reason: ""),
         CauseEstimate(cause: "rising_damp", likelihood: rising, reason: ""),
         CauseEstimate(cause: "other", likelihood: 100 - ventilation - leak - rising, reason: "")]
    }

    private func newSpot(_ context: ModelContext, _ kind: FindingKind = .mold) -> Spot {
        let spot = Spot(room: .basement, label: "", kind: kind)
        context.insert(spot)
        return spot
    }

    @discardableResult
    private func add(_ analysis: MoldAnalysis?, _ offset: Int, to spot: Spot, _ context: ModelContext, replacing: SpotCheck? = nil) -> SpotCheck {
        SpotStore.add(analysis, photo: Data([1]), date: PhotoDate(date: day(offset), source: .camera), to: spot, replacing: replacing,
                      nextCheck: day(offset + 7), context: context)
    }

    private func decide(_ spot: Spot) throws -> RemovalDecision { try XCTUnwrap(spot.decision(sensitive: false)) }

    // MARK: P1 Haken „Fachleute“

    func testNewReasonAfterTheVisitBringsTheWarningBack() throws {
        for (before, after) in [(400.0, 450.0), (3800, 6500)] {
            let context = try memory(), spot = newSpot(context)
            let first = try demo { $0.areaCm2 = before }
            add(first, -14, to: spot, context)
            spot.markProfessionalVisit(sensitive: false)
            let water = try demo { $0.areaCm2 = after; $0.finding.kind = FindingKind.waterDamage.rawValue; $0.urgency = "act_now" }
            // Vor dem Speichern (Befund) und danach (Stelle) dasselbe Urteil.
            let preview = try XCTUnwrap(spot.decision(sensitive: false, adding: water))
            add(water, -7, to: spot, context)
            for decision in [preview, try decide(spot)] {
                XCTAssertEqual(decision.step, .professional(sensitive: false))
                XCTAssertTrue(decision.awaitsProfessional)
                XCTAssertTrue(decision.step.isWarning)
                XCTAssertEqual(decision.urgency, .actNow)
                XCTAssertEqual(Array(decision.todaySteps(isTenant: true).prefix(2)), [T("result.today.water"), T("result.today.water.tenant")])
            }
            XCTAssertFalse(spot.doneSteps.contains("pro"))
            // Gegenprobe: nach dem nächsten Besuch bringt derselbe Befund keine neue Warnung.
            spot.markProfessionalVisit(sensitive: false)
            add(water, 0, to: spot, context)
            XCTAssertEqual(try decide(spot).step, .professionalDone)
        }
    }

    func testVisitCoversOnlyKnownReasons() throws {
        let changes: [(inout MoldAnalysis) -> Void] = [
            { $0.finding.kind = FindingKind.waterDamage.rawValue }, { $0.urgency = "act_now" }, { $0.depth = "into_material" },
            { $0.areaCm2 = 700; $0.setMeasured(widthCm: 80, heightCm: 80) }, { $0.causes = self.causes(45, 25, 20) }
        ]
        for (index, change) in changes.enumerated() {
            let context = try memory(), spot = newSpot(context)
            add(try demo(), -14, to: spot, context)
            spot.markProfessionalVisit(sensitive: false)
            add(try demo(change), -7, to: spot, context)
            XCTAssertTrue(try decide(spot).awaitsProfessional, "Grund \(index)")
        }
        // Eine neue Antwort und neue Angaben zum Haushalt sind auch neue Gründe.
        let context = try memory(), spot = newSpot(context)
        add(try demo { $0.depth = "into_material" }, -14, to: spot, context)
        spot.markProfessionalVisit(sensitive: false)
        XCTAssertEqual(try decide(spot).step, .professionalDone)
        XCTAssertEqual(spot.decision(sensitive: true)?.step, .professional(sensitive: true))
        spot.causeAnswers = ["after_rain": .yes]
        XCTAssertTrue(try decide(spot).awaitsProfessional)
        // Nach einem trockenen Foto ist ein weiterer Wasserschaden ein neues Ereignis.
        let again = newSpot(context), water = try demo { $0.finding.kind = FindingKind.waterDamage.rawValue }
        add(water, -21, to: again, context)
        again.markProfessionalVisit(sensitive: false)
        add(try demo(), -14, to: again, context)
        XCTAssertEqual(try decide(again).step, .professionalDone)
        add(water, -7, to: again, context)
        XCTAssertTrue(try decide(again).awaitsProfessional)
    }

    /// Haken aus der Fassung davor haben keinen gemerkten Stand: Sie bleiben lesbar, das neueste Foto zählt vorsichtshalber als neu.
    func testOlderVisitsStayReadable() throws {
        let context = try memory(), spot = newSpot(context)
        let deep = try demo { $0.depth = "into_material" }
        add(deep, -14, to: spot, context)
        spot.doneStepsRaw = "pro"
        XCTAssertNil(spot.visitReasonsRaw)
        XCTAssertEqual(try decide(spot).step, .professionalDone)
        add(deep, -7, to: spot, context)
        XCTAssertEqual(try decide(spot).step, .professionalDone)
        add(try demo { $0.finding.kind = FindingKind.waterDamage.rawValue }, 0, to: spot, context)
        XCTAssertTrue(try decide(spot).awaitsProfessional)
    }

    // MARK: P2 Wasser-Hinweis

    func testWaterHintSurvivesEveryLaterResult() throws {
        let wet = try demo { $0.causes = self.causes(45, 25, 20) }, dry = try demo { $0.causes = self.causes(50, 20, 15) }
        XCTAssertFalse(dry.pointsToWater)
        XCTAssertEqual(RemovalDecision(.init(analysis: dry, sensitive: false)).step, .selfRemoval)

        // Rückfrage zu denselben Fotos
        let draft = FindingDraft(), id = UUID()
        draft.keep(outline: nil, analysis: wet, for: id)
        XCTAssertEqual(RemovalDecision(.init(analysis: draft.applied(to: dry, for: id), sensitive: false)).step, .professional(sensitive: false))
        XCTAssertTrue(draft.applied(to: dry, for: id).pointsToWater)
        XCTAssertFalse(draft.applied(to: dry, for: id).professional.needed)
        // Folgefoto
        XCTAssertEqual(RemovalDecision(.init(analysis: FollowUpSheet.linked(dry, to: wet), sensitive: false)).step, .professional(sensitive: false))
        // Kontrollfoto
        let context = try memory(), spot = newSpot(context)
        add(wet, -14, to: spot, context)
        XCTAssertEqual(spot.decision(sensitive: false, adding: dry)?.step, .professional(sensitive: false))
        add(dry, -7, to: spot, context)
        XCTAssertEqual(try decide(spot).step, .professional(sensitive: false))
        XCTAssertTrue(try decide(spot).text.body.contains(T("result.pro.water")))
        // „Nein“ hebt nichts auf, weder hier noch bei einem Leck mit 38 %.
        let no = Dictionary(uniqueKeysWithValues: CauseCheck.questions.map { ($0.id, CauseCheck.Answer.no) })
        spot.causeAnswers = no
        XCTAssertTrue(try decide(spot).needsProfessional)
        let leak = try demo { $0.causes = self.causes(36, 38, 0) }
        XCTAssertTrue(RemovalDecision(.init(analysis: leak, answers: ["after_rain": .no], sensitive: false)).needsProfessional)
    }

    func testOnlyAnExplicitStatementEndsTheWaterHint() throws {
        let context = try memory(), spot = newSpot(context)
        let wet = try demo { $0.causes = self.causes(45, 25, 20) }, dry = try demo { $0.causes = self.causes(50, 20, 15) }
        add(FollowUpSheet.linked(dry, to: wet), -14, to: spot, context)
        spot.causeAnswers = ["after_rain": .yes, "laundry": .yes]
        spot.causeAnswers = ["after_rain": .no, "laundry": .yes]
        add(dry, -7, to: spot, context)
        XCTAssertTrue(spot.hasWaterHint)
        XCTAssertTrue(try decide(spot).needsProfessional)

        spot.markCauseFixed()
        XCTAssertFalse(spot.hasWaterHint)
        XCTAssertNotNil(spot.causeFixedAt)
        XCTAssertEqual(spot.causeAnswers, ["laundry": .yes])
        XCTAssertEqual(try decide(spot).step, .selfRemoval)
        // Ein neues Anzeichen zählt wieder, aus dem Foto wie aus einer Antwort.
        add(wet, 0, to: spot, context)
        XCTAssertTrue(try decide(spot).needsProfessional)
        spot.markCauseFixed()
        spot.causeAnswers = ["floor_level": .yes]
        XCTAssertTrue(try decide(spot).needsProfessional)
        // Andere ernste Gründe hebt die Angabe nicht auf.
        let deep = newSpot(context)
        add(try demo { $0.depth = "into_material"; $0.causes = self.causes(45, 25, 20) }, 0, to: deep, context)
        deep.markCauseFixed()
        XCTAssertFalse(deep.hasWaterHint)
        XCTAssertTrue(try decide(deep).needsProfessional)
    }

    // MARK: W1 bis W5

    func testAWrongAnswerCanBeCorrected() throws {
        let context = try memory(), dry = try demo { $0.causes = self.causes(60, 8, 7) }, wet = try demo { $0.causes = self.causes(45, 25, 20) }
        for (analysis, stays) in [(dry, false), (wet, true)] {
            let spot = newSpot(context)
            add(analysis, -7, to: spot, context)
            spot.saveAnswers(["after_rain": .yes, "laundry": .yes])
            XCTAssertTrue(try decide(spot).needsProfessional)
            XCTAssertTrue(spot.hasWaterHintFromAnswers)
            // Gefragt wird beim Ändern dieser Antwort, nicht bei einer harmlosen.
            XCTAssertTrue(spot.waterHintUses("after_rain", changingTo: .no))
            XCTAssertTrue(spot.waterHintUses("after_rain", changingTo: nil))
            XCTAssertFalse(spot.waterHintUses("laundry", changingTo: .no))
            XCTAssertFalse(spot.waterHintUses("floor_level", changingTo: .yes))
            spot.saveAnswers(["after_rain": .no, "laundry": .yes], corrected: ["after_rain"])
            XCTAssertNil(spot.causeFixedAt)
            XCTAssertFalse(spot.hasWaterHintFromAnswers)
            XCTAssertEqual(spot.causeAnswers, ["after_rain": .no, "laundry": .yes])
            // Den Hinweis aus dem Foto hebt eine berichtigte Antwort nie auf.
            XCTAssertEqual(try decide(spot).needsProfessional, stays)
            XCTAssertEqual(try decide(spot).step == .selfRemoval, !stays)
        }
    }

    func testCorrectingOneAnswerKeepsTheOthers() throws {
        let context = try memory(), spot = newSpot(context), dry = try demo { $0.causes = self.causes(60, 8, 7) }
        add(dry, -14, to: spot, context)
        spot.saveAnswers(["after_rain": .yes, "floor_level": .yes])
        spot.saveAnswers(["after_rain": .no, "floor_level": .yes], corrected: ["after_rain"])
        XCTAssertTrue(try decide(spot).needsProfessional)
        spot.saveAnswers([:], corrected: ["floor_level"])
        XCTAssertEqual(try decide(spot).step, .selfRemoval)
        // Eine früher geänderte Antwort bleibt gemerkt, wenn eine andere berichtigt wird.
        spot.saveAnswers(["floor_level": .yes])
        spot.causeAnswers = ["floor_level": .no, "after_rain": .yes]
        spot.saveAnswers(["floor_level": .no], corrected: ["after_rain"])
        XCTAssertTrue(try decide(spot).needsProfessional)
        XCTAssertTrue(spot.waterHintUses("floor_level", changingTo: nil))
        spot.saveAnswers([:], corrected: ["floor_level"])
        XCTAssertEqual(try decide(spot).step, .selfRemoval)
        // Ein Haken aus der Zeit der falschen Antwort deckt kein späteres echtes Zeichen.
        spot.saveAnswers(["after_rain": .yes])
        spot.markProfessionalVisit(sensitive: false)
        spot.saveAnswers([:], corrected: ["after_rain"])
        add(try demo { $0.causes = self.causes(45, 25, 20) }, -7, to: spot, context)
        XCTAssertTrue(try decide(spot).awaitsProfessional)
        // Auch lauter „Nein“ kann im Grenzfall auf Wasser deuten und lässt sich berichtigen.
        let edge = newSpot(context)
        add(try demo { $0.causes = self.causes(50, 20, 15) }, -7, to: edge, context)
        edge.saveAnswers(["windows_wet": .no, "laundry": .no])
        XCTAssertTrue(try decide(edge).needsProfessional)
        XCTAssertTrue(edge.waterHintUses("windows_wet", changingTo: .yes))
        edge.saveAnswers(["windows_wet": .yes, "laundry": .no], corrected: ["windows_wet"])
        XCTAssertEqual(try decide(edge).step, .selfRemoval)
    }

    func testFixedStatementCanBeTakenBack() throws {
        let context = try memory(), spot = newSpot(context)
        add(try demo { $0.causes = self.causes(45, 25, 20) }, -14, to: spot, context)
        spot.saveAnswers(["after_rain": .yes, "laundry": .yes])
        spot.markProfessionalVisit(sensitive: false)
        let before = try decide(spot)
        spot.markCauseFixed()
        XCTAssertEqual(try decide(spot).step, .selfRemoval)
        spot.undoCauseFixed()
        XCTAssertNil(spot.causeFixedAt)
        XCTAssertEqual(spot.causeAnswers, ["after_rain": .yes, "laundry": .yes])
        XCTAssertEqual(try decide(spot).reasons, before.reasons)
        XCTAssertEqual(try decide(spot).step, .professionalDone)
        // Die frühere von zwei Angaben bleibt. X2: Das alte „Ja“, das wieder zählt, steht auch wieder im Check; andere neuere Antworten bleiben.
        let earlier = day(-3)
        spot.markCauseFixed(at: earlier)
        spot.saveAnswers(["floor_level": .yes])
        spot.markCauseFixed()
        spot.saveAnswers(["floor_level": .no, "furniture": .yes, "laundry": .no])
        spot.undoCauseFixed()
        XCTAssertEqual(spot.causeFixedAt?.timeIntervalSince(earlier) ?? .infinity, 0, accuracy: 0.01)
        XCTAssertEqual(spot.causeAnswers, ["floor_level": .yes, "furniture": .yes, "laundry": .no])
        XCTAssertEqual(spot.waterHintAnswer("floor_level"), .yes)
        XCTAssertTrue(try decide(spot).needsProfessional)
        XCTAssertTrue(spot.first?.analysis?.causeFixedRaw == true)
        spot.undoCauseFixed()
        XCTAssertNil(spot.causeFixedAt)
        XCTAssertTrue(spot.first?.analysis?.pointsToWater == true)
    }

    // MARK: X1 bis X3

    func testHintFromTheFirstPhotoOfACheckNeedsAQuestionToo() throws {
        let context = try memory(), spot = newSpot(context)
        let first = try demo { $0.causes = self.causes(50, 20, 15) }, mild = try demo { $0.causes = self.causes(60, 8, 7) }
        add(FollowUpSheet.linked(mild, to: first), -7, to: spot, context)
        XCTAssertEqual(try decide(spot).step, .selfRemoval)
        let no: [String: CauseCheck.Answer] = ["windows_wet": .no, "laundry": .no]
        spot.saveAnswers(no)
        XCTAssertTrue(try decide(spot).needsProfessional)
        XCTAssertTrue(spot.hasWaterHintFromAnswers)
        XCTAssertTrue(spot.waterHintUses("windows_wet", changingTo: .yes))
        // Ohne Rückfrage geändert bleibt der Hinweis, erst das Berichtigen beendet ihn.
        spot.saveAnswers(["windows_wet": .yes, "laundry": .no])
        XCTAssertTrue(try decide(spot).needsProfessional)
        spot.saveAnswers(["windows_wet": .yes, "laundry": .no], corrected: ["windows_wet"])
        XCTAssertEqual(try decide(spot).step, .selfRemoval)
    }

    func testRestoredAnswerCanBeCorrected() throws {
        let context = try memory(), spot = newSpot(context)
        add(try demo { $0.causes = self.causes(60, 8, 7) }, -7, to: spot, context)
        spot.saveAnswers(["after_rain": .yes])
        spot.markCauseFixed()
        spot.saveAnswers(["after_rain": .no])
        spot.undoCauseFixed()
        XCTAssertTrue(try decide(spot).needsProfessional)
        XCTAssertEqual(spot.causeAnswers, ["after_rain": .yes])
        XCTAssertTrue(spot.waterHintUses("after_rain", changingTo: .no))
        spot.saveAnswers(["after_rain": .no], corrected: ["after_rain"])
        XCTAssertEqual(try decide(spot).step, .selfRemoval)
    }

    /// Gekennzeichnet wird genau die Antwort, die für Wasser zählt, auch eine frühere, die nicht mehr angezeigt wird.
    func testOnlyCountedAnswersAreMarked() throws {
        let context = try memory(), spot = newSpot(context)
        add(try demo { $0.causes = self.causes(60, 8, 7) }, -7, to: spot, context)
        func marked() -> [String] { CauseCheck.questions.map(\.id).filter { spot.waterHintAnswer($0) != nil } }
        spot.saveAnswers(["laundry": .no, "windows_wet": .yes])
        XCTAssertEqual(marked(), [])
        spot.saveAnswers(["after_rain": .yes, "laundry": .no, "windows_wet": .yes])
        XCTAssertEqual(marked(), ["after_rain"])
        spot.causeAnswers["after_rain"] = .no
        XCTAssertEqual(spot.waterHintAnswer("after_rain"), .yes)
        spot.saveAnswers(["after_rain": .no], corrected: ["after_rain"])
        XCTAssertEqual(marked(), [])
        // Rückfrage und Kennzeichnung nennen Frage und Antwort.
        let text = T("cc.change.question", "Frage X", "Antwort Y")
        XCTAssertTrue(text.contains("Frage X") && text.contains("Antwort Y"), text)
        XCTAssertTrue(T("cc.water.counts", "Antwort Y").contains("Antwort Y"))
    }

    func testVisitSeesTheFirstPhotoOfACheck() throws {
        let context = try memory(), spot = newSpot(context), calm = try demo { $0.causes = self.causes(60, 8, 7) }
        let water = try demo { $0.finding.kind = FindingKind.waterDamage.rawValue; $0.causes = self.causes(60, 8, 7) }
        add(water, -21, to: spot, context)
        spot.markProfessionalVisit(sensitive: false)
        add(calm, -14, to: spot, context)
        XCTAssertEqual(try decide(spot).step, .professionalDone)
        add(FollowUpSheet.linked(calm, to: water), -7, to: spot, context)
        XCTAssertTrue(try decide(spot).awaitsProfessional)
    }

    func testNoTapAdviceAfterTheCauseIsFixed() throws {
        let context = try memory(), spot = newSpot(context)
        let water = try demo { $0.finding.kind = FindingKind.waterDamage.rawValue }
        add(water, -14, to: spot, context)
        XCTAssertEqual(try decide(spot).todaySteps(isTenant: true).first, T("result.today.water"))
        spot.markCauseFixed()
        add(try demo(), -7, to: spot, context)
        let fixed = try decide(spot)
        XCTAssertTrue(fixed.awaitsProfessional)
        XCTAssertFalse(fixed.todaySteps(isTenant: true).contains(T("result.today.water")))
        XCTAssertEqual(fixed.todaySteps(isTenant: true).first, T("result.today.tenant"))
        add(water, 0, to: spot, context)
        XCTAssertEqual(try decide(spot).todaySteps(isTenant: true).first, T("result.today.water"))
    }

    func testAZeroAtTheStartDoesNotHideGrowth() {
        func trend(_ areas: [Double]) -> Growth.Trend? { Growth.strictest(areas.map { Growth.Sample(areaCm2: $0) })?.comparison.trend }
        XCTAssertEqual(trend([0, 300, 500, 900]), .growing)
        XCTAssertEqual(trend([300, 500, 900]), .growing)
        XCTAssertEqual(trend([0, 300]), .unknown)
        XCTAssertEqual(trend([400, 0, 300]), .returned)
    }

    // MARK: P1, P2, W1 und W3 in zufälligen Verläufen

    /// Fester Startwert: Ein Fehlschlag lässt sich wiederholen.
    private struct Dice: RandomNumberGenerator {
        var state: UInt64
        mutating func next() -> UInt64 {
            state &+= 0x9E37_79B9_7F4A_7C15
            var z = state
            z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
            z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
            return z ^ (z >> 31)
        }
    }

    /// Befunde mit den Gründen, die ein Mensch daraus lesen würde. Bewusst von Hand notiert, nicht aus der App gerechnet.
    private func pictures() throws -> [(name: String, analysis: MoldAnalysis, serious: Set<String>)] {
        let calm = causes(60, 8, 7)
        return [
            ("klein", try demo { $0.causes = calm }, []),
            ("klein, etwas anders", try demo { $0.causes = self.causes(70, 5, 5); $0.areaCm2 = 420 }, []),
            // Knapp unter der Schwelle: Allein kein Hinweis, mit „Nein“ bei Wäsche und Fenstern aber schon (dann bleibt eher Wasser übrig).
            ("Grenzfall", try demo { $0.causes = self.causes(50, 20, 15) }, []),
            ("Keller", try demo { $0.causes = self.causes(45, 25, 20) }, ["wasser: Foto"]),
            ("Leck", try demo { $0.causes = self.causes(20, 60, 5) }, ["wasser: Foto"]),
            ("Wasserschaden", try demo { $0.causes = calm; $0.finding.kind = FindingKind.waterDamage.rawValue }, ["schaden"]),
            ("jetzt handeln", try demo { $0.causes = calm; $0.urgency = "act_now" }, ["sofort"]),
            ("tief", try demo { $0.causes = calm; $0.depth = "into_material" }, ["tief"]),
            ("groß", try demo { $0.causes = calm; $0.areaCm2 = 6000 }, ["groß"])
        ]
    }

    func testRandomHistoriesNeverLoosen() throws {
        let pictures = try pictures(), harmless = ["outer_wall", "windows_wet", "furniture", "laundry"]
        var dice = Dice(state: 28_12_2026), failures: [String] = [], warned = 0, visited = 0, fixed = 0, corrected = 0, undone = 0

        let context = try memory()
        for run in 0..<300 {
            let spot = newSpot(context)
            // Bekannt seit Beginn; seit dem letzten Haken; Stelle wieder da.
            var known: Set<String> = [], open: Set<String> = [], log: [String] = [], returned = false
            // Was „Ursache behoben“ beendet hat, für das Zurücknehmen; `visits` zählt die Haken.
            var fixes: [(known: Set<String>, open: Set<String>, visits: Int)] = [], visits = 0
            func isWater(_ reason: String) -> Bool { reason.hasPrefix("wasser") }
            /// Für den Haken ist Wasser ein einziger Grund, egal ob aus Foto oder Antwort.
            func note(_ serious: Set<String>) {
                let covered = known.contains(where: isWater) && !open.contains(where: isWater)
                open.formUnion(serious.subtracting(known).filter { !(covered && isWater($0)) })
                known.formUnion(serious)
            }
            func see(_ picture: (name: String, analysis: MoldAnalysis, serious: Set<String>), _ analysis: MoldAnalysis, _ step: Int) {
                add(analysis, step - 40, to: spot, context)
                log.append(picture.name)
            }
            let start = pictures[Int.random(in: 0..<pictures.count, using: &dice)]
            see(start, start.analysis, 0)
            note(start.serious)

            for step in 1...12 {
                let picture = pictures[Int.random(in: 0..<pictures.count, using: &dice)]
                switch Int.random(in: 0..<12, using: &dice) {
                case 0, 1:
                    see(picture, picture.analysis, step)
                    note(picture.serious)
                case 2:
                    let second = pictures[Int.random(in: 0..<pictures.count, using: &dice)], draft = FindingDraft(), id = UUID()
                    draft.keep(outline: nil, analysis: picture.analysis, for: id)
                    see(picture, draft.applied(to: second.analysis, for: id, answers: spot.causeAnswers), step)
                    log.append("Rückfrage: \(second.name)")
                    note(picture.serious.union(second.serious))
                case 3:
                    let second = pictures[Int.random(in: 0..<pictures.count, using: &dice)]
                    see(picture, FollowUpSheet.linked(second.analysis, to: picture.analysis), step)
                    log.append("Folgefoto: \(second.name)")
                    note(picture.serious.union(second.serious))
                case 4:
                    let sign = Bool.random(using: &dice) ? "after_rain" : "floor_level"
                    spot.causeAnswers[sign] = .yes
                    log.append("Ja: \(sign)")
                    note(["wasser: \(sign)"])
                case 5:
                    for question in CauseCheck.questions { spot.causeAnswers[question.id] = harmless.contains(question.id) && Bool.random(using: &dice) ? .yes : .no }
                    log.append("Nein bei Wasser")
                case 6:
                    spot.markProfessionalVisit(sensitive: false)
                    open = []
                    visited += 1
                    visits += 1
                    log.append("Haken")
                case 7:
                    let back = Bool.random(using: &dice)
                    spot.resolvedAt = .now
                    spot.reopen(returned: back)
                    if back { returned = true; open.insert("wieder da") }
                    log.append("wieder offen, \(back ? "wieder da" : "Versehen")")
                case 8:
                    let check = add(nil, step - 40, to: spot, context)
                    if try decide(spot).allowsSelfRemoval { failures.append("Lauf \(run): Anleitung trotz offenem Foto, \(log)") }
                    add(picture.analysis, step - 40, to: spot, context, replacing: check)
                    log.append("nachgeholt: \(picture.name)")
                    note(picture.serious)
                case 9:
                    // Berichtigen hebt nur den Hinweis aus dieser einen Antwort auf.
                    let sign = Bool.random(using: &dice) ? "after_rain" : "floor_level"
                    var answers = spot.causeAnswers
                    answers[sign] = .no
                    spot.saveAnswers(answers, corrected: [sign])
                    if known.contains("wasser: \(sign)") { corrected += 1 }
                    // Trug nur diese Antwort die offene Warnung, bleibt sie offen, solange ein anderer Wasser-Grund bekannt ist.
                    let wasOpen = open.contains(where: isWater)
                    known.remove("wasser: \(sign)")
                    open.remove("wasser: \(sign)")
                    if wasOpen { open.formUnion(known.filter(isWater)) }
                    log.append("berichtigt: \(sign)")
                case 10:
                    guard let last = fixes.popLast() else { continue }
                    spot.undoCauseFixed()
                    known.formUnion(last.known)
                    if last.visits == visits { open.formUnion(last.open) }
                    undone += 1
                    log.append("behoben zurückgenommen")
                default:
                    guard Bool.random(using: &dice) else { continue }
                    spot.markCauseFixed()
                    fixes.append((known.filter(isWater), open.filter(isWater), visits))
                    known = known.filter { !isWater($0) }
                    open = open.filter { !isWater($0) }
                    fixed += 1
                    log.append("Ursache behoben")
                }
                let decision = try decide(spot)
                // Der Grenzfall kann mit „Nein“-Antworten von selbst zum Wasser-Hinweis werden; ob und wann, rechnet dieser Test nicht nach.
                let borderline = log.contains { $0.contains("Grenzfall") }
                if borderline { open = open.filter { !isWater($0) } }
                let story = "Lauf \(run), Schritt \(step): \(log.joined(separator: " → ")) ergibt \(decision.step)"
                if !known.isEmpty || returned {
                    if !decision.needsProfessional || decision.allowsSelfRemoval || decision.step == .selfRemoval { failures.append(story) }
                } else if !borderline, (decision.step != .selfRemoval || !decision.allowsSelfRemoval) {
                    failures.append("zu streng: " + story)
                }
                // Auch neben anderen Gründen darf ein Wasser-Hinweis nicht still verschwinden.
                if known.contains(where: isWater), !decision.reasons.contains(.water) { failures.append("Wasser-Hinweis weg: " + story) }
                if !open.isEmpty {
                    warned += 1
                    if !decision.awaitsProfessional || !decision.step.isWarning { failures.append("Haken deckt neuen Grund: " + story) }
                    if open.contains("schaden"), fixes.isEmpty, decision.todaySteps(isTenant: true).first != T("result.today.water") { failures.append("ohne Wasser und Strom: " + story) }
                }
            }
        }
        XCTAssertTrue(failures.isEmpty, "\(failures.count) Fehler\n" + failures.prefix(3).joined(separator: "\n"))
        XCTAssertGreaterThan(warned, 300)
        XCTAssertGreaterThan(visited, 100)
        XCTAssertGreaterThan(fixed, 30)
        XCTAssertGreaterThan(corrected, 30)
        XCTAssertGreaterThan(undone, 15)
    }

    /// Umgekehrt: Eine kleine, trockene Stelle ohne ernsten Hinweis bleibt über jeden Verlauf bei „selbst entfernen“.
    func testRandomHarmlessHistoriesStaySelfRemoval() throws {
        let calm = Array(try pictures().prefix(2)), harmless = ["outer_wall", "windows_wet", "furniture", "laundry", "new_or_renovated"]
        var dice = Dice(state: 7)
        let context = try memory()
        for run in 0..<100 {
            let spot = newSpot(context)
            for step in 0..<10 {
                let analysis = calm[Int.random(in: 0..<2, using: &dice)].analysis
                switch step == 0 ? 0 : Int.random(in: 0..<7, using: &dice) {
                case 0, 1: add(analysis, step - 40, to: spot, context)
                case 2: add(FollowUpSheet.linked(analysis, to: calm[0].analysis), step - 40, to: spot, context)
                case 3: for id in harmless { spot.causeAnswers[id] = Bool.random(using: &dice) ? .yes : .no }
                case 4: spot.markProfessionalVisit(sensitive: false)
                case 5:
                    // Versehentliches „Ja“, danach berichtigt.
                    spot.causeAnswers["after_rain"] = .yes
                    XCTAssertTrue(try decide(spot).needsProfessional)
                    spot.saveAnswers(spot.causeAnswers.merging(["after_rain": .no]) { $1 }, corrected: ["after_rain"])
                default:
                    spot.resolvedAt = .now
                    spot.reopen(returned: false)
                }
                XCTAssertEqual(try decide(spot).step, .selfRemoval, "Lauf \(run), Schritt \(step)")
            }
        }
    }

    // MARK: P3 und P4 Wiederkehr

    func testReopeningByMistakeKeepsEverything() throws {
        let context = try memory(), spot = newSpot(context), told = day(-3)
        add(try demo(), -14, to: spot, context)
        spot.doneSteps = ["remove"]
        spot.landlordNotifiedAt = told
        spot.resolvedAt = .now
        spot.reopen(returned: false)
        XCTAssertFalse(spot.isResolved)
        XCTAssertFalse(spot.isReturned)
        XCTAssertEqual(spot.doneSteps, ["remove"])
        XCTAssertEqual(spot.landlordNotifiedAt, told)
        // Ein Foto ohne sichtbare Stelle macht aus „erledigt“ kein „wieder da“.
        spot.resolvedAt = .now
        add(try demo { $0.areaCm2 = 0 }, 0, to: spot, context)
        XCTAssertFalse(spot.isReturned)
    }

    func testReturnNeedsAnEarlierSighting() throws {
        let context = try memory(), spot = newSpot(context)
        add(try demo { $0.areaCm2 = 0 }, -14, to: spot, context)
        add(try demo { $0.areaCm2 = 500 }, -7, to: spot, context)
        XCTAssertFalse(spot.isReturned)
        XCTAssertNotEqual(spot.trend, .returned)
        XCTAssertNil(spot.returnedAt)
    }

    func testReturnGoesBeforeGrowth() throws {
        let context = try memory(), spot = newSpot(context)
        add(try demo(), -21, to: spot, context)
        spot.doneSteps = ["remove"]
        spot.landlordNotifiedAt = day(-20)
        add(try demo { $0.areaCm2 = 0 }, -14, to: spot, context)
        add(try demo { $0.areaCm2 = 900 }, -7, to: spot, context)
        XCTAssertEqual(spot.trend, .returned)
        XCTAssertNotNil(spot.returnedAt)
        XCTAssertTrue(spot.doneSteps.isEmpty)
        XCTAssertNil(spot.landlordNotifiedAt)
        // Bei Rissen heißt 0 nicht „weg“: Dort zählt weiter das Wachstum.
        let samples = [400.0, 0, 900].map { Growth.Sample(areaCm2: $0) }
        XCTAssertEqual(Growth.strictest(samples, zeroMeansGone: false)?.comparison.trend, .growing)
    }

    // MARK: P5 Haken nach Wachstum

    func testVisitIsComparedWithThePhotoOfThatDay() throws {
        let context = try memory(), spot = newSpot(context)
        add(try demo { $0.areaCm2 = 300 }, -28, to: spot, context)
        add(try demo { $0.areaCm2 = 900 }, -21, to: spot, context)
        spot.markProfessionalVisit(sensitive: false)
        add(try demo { $0.areaCm2 = 900 }, -14, to: spot, context)
        XCTAssertTrue(spot.doneSteps.contains("pro"))
        add(try demo { $0.areaCm2 = 2000 }, -7, to: spot, context)
        XCTAssertFalse(spot.doneSteps.contains("pro"))
    }

    // MARK: P6 Folgefoto beim Nachholen

    func testFollowUpAlsoRatesTheWaitingPhoto() throws {
        let context = try memory(), spot = newSpot(context, .other)
        let waiting = add(nil, -7, to: spot, context), taken = waiting.date
        let first = try demo { $0.causes = self.causes(45, 25, 20) }, second = try demo { $0.causes = self.causes(50, 20, 15) }
        SpotStore.add(FollowUpSheet.linked(second, to: first), photo: Data([2]), date: PhotoDate(date: .now, source: .camera), to: spot,
                      completing: .init(check: waiting, analysis: first), nextCheck: day(7), context: context)
        XCTAssertEqual(spot.checks.count, 2)
        XCTAssertTrue(spot.unrated.isEmpty)
        XCTAssertEqual(waiting.analysis?.causes, first.causes)
        XCTAssertEqual(waiting.date, taken)
        XCTAssertTrue(try decide(spot).needsProfessional)
    }

    // MARK: P7 Anderer Tag

    func testOtherDayNeedsAChoice() {
        XCTAssertNil(PhotoDate.chosen(nil))
        let picked = day(-5)
        XCTAssertEqual(PhotoDate.chosen(picked), PhotoDate(date: picked, source: .user))
    }

    // MARK: Lücken aus Lauf 1

    func testKeptPhotoSurvivesTheEndOfTheApp() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("tests-kept-\(UUID().uuidString)/foto.json")
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        XCTAssertNil(KeptDraft.read(from: url))
        let draft = KeptDraft(id: UUID(), photo: Data([1, 2, 3]), targetID: UUID(), room: "bathroom", date: day(-1), dateSource: "exif", analysis: try demo())
        draft.write(to: url)
        let back = try XCTUnwrap(KeptDraft.read(from: url))
        XCTAssertEqual(back.id, draft.id)
        XCTAssertEqual(back.photo, draft.photo)
        XCTAssertEqual(back.targetID, draft.targetID)
        XCTAssertEqual(back.analysis, draft.analysis)
        KeptDraft.remove(at: url)
        XCTAssertNil(KeptDraft.read(from: url))
    }

    /// Voller Speicher: Lässt sich die Datei nicht schreiben, erfährt das Blatt davon.
    func testKeptPhotoSaysWhenItCouldNotBeStored() throws {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("tests-kept-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: file) }
        try Data([1]).write(to: file)
        // Unter einer Datei lässt sich nichts anlegen.
        XCTAssertFalse(KeptDraft(id: UUID(), photo: Data([1])).write(to: file.appendingPathComponent("foto.json")))
    }

    func testKeptPhotoFindsItsSpotAgain() throws {
        let context = try memory(), spot = newSpot(context)
        let image = UIGraphicsImageRenderer(size: CGSize(width: 40, height: 40)).image { UIColor.gray.setFill(); $0.fill(CGRect(x: 0, y: 0, width: 40, height: 40)) }
        let photo = KeptPhoto(id: UUID(), image: image, target: spot, room: .basement, date: PhotoDate(date: day(-2), source: .exif), analysis: try demo())
        let draft = try XCTUnwrap(photo.draft), back = try XCTUnwrap(KeptPhoto(draft, spots: [spot]))
        XCTAssertEqual(back.target?.id, spot.id)
        XCTAssertEqual(back.room, .basement)
        XCTAssertEqual(back.date?.source, .exif)
        XCTAssertEqual(back.analysis, photo.analysis)
        // Ist die Stelle inzwischen gelöscht, bleibt das Foto trotzdem erhalten.
        XCTAssertNil(try XCTUnwrap(KeptPhoto(draft, spots: [])).target)
    }

    func testDeletingAllDataRemovesTheKeptPhoto() throws {
        let suite = "tests.verlauf.delete", defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        KeptDraft(id: UUID(), photo: Data([1])).write()
        XCTAssertNotNil(KeptDraft.read())
        LocalData.deleteAll(context: try memory(), badges: BadgeStore(badges: AppRecipe.badges, storageKey: "tests.verlauf.badges"),
                            reminders: ReminderCenter(system: FakeReminders(.sure)), defaults: defaults)
        XCTAssertNil(KeptDraft.read())
    }

    func testFollowUpWithoutNetworkIsKept() throws {
        let context = try memory(), spot = newSpot(context)
        let now = PhotoDate(date: .now, source: .camera)
        SpotStore.add(try demo(), photo: Data([1]), date: now, to: spot, nextCheck: day(7), context: context)
        let kept = SpotStore.addUnconfirmed(Data([2]), after: now, to: spot, nextCheck: day(7), context: context)
        XCTAssertEqual(spot.latest?.id, kept.id)
        XCTAssertFalse(kept.isRated)
        XCTAssertFalse(kept.isDateConfirmed)
        XCTAssertEqual(try decide(spot).step, .unratedPhoto)
    }
}

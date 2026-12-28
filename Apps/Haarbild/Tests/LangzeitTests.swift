import XCTest
import SwiftData
import PhotoCore
@testable import Haarbild

/// Zweite Nachprüfung vom 28.12.2026: Kein Rückgang bleibt verborgen (N5), Grenzen werden offen gesagt (N6, K13), neue Vergleichsregel
/// mit Ausreißern, dazu K10 bis K12.
@MainActor
final class LangzeitTests: XCTestCase {
    private let calendar = Calendar.current

    private func day(_ offset: Int, from date: Date = .now) -> Date { calendar.date(byAdding: .day, value: offset, to: date) ?? date }

    private func rated(_ values: [Double], capture: String = "good") -> HairAnalysis {
        HairAnalysis(usable: true, issue: "none", confidence: "medium", scale: "norwood", stageLow: 2, stageHigh: 3, densityIndex: 0,
                     zones: zip(HairZone.allCases, values).map { ZoneRating(zone: $0.rawValue, density: $1, comment: "") },
                     pattern: "", hairType: "", scalp: "healthy", scalpNote: "", carePlan: [], changeVsPrevious: "",
                     comparable: "yes", comparableNote: "", seeDoctor: false, doctorReason: "", summary: "", note: "",
                     capture: capture, captureIssues: [])
    }

    /// Eine Reihe alle vier Wochen. `restarts`: Stellen mit neuer Haarfarbe und neuem Startbild, `apart`: ohne neues Startbild.
    private func series(_ values: [Double], restarts: Set<Int> = [], apart: Set<Int> = [], weak: Set<Int> = [],
                        in context: ModelContext) -> [HairCheck] {
        values.enumerated().map { index, value in
            let check = HairCheck(date: day((index - values.count + 1) * 28), photo: Data([1]), extraPhotos: [Data([1]), Data([1])],
                                  analysis: rated([value, 7, 7], capture: weak.contains(index) ? "partly" : "good"))
            if restarts.contains(index) || apart.contains(index) { check.changes = HairChange.coloured.rawValue }
            if restarts.contains(index) { check.role = HairCheck.Role.newStart.rawValue }
            context.insert(check)
            return check
        }
    }

    private func store() throws -> (ModelContainer, ModelContext) {
        let container = try ModelContainer(for: HairCheck.self, Treatment.self, CareLog.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        return (container, container.mainContext)
    }

    private func lines(_ story: HairMath.Story) -> [String] { StoryNotes.lines(story, weakReason: nil, showsTreatment: false) }

    private func states(_ values: [Double]) -> [HairMath.State] {
        HairMath.states(values.enumerated().map { HairMath.LevelEntry(date: day($0.offset * 28), analysis: rated([$0.element, 7, 7]), counts: true) })
    }

    // MARK: N5 Immer wieder neu begonnen

    /// 9 → 3 mit „gefärbt“ bei jedem Check: Früher stand sieben Mal „Dein neues Startbild“ da und sonst nichts.
    func testLossIsVisibleAlthoughEveryCheckRestarts() throws {
        let (container, context) = try store()
        let values: [Double] = [9, 8, 7, 6, 5, 4, 3]
        for apart in [false, true] {
            let marked = Set(1..<7)
            let all = apart ? series(values, apart: marked, in: context) : series(values, restarts: marked, in: context)
            for index in 2..<7 {
                let known = Array(all[0...index])
                let story = try XCTUnwrap(HairMath.story(of: all[index], in: known))
                XCTAssertTrue(story.isInterrupted, "Check \(index + 1)")
                XCTAssertEqual(story.title, T("verdict.interrupted"))
                XCTAssertTrue(story.previousCheck === all[0], "das allererste Startbild liegt daneben")
                XCTAssertFalse(story.isComparable, "getrennt nebeneinander, ohne Naht")
                XCTAssertEqual(story.previous[.hairline], .dense)
                XCTAssertTrue(lines(story).contains(T("slow.note")))
                XCTAssertFalse(Achievements.isSteady(known))
            }
            let last = try XCTUnwrap(HairMath.story(of: all[6], in: all))
            XCTAssertEqual(last.levels[.hairline], .veryThin, "die Stufe dieses Fotos, nicht die der alten Reihe")
            let text = try XCTUnwrap(last.originText)
            XCTAssertTrue(text.contains(DensityLevel.dense.title) && text.contains(DensityLevel.veryThin.title))
            XCTAssertTrue(lines(last).contains(text))
            let pair = try XCTUnwrap(HairMath.comparePair(all, zone: .hairline))
            XCTAssertTrue(pair.before === all[0] && pair.after === all[6], "auch im Vergleich das erste und das letzte Foto")
        }
        withExtendedLifetime(container) {}
    }

    /// Jeder zweite oder dritte Check neu: Auch dann kommen nie vier passende Checks zusammen.
    func testEverySecondOrThirdRestartIsNamedToo() throws {
        let (container, context) = try store()
        for step in [2, 3] {
            let marks = Set(stride(from: step, to: 9, by: step))
            let all = series([9, 8, 8, 7, 6, 6, 5, 4, 3], restarts: marks, in: context)
            XCTAssertTrue(HairMath.isInterrupted(all), "jeder \(step). Check")
            XCTAssertEqual(HairMath.story(of: all[8], in: all)?.title, T("verdict.interrupted"))
        }
        withExtendedLifetime(container) {}
    }

    func testOneRestartIsFineAndHidesNoLoss() throws {
        let (container, context) = try store()
        let calm = series([7, 7, 7, 7, 7, 7], restarts: [2], in: context)
        for index in 2..<6 {
            let story = try XCTUnwrap(HairMath.story(of: calm[index], in: Array(calm[0...index])))
            XCTAssertFalse(story.isInterrupted)
            XCTAssertNil(story.originText, "ohne Rückgang kein Wort dazu")
        }
        // Nach dem Neustart kommt eine ganze Reihe zusammen. Der Unterschied zum allerersten Startbild bleibt trotzdem genannt.
        let lower = series([9, 6, 4, 4, 4, 4, 4], restarts: [1, 2], in: context)
        let story = try XCTUnwrap(HairMath.story(of: lower[6], in: lower))
        XCTAssertFalse(story.isInterrupted)
        XCTAssertEqual(story.verdict, .unchanged)
        let text = try XCTUnwrap(story.originText)
        XCTAssertTrue(lines(story).contains(text))
        withExtendedLifetime(container) {}
    }

    // MARK: N6 und K13 Offen gesagt

    func testSlowLossIsExplainedInEightLanguages() throws {
        let (container, context) = try store()
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        let calm = series([7, 7, 7, 7, 7, 7, 7], in: context), open = series([7, 7, 7, 5], in: context)
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            let note = T("slow.note")
            XCTAssertNotEqual(note, "slow.note", code)
            XCTAssertNotEqual(T("paywall.honest"), "paywall.honest", code)
            for index in 1..<6 {
                let story = try XCTUnwrap(HairMath.story(of: calm[index], in: Array(calm[0...index])))
                XCTAssertEqual(story.verdict, .unchanged)
                XCTAssertTrue(lines(story).contains(note), "\(code), Check \(index + 1)")
            }
            let late = try XCTUnwrap(HairMath.story(of: calm[6], in: calm))
            XCTAssertFalse(lines(late).contains(note), "nach sechs Checks nicht mehr unter jedem Ergebnis")
            let pending = try XCTUnwrap(HairMath.story(of: open[3], in: open))
            XCTAssertEqual(pending.verdict, .pending)
            XCTAssertTrue(lines(pending).contains(note), code)
        }
        withExtendedLifetime(container) {}
    }

    // MARK: Neue Regel

    func testNothingIsReportedBeforeTheFourthCheck() {
        XCTAssertEqual(HairMath.firstVerdict, 4, "steht so auf der Bezahlseite")
        for series in [[9.0, 1, 1], [9, 9, 1], [1, 9, 9], [9, 5, 1]] {
            for state in states(series) { XCTAssertFalse([.thinner, .denser].contains(state.change.verdict), "\(series)") }
        }
        XCTAssertEqual(states([7, 7, 4, 4]).last?.change.verdict, .thinner)
        XCTAssertEqual(states([4, 4, 7, 7]).last?.change.verdict, .denser)
    }

    func testOutliersDoNotAddUp() {
        // Mittel aus drei gegen drei: genau zwei Punkte Unterschied, aber nur wegen zweier Ausreißer.
        XCTAssertEqual(states([10, 7, 7, 7, 7, 4]).last?.change.trends[.hairline], .unsure)
        // Zwei gegen zwei: im Mittel drei Punkte, aber ein Paar passt nicht.
        XCTAssertFalse(states([7, 7, 6, 2]).contains { $0.change.verdict == .thinner })
        XCTAssertEqual(states([7, 7, 7, 5, 5, 5]).last?.change.verdict, .thinner, "drei klare gegen drei")
    }

    /// Ein Sprung gleich nach dem Startbild: Sehr groß wird er gemeldet, sonst offen genannt und nie als „kein Unterschied“ gezeigt.
    func testAJumpRightAfterTheStartIsNeverHidden() throws {
        XCTAssertEqual(states([9, 3, 3, 3]).last?.change.verdict, .thinner)
        let (container, context) = try store()
        let all = series([7, 4, 4, 4, 4, 4, 4, 4, 4], in: context)
        for index in 1..<9 {
            let story = try XCTUnwrap(HairMath.story(of: all[index], in: Array(all[0...index])))
            XCTAssertEqual(story.verdict, .pending, "Check \(index + 1)")
            XCTAssertEqual(story.isStartApart, index >= 3)
            XCTAssertEqual(lines(story).contains(T("start.apart")), index >= 3)
            XCTAssertTrue(story.previousCheck === all[0])
        }
        XCTAssertFalse(Achievements.isSteady(all))
        withExtendedLifetime(container) {}
    }

    /// Dieselbe Reihe wie `testFixedRandomSeriesStaysUnderTenPercent`, aber jedes zehnte Foto ist ein Ausreißer um drei Punkte
    /// (Streuung 0,6 je Bereich, 0,4 gemeinsames Licht). Die vorige Regel meldete hier in 22 % der Halbjahre etwas Falsches.
    func testOutliersStayUnderTenPercent() {
        var random = Noise(state: 28_122_027)
        let rounds = 4_000
        func share(_ start: (Int) -> [Double], _ hit: ([HairMath.State]) -> Bool) -> Double {
            var count = 0
            for _ in 0..<rounds {
                let states = HairMath.states((0..<7).map { index in
                    var shift = random.next() * 0.4
                    if random.unit() < 0.1 { shift += random.unit() < 0.5 ? -3 : 3 }
                    let values = start(index).map { min(max(($0 + shift + random.next() * 0.6).rounded(), 1), 10) }
                    return HairMath.LevelEntry(date: day(index * 28), analysis: rated(values), counts: true)
                })
                if hit(states) { count += 1 }
            }
            return Double(count) / Double(rounds)
        }
        XCTAssertLessThan(share({ _ in [7, 7, 7] }) { $0.contains { $0.change.verdict == .thinner || $0.change.verdict == .denser } }, 0.10)
        // Gegenprobe: Ein echter Rückgang um drei Punkte wird trotz der Ausreißer meist erkannt.
        XCTAssertGreaterThan(share({ [$0 < 3 ? 7 : 4, 7, 7] }) { $0.last?.tracks[.hairline]?.trend == .down }, 0.80)
    }

    private struct Noise {
        var state: UInt64

        mutating func unit() -> Double {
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

    // MARK: K10 Immer unsicher

    func testPermanentlyUncertainPhotosAreNamed() throws {
        let (container, context) = try store()
        let all = series([7, 7, 6, 7, 7], weak: [2, 3], in: context)
        let counts = all.indices.map { HairMath.story(of: all[$0], in: Array(all[0...$0]))?.unsureInRow }
        XCTAssertEqual(counts, [0, 0, 1, 2, 0])
        let second = try XCTUnwrap(HairMath.story(of: all[3], in: Array(all[0...3])))
        XCTAssertTrue(lines(second).contains(T("weak.again")))
        let first = try XCTUnwrap(HairMath.story(of: all[2], in: Array(all[0...2])))
        XCTAssertFalse(lines(first).contains(T("weak.again")), "einmal ist kein Muster")
        withExtendedLifetime(container) {}
    }

    /// „Ergebnis trotzdem ansehen“ zählt genau einmal je Foto; ein neues Foto beginnt wieder bei null.
    func testSeeingAWeakResultCountsOnce() {
        var memory = ScanMemory()
        memory.shown = rated([5, 5, 5], capture: "poor")
        XCTAssertTrue(memory.accept())
        XCTAssertFalse(memory.accept(), "eine Nachfrage zum selben Foto kostet nichts")
        memory.retake()
        XCTAssertEqual(memory.weakShots, 1)
        XCTAssertTrue(memory.accept())
        memory.shown = rated([5, 5, 5])
        memory.retake()
        XCTAssertEqual(memory.weakShots, 1, "ein gutes Foto zählt nicht als unsicher")
    }

    // MARK: K11 Wörter

    func testMoreWordsAndNegationsBehindTheWord() {
        let cases: [(String, String, [Symptom])] = [
            ("de", "Da ist ein kahler Fleck", [.patchy]), ("de", "Ich habe kahle Flecken", [.patchy]), ("de", "ein rundes Loch im Haar", [.patchy]),
            ("de", "rote Stellen am Oberkopf", [.redness]), ("de", "Haarausfall auf einmal", [.sudden]), ("de", "Es nässt", [.wound]),
            ("en", "red spots on my scalp", [.redness]), ("es", "manchas rojas en la cabeza", [.redness]), ("it", "macchie rosse in testa", [.redness]),
            ("pt", "manchas vermelhas na cabeça", [.redness]), ("nl", "rode plekken op mijn hoofd", [.redness]),
            ("pl", "czerwone plamy na głowie", [.redness]), ("fr", "des taches rouges", [.redness]),
            ("de", "Es juckt nicht", []), ("de", "Es juckt gar nicht mehr", []), ("nl", "Het jeukt helemaal niet", []), ("fr", "Ça gratte pas", []),
            ("de", "Weh tut es nicht", []), ("de", "Ich habe rote Haare", []), ("de", "Mit nassen Haaren fotografiert", []),
            // Hier steht „nicht“ auch dahinter, die Beschwerde bleibt aber.
            ("de", "Die Schmerzen gehen nicht weg", [.pain]), ("de", "Es juckt nicht nur am Hinterkopf", [.itch]),
            ("de", "Das Jucken hört nicht auf", [.itch]), ("de", "Es juckt nicht und schmerzt", [.pain]), ("de", "Es juckt nicht, aber es blutet", [.wound])
        ]
        for (language, text, expected) in cases { XCTAssertEqual(Symptom.found(in: text, language: language), expected, text) }
    }

    // MARK: K12 Kalendertage

    /// Check um 18 Uhr, Erinnerung am 14. Tag um 10 Uhr: Das sind erst 13,67 mal 24 Stunden, aber zwei Wochen.
    func testTwoWeeksAreCountedInCalendarDays() throws {
        let evening = try XCTUnwrap(calendar.date(bySettingHour: 18, minute: 0, second: 0, of: .now))
        let morning = try XCTUnwrap(calendar.date(bySettingHour: 10, minute: 0, second: 0, of: day(14, from: evening)))
        XCTAssertFalse(HairMath.isTooSoon(last: evening, now: morning))
        XCTAssertTrue(HairMath.isTooSoon(last: evening, now: day(-1, from: morning)))
        let states = HairMath.states([evening, morning].map { HairMath.LevelEntry(date: $0, analysis: rated([7, 7, 7]), counts: true) })
        XCTAssertEqual(states.last?.appointments, 2, "zwei Termine, nicht einer")
    }
}

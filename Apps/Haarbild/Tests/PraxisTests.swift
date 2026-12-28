import XCTest
import SwiftData
import PhotoCore
@testable import Haarbild

/// Dritte Nachprüfung vom 28.12.2026: Bei „lichter“ steht überall der Rat zur Hautarztpraxis (N8), dazu K11 und K14 bis K17.
@MainActor
final class PraxisTests: XCTestCase {
    private let calendar = Calendar.current

    private func day(_ offset: Int) -> Date { calendar.date(byAdding: .day, value: offset, to: .now) ?? .now }

    private func rated(_ values: [Double], capture: String = "good") -> HairAnalysis {
        HairAnalysis(usable: true, issue: "none", confidence: "medium", scale: "norwood", stageLow: 2, stageHigh: 3, densityIndex: 0,
                     zones: zip(HairZone.allCases, values).map { ZoneRating(zone: $0.rawValue, density: $1, comment: "") },
                     pattern: "", hairType: "", scalp: "healthy", scalpNote: "", carePlan: [], changeVsPrevious: "",
                     comparable: "yes", comparableNote: "", seeDoctor: false, doctorReason: "", summary: "", note: "",
                     capture: capture, captureIssues: [])
    }

    private func store() throws -> (ModelContainer, ModelContext) {
        let container = try ModelContainer(for: HairCheck.self, Treatment.self, CareLog.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        return (container, container.mainContext)
    }

    /// Alle vier Wochen ein Check mit Ansatz, Oberkopf und Wirbel. `weak`: der letzte ist unsicher.
    private func checks(_ values: [[Double]], restarts: Set<Int> = [], weak: Bool = false, in context: ModelContext) -> [HairCheck] {
        values.enumerated().map { index, value in
            let check = HairCheck(date: day((index - values.count + 1) * 28), photo: Data([1]), extraPhotos: [Data([1]), Data([1])],
                                  analysis: rated(value, capture: weak && index == values.count - 1 ? "partly" : "good"))
            if restarts.contains(index) {
                check.changes = HairChange.coloured.rawValue
                check.role = HairCheck.Role.newStart.rawValue
            }
            context.insert(check)
            return check
        }
    }

    /// Nur der Ansatz ändert sich.
    private func hairline(_ values: [Double]) -> [[Double]] { values.map { [$0, 7, 7] } }

    private func story(_ all: [HairCheck]) throws -> HairMath.Story { try XCTUnwrap(all.last.flatMap { HairMath.story(of: $0, in: all) }) }

    private func lines(_ story: HairMath.Story) -> [String] { StoryNotes.lines(story, weakReason: nil, showsTreatment: false) }

    // MARK: N8

    /// Jede Art von „lichter“ an jedem Ort: Ergebnis, Heute und Einzelansicht, Vergleich, zwei Checks im Großen.
    func testEveryLossNamesTheDermatologistEverywhere() throws {
        let (container, context) = try store()
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        let losses: [(name: String, all: [HairCheck], zone: HairZone)] = [
            ("deutlich", checks(hairline([9, 9, 3, 3]), in: context), .hairline),
            ("Beispiel 7, 7, 4, 4, 4", checks(hairline([7, 7, 4, 4, 4]), in: context), .hairline),
            ("etwas", checks(hairline([7, 7, 7, 5, 5, 5]), in: context), .hairline),
            ("nach dem Startbild", checks(hairline([9, 3, 3, 3]), in: context), .hairline),
            ("überall deutlich", checks(Array(repeating: [9, 9, 9], count: 2) + Array(repeating: [5, 5, 5], count: 2), in: context), .crown),
            ("überall etwas", checks(Array(repeating: [8, 8, 8], count: 3) + Array(repeating: [6, 6, 6], count: 3), in: context), .crown),
            ("anderer Bereich dichter", checks([[3, 8, 7], [3, 8, 7], [9, 4, 7], [9, 4, 7]], in: context), HairZone.allCases[1]),
            ("dieses Foto unsicher", checks(hairline([9, 9, 3, 3, 3]), weak: true, in: context), .hairline)
        ]
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            let care = T("thinner.care")
            XCTAssertNotEqual(care, "thinner.care", code)
            for loss in losses {
                let saved = try story(loss.all), last = try XCTUnwrap(loss.all.last)
                XCTAssertEqual(lines(saved).filter { $0 == care }.count, 1, "\(code), \(loss.name): Heute und Einzelansicht")
                XCTAssertTrue(StoryNotes.overview(saved).contains(care), "\(code), \(loss.name): Vergleich")
                XCTAssertFalse(lines(saved).contains(T("slow.note")), "\(loss.name): nur ein Satz zur Praxis")
                let fresh = HairMath.story(new: try XCTUnwrap(last.analysis), date: last.date, history: Array(loss.all.dropLast()))
                XCTAssertTrue(lines(fresh).contains(care), "\(code), \(loss.name): Ergebnis")
                guard last.isSure else { continue }
                let trend = HairMath.pairTrend(loss.all[0], last, zone: loss.zone, in: loss.all)
                XCTAssertEqual(trend, .down, loss.name)
                XCTAssertTrue(StoryNotes.pair(trend, appointments: loss.all.count).contains(care), "\(code), \(loss.name): zwei Checks")
            }
        }
        let calm = try story(checks(hairline([7, 7, 7, 7]), in: context))
        XCTAssertFalse(lines(calm).contains(T("thinner.care")), "ohne Rückgang nicht")
        withExtendedLifetime(container) {}
    }

    func testThreePointsAreCalledClear() throws {
        let (container, context) = try store()
        let title = HairZone.hairline.title
        for (values, strong) in [([9.0, 9, 3, 3], true), ([7, 7, 4, 4], true), ([7, 7, 7, 5, 5, 5], false)] {
            let all = checks(hairline(values), in: context), story = try story(all), last = all[all.count - 1]
            XCTAssertEqual(story.verdict, .thinner)
            XCTAssertEqual(story.title, T(strong ? "verdict.zone.thinner.strong" : "verdict.zone.thinner", title), "\(values)")
            XCTAssertEqual(story.change.strong.contains(.hairline), strong)
            XCTAssertEqual(HairMath.isStrongPair(all[0], last, zone: .hairline, in: all), strong)
        }
        XCTAssertEqual(HairWords.change(old: .dense, new: .thin, trend: .down, strong: true), T("zone.thinner.strong"))
        let everywhere = try story(checks(Array(repeating: [9, 9, 9], count: 2) + Array(repeating: [5, 5, 5], count: 2), in: context))
        XCTAssertEqual(everywhere.title, T("verdict.thinner.strong"))
        withExtendedLifetime(container) {}
    }

    // MARK: K14 und K15 Sprung gleich nach dem Startbild

    /// 8, 5, 5, 6, 5, 7, 6: Der eine höhere Wert löschte den Hinweis und brachte das Abzeichen „Gleich geblieben“.
    func testAJumpAfterTheStartEarnsNoBadge() throws {
        let (container, context) = try store()
        let all = checks(hairline([8, 5, 5, 6, 5, 7, 6]), in: context)
        for count in 4...7 {
            let known = Array(all.prefix(count)), story = try story(known)
            XCTAssertTrue(story.isStartApart, "Check \(count)")
            XCTAssertEqual(story.verdict, .pending, "Check \(count): nicht „kein Unterschied“")
            XCTAssertFalse(Achievements.isSteady(known), "Check \(count)")
            for shown in [lines(story), StoryNotes.overview(story)] {
                XCTAssertTrue(shown.contains(T("start.apart")))
                XCTAssertTrue(shown.contains(T("start.apart.fix")), "Ausweg")
                XCTAssertTrue(shown.contains(T("apart.care")), "auch bei plötzlichem Ausfall")
                XCTAssertFalse(shown.contains(T("slow.note")), "nicht nur „langsam“")
                XCTAssertFalse(shown.contains { $0.hasPrefix(T("result.sinceStart", "")) })
            }
        }
        XCTAssertEqual(HairMath.pairTrend(all[0], all[6], zone: .hairline, in: all), .unsure, "auch im Großen nicht „kein Unterschied“")
        XCTAssertTrue(HairMath.isApartPair(all[0], all[6], zone: .hairline, in: all))
        XCTAssertFalse(HairMath.isApartPair(all[1], all[6], zone: .hairline, in: all), "nur gegen das Startbild")
        XCTAssertTrue(StoryNotes.pair(.unsure, appointments: 7, isApart: true).contains(T("apart.care")))
        XCTAssertTrue(Achievements.isSteady(checks(hairline([7, 7, 7, 6, 7, 7]), in: context)), "ruhige Reihe behält es")
        withExtendedLifetime(container) {}
    }

    /// Der genannte Ausweg stimmt: Das erste Foto markiert, danach gilt das zweite als Startbild.
    func testMarkingTheFirstPhotoStartsFromTheSecond() throws {
        let (container, context) = try store()
        let all = checks(hairline([8, 5, 5, 5, 5, 5, 5]), in: context)
        XCTAssertTrue(try story(all).isStartApart)
        all[0].correction = CheckCorrection.light.rawValue
        let story = try story(all)
        XCTAssertFalse(story.isStartApart)
        XCTAssertTrue(story.startCheck === all[1])
        XCTAssertEqual(story.verdict, .unchanged)
        withExtendedLifetime(container) {}
    }

    // MARK: K16 Neubeginn

    func testARestartNeedsThreePointsForThenAndNow() throws {
        let (container, context) = try store()
        let calm = checks(hairline([8, 8, 6, 6, 6, 6, 6]), restarts: [2], in: context), story = try story(calm)
        XCTAssertNil(story.originText, "zwei Punkte liegen oft am Foto")
        XCTAssertTrue(lines(story).contains(T("result.sinceNewStart", calm[2].date.dayMonth)), "„neues Startbild“, nicht das erste")
        XCTAssertFalse(lines(story).contains(T("result.sinceStart", calm[2].date.dayMonth)))
        let lower = checks(hairline([9, 9, 6, 6, 6, 6, 6]), restarts: [2], in: context)
        XCTAssertNotNil(try self.story(lower).originText, "drei Punkte bleiben genannt")
        withExtendedLifetime(container) {}
    }

    // MARK: K17 und „nicht sicher“

    func testTheOfferNamesTheFourthCheckBeforeTheFirst() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            let text = HairWords.startOffer(free: 3)
            XCTAssertTrue(text.contains(T("reveal.price", 3)) && text.contains(T("paywall.honest")), code)
        }
    }

    /// „Nicht sicher“ sagt, was es heißt und was das nächste Foto besser macht. Steht der Rat zur Aufnahme schon da, kommt kein zweiter.
    func testUncertainMeansSomethingAndHelps() throws {
        let (container, context) = try store()
        let open = try story(checks(hairline([7, 7, 7, 5]), in: context))
        XCTAssertEqual(open.verdict, .pending)
        XCTAssertTrue(lines(open).contains(T("pending.tip")))
        XCTAssertTrue(StoryNotes.overview(open).contains(T("verdict.pending.d")))
        XCTAssertEqual(StoryNotes.pair(.unsure, appointments: 4), [T("verdict.pending.d"), T("slow.note")])
        let apart = try story(checks(hairline([8, 4, 4, 4]), in: context))
        XCTAssertFalse(lines(apart).contains(T("pending.tip")), "hier liegt es am ersten Foto")
        withExtendedLifetime(container) {}
    }

    // MARK: K11 Rest

    func testHeavyLossIsRecognisedAndPhotosAtOnceAreNot() {
        let cases: [(String, String, [Symptom])] = [
            ("de", "Meine Haare fallen seit zwei Wochen stark aus", [.sudden]), ("de", "starker Haarausfall nach Fieber", [.sudden]),
            ("de", "Ich verliere sehr viele Haare", [.sudden]), ("en", "My hair is falling out fast", [.sudden]), ("en", "heavy hair loss", [.sudden]),
            ("fr", "Je perds beaucoup de cheveux", [.sudden]), ("es", "Se me cae mucho el pelo", [.sudden]), ("it", "Perdo molti capelli", [.sudden]),
            ("pt", "O cabelo cai muito", [.sudden]), ("nl", "Ik heb veel haaruitval", [.sudden]), ("pl", "Włosy mocno wypadają", [.sudden]),
            ("pt", "coçar muito", [.itch]),
            ("de", "Alle drei Fotos auf einmal gemacht", []), ("en", "I took the photos all at once", []),
            ("de", "Auf dem Foto fallen auf einmal Haare aus", [.sudden]), ("de", "Haarausfall auf einmal", [.sudden]),
            ("de", "Kein starker Haarausfall", []), ("de", "Mein Haar ist stark und dick", []), ("de", "Die Haare fallen schnell ins Gesicht", []),
            ("de", "Der Haarausfall ist nicht stark", []), ("en", "I am losing weight fast", [])
        ]
        for (language, text, expected) in cases { XCTAssertEqual(Symptom.found(in: text, language: language), expected, text) }
    }
}

import XCTest
import PhotoCore
@testable import Fangbuch

/// Die Urteilszeile der neuen Gestaltung: Schonmaß und Schonzeit zusammen, nie mehr versprochen als `RuleCheck` hergibt.
final class CatchAnswerTests: XCTestCase {
    override func setUp() {
        super.setUp()
        useProvenTables()
    }

    private func day(_ day: Int, _ month: Int) -> Date {
        RuleCheck.calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: 12))!
    }

    private func answer(_ date: Date, _ length: LengthInfo, of species: FishSpecies = .brown_trout, confidence: String = "confirmed",
                        now: Date? = nil) -> CatchAnswer {
        let outcome = RuleCheck.evaluate(species: species, confidence: confidence, alternatives: [], region: .by, date: date, length: length)
        let text = VerdictText(outcome: outcome, species: species, region: .by, length: length, date: date, now: now ?? date)
        return CatchAnswer(text: text, outcome: outcome, species: species, region: .by, length: length, date: date, now: now ?? date)
    }

    private var least: String { T("verdict.size.d", CatchInsights.cm(26).glued, FishingRegion.by.title) }

    func testEveryStateNamesTheMinimumSize() {
        let june = day(13, 6), november = day(10, 11)
        let guess = LengthInfo.estimated(low: 49, mid: 52, high: 55)
        let states: [CatchAnswer] = [answer(june, .measured(52)), answer(june, .measured(23)), answer(june, guess), answer(november, guess),
                                     answer(june, .estimated(low: 24, mid: 26, high: 28)), answer(june, guess, confidence: "high")]
        for state in states {
            XCTAssertFalse(state.title.isEmpty)
            XCTAssertTrue(state.lines.contains { $0.hasPrefix(least) }, "\(state)")
        }
    }

    func testTitles() {
        let june = day(13, 6), november = day(10, 11)
        XCTAssertEqual(answer(june, .measured(52)).title, T("verdict.reached"))
        XCTAssertEqual(answer(june, .measured(23)).title, T("result.short", CatchInsights.cm(3).glued))
        XCTAssertEqual(answer(june, .estimated(low: 24, mid: 26, high: 28)).title, Verdict.borderline.title)
        XCTAssertEqual(answer(november, .measured(52)).title, T("verdict.season.today", MonthDay(15, 3).text.glued))
        let both = answer(november, .measured(23))
        XCTAssertEqual(both.title, T("verdict.season.today", MonthDay(15, 3).text.glued))
        XCTAssertEqual(both.strong, T("result.short", CatchInsights.cm(3).glued), "zu kurz und Schonzeit: beides steht da")
        XCTAssertEqual(both.lines, [T("result.short", CatchInsights.cm(3).glued), least])
    }

    /// „Maß erreicht“ nie aus einer Schätzung, nie vor der Bestätigung der Art, nie ohne Beleg und nie mit „heute“ an einem anderen Tag.
    func testNeverPromisesTooMuch() {
        let june = day(13, 6)
        let reached = T("verdict.reached")
        let guess = LengthInfo.estimated(low: 49, mid: 52, high: 55)
        XCTAssertNotEqual(answer(june, guess).title, reached)
        XCTAssertEqual(answer(june, guess).strong, T("verdict.guess.note"))
        XCTAssertNotEqual(answer(june, .measured(52), confidence: "high").title, reached)
        XCTAssertNotEqual(answer(june, .measured(52), now: day(14, 6)).title, reached)
        XCTAssertNotEqual(answer(june, .measured(70), of: .eel).title, reached, "ohne Beleg")
        XCTAssertNotEqual(answer(june, .estimated(low: 20, mid: 22, high: 24)).title, T("result.short", CatchInsights.cm(2).glued),
                          "aus einer Schätzung keine genaue Zahl")
    }

    func testButtonFitsTheVerdict() {
        for verdict in Verdict.allCases {
            let key = verdict.suggestsRelease ? "result.save.released" : "result.save.short"
            XCTAssertEqual(CatchAnswer.saveTitle(verdict, released: true), T(key))
            XCTAssertEqual(CatchAnswer.saveTitle(verdict, released: false), T("result.save.short"), "entnommen heißt nie zurückgesetzt")
        }
    }
}

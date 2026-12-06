import XCTest
import PhotoCore
@testable import GainPlate

/// Urteil Aufgaben-1 (2.12.2026): Im Schutzfall darf der Reiter „Plan“ weder Zielgewicht und Tempo noch eine
/// Trend-Aussage („wie geplant“) zeigen. Dazu die Tageshilfen der Aufgaben-Folgen (Wochentag, „vorgestern“).
final class PlanPreviewRowsTests: XCTestCase {
    func testGoalRowHasNoNumbersInProtection() {
        XCTAssertNil(PlanPreviewRows.goalValue(targetKg: 74, weeklyGainKg: 0.3, state: .protectionCase))
        XCTAssertFalse(PlanPreviewRows.headShowsNumbers(.protectionCase))
    }

    func testGoalRowHasNoNumbersWhenFewNumbersChosen() {
        XCTAssertNil(PlanPreviewRows.goalValue(targetKg: 74, weeklyGainKg: 0.3, state: .fewNumbersOnly))
        XCTAssertFalse(PlanPreviewRows.headShowsNumbers(.fewNumbersOnly))
    }

    func testGoalRowShowsNumbersNormally() {
        let value: String? = PlanPreviewRows.goalValue(targetKg: 74, weeklyGainKg: 0.3, state: .normal)
        XCTAssertNotNil(value)
        XCTAssertTrue(PlanPreviewRows.headShowsNumbers(.normal))
    }

    func testEveryProtectionCombinationHidesGoalNumbers() {
        for state in GateState.allCombinations where state.protection {
            XCTAssertNil(PlanPreviewRows.goalValue(targetKg: 74, weeklyGainKg: 0.3, state: state), state.refreshKey)
        }
    }

    func testProtectionWordsAreNeutralEvenWhenDefining() {
        for maintaining in [false, true] {
            for defining in [false, true] {
                let key: String = PlanPreviewRows.headWordsKey(state: .protectionCase, maintaining: maintaining,
                                                               defining: defining)
                XCTAssertEqual(key, "astra1.plan.words.protected")
            }
        }
    }

    func testNoTrendJudgementInPlanWords() {
        let forbidden: [String] = ["wie geplant", "as planned", "im Lot", "on track", "nimmst"]
        let keys: [String] = [
            PlanPreviewRows.headWordsKey(state: .protectionCase, maintaining: false, defining: false),
            PlanPreviewRows.headWordsKey(state: .fewNumbersOnly, maintaining: false, defining: false),
            PlanPreviewRows.headWordsKey(state: .fewNumbersOnly, maintaining: true, defining: false)
        ]
        for key in keys {
            let text: String = T(key)
            XCTAssertNotEqual(text, key, "Text fehlt: \(key)")
            for word in forbidden {
                XCTAssertFalse(text.localizedCaseInsensitiveContains(word), "\(key): \(word)")
            }
        }
    }

    func testFewNumbersWordsNameTheGoal() {
        XCTAssertEqual(PlanPreviewRows.headWordsKey(state: .fewNumbersOnly, maintaining: true, defining: false),
                       "prot4.plan.words.hold")
        XCTAssertEqual(PlanPreviewRows.headWordsKey(state: .fewNumbersOnly, maintaining: false, defining: false),
                       "prot4.plan.words.gain")
    }

    // MARK: Tageshilfen der Aufgaben-Folgen

    private var gregorian: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        return calendar
    }

    func testNextAndLastSaturday() {
        let calendar: Calendar = gregorian
        let start: Date = Date(timeIntervalSince1970: 1_796_000_000)
        for offset in 0..<7 {
            let now: Date = calendar.date(byAdding: .day, value: offset, to: start) ?? start
            let next: Date = TaskDays.nextSaturday(after: now, calendar: calendar)
            let last: Date = TaskDays.lastSaturday(before: now, calendar: calendar)
            XCTAssertEqual(calendar.component(.weekday, from: next), 7)
            XCTAssertEqual(calendar.component(.weekday, from: last), 7)
            let ahead: Int = -TaskDays.daysAgo(next, now: now, calendar: calendar)
            let back: Int = TaskDays.daysAgo(last, now: now, calendar: calendar)
            XCTAssertTrue((1...7).contains(ahead), "voraus \(ahead)")
            XCTAssertTrue((1...7).contains(back), "zurück \(back)")
        }
    }

    func testRelativeWords() {
        let calendar: Calendar = gregorian
        let now: Date = Date(timeIntervalSince1970: 1_796_000_000)
        let twoDays: Date = calendar.date(byAdding: .day, value: -2, to: now) ?? now
        let oneDay: Date = calendar.date(byAdding: .day, value: -1, to: now) ?? now
        XCTAssertEqual(TaskDays.relativeWords(twoDays, now: now, calendar: calendar), T("astra1.day.dayBefore"))
        XCTAssertEqual(TaskDays.relativeWords(oneDay, now: now, calendar: calendar), T("astra1.day.yesterday"))
        XCTAssertEqual(TaskDays.relativeWords(now, now: now, calendar: calendar), T("astra1.day.today"))
        XCTAssertTrue(TaskDays.chosenText(twoDays, now: now, calendar: calendar).contains(T("astra1.day.dayBefore")))
    }
}

import PDFKit
import XCTest
@testable import Zyklus

/// Ein Satz zum Eintrag und der Bericht auf einer Seite.
final class AntwortBerichtTests: XCTestCase {
    private func d(_ m: Int, _ day: Int) -> Date {
        CycleMath.calendar.date(from: DateComponents(year: 2026, month: m, day: day))!
    }

    /// Perioden alle 28 Tage ab 1. Januar, je 4 Tage; `cramps` = Zyklen mit Krämpfen an Zyklustag 3,
    /// `other` = Zyklen mit Kopfschmerz an Zyklustag 10.
    private func diary(cycles: Int, cramps: Set<Int>, other: Set<Int> = []) -> [DayValue] {
        var values: [DayValue] = []
        for i in 0..<cycles {
            let start = CycleMath.add(i * 28, to: d(1, 1))
            for k in 0..<4 {
                var v = DayValue(day: CycleMath.add(k, to: start), isPeriod: true)
                if k == 2, cramps.contains(i) { v.symptoms = [.cramps] }
                values.append(v)
            }
            if other.contains(i) { values.append(DayValue(day: CycleMath.add(9, to: start), symptoms: [.headache])) }
        }
        return values
    }

    private func echo(_ values: [DayValue], day: Date, today: Date) -> EntryEcho? {
        guard let saved = values.first(where: { $0.day == day }) else { return nil }
        return EntryEcho.make(saved: saved, values: values, periods: CycleMath.spans(of: values), today: today)
    }

    func testFrequencyCountsCyclesAtTheSameCycleDay() {
        let values = diary(cycles: 5, cramps: [0, 2, 4], other: [1, 3])
        let day = CycleMath.add(4 * 28 + 2, to: d(1, 1))
        XCTAssertEqual(echo(values, day: day, today: day)?.kind, .often(symptom: .cramps, day: 3, count: 3, base: 5))
    }

    func testCyclesWithoutAnyComplaintDoNotCount() {
        let values = diary(cycles: 5, cramps: [2, 3, 4])
        let day = CycleMath.add(4 * 28 + 2, to: d(1, 1))
        XCTAssertEqual(echo(values, day: day, today: day)?.kind, .often(symptom: .cramps, day: 3, count: 3, base: 3))
    }

    func testTooFewCyclesSaysSo() {
        let values = diary(cycles: 2, cramps: [0, 1])
        let day = CycleMath.add(28 + 2, to: d(1, 1))
        XCTAssertEqual(echo(values, day: day, today: day)?.kind, .tooFew(base: 2))
    }

    func testRunningCycleThatHasNotReachedTheDayIsNotCounted() {
        let values = diary(cycles: 5, cramps: [], other: [0, 1, 2, 3])
        let day = CycleMath.add(3 * 28 + 9, to: d(1, 1))
        // Heute ist Zyklustag 4 des fünften Zyklus: Zyklustag 10 kommt dort erst noch.
        let today = CycleMath.add(4 * 28 + 3, to: d(1, 1))
        XCTAssertEqual(echo(values, day: day, today: today)?.kind, .often(symptom: .headache, day: 10, count: 4, base: 4))
    }

    func testBleedingIsCountedButNotOnTheFirstDay() {
        let values = diary(cycles: 4, cramps: [])
        let third = CycleMath.add(3 * 28 + 1, to: d(1, 1))
        XCTAssertEqual(echo(values, day: third, today: third)?.kind, .often(symptom: nil, day: 2, count: 4, base: 4))
        let first = CycleMath.add(3 * 28, to: d(1, 1))
        XCTAssertNil(echo(values, day: first, today: first))
    }

    func testWithoutPeriodAndForPrivateEntries() {
        let lonely = [DayValue(day: d(3, 3), symptoms: [.headache])]
        XCTAssertEqual(echo(lonely, day: d(3, 3), today: d(3, 3))?.kind, .noCycleDay)
        let private1 = [DayValue(day: d(3, 3), symptoms: [.sexProtected, .pillTaken])]
        XCTAssertNil(echo(private1, day: d(3, 3), today: d(3, 3)))
    }

    func testReportNamesSpanAndCommonSymptomsFromTheSameEntries() throws {
        let values = diary(cycles: 7, cramps: [0, 1, 3, 4, 5], other: [0, 1])
        let content = CycleReport.content(logs: values, limit: nil)
        XCTAssertNotNil(content.span)
        XCTAssertEqual(content.common.map(\.value), [T("hist.patterns.in", 5, 7), T("hist.patterns.in", 2, 7)])
        let csv = CycleReport.csv(logs: values)
        let days = try XCTUnwrap(CycleReport.values(csv: csv, today: d(12, 30)))
        XCTAssertEqual(CycleReport.content(logs: days, limit: nil).common, content.common)
    }

    func testSixCyclesFitOnOnePage() throws {
        var values = diary(cycles: 7, cramps: [0, 1, 2, 3, 4, 5, 6], other: [0, 1, 2, 3, 4, 5])
        for i in values.indices where values[i].isPeriod {
            values[i].symptoms.formUnion([.backPain, .tenderBreasts, .calm, .energetic])
        }
        let data = CycleReport.pdf(logs: values, limit: nil, today: d(12, 30))
        XCTAssertEqual(try XCTUnwrap(PDFDocument(data: data)).pageCount, 1)
    }
}

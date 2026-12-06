import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// GP-0037 (D208, Nr. 18): Wochenwert, Band und Richtung der Gewichtskurve (Stufe 2) als reine Rechnung.
@MainActor
final class Z2WeightWeekCurveTests: XCTestCase {
    private let cal = Calendar.current
    private var containers: [ModelContainer] = []

    override func tearDown() {
        containers.removeAll()
        super.tearDown()
    }

    /// Mittag des Tages, `back` Tage vor einem festen Bezugstag.
    private func day(_ back: Int, hour: Int = 12) -> Date {
        let base = cal.date(from: DateComponents(year: 2026, month: 6, day: 30)) ?? .now
        let d = cal.date(byAdding: .day, value: -back, to: base) ?? base
        return cal.date(byAdding: .hour, value: hour, to: d) ?? d
    }

    private func entries(_ list: [(Int, Double)]) -> [(date: Date, kg: Double)] {
        list.map { (date: day($0.0), kg: $0.1) }
    }

    // MARK: Wenige Werte

    func testNoValuesGivesEmptyCurveAndNotEnough() {
        XCTAssertEqual(WeightWeekCurve.make([]), [])
        XCTAssertEqual(WeightWeekCurve.direction([]), .notEnough)
    }

    func testSingleValueHasNoBand() {
        let curve = WeightWeekCurve.make(entries([(3, 70)]))
        XCTAssertEqual(curve.count, 1)
        XCTAssertEqual(curve[0].weekKg, 70, accuracy: 0.0001)
        XCTAssertEqual(curve[0].lowKg, 70, accuracy: 0.0001)
        XCTAssertEqual(curve[0].highKg, 70, accuracy: 0.0001)
        XCTAssertEqual(WeightWeekCurve.direction(curve), .notEnough)
    }

    func testFewValuesWithinOneWeekAveragedAndBand() {
        let curve = WeightWeekCurve.make(entries([(4, 70), (2, 71), (0, 72)]))
        XCTAssertEqual(curve.count, 3)
        XCTAssertEqual(curve[1].weekKg, 70.5, accuracy: 0.0001)
        XCTAssertEqual(curve[2].weekKg, 71, accuracy: 0.0001)
        XCTAssertEqual(curve[2].lowKg, 70, accuracy: 0.0001)
        XCTAssertEqual(curve[2].highKg, 72, accuracy: 0.0001)
        // Alles innerhalb einer Woche: noch keine Richtung.
        XCTAssertEqual(WeightWeekCurve.direction(curve), .notEnough)
    }

    func testSeveralWeighInsOnOneDayCountOnce() {
        let list: [(date: Date, kg: Double)] = [(date: day(1, hour: 7), kg: 70), (date: day(1, hour: 20), kg: 72),
                                                (date: day(0), kg: 71), (date: day(0), kg: 0)]
        let daily = WeightWeekCurve.dailyValues(list)
        XCTAssertEqual(daily.count, 2)
        XCTAssertEqual(daily[0].kg, 71, accuracy: 0.0001)
        let curve = WeightWeekCurve.make(list)
        XCTAssertEqual(curve.count, 2)
        XCTAssertEqual(curve[1].weekKg, 71, accuracy: 0.0001)
    }

    // MARK: Fenster und Lücken

    func testWindowIsSevenCalendarDays() {
        // Tag 7 vor dem letzten fällt heraus, Tag 6 zählt mit.
        let curve = WeightWeekCurve.make(entries([(7, 60), (6, 70), (0, 72)]))
        XCTAssertEqual(curve.last?.weekKg ?? 0, 71, accuracy: 0.0001)
        XCTAssertEqual(curve.last?.lowKg ?? 0, 70, accuracy: 0.0001)
    }

    func testGapStartsNewSegmentAndDoesNotMixWeeks() {
        let curve = WeightWeekCurve.make(entries([(40, 68), (39, 68.4), (10, 70), (9, 70.2)]))
        XCTAssertEqual(curve.map(\.segment), [0, 0, 1, 1])
        // Nach der Lücke nur die neuen Werte im Wochenwert.
        XCTAssertEqual(curve[2].weekKg, 70, accuracy: 0.0001)
        XCTAssertEqual(curve[3].weekKg, 70.1, accuracy: 0.0001)
    }

    func testGapOfExactlyFourteenDaysKeepsSegment() {
        let curve = WeightWeekCurve.make(entries([(14, 70), (0, 70)]))
        XCTAssertEqual(curve.map(\.segment), [0, 0])
    }

    func testGapLongerThanReferenceWindowGivesNotEnough() {
        // Letzte Bezugs-Wiegung liegt mehr als 28 Tage zurück.
        let curve = WeightWeekCurve.make(entries([(40, 68), (0, 72)]))
        XCTAssertEqual(WeightWeekCurve.direction(curve), .notEnough)
    }

    // MARK: Ausreißer

    func testOutlierIgnoredForWeekValueAndBand() {
        // 7,0 statt 70,0 (Tippfehler) und 80 kg an einem Tag: beide weit weg vom Median.
        let curve = WeightWeekCurve.make(entries([(5, 70), (4, 70.4), (3, 7.0), (2, 70.2), (1, 80), (0, 70.6)]))
        let last = curve.last
        XCTAssertEqual(last?.weekKg ?? 0, 70.3, accuracy: 0.0001)
        XCTAssertEqual(last?.lowKg ?? 0, 70, accuracy: 0.0001)
        XCTAssertEqual(last?.highKg ?? 0, 70.6, accuracy: 0.0001)
    }

    func testNormalSwingIsNotAnOutlier() {
        XCTAssertEqual(WeightWeekCurve.withoutOutliers([70, 71.5, 72]), [70, 71.5, 72])
        // Zwei Werte: ohne Median-Vergleich bleiben beide.
        XCTAssertEqual(WeightWeekCurve.withoutOutliers([70, 90]), [70, 90])
        XCTAssertEqual(WeightWeekCurve.median([3, 1, 2]), 2)
        XCTAssertEqual(WeightWeekCurve.median([4, 1, 2, 3]), 2.5)
        XCTAssertNil(WeightWeekCurve.median([]))
    }

    // MARK: Richtung

    private func curve(perWeek: Double) -> [WeightWeekCurve.Point] {
        // Täglich gewogen über 21 Tage mit gleichmäßiger Veränderung.
        WeightWeekCurve.make(entries((0...21).map { back in (back, 70 + perWeek * Double(21 - back) / 7) }))
    }

    func testDirectionThresholds() {
        XCTAssertEqual(WeightWeekCurve.direction(curve(perWeek: 0)), .steady)
        XCTAssertEqual(WeightWeekCurve.direction(curve(perWeek: 0.15)), .steady)
        XCTAssertEqual(WeightWeekCurve.direction(curve(perWeek: -0.15)), .steady)
        XCTAssertEqual(WeightWeekCurve.direction(curve(perWeek: 0.25)), .up)
        XCTAssertEqual(WeightWeekCurve.direction(curve(perWeek: -0.25)), .down)
        XCTAssertEqual(WeightWeekCurve.direction(curve(perWeek: 0.5)), .up)
        XCTAssertEqual(WeightWeekCurve.direction(curve(perWeek: -0.5)), .down)
    }

    func testDirectionNeedsReferenceAtLeastSevenDaysBack() {
        XCTAssertEqual(WeightWeekCurve.direction(WeightWeekCurve.make(entries([(6, 70), (0, 75)]))), .notEnough)
        XCTAssertEqual(WeightWeekCurve.direction(WeightWeekCurve.make(entries([(7, 70), (0, 71)]))), .up)
        XCTAssertEqual(WeightWeekCurve.direction(WeightWeekCurve.make(entries([(28, 70), (0, 69)]))), .down)
    }

    func testSingleDailySpikeDoesNotFlipDirection() {
        // Ruhige drei Wochen, am letzten Tag 1,2 kg mehr (Wasser): Wochenwert bleibt etwa gleich.
        var list: [(Int, Double)] = (1...21).map { ($0, 70) }
        list.append((0, 71.2))
        XCTAssertEqual(WeightWeekCurve.direction(WeightWeekCurve.make(entries(list))), .steady)
    }

    // MARK: Schutzfall und Texte

    func testProtectionShowsNoCurveAndNoDirection() throws {
        let schema = Schema(GainPlateStore.modelTypes)
        let made = try ModelContainer(for: schema, configurations: [ModelConfiguration(UUID().uuidString, isStoredInMemoryOnly: true)])
        containers.append(made)
        let weights: [WeightEntry] = (0...21).map { WeightEntry(date: day($0), kg: 70 + Double($0) * 0.1) }
        weights.forEach { made.mainContext.insert($0) }
        let hidden = NewProgressSummary.make(plan: nil, weights: weights, meals: [], gate: .protectionCase,
                                             now: day(0))
        XCTAssertFalse(hidden.showsWeightNumbers)
        XCTAssertEqual(hidden.weekCurve(.all, now: day(0)), [])
        XCTAssertNil(hidden.weekDirection())
        let few = NewProgressSummary.make(plan: nil, weights: weights, meals: [], gate: .fewNumbersOnly,
                                          now: day(0))
        XCTAssertEqual(few.weekCurve(.all, now: day(0)), [])
        XCTAssertNil(few.weekDirection())
        let shown = NewProgressSummary.make(plan: nil, weights: weights, meals: [], gate: .normal, now: day(0))
        XCTAssertEqual(shown.weekCurve(.all, now: day(0)).count, 22)
        XCTAssertEqual(shown.weekCurve(.month, now: day(0)).count, 22)
        XCTAssertEqual(shown.weekDirection(), .down)
    }

    private func table(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                subdirectory: nil, localization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
    }

    func testSentencesExistAndPromiseNothing() throws {
        let directions: [WeightWeekCurve.Direction] = [.notEnough, .steady, .up, .down]
        let keys: [String] = directions.map(\.textKey) + ["s2.weightCurve.legend"]
        // Kein Ziel, kein Lob, kein Versprechen, keine Abnehm-Werbung.
        let banned: [String] = ["ziel", "super", "toll", "gut gemacht", "schaffst", "erreichst", "wirst", "bald",
                                "goal", "great", "well done", "you will", "you'll", "soon", "reach", "!"]
        for language in ["de", "en"] {
            let t = try table(language)
            for key in keys {
                let text = (t[key] ?? "").lowercased()
                XCTAssertFalse(text.isEmpty, "\(language): \(key)")
                for word in banned { XCTAssertFalse(text.contains(word), "\(language) \(key): \(word)") }
                XCTAssertEqual(NoLoseAdvertisingTests.loseHits(text), [], "\(language): \(key)")
            }
        }
    }
}

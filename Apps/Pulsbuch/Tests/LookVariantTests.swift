import XCTest
import CoreGraphics
import PhotoCore
@testable import Pulsbuch

/// Neue Gestaltung (`LookVariant.bold`): der Schalter und die Rechnung hinter Körper und Reihen.
@MainActor
final class LookVariantTests: XCTestCase {
    private let calendar = Calendar.current
    private let target = TargetRange(systolicBelow: 135, diastolicBelow: 85)

    private func date(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute)) ?? .distantPast
    }

    private func value(_ day: Int, _ hour: Int, _ systolic: Int, _ diastolic: Int) -> ReadingValue {
        ReadingValue(date: date(day, hour), systolic: systolic, diastolic: diastolic, pulse: 69)
    }

    // MARK: Schalter

    func testNewLookOnlyInTestBuilds() throws {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
        let name = "LookVariantTests"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        defaults.set("bold", forKey: LookVariant.storageKey)
        XCTAssertTrue(ReadingStore.ownKeys(defaults).contains(LookVariant.storageKey), "Wird mit allem anderen gelöscht")
    }

    // MARK: Heute

    private func items(_ values: [ReadingValue], plan: ReminderPlan, now: Date) throws -> [BoldPulse.Item] {
        let sitting = try XCTUnwrap(Insights.newestSitting(values, calendar: calendar))
        return BoldPulse.items(values, sitting: sitting, plan: plan, now: now, calendar: calendar)
    }

    func testOpenEveningStandsBesideTheMorning() throws {
        let morning = [value(10, 7, 134, 84), value(10, 7, 132, 84)]
        let found = try items(morning, plan: ReminderPlan(), now: date(10, 9))
        XCTAssertEqual(found.map(\.part), [.morning, .evening])
        XCTAssertEqual(found.map(\.isNewest), [true, false])
        XCTAssertNil(found[1].mean)
        XCTAssertNotNil(found[1].time)
        XCTAssertNil(try items(morning, plan: ReminderPlan(), now: date(10, 20)).last?.time, "Die Uhrzeit ist schon vorbei")
        XCTAssertNil(try items(morning, plan: .off, now: date(10, 9)).last?.time, "Ohne Erinnerung keine Uhrzeit")
        XCTAssertEqual(try items(morning, plan: ReminderPlan(eveningOn: false), now: date(10, 9)).count, 1)
        XCTAssertEqual(try items(morning, plan: ReminderPlan(), now: date(11, 9)).count, 1, "Von gestern ist nichts mehr offen")
    }

    func testAtMostTwoShapesAndAlwaysTheNewest() throws {
        let day = [value(10, 7, 133, 84), value(10, 14, 131, 82), value(10, 20, 129, 81)]
        let found = try items(day, plan: ReminderPlan(), now: date(10, 21))
        XCTAssertEqual(found.count, 2)
        XCTAssertEqual(found.last?.part, .evening)
        XCTAssertEqual(found.last?.isNewest, true)
        XCTAssertTrue(found.allSatisfy { $0.mean != nil })
    }

    func testBodyHangsBetweenTheLines() {
        let scale = BoldPulse.Scale([Average(systolic: 133, diastolic: 84)], target: target, height: 510)
        XCTAssertEqual(scale.y(135), 0, accuracy: 0.01)
        XCTAssertEqual(scale.y(133), 20, accuracy: 0.01)
        XCTAssertEqual(scale.y(85), 500, accuracy: 0.01)
        XCTAssertEqual(scale.y(84), 510, accuracy: 0.01)
    }

    func testFarValuesKeepTheOldPage() {
        XCTAssertTrue(BoldPulse.isShown([Average(systolic: 133, diastolic: 84)], target: target))
        XCTAssertTrue(BoldPulse.isShown([Average(systolic: 160, diastolic: 100)], target: target))
        XCTAssertFalse(BoldPulse.isShown([Average(systolic: 95, diastolic: 70)], target: target))
        XCTAssertFalse(BoldPulse.isShown([], target: target))
    }

    func testNumbersFitIntoEveryBody() {
        for page in stride(from: CGFloat(380), through: 720, by: 20) {
            for share in [CGFloat(0.4), 0.6, 0.96] {
                let plan = BoldPulse.heights(page, share: share, hasExcess: false)
                XCTAssertGreaterThanOrEqual(plan.hero * share, BoldPulse.leastBody - 0.01)
                XCTAssertGreaterThan(plan.hero, plan.week)
                for width in [CGFloat(100), 112, 136] {
                    let label: CGFloat = 17
                    let body = plan.hero * share
                    let found = BoldPulse.digits(body: body, width: width, label: label, most: 58)
                    let need = 1.42 * found.size + (found.hasNames ? 3 : 1) * label + 2 * BoldPulse.inset(width, body: body)
                    XCTAssertGreaterThanOrEqual(found.size, 28)
                    XCTAssertLessThanOrEqual(need, body + 0.01)
                }
            }
        }
        XCTAssertFalse(BoldPulse.heights(575, share: 0.96, hasExcess: false).isScrolling)
        XCTAssertTrue(BoldPulse.heights(440, share: 0.96, hasExcess: false).isScrolling)
    }

    // MARK: Bezahlseite

    /// Das Beispiel zeigt genau die Zahlen, die darüber stehen.
    func testExampleBarsHaveTheShownMean() {
        func mean(_ values: [Average?]) -> (Double, Double) {
            let all = values.compactMap { $0 }
            return (all.map(\.exactSystolic).reduce(0, +) / Double(all.count), all.map(\.exactDiastolic).reduce(0, +) / Double(all.count))
        }
        let before = mean(BoldBars.example.before)
        let now = mean(BoldBars.example.now)
        XCTAssertEqual(before.0, OfferView.example.previous.exactSystolic, accuracy: 0.001)
        XCTAssertEqual(before.1, OfferView.example.previous.exactDiastolic, accuracy: 0.001)
        XCTAssertEqual(now.0, OfferView.example.current.exactSystolic, accuracy: 0.001)
        XCTAssertEqual(now.1, OfferView.example.current.exactDiastolic, accuracy: 0.001)
    }

    func testOwnBarsUseOnlyRealReadings() {
        let values = [value(14, 7, 130, 80), value(14, 8, 134, 84), value(12, 7, 140, 90), value(6, 7, 150, 95), value(14, 20, 120, 70)]
        let found = BoldBars.series(values, part: .morning, days: 7, now: date(14, 9), calendar: calendar)
        XCTAssertEqual(found.now.count, 7)
        XCTAssertEqual(found.now.last??.exactSystolic, 132, "Zwei Messungen am selben Morgen, ohne den Abend")
        XCTAssertEqual(found.now.compactMap { $0 }.count, 2, "Tage ohne Messung bleiben leer")
        XCTAssertEqual(found.before.compactMap { $0 }.map(\.systolic), [150])
        let long = BoldBars.series(values, part: .morning, days: 90, now: date(14, 9), calendar: calendar)
        XCTAssertEqual(long.now.count, BoldBars.most)
        XCTAssertEqual(long.now.last??.count, 3, "Ein Abschnitt fasst mehrere Tage zusammen")
    }

    func testWordsAtTheLinesHaveRoom() {
        for height in [CGFloat(84), 124, 236] {
            let scale = BoldBars.Scale(BoldBars.example.all, target: target, height: height, label: 20)
            XCTAssertGreaterThanOrEqual(scale.y(135), 19.5)
            XCTAssertLessThanOrEqual(scale.y(85), height - 19.5)
        }
    }

    // MARK: Bericht

    func testRedIsExplainedOnlyWhenItIsThere() {
        let calm = [value(10, 7, 130, 80)]
        XCTAssertFalse(ReportView.hasOver(calm, .morning, target: target, calendar: calendar))
        XCTAssertTrue(ReportView.hasOver(calm + [value(11, 7, 136, 80)], .morning, target: target, calendar: calendar))
        XCTAssertFalse(ReportView.hasOver(calm + [value(11, 20, 136, 80)], .morning, target: target, calendar: calendar))
    }
}

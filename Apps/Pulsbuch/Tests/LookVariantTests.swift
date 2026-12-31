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

    /// Die Zahlen passen in jeden Körper, und bei üblichen Werten sind sie fast so groß wie auf der bisherigen Seite.
    func testNumbersFitIntoEveryBody() {
        let mean = ShownMean(systolic: 138, diastolic: 88)
        for page in stride(from: CGFloat(380), through: 720, by: 20) {
            for share in [CGFloat(0.4), 0.6, 0.96] {
                let width = BoldPulse.width(390)
                let most = TodayView.digits(page)
                let need = BoldPulse.figures(mean, size: most, width: width, label: 15, hasNames: true).need
                let plan = BoldPulse.heights(page, share: share, need: need, hasExcess: false)
                XCTAssertGreaterThanOrEqual(plan.hero * share, BoldPulse.leastBody - 0.01)
                XCTAssertGreaterThanOrEqual(plan.week, BoldPulse.leastWeek)
                let body = plan.hero * share
                let found = BoldPulse.fitting(mean, body: body, width: min(width, body * 0.9), label: 15, most: most)
                XCTAssertLessThanOrEqual(found.need, body + 0.01, "\(page), \(share)")
                XCTAssertGreaterThanOrEqual(found.size, 24)
                if share > 0.9 {
                    XCTAssertTrue(found.hasNames)
                    // Mit der echten Schrift gemessen: am engsten ist Seitenhöhe 540 mit 51,2 von 74,2 Punkt (69 %).
                    XCTAssertGreaterThanOrEqual(found.size, most * 0.68, "\(page)")
                }
            }
        }
        XCTAssertFalse(BoldPulse.heights(580, share: 0.96, need: 215, hasExcess: false).isScrolling)
        XCTAssertTrue(BoldPulse.heights(464, share: 0.96, need: 195, hasExcess: false).isScrolling)
    }

    func testRoundEnds() {
        XCTAssertEqual(BoldPulse.depth(0, in: 180), 0, accuracy: 0.01)
        XCTAssertEqual(BoldPulse.depth(180, in: 180), 90, accuracy: 0.01)
        XCTAssertEqual(BoldPulse.depth(400, in: 180), 90, accuracy: 0.01)
    }

    /// In der neuen Messwoche bleibt zwischen Punkt und Ziellinie immer Luft, auf der richtigen Seite.
    func testDotsStayClearOfTheLine() {
        let near = [Average(systolic: 134, diastolic: 84), Average(systolic: 136, diastolic: 86)]
        let layout = TrackLayout(near, target: target, height: 30)
        for track in Track.allCases {
            let inside = layout.dot(near[0], track, target: target, radius: 6.5, clear: 2.5)
            let over = layout.dot(near[1], track, target: target, radius: 6.5, clear: 2.5)
            XCTAssertGreaterThanOrEqual(inside.y - 6.5 - layout.line, 2.5)
            XCTAssertGreaterThanOrEqual(layout.line - over.y - 6.5, 2.5 - 0.01)
            XCTAssertFalse(inside.isOver)
            XCTAssertTrue(over.isOver)
        }
    }

    /// Je höher die Spur, desto mehr Luft zur Ziellinie: Kein Punkt klebt an ihr, auch keiner knapp daneben.
    func testWeekDotsDoNotStickToTheLine() {
        let near = [Average(systolic: 134, diastolic: 84), Average(systolic: 135, diastolic: 85)]
        let track = (BoldPulse.mostWeek - 30) / 2
        let clear = WeekTracks.airyClear(track)
        XCTAssertEqual(clear, 4)
        XCTAssertGreaterThanOrEqual(WeekTracks.airyClear((BoldPulse.leastWeek - 30) / 2), 1)
        let layout = TrackLayout(near, target: target, height: track, leastBelow: WeekTracks.airyBelow)
        for side in Track.allCases {
            let inside = layout.dot(near[0], side, target: target, radius: WeekTracks.airyRadius, clear: clear)
            let over = layout.dot(near[1], side, target: target, radius: WeekTracks.airyRadius, clear: clear)
            XCTAssertGreaterThanOrEqual(inside.y - WeekTracks.airyRadius - layout.line, 4 - 0.01)
            XCTAssertGreaterThanOrEqual(layout.line - over.y - WeekTracks.airyRadius, 4 - 0.01)
        }
    }

    /// 137, 138 und 140 liegen auch bei der kleinsten Höhe der Woche sichtbar verschieden hoch.
    func testWeekShowsSmallDifferences() {
        let means = [Average(systolic: 137, diastolic: 82), Average(systolic: 138, diastolic: 82), Average(systolic: 140, diastolic: 82)]
        let track = (BoldPulse.leastWeek - 30) / 2
        let layout = TrackLayout(means, target: target, height: track, leastBelow: WeekTracks.airyBelow)
        let places = means.map { layout.dot($0, .upper, target: target, radius: WeekTracks.airyRadius, clear: WeekTracks.airyClear(track)).y }
        XCTAssertGreaterThan(places[0] - places[1], 1)
        XCTAssertGreaterThan(places[1] - places[2], 3)
        XCTAssertGreaterThan(layout.line, places[0])
    }

    /// Himbeere ist genau das Stück zwischen Wert und Linie, oben und unten. Genau auf der Grenze bleibt ein kleines Stück.
    func testRedIsOnlyThePartOffTheGoal() {
        func over(_ systolic: Int, _ diastolic: Int) -> BoldPulse.Over {
            let mean = Average(systolic: systolic, diastolic: diastolic)
            return BoldPulse.Over(mean, target: target, scale: BoldPulse.Scale([mean], target: target, height: 275))
        }
        XCTAssertEqual(over(140, 88).upper, 25, accuracy: 0.01)
        XCTAssertEqual(over(140, 88).lower, 15, accuracy: 0.01)
        XCTAssertEqual(over(133, 82), BoldPulse.Over())
        XCTAssertEqual(over(140, 82).lower, 0)
        XCTAssertEqual(over(135, 85).upper, BarSpan.least)
        XCTAssertEqual(over(135, 85).lower, BarSpan.least)
        XCTAssertEqual(over(135, 85).gap, 0, accuracy: 0.01)
    }

    /// Die Zeile zur nächsten Messung passt auf einem üblichen iPhone mit auf die Seite.
    func testNextLineFitsWithoutScrolling() {
        // 20 Punkt Schrift: 24 hoch, dazu 16 Abstand.
        XCTAssertFalse(BoldPulse.heights(600, share: 0.9, need: 215, hasExcess: true, next: 40).isScrolling)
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

    /// Die Striche stehen in gleichen Abständen vom linken bis zum rechten Rand ihrer Reihe.
    func testBarsFillTheRow() {
        for count in [2, 7, 14] {
            let row = BoldBars.row(width: 140, count: count)
            XCTAssertEqual(CGFloat(count - 1) * row.pitch + row.bar, 140, accuracy: 0.01)
            XCTAssertLessThanOrEqual(row.bar, 12)
            XCTAssertGreaterThan(row.pitch, row.bar)
        }
        XCTAssertEqual(BoldBars.row(width: 140, count: 0).pitch, 0)
    }

    func testWordsAtTheLinesHaveRoom() {
        for height in [CGFloat(84), 100, 124, 150, 180] {
            let scale = BoldBars.Scale(BoldBars.example.all, target: target, height: height, label: 20)
            XCTAssertGreaterThanOrEqual(scale.y(135), 19.5)
            XCTAssertLessThanOrEqual(scale.y(85), height - 19.5)
            // Mit der rechten Reihe daneben: Die Worte stehen frei über und unter ihren Strichen.
            let now = BoldBars.example.now.compactMap { $0 }
            let free = BoldBars.Scale(BoldBars.example.all, beside: now, target: target, height: height, label: 20)
            XCTAssertGreaterThanOrEqual(free.y(now.map(\.exactSystolic).max() ?? 0), 19)
            XCTAssertLessThanOrEqual(free.y(now.map(\.exactDiastolic).min() ?? 0), height - 19)
        }
    }

    // MARK: Bericht

    /// Das Diagramm der neuen Gestaltung ist auf jeder Stufe höher als bisher, und die Seite nimmt die größte, die passt.
    func testReportChartIsTaller() {
        XCTAssertEqual(ReportView.boldHeights, ReportView.boldHeights.sorted(by: >))
        XCTAssertLessThanOrEqual(ReportView.boldHeights.count, 6, "Mehr Stufen prüft `FittingPage` nicht")
        XCTAssertGreaterThan(ReportView.boldHeights.first ?? 0, ReportView.heights.first ?? 0)
        XCTAssertGreaterThan(ReportView.boldHeights.last ?? 0, ReportView.heights.last ?? 0)
    }

    func testRedIsExplainedOnlyWhenItIsThere() {
        let calm = [value(10, 7, 130, 80)]
        XCTAssertFalse(ReportView.hasOver(calm, .morning, target: target, calendar: calendar))
        XCTAssertTrue(ReportView.hasOver(calm + [value(11, 7, 136, 80)], .morning, target: target, calendar: calendar))
        XCTAssertFalse(ReportView.hasOver(calm + [value(11, 20, 136, 80)], .morning, target: target, calendar: calendar))
    }
}

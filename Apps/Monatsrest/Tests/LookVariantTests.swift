import CoreGraphics
import Foundation
import XCTest
@testable import Monatsrest

/// Neue Gestaltung (`LookVariant.bold`): der Schalter, die Treppe und ihre Beschriftung.
@MainActor
final class LookVariantTests: XCTestCase {
    private let sizes = [CGSize(width: 420, height: 152), CGSize(width: 375, height: 84)]

    /// Dezember mit 31 Tagen, `rest` für jeden Tag bis heute.
    private func ramp(_ rest: [Decimal], start: Decimal = 1400) -> MonthRamp {
        let first: Date = Calendar.app.date(from: DateComponents(year: 2026, month: 12, day: 1))!
        let days: [Date] = (0..<31).map { Calendar.app.date(byAdding: .day, value: $0, to: first)! }
        return MonthRamp(days: days, start: start, rest: rest)
    }

    /// Gleichmäßig von `start` auf `end`, `day` Tage lang.
    private func ramp(day: Int, end: Decimal) -> MonthRamp {
        let rest: [Decimal] = (1...day).map { step in
            let share: Decimal = Decimal(step) / Decimal(day)
            return 1400 - (1400 - end) * share
        }
        return ramp(rest)
    }

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
        XCTAssertTrue(DataEraser.keys.contains(LookVariant.storageKey), "„Alles löschen“ stellt zurück")
    }

    func testStairsOnlyWhereTheyHelp() {
        XCTAssertTrue(StairGeometry.fits(ramp(day: 24, end: 874)))
        XCTAssertTrue(StairGeometry.fits(ramp(day: 1, end: 1390)), "Monatserster")
        XCTAssertFalse(StairGeometry.fits(ramp(day: 24, end: -285)), "im Minus: die Linie des ganzen Monats")
        XCTAssertFalse(StairGeometry.fits(ramp(day: 31, end: 300)), "letzter Tag")
        XCTAssertFalse(StairGeometry.fits(ramp(day: 31, end: -300)))
        XCTAssertFalse(StairGeometry.fits(ramp(day: 24, end: 0)), "genau null: keine Stufen")
    }

    /// Jeden Tag des Monats: eine Stufe je Tag, alle gleich breit, gleichmäßig hinab auf null, alles im Bild.
    func testOneStairPerDayInsideThePicture() {
        for size in sizes {
            for day in 1...30 {
                let g = StairGeometry(ramp: ramp(day: day, end: 874), size: size, endWidth: 42)
                let stairs: [CGRect] = g.stairs
                XCTAssertEqual(stairs.count, 32 - day, "Tag \(day)")
                XCTAssertEqual(stairs[0].minX, StairGeometry.margin, accuracy: 0.01)
                XCTAssertEqual(stairs[stairs.count - 1].maxX, g.right, accuracy: 0.01)
                XCTAssertLessThanOrEqual(g.endFrame.maxX, size.width - StairGeometry.margin + 0.01)
                for (a, b) in zip(stairs, stairs.dropFirst()) {
                    XCTAssertEqual(b.minX, a.maxX, accuracy: 0.01)
                    XCTAssertEqual(b.width, a.width, accuracy: 0.01)
                    XCTAssertEqual(b.minY - a.minY, stairs[stairs.count - 1].height, accuracy: 0.01, "jede Stufe ist genau ein Tag „pro Tag“")
                }
                XCTAssertGreaterThanOrEqual(g.ballCenter(0).y - StairGeometry.ball / 2, 0)
                XCTAssertGreaterThanOrEqual(g.startFrame(120).minY, 0)
                XCTAssertGreaterThan(g.slot, 7)
            }
        }
    }

    /// Unter dem Finger liegt die Stufe, auf der danach die Kugel steht, und die Zahl ist ihre Höhe.
    func testPickedStairMatchesTheAmount() throws {
        let r: MonthRamp = ramp(day: 24, end: 800)
        let g = StairGeometry(ramp: r, size: sizes[0], endWidth: 42)
        for step in 0..<g.left {
            let pick: Int = g.pick(at: g.dayX(step))
            XCTAssertEqual(pick, step == 0 ? r.todayIndex : r.todayIndex + step + 1)
            XCTAssertEqual(StairGeometry.step(pick, r), step)
            XCTAssertEqual(g.ballCenter(step).x, g.dayX(step), accuracy: 0.01)
            let value: Decimal = try XCTUnwrap(StairGeometry.value(pick, r))
            XCTAssertEqual(value.double, 800 - 100 * Double(step), accuracy: 0.001)
            XCTAssertEqual(Double(g.stairs[step].height / g.stairs[0].height), value.double / 800, accuracy: 0.001)
            if step > 0 { XCTAssertEqual(r.day(pick), r.days[r.todayIndex + step]) }
        }
        XCTAssertEqual(g.pick(at: -50), r.todayIndex)
        XCTAssertEqual(g.pick(at: 5000), r.todayIndex + g.left, "letzte Stufe")
        XCTAssertNil(StairGeometry.shown(r.todayIndex + 1, r), "das Ende von heute hat keine eigene Stufe")
        XCTAssertNil(StairGeometry.shown(3, r), "vergangene Tage haben keine Stufe, sie stehen in „Buchungen“")
        XCTAssertNil(StairGeometry.shown(99, r))
        XCTAssertEqual(StairGeometry.next(r.todayIndex, by: 1, r), r.todayIndex + 2)
        XCTAssertEqual(StairGeometry.next(r.todayIndex + 2, by: -1, r), r.todayIndex)
        XCTAssertEqual(StairGeometry.next(r.todayIndex + 8, by: 1, r), r.todayIndex + 8)
        XCTAssertEqual(StairGeometry.next(r.todayIndex, by: -1, r), r.todayIndex)
    }

    /// An jedem Tag: je Abbuchung ein Punkt auf der Kante seiner Stufe, im Bild, nie auf heute und neben der Kugel noch zu sehen.
    func testMarksSitOnTheirStairs() {
        for size in sizes {
            for day in 1...30 {
                let g = StairGeometry(ramp: ramp(day: day, end: 874), size: size, endWidth: 42)
                XCTAssertTrue(g.marks([0, -1, g.left]).isEmpty, "heute liegt dort die Kugel")
                let all: [CGPoint] = g.marks(Set(0..<g.left))
                XCTAssertEqual(all.count, g.left - 1)
                for (i, place) in all.enumerated() {
                    XCTAssertEqual(place.x, g.dayX(i + 1), accuracy: 0.01)
                    XCTAssertEqual(place.y, g.stairs[i + 1].minY, accuracy: 0.01)
                    XCTAssertLessThan(place.y, g.zero)
                }
                if let next = all.first {
                    let ball: CGPoint = g.ballCenter(0)
                    XCTAssertGreaterThan(hypot(next.x - ball.x, next.y - ball.y), StairGeometry.ball / 2 + 3, "Tag \(day)")
                }
            }
        }
    }

    /// „Fixkosten“ steht rechts über einem Punkt, ganz im Bild und frei von den anderen Beschriftungen.
    func testFixedCostsAreNamedAtADot() throws {
        for size in sizes {
            let late = StairGeometry(ramp: ramp(day: 24, end: 874), size: size, endWidth: 42)
            let start: CGRect = late.startFrame(110)
            let frame: CGRect = try XCTUnwrap(late.markLabel([3, 4], width: 62, start: start))
            XCTAssertEqual(frame.minX, late.dayX(3) + 7, accuracy: 0.01, "am ersten Punkt")
            XCTAssertFalse(frame.intersects(start))
            XCTAssertFalse(frame.intersects(late.endFrame))
            // Anfang des Monats: Der Punkt von morgen liegt unter „Heute …“, dann trägt der nächste das Wort.
            let early = StairGeometry(ramp: ramp(day: 2, end: 1314), size: size, endWidth: 42)
            let second: CGRect = try XCTUnwrap(early.markLabel([1, 13, 25], width: 62, start: early.startFrame(120)))
            XCTAssertEqual(second.minX, early.dayX(13) + 7, accuracy: 0.01)
            XCTAssertNil(early.markLabel([], width: 62, start: start))
        }
    }

    /// Der erste Ausschnitt endet unter einer ganzen Zeile; das Bild wird dafür nur höher, und es schaukelt nicht.
    func testFirstScreenEndsAtAWholeRow() {
        var page = WholeRows(top: 200, bottom: 284, base: 84, rows: [420, 480, 560])
        XCTAssertEqual(page.extra(visible: 540), 60)
        page.bottom += 60
        page.rows = page.rows.map { $0 + 60 }
        XCTAssertEqual(page.extra(visible: 540), 60, "schon höher gezeichnet: dasselbe Ergebnis")
        XCTAssertEqual(page.extra(visible: 600), 0, "alles passt")
        XCTAssertEqual(WholeRows(rows: [420, 900]).extra(visible: 540), 0, "ohne Treppe bleibt die Seite, wie sie ist")
    }

    /// Abbuchungen machen die Achse nicht ungleichmäßig: Sie haben ihren Punkt, in der Achse stehen dieselben Tage wie ohne sie.
    func testDuesDoNotDisturbTheAxis() {
        let width: (String) -> CGFloat = { CGFloat($0.count) * 7.5 }
        let r: MonthRamp = ramp(day: 2, end: 874)
        for size in sizes {
            let g = StairGeometry(ramp: r, size: size, endWidth: 42)
            let labels: [StairAxis.Label] = StairAxis.labels(g, picked: nil, marks: [0, 13, 25], width: width).sorted { $0.x < $1.x }
            let plain: [StairAxis.Label] = StairAxis.labels(g, picked: nil, width: width).sorted { $0.x < $1.x }
            XCTAssertEqual(labels.map(\.id), plain.map(\.id))
            XCTAssertEqual(labels.filter(\.isMarked).map(\.id), plain.map(\.id).filter { [13, 25].contains($0) })
            XCTAssertEqual(g.marks([0, 13, 25]).count, 2, "beide Tage tragen ihren Punkt")
            XCTAssertEqual(labels.filter(\.isStrong).map(\.id), [0])
            XCTAssertEqual(labels.last?.id, g.left - 1)
            for (a, b) in zip(labels, labels.dropFirst()) {
                XCTAssertGreaterThanOrEqual(b.x - a.x, (width(a.text) + width(b.text)) / 2, "\(a.text), \(b.text)")
            }
        }
    }

    /// An jedem Tag des Monats: Die Abstände in der Achse unterscheiden sich um höchstens einen Tag, und heute und der letzte stehen da.
    func testAxisIsEven() {
        let width: (String) -> CGFloat = { CGFloat($0.count) * 7.5 }
        for size in sizes {
            for day in 1...29 {
                let g = StairGeometry(ramp: ramp(day: day, end: 874), size: size, endWidth: 42)
                let ids: [Int] = StairAxis.labels(g, picked: nil, width: width).map(\.id).sorted()
                let gaps: [Int] = zip(ids, ids.dropFirst()).map { $1 - $0 }
                XCTAssertEqual(ids.first, 0, "Tag \(day)")
                XCTAssertEqual(ids.last, g.left - 1, "Tag \(day)")
                XCTAssertLessThanOrEqual((gaps.max() ?? 0) - (gaps.min() ?? 0), 1, "Tag \(day): \(ids)")
            }
        }
        XCTAssertEqual(StairAxis.evenSteps(last: 7, every: 1), Array(0...7))
        XCTAssertEqual(StairAxis.evenSteps(last: 28, every: 3), [0, 4, 8, 12, 16, 20, 24, 28])
        XCTAssertEqual(StairAxis.evenSteps(last: 1, every: 3), [0, 1])
    }

    /// Achse: genau ein Tag ist stark, heute und der letzte sind da, nichts überlappt.
    func testAxisLabelsNeverOverlap() {
        let width: (String) -> CGFloat = { CGFloat($0.count) * 7.5 }
        for size in sizes {
            for day in 1...29 {
                let r: MonthRamp = ramp(day: day, end: 874)
                let g = StairGeometry(ramp: r, size: size, endWidth: 42)
                let picks: [Int?] = day < 28 ? [nil, r.todayIndex + 4] : [nil]
                for pick in picks {
                    let labels: [StairAxis.Label] = StairAxis.labels(g, picked: pick, width: width).sorted { $0.x < $1.x }
                    for (a, b) in zip(labels, labels.dropFirst()) {
                        XCTAssertGreaterThanOrEqual(b.x - a.x, (width(a.text) + width(b.text)) / 2, "Tag \(day): \(a.text), \(b.text)")
                    }
                    XCTAssertEqual(labels.filter(\.isStrong).map(\.id), [pick == nil ? 0 : 3])
                    XCTAssertEqual(labels.last?.id, g.left - 1, "letzter Tag, Tag \(day)")
                    if pick == nil { XCTAssertEqual(labels.first?.id, 0) }
                }
            }
        }
    }

    /// Kurz vor Monatsende ist jede Stufe beschriftet.
    func testEveryStairIsNamedWhenDaysAreFew() {
        let r: MonthRamp = ramp(day: 24, end: 874)
        for size in sizes {
            let g = StairGeometry(ramp: r, size: size, endWidth: 42)
            let labels: [StairAxis.Label] = StairAxis.labels(g, picked: nil) { CGFloat($0.count) * 7.5 }
            XCTAssertEqual(labels.sorted { $0.x < $1.x }.map(\.text), r.days[23...].map(\.dayOnly))
        }
    }

    /// Die Kugel liegt auf ihrer Stufe auf.
    func testBallSitsOnItsStair() {
        let r: MonthRamp = ramp(day: 24, end: 874)
        let g = StairGeometry(ramp: r, size: sizes[0])
        let bottom: CGFloat = g.ballCenter(0).y + StairGeometry.ball / 2
        XCTAssertGreaterThan(bottom, g.stairs[0].minY)
        XCTAssertLessThan(bottom - g.stairs[0].minY, 3)
    }

    /// Letzter Tag im Minus: „Heute“ ist rot wie der Punkt.
    func testTodayIsRedOnTheLastDayInMinus() {
        XCTAssertTrue(RampAxis(ramp: ramp(day: 31, end: -300), picked: nil).isOver)
        XCTAssertFalse(RampAxis(ramp: ramp(day: 31, end: 300), picked: nil).isOver)
        XCTAssertFalse(RampAxis(ramp: ramp(day: 31, end: -300), picked: 2).isOver, "gewählter Tag noch im Plus")
    }

    /// Ohne das Datum der Bildschirmfotos rechnet die Bezahlseite mit dem echten Tag: erste Abbuchung in 7 Tagen.
    func testFirstChargeUsesTheRealDate() throws {
        let kept: Any? = UserDefaults.standard.object(forKey: "shotDate")
        UserDefaults.standard.removeObject(forKey: "shotDate")
        defer { if let kept { UserDefaults.standard.set(kept, forKey: "shotDate") } }
        let tarif = Tarif(id: "jahr", title: "", price: "29,99 €", period: T("pay.period.year"), trialDays: 7, product: nil)
        let before: Date = .now
        let charge: Date = tarif.firstCharge()
        let after: Date = .now
        let from: Date = try XCTUnwrap(Calendar.app.date(byAdding: .day, value: 7, to: before))
        let to: Date = try XCTUnwrap(Calendar.app.date(byAdding: .day, value: 7, to: after))
        XCTAssertTrue(charge >= from && charge <= to, "\(charge)")
        XCTAssertTrue(tarif.charge().contains(from.dayShortYear) || tarif.charge().contains(to.dayShortYear))
    }
}

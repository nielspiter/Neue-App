import CoreGraphics
import Foundation
import XCTest
@testable import Monatsrest

/// Neue Gestaltung (`LookVariant.bold`): der Schalter, die Treppe und ihre Beschriftung.
@MainActor
final class LookVariantTests: XCTestCase {
    private let sizes = [CGSize(width: 420, height: 176), CGSize(width: 375, height: 176)]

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
        XCTAssertTrue(StairGeometry.fits(ramp(day: 24, end: -285)), "im Minus: Tage an der Nulllinie")
        XCTAssertFalse(StairGeometry.fits(ramp(day: 31, end: 300)), "letzter Tag")
        XCTAssertFalse(StairGeometry.fits(ramp(day: 31, end: -300)))
        XCTAssertFalse(StairGeometry.fits(ramp(day: 24, end: 0)), "genau null: keine Stufen")
    }

    /// Jeden Tag des Monats: eine Stufe je Tag, gleichmäßig hinab auf null, alles im Bild, vergangene Tage nie gestaucht.
    func testOneStairPerDayInsideThePicture() {
        for size in sizes {
            for day in 1...30 {
                let r: MonthRamp = ramp(day: day, end: 874)
                let g = StairGeometry(ramp: r, size: size)
                let stairs: [CGRect] = g.stairs
                XCTAssertEqual(stairs.count, 32 - day, "Tag \(day)")
                XCTAssertEqual(stairs[0].minX, g.todayX, accuracy: 0.01)
                XCTAssertEqual(stairs[0].minY, g.line.last!.y, accuracy: 0.01, "die Linie trifft die erste Stufe")
                XCTAssertLessThanOrEqual(stairs.last!.maxX, size.width - StairGeometry.margin + 0.01)
                for (a, b) in zip(stairs, stairs.dropFirst()) {
                    XCTAssertEqual(b.minX, a.maxX, accuracy: 0.01)
                    XCTAssertEqual(b.minY - a.minY, stairs.last!.height, accuracy: 0.01, "jede Stufe ist genau ein Tag „pro Tag“")
                }
                if day > 1 {
                    XCTAssertGreaterThanOrEqual(g.todayX, size.width / 3 - 0.01, "Tag \(day)")
                } else {
                    XCTAssertEqual(g.todayX, StairGeometry.margin)
                }
                XCTAssertTrue(g.line.allSatisfy { $0.y >= 0 && $0.y <= size.height })
                let ball: CGPoint = g.ballCenter(r.todayIndex)
                XCTAssertGreaterThanOrEqual(ball.y - StairGeometry.ball / 2, 0)
                XCTAssertGreaterThan(g.slot, 7)
            }
        }
    }

    /// Unter dem Finger liegt die Stufe, auf der danach die Kugel steht, und die Zahl ist ihre Höhe.
    func testPickedStairMatchesTheAmount() throws {
        let r: MonthRamp = ramp(day: 24, end: 800)
        let g = StairGeometry(ramp: r, size: sizes[0])
        for step in 0..<g.left {
            let pick: Int = g.pick(at: g.dayX(step))
            XCTAssertEqual(pick, step == 0 ? r.todayIndex : r.todayIndex + step + 1)
            XCTAssertEqual(StairGeometry.step(pick, r), step)
            XCTAssertEqual(g.ballCenter(pick).x, g.dayX(step), accuracy: 0.01)
            let value: Decimal = try XCTUnwrap(StairGeometry.value(pick, r))
            XCTAssertEqual(value.double, 800 - 100 * Double(step), accuracy: 0.001)
            XCTAssertEqual(g.stairs[step].minY, g.y(value.double), accuracy: 0.01)
            if step > 0 { XCTAssertEqual(r.day(pick), r.days[r.todayIndex + step]) }
        }
        for index in 0..<r.todayIndex {
            XCTAssertEqual(g.pick(at: g.pastX(index)), index)
            XCTAssertEqual(StairGeometry.value(index, r), r.rest[index])
        }
        XCTAssertEqual(g.pick(at: -50), 0)
        XCTAssertEqual(g.pick(at: 5000), r.todayIndex + g.left, "letzte Stufe")
        XCTAssertNil(StairGeometry.shown(r.todayIndex + 1, r), "das Ende von heute hat keine eigene Stufe")
        XCTAssertNil(StairGeometry.shown(99, r))
        XCTAssertEqual(StairGeometry.next(r.todayIndex, by: 1, r), r.todayIndex + 2)
        XCTAssertEqual(StairGeometry.next(r.todayIndex + 2, by: -1, r), r.todayIndex)
        XCTAssertEqual(StairGeometry.next(r.todayIndex + 8, by: 1, r), r.todayIndex + 8)
        XCTAssertEqual(StairGeometry.next(0, by: -1, r), 0)
    }

    /// Im Minus: keine Stufen, die Kugel am Ende der Linie in der Mitte von heute, und Platz für beide Beschriftungen.
    func testMinusKeepsRoomForItsLabels() {
        let lists: [MonthRamp] = [ramp(day: 24, end: -285), ramp(day: 24, end: -4), ramp([-300, -320, -900], start: -100), ramp([-5], start: 0)]
        for size in sizes {
            for r in lists {
                let g = StairGeometry(ramp: r, size: size)
                XCTAssertTrue(g.isMinus)
                XCTAssertTrue(g.stairs.isEmpty)
                XCTAssertGreaterThanOrEqual(g.zero, StairGeometry.roomForZero - 0.01)
                XCTAssertGreaterThanOrEqual(size.height - g.zero, StairGeometry.roomForMissing - 0.01)
                XCTAssertEqual(g.ballCenter(r.todayIndex).x, g.dayX(0), accuracy: 0.01)
                XCTAssertGreaterThan(g.ballCenter(r.todayIndex).y, g.zero)
                XCTAssertTrue(g.line.allSatisfy { $0.y >= 0 && $0.y <= size.height })
                XCTAssertEqual(g.pick(at: size.width - 30), r.todayIndex, "nach heute gibt es nichts zu wählen")
            }
        }
    }

    /// Auch kurz vor Monatsende passt der Satz neben den Pfeil.
    func testMinusSentenceFitsLateInTheMonth() {
        for size in sizes {
            for day in 2...30 {
                let g = StairGeometry(ramp: ramp(day: day, end: -285), size: size)
                let room: CGFloat = size.width - StairGeometry.margin - g.dayX(0)
                XCTAssertGreaterThanOrEqual(room, 165, "Tag \(day)")
                XCTAssertGreaterThanOrEqual(g.todayX, size.width / 3 - 0.01)
            }
        }
    }

    /// Zwischendurch im Minus: „0,00 €“ hat unter der Treppe Platz.
    func testRecoveredMonthKeepsRoomBelow() {
        let g = StairGeometry(ramp: ramp([900, 400, -60, 700]), size: sizes[0])
        XCTAssertTrue(g.isNegative)
        XCTAssertFalse(g.isMinus)
        XCTAssertGreaterThanOrEqual(g.size.height - g.zero, StairGeometry.roomBelowStairs - 0.01)
        XCTAssertFalse(g.stairs.isEmpty)
    }

    /// Achse: „Heute“ steht unter der Kugel, Monatsanfang und letzter Tag sind da, nichts überlappt.
    func testAxisLabelsNeverOverlap() throws {
        let width: (String) -> CGFloat = { CGFloat($0.count) * 7.5 }
        for size in sizes {
            for day in 1...30 {
                for end in [Decimal(874), Decimal(-285)] {
                    let r: MonthRamp = ramp(day: day, end: end)
                    let g = StairGeometry(ramp: r, size: size)
                    var picks: [Int?] = [nil]
                    if day > 3 { picks.append(1) }
                    if end > 0 && day < 28 { picks.append(r.todayIndex + 4) }
                    for pick in picks {
                        let labels: [StairAxis.Label] = StairAxis.labels(g, picked: pick, width: width)
                        let sorted: [StairAxis.Label] = labels.sorted { $0.x < $1.x }
                        for (a, b) in zip(sorted, sorted.dropFirst()) {
                            XCTAssertGreaterThanOrEqual(b.x - a.x, (width(a.text) + width(b.text)) / 2, "Tag \(day): \(a.text), \(b.text)")
                        }
                        XCTAssertEqual(labels.filter { $0.role == .main }.count, 1)
                    }
                    let plain: [StairAxis.Label] = StairAxis.labels(g, picked: nil, width: width)
                    let main: StairAxis.Label = try XCTUnwrap(plain.first { $0.role == .main })
                    if day > 1 {
                        XCTAssertEqual(main.x, g.ballCenter(r.todayIndex).x, accuracy: 0.01, "genau unter der Kugel, Tag \(day)")
                        XCTAssertTrue(plain.contains { $0.role == .first }, "Monatsanfang, Tag \(day)")
                    }
                    if day < 30 { XCTAssertTrue(plain.contains { $0.role == .day && $0.x == g.dayX(g.left - 1) }, "letzter Tag, Tag \(day)") }
                }
            }
        }
    }

    /// Kurz vor Monatsende: jede Stufe ist beschriftet, auch heute und morgen; „Heute“ steht links davor, davor „1.–23. Dez.“.
    func testEveryStairIsNamedWhenDaysAreFew() throws {
        let width: (String) -> CGFloat = { CGFloat($0.count) * 6.3 }
        for end in [Decimal(874), Decimal(-285)] {
            let r: MonthRamp = ramp(day: 24, end: end)
            let g = StairGeometry(ramp: r, size: sizes[0])
            XCTAssertTrue(g.hasBreak, "Der Maßstab wechselt bei heute")
            let labels: [StairAxis.Label] = StairAxis.labels(g, picked: nil, width: width)
            let days: [String] = labels.filter { $0.role == .main || $0.role == .day }.sorted { $0.x < $1.x }.map(\.text)
            if labels.contains(where: { $0.role == .now }) {
                XCTAssertEqual(days, r.days[23...].map(\.dayOnly))
            } else {
                XCTAssertEqual(Array(days.dropFirst()), r.days[24...].map(\.dayOnly), "„Heute“ hat unter seinem Tag Platz")
            }
            let past: StairAxis.Label = try XCTUnwrap(labels.first { $0.role == .first })
            XCTAssertEqual(past.text, MRDay.range(r.days[0], r.days[22]))
        }
        XCTAssertTrue(MRDay.range(ramp(day: 24, end: 1).days[0], ramp(day: 24, end: 1).days[22]).contains("23"))
        XCTAssertFalse(StairGeometry(ramp: ramp(day: 1, end: 1390), size: sizes[0]).hasBreak, "am Ersten liegt nichts davor")
        XCTAssertFalse(StairGeometry(ramp: ramp(day: 12, end: 874), size: sizes[0]).hasBreak, "gleich breite Tage")
    }

    /// Die Kugel liegt auf ihrer Stufe auf.
    func testBallSitsOnItsStair() {
        let r: MonthRamp = ramp(day: 24, end: 874)
        let g = StairGeometry(ramp: r, size: sizes[0])
        let bottom: CGFloat = g.ballCenter(r.todayIndex).y + StairGeometry.ball / 2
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

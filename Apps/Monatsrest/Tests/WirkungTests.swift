import Observation
import PhotoCore
import SwiftUI
import UIKit
import XCTest
@testable import Monatsrest

/// Prüft die Wirkung: vom Antippen über das Rechnen bis zum Speichern.
@MainActor
final class WirkungTests: XCTestCase {
    private let cal = Calendar.current
    private var files: [String] = []

    override func tearDown() async throws {
        for key in [MRPrivacy.lockKey, NoticeReminders.onKey, MRLanguage.key] { UserDefaults.standard.removeObject(forKey: key) }
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        for name in files {
            try? FileManager.default.removeItem(at: dir.appendingPathComponent(name))
            try? FileManager.default.removeItem(at: dir.appendingPathComponent(name + ".defekt"))
            try? FileManager.default.removeItem(at: dir.appendingPathComponent("bons-" + (name as NSString).deletingPathExtension))
        }
        files = []
    }

    private func d(_ y: Int, _ m: Int, _ day: Int, _ hour: Int = 12) -> Date {
        cal.date(from: DateComponents(year: y, month: m, day: day, hour: hour))!
    }

    private func store(_ now: Date, file: String? = nil) -> BudgetStore {
        let name = file ?? "wirkung-\(UUID().uuidString).json"
        if !files.contains(name) { files.append(name) }
        let s = BudgetStore(fileName: name)
        s.now = { now }
        return s
    }

    private func dec(_ text: String) -> Decimal { Decimal(string: text)! }

    // MARK: Ältere Daten

    /// Eine Datei der ersten Fassung (ohne die neuen Felder) bleibt lesbar, mit allen Beträgen.
    func testFileOfTheFirstVersionStaysReadable() throws {
        let name = "alt-\(UUID().uuidString).json"
        files.append(name)
        let id = UUID().uuidString
        let old = """
        {"entries":[{"id":"\(UUID().uuidString)","amount":4.6,"isIncome":false,"category":"groceries","date":787000000,"note":"","merchant":"Bäckerei","source":"hand","items":[]},
        {"id":"\(UUID().uuidString)","amount":780,"isIncome":false,"category":"housing","date":787000000,"note":"Miete","merchant":"Miete","source":"fixed","items":[],"fixedID":"\(id)"}],
        "pots":[{"id":"\(UUID().uuidString)","category":"groceries","limit":420}],
        "fixed":[{"id":"\(id)","name":"Miete","amount":780,"category":"housing","rhythm":"monthly","firstDue":787000000,"isIncome":false,"noticeMonths":3,"contractEnd":800000000}],
        "monthStartDay":25,"currency":"CHF","receiptCount":4,"receiptMonth":"2025-12"}
        """
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try Data(old.utf8).write(to: dir.appendingPathComponent(name))
        let s = store(Date(timeIntervalSinceReferenceDate: 787_000_000), file: name)
        XCTAssertEqual(s.entries.count, 2)
        XCTAssertEqual(s.pots.first?.limit, 420)
        XCTAssertEqual(s.monthStartDay, 25)
        XCTAssertEqual(s.currency, "CHF")
        // Mit Kündigungsfrist lief ein Vertrag auch früher nach dem Ende weiter.
        XCTAssertTrue(try XCTUnwrap(s.fixed.first).renewsItself)
        XCTAssertTrue(s.fixedDues()[0].booked)
    }

    func testDamagedFileIsKeptAndReported() throws {
        let name = "kaputt-\(UUID().uuidString).json"
        files.append(name)
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try Data("kein JSON".utf8).write(to: dir.appendingPathComponent(name))
        let s = store(d(2026, 12, 14), file: name)
        XCTAssertEqual(s.loaded, .damaged)
        s.add(Entry(amount: 1, category: .other, date: d(2026, 12, 14)))
        XCTAssertEqual(try String(contentsOf: dir.appendingPathComponent(name + ".defekt"), encoding: .utf8), "kein JSON")
    }

    // MARK: Fixkosten und Verträge

    /// Vertrag bis 31.3.: im April wird nichts mehr abgezogen (P3).
    func testContractWithoutRenewalStopsAfterItsEnd() {
        var c = FixedCost(name: "Fitness", amount: 30, category: .other, firstDue: d(2026, 1, 15), contractEnd: d(2026, 3, 31))
        XCTAssertEqual(c.dues(from: d(2026, 3, 1), to: d(2026, 4, 1)).count, 1)
        XCTAssertTrue(c.dues(from: d(2026, 4, 1), to: d(2026, 5, 1)).isEmpty)
        XCTAssertNil(c.nextDue(from: d(2026, 4, 1)))
        c.renews = true
        XCTAssertEqual(c.dues(from: d(2026, 4, 1), to: d(2026, 5, 1)).count, 1)
    }

    func testMarkingAsCancelledEndsDeductionAndReminder() {
        let s = store(d(2026, 12, 14))
        s.upsertFixed(FixedCost(name: "Handy", amount: 15, category: .phone, firstDue: d(2026, 1, 20), noticeMonths: 1, contractEnd: d(2027, 2, 1)))
        XCTAssertEqual(s.nextNotice?.cost.name, "Handy")
        s.markCancelled(s.fixed[0])
        XCTAssertNil(s.nextNotice)
        XCTAssertTrue(s.fixed[0].dues(from: d(2027, 3, 1), to: d(2027, 4, 1)).isEmpty)
        XCTAssertFalse(s.fixed[0].dues(from: d(2027, 1, 1), to: d(2027, 2, 1)).isEmpty)
    }

    /// Der letzte Tag der Frist zählt noch mit.
    func testLastDayOfTheNoticePeriodStillCounts() {
        let c = FixedCost(name: "Handy", amount: 15, category: .phone, firstDue: d(2026, 1, 20), noticeMonths: 1, contractEnd: d(2027, 2, 1))
        XCTAssertNotNil(c.openNotice(now: d(2027, 1, 1, 23)))
        XCTAssertNil(c.openNotice(now: d(2027, 1, 2, 1)))
    }

    /// Termin verschoben: Bezahltes bleibt bezahlt, nichts zählt doppelt.
    func testMovingTheDueDayKeepsPaidMonths() {
        let s = store(d(2026, 12, 14))
        s.upsertFixed(FixedCost(name: "Miete", amount: 700, category: .housing, firstDue: d(2026, 6, 3)))
        s.bookFixed(s.fixedDues()[0])
        let rest = s.summary().rest
        let old = s.fixed[0]
        s.upsertFixed(old.moved(from: d(2027, 1, 3), to: d(2027, 1, 28)))
        XCTAssertEqual(cal.component(.day, from: s.fixedDues()[0].due), 28)
        XCTAssertTrue(s.fixedDues()[0].booked)
        XCTAssertEqual(s.summary().rest, rest)
        XCTAssertEqual(cal.component(.month, from: s.fixed[0].firstDue), 6)
    }

    /// Fixkosten gelöscht: Schon bezahltes Geld ist trotzdem weg und bleibt als Ausgabe stehen.
    func testPaidFixedCostStaysAsSpendingAfterDeletion() {
        let s = store(d(2026, 12, 14))
        s.setMonthlyIncome(2000)
        s.upsertFixed(FixedCost(name: "Verein", amount: 40, category: .leisure, firstDue: d(2026, 12, 3)))
        s.bookFixed(s.fixedDues()[0])
        XCTAssertEqual(s.summary().rest, 1960)
        s.deleteFixed(s.fixed.first { !$0.isIncome }!)
        XCTAssertEqual(s.summary().rest, 1960)
        XCTAssertEqual(s.summary().spent, 40)
    }

    /// Die gebuchte Höhe zählt, nicht der ursprüngliche Plan.
    func testBookedAmountReplacesThePlannedOne() {
        let s = store(d(2026, 12, 14))
        s.setMonthlyIncome(1000)
        s.upsertFixed(FixedCost(name: "Strom", amount: 60, category: .energy, firstDue: d(2026, 12, 3)))
        s.bookFixed(s.fixedDues()[0])
        var e = s.entries[0]
        e.amount = 72
        s.update(e)
        XCTAssertEqual(s.summary().rest, 928)
        s.unbookFixed(s.fixedDues()[0])
        XCTAssertEqual(s.summary().rest, 940)
    }

    /// Einrichtung bei Monatsbeginn am 25.: Die Miete am 27. gehört schon zum laufenden Monat.
    func testSetupPutsFixedCostsIntoTheRunningMonth() {
        let s = store(d(2026, 12, 10))
        let rows = [SetupRow(suggestion: .rent, amount: "780", day: 27), SetupRow(suggestion: .phone, amount: "", day: 1)]
        SetupRow.apply(income: "2.340", startDay: 25, rows: rows, to: s)
        XCTAssertEqual(s.monthStartDay, 25)
        XCTAssertEqual(s.monthlyIncome, 2340)
        XCTAssertEqual(s.fixedDues().count, 1)
        XCTAssertEqual(s.summary().rest, 1560)
    }

    // MARK: Rampe

    func testRampEndsWithTheBigNumber() {
        let s = store(d(2026, 12, 14))
        s.setMonthlyIncome(2000)
        s.upsertFixed(FixedCost(name: "Miete", amount: 800, category: .housing, firstDue: d(2026, 12, 1)))
        s.bookFixed(s.fixedDues()[0])
        s.add([Entry(amount: 50, category: .groceries, date: d(2026, 12, 2)), Entry(amount: 30, category: .groceries, date: d(2026, 12, 14)),
               Entry(amount: 20, isIncome: true, category: .income, date: d(2026, 12, 5)), Entry(amount: 9, category: .other, date: d(2026, 12, 20))])
        let ramp = s.ramp()
        XCTAssertEqual(ramp.days.count, 31)
        XCTAssertEqual(ramp.start, 1200)
        XCTAssertEqual(ramp.rest.count, 14)
        XCTAssertEqual(ramp.rest[0], 1200)
        XCTAssertEqual(ramp.rest[1], 1150)
        XCTAssertEqual(ramp.rest[4], 1170)
        XCTAssertEqual(ramp.rest.last, s.summary().rest)
        XCTAssertEqual(ramp.planned(30), 0, accuracy: 0.001)
    }

    private func geometry(_ s: BudgetStore, width: CGFloat = 393) -> RampGeometry {
        RampGeometry(ramp: s.ramp(), size: CGSize(width: width, height: 176))
    }

    /// Der Finger trifft den Tag, über dem er liegt, und nie einen späteren als heute.
    func testFingerPicksTheDayBelowIt() {
        let s = store(d(2026, 12, 14))
        s.setMonthlyIncome(2000)
        let g = geometry(s)
        XCTAssertEqual(g.index(at: 5), 0)
        XCTAssertEqual(g.index(at: 95), 6)
        XCTAssertEqual(g.index(at: 380), 13)
        XCTAssertEqual(g.index(at: -20), 0)
        // Jeder vergangene Tag steht in der Mitte seines Tages, „Heute“ am Anfang des 14.: Der ganze Tag liegt noch vor uns.
        XCTAssertEqual(g.point(12).x, 24 + 345 * 12.5 / 31, accuracy: 0.01)
        XCTAssertEqual(g.point(13).x, 24 + 345 * 13 / 31, accuracy: 0.01)
        for day in 0..<13 { XCTAssertEqual(g.index(at: g.point(day).x), day) }
        XCTAssertLessThan(g.y(2000), g.y(0))
    }

    /// Kurve und große Zeile rechnen gleich: je Tag, durch den „pro Tag“ teilt, ein Schritt von genau diesem Betrag, bis auf null.
    func testRampLeadsToZeroAtTheEndOfTheMonth() throws {
        let s = store(d(2026, 12, 23))
        s.setMonthlyIncome(900)
        let g = geometry(s)
        XCTAssertEqual(s.summary().daysLeft, 9)
        XCTAssertEqual(s.summary().perDay, 100)
        XCTAssertEqual(g.ahead.count, s.summary().daysLeft)
        for (i, point) in g.ahead.enumerated() {
            XCTAssertEqual(point.y, g.y(900 - s.summary().perDay.double * Double(i + 1)), accuracy: 0.01)
            XCTAssertEqual(point.x, g.x(Double(23 + i)), accuracy: 0.01)
        }
        let last = try XCTUnwrap(g.ahead.last)
        XCTAssertEqual(last.y, g.y(0), accuracy: 0.01)
        XCTAssertEqual(last.x, 369, accuracy: 0.01)
        XCTAssertGreaterThan(g.ahead[0].x, g.now.x)
        s.add(Entry(amount: 1000, category: .other, date: d(2026, 12, 23)))
        XCTAssertTrue(geometry(s).ahead.isEmpty)
        XCTAssertTrue(geometry(s).isNegative)
        // Am letzten Tag kommt nichts mehr, am ersten so viele Schritte, wie der Monat Tage hat.
        let end = store(d(2026, 12, 31))
        end.setMonthlyIncome(900)
        XCTAssertTrue(geometry(end).ahead.isEmpty)
        let first = store(d(2026, 12, 1))
        first.setMonthlyIncome(900)
        XCTAssertEqual(geometry(first).ahead.count, 31)
        XCTAssertEqual(geometry(first).now.x, 24)
    }

    /// Die Linie endet genau in der Mitte des Heute-Punkts, jeder Tag hat sein eigenes x (Maße aus dem Entwurf bei 393).
    func testRampLineEndsInTheMiddleOfTheDot() {
        let s = store(d(2026, 12, 24))
        s.setMonthlyIncome(900)
        s.add(Entry(amount: 50, category: .other, date: d(2026, 12, 23)))
        let g = geometry(s)
        XCTAssertEqual(g.now.x, 280, accuracy: 0.05)
        XCTAssertEqual(g.line.last, g.now)
        for (a, b) in zip(g.line, g.line.dropFirst()) { XCTAssertLessThan(a.x, b.x) }
        // Letzter Tag eines Monats mit 30 Tagen: Die Linie läuft bis an den rechten Rand.
        let end = store(d(2026, 11, 30))
        end.setMonthlyIncome(900)
        XCTAssertEqual(geometry(end).now.x, 369, accuracy: 0.05)
    }

    /// Striche verteilen sich gleichmäßig; wo kaum Platz ist, bleiben nur die Ringe.
    func testDashesNeverTouchTheRings() {
        XCTAssertEqual(RampDashes.fit(free: 5.9).count, 0)
        for free in stride(from: CGFloat(6), through: 90, by: 0.7) {
            let (count, gap) = RampDashes.fit(free: free)
            XCTAssertGreaterThanOrEqual(count, 1)
            XCTAssertGreaterThanOrEqual(gap, 1.5, "\(free)")
            XCTAssertEqual(CGFloat(count) * RampDashes.dash + CGFloat(count + 1) * gap, free, accuracy: 0.001)
        }
    }

    /// Kurve beim Tippen (D1): dieselbe Rechnung wie „Monat“, vor und nach dem Buchen.
    func testTypedAmountMovesTheCurveLikeBookingIt() {
        let s = store(d(2026, 12, 24))
        s.setMonthlyIncome(dec("874.32"))
        let now = s.summary()
        let then = s.summary(adding: dec("23.40"))
        XCTAssertEqual(then.rest, dec("850.92"))
        XCTAssertEqual(s.summary(adding: 0).rest, now.rest)
        for day in 0...8 {
            XCTAssertEqual(SpendPreview.rest(then.rest.double, after: Double(day), of: then.daysLeft), then.rest.double - then.perDay.double * Double(day), accuracy: 0.001)
        }
        s.add(Entry(amount: dec("23.40"), category: .groceries, date: d(2026, 12, 24)))
        XCTAssertEqual(s.summary().rest, then.rest)
        XCTAssertEqual(s.summary().perDay, then.perDay)
        // Ein Tag aus dem Vormonat ändert an diesem Monat nichts.
        XCTAssertEqual(s.summary(adding: 50, on: d(2026, 11, 30)).rest, then.rest)
        XCTAssertEqual(s.summary(adding: 50, income: true).rest, then.rest + 50)
        // Mehr als da ist: im Minus, ohne „pro Tag“.
        XCTAssertEqual(s.summary(adding: 900).rest, dec("-49.08"))
        XCTAssertEqual(s.summary(adding: 900).perDay, 0)
    }

    /// Die gezeichnete Höhe weicht auf keinem iPhone um mehr als den Mindestabstand vom wahren Verhältnis Betrag zu Rest ab (K1).
    func testFallMatchesTheAmount() {
        let step = SpendPreview.minimumStep
        XCTAssertEqual(step, 8)
        // Höhen des Bildes ohne Rand: groß und klein, als Ausgabe und als Einnahme.
        for height in [92.0, 51, 152, 91] {
            for before in [874.32, 25, 3400, 0.5] {
                for part in stride(from: 0.0005, through: 1, by: 0.0005) {
                    let l = SpendPreview.levels(before: before, after: before * (1 - part), height: height)
                    XCTAssertEqual(l.new - l.old, max(step, height * part), accuracy: 0.001, "\(before), \(part), \(height)")
                    XCTAssertLessThanOrEqual(abs(l.new - l.old - height * part), step)
                    XCTAssertEqual(l.zero, height)
                    // Dasselbe rückwärts: Eine Einnahme hebt genauso weit.
                    let up = SpendPreview.levels(before: before * (1 - part), after: before, height: height)
                    XCTAssertEqual(up.old - up.new, l.new - l.old, accuracy: 0.001)
                    // Beide Stände im Minus: gleicher Maßstab unter der Nulllinie.
                    let red = SpendPreview.levels(before: -before * (1 - part), after: -before, height: height)
                    XCTAssertLessThanOrEqual(abs(red.new - red.old - height * part), step + 0.001)
                }
            }
            for amount in [23.4, 60] {
                XCTAssertLessThan(SpendPreview.levels(before: 874.32, after: 874.32 - amount, height: height).new, height / 4, "Klar in der oberen Hälfte")
            }
            XCTAssertEqual(SpendPreview.levels(before: 874.32, after: 634.32, height: height).new / height, 240 / 874.32, accuracy: 0.001)
        }
    }

    /// Vorher und Nachher sind auf jedem iPhone vom ersten Cent an getrennt; ein größerer Betrag liegt nie näher, und wer alles ausgibt,
    /// landet genau auf null.
    func testBeforeAndAfterAreAlwaysApart() {
        // Höhen des Bildes ohne Rand: großes iPhone, kleines iPhone, das Mindeste.
        for height in [92.0, 51, 20] {
            let least = SpendPreview.minimumStep
            let cases: [(Double, Double)] = [(874.32, -1), (874.32, 1), (0, 1), (0, -1), (-50, -1), (-50, 1)]
            for (before, sign) in cases {
                var last = 0.0
                for amount in [0.01, 1, 23.4, 49.99, 240, 874.32, 5000, 999_999] {
                    let l = SpendPreview.levels(before: before, after: before + sign * amount, height: height)
                    let apart = (l.new - l.old) * -sign
                    XCTAssertGreaterThanOrEqual(apart, least - 0.001, "\(before), \(sign * amount), \(height)")
                    for y in [l.old, l.zero, l.new] { XCTAssertTrue((-0.001...height + 0.001).contains(y), "\(before), \(sign * amount)") }
                    // Über null ist über der Nulllinie, ein Minus darunter.
                    for (value, y) in [(before, l.old), (before + sign * amount, l.new)] {
                        if value > 0 { XCTAssertLessThanOrEqual(y, l.zero) }
                        if value < 0 { XCTAssertGreaterThanOrEqual(y, l.zero) }
                    }
                    if before + sign * amount > 0, before >= 0 {
                        XCTAssertGreaterThanOrEqual(apart, last)
                        last = apart
                    }
                }
            }
            let all = SpendPreview.levels(before: 874.32, after: 0, height: height)
            XCTAssertEqual(all.new, all.zero, accuracy: 0.001)
            // Kein Betrag: beide Stände liegen aufeinander, auch bei null und im Minus.
            for value in [874.32, 0, -50] {
                let same = SpendPreview.levels(before: value, after: value, height: height, lift: 0)
                XCTAssertEqual(same.old, same.new)
            }
        }
        XCTAssertFalse(SpendPreview(before: 874.32, after: 874.32, daysLeft: 8).isChanged)
        XCTAssertTrue(SpendPreview(before: 874.32, after: 874.31, daysLeft: 8).isChanged)
        XCTAssertEqual(SpendPreview.rest(-50, after: 4, of: 8), -50)
        XCTAssertEqual(SpendPreview.rest(874.32, after: 8, of: 8), 0, accuracy: 0.0001)
    }

    /// Gezeichnet bei 23,40 €: oben der blasse Punkt, davor durch einen hellen Rand getrennt der neue, und nach rechts führt nur eine
    /// Linie. Am letzten Tag führt keine nach rechts, die Klammer steht unter dem Punkt am rechten Rand.
    func testTypingDrawsOneLineToTheRight() throws {
        let pale: UInt32 = 0xB9ACE8
        let sizes: [(Double, Double)] = [(393, 112), (375, 71)]
        for (width, height) in sizes {
            let size = CGSize(width: width, height: height)
            func curve(_ after: Double, _ days: Int) -> SpendCurve { SpendCurve(SpendPreview(before: 874.32, after: after, daysLeft: days), zeroText: "0,00 €") }
            let l = SpendPreview.levels(before: 874.32, after: 850.92, height: height - 20)
            let typed = try picture(curve(850.92, 8), size)
            XCTAssertFalse(typed.rows(4, [pale]).isEmpty, "Die Linie bis heute wird blass")
            XCTAssertTrue(typed.rows(4, [violet]).isEmpty)
            let old = typed.rows(31, [pale]), new = typed.rows(31, [violet])
            XCTAssertGreaterThanOrEqual(old.count, 4, "Der alte Punkt ist zu sehen")
            XCTAssertTrue((9...11).contains(new.count), "Der neue Punkt ist ganz zu sehen")
            XCTAssertGreaterThan(try XCTUnwrap(new.first), try XCTUnwrap(old.last) + 1, "Dazwischen bleibt ein heller Rand")
            for x in 45..<Int(width - 30) {
                XCTAssertTrue(typed.rows(x, [pale]).filter { $0 < Int(10 + l.new) - 6 }.isEmpty, "Keine zweite Linie in Spalte \(x)")
                let rows = typed.rows(x, [violet])
                if let first = rows.first, let last = rows.last { XCTAssertLessThan(last - first, 10, "Spalte \(x)") }
            }
            let empty = try picture(curve(874.32, 8), size)
            XCTAssertFalse(empty.rows(4, [violet]).isEmpty)
            let last = try picture(curve(850.92, 1), size)
            for x in 60..<Int(width - 40) { XCTAssertTrue(last.rows(x, [violet]).isEmpty, "Letzter Tag, Spalte \(x)") }
            XCTAssertTrue(last.rows(Int(width) - 24, [violet]).contains { $0 > Int(height) - 14 }, "Klammer bis zur Nulllinie")
        }
    }

    /// Am letzten Tag steht nirgends „pro Tag“.
    func testLastDaySaysWhatIsLeft() {
        let s = store(d(2026, 12, 31))
        s.setMonthlyIncome(900)
        let now = s.summary()
        XCTAssertEqual(AfterLine.titleKey(now, isEmpty: true), "pad.nowLast")
        XCTAssertEqual(AfterLine.titleKey(s.summary(adding: 23), isEmpty: false), "pad.afterLast")
        XCTAssertEqual(s.summary(adding: 23).perDay, s.summary(adding: 23).rest)
        XCTAssertEqual(AfterLine.titleKey(s.summary(adding: 1000), isEmpty: false), "pad.afterMinus")
        XCTAssertNil(AfterLine.change(now, s.summary(adding: 1000), "EUR"))
        s.now = { self.d(2026, 12, 30) }
        XCTAssertEqual(AfterLine.titleKey(s.summary(), isEmpty: true), "pad.now")
        XCTAssertEqual(AfterLine.titleKey(s.summary(adding: 23), isEmpty: false), "pad.after")
    }

    /// „Heute“ steht genau unter dem Punkt, aber nie über den Textrand hinaus; was zu nahe käme, entfällt.
    func testAxisNamesSitUnderTheirPoints() {
        let s = store(d(2026, 12, 24))
        s.setMonthlyIncome(900)
        let point = geometry(s).now.x
        let x = RampAxisLayout.todayX(width: 393, point: point, label: 36)
        XCTAssertEqual(x, point)
        let both = RampAxisLayout.shows(width: 393, today: x, label: 36, first: 35, last: 42)
        XCTAssertTrue(both.first)
        XCTAssertTrue(both.last)
        let start = RampAxisLayout.todayX(width: 393, point: 24, label: 36)
        XCTAssertEqual(start, 42)
        XCTAssertFalse(RampAxisLayout.shows(width: 393, today: start, label: 36, first: 35, last: 42).first)
        let end = RampAxisLayout.todayX(width: 393, point: 369, label: 36)
        XCTAssertEqual(end, 351)
        XCTAssertFalse(RampAxisLayout.shows(width: 393, today: end, label: 36, first: 35, last: 42).last)
    }

    /// Titel brechen nie im Wort: Jedes Wort passt in die Zeile, auch bei größter Schrift auf dem kleinen iPhone.
    func testLongestWordOfATitleFitsOnOneLine() {
        for code in MRLanguage.codes where !code.isEmpty {
            UserDefaults.standard.set(code, forKey: MRLanguage.key)
            for key in ["statement.title", "fix.title", "tab.bookings", "q.fixed.title", "receipt.check.title", "profile.title"] {
                let text = T(key)
                let size = MRTitle.size(text, wanted: 60, width: 327)
                XCTAssertLessThanOrEqual(size, 38)
                XCTAssertGreaterThanOrEqual(size, 38 * 0.8, "\(code): \(text)")
                let font = MRFace.regular.ui(size)
                for word in text.split(separator: " ") {
                    XCTAssertLessThanOrEqual((String(word) as NSString).size(withAttributes: [.font: font]).width, 328, "\(code): \(word)")
                }
            }
        }
    }

    /// Umbruch von Hand verliert kein Wort und hält die Breite ein.
    func testBalancedLinesKeepEveryWord() {
        let font = MRFace.regular.ui(28)
        for code in MRLanguage.codes where !code.isEmpty {
            UserDefaults.standard.set(code, forKey: MRLanguage.key)
            for key in ["q.fixed.title", "q.income.title", "pay.renews", "statement.title"] {
                let lines = MRBalance.lines(T(key), font: font, width: 327)
                XCTAssertEqual(lines.joined(separator: " "), T(key))
                for line in lines { XCTAssertLessThanOrEqual((line as NSString).size(withAttributes: [.font: font]).width, 328, line) }
            }
        }
    }

    /// Am Ende eines Absatzes steht kein kurzes Wort allein; Kurzes und lange Wörter bleiben, wie sie sind.
    func testParagraphsNeverEndWithALonelyWord() {
        XCTAssertEqual("Quedo zieht es gleich vom Monatsrest ab.".mrTied, "Quedo zieht es gleich vom Monatsrest\u{00A0}ab.")
        XCTAssertEqual("Alles gut hier.".mrTied, "Alles gut hier.")
        let long = "Hilft eine kostenlose, vertrauliche Schuldnerberatung."
        XCTAssertEqual(long.mrTied, long)
        // Ein langes letztes Wort darf allein stehen: Sonst bräche die Zeile davor viel zu früh um.
        let end = "In Quedo bleibt es bei der Buchung."
        XCTAssertEqual(end.mrTied, end)
    }

    /// Titel bekommen Luft zwischen den Wörtern, nicht zwischen den Buchstaben, und der Text bleibt derselbe.
    func testTitlesKeepTheirWordsApart() {
        typealias Tracking = AttributeScopes.SwiftUIAttributes.TrackingAttribute
        for text in ["Quedo Premium", "Fr.\u{00A0}11.\u{00A0}Dez.", "Monat", " a  b"] {
            for type in [MRType.title, .section] {
                let out = type.spaced(text, size: 20)
                XCTAssertEqual(String(out.characters), text)
                for run in out.runs {
                    let isGap = out[run.range].characters.allSatisfy(\.isWhitespace)
                    XCTAssertEqual(Double(run[Tracking.self] ?? 99), Double(20 * (type.tracking + (isGap ? 0.1 : 0))), accuracy: 0.001, text)
                }
            }
        }
        let font = MRFace.regular.ui(28)
        XCTAssertEqual(MRBalance.lines("ein Wort", font: font, width: 400), MRBalance.lines("ein Wort", font: font, space: 3, width: 400))
    }

    /// Fixkosten am selben Tag: die größte zuerst, in jeder Sprache dieselbe Reihenfolge.
    func testDuesOfOneDayStartWithTheLargest() {
        let s = store(d(2026, 12, 24))
        let day = s.currentMonth.start
        s.upsertFixed(FixedCost(name: "Abo", amount: 58, category: .transport, firstDue: day))
        s.upsertFixed(FixedCost(name: "Miete", amount: 780, category: .housing, firstDue: day))
        XCTAssertEqual(s.fixedDues().map(\.cost.name), ["Miete", "Abo"])
    }

    /// Die große Zahl bleibt einzeilig auf dem kleinen iPhone, auch zwölfstellig.
    func testBigNumberShrinksToTheWidth() {
        let short = BigNumber("874,32", type: .big, symbol: "€", typeSize: .large, width: 345)
        XCTAssertEqual(short.size, 68)
        let long = BigNumber("−1.234.567,89", type: .big, symbol: "€", typeSize: .large, width: 327)
        XCTAssertLessThan(long.size, 60)
        XCTAssertGreaterThanOrEqual(long.size, 68 * 0.4)
    }

    // MARK: Tage in einer Schreibweise, nie ein doppelter Punkt

    func testDaysHaveOneSpelling() {
        UserDefaults.standard.set("de", forKey: MRLanguage.key)
        let now = d(2026, 12, 24)
        XCTAssertEqual(d(2026, 12, 27).near(now), "So.\u{00A0}27.\u{00A0}Dez.")
        XCTAssertEqual(now.near(now), T("day.today"))
        XCTAssertEqual(d(2026, 12, 31).dayShort, "31.\u{00A0}Dez.")
        XCTAssertEqual(d(2026, 12, 31).dayShortYear, "31.\u{00A0}Dez.\u{00A0}2026")
        XCTAssertEqual(d(2027, 1, 2).day(now), "Sa.\u{00A0}2.\u{00A0}Jan.")
        XCTAssertTrue(d(2027, 12, 24).day(now).hasSuffix("2027"))
        XCTAssertTrue(d(2027, 4, 1).dayInYear(now).hasSuffix("2027"))
        XCTAssertFalse(d(2026, 12, 31).dayInYear(now).contains("2026"))
    }

    /// Alle Sätze mit einem Tag, in allen Sprachen und Monaten, dazu jeder feste Text.
    func testNoSentenceHasADoubleFullStop() throws {
        for code in MRLanguage.codes where !code.isEmpty {
            UserDefaults.standard.set(code, forKey: MRLanguage.key)
            for month in 1...12 {
                let day = d(2027, month, 11), now = d(2026, 12, 24)
                var all = ["fix.hint.remind", "fix.hint.ends", "month.until", "month.restOn"].flatMap { key in
                    [day.dayShort, day.dayShortYear, day.day(now)].map { T(key, $0) }
                }
                all.append(T("notice.until", day.day(now), "9"))
                all.append(T("notice.untilDay", day.day(now), T("day.today")))
                all.append(T("notice.body", "Handy", day.day(now)))
                all.append(T("backup.replace.message", day.dayShortYear, 1, 2, 3))
                for tarif in Tarif.samples(AppRecipe.config.subscriptions) {
                    all.append(tarif.terms(from: day))
                    all.append(tarif.notification(from: day))
                }
                all += NoticeReminders.plans([FixedCost(name: "Handy", amount: 1, category: .phone, firstDue: now, noticeMonths: 1,
                                                        contractEnd: cal.date(byAdding: .month, value: 1, to: day), renews: true)], now: now, discreet: false).map(\.body)
                for text in all { XCTAssertFalse(text.contains(".."), "\(code): \(text)") }
            }
            let path = try XCTUnwrap(MRLanguage.bundle.path(forResource: "Localizable", ofType: "strings"))
            let table = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
            for (key, text) in table { XCTAssertFalse(text.contains(".."), "\(code): \(key)") }
        }
    }

    // MARK: Betragsfelder (M1)

    /// Jeder Betrag kommt so aus dem Feld zurück, wie er hineinging, in allen Sprachen und auch, wenn er danach bearbeitet wird.
    func testAmountsSurviveTheFieldInEveryLanguage() {
        let locales = ["de_DE", "en_GB", "fr_FR", "es_ES", "it_IT", "pt_PT", "nl_NL", "pl_PL", "de_CH", "de_AT", "fr_CH", "en_US"]
        for name in locales {
            let locale = Locale(identifier: name)
            for text in ["780.5", "1234.5", "12846.9", "1000", "0.05", "1234567.89"] {
                let amount = dec(text)
                var input = AmountInput(amount, locale: locale)
                XCTAssertFalse(input.isChanged)
                XCTAssertEqual(input.value, amount, name)
                XCTAssertEqual(Decimal.parse(input.text), amount, "\(name): \(input.text)")
                // Auch die Anzeige mit Tausenderzeichen wird richtig gelesen (Einfügen aus einem anderen Programm).
                let shown = amount.formatted(.number.precision(.fractionLength(2)).locale(locale))
                XCTAssertEqual(Decimal.parse(shown), amount, "\(name): \(shown)")
                let money = amount.formatted(.currency(code: "EUR").locale(locale))
                XCTAssertEqual(Decimal.parse(money), amount, "\(name): \(money)")
                // Eine Ziffer weg und wieder hin.
                let end = input.text.removeLast()
                input.text.append(end)
                XCTAssertEqual(input.value, amount)
            }
        }
    }

    func testUnreadableTextIsNoAmount() {
        for text in ["12abc", "1.23.4", "1,2,3", "-5", "1.234,5.6", "12-3", "€", " "] { XCTAssertNil(Decimal.parse(text), text) }
        XCTAssertTrue(AmountInput(typed: "12x").isUnreadable)
        XCTAssertFalse(AmountInput(typed: " ").isUnreadable)
        XCTAssertEqual(Decimal.parse("1\u{202F}234,50"), dec("1234.5"))
        XCTAssertEqual(Decimal.parse("1\u{00A0}234,50 zł"), dec("1234.5"))
        XCTAssertEqual(Decimal.parse("1’234.50"), dec("1234.5"))
    }

    /// Ein nicht verändertes Feld ändert nichts, auch nicht Bruchteile eines Cents.
    func testUntouchedFieldKeepsTheExactAmount() {
        let s = store(d(2026, 12, 14))
        s.upsertFixed(FixedCost(name: "Zuschuss", amount: 1000, category: .income, rhythm: .quarterly, firstDue: d(2026, 12, 1), isIncome: true))
        let exact = s.monthlyIncome
        let input = AmountInput(exact)
        XCTAssertEqual(input.value, exact)
        XCTAssertNotEqual(exact, exact.cents)
        // Einrichtung noch einmal angesehen, nur der Monatsbeginn geändert.
        SetupRow.apply(income: input, startDay: 5, rows: [], to: s)
        XCTAssertEqual(s.monthlyIncome, exact)
        XCTAssertEqual(s.fixed.first?.rhythm, .quarterly)
        XCTAssertEqual(s.monthStartDay, 5)
    }

    // MARK: Verlängerte Verträge und der 31. (K3, K4)

    func testRenewedContractAsksForItsNewEnd() {
        let s = store(d(2026, 12, 14))
        s.upsertFixed(contract())
        XCTAssertTrue(s.renewedContracts.isEmpty)
        s.now = { self.d(2027, 3, 1) }
        XCTAssertTrue(s.renewedContracts.isEmpty, "Der letzte Tag gehört noch zum Vertrag")
        s.now = { self.d(2027, 3, 2) }
        XCTAssertEqual(s.renewedContracts.map(\.name), ["Handyvertrag"])
        var longer = s.fixed[0]
        longer.contractEnd = d(2028, 3, 1)
        s.upsertFixed(longer)
        XCTAssertTrue(s.renewedContracts.isEmpty)
        XCTAssertNotNil(s.nextNotice)
        s.now = { self.d(2028, 3, 5) }
        s.markCancelled(s.fixed[0])
        XCTAssertTrue(s.renewedContracts.isEmpty)
    }

    /// Vom 28. auf den 31. verschoben: im Februar der 28., danach wieder der 31.
    func testDueDayThirtyOneSurvivesAShortMonth() throws {
        let s = store(d(2027, 3, 1))
        s.upsertFixed(FixedCost(name: "Kredit", amount: 100, category: .other, firstDue: d(2027, 2, 28)))
        s.add({ () -> Entry in
            var e = Entry(amount: 100, category: .other, date: d(2027, 2, 28), source: .fixed, fixedID: s.fixed[0].id)
            e.fixedDue = d(2027, 2, 28)
            return e
        }())
        s.upsertFixed(s.fixed[0].moved(from: d(2027, 3, 28), to: d(2027, 3, 31)))
        let days = (0..<4).compactMap { s.fixed[0].due($0) }.map { cal.component(.day, from: $0) }
        XCTAssertEqual(days, [28, 31, 30, 31])
        // Der Februar bleibt bezahlt, und die Angabe übersteht das Speichern.
        XCTAssertTrue(try XCTUnwrap(s.fixedDues(BudgetMonth(containing: d(2027, 2, 10), startDay: 1)).first).booked)
        XCTAssertEqual(store(d(2027, 3, 1), file: s.url.lastPathComponent).fixed[0].dueDay, 31)
        s.upsertFixed(s.fixed[0].moved(from: d(2027, 3, 31), to: d(2027, 3, 15)))
        XCTAssertNil(s.fixed[0].dueDay)
        XCTAssertEqual(cal.component(.day, from: s.fixed[0].due(2)!), 15)
    }

    // MARK: Vergleich (P7)

    func testComparisonStopsAtTheSameDay() {
        let s = store(d(2026, 12, 14))
        s.add([Entry(amount: 100, category: .groceries, date: d(2026, 11, 10)), Entry(amount: 60, category: .groceries, date: d(2026, 11, 25)),
               Entry(amount: 80, category: .groceries, date: d(2026, 12, 3)), Entry(amount: 25, category: .leisure, date: d(2026, 12, 14, 20))])
        let c = s.comparison(s.currentMonth)
        XCTAssertEqual(c.rows.first?.category, .groceries)
        XCTAssertEqual(c.rows.first?.now, 80)
        XCTAssertEqual(c.rows.first?.before, 100)
        XCTAssertEqual(c.rows.first?.difference, -20)
        XCTAssertEqual(c.now, 105)
        XCTAssertNotNil(c.through)
        let full = s.comparison(s.currentMonth.shifted(by: -1))
        XCTAssertEqual(full.now, 160)
        XCTAssertNil(full.through)
        XCTAssertFalse(full.hasBefore)
    }

    func testComparisonLeavesFixedCostsOut() {
        let s = store(d(2026, 12, 14))
        s.upsertFixed(FixedCost(name: "Miete", amount: 700, category: .housing, firstDue: d(2026, 12, 3)))
        s.bookFixed(s.fixedDues()[0])
        s.add(Entry(amount: 12, category: .housing, date: d(2026, 12, 4)))
        XCTAssertEqual(s.comparison(s.currentMonth).now, 12)
    }

    /// Beide Linien rechnen wie der Satz: Ihr Abstand ist an jedem Tag, auch bei eigenem Monatsbeginn und kurzem Vormonat, genau der Unterschied.
    func testComparisonLinesMatchTheSentence() {
        for startDay in [1, 25] {
            let s = store(d(2027, 3, 31))
            s.setMonthStartDay(startDay)
            s.upsertFixed(FixedCost(name: "Miete", amount: 700, category: .housing, firstDue: d(2027, 1, 3)))
            for due in s.fixedDues() { s.bookFixed(due) }
            for i in 0..<80 {
                let day = cal.date(byAdding: .day, value: i, to: d(2027, 1, 20))!
                s.add(Entry(amount: Decimal(100 + 37 * (i * i % 23)) / 100, category: i % 3 == 0 ? .leisure : .groceries, date: day))
                if i % 9 == 0 { s.add(Entry(amount: 12, isIncome: true, category: .income, date: day)) }
            }
            for i in 0..<60 {
                let now = cal.date(byAdding: .day, value: i, to: d(2027, 2, 14))!
                s.now = { now }
                for offset in [0, -1] {
                    let c = s.comparison(s.currentMonth.shifted(by: offset))
                    XCTAssertEqual(c.curve.gap, c.now - c.before, "\(startDay), \(i), \(offset)")
                    XCTAssertEqual(MonthComparison.Curve.spent(c.curve.now, after: c.curve.mark), c.now)
                    let g = CompareGeometry(curve: c.curve, size: CGSize(width: 393, height: 156), label: CGSize(width: 60, height: 20))
                    // Gleiche Skala, gleiche Starthöhe: Ein Euro ist in beiden Linien gleich hoch.
                    let euro = Double(g.y(1) - g.y(0))
                    XCTAssertEqual(Double(g.nowEnd.y - g.beforeEnd.y), (c.now - c.before).double * euro, accuracy: 0.001)
                    XCTAssertEqual(g.now[1], g.before[1])
                    XCTAssertEqual(g.now.last, g.nowEnd)
                    // Beide steigen: Weiter oben heißt immer mehr ausgegeben.
                    for line in [g.now, g.before] { for (a, b) in zip(line, line.dropFirst()) { XCTAssertGreaterThanOrEqual(a.y, b.y) } }
                    if c.now > c.before { XCTAssertLessThan(g.nowEnd.y, g.beforeEnd.y) }
                }
            }
        }
    }

    /// Der Betrag am Abstand liegt an jedem Tag im Bild und nie auf einer Linie.
    func testComparisonLabelNeverTouchesALine() {
        let cases: [(CGFloat, CGSize)] = [(393, CGSize(width: 56, height: 20)), (375, CGSize(width: 78, height: 20)), (393, CGSize(width: 150, height: 36))]
        for (width, label) in cases {
            for mark in 1...31 {
                for factor in [Decimal(0), Decimal(1) / 100, Decimal(1) / 2, Decimal(2), Decimal(50)] {
                    let curve = MonthComparison.Curve(now: (1...mark).map { Decimal($0 * $0) * factor }, before: (1...30).map { Decimal($0 * $0) }, days: 31, mark: mark)
                    let g = CompareGeometry(curve: curve, size: CGSize(width: width, height: 156), label: label)
                    let box = CGRect(x: g.labelCenter.x - label.width / 2, y: g.labelCenter.y - label.height / 2, width: label.width, height: label.height)
                    XCTAssertTrue(CGRect(x: 0, y: -0.01, width: width, height: 156.02).contains(box), "Tag \(mark)")
                    XCTAssertLessThanOrEqual(box.maxY, g.y(0) - 3.9, "Tag \(mark): auf der Grundlinie")
                    for line in [g.now, g.before] {
                        for (a, b) in zip(line, line.dropFirst()) {
                            for k in 0...10 {
                                let t = CGFloat(k) / 10
                                XCTAssertFalse(box.contains(CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)), "Tag \(mark)")
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: Bilder stehen sofort ganz da (M1)

    /// Ein Bild der Ansicht, ohne dass sie je auf dem Bildschirm war: Was hier fehlt, hinge an einer Bewegung.
    private struct Picture {
        let width: Int
        let height: Int
        let bytes: [UInt8]

        /// Zeilen der Spalte `x`, in denen eine der Farben steht.
        func rows(_ x: Int, _ colors: [UInt32]) -> [Int] {
            (0..<height).filter { y in
                let at = (y * width + x) * 4
                return colors.contains { color in
                    let parts = [16, 8, 0].map { Int(color >> UInt32($0)) & 0xFF }
                    return (0..<3).allSatisfy { abs(Int(bytes[at + $0]) - parts[$0]) < 40 }
                }
            }
        }
    }

    private func picture(_ view: some View, _ size: CGSize) throws -> Picture {
        let renderer = ImageRenderer(content: view.frame(width: size.width, height: size.height).background(Color.white).environment(\.colorScheme, .light))
        let image = try XCTUnwrap(renderer.cgImage)
        let width = image.width, height = image.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        let space = try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB))
        bytes.withUnsafeMutableBytes { raw in
            let context = CGContext(data: raw.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: space,
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            context?.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        }
        return Picture(width: width, height: height, bytes: bytes)
    }

    private let violet: UInt32 = 0x6542CE
    private let red: UInt32 = 0xBD3C56
    private let grey: UInt32 = 0xC9CDD6

    private func rampPicture(_ s: BudgetStore) throws -> Picture {
        try picture(RampView(ramp: s.ramp(), picked: .constant(nil), zeroText: "0,00 €", valueText: { _ in "" }), CGSize(width: 393, height: 176))
    }

    func testRampIsCompleteInTheFirstPicture() throws {
        for (day, spent) in [(1, 0), (14, 100), (24, 300), (31, 300), (24, 1200), (31, 1200)] {
            let s = store(d(2026, 12, day))
            s.setMonthlyIncome(900)
            s.add(Entry(amount: Decimal(spent), category: .other, date: d(2026, 12, 5)))
            let p = try rampPicture(s)
            let g = geometry(s)
            for x in 1..<Int(g.now.x) { XCTAssertFalse(p.rows(x, [violet, red]).isEmpty, "Tag \(day), Spalte \(x)") }
            // Der gefüllte Punkt: 14 hoch, violett oder im Minus rot.
            XCTAssertGreaterThanOrEqual(p.rows(Int(g.now.x), [spent > 900 ? red : violet]).count, 12, "Tag \(day)")
        }
        let sketch = try picture(RampSketch(), CGSize(width: 393, height: 300))
        for x in 1..<200 { XCTAssertFalse(sketch.rows(x, [violet]).isEmpty, "Spalte \(x)") }
    }

    /// Letzter Tag: keine Punktlinie auf null, sondern Punkt am rechten Rand und eine Klammer, so hoch wie der Rest. Im Minus ohne
    /// Klammer, der Punkt steht an derselben Stelle.
    func testLastDayLandsWithABracket() throws {
        let s = store(d(2026, 12, 31))
        s.setMonthlyIncome(900)
        s.add(Entry(amount: 300, category: .other, date: d(2026, 12, 5)))
        let g = geometry(s)
        XCTAssertTrue(g.hasLanded)
        XCTAssertTrue(g.ahead.isEmpty)
        XCTAssertEqual(g.now.x, 369, accuracy: 0.01)
        let bracket = try XCTUnwrap(g.bracket)
        XCTAssertEqual(bracket.upperBound - bracket.lowerBound, (g.y(0) - g.y(900)) * 600 / 900, accuracy: 0.01)
        let rows = try rampPicture(s).rows(369, [violet])
        XCTAssertGreaterThan(rows.count, Int(bracket.upperBound - bracket.lowerBound) - 4)
        // Der Text steht unter der Linie, über null und frei vom Punkt.
        let label = CGSize(width: 80, height: 20)
        let top = try XCTUnwrap(g.bracketLabelTop(label, gap: 12))
        XCTAssertGreaterThan(top, bracket.lowerBound + 7)
        XCTAssertLessThanOrEqual(top + label.height, bracket.upperBound)
        // Kaum etwas übrig: Klammer ja, Text nicht mehr zwischen Punkt und null.
        s.add(Entry(amount: 550, category: .other, date: d(2026, 12, 20)))
        XCTAssertNotNil(geometry(s).bracket)
        XCTAssertNil(geometry(s).bracketLabelTop(label, gap: 12))
        // Genau null: der Punkt liegt auf der Linie, keine Klammer.
        s.add(Entry(amount: 50, category: .other, date: d(2026, 12, 21)))
        XCTAssertTrue(geometry(s).hasLanded)
        XCTAssertNil(geometry(s).bracket)
        s.add(Entry(amount: 1, category: .other, date: d(2026, 12, 22)))
        XCTAssertFalse(geometry(s).hasLanded)
        XCTAssertNil(geometry(s).bracket)
        XCTAssertEqual(geometry(s).now.x, 369, accuracy: 0.01)
        XCTAssertEqual(geometry(s).line.last, geometry(s).now)
        XCTAssertGreaterThanOrEqual(try rampPicture(s).rows(369, [red]).count, 12)
        // Am Tag davor ist noch Zeit.
        let day30 = store(d(2026, 12, 30))
        day30.setMonthlyIncome(900)
        XCTAssertFalse(geometry(day30).hasLanded)
        XCTAssertEqual(geometry(day30).ahead.count, 2)
        // Eine Einnahme am letzten Tag hebt die Linie: Der Text weicht ihr aus.
        let late = store(d(2026, 12, 31))
        late.setMonthlyIncome(900)
        late.add([Entry(amount: 700, category: .other, date: d(2026, 12, 5)), Entry(amount: 500, isIncome: true, category: .income, date: d(2026, 12, 31))])
        let up = geometry(late)
        if let top = up.bracketLabelTop(label, gap: 12) { XCTAssertGreaterThan(top, up.point(29).y) }
    }

    /// Zwischendurch im Minus, durch eine Einnahme am letzten Tag wieder im Plus: Die Klammer zeigt null, „0,00 €“ steht nicht mehr
    /// auf „bleibt übrig“ (N2).
    func testRecoveredLastDayHasOneTextAtTheZeroLine() throws {
        let s = store(d(2026, 12, 31))
        s.setMonthlyIncome(900)
        s.add(Entry(amount: 1000, category: .other, date: d(2026, 12, 5)))
        XCTAssertTrue(geometry(s).showsZero, "Im Minus steht die Beschriftung da")
        s.add(Entry(amount: 400, isIncome: true, category: .income, date: d(2026, 12, 18)))
        let g = geometry(s)
        XCTAssertEqual(s.summary().rest, 300)
        XCTAssertTrue(g.isNegative)
        XCTAssertNotNil(g.bracket)
        XCTAssertNotNil(g.bracketLabelTop(CGSize(width: 80, height: 20), gap: 12))
        XCTAssertFalse(g.showsZero)
        // Vor dem letzten Tag bleibt sie stehen.
        let early = store(d(2026, 12, 20))
        early.setMonthlyIncome(900)
        early.add([Entry(amount: 1000, category: .other, date: d(2026, 12, 5)), Entry(amount: 400, isIncome: true, category: .income, date: d(2026, 12, 9))])
        XCTAssertTrue(geometry(early).showsZero)
    }

    /// Jeder offene Punkt lässt sich antippen und nennt seinen Tag und den geplanten Rest, gerechnet mit „pro Tag“.
    func testFingerPicksTheDaysToCome() throws {
        let s = store(d(2026, 12, 24))
        s.setMonthlyIncome(800)
        let g = geometry(s), ramp = g.ramp
        XCTAssertEqual(ramp.stepsAhead, 8)
        XCTAssertEqual(ramp.stepsAhead, g.ahead.count)
        for (i, point) in g.ahead.enumerated() {
            let pick = g.pick(at: point.x)
            XCTAssertEqual(pick, 24 + i)
            XCTAssertEqual(g.point(pick), point)
            XCTAssertEqual(ramp.value(pick), 800 - s.summary().perDay * Decimal(i + 1))
            let day = try XCTUnwrap(ramp.day(pick))
            XCTAssertEqual(cal.component(.day, from: day), 24 + i)
        }
        XCTAssertEqual(ramp.value(31), 0)
        XCTAssertNil(ramp.value(32))
        XCTAssertNil(ramp.day(32))
        XCTAssertNil(ramp.value(-1))
        // Ganz rechts und darüber hinaus der letzte Tag, bis heute alles wie bisher.
        XCTAssertEqual(g.pick(at: 393), 31)
        XCTAssertEqual(g.pick(at: g.now.x + 1), 23)
        for day in 0..<23 {
            XCTAssertEqual(g.pick(at: g.point(day).x), day)
            XCTAssertEqual(ramp.value(day), ramp.rest[day])
        }
        // Im Minus und am letzten Tag gibt es keine offenen Punkte.
        s.add(Entry(amount: 900, category: .other, date: d(2026, 12, 23)))
        XCTAssertEqual(geometry(s).ramp.stepsAhead, 0)
        XCTAssertEqual(geometry(s).pick(at: 380), 23)
        let end = store(d(2026, 12, 31))
        end.setMonthlyIncome(800)
        XCTAssertEqual(geometry(end).ramp.stepsAhead, 0)
        XCTAssertEqual(geometry(end).pick(at: 390), 30)
    }

    // MARK: Tippen und fertig

    /// Zwei Reihen Felder, der Rest hinter „Mehr“: Jede Kategorie ist erreichbar, keine doppelt, die häufigsten zuerst.
    func testEveryCategoryHasAPlaceOnThePad() {
        let all = Category.spending
        for columns in [2, 3] {
            let (shown, more) = PadTiles.split(all, columns: columns)
            XCTAssertEqual(shown + more, all)
            XCTAssertEqual(shown.count, columns * 2 - 1)
        }
        let few = PadTiles.split([.income, .other], columns: 2)
        XCTAssertEqual(few.shown, [.income, .other])
        XCTAssertTrue(few.more.isEmpty)
        XCTAssertTrue(PadTiles.split(Array(all.prefix(6)), columns: 3).more.isEmpty)
        for inner in [CGFloat(272), 327, 345, 392] {
            let width = PadTiles.width(columns: 3, inner: inner, gap: 8)
            XCTAssertEqual(width * 3 + 16, inner, accuracy: 0.01)
            XCTAssertGreaterThanOrEqual(width, 80)
        }
    }

    /// Neu angefangen: Die eigenen Töpfe liegen vor nie benutzten Vorschlägen, und jede Kategorie hinter „Mehr“ nennt ihren Rest (K1).
    func testPotsAreNeverHiddenWithoutTheirRest() throws {
        UserDefaults.standard.set("de", forKey: MRLanguage.key)
        let s = store(d(2026, 12, 24))
        for category in [Category.clothing, .health, .kids] { s.setPot(category, limit: 60) }
        XCTAssertEqual(Array(s.padCategories.prefix(3)), [.clothing, .health, .kids])
        XCTAssertEqual(Set(s.padCategories), Set(Category.spending))
        XCTAssertEqual(s.padCategories.count, Category.spending.count)
        // Fünf andere sind häufiger: Der überzogene Topf liegt hinter „Mehr“ und sagt es dort.
        for category in [Category.groceries, .eating_out, .drugstore, .transport, .fuel] {
            s.add([Entry(amount: 1, category: category, date: d(2026, 12, 2)), Entry(amount: 1, category: category, date: d(2026, 12, 3))])
        }
        s.add(Entry(amount: 89, category: .kids, date: d(2026, 12, 4)))
        let more = PadTiles.split(s.padCategories, columns: 3).more
        XCTAssertTrue(more.contains(.kids))
        XCTAssertEqual(s.padLevel(.kids)?.rest("EUR"), Decimal(29).money("EUR") + " zu viel")
        XCTAssertEqual(s.padLevel(.clothing)?.rest("EUR"), "noch " + Decimal(60).money("EUR"))
        XCTAssertNil(s.padLevel(.fuel))
        // Gleich oft benutzt: Die Kategorie mit Topf kommt zuerst.
        s.setPot(.transport, limit: 50)
        XCTAssertEqual(s.padCategories.first, .transport)
    }

    /// Sprengt der getippte Betrag den Topf, sagt das Feld vorher, wie viel zu viel es wäre: genau das, was nach dem Buchen da steht.
    func testTileWarnsBeforeThePotIsOverspent() throws {
        UserDefaults.standard.set("de", forKey: MRLanguage.key)
        let s = store(d(2026, 12, 24))
        s.setPot(.groceries, limit: 420)
        s.setPot(.household, limit: 60)
        s.add([Entry(amount: dec("243.75"), category: .groceries, date: d(2026, 12, 2)), Entry(amount: 89, category: .household, date: d(2026, 12, 2))])
        func text(_ amount: String) -> String { dec(amount).money("EUR") }
        let calm = "noch " + text("176.25")
        for amount in ["0", "23.40", "176.25"] {
            XCTAssertEqual(s.padLevel(.groceries, adding: dec(amount))?.rest("EUR"), calm, "Es reicht: \(amount)")
        }
        XCTAssertEqual(s.padLevel(.groceries, adding: dec("176.26"))?.rest("EUR"), text("0.01") + " zu viel")
        XCTAssertEqual(s.padLevel(.groceries, adding: dec("240"))?.rest("EUR"), text("63.75") + " zu viel")
        // Schon überzogen: Beides zusammen ist zu viel.
        XCTAssertEqual(s.padLevel(.household)?.rest("EUR"), text("29") + " zu viel")
        XCTAssertEqual(s.padLevel(.household, adding: dec("23.40"))?.rest("EUR"), text("52.40") + " zu viel")
        // Ein Tag aus dem Vormonat belastet den Topf von jetzt nicht.
        XCTAssertEqual(s.padLevel(.groceries, adding: dec("240"), on: d(2026, 11, 30))?.rest("EUR"), calm)
        s.add(Entry(amount: 240, category: .groceries, date: d(2026, 12, 24)))
        XCTAssertEqual(s.padLevel(.groceries)?.rest("EUR"), text("63.75") + " zu viel")
        XCTAssertTrue(try XCTUnwrap(s.padLevel(.groceries)).isOver)
    }

    /// Im gebuchten Feld steht genau der Rest, den der Topf danach hat; ohne Topf nichts, und ein anderer Monat ändert nichts.
    func testBookedTileShowsTheNewRest() throws {
        UserDefaults.standard.set("de", forKey: MRLanguage.key)
        let s = store(d(2026, 12, 24))
        s.setPot(.groceries, limit: 420)
        s.add(Entry(amount: dec("243.75"), category: .groceries, date: d(2026, 12, 2)))
        for (amount, text) in [("23.40", "noch " + dec("152.85").money("EUR")), ("200", dec("47.15").money("EUR") + " zu viel")] {
            let level = try XCTUnwrap(s.padLevel(.groceries, booking: dec(amount), on: s.today))
            XCTAssertEqual(level.rest("EUR"), text)
            s.add(Entry(amount: dec(amount), category: .groceries, date: s.today))
            XCTAssertEqual(level, s.level(s.pots[0]))
        }
        XCTAssertEqual(s.padLevel(.groceries, booking: 50, on: d(2026, 11, 30)), s.level(s.pots[0]))
        XCTAssertNil(s.padLevel(.fuel, booking: 50, on: s.today))
    }

    /// „… zu viel“ passt in jeder Sprache ganz in das Feld des kleinen iPhones, auch mit dem größten Betrag, der sich tippen lässt.
    func testTooMuchFitsTheTile() {
        let room = PadTiles.width(columns: 3, inner: 327, gap: 8) - 16
        for code in MRLanguage.codes where !code.isEmpty {
            UserDefaults.standard.set(code, forKey: MRLanguage.key)
            for (spent, least) in [("123.75", 0.8), ("1000059.99", 0.5)] {
                let text = pot(60, dec(spent)).rest("EUR")
                XCTAssertTrue(text.contains((dec(spent) - 60).money("EUR")), code)
                let width = (text as NSString).size(withAttributes: [.font: MRFace.text.ui(13)]).width
                XCTAssertLessThanOrEqual(width * least, room, "\(code): \(text)")
                // Nach dem Buchen steht noch ein Haken davor.
                XCTAssertLessThanOrEqual(width * 0.45, room - 13, "\(code): \(text)")
            }
        }
    }

    /// Zwei Finger lassen zwei Felder im selben Augenblick los: Es wird einmal gebucht, und die Seite meldet sich einmal (K2).
    func testTwoTapsAtOnceBookOnlyOnce() async throws {
        let values = UserDefaults.standard
        values.set("23,40", forKey: "shotAmount")
        values.set(true, forKey: "shotTwice")
        defer { for key in ["shotAmount", "shotTwice"] { values.removeObject(forKey: key) } }
        let s = store(d(2026, 12, 24))
        var saved: [Entry] = []
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = UIHostingController(rootView: EntryPadView(onSaved: { saved.append($0) }).environment(s))
        window.makeKeyAndVisible()
        defer { window.isHidden = true }
        for _ in 0..<60 where saved.isEmpty { try await Task.sleep(nanoseconds: 250_000_000) }
        try await Task.sleep(nanoseconds: 1_000_000_000)
        XCTAssertEqual(saved.map(\.category), [.groceries])
        XCTAssertEqual(s.entries.map(\.category), [.groceries])
        XCTAssertEqual(s.entries.first?.amount, dec("23.40"))
    }

    /// Jeder Name passt ohne Trennung in sein Feld, auf dem kleinen iPhone und bei größter Schrift auf mindestens 70 %.
    func testCategoryNamesFitTheirTiles() {
        for code in MRLanguage.codes where !code.isEmpty {
            UserDefaults.standard.set(code, forKey: MRLanguage.key)
            for category in Category.spending + [.income] {
                for word in category.title.split(separator: " ") {
                    let small = (String(word) as NSString).size(withAttributes: [.font: MRFace.text.ui(15)]).width
                    XCTAssertLessThanOrEqual(small * 0.7, PadTiles.width(columns: 3, inner: 327, gap: 8) - 16, "\(code): \(word)")
                }
                let large = (category.title as NSString).size(withAttributes: [.font: MRFace.text.ui(26)]).width
                if !category.title.contains(" ") {
                    XCTAssertLessThanOrEqual(large * 0.7, PadTiles.width(columns: 2, inner: 327, gap: 8) - 16, "\(code): \(category.title)")
                }
            }
            XCTAssertTrue(T("pad.tapToSave", "7").contains("7"), code)
            XCTAssertNotEqual(T("pad.more"), Category.other.title, code)
        }
    }

    /// „Notiz“ antippen: Die Buchstaben-Tastatur kommt von selbst und bleibt (N3).
    func testNoteOpensItsKeyboard() async throws {
        let values = UserDefaults.standard
        values.set("Geburtstag", forKey: "shotNote")
        defer { values.removeObject(forKey: "shotNote") }
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = UIHostingController(rootView: EntryPadView(onSaved: { _ in }).environment(store(d(2026, 12, 24))))
        window.makeKeyAndVisible()
        defer { window.isHidden = true }
        func isTyping(_ view: UIView) -> Bool { (view is UITextField && view.isFirstResponder) || view.subviews.contains { isTyping($0) } }
        var found = false
        for _ in 0..<60 where !found {
            try await Task.sleep(nanoseconds: 250_000_000)
            found = isTyping(window)
        }
        XCTAssertTrue(found, "Das Notizfeld hat die Tastatur nicht bekommen")
        try await Task.sleep(nanoseconds: 1_000_000_000)
        XCTAssertTrue(isTyping(window), "Das Notizfeld hat die Tastatur wieder verloren")
        window.endEditing(true)
    }

    func testComparisonDrawsBothMonthsAtOnce() throws {
        let s = store(d(2026, 12, 14))
        s.add([Entry(amount: 100, category: .groceries, date: d(2026, 11, 10)), Entry(amount: 60, category: .groceries, date: d(2026, 11, 25)),
               Entry(amount: 80, category: .groceries, date: d(2026, 12, 3)), Entry(amount: 95, category: .leisure, date: d(2026, 12, 12))])
        let size = CGSize(width: 393, height: 156)
        let c = s.comparison(s.currentMonth)
        let both = try picture(ComparisonChart(comparison: c, currency: "EUR"), size)
        let mark = Int(CompareGeometry(curve: c.curve, size: size, label: .zero).x(14))
        for x in 1..<mark { XCTAssertFalse(both.rows(x, [violet]).isEmpty, "Spalte \(x)") }
        // Weit über der Nulllinie, die fast dieselbe Farbe hat.
        for x in (mark + 80)..<350 { XCTAssertTrue(both.rows(x, [grey]).contains { $0 < 120 }, "Spalte \(x)") }
        // Ohne Vormonat nur eine Linie.
        let alone = s.comparison(s.currentMonth.shifted(by: -1))
        XCTAssertFalse(alone.hasBefore)
        let one = try picture(ComparisonChart(comparison: alone, currency: "EUR"), size)
        for x in 1..<350 { XCTAssertFalse(one.rows(x, [violet]).isEmpty, "Spalte \(x)") }
        // Unter der steigenden Linie, wo der Vormonat läge, ist bis zur Nulllinie nichts gezeichnet.
        for x in 250..<350 { XCTAssertTrue(one.rows(x, [grey, 0x20232E]).filter { $0 > 100 }.allSatisfy { $0 > 142 }, "Spalte \(x)") }
    }

    /// Bild 50: 60,60 € am 2. Dezember gegen 44,10 €. Der Betrag steht über dem Punkt, bündig mit ihm.
    func testEarlyInTheMonthTheDifferenceStandsAboveThePoint() {
        let before: [Decimal] = [44, 44, 44, 44, 105, 105, 142, 142, 142, 170, 170, 250, 250, 250, 308, 308, 349, 349, 373, 373, 413, 413, 413, 413, 413, 447, 447, 447, 447, 447]
        let curve = MonthComparison.Curve(now: [38, 61], before: before, days: 31, mark: 2)
        let g = CompareGeometry(curve: curve, size: CGSize(width: 393, height: 156), label: CGSize(width: 56, height: 20))
        XCTAssertEqual(g.place, .aboveRight)
        XCTAssertEqual(g.labelCenter.x - 28, g.nowEnd.x - 7, accuracy: 0.01)
        XCTAssertLessThan(g.labelCenter.y + 10, g.nowEnd.y - 14)
    }

    /// Vergleich je Kategorie: zwei dünne Striche in den Farben der Linien, ohne Vormonat nur einer.
    func testCategoryRowsDrawBothMonths() throws {
        func row(_ now: Decimal, _ before: Decimal) throws -> Picture {
            let view = ComparisonRow(row: MonthComparison.Row(category: .groceries, now: now, before: before), top: 100, currency: "EUR", hasBefore: true, isRunning: true)
            return try picture(view, CGSize(width: 300, height: 70))
        }
        let both = try row(100, 50)
        XCTAssertTrue((3...5).contains(both.rows(250, [violet]).count))
        XCTAssertTrue((3...5).contains(both.rows(140, [grey]).count))
        XCTAssertTrue(both.rows(200, [grey]).isEmpty, "Der Vormonat ist halb so lang")
        XCTAssertLessThan(try XCTUnwrap(both.rows(140, [violet]).last), try XCTUnwrap(both.rows(140, [grey]).first))
        XCTAssertTrue(try row(100, 0).rows(140, [grey]).isEmpty)
        XCTAssertTrue(try row(0, 50).rows(140, [violet]).isEmpty)
    }

    /// Beträge verborgen: Die drei Punkte stehen ab 26 auf der Mitte der Ziffern, die Zeile ist genau so hoch wie mit Betrag.
    func testHiddenAmountKeepsItsPlace() throws {
        let values = UserDefaults.standard
        let old = values.object(forKey: MRPrivacy.hideKey)
        defer { values.set(old, forKey: MRPrivacy.hideKey) }
        // Breite des Textes auf diesem iPhone: Die Zahl richtet sich nach ihr. In einem schmaleren Bild stünde eine lange Zahl über
        // und das Ganze rückte nach links.
        let size = CGSize(width: MRGrid.inner, height: 100), ink: UInt32 = 0x20232E
        for amount in [dec("874.32"), dec("1234567.89")] {
            values.set(false, forKey: MRPrivacy.hideKey)
            let shown = BigAmount(amount, currency: "EUR")
            values.set(true, forKey: MRPrivacy.hideKey)
            let hidden = BigAmount(amount, currency: "EUR")
            XCTAssertEqual(try height(shown), try height(hidden))
            let a = try picture(shown, size), b = try picture(hidden, size)
            let digits = (3..<150).flatMap { a.rows($0, [ink]) }, dots = (0..<Int(size.width)).filter { !b.rows($0, [ink]).isEmpty }
            XCTAssertEqual(Double(try XCTUnwrap(dots.first)), 2, accuracy: 1)
            XCTAssertLessThan(try XCTUnwrap(dots.last), 66, "Nur drei Punkte, kein Währungszeichen")
            let rows = b.rows(8, [ink])
            let middle = Double(try XCTUnwrap(rows.first) + XCTUnwrap(rows.last)) / 2
            // Das Komma reicht unter die Ziffern: Gemessen wird an ihrer Oberkante und halben Höhe.
            let digit = BigNumber(amount.plain, type: .big, symbol: "€", typeSize: .large, width: MRGrid.inner).size
            XCTAssertEqual(middle, Double(try XCTUnwrap(digits.min())) + Double(MRFace.light.ui(digit).capHeight) / 2, accuracy: 2)
        }
    }

    private func height(_ view: some View) throws -> Int { try XCTUnwrap(ImageRenderer(content: view.frame(width: MRGrid.inner)).cgImage).height }

    /// Die Einrichtung zeigt schon Gespeichertes von Anfang an und bietet Eingetragenes nicht noch einmal an.
    func testSetupStartsWithWhatIsStored() {
        let s = store(d(2026, 12, 14))
        XCTAssertEqual(SetupRow.missing(in: s).count, FixedSuggestion.onboarding.count)
        s.upsertFixed(FixedCost(name: FixedSuggestion.rent.title, amount: 780, category: .housing, firstDue: d(2026, 12, 1)))
        let rows = SetupRow.missing(in: s)
        XCTAssertEqual(rows.count, FixedSuggestion.onboarding.count - 1)
        XCTAssertFalse(rows.contains { $0.suggestion == .rent })
    }

    // MARK: Schon abgezogen, im Minus, im Jahr

    /// „schon abgezogen“: Was unter „Demnächst“ steht, ändert den Rest beim Abhaken nicht mehr.
    func testComingCostsAreAlreadyDeducted() {
        let s = store(d(2026, 12, 24))
        s.setMonthlyIncome(2000)
        s.upsertFixed(FixedCost(name: "Handy", amount: 15, category: .phone, firstDue: d(2026, 12, 27)))
        XCTAssertEqual(s.summary().rest, 1985)
        XCTAssertEqual(s.ramp().start, 1985)
        s.bookFixed(s.fixedDues()[0])
        XCTAssertEqual(s.summary().rest, 1985)
    }

    func testMinusSaysWhatIsMissing() {
        let s = store(d(2026, 12, 24))
        s.setMonthlyIncome(100)
        s.add(Entry(amount: dec("385.68"), category: .other, date: d(2026, 12, 5)))
        for code in MRLanguage.codes where !code.isEmpty {
            UserDefaults.standard.set(code, forKey: MRLanguage.key)
            for day in [24, 31] {
                s.now = { self.d(2026, 12, day) }
                let text = MonthView.minusText(s.summary(), "EUR")
                XCTAssertTrue(text.contains(dec("285.68").money("EUR")), "\(code): \(text)")
                XCTAssertFalse(text.contains("%"), text)
            }
        }
        UserDefaults.standard.set("de", forKey: MRLanguage.key)
        s.now = { self.d(2026, 12, 24) }
        XCTAssertEqual(MonthView.minusText(s.summary(), "EUR"), "Noch 8 Tage. Für null fehlen " + dec("285.68").money("EUR") + ".")
    }

    /// „im Jahr“ zählt nur, was noch läuft (K4).
    func testEndedContractsCostNothingPerYear() {
        let s = store(d(2026, 12, 14))
        s.upsertFixed(FixedCost(name: "Handy", amount: 15, category: .phone, firstDue: d(2026, 1, 20)))
        s.upsertFixed(FixedCost(name: "Haftpflicht", amount: 60, category: .insurance, rhythm: .yearly, firstDue: d(2027, 4, 1)))
        XCTAssertEqual(s.fixedPerYear, 240)
        s.upsertFixed(FixedCost(name: "Fitness", amount: 30, category: .leisure, firstDue: d(2026, 1, 10), contractEnd: d(2026, 11, 30), renews: false))
        XCTAssertEqual(s.fixedPerYear, 240)
        s.setMonthlyIncome(2000)
        XCTAssertEqual(s.fixedPerYear, 240)
    }

    // MARK: Wirkung in Worten

    /// „8 Tage je 2,93 € weniger“ ist genau der Unterschied der beiden angezeigten Tagesbeträge.
    func testChangePerDayFitsTheShownAmounts() throws {
        UserDefaults.standard.set("de", forKey: MRLanguage.key)
        let s = store(d(2026, 12, 24))
        s.setMonthlyIncome(dec("874.32"))
        let now = s.summary()
        XCTAssertEqual(AfterLine.change(now, s.summary(adding: dec("23.40")), "EUR"), "8 Tage je " + dec("2.93").money("EUR") + " weniger")
        XCTAssertEqual(AfterLine.change(now, s.summary(adding: 80, income: true), "EUR"), "8 Tage je " + Decimal(10).money("EUR") + " mehr")
        XCTAssertNil(AfterLine.change(now, now, "EUR"))
        XCTAssertNil(AfterLine.change(now, s.summary(adding: 900), "EUR"), "Im Minus gibt es keinen Tagesbetrag")
        for cents in stride(from: 1, through: 87_000, by: 389) {
            let then = s.summary(adding: Decimal(cents) / 100)
            // Gerundet wird wie in der Anzeige.
            XCTAssertEqual(Decimal.parse(then.perDay.money("EUR")), then.perDay.asShown, "\(cents)")
            let difference = now.perDay.asShown - then.perDay.asShown
            let text = AfterLine.change(now, then, "EUR")
            if difference == 0 { XCTAssertNil(text) } else { XCTAssertEqual(text, "8 Tage je " + difference.money("EUR") + " weniger", "\(cents)") }
        }
        s.now = { self.d(2026, 12, 31) }
        XCTAssertEqual(AfterLine.change(s.summary(), s.summary(adding: 5), "EUR"), "heute ist der letzte Tag")
    }

    /// Ins Minus getippt: Der Punkt liegt klar unter der Nulllinie, der alte Stand darüber.
    func testTypingIntoTheRedIsClearlyBelowZero() {
        for height in [86.0, 152.0] {
            for after in [-0.5, -25.68, -120, -5000] {
                let l = SpendPreview.levels(before: 874.32, after: after, height: height)
                XCTAssertGreaterThanOrEqual(l.new - l.zero, SpendPreview.minusDepth - 0.001, "\(after)")
                XCTAssertEqual(l.new, height, accuracy: 0.001)
                XCTAssertEqual(l.old, 0, accuracy: 0.001)
            }
        }
        // Kleines iPhone: Die Kurve ist niedriger, unter null bleibt Platz für die Beschriftung.
        let small = SpendPreview.levels(before: 874.32, after: -0.5, height: 46)
        XCTAssertGreaterThanOrEqual(small.new - small.zero, 20)
        // Großes Minus: wahrer Maßstab auf beiden Seiten.
        XCTAssertEqual(SpendPreview.levels(before: 100, after: -100, height: 152).zero, 76, accuracy: 0.001)
        // Schon vorher im Minus.
        let deeper = SpendPreview.levels(before: -50, after: -80, height: 152)
        XCTAssertLessThan(deeper.old, deeper.new)
        XCTAssertGreaterThan(deeper.old, deeper.zero)
    }

    // MARK: Töpfe

    /// Rechts steht in jeder Zeile dasselbe: ein Wort und wie weit der Topf vom Leersein weg ist. Überzogen ist das der Überzug,
    /// nie die Summe der Ausgaben; die steht klein darunter.
    func testOverspentPotShowsHowFarOver() {
        for code in MRLanguage.codes where !code.isEmpty {
            UserDefaults.standard.set(code, forKey: MRLanguage.key)
            let over = pot(20, dec("60.75")), fine = pot(60, 20)
            XCTAssertEqual(over.meaning.components(separatedBy: "%@").count, 2, code)
            XCTAssertEqual(fine.meaning.components(separatedBy: "%@").count, 2, code)
            XCTAssertNotEqual(over.meaning, fine.meaning, code)
            XCTAssertNotEqual(over.meaning.replacingOccurrences(of: "%@", with: "").trimmed, "", code)
            XCTAssertTrue(over.status("EUR").contains(dec("60.75").money("EUR")), code)
        }
        UserDefaults.standard.set("de", forKey: MRLanguage.key)
        XCTAssertEqual(T("pots.overBy", Decimal(29).money("EUR")), "zu viel " + Decimal(29).money("EUR"))
        XCTAssertEqual(pot(60, 89).status("EUR"), Decimal(89).money("EUR") + " ausgegeben")
        XCTAssertEqual(pot(60, 89).rest("EUR"), Decimal(29).money("EUR") + " zu viel")
        XCTAssertEqual(pot(60, 20).rest("EUR"), "noch " + Decimal(40).money("EUR"))
    }

    /// Überzogen ist der ganze Balken das Ausgegebene: grau bis zur Grenze des Topfs, eine Lücke, rot bis zum rechten Rand. Auch ein Cent
    /// zu viel ist zu sehen, nirgends bleibt ein leerer Rest.
    func testOverspentBarIsDrawn() throws {
        // Topf, ausgegeben, erste rote Spalte bei 300 Breite.
        let cases: [(Decimal, Decimal, Int)] = [(60, dec("60.01"), 292), (60, 89, 202), (20, dec("60.75"), 99), (50, 150, 100), (1, 900, 10), (0, 5, 0)]
        for (limit, spent, start) in cases {
            let level = pot(limit, spent)
            let p = try picture(PotBar(filled: level.filled, over: level.overShare, isTight: level.isTight), CGSize(width: 300, height: 24))
            for x in max(5, start + 1)..<295 { XCTAssertTrue((9...11).contains(p.rows(x, [red]).count), "\(spent), Spalte \(x)") }
            for x in 5..<max(5, start - 3) { XCTAssertTrue((9...11).contains(p.rows(x, [grey]).count), "\(spent), Spalte \(x)") }
            for x in 0..<max(0, start - 1) { XCTAssertTrue(p.rows(x, [red]).isEmpty, "\(spent), Spalte \(x)") }
            if start > 0 { XCTAssertTrue(p.rows(start - 1, [red, grey]).count < 9, "Lücke bei \(spent)") }
            XCTAssertFalse(p.rows(299, [red]).isEmpty, "Rot bis zum rechten Rand")
            for x in 0..<300 { XCTAssertTrue(p.rows(x, [violet]).isEmpty, "\(spent), Spalte \(x)") }
        }
        XCTAssertEqual(pot(60, 89).overShare, 29.0 / 89, accuracy: 0.001)
        XCTAssertEqual(pot(50, 150).overShare, 2.0 / 3, accuracy: 0.001)
        XCTAssertEqual(pot(0, 5).overShare, 1)
        for width in [CGFloat(327), 345, 392] {
            XCTAssertEqual(PotBar.right(pot(60, dec("60.01")).overShare, width: width), 8)
            XCTAssertEqual(PotBar.right(pot(60, 89).overShare, width: width), width * 29 / 89, accuracy: 0.01)
            XCTAssertEqual(PotBar.right(1, width: width), width)
        }
        XCTAssertEqual(pot(60, 60).overShare, 0)
    }

    /// Grau heißt in jedem Topf „ausgegeben“ und steht links, was noch da ist steht rechts, auch beim ersten und beim letzten Cent.
    /// Nichts ausgegeben: ganz violett; genau aufgebraucht: ganz grau.
    func testBarShowsSpentOnTheLeftAndTheRestOnTheRight() throws {
        let warn: UInt32 = 0xA85A00
        // Topf, ausgegeben, erste Spalte des Rests bei 300 Breite.
        let cases: [(Decimal, Decimal, Int)] = [(420, dec("243.75"), 174), (50, dec("11.35"), 68), (25, 22, 264), (60, 0, 0), (60, dec("0.01"), 10),
                                                (60, dec("59.99"), 292), (60, 60, 300)]
        for (limit, spent, start) in cases {
            let level = pot(limit, spent)
            let color = level.isTight ? warn : violet
            let p = try picture(PotBar(filled: level.filled, over: level.overShare, isTight: level.isTight), CGSize(width: 300, height: 24))
            for x in 5..<295 {
                if x > start + 1 {
                    XCTAssertTrue((9...11).contains(p.rows(x, [color]).count), "\(spent), Spalte \(x)")
                    XCTAssertTrue(p.rows(x, [grey]).isEmpty, "\(spent), Spalte \(x)")
                } else if x < start - 3 || start == 300 {
                    XCTAssertTrue((9...11).contains(p.rows(x, [grey]).count), "\(spent), Spalte \(x)")
                    XCTAssertTrue(p.rows(x, [color]).isEmpty, "\(spent), Spalte \(x)")
                }
                XCTAssertTrue(p.rows(x, [red]).isEmpty, "\(spent), Spalte \(x)")
            }
        }
        for width in [CGFloat(327), 345, 392] {
            XCTAssertEqual(PotBar.right(pot(50, dec("11.35")).filled, width: width), width * 0.773, accuracy: 0.01)
            XCTAssertEqual(PotBar.right(pot(60, 60).filled, width: width), 0)
            XCTAssertEqual(PotBar.right(pot(60, 0).filled, width: width), width)
            XCTAssertEqual(PotBar.right(pot(60, dec("0.01")).filled, width: width), width - 10)
            XCTAssertEqual(PotBar.right(pot(60, dec("59.99")).filled, width: width), 8)
        }
    }

    /// Grau hebt sich vom Seitengrund ab, und kleine rote Schrift ist auch auf den Feldern gut zu lesen (K1).
    func testGreyAndRedStandOut() {
        for style in [UIUserInterfaceStyle.light, .dark] {
            XCTAssertGreaterThanOrEqual(contrast(MR.bar, MR.bg, style), 1.55)
            for ground in [MR.bg, MR.tint, MR.overTint, MR.surf] { XCTAssertGreaterThanOrEqual(contrast(MR.over, ground, style), 4.5) }
        }
    }

    private func contrast(_ first: Color, _ second: Color, _ style: UIUserInterfaceStyle) -> Double {
        func light(_ color: Color) -> Double {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0
            UIColor(color).resolvedColor(with: UITraitCollection(userInterfaceStyle: style)).getRed(&r, green: &g, blue: &b, alpha: nil)
            func linear(_ value: CGFloat) -> Double {
                let v = Double(value)
                return v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
        }
        let a = light(first), b = light(second)
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }

    // MARK: Ein gewählter Tag

    /// Unter der Linie stehen genau die Buchungen, aus denen der genannte Betrag besteht: an jedem Tag, mit Einnahmen, Vorgebuchtem,
    /// bezahlten Fixkosten und eigenem Monatsbeginn.
    func testDayListAddsUpToTheNamedAmount() {
        for startDay in [1, 25] {
            let s = store(d(2026, 12, 24))
            s.setMonthStartDay(startDay)
            s.setMonthlyIncome(2000)
            s.upsertFixed(FixedCost(name: "Internet", amount: 35, category: .phone, firstDue: d(2026, 9, 3)))
            s.upsertFixed(FixedCost(name: "Handy", amount: 15, category: .phone, firstDue: d(2026, 9, 27)))
            for due in s.fixedDues() where due.due < s.today { s.bookFixed(due) }
            s.add([Entry(amount: 89, category: .household, date: d(2026, 12, 11, 9)), Entry(amount: dec("53.45"), category: .groceries, date: d(2026, 12, 11, 23)),
                   Entry(amount: 20, category: .leisure, date: d(2026, 12, 14)), Entry(amount: 20, isIncome: true, category: .income, date: d(2026, 12, 14)),
                   Entry(amount: 7, category: .leisure, date: d(2026, 12, 24)), Entry(amount: 9, category: .leisure, date: d(2026, 12, 24, 23)),
                   Entry(amount: 12, category: .leisure, date: d(2026, 11, 20))])
            let month = s.currentMonth, ramp = s.ramp()
            var count = 0
            for index in 0...ramp.todayIndex {
                let list = s.entries(at: index, of: ramp, in: month)
                let before = index == 0 ? ramp.start : ramp.rest[index - 1]
                XCTAssertEqual(list.reduce(Decimal(0)) { $0 + $1.signed }, ramp.rest[index] - before, "\(startDay), \(index)")
                count += list.count
            }
            XCTAssertEqual(count, 6, "Jede Buchung des Monats steht an genau einem Tag")
            let eleventh = ramp.slot(of: d(2026, 12, 11))
            XCTAssertEqual(ramp.day(eleventh).map { cal.component(.day, from: $0) }, 11)
            XCTAssertEqual(s.entries(at: eleventh, of: ramp, in: month).map(\.amount), [dec("53.45"), 89])
            // Ausgabe und Einnahme heben sich auf: Es war trotzdem etwas.
            XCTAssertEqual(s.entries(at: ramp.slot(of: d(2026, 12, 14)), of: ramp, in: month).count, 2)
            // Am 3. war nur die bezahlte Abbuchung, am 5. gar nichts.
            func notes(_ day: Int) -> [String]? {
                DayStory.make(ramp.slot(of: d(2026, 12, day)), of: ramp, in: month, entries: s.entries, fixed: s.fixed)?.notes
            }
            XCTAssertTrue(s.entries(at: ramp.slot(of: d(2026, 12, 3)), of: ramp, in: month).isEmpty)
            XCTAssertEqual(notes(3), ["month.dayFixed"])
            XCTAssertEqual(notes(5), ["month.dayNone"])
        }
        // Vorgebuchtes zählt schon heute, am letzten Tag des Monats ebenso.
        let s = store(d(2026, 12, 24))
        s.setMonthlyIncome(2000)
        s.add(Entry(amount: 30, category: .leisure, date: d(2026, 12, 28)))
        XCTAssertEqual(s.entries(at: 23, of: s.ramp(), in: s.currentMonth).count, 1)
        s.now = { self.d(2026, 12, 31) }
        XCTAssertEqual(s.entries(at: 27, of: s.ramp(), in: s.currentMonth).count, 1)
        XCTAssertTrue(s.entries(at: 30, of: s.ramp(), in: s.currentMonth).isEmpty)
    }

    /// Senkrecht gerollt ändert den Tag nie, auch nicht, wenn schon einer gewählt ist oder der Finger danach zur Seite rutscht (K2).
    func testScrollingOverTheLineLeavesTheDay() {
        let start = CGPoint(x: 100, y: 80)
        let down = RampDrag.next(nil, start: start, translation: CGSize(width: 5, height: -14))
        XCTAssertFalse(down.isSideways)
        XCTAssertFalse(RampDrag.next(down, start: start, translation: CGSize(width: 90, height: -20)).isSideways)
        let side = RampDrag.next(nil, start: start, translation: CGSize(width: -14, height: 6))
        XCTAssertTrue(side.isSideways)
        XCTAssertTrue(RampDrag.next(side, start: start, translation: CGSize(width: -20, height: 70)).isSideways)
        // Der nächste Zug entscheidet neu, auch wenn der letzte vom Rollen abgebrochen wurde.
        XCTAssertTrue(RampDrag.next(down, start: CGPoint(x: 101, y: 80), translation: CGSize(width: 15, height: 2)).isSideways)
    }

    /// Nur der gewählte Tag ist ein voller Punkt, heute wird zum Ring.
    func testPickedDayAndTodayLookDifferent() throws {
        let s = store(d(2026, 12, 24))
        s.setMonthlyIncome(900)
        s.add(Entry(amount: 300, category: .other, date: d(2026, 12, 5)))
        let g = geometry(s), size = CGSize(width: 393, height: 176)
        for pick in [10, 27] {
            let p = try picture(RampView(ramp: s.ramp(), picked: .constant(pick), zeroText: "", valueText: { _ in "" }), size)
            let ring = p.rows(Int(g.now.x), [violet]), dot = p.rows(Int(g.point(pick).x), [violet])
            XCTAssertTrue((3...7).contains(ring.count), "\(pick): \(ring)")
            XCTAssertGreaterThanOrEqual(dot.count, 12, "\(pick)")
            XCTAssertTrue(p.rows(Int(g.now.x), [0xFFFFFF]).contains(Int(g.now.y)), "Innen hell")
        }
        // Nur gestern liegt so nah, dass ein heller Rand beide trennen muss.
        XCTAssertTrue(g.touchesToday(22))
        for index in Array(0..<22) + Array(24...31) { XCTAssertFalse(g.touchesToday(index), "\(index)") }
    }

    /// Das graue „Heute“ steht unter seinem Ring und nie näher als 8 am gewählten Tag; wo das nicht geht, entfällt es.
    func testTodayIsNamedBesideThePickedDay() {
        for width in [CGFloat(375), 393, 402] {
            for (label, other) in [(CGFloat(36), CGFloat(48)), (62, 82)] {
                for now in 0..<30 {
                    let point = 24 + (width - 48) * CGFloat(now) / 31
                    for pick in 0...31 where pick != now {
                        let picked = 24 + (width - 48) * (CGFloat(pick) + (pick < now ? 0.5 : 0)) / 31
                        guard let x = RampAxisLayout.asideX(width: width, point: point, label: label, picked: picked, pickedLabel: other) else { continue }
                        let beside = RampAxisLayout.todayX(width: width, point: picked, label: other)
                        XCTAssertGreaterThanOrEqual(abs(x - beside), (label + other) / 2 + 8 - 0.001)
                        XCTAssertLessThanOrEqual(abs(x - point), label / 2 + 0.001)
                        XCTAssertGreaterThanOrEqual(x - label / 2, 23.999)
                        XCTAssertLessThanOrEqual(x + label / 2, width - 23.999)
                    }
                }
            }
        }
        // 24. Dezember: neben dem 11., dem 27. und dem 29. steht es da, neben dem 25. ist kein Platz.
        let point = CGFloat(280)
        func aside(_ day: CGFloat) -> CGFloat? { RampAxisLayout.asideX(width: 393, point: point, label: 36, picked: 24 + 345 * day / 31, pickedLabel: 48) }
        XCTAssertEqual(aside(10.5), point)
        XCTAssertNotNil(aside(27))
        XCTAssertEqual(aside(29), point)
        XCTAssertNil(aside(25))
    }

    /// Das Einkommensfeld selbst: Jede Eingabe wird gruppiert, die Marke bleibt an ihrer Ziffer, gemerkt wird der Betrag ohne Punkte.
    func testIncomeFieldGroupsAndKeepsTheCaret() throws {
        final class Box: @unchecked Sendable {
            var raw = "1234567"
            var isTyping = false
        }
        let box = Box()
        func entry(_ size: CGFloat) -> MRAmountEntry {
            MRAmountEntry(label: "Geld", identifier: "income", raw: Binding(get: { box.raw }, set: { box.raw = $0 }),
                          isTyping: Binding(get: { box.isTyping }, set: { box.isTyping = $0 }), size: size, typing: AmountTyping(locale: Locale(identifier: "de_DE")))
        }
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        let page = UIViewController()
        window.rootViewController = page
        window.makeKeyAndVisible()
        defer { window.isHidden = true }
        let field = UITextField(frame: CGRect(x: 24, y: 200, width: 300, height: 60)), coordinator = entry(44).makeCoordinator()
        field.delegate = coordinator
        page.view.addSubview(field)
        coordinator.refresh(field)
        XCTAssertTrue(field.becomeFirstResponder())
        XCTAssertTrue(box.isTyping)
        func caret() -> Int { field.selectedTextRange.map { field.offset(from: field.beginningOfDocument, to: $0.start) } ?? -1 }
        func move(_ place: Int) {
            guard let position = field.position(from: field.beginningOfDocument, offset: place) else { return XCTFail("\(place)") }
            field.selectedTextRange = field.textRange(from: position, to: position)
        }
        /// Wie die Tastatur: an der Marke, beim Löschen das Zeichen davor.
        func put(_ text: String) {
            let length = text.isEmpty ? 1 : 0
            XCTAssertFalse(coordinator.textField(field, shouldChangeCharactersIn: NSRange(location: caret() - length, length: length), replacementString: text))
        }
        XCTAssertEqual(field.text, "1.234.567")
        move(5)
        put("")
        XCTAssertEqual(field.text, "123.567")
        XCTAssertEqual(caret(), 3)
        put("9")
        XCTAssertEqual(field.text, "1.239.567")
        XCTAssertEqual(caret(), 5)
        XCTAssertEqual(box.raw, "1239567")
        // Die Zahl wird kleiner gezeichnet: Die Marke bleibt.
        coordinator.entry = entry(30)
        coordinator.refresh(field)
        XCTAssertEqual(caret(), 5)
        XCTAssertEqual(field.font?.pointSize, 30)
        move(9)
        put(",")
        put("5")
        XCTAssertEqual(field.text, "1.239.567,5")
        XCTAssertEqual(caret(), 11)
        XCTAssertEqual(AmountInput(typed: box.raw).value, dec("1239567.5"))
        put("Miete")
        XCTAssertEqual(field.text, "1.239.567,5")
        box.raw = ""
        coordinator.refresh(field)
        XCTAssertEqual(field.text, "")
        box.isTyping = false
        coordinator.follow(field)
        XCTAssertFalse(field.isFirstResponder)
    }

    /// „Demnächst“ trägt vor dem Tag denselben gefüllten Punkt wie die Linie, andere Zeilen nicht.
    func testComingRowCarriesTheDotOfTheLine() throws {
        let size = CGSize(width: 300, height: 70)
        let marked = try picture(BookingRow(title: "Handyvertrag", detail: "So. 27. Dez.", amount: "15,00 €", marked: true), size)
        let plain = try picture(BookingRow(title: "Handyvertrag", detail: "So. 27. Dez.", amount: "15,00 €"), size)
        XCTAssertTrue((6...10).contains(marked.rows(4, [violet]).count))
        for x in 0..<300 { XCTAssertTrue(plain.rows(x, [violet]).isEmpty, "Spalte \(x)") }
    }

    /// „Zurück zu heute“ passt in jeder Sprache neben den Tag, auch auf dem kleinen iPhone: Die große Zahl rückt beim Antippen nicht.
    func testWayBackFitsBesideTheDay() {
        func width(_ text: String, _ size: CGFloat) -> CGFloat { (text as NSString).size(withAttributes: [.font: MRFace.text.ui(size)]).width }
        for code in MRLanguage.codes where !code.isEmpty {
            UserDefaults.standard.set(code, forKey: MRLanguage.key)
            for key in ["month.back", "month.dayNone", "month.dayFixed", "month.dayNoDue"] { XCTAssertNotEqual(T(key), key, code) }
            for title in ["month.planOn", "month.restOn"] {
                XCTAssertLessThanOrEqual(width(T(title, d(2026, 12, 27).dayShort), 16) + 8 + width(T("month.back"), 15), 327, "\(code): \(title)")
            }
        }
    }

    /// Wird ein Topf knapp, hat sein Balken dieselbe Warnfarbe wie die Worte, und sie ist hell und dunkel gut zu lesen.
    func testTightPotHasItsOwnColour() throws {
        let warn: UInt32 = 0xA85A00
        let tight = pot(25, 22, left: 8)
        let p = try picture(PotBar(filled: tight.filled, over: tight.overShare, isTight: tight.isTight), CGSize(width: 300, height: 24))
        for x in 270..<294 { XCTAssertTrue((9...11).contains(p.rows(x, [warn]).count), "Spalte \(x)") }
        for x in 0..<300 { XCTAssertTrue(p.rows(x, [violet, red]).isEmpty, "Spalte \(x)") }
        for style in [UIUserInterfaceStyle.light, .dark] { XCTAssertGreaterThanOrEqual(contrast(MR.warn, MR.bg, style), 4.5) }
    }

    /// Überzogene Töpfe stehen oben, sonst bleibt die Reihenfolge, wie sie angelegt ist.
    func testOverspentPotsComeFirst() {
        let s = store(d(2026, 12, 14))
        for category in [Category.groceries, .eating_out, .household, .leisure] { s.setPot(category, limit: 50) }
        XCTAssertEqual(s.potsOverFirst.map(\.category), [.groceries, .eating_out, .household, .leisure])
        s.add([Entry(amount: 60, category: .household, date: d(2026, 12, 3)), Entry(amount: 50, category: .eating_out, date: d(2026, 12, 3))])
        XCTAssertEqual(s.potsOverFirst.map(\.category), [.household, .groceries, .eating_out, .leisure], "Genau aufgebraucht ist nicht überzogen")
        s.add(Entry(amount: 70, category: .leisure, date: d(2026, 12, 4)))
        XCTAssertEqual(s.potsOverFirst.map(\.category), [.household, .leisure, .groceries, .eating_out])
        XCTAssertEqual(s.pots.map(\.category), [.groceries, .eating_out, .household, .leisure])
    }

    private func pot(_ limit: Decimal, _ spent: Decimal, left: Int = 16, of days: Int = 31) -> PotLevel {
        PotLevel(limit: limit, spent: spent, daysLeft: left, monthDays: days)
    }

    /// Der Anteil, der noch da ist: alles am Anfang, nichts, wenn der Topf leer ist; gezeichnet siehe `testBarShowsSpentOnTheLeftAndTheRestOnTheRight`.
    /// Gewarnt wird erst, wenn je Tag weniger als drei Viertel des geplanten Tagesbetrags bleiben.
    func testPotWarnsOnlyWhenFasterThanTheMonth() {
        let calm = pot(310, 100)
        XCTAssertFalse(calm.isTight)
        XCTAssertEqual(calm.filled, 210.0 / 310, accuracy: 0.001)
        XCTAssertEqual(calm.perDay.cents, dec("13.13"))
        // Geplant sind 10 am Tag, bei 16 Resttagen liegt die Grenze bei 120 Rest.
        XCTAssertFalse(pot(310, 190).isTight, "Genau drei Viertel reichen noch")
        XCTAssertTrue(pot(310, dec("190.01")).isTight)
        XCTAssertTrue(pot(300, 200).isTight)
        let over = pot(100, 130)
        XCTAssertTrue(over.isOver)
        XCTAssertFalse(over.isTight)
        XCTAssertEqual(over.filled, 0)
        XCTAssertEqual(over.remaining, -30)
        XCTAssertEqual(over.perDay, 0)
        XCTAssertEqual(pot(100, 100).filled, 0)
        XCTAssertFalse(pot(100, 100).isTight)
        XCTAssertEqual(pot(100, 0).filled, 1)
    }

    /// Tagesbetrag und Warnung rechnen mit denselben Resttagen (Fall aus dem Entwurf: 25 € im Topf, 3 € übrig, 24. Dezember).
    func testPotUsesOneNumberOfDays() {
        let s = store(d(2026, 12, 24))
        s.setPot(.leisure, limit: 25)
        s.add(Entry(amount: 22, category: .leisure, date: d(2026, 12, 2)))
        let level = s.level(s.pots[0])
        XCTAssertEqual(level.daysLeft, 8)
        XCTAssertEqual(level.daysLeft, s.summary().daysLeft)
        XCTAssertEqual(level.monthDays, 31)
        XCTAssertEqual(level.perDay.cents, dec("0.38"))
        XCTAssertTrue(level.isTight)
    }

    func testPotOnTheFirstAndLastDay() {
        let s = store(d(2026, 12, 1))
        s.setPot(.groceries, limit: 310)
        XCTAssertEqual(s.level(s.pots[0]).daysLeft, 31)
        XCTAssertFalse(s.level(s.pots[0]).isTight)
        // Am ersten Tag warnt ein Topf erst, wenn mehr als ein Viertel weg ist.
        s.add(Entry(amount: dec("77.50"), category: .groceries, date: d(2026, 12, 1)))
        XCTAssertFalse(s.level(s.pots[0]).isTight)
        s.add(Entry(amount: dec("0.01"), category: .groceries, date: d(2026, 12, 1)))
        XCTAssertTrue(s.level(s.pots[0]).isTight)
        // Am letzten Tag zählt nur heute: 7,50 € sind genau drei Viertel von 10 €.
        let end = store(d(2026, 12, 31))
        end.setPot(.groceries, limit: 310)
        end.add(Entry(amount: dec("302.50"), category: .groceries, date: d(2026, 12, 5)))
        XCTAssertEqual(end.level(end.pots[0]).daysLeft, 1)
        XCTAssertEqual(end.level(end.pots[0]).perDay, dec("7.50"))
        XCTAssertFalse(end.level(end.pots[0]).isTight)
        end.add(Entry(amount: dec("0.01"), category: .groceries, date: d(2026, 12, 6)))
        XCTAssertTrue(end.level(end.pots[0]).isTight)
    }

    func testPotWithoutBudgetAndOverspent() {
        let none = pot(0, 0)
        XCTAssertEqual(none.filled, 0)
        XCTAssertEqual(none.perDay, 0)
        XCTAssertFalse(none.isTight)
        XCTAssertFalse(none.isOver)
        let over = pot(0, 5)
        XCTAssertTrue(over.isOver)
        XCTAssertFalse(over.isTight)
        XCTAssertEqual(over.filled, 0)
        UserDefaults.standard.set("de", forKey: MRLanguage.key)
        XCTAssertEqual(pot(100, 100).status("EUR"), "aufgebraucht")
        XCTAssertEqual(pot(100, 101).status("EUR"), Decimal(101).money("EUR") + " ausgegeben")
        XCTAssertTrue(pot(25, 22, left: 8).spoken("Freizeit", "EUR").contains("wird knapp"))
        XCTAssertFalse(pot(25, 2, left: 8).spoken("Freizeit", "EUR").contains("wird knapp"))
    }

    /// Monat ab dem 15.: Am 20. Dezember bleiben 26 von 31 Tagen, gezählt wird nur, was seit dem 15. ausgegeben ist.
    func testPotWithTheMonthStartingOnTheFifteenth() {
        let s = store(d(2026, 12, 20))
        s.setMonthStartDay(15)
        s.setPot(.groceries, limit: 310)
        s.add([Entry(amount: 300, category: .groceries, date: d(2026, 12, 14)), Entry(amount: 115, category: .groceries, date: d(2026, 12, 16))])
        let level = s.level(s.pots[0])
        XCTAssertEqual(level.daysLeft, 26)
        XCTAssertEqual(level.monthDays, 31)
        XCTAssertEqual(level.remaining, 195)
        XCTAssertEqual(level.perDay, dec("7.50"))
        XCTAssertFalse(level.isTight)
        s.add(Entry(amount: 1, category: .groceries, date: d(2026, 12, 20)))
        XCTAssertTrue(s.level(s.pots[0]).isTight)
        // Letzter Tag dieses Monats ist der 14. Januar.
        s.now = { self.d(2027, 1, 14) }
        XCTAssertEqual(s.level(s.pots[0]).daysLeft, 1)
        s.now = { self.d(2027, 1, 15) }
        XCTAssertEqual(s.level(s.pots[0]).daysLeft, 31)
        XCTAssertEqual(s.level(s.pots[0]).remaining, 310)
    }

    /// Überzogen steht in Worten da, zum Lesen und zum Hören, in jeder Sprache: Die Farbe ist nie der einzige Hinweis.
    func testOverspentPotSaysSoInWords() {
        let over = pot(60, 89)
        let fine = pot(60, 20)
        for code in MRLanguage.codes where !code.isEmpty {
            UserDefaults.standard.set(code, forKey: MRLanguage.key)
            let spoken = over.spoken("X", "EUR")
            XCTAssertTrue(spoken.contains(Decimal(29).money("EUR")), spoken)
            XCTAssertNotEqual(T("pots.overBy"), "pots.overBy")
            XCTAssertTrue(T("pots.overBy", Decimal(29).money("EUR")).contains(Decimal(29).money("EUR")), code)
            XCTAssertNotEqual(T("pots.a11y.over"), T("pots.a11y"))
        }
        UserDefaults.standard.set("de", forKey: MRLanguage.key)
        XCTAssertTrue(over.spoken("Haushalt", "EUR").contains("überzogen"))
        XCTAssertFalse(fine.spoken("Haushalt", "EUR").contains("überzogen"))
    }

    /// Warnung und Tagesbetrag sagen an jedem Tag des Monats dasselbe: Gewarnt wird genau unter drei Vierteln des Plans.
    func testPotWarningAgreesWithTheAmountPerDay() {
        let s = store(d(2026, 12, 23))
        s.setPot(.groceries, limit: 420)
        let planned = 420.0 / 31
        for day in 1...31 {
            s.now = { self.d(2026, 12, day) }
            let days = s.level(s.pots[0]).daysLeft
            XCTAssertEqual(days, 32 - day)
            for spent in stride(from: 0, through: 420, by: 7) {
                let level = pot(420, Decimal(spent), left: days)
                XCTAssertEqual(level.isTight, level.remaining > 0 && level.perDay.double < planned * 0.75 - 0.000001, "Tag \(day), \(spent)")
            }
        }
    }

    /// Der Vergleich nennt den Unterschied in Worten.
    func testComparisonNamesTheDifferenceInWords() {
        UserDefaults.standard.set("de", forKey: MRLanguage.key)
        func words(_ now: Decimal, _ before: Decimal, isRunning: Bool = false) -> String {
            ComparisonRow.words(MonthComparison.Row(category: .groceries, now: now, before: before), "EUR", isRunning: isRunning)
        }
        XCTAssertEqual(words(20, 5), T("compare.rowMore", Decimal(15).money("EUR")))
        XCTAssertEqual(words(5, 20), T("compare.rowLess", Decimal(15).money("EUR")))
        XCTAssertEqual(words(5, 5), "gleich viel")
        XCTAssertEqual(words(5, 0), "im Vormonat nichts")
        // Im laufenden Monat reicht der Vergleich nur bis zum gleichen Tag: Danach kann noch etwas gebucht sein.
        XCTAssertEqual(words(5, 0, isRunning: true), "bis dahin nichts")
    }

    func testChangingAPotKeepsItsPlace() {
        let s = store(d(2026, 12, 14))
        s.setPot(.groceries, limit: 400)
        s.setPot(.leisure, limit: 50)
        s.setPot(.groceries, limit: 420)
        XCTAssertEqual(s.pots.map(\.category), [.groceries, .leisure])
        XCTAssertEqual(s.pots[0].limit, 420)
        s.setPot(.groceries, limit: nil)
        XCTAssertEqual(s.pots.map(\.category), [.leisure])
    }

    // MARK: Neuer Tag

    /// Nach Mitternacht zeichnen alle Seiten neu: `today` meldet die Änderung, der Monat springt mit.
    func testPagesRedrawOnANewDay() {
        let s = store(d(2026, 12, 31, 23))
        s.setMonthlyIncome(1000)
        XCTAssertEqual(s.summary().daysLeft, 1)
        let redraw = expectation(description: "neu zeichnen")
        withObservationTracking { _ = s.summary() } onChange: { redraw.fulfill() }
        let next = d(2027, 1, 1, 1)
        s.now = { next }
        s.refreshDay()
        wait(for: [redraw], timeout: 1)
        XCTAssertEqual(cal.component(.month, from: s.currentMonth.start), 1)
        XCTAssertEqual(s.summary().daysLeft, 31)
    }

    /// Fälligkeiten liegen mittags: In New York bleibt der 1. der 1. und rutscht nicht auf den Vortag.
    func testDueDayIsTheSameInAnotherTimeZone() {
        var berlin = Calendar(identifier: .gregorian)
        berlin.timeZone = TimeZone(identifier: "Europe/Berlin")!
        var newYork = berlin
        newYork.timeZone = TimeZone(identifier: "America/New_York")!
        let midnight = berlin.date(from: DateComponents(year: 2026, month: 12, day: 1))!
        let c = FixedCost(name: "Miete", amount: 1, category: .housing, firstDue: midnight).atNoon(calendar: berlin)
        XCTAssertEqual(newYork.component(.day, from: c.firstDue), 1)
        XCTAssertEqual(newYork.component(.month, from: c.firstDue), 12)
    }

    // MARK: Erinnerung an Kündigungsfristen (P4)

    private actor Center: NoticeCenter {
        var asked = 0
        var planned: [String: Date] = [:]
        var bodies: [String] = []
        let allowed: Bool
        init(allowed: Bool) { self.allowed = allowed }
        func isAuthorized() async -> Bool { allowed }
        func ask() async -> Bool {
            asked += 1
            return allowed
        }
        func schedule(id: String, at date: Date, title: String, body: String) async {
            planned[id] = date
            bodies.append(body)
        }
        func removePending(prefix: String) async {
            planned = planned.filter { !$0.key.hasPrefix(prefix) }
            bodies = []
        }
    }

    private func contract() -> FixedCost {
        FixedCost(name: "Handyvertrag", amount: 15, category: .phone, firstDue: d(2026, 1, 20), noticeMonths: 1, contractEnd: d(2027, 3, 1), renews: true)
    }

    func testContractWithNoticePlansThreeReminders() async {
        let s = store(d(2026, 12, 14))
        s.upsertFixed(contract())
        let center = Center(allowed: true)
        await NoticeReminders.askAndRefresh(s, center: center)
        let asked = await center.asked
        let dates = await center.planned.values.sorted()
        let bodies = await center.bodies
        XCTAssertEqual(asked, 1)
        XCTAssertEqual(dates, [d(2027, 1, 18, 9), d(2027, 1, 29, 9), d(2027, 2, 1, 9)])
        XCTAssertTrue(bodies[0].contains("Handyvertrag"))
        // Zweimal planen ersetzt, statt zu verdoppeln.
        await NoticeReminders.refresh(s, center: center)
        let again = await center.planned.count
        XCTAssertEqual(again, 3)
        // Gekündigt: keine Mitteilung mehr.
        s.markCancelled(s.fixed[0])
        await NoticeReminders.refresh(s, center: center)
        let after = await center.planned.count
        XCTAssertEqual(after, 0)
    }

    func testRemindersRespectSwitchPermissionAndLock() async {
        let s = store(d(2026, 12, 14))
        s.upsertFixed(contract())
        let denied = Center(allowed: false)
        await NoticeReminders.refresh(s, center: denied)
        let none = await denied.planned.count
        XCTAssertEqual(none, 0)
        UserDefaults.standard.set(true, forKey: MRPrivacy.lockKey)
        let center = Center(allowed: true)
        await NoticeReminders.refresh(s, center: center)
        let bodies = await center.bodies
        XCTAssertEqual(bodies.count, 3)
        XCTAssertFalse(bodies.contains { $0.contains("Handyvertrag") })
        UserDefaults.standard.set(false, forKey: NoticeReminders.onKey)
        await NoticeReminders.refresh(s, center: center)
        let off = await center.planned.count
        XCTAssertEqual(off, 0)
    }

    // MARK: Alle Daten löschen (K4)

    /// Danach steht kein Schlüssel der App mehr da, und von den Mitteilungen nur die, die der Text der Rückfrage nennt.
    func testDeletingEverythingLeavesNoKeyAndNoNotice() async throws {
        let s = store(d(2026, 12, 14))
        s.setMonthlyIncome(2000)
        s.setPot(.groceries, limit: 400)
        s.upsertFixed(contract())
        s.add(Entry(amount: 5, category: .groceries, date: d(2026, 12, 14)))
        let center = Center(allowed: true)
        await NoticeReminders.refresh(s, center: center)
        await center.schedule(id: "core.trial", at: d(2026, 12, 20), title: "Quedo", body: "")
        let before = await center.planned.count
        XCTAssertEqual(before, 4)
        let values = UserDefaults.standard
        let domain = try XCTUnwrap(Bundle.main.bundleIdentifier)
        let kept = values.persistentDomain(forName: domain) ?? [:]
        defer { values.setPersistentDomain(kept, forName: domain) }
        for key in DataEraser.keys + ["core.stage", "core.onboarding.index", "core.onboarding.answers", "core.aiConsent.service"] { values.set("x", forKey: key) }
        DataEraser.erase(s)
        await DataEraser.cancelNotices(s, center: center)
        CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: nil).resetOnboarding()
        let left = (values.persistentDomain(forName: domain) ?? [:]).keys.filter { $0.hasPrefix("mr.") || $0.hasPrefix("core.") }
        XCTAssertEqual(left.sorted(), [])
        let planned = await center.planned.keys.sorted()
        XCTAssertEqual(planned, ["core.trial"])
        XCTAssertTrue(s.isEmpty)
        XCTAssertTrue(s.pots.isEmpty)
        XCTAssertTrue(store(d(2026, 12, 14), file: s.url.lastPathComponent).isEmpty)
        for code in MRLanguage.codes where !code.isEmpty {
            values.set(code, forKey: MRLanguage.key)
            XCTAssertGreaterThan(T("delete.message").count, 150, code)
        }
    }

    // MARK: Sicherung und Tabelle (P6)

    func testBackupBringsEverythingBack() throws {
        let s = store(d(2026, 12, 14))
        s.setMonthStartDay(25)
        s.setMonthlyIncome(2340)
        s.upsertFixed(contract())
        s.setPot(.groceries, limit: 420)
        s.add([Entry(amount: dec("4.60"), category: .groceries, date: d(2026, 12, 13), note: "Brötchen", merchant: "Bäckerei Kranz")])
        let rest = s.summary().rest
        let raw = try s.backup().encoded()
        s.eraseAll()
        XCTAssertTrue(s.isEmpty)
        s.replaceAll(with: try Backup.decode(raw).data)
        XCTAssertEqual(s.summary().rest, rest)
        XCTAssertEqual(s.monthStartDay, 25)
        XCTAssertEqual(s.pots.count, 1)
        XCTAssertEqual(s.entries.first?.note, "Brötchen")
        XCTAssertEqual(s.fixed.count, 2)
        // Auch nach einem Neustart der App.
        XCTAssertEqual(store(d(2026, 12, 14), file: s.url.lastPathComponent).summary().rest, rest)
    }

    func testForeignFilesAreNotABackup() {
        XCTAssertThrowsError(try Backup.decode(Data("{\"a\":1}".utf8)))
        XCTAssertThrowsError(try Backup.decode(Data("{\"kind\":\"quedo-sicherung\",\"version\":9}".utf8))) { error in
            guard case Backup.Failure.newer = error else { return XCTFail("\(error)") }
        }
    }

    func testRestoreGivesNoExtraFreeReceipts() throws {
        let s = store(d(2026, 12, 14))
        let empty = try Backup.decode(s.backup().encoded())
        for _ in 0..<10 { s.countReceipt() }
        s.replaceAll(with: empty.data)
        XCTAssertEqual(s.receiptsThisMonth, 10)
    }

    func testTableUsesDecimalCommaAndLocalDay() {
        let s = store(d(2026, 12, 14))
        s.add([Entry(amount: dec("4.60"), category: .groceries, date: d(2026, 12, 13, 0), merchant: "Bäckerei \"Kranz\"")])
        let german = s.csv(locale: Locale(identifier: "de_DE")).components(separatedBy: "\r\n")
        XCTAssertTrue(german[1].hasPrefix("\"2026-12-13\";\"-4,60\";\"EUR\""), german[1])
        XCTAssertTrue(german[1].contains("\"Bäckerei \"\"Kranz\"\"\""))
        let english = s.csv(locale: Locale(identifier: "en_US")).components(separatedBy: "\r\n")
        XCTAssertTrue(english[1].hasPrefix("\"2026-12-13\",\"-4.60\",\"EUR\""), english[1])
    }

    // MARK: Bon

    func testSplitKeepsTheTotal() {
        var draft = Entry(amount: dec("13.80"), category: .groceries, date: d(2026, 12, 14), merchant: "Markt", source: .receipt)
        draft.items = [ReceiptItem(text: "Brot", amount: dec("11.85"), category: .groceries), ReceiptItem(text: "Spülmittel", amount: dec("2.45"), category: .household),
                       ReceiptItem(text: "Rabatt", amount: dec("-0.50"), category: .household)]
        let parts = ReceiptSplit.entries(draft)
        XCTAssertEqual(parts.map(\.category), [.groceries, .household])
        XCTAssertEqual(parts[1].amount, dec("1.95"))
        XCTAssertEqual(parts.reduce(Decimal(0)) { $0 + $1.amount }, dec("13.80"))
        XCTAssertEqual(Set(parts.map(\.id)).count, 2)
    }

    func testReceiptPhotoStaysWithTheEntryAndGoesWithIt() throws {
        let s = store(d(2026, 12, 14))
        let image = UIGraphicsImageRenderer(size: CGSize(width: 40, height: 80)).image { $0.fill(CGRect(x: 0, y: 0, width: 40, height: 80)) }
        let name = try XCTUnwrap(s.photos.save(image))
        var e = Entry(amount: 5, category: .groceries, date: d(2026, 12, 14), source: .receipt)
        e.photo = name
        s.add(e)
        s.removeOrphanPhotos()
        XCTAssertNotNil(s.photos.image(name))
        s.delete(e)
        // „Rückgängig“ geht noch, erst beim nächsten Start ist das Foto weg.
        XCTAssertNotNil(s.photos.image(name))
        s.removeOrphanPhotos()
        XCTAssertNil(s.photos.image(name))
        XCTAssertNil(s.photos.image("../fremd.jpg"))
    }

    // MARK: App-Sperre (P1)

    /// Offene Blätter liegen unter dem Sperrbild, und schon der App-Umschalter zeigt nichts mehr.
    func testLockCoversEverythingUntilUnlocked() async throws {
        UserDefaults.standard.set(true, forKey: MRPrivacy.lockKey)
        var answers = [true, false, true]
        var questions = 0
        let lock = AppLock(check: {
            questions += 1
            return answers.removeFirst()
        })
        XCTAssertTrue(lock.isLocked)
        await lock.didBecomeActive()
        XCTAssertFalse(lock.isShowing)
        lock.willResign()
        XCTAssertTrue(lock.isShowing)
        let window = try XCTUnwrap(lock.window)
        XCTAssertGreaterThan(window.windowLevel.rawValue, UIWindow.Level.alert.rawValue)
        XCTAssertFalse(window.isHidden)
        // Nur kurz weg (Mitteilungszentrale): ohne neue Frage zurück.
        await lock.didBecomeActive()
        XCTAssertFalse(lock.isShowing)
        XCTAssertEqual(questions, 1)
        lock.willResign()
        lock.didEnterBackground()
        await lock.didBecomeActive()
        XCTAssertTrue(lock.isShowing, "Face ID abgebrochen: bleibt gesperrt")
        // Das Schließen der Abfrage meldet sich als Rückkehr; sie darf nicht sofort wiederkommen.
        await lock.didBecomeActive()
        XCTAssertEqual(questions, 2)
        await lock.unlock()
        XCTAssertFalse(lock.isShowing)
        XCTAssertNil(lock.window)
    }

    func testLockTurnsOnOnlyIfItCanBeOpened() async {
        let refused = AppLock(check: { false })
        await refused.turn(on: true)
        XCTAssertFalse(AppLock.isOn)
        let lock = AppLock(check: { true })
        await lock.turn(on: true)
        XCTAssertTrue(AppLock.isOn)
        XCTAssertFalse(lock.isShowing)
        await lock.turn(on: false)
        XCTAssertFalse(AppLock.isOn)
    }

    // MARK: Bezahlseite

    /// Die Erinnerung kommt zwei Tage vor dem Ende; Satz und Mitteilung nennen denselben Tag und den Weg zum Kündigen.
    func testTrialReminderComesTwoDaysBeforeTheEnd() throws {
        let year = Tarif.samples(AppRecipe.config.subscriptions)[0]
        let today = d(2026, 12, 23)
        XCTAssertEqual(year.reminderDay, 5)
        XCTAssertEqual(try XCTUnwrap(year.reminder(from: today)), d(2026, 12, 28))
        XCTAssertEqual(year.firstCharge(from: today), d(2026, 12, 30))
        // Größte Schrift: Am Knopf stehen Tag und Betrag, der ganze Satz beginnt genauso.
        XCTAssertTrue(year.charge(from: today).contains(d(2026, 12, 30).dayShortYear))
        XCTAssertTrue(year.terms(from: today).hasPrefix(year.charge(from: today)))
        let text = year.notification(from: today)
        XCTAssertTrue(text.contains(d(2026, 12, 30).dayShort))
        XCTAssertTrue(text.contains(T("premium.manage")))
        XCTAssertNil(Tarif.samples(AppRecipe.config.subscriptions)[1].reminderDay)
    }

    // MARK: Filter

    func testBookingFilter() {
        let a = Entry(amount: 1, category: .groceries, date: d(2026, 12, 1), source: .receipt)
        let b = Entry(amount: 1, category: .leisure, date: d(2026, 12, 1), source: .bank)
        XCTAssertTrue(BookingFilter().matches(a))
        XCTAssertFalse(BookingFilter(category: .leisure).matches(a))
        XCTAssertTrue(BookingFilter(category: .leisure).matches(b))
        XCTAssertTrue(BookingFilter(source: .bank).matches(b))
        XCTAssertFalse(BookingFilter(source: .bank).matches(a))
    }
}

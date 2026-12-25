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
        // Am letzten Tag bleibt genau ein Schritt, am ersten so viele, wie der Monat Tage hat.
        let end = store(d(2026, 12, 31))
        end.setMonthlyIncome(900)
        XCTAssertEqual(geometry(end).ahead.count, 1)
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
        // Letzter Tag eines Monats mit 30 Tagen.
        let end = store(d(2026, 11, 30))
        end.setMonthlyIncome(900)
        XCTAssertEqual(geometry(end).now.x, 357.5, accuracy: 0.05)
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

    /// Wahrer Maßstab (K5): Der Punkt springt genau im Verhältnis des Betrags, kleine Beträge sind klein, große groß.
    func testCurveShowsTheTrueSizeOfTheAmount() {
        func jump(_ spent: Double) -> Double { SpendPreview(before: 874.32, after: 874.32 - spent, daysLeft: 8).jump(height: 152) }
        XCTAssertEqual(jump(1), 0.17, accuracy: 0.01)
        XCTAssertEqual(jump(23.4), 4.1, accuracy: 0.05)
        XCTAssertEqual(jump(240), 41.7, accuracy: 0.05)
        XCTAssertEqual(jump(60), 60 * jump(1), accuracy: 0.0001)
        // Ins Minus: von oben nach unten durch das ganze Bild, null liegt darin.
        let over = SpendPreview.range(100, -50)
        XCTAssertEqual(over.top, 100)
        XCTAssertEqual(over.bottom, -50)
        XCTAssertEqual(SpendPreview.rest(-50, after: 4, of: 8), -50)
        // Einnahme: Der neue Stand gibt den oberen Rand.
        XCTAssertEqual(SpendPreview.range(100, 200).top, 200)
        XCTAssertGreaterThan(SpendPreview.range(0, 0).top, SpendPreview.range(0, 0).bottom)
        XCTAssertEqual(SpendPreview.rest(874.32, after: 8, of: 8), 0, accuracy: 0.0001)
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

    // MARK: Töpfe

    private func pot(_ limit: Decimal, _ spent: Decimal, left: Int = 16, of days: Int = 31) -> PotLevel {
        PotLevel(limit: limit, spent: spent, daysLeft: left, monthDays: days)
    }

    /// Der Balken zeigt den Rest: voll am Anfang, leer, wenn nichts mehr da ist oder zu viel ausgegeben wurde.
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
        XCTAssertEqual(pot(100, 101).status("EUR"), "überzogen")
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
            XCTAssertNotEqual(T("pots.over"), "pots.over")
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
        func words(_ now: Decimal, _ before: Decimal) -> String { ComparisonRow.words(MonthComparison.Row(category: .groceries, now: now, before: before), "EUR") }
        XCTAssertEqual(words(20, 5), T("compare.rowMore", Decimal(15).money("EUR")))
        XCTAssertEqual(words(5, 20), T("compare.rowLess", Decimal(15).money("EUR")))
        XCTAssertEqual(words(5, 5), "gleich viel")
        XCTAssertEqual(words(5, 0), "im Vormonat nichts")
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

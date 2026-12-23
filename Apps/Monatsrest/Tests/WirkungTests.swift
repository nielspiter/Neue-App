import Observation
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

    /// Der Finger trifft den Tag, über dem er liegt, und nie einen späteren als heute.
    func testFingerPicksTheDayBelowIt() {
        let s = store(d(2026, 12, 14))
        s.setMonthlyIncome(2000)
        let g = RampGeometry(ramp: s.ramp(), size: CGSize(width: 324, height: 176))
        XCTAssertEqual(g.width, 310)
        XCTAssertEqual(g.index(at: 5), 0)
        XCTAssertEqual(g.index(at: 95), 9)
        XCTAssertEqual(g.index(at: 320), 13)
        XCTAssertEqual(g.index(at: -20), 0)
        XCTAssertEqual(g.point(13).x, 140, accuracy: 0.5)
        XCTAssertLessThan(g.y(2000), g.y(0))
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

    func testPotWarnsOnlyWhenFasterThanTheMonth() {
        let calm = PotLevel(limit: 310, spent: 100, dayFraction: 0.5, daysLeft: 16)
        XCTAssertEqual(calm.ahead, 0)
        XCTAssertEqual(calm.filled, 100.0 / 310, accuracy: 0.001)
        XCTAssertEqual(calm.perDay.cents, dec("13.13"))
        let fast = PotLevel(limit: 300, spent: 200, dayFraction: 0.5, daysLeft: 16)
        XCTAssertEqual(fast.ahead, 50)
        let over = PotLevel(limit: 100, spent: 130, dayFraction: 0.5, daysLeft: 16)
        XCTAssertTrue(over.isOver)
        XCTAssertEqual(over.filled, 1)
        XCTAssertEqual(over.perDay, 0)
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
        XCTAssertTrue(text.contains(d(2026, 12, 30).dayAndMonthName))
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

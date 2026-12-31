import PhotoCore
import XCTest
@testable import Monatsrest

/// Ein Test je Fehler aus dem Spitzenplan vom 30.12.2026 (`SOLL.md`).
@MainActor
final class SpitzenplanTests: XCTestCase {
    private let cal = Calendar.app
    private var files: [URL] = []

    override func tearDown() async throws {
        for url in files { try? FileManager.default.removeItem(at: url) }
        files = []
    }

    private func d(_ y: Int, _ m: Int, _ day: Int) -> Date { cal.date(from: DateComponents(year: y, month: m, day: day, hour: 12))! }
    private func dec(_ text: String) -> Decimal { Decimal(string: text)! }

    private func store(_ now: Date, file: String? = nil) -> BudgetStore {
        let s = BudgetStore(fileName: file ?? "spitzenplan-\(UUID().uuidString).json")
        s.now = { now }
        files.append(s.url)
        return s
    }

    private func receipt(currency: String = "EUR", date: String = "2026-12-14") throws -> ReceiptReading {
        let text = """
        {"is_receipt":true,"merchant":"Markt am Eck","date":"\(date)","total":13.8,"currency":"\(currency)","payment":"card","category":"groceries",
        "items":[],"unreadable":[],"confidence":"high","note":""}
        """
        return try JSONDecoder().decode(ReceiptReading.self, from: Data(text.utf8))
    }

    // MARK: Speichern

    /// Lässt sich nicht schreiben, sagt es die App, behält die Buchung und holt das Speichern nach.
    func testFailedSaveIsShownAndRepeated() throws {
        let s = store(d(2026, 12, 14))
        // Ein Ordner an der Stelle der Datei: Schreiben geht nicht.
        try FileManager.default.createDirectory(at: s.url, withIntermediateDirectories: true)
        s.add(Entry(amount: 5, category: .groceries, date: d(2026, 12, 14)))
        XCTAssertTrue(s.unsaved)
        XCTAssertEqual(s.entries.count, 1)
        try FileManager.default.removeItem(at: s.url)
        s.refreshDay()
        XCTAssertFalse(s.unsaved)
        XCTAssertEqual(store(d(2026, 12, 14), file: s.url.lastPathComponent).entries.count, 1)
    }

    /// Eine eingelesene Sicherung, die sich nicht schreiben lässt, gilt nicht als eingelesen, bis sie auf dem iPhone liegt.
    func testRestoredBackupIsUnsavedUntilWritten() throws {
        let s = store(d(2026, 12, 14))
        try FileManager.default.createDirectory(at: s.url, withIntermediateDirectories: true)
        var snapshot = BudgetStore.Snapshot()
        snapshot.entries = [Entry(amount: 5, category: .groceries, date: d(2026, 12, 14))]
        s.replaceAll(with: snapshot)
        XCTAssertTrue(s.unsaved)
        try FileManager.default.removeItem(at: s.url)
        s.saveAgain()
        XCTAssertFalse(s.unsaved)
        XCTAssertEqual(store(d(2026, 12, 14), file: s.url.lastPathComponent).entries.count, 1)
    }

    /// Datei beim Start noch verschlossen: Was inzwischen getippt wurde, kommt zu den alten Buchungen dazu.
    func testTypedWhileLockedIsKept() throws {
        let first = store(d(2026, 12, 14))
        first.add(Entry(amount: 5, category: .groceries, date: d(2026, 12, 13)))
        let path = first.url.path
        try FileManager.default.setAttributes([.posixPermissions: 0], ofItemAtPath: path)
        let second = store(d(2026, 12, 14), file: first.url.lastPathComponent)
        guard second.loaded == .locked else {
            try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: path)
            throw XCTSkip("Dieser Rechner liest die Datei trotzdem")
        }
        second.add(Entry(amount: 7, category: .leisure, date: d(2026, 12, 14)))
        XCTAssertTrue(second.unsaved)
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: path)
        second.refreshDay()
        XCTAssertFalse(second.unsaved)
        XCTAssertEqual(second.entries.map(\.amount), [5, 7])
        XCTAssertEqual(store(d(2026, 12, 14), file: first.url.lastPathComponent).entries.map(\.amount), [5, 7])
    }

    // MARK: Rückgängig

    /// Zwei schnelle Tipps auf „Rückgängig“ holen die Buchung einmal zurück, nicht zweimal.
    func testUndoTwiceCountsOnce() {
        let s = store(d(2026, 12, 14))
        let entry = Entry(amount: dec("4.60"), category: .groceries, date: d(2026, 12, 14))
        s.add(entry)
        s.delete(entry)
        s.restore(entry, paidFixed: false)
        s.restore(entry, paidFixed: false)
        XCTAssertEqual(s.entries, [entry])
        XCTAssertEqual(s.summary().spent, dec("4.60"))
    }

    /// Haken weg und „Rückgängig“: Die Buchung ist wieder da, wie sie war. Ist der Termin inzwischen neu abgehakt, zählt er nur einmal.
    func testUntickedPaymentComesBackOnce() throws {
        let s = store(d(2026, 12, 14))
        s.setMonthlyIncome(1000)
        s.upsertFixed(FixedCost(name: "Strom", amount: 60, category: .energy, firstDue: d(2026, 12, 3)))
        s.bookFixed(s.fixedDues()[0])
        var bank = s.entries[0]
        bank.amount = 72
        bank.note = "Abschlag"
        bank.bankKey = "2026-12-3|-72|strom#1"
        s.update(bank)
        let gone = try XCTUnwrap(s.unbookFixed(s.fixedDues()[0]))
        XCTAssertEqual(gone, bank)
        s.restore(gone, paidFixed: true)
        XCTAssertEqual(s.entries, [bank])
        XCTAssertEqual(s.summary().rest, 928)
        _ = s.unbookFixed(s.fixedDues()[0])
        s.bookFixed(s.fixedDues()[0])
        s.restore(gone, paidFixed: true)
        XCTAssertEqual(s.entries.count, 1)
        XCTAssertEqual(s.summary().rest, 940)
    }

    // MARK: Fixkosten

    /// Vorab abgehakt, Termin erst in ein paar Tagen: Nach dem Löschen der Fixkosten bleibt das Geld trotzdem ausgegeben.
    func testPaidAheadStaysAfterDeletion() throws {
        let s = store(d(2026, 12, 14))
        s.setMonthlyIncome(1000)
        s.upsertFixed(FixedCost(name: "Handy", amount: 15, category: .phone, firstDue: d(2026, 12, 27)))
        s.bookFixed(s.fixedDues()[0])
        XCTAssertEqual(s.summary().rest, 985)
        let cost = try XCTUnwrap(s.fixed.first { !$0.isIncome })
        s.deleteFixed(cost)
        XCTAssertEqual(s.summary().rest, 985)
        // „Rückgängig“: wieder Fixkosten, bezahlt und einmal gezählt.
        s.upsertFixed(cost)
        XCTAssertTrue(s.fixedDues()[0].booked)
        XCTAssertEqual(s.summary().rest, 985)
    }

    /// Von monatlich auf jährlich: Die Seite zeigt den Tag, an dem dann wirklich abgebucht wird, und ein verschobener Tag gilt.
    func testNewRhythmShowsTheRealNextPayment() {
        let today = d(2026, 12, 30)
        let monthly = FixedCost(name: "Verein", amount: 40, category: .leisure, firstDue: d(2026, 3, 5))
        XCTAssertEqual(monthly.nextDue(from: today), d(2027, 1, 5))
        let new = monthly.changed(to: .yearly, today: today)
        XCTAssertEqual(new.next, d(2027, 3, 5))
        XCTAssertEqual(new.cost.nextDue(from: today), new.next)
        XCTAssertEqual(new.cost.moved(from: new.next, to: d(2027, 1, 5)).nextDue(from: today), d(2027, 1, 5))
    }

    // MARK: Bon

    /// Franken werden nie still zu Euro.
    func testOtherCurrencyOnTheReceiptIsNoticed() throws {
        XCTAssertEqual(try receipt(currency: "CHF").otherCurrency(than: "EUR"), "CHF")
        XCTAssertNil(try receipt(currency: "eur").otherCurrency(than: "EUR"))
        XCTAssertNil(try receipt(currency: "").otherCurrency(than: "EUR"))
        XCTAssertNil(try receipt(currency: "€").otherCurrency(than: "EUR"))
    }

    /// Steht heute da, weil der Tag auf dem Bon nicht lesbar war oder in der Zukunft läge, sagt die Seite „bitte prüfen“.
    func testUnusableReceiptDateAsksForACheck() throws {
        let now = d(2026, 12, 14)
        XCTAssertTrue(try receipt().isDateSure(now: now))
        for date in ["", "14.12.", "2027-12-14"] {
            let reading = try receipt(date: date)
            XCTAssertFalse(reading.isDateSure(now: now), date)
            XCTAssertEqual(reading.purchaseDate(now: now), now, date)
        }
    }

    // MARK: Kalender

    /// Führt das iPhone einen anderen Kalender, beginnt der Monat trotzdem am 1. Dezember.
    func testMonthsAreGregorianEverywhere() {
        XCTAssertEqual(Calendar.app.identifier, .gregorian)
        for other in [Calendar.Identifier.buddhist, .islamicUmmAlQura] {
            var device = Calendar(identifier: other)
            device.timeZone = cal.timeZone
            let month = BudgetMonth(containing: d(2026, 12, 14), startDay: 1, calendar: TextLanguage.calendar(device: device))
            XCTAssertEqual(month.start, cal.startOfDay(for: d(2026, 12, 1)))
            XCTAssertEqual(month.end, cal.startOfDay(for: d(2027, 1, 1)))
        }
        XCTAssertTrue(d(2026, 12, 14).dayShortYear.contains("2026"))
    }

    /// Eine Datei, die sich gar nicht öffnen lässt, ist kein Auszug ohne Tabelle.
    func testUnreadableFileSaysSo() {
        XCTAssertEqual(StatementDraft.text(for: CocoaError(.fileReadNoSuchFile)), T("statement.error.open"))
        XCTAssertEqual(StatementDraft.text(for: StatementReader.Failure.noTable), T("statement.error.format"))
    }
}

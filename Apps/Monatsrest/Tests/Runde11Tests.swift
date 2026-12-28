import SwiftUI
import XCTest
@testable import Monatsrest

/// Regelmäßige Abbuchungen im Auszug, eigene Kategorien und der Stand für das Widget.
@MainActor
final class Runde11Tests: XCTestCase {
    private let cal = Calendar.current
    private var files: [String] = []

    override func tearDown() async throws {
        for key in [MRPrivacy.lockKey, MRPrivacy.hideKey] { UserDefaults.standard.removeObject(forKey: key) }
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        for name in files {
            for end in ["", ".defekt", ".defekt2"] { try? FileManager.default.removeItem(at: dir.appendingPathComponent(name + end)) }
            try? FileManager.default.removeItem(at: dir.appendingPathComponent("bons-" + (name as NSString).deletingPathExtension))
        }
        files = []
    }

    private func d(_ y: Int, _ m: Int, _ day: Int) -> Date { cal.date(from: DateComponents(year: y, month: m, day: day, hour: 12))! }
    private func dec(_ text: String) -> Decimal { Decimal(string: text)! }

    private func store(_ now: Date, file: String? = nil) -> BudgetStore {
        let name = file ?? "runde11-\(UUID().uuidString).json"
        if !files.contains(name) { files.append(name) }
        let s = BudgetStore(fileName: name)
        s.now = { now }
        return s
    }

    private func row(_ date: Date, _ amount: String, _ name: String, _ purpose: String = "") -> StatementRow {
        StatementRow(date: date, amount: dec(amount), name: name, purpose: purpose)
    }

    private func draft(_ rows: [StatementRow], _ s: BudgetStore) -> StatementDraft {
        let list = StatementMatcher.suggestions(rows, entries: s.entries, fixed: s.fixed, currency: s.currency, monthStartDay: s.monthStartDay)
        return StatementDraft(fileName: "a.csv", suggestions: list, recurring: RecurringFinder.find(list, entries: s.entries, fixed: s.fixed))
    }

    /// Drei Monate: Miete am 1. (im November wegen des Wochenendes am 2.), Streaming am 15., dazu Einkäufe.
    private var quarter: [StatementRow] {
        [row(d(2026, 10, 1), "-780", "Hausverwaltung Berg", "Miete Oktober"), row(d(2026, 11, 2), "-780", "Hausverwaltung Berg", "Miete November"),
         row(d(2026, 12, 1), "-780", "Hausverwaltung Berg", "Miete Dezember"),
         row(d(2026, 10, 15), "-12.99", "Netflix"), row(d(2026, 11, 15), "-12.99", "Netflix"), row(d(2026, 12, 15), "-13.99", "Netflix"),
         row(d(2026, 10, 7), "-52.10", "Rewe Markt 12"), row(d(2026, 11, 6), "-49.80", "Rewe Markt 12"), row(d(2026, 12, 7), "-55.35", "Rewe Markt 12"),
         row(d(2026, 11, 20), "-18", "Kino"), row(d(2026, 12, 3), "-23.40", "Markt am Eck")]
    }

    // MARK: Regelmäßige Abbuchungen (FM1)

    func testRentAndStreamingAreSuggestedShoppingIsNot() throws {
        let found = draft(quarter, store(d(2026, 12, 20))).recurring
        XCTAssertEqual(found.map(\.cost.name), ["Hausverwaltung Berg", "Netflix"])
        XCTAssertEqual(found.map(\.cost.rhythm), [.monthly, .monthly])
        XCTAssertEqual(found.map(\.day), [1, 15])
        XCTAssertEqual(found.map(\.cost.amount), [780, dec("13.99")])
        XCTAssertEqual(found.map(\.cost.category), [.housing, .subscriptions])
        XCTAssertEqual(found.map(\.count), [3, 3])
        XCTAssertFalse(found.contains(where: \.isOn), "Übernommen wird nur, was angetippt ist")
    }

    func testAdoptedCostsDoNotCountTwice() throws {
        let s = store(d(2026, 12, 20))
        s.setMonthlyIncome(2340)
        var plain = draft(quarter, s)
        _ = s.take(plain)
        XCTAssertEqual(s.fixed.count, 1, "Ohne Antippen entstehen keine Fixkosten")
        let rest = s.summary().rest
        s.eraseAll()
        s.setMonthlyIncome(2340)
        plain = draft(quarter, s)
        for item in plain.recurring { plain.toggle(item) }
        let back = s.take(plain)
        XCTAssertEqual(s.fixed.count, 3)
        XCTAssertEqual(s.summary().rest, rest, "Schon bezahlt: Der Rest bleibt derselbe")
        XCTAssertTrue(s.fixedDues().allSatisfy(\.booked))
        for back in [1, 2] {
            let month = s.currentMonth.shifted(by: -back)
            XCTAssertTrue(s.fixedDues(month).allSatisfy(\.booked), "auch vor \(back) Monaten")
        }
        // Der nächste Monat zieht beides einmal ab.
        XCTAssertEqual(s.fixedDues(s.currentMonth.shifted(by: 1)).map(\.amount), [780, dec("13.99")])
        // Derselbe Auszug bietet nichts mehr an.
        XCTAssertTrue(draft(quarter, s).recurring.isEmpty)
        back()
        XCTAssertEqual(s.fixed.count, 1)
        XCTAssertTrue(s.entries.isEmpty)
    }

    /// Jeden Monat eine Datei: Die Reihe steht schon in den Buchungen. Übernehmen verknüpft sie, „Rückgängig“ löst sie wieder.
    func testSeriesAcrossEarlierImportsIsLinked() throws {
        let s = store(d(2026, 12, 20))
        s.setMonthlyIncome(2340)
        for month in [10, 11] { _ = s.take(draft([row(d(2026, month, 15), "-12.99", "Netflix")], s)) }
        let before = s.entries
        var last = draft([row(d(2026, 12, 15), "-12.99", "Netflix")], s)
        XCTAssertEqual(last.recurring.map(\.count), [3])
        let item = try XCTUnwrap(last.recurring.first)
        last.toggle(item)
        let back = s.take(last)
        XCTAssertEqual(s.entries.filter { $0.fixedID == item.cost.id }.count, 3)
        XCTAssertEqual(s.summary(s.currentMonth.shifted(by: -1)).spent, 0)
        back()
        XCTAssertEqual(s.entries, before)
        XCTAssertEqual(s.fixed.count, 1)
    }

    func testNoSuggestionWithoutEvidence() {
        let s = store(d(2026, 12, 20))
        // Nur zweimal, wöchentlich, längst beendet, Lücke.
        XCTAssertTrue(draft([row(d(2026, 11, 1), "-20", "Verein"), row(d(2026, 12, 1), "-20", "Verein")], s).recurring.isEmpty)
        XCTAssertTrue(draft([1, 8, 15, 22].map { row(d(2026, 11, $0), "-20", "Yogastudio") }, s).recurring.isEmpty)
        XCTAssertTrue(draft([3, 4, 5].map { row(d(2026, $0, 1), "-20", "Verein") } + [row(d(2026, 12, 1), "-5", "Kiosk")], s).recurring.isEmpty)
        XCTAssertTrue(draft([8, 10, 12].map { row(d(2026, $0, 1), "-20", "Verein") }, s).recurring.isEmpty)
        // Steht schon unter „Fix“.
        s.upsertFixed(FixedCost(name: "Netflix", amount: dec("12.99"), category: .subscriptions, firstDue: d(2026, 12, 15)))
        XCTAssertFalse(draft(quarter, s).recurring.contains { $0.cost.name == "Netflix" })
    }

    func testQuarterlyAndLastDayOfTheMonth() throws {
        let s = store(d(2026, 7, 20))
        let quarterly = try XCTUnwrap(draft([1, 4, 7].map { row(d(2026, $0, 15), "-55.08", "Beitragsservice") }, s).recurring.first)
        XCTAssertEqual(quarterly.cost.rhythm, .quarterly)
        XCTAssertEqual(quarterly.day, 15)
        let rows = [d(2026, 2, 28), d(2026, 3, 31), d(2026, 4, 30), d(2026, 5, 31)].map { row($0, "-30", "Verein") }
        let monthEnd = try XCTUnwrap(draft(rows, s).recurring.first)
        XCTAssertEqual(monthEnd.day, 31)
        XCTAssertEqual(monthEnd.cost.due(1), d(2026, 3, 31))
    }

    // MARK: Eigene Kategorien (FM2)

    func testOwnCategoryWorksEverywhereAndSurvivesABackup() throws {
        let s = store(d(2026, 12, 14))
        let music = try XCTUnwrap(s.saveCategory(name: "  Musik ", sign: "♪"))
        XCTAssertEqual(music.title, "♪ Musik")
        XCTAssertTrue(s.padCategories.contains(music))
        XCTAssertNil(s.saveCategory(name: "musik", sign: ""), "Name vergeben")
        XCTAssertNil(s.saveCategory(name: Category.groceries.title, sign: ""), "Name einer festen Kategorie")
        XCTAssertNil(s.saveCategory(name: "  ", sign: "♪"))
        s.add(Entry(amount: 30, category: music, date: d(2026, 12, 13), merchant: "Notenladen"))
        s.setPot(music, limit: 50)
        s.upsertFixed(FixedCost(name: "Unterricht", amount: 38, category: music, firstDue: d(2026, 12, 20)))
        XCTAssertEqual(s.pot(for: music).map { s.remaining($0) }, 20)
        XCTAssertEqual(s.comparison(s.currentMonth).rows.map(\.category), [music])
        XCTAssertTrue(BookingFilter(category: music).matches(s.entries[0]))
        XCTAssertTrue(s.csv().contains("♪ Musik"))

        let raw = try s.backup().encoded()
        XCTAssertEqual(try Backup.decode(raw).version, 2)
        s.eraseAll()
        XCTAssertTrue(s.ownCategories.isEmpty)
        s.replaceAll(with: try Backup.decode(raw).data)
        // Auch nach einem Neustart der App.
        let again = store(d(2026, 12, 14), file: s.url.lastPathComponent)
        for one in [s, again] {
            XCTAssertEqual(one.ownCategories, [music])
            XCTAssertEqual(one.entries.first?.category, music)
            XCTAssertEqual(one.pots.first?.category, music)
            XCTAssertEqual(one.fixed.first?.category, music)
        }
    }

    func testRenamingAndDeletingKeepTheEntries() throws {
        let s = store(d(2026, 12, 14))
        let music = try XCTUnwrap(s.saveCategory(name: "Musik", sign: ""))
        s.add(Entry(amount: 30, category: music, date: d(2026, 12, 13)))
        s.setPot(music, limit: 50)
        let choir = try XCTUnwrap(s.saveCategory(name: "Chor|Band", sign: "★", replacing: music))
        XCTAssertEqual(choir.title, "★ Chor|Band")
        XCTAssertEqual(s.ownCategories, [choir])
        XCTAssertEqual(s.spent(choir), 30)
        XCTAssertEqual(s.pots.map(\.category), [choir])
        s.deleteCategory(choir)
        XCTAssertEqual(s.entries.map(\.category), [.other])
        XCTAssertTrue(s.pots.isEmpty)
        XCTAssertTrue(s.ownCategories.isEmpty)
    }

    /// Eine Sicherung der bisherigen Fassung kennt das neue Feld nicht und lädt weiter; ohne eigene Kategorien bleibt das Format das alte.
    func testOldBackupStillLoads() throws {
        let old = """
        {"kind":"quedo-sicherung","version":1,"created":"2026-12-01T10:00:00Z","data":{"entries":[{"id":"\(UUID().uuidString)","amount":4.6,"isIncome":false,
        "category":"eating_out","date":"2026-12-01T10:00:00Z","note":"","merchant":"Bäckerei","source":"hand","items":[]}],
        "pots":[{"id":"\(UUID().uuidString)","category":"groceries","limit":420}],"fixed":[],"monthStartDay":25,"currency":"CHF"}}
        """
        let data = try Backup.decode(Data(old.utf8)).data
        XCTAssertEqual(data.entries.first?.category, .eating_out)
        XCTAssertEqual(data.pots.first?.category, .groceries)
        XCTAssertTrue(data.ownCategories.isEmpty)
        let s = store(d(2026, 12, 14))
        s.replaceAll(with: data)
        XCTAssertEqual(s.backup().version, 1)
    }

    /// Die KI kennt nur die festen Kategorien; was sie sonst schreibt, wird „Sonstiges“, nie eine eigene.
    func testReceiptNeverCreatesACategory() {
        XCTAssertEqual(Category(receipt: "groceries"), .groceries)
        XCTAssertEqual(Category(receipt: "own|♪|Musik"), .other)
        XCTAssertNil(Category(rawValue: "gibtsnicht"))
        XCTAssertEqual(Set(Category.allCases.map(\.rawValue)).count, 21)
    }

    /// Akzent ohne Buchstabe, unsichtbarer Verbinder oder Variantenzeichen am Anfang: Der Name bleibt lesbar, auch nach dem Neustart.
    func testEveryAcceptedNameCanBeReadAgain() throws {
        let s = store(d(2026, 12, 14))
        for (i, start) in ["\u{0301}", "\u{200D}", "\u{FE0F}", " \u{0301}\u{200D}", "\u{200B}", "|", "|\u{0301}"].enumerated() {
            let made = try XCTUnwrap(s.saveCategory(name: start + "Musik \(i)", sign: "♥\u{FE0E}"), "\(i)")
            XCTAssertEqual(Category(rawValue: made.rawValue), made)
            XCTAssertTrue(try XCTUnwrap(made.own).name.hasSuffix("Musik \(i)"))
            s.add(Entry(amount: 10, category: made, date: d(2026, 12, 13)))
        }
        XCTAssertNil(Category.own(name: "\u{0301}\u{200D}", sign: "♪"), "Ohne sichtbares Zeichen ist es kein Name")
        XCTAssertEqual(Category(rawValue: "own|♪|\u{0301}Musik")?.own?.sign, "♪", "Auch ein schon gespeicherter Name dieser Art ist lesbar")
        let again = store(d(2026, 12, 14), file: s.url.lastPathComponent)
        XCTAssertEqual(again.loaded, .ok)
        XCTAssertEqual(again.data, s.data)
        XCTAssertEqual(again.entries.count, 7)
    }

    // MARK: Beschädigte Datei

    private func write(_ text: String) throws -> String {
        let name = "runde11-\(UUID().uuidString).json"
        files.append(name)
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try Data(text.utf8).write(to: dir.appendingPathComponent(name))
        return name
    }

    /// Eine gute Buchung, eine mit unbekannter Kategorie, eine ohne Betrag; dazu ein kaputter Topf, Fixkosten mit unbekanntem Takt
    /// und ein Text als Monatstag.
    private func damaged(date: String) -> String {
        """
        {"entries":[{"id":"\(UUID().uuidString)","amount":4.6,"isIncome":false,"category":"groceries","date":\(date),"note":"","merchant":"Bäckerei","source":"hand","items":[],"photo":"gut.jpg"},
        {"id":"\(UUID().uuidString)","amount":7,"isIncome":false,"category":"gibtsnicht","date":\(date),"note":"","merchant":"Laden","source":"hand","items":[]},
        {"id":"\(UUID().uuidString)","isIncome":false,"category":"groceries","date":\(date),"note":"","merchant":"Ohne Betrag","source":"hand","items":[],"photo":"kaputt.jpg"}],
        "pots":[{"id":"keine","category":"groceries","limit":1},{"id":"\(UUID().uuidString)","category":"groceries","limit":420}],
        "fixed":[{"id":"\(UUID().uuidString)","name":"Miete","amount":780,"category":"housing","rhythm":"daily","firstDue":\(date),"isIncome":false,"noticeMonths":0}],
        "monthStartDay":"x","currency":"CHF"}
        """
    }

    func testOneUnreadableEntryNeverTakesTheOthersWithIt() throws {
        let text = damaged(date: "787000000")
        let name = try write(text)
        let s = store(d(2026, 12, 14), file: name)
        XCTAssertEqual(s.loaded, .partly)
        XCTAssertEqual(s.entries.map(\.merchant), ["Bäckerei", "Laden"])
        XCTAssertEqual(s.entries.map(\.category), [.groceries, .other], "Der Betrag bleibt, die Kategorie wird Sonstiges")
        XCTAssertEqual(s.pots.map(\.limit), [420])
        XCTAssertTrue(s.fixed.isEmpty)
        XCTAssertEqual(s.currency, "CHF")
        // Die ursprüngliche Datei bleibt liegen, auch nach dem nächsten Speichern.
        s.add(Entry(amount: 1, category: .other, date: d(2026, 12, 14)))
        XCTAssertEqual(try s.copies.map { try String(contentsOf: $0, encoding: .utf8) }, [text])
        // Beim nächsten Start ist alles lesbar und wird nicht noch einmal gemeldet.
        let again = store(d(2026, 12, 14), file: name)
        XCTAssertEqual(again.loaded, .ok)
        XCTAssertEqual(again.entries.count, 3)
        XCTAssertEqual(again.copies.count, 1)
    }

    /// Ganz unlesbar: Die Kopie bleibt, auch bei einem zweiten Mal, und die App sagt es bei jedem Start, bis es neue Daten gibt.
    func testUnreadableFileIsNeverLostNorSilentlyReplaced() throws {
        let name = try write("kein JSON")
        XCTAssertEqual(store(d(2026, 12, 14), file: name).loaded, .damaged)
        let second = store(d(2026, 12, 14), file: name)
        XCTAssertEqual(second.loaded, .damaged, "Ohne neue Daten nicht so tun, als wäre die App neu")
        try Data("wieder kaputt".utf8).write(to: second.url)
        let third = store(d(2026, 12, 14), file: name)
        XCTAssertEqual(third.loaded, .damaged)
        XCTAssertEqual(try third.copies.map { try String(contentsOf: $0, encoding: .utf8) }, ["kein JSON", "wieder kaputt"])
        third.eraseAll()
        XCTAssertTrue(third.copies.isEmpty, "Alle Daten löschen löscht auch die Kopien")
        XCTAssertEqual(store(d(2026, 12, 14), file: name).loaded, .ok)
    }

    /// Bon-Fotos zu Buchungen aus der beiseitegelegten Datei bleiben; ein Foto, das nirgends steht, wird entfernt.
    func testPhotosOfTheKeptFileStay() throws {
        let s = store(d(2026, 12, 14), file: try write(damaged(date: "787000000")))
        try FileManager.default.createDirectory(at: s.photos.folder, withIntermediateDirectories: true)
        for photo in ["gut.jpg", "kaputt.jpg", "fremd.jpg"] { try Data([1]).write(to: s.photos.folder.appendingPathComponent(photo)) }
        s.removeOrphanPhotos()
        XCTAssertEqual(s.photos.names.sorted(), ["gut.jpg", "kaputt.jpg"])
    }

    func testBackupWithOneUnreadableEntryStillLoadsAndSaysSo() throws {
        let raw = "{\"kind\":\"quedo-sicherung\",\"version\":1,\"created\":\"2026-12-01T10:00:00Z\",\"data\":" + damaged(date: "\"2026-12-01T10:00:00Z\"") + "}"
        let backup = try Backup.decode(Data(raw.utf8))
        XCTAssertTrue(backup.isPartial)
        XCTAssertEqual(backup.data.entries.count, 2)
        let s = store(d(2026, 12, 14))
        s.replaceAll(with: backup.data)
        XCTAssertFalse(try Backup.decode(s.backup().encoded()).isPartial)
    }

    // MARK: Widget (FM3)

    func testWidgetShowsTheNumberOfTheMonthPage() throws {
        let s = store(d(2026, 12, 24))
        XCTAssertNil(WidgetSync.stand(s), "Noch nichts eingerichtet")
        s.setMonthlyIncome(2340)
        s.add(Entry(amount: 900, category: .groceries, date: d(2026, 12, 10)))
        let stand = try XCTUnwrap(WidgetSync.stand(s))
        XCTAssertNil(stand.hidden)
        XCTAssertEqual(stand.day(at: d(2026, 12, 24))?.amount, s.summary().perDay.money(s.currency))
        // Morgen rechnet die App mit einem Tag weniger, im Januar mit dem neuen Monat. Das Widget auch, ohne dass jemand die App öffnet.
        for day in [d(2026, 12, 25), d(2026, 12, 31), d(2027, 1, 2)] {
            let later = store(day, file: s.url.lastPathComponent)
            XCTAssertEqual(stand.day(at: day)?.amount, later.summary().perDay.money(s.currency), day.dayShort)
        }
        XCTAssertNil(stand.day(at: d(2027, 1, 20)), "Zu alt: lieber keine Zahl")
        s.add(Entry(amount: 2000, category: .other, date: d(2026, 12, 24)))
        let minus = try XCTUnwrap(WidgetSync.stand(s)?.day(at: d(2026, 12, 24)))
        XCTAssertTrue(minus.isMinus)
        XCTAssertEqual(minus.amount, s.summary().rest.balancePlain(s.currency))
    }

    /// Mit App-Sperre oder „Beträge verbergen“ steht kein Betrag in der Datei, nicht nur nicht auf dem Bild.
    func testNoAmountLeavesTheAppWhenLockedOrHidden() throws {
        let s = store(d(2026, 12, 24))
        s.setMonthlyIncome(2340)
        for key in [MRPrivacy.lockKey, MRPrivacy.hideKey] {
            UserDefaults.standard.set(true, forKey: key)
            let stand = try XCTUnwrap(WidgetSync.stand(s))
            XCTAssertTrue(stand.days.isEmpty, key)
            XCTAssertEqual(stand.hidden, T("widget.hidden"))
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("stand-\(UUID().uuidString).json")
            stand.write(url)
            XCTAssertEqual(QuedoStand.read(url), stand)
            QuedoStand.clear(url)
            XCTAssertNil(QuedoStand.read(url))
            UserDefaults.standard.removeObject(forKey: key)
        }
    }

    func testOnlyTheOwnLinkOpensThePad() throws {
        XCTAssertTrue(QuedoLink.opensPad(QuedoLink.pad))
        XCTAssertFalse(QuedoLink.opensPad(try XCTUnwrap(URL(string: "quedo://profil"))))
        XCTAssertFalse(QuedoLink.opensPad(try XCTUnwrap(URL(string: "https://ausgabe"))))
    }
}

import XCTest
@testable import Monatsrest

/// Kontoauszug einlesen (P2). Die Beispiele sind nach den Kopfzeilen der Banken nachgebaut, mit erfundenen Umsätzen.
final class StatementTests: XCTestCase {
    private let cal = Calendar.current

    private func d(_ y: Int, _ m: Int, _ day: Int) -> Date { cal.date(from: DateComponents(year: y, month: m, day: day, hour: 12))! }
    private func dec(_ text: String) -> Decimal { Decimal(string: text)! }

    private let sparkasse = """
    "Auftragskonto";"Buchungstag";"Valutadatum";"Buchungstext";"Verwendungszweck";"Glaeubiger ID";"Mandatsreferenz";"Kundenreferenz (End-to-End)";"Sammlerreferenz";"Lastschrift Ursprungsbetrag";"Auslagenersatz Ruecklastschrift";"Beguenstigter/Zahlungspflichtiger";"Kontonummer/IBAN";"BIC (SWIFT-Code)";"Betrag";"Waehrung";"Info"
    "DE00";"18.12.26";"18.12.26";"KARTENZAHLUNG";"2026-12-17T18:22 Debitk.";"";"";"";"";"";"";"Markt am Eck";"DE11";"XXXX";"-23,40";"EUR";"Umsatz gebucht"
    "DE00";"17.12.26";"17.12.26";"FOLGELASTSCHRIFT";"Beitrag Dezember; Rechnung 12";"";"";"";"";"";"";"Stadtwerke Nord";"DE12";"XXXX";"-1.064,00";"EUR";"Umsatz gebucht"
    "DE00";"19.12.26";"19.12.26";"KARTENZAHLUNG";"";"";"";"";"";"";"";"Kiosk";"DE13";"XXXX";"-2,00";"EUR";"Umsatz vorgemerkt"
    "DE00";"01.12.26";"01.12.26";"LOHN GEHALT";"Gehalt";"";"";"";"";"";"";"Firma Beispiel";"DE14";"XXXX";"2.340,55";"EUR";"Umsatz gebucht"
    """

    private let ing = """
    Umsatzanzeige;Datei erstellt am: 23.12.2026 10:11

    IBAN;DE00 0000 0000 0000
    Kontoname;Girokonto
    Zeitraum;01.12.2026 - 23.12.2026
    Saldo;1.234,56;EUR

    Buchung;Wertstellungsdatum;Auftraggeber/Empfänger;Buchungstext;Verwendungszweck;Saldo;Währung;Betrag;Währung
    22.12.2026;22.12.2026;Bäckerei Kranz;Lastschrift;Kartenzahlung;1.234,56;EUR;-4,60;EUR
    21.12.2026;21.12.2026;Lena Vogt;Gutschrift;Konzertkarten;1.239,16;EUR;45,00;EUR
    """

    private let dkb = """
    "Girokonto";"DE00 0000"
    "Kontostand vom 23.12.2026:";"1.234,56 €"
    ""
    "Buchungsdatum";"Wertstellung";"Status";"Zahlungspflichtige*r";"Zahlungsempfänger*in";"Verwendungszweck";"Umsatztyp";"IBAN";"Betrag (€)";"Gläubiger-ID";"Mandatsreferenz";"Kundenreferenz"
    "22.12.26";"22.12.26";"Gebucht";"Ich Selbst";"Drogerie Lindner";"VISA Debitkartenumsatz";"Ausgang";"DE1";"-11,35";"";"";""
    "20.12.26";"20.12.26";"Gebucht";"Tante Erna";"Ich Selbst";"Weihnachten";"Eingang";"DE2";"50";"";"";""
    "23.12.26";"";"Vorgemerkt";"Ich Selbst";"Kino";"";"Ausgang";"DE3";"-9";"";"";""
    """

    private let n26 = """
    "Booking Date","Value Date","Partner Name","Partner Iban",Type,"Payment Reference","Account Name","Amount (EUR)","Original Amount","Original Currency","Exchange Rate"
    2026-12-20,2026-12-20,"Café Ufer, Berlin",,Presentment,,"Main Account",-18.75,18.75,EUR,1
    2026-12-19,2026-12-19,Lena Vogt,DE1,Credit Transfer,"Danke ""für"" alles","Main Account",20.0,,,
    """

    private let camt = """
    <?xml version="1.0" encoding="UTF-8"?>
    <Document xmlns="urn:iso:std:iso:20022:tech:xsd:camt.053.001.08"><BkToCstmrStmt><Stmt>
    <Bal><Amt Ccy="EUR">1234.56</Amt><CdtDbtInd>CRDT</CdtDbtInd><Dt><Dt>2026-12-23</Dt></Dt></Bal>
    <Ntry><Amt Ccy="EUR">23.40</Amt><CdtDbtInd>DBIT</CdtDbtInd><Sts><Cd>BOOK</Cd></Sts><BookgDt><Dt>2026-12-18</Dt></BookgDt><ValDt><Dt>2026-12-19</Dt></ValDt>
    <NtryDtls><TxDtls><Amt Ccy="EUR">23.40</Amt><RltdPties><Dbtr><Pty><Nm>Ich Selbst</Nm></Pty></Dbtr><Cdtr><Pty><Nm>Markt am Eck</Nm></Pty></Cdtr></RltdPties>
    <RmtInf><Ustrd>Kartenzahlung</Ustrd></RmtInf></TxDtls></NtryDtls></Ntry>
    <Ntry><Amt Ccy="EUR">2340.55</Amt><CdtDbtInd>CRDT</CdtDbtInd><Sts>BOOK</Sts><BookgDt><Dt>2026-12-01</Dt></BookgDt>
    <NtryDtls><TxDtls><RltdPties><Dbtr><Nm>Firma Beispiel</Nm></Dbtr><Cdtr><Nm>Ich Selbst</Nm></Cdtr></RltdPties></TxDtls></NtryDtls></Ntry>
    <Ntry><Amt Ccy="EUR">5.00</Amt><CdtDbtInd>DBIT</CdtDbtInd><Sts><Cd>PDNG</Cd></Sts><BookgDt><Dt>2026-12-20</Dt></BookgDt></Ntry>
    </Stmt></BkToCstmrStmt></Document>
    """

    func testSparkasse() throws {
        let rows = try StatementReader.read(Data(sparkasse.utf8))
        XCTAssertEqual(rows.map(\.amount), [dec("-23.40"), dec("-1064"), dec("2340.55")])
        XCTAssertEqual(rows[0].name, "Markt am Eck")
        XCTAssertEqual(rows[1].purpose, "Beitrag Dezember; Rechnung 12")
        XCTAssertEqual(rows[0].date, d(2026, 12, 18))
        XCTAssertEqual(rows[0].currency, "EUR")
    }

    /// Zeilen vor der Tabelle, alte Windows-Kodierung und eine Saldo-Spalte, die nicht der Betrag ist.
    func testIng() throws {
        let raw = try XCTUnwrap(ing.data(using: .windowsCP1252))
        let rows = try StatementReader.read(raw)
        XCTAssertEqual(rows.count, 2)
        XCTAssertEqual(rows[0].name, "Bäckerei Kranz")
        XCTAssertEqual(rows[0].amount, dec("-4.60"))
        XCTAssertEqual(rows[1].amount, 45)
    }

    /// Beim Geldeingang zählt, wer gezahlt hat; Vorgemerktes bleibt draußen.
    func testDkb() throws {
        let rows = try StatementReader.read(Data(dkb.utf8))
        XCTAssertEqual(rows.map(\.name), ["Drogerie Lindner", "Tante Erna"])
        XCTAssertEqual(rows.map(\.amount), [dec("-11.35"), 50])
    }

    func testN26() throws {
        let rows = try StatementReader.read(Data(n26.utf8))
        XCTAssertEqual(rows[0].name, "Café Ufer, Berlin")
        XCTAssertEqual(rows[0].amount, dec("-18.75"))
        XCTAssertEqual(rows[1].purpose, "Danke \"für\" alles")
        XCTAssertEqual(rows[1].amount, 20)
    }

    func testCamt053() throws {
        let rows = try StatementReader.read(Data(camt.utf8))
        XCTAssertEqual(rows.map(\.amount), [dec("-23.40"), dec("2340.55")])
        XCTAssertEqual(rows.map(\.name), ["Markt am Eck", "Firma Beispiel"])
        XCTAssertEqual(rows[0].date, d(2026, 12, 18))
        XCTAssertEqual(rows[0].purpose, "Kartenzahlung")
    }

    func testOtherFilesAreRefusedWithAReason() {
        func failure(_ raw: Data) -> StatementReader.Failure? {
            do { _ = try StatementReader.read(raw) } catch { return error as? StatementReader.Failure }
            return nil
        }
        XCTAssertEqual(failure(Data("%PDF-1.7".utf8)), .pdf)
        XCTAssertEqual(failure(Data([0x50, 0x4B, 0x03, 0x04, 0x00])), .zip)
        XCTAssertEqual(failure(Data("Hallo Welt\nnoch eine Zeile".utf8)), .noTable)
        XCTAssertEqual(failure(Data()), .empty)
    }

    func testDatesAndAmounts() {
        XCTAssertEqual(StatementReader.date("18.12.26"), d(2026, 12, 18))
        XCTAssertEqual(StatementReader.date("2026-12-18"), d(2026, 12, 18))
        XCTAssertEqual(StatementReader.date("12/18/2026", monthFirst: true), d(2026, 12, 18))
        XCTAssertNil(StatementReader.date("31.02.2026"))
        XCTAssertNil(StatementReader.date("Summe"))
        XCTAssertEqual(StatementReader.signed("-1.234,56 €"), dec("-1234.56"))
        XCTAssertEqual(StatementReader.signed("12,50-"), dec("-12.50"))
        XCTAssertEqual(StatementReader.signed("+3.00"), 3)
        XCTAssertNil(StatementReader.signed("EUR"))
    }

    /// Zweimal einlesen ergibt keine Doppel, auch wenn sich zwei Dateien überschneiden oder zwei Umsätze gleich sind.
    @MainActor
    func testReadingTwiceAddsNothing() throws {
        let store = BudgetStore(fileName: "auszug-\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: store.url) }
        store.now = { self.d(2026, 12, 23) }
        let twin = StatementRow(date: d(2026, 12, 22), amount: dec("-2.90"), name: "Bus", purpose: "")
        var rows = try StatementReader.read(Data(sparkasse.utf8)) + [twin, twin]
        let first = StatementMatcher.suggestions(rows, entries: store.entries, fixed: store.fixed, currency: "EUR")
        XCTAssertEqual(first.filter(\.isOn).count, 5)
        XCTAssertEqual(Set(first.map(\.id)).count, 5)
        store.add(first.filter(\.isOn).map(\.entry))
        rows.append(StatementRow(date: d(2026, 12, 23), amount: dec("-7.10"), name: "Eisdiele", purpose: ""))
        let second = StatementMatcher.suggestions(rows, entries: store.entries, fixed: store.fixed, currency: "EUR")
        XCTAssertEqual(second.filter(\.isOn).map(\.row.name), ["Eisdiele"])
        XCTAssertEqual(second.filter { $0.match == .imported }.count, 5)
    }

    /// Schon Getipptes, Fixkosten und Gehalt zählen nicht doppelt.
    @MainActor
    func testStatementMatchesWhatIsAlreadyThere() throws {
        let store = BudgetStore(fileName: "auszug-\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: store.url) }
        store.now = { self.d(2026, 12, 23) }
        store.setMonthlyIncome(2340)
        store.upsertFixed(FixedCost(name: "Strom", amount: 1064, category: .energy, firstDue: d(2026, 12, 15)))
        store.add(Entry(amount: dec("23.40"), category: .groceries, date: d(2026, 12, 17), merchant: "Markt am Eck"))
        let before = store.summary().rest
        let rows = try StatementReader.read(Data(sparkasse.utf8))
        let list = StatementMatcher.suggestions(rows, entries: store.entries, fixed: store.fixed, currency: "EUR")
        XCTAssertEqual(list.first { $0.row.name == "Markt am Eck" }?.match, .booked("Markt am Eck"))
        store.add(list.filter(\.isOn).map(\.entry))
        XCTAssertTrue(try XCTUnwrap(store.fixedDues().first).booked)
        // Nur die 55 Cent mehr Gehalt ändern den Rest.
        XCTAssertEqual(store.summary().rest, before + dec("0.55"))
    }

    func testOtherCurrencyIsNotTaken() {
        let row = StatementRow(date: d(2026, 12, 1), amount: -10, name: "Shop", purpose: "", currency: "USD")
        let list = StatementMatcher.suggestions([row], entries: [], fixed: [], currency: "EUR")
        XCTAssertEqual(list[0].match, .currency("USD"))
        XCTAssertFalse(list[0].isOn)
    }

    func testCategorySuggestionLearnsFromEarlierEntries() {
        let row = StatementRow(date: d(2026, 12, 1), amount: -10, name: "Hofladen Meyer", purpose: "")
        XCTAssertEqual(StatementMatcher.category(for: row, entries: []), .other)
        let known = Entry(amount: 5, category: .groceries, date: d(2026, 11, 1), merchant: "Hofladen Meyer")
        XCTAssertEqual(StatementMatcher.category(for: row, entries: [known]), .groceries)
        XCTAssertEqual(StatementMatcher.category(for: StatementRow(date: d(2026, 12, 1), amount: -10, name: "Stadt-Apotheke", purpose: ""), entries: []), .health)
        var draft = StatementDraft(fileName: "a.csv", suggestions: StatementMatcher.suggestions(
            [row, StatementRow(date: d(2026, 12, 2), amount: -4, name: "Hofladen Meyer", purpose: "")], entries: [], fixed: [], currency: "EUR"))
        draft.setCategory(.groceries, for: draft.suggestions[0].id)
        XCTAssertEqual(draft.chosen.map(\.category), [.groceries, .groceries])
    }

    // MARK: Nichts zählt doppelt (M2, M3, K1)

    @MainActor
    private func store(_ now: Date) -> BudgetStore {
        let s = BudgetStore(fileName: "auszug-\(UUID().uuidString).json")
        let url = s.url
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        s.now = { now }
        return s
    }

    @MainActor
    private func suggest(_ rows: [StatementRow], _ s: BudgetStore) -> [StatementSuggestion] {
        StatementMatcher.suggestions(rows, entries: s.entries, fixed: s.fixed, currency: "EUR", monthStartDay: s.monthStartDay)
    }

    private func row(_ day: Date, _ amount: String, _ name: String, _ purpose: String = "") -> StatementRow {
        StatementRow(date: day, amount: dec(amount), name: name, purpose: purpose, currency: "EUR")
    }

    /// Miete unter „Fix“ abgehakt, dann der Auszug: Der Rest bleibt gleich.
    @MainActor
    func testHandTickedFixedCostIsNotCountedAgain() {
        let s = store(d(2026, 12, 23))
        s.setMonthlyIncome(2340)
        s.upsertFixed(FixedCost(name: "Miete", amount: 780, category: .housing, firstDue: d(2026, 12, 1)))
        s.bookFixed(s.fixedDues()[0])
        let rest = s.summary().rest
        let list = suggest([row(d(2026, 12, 3), "-780", "Hausverwaltung Nord")], s)
        XCTAssertEqual(list[0].match, .booked("Miete"))
        XCTAssertFalse(list[0].isOn)
        s.add(list.filter(\.isOn).map(\.entry))
        XCTAssertEqual(s.summary().rest, rest)
    }

    /// Zwei gleiche Beträge, einer davon abgehakt: Der offene Termin wird bezahlt, der andere erkannt.
    @MainActor
    func testTwoFixedCostsWithTheSameAmount() {
        let s = store(d(2026, 12, 23))
        s.upsertFixed(FixedCost(name: "Handy", amount: 15, category: .phone, firstDue: d(2026, 12, 10)))
        s.upsertFixed(FixedCost(name: "Verein", amount: 15, category: .leisure, firstDue: d(2026, 12, 12)))
        s.bookFixed(s.fixedDues()[0])
        let rest = s.summary().rest
        let list = suggest([row(d(2026, 12, 10), "-15", "Funk AG"), row(d(2026, 12, 12), "-15", "Sportverein")], s)
        XCTAssertEqual(list.filter(\.isOn).count, 1)
        s.add(list.filter(\.isOn).map(\.entry))
        XCTAssertEqual(s.summary().rest, rest)
        XCTAssertTrue(s.fixedDues().allSatisfy(\.booked))
    }

    /// Gehalt am 15., Monat beginnt am 1.: gehört zum geplanten Gehalt, egal an welchem Tag es kommt.
    @MainActor
    func testSalaryInTheMiddleOfTheMonthCountsOnce() {
        let s = store(d(2026, 12, 23))
        s.setMonthlyIncome(2340)
        for day in [8, 15, 24, 31] {
            let list = suggest([row(d(2026, 12, day), "2351.20", "Firma Beispiel", "Lohn")], s)
            guard case .fixed = list[0].match else { return XCTFail("Tag \(day): \(list[0].match)") }
        }
        let list = suggest([row(d(2026, 12, 15), "2351.20", "Firma Beispiel", "Lohn")], s)
        s.add(list.map(\.entry))
        XCTAssertEqual(s.summary().income, dec("2351.20"))
        // Der zweite gleiche Eingang im selben Monat ist echtes Geld.
        XCTAssertEqual(suggest([row(d(2026, 12, 20), "2351.20", "Firma Zwei")], s)[0].match, .new)
    }

    /// Weihnachtsgeld: weicht stark ab, also ohne Haken und mit Frage. Beide Antworten rechnen richtig.
    @MainActor
    func testUnusualSalaryAsksInsteadOfCountingTwice() throws {
        let s = store(d(2026, 12, 23))
        s.setMonthlyIncome(2340)
        let rows = [row(d(2026, 12, 15), "3900", "Firma Beispiel"), row(d(2026, 12, 16), "45", "Lena Vogt")]
        let list = suggest(rows, s)
        var salary = try XCTUnwrap(list.first { $0.row.amount == 3900 })
        guard case .ask(let q) = salary.match else { return XCTFail("\(salary.match)") }
        XCTAssertTrue(q.isIncome)
        XCTAssertFalse(salary.isOn)
        XCTAssertEqual(list.first { $0.row.amount == 45 }?.match, .new)
        var extra = salary
        extra.reply(.extra)
        XCTAssertTrue(extra.isOn)
        s.add(extra.entry)
        XCTAssertEqual(s.summary().income, 6240)
        s.delete(s.entries)
        salary.reply(.belongs(q.options[0], movesDay: false))
        s.add(salary.entry)
        XCTAssertEqual(s.summary().income, 3900)
    }

    /// Strom kostet diesmal etwas mehr als abgehakt: fragen, nicht zweimal abziehen.
    @MainActor
    func testSlightlyDifferentFixedCostAsks() throws {
        let s = store(d(2026, 12, 23))
        s.upsertFixed(FixedCost(name: "Strom", amount: 64, category: .energy, firstDue: d(2026, 12, 15)))
        var open = suggest([row(d(2026, 12, 16), "-66.10", "Stadtwerke Nord")], s)[0]
        let first = try XCTUnwrap(open.question?.options.first)
        XCTAssertTrue(open.isOpen)
        open.reply(.belongs(first, movesDay: false))
        XCTAssertEqual(open.entry.fixedID, s.fixed[0].id)
        s.bookFixed(s.fixedDues()[0])
        var paid = suggest([row(d(2026, 12, 16), "-66.10", "Stadtwerke Nord")], s)[0]
        paid.reply(.belongs(try XCTUnwrap(paid.question?.options.first), movesDay: false))
        XCTAssertFalse(paid.isOn)
        // Ein Einkauf in ähnlicher Höhe hat damit nichts zu tun.
        XCTAssertEqual(suggest([row(d(2026, 12, 16), "-66.10", "Markt am Eck")], s)[0].match, .new)
    }

    /// Strom steht „am 1.“, die Bank bucht am 15. ab (Prüfung 10, M1): gefragt wird immer, doppelt gezählt nie.
    @MainActor
    func testFixedCostOnAnotherDayAsksAndNeverCountsTwice() throws {
        for (paid, name) in [(false, "Stadtwerke Nord"), (true, "Stadtwerke Nord"), (false, "SWN GmbH"), (true, "SWN GmbH")] {
            let s = store(d(2026, 12, 23))
            SetupRow.apply(income: "2.340", startDay: 1, rows: [SetupRow(suggestion: .energy, amount: "64")], to: s)
            if paid { s.bookFixed(s.fixedDues()[0]) }
            let rest = s.summary().rest
            let list = suggest([row(d(2026, 12, 15), "-64", name)], s)
            guard case .ask(let q) = list[0].match else { return XCTFail("\(name): \(list[0].match)") }
            let option = q.options[0]
            XCTAssertEqual(q.options.count, 1)
            XCTAssertEqual(option.isPaid, paid)
            XCTAssertTrue(option.offersDay)
            XCTAssertFalse(list[0].isOn)
            // Ohne Antwort übernommen: nichts ändert sich.
            s.add(list.filter(\.isOn).map(\.entry))
            XCTAssertEqual(s.summary().rest, rest)
            // „Ja, und künftig am 15.“
            var draft = StatementDraft(fileName: "a.csv", suggestions: list)
            draft.reply(.belongs(option, movesDay: true), to: list[0].id)
            XCTAssertEqual(draft.chosen.count, paid ? 0 : 1)
            s.add(draft.chosen)
            let old = draft.dayMoves.compactMap { s.move($0) }
            XCTAssertEqual(old.count, 1)
            XCTAssertEqual(s.summary().rest, rest)
            let due = try XCTUnwrap(s.fixedDues().first)
            XCTAssertTrue(due.booked)
            XCTAssertEqual(cal.component(.day, from: due.due), 15)
            XCTAssertEqual(s.fixedDues().count, 1)
            // Derselbe Auszug noch einmal bringt nichts Neues.
            XCTAssertFalse(suggest([row(d(2026, 12, 15), "-64", name)], s)[0].isOn)
            // „Rückgängig“ legt den alten Tag zurück.
            for cost in old { s.upsertFixed(cost) }
            XCTAssertEqual(cal.component(.day, from: s.fixedDues()[0].due), 1)
            // „Nein“ zählt extra.
            var extra = list[0]
            extra.reply(.extra)
            XCTAssertTrue(extra.isOn)
            XCTAssertNil(extra.dayMove)
            XCTAssertNil(extra.entry.fixedID)
        }
    }

    // MARK: Fragen: Auswahl, zurücknehmen, offen lassen (Prüfung 11, K1 bis K4)

    /// Zwei Verträge zu 12,99 € am 1., die Bank bucht am 15. unter fremdem Namen.
    @MainActor
    private func twoContracts(booked: Bool) -> (BudgetStore, StatementDraft) {
        let s = store(d(2026, 12, 23))
        s.setMonthlyIncome(2000)
        for name in ["Streaming", "Musik-Abo"] {
            s.upsertFixed(FixedCost(name: name, amount: dec("12.99"), category: .subscriptions, firstDue: d(2026, 12, 1)))
        }
        if booked { for due in s.fixedDues() { s.bookFixed(due) } }
        let rows = [row(d(2026, 12, 15), "-12.99", "SK Medien"), row(d(2026, 12, 16), "-12.99", "Ton AG")]
        return (s, StatementDraft(fileName: "a.csv", suggestions: suggest(rows, s)))
    }

    /// Beide Verträge stehen zur Wahl; was in einer Zeile gewählt ist, fehlt in der anderen, bis die Antwort zurückgenommen wird.
    @MainActor
    func testTwoEqualContractsAreBothOffered() throws {
        let (s, start) = twoContracts(booked: false)
        var draft = start
        let first = try XCTUnwrap(draft.suggestions.first { $0.row.name == "SK Medien" }), second = try XCTUnwrap(draft.suggestions.first { $0.row.name == "Ton AG" })
        XCTAssertEqual(draft.options(for: first.id).map(\.name), ["Streaming", "Musik-Abo"])
        XCTAssertEqual(draft.options(for: second.id).map(\.name), ["Streaming", "Musik-Abo"])
        XCTAssertEqual(StatementSuggestion.ask(try XCTUnwrap(first.question), draft.options(for: first.id)), T("statement.ask.which"))
        draft.reply(.belongs(draft.options(for: first.id)[1], movesDay: false), to: first.id)
        XCTAssertEqual(draft.options(for: second.id).map(\.name), ["Streaming"])
        XCTAssertEqual(StatementSuggestion.ask(try XCTUnwrap(second.question), draft.options(for: second.id)), T("statement.ask.cost", "Streaming"))
        draft.reply(nil, to: first.id)
        XCTAssertEqual(draft.options(for: second.id).count, 2)
        // Der richtige Vertrag wird bezahlt, der Rest bleibt gleich.
        let rest = s.summary().rest
        draft.reply(.belongs(draft.options(for: first.id)[1], movesDay: false), to: first.id)
        _ = s.take(draft)
        XCTAssertEqual(s.summary().rest, rest)
        XCTAssertEqual(s.fixedDues().filter(\.booked).map(\.cost.name), ["Musik-Abo"])
    }

    /// Drei gleiche Zahlungen, zwei Verträge: Die dritte ist eine eigene Ausgabe und fragt nicht.
    @MainActor
    func testNeverMoreQuestionsThanContracts() {
        let (s, _) = twoContracts(booked: false)
        let list = suggest([14, 15, 16].map { row(d(2026, 12, $0), "-12.99", "Laden \($0)") }, s)
        XCTAssertEqual(list.filter(\.isOpen).count, 2)
        XCTAssertEqual(list.filter { $0.match == .new && $0.isOn }.count, 1)
    }

    /// Steht der Name in der Bankzeile, wird nur nach diesem Vertrag gefragt, auch wenn ein anderer gleich viel kostet.
    @MainActor
    func testNameInTheRowBeatsTheSameKind() {
        let (s, _) = twoContracts(booked: false)
        guard case .ask(let q) = suggest([row(d(2026, 12, 15), "-12.99", "SK Medien", "Musik-Abo Dezember")], s)[0].match else { return XCTFail() }
        XCTAssertEqual(q.options.map(\.name), ["Musik-Abo"])
        // Auch nah am Termin gehört die Zahlung zum Vertrag mit dem Namen, nicht zum zuerst eingetragenen.
        XCTAssertEqual(suggest([row(d(2026, 12, 2), "-12.99", "SK Medien", "Musik-Abo Dezember")], s)[0].entry.merchant, "Musik-Abo")
    }

    /// Antwort geben, zurücknehmen, neu geben: Die Zeile ist danach genau wie vorher.
    @MainActor
    func testAnswerCanBeTakenBack() throws {
        let s = store(d(2026, 12, 23))
        s.upsertFixed(FixedCost(name: "Strom", amount: 64, category: .energy, firstDue: d(2026, 12, 1)))
        var draft = StatementDraft(fileName: "a.csv", suggestions: suggest([row(d(2026, 12, 15), "-64", "Stadtwerke Nord")], s))
        let before = draft.suggestions[0]
        let option = try XCTUnwrap(before.question?.options.first)
        XCTAssertEqual(draft.open, 1)
        draft.reply(.extra, to: before.id)
        XCTAssertEqual(draft.open, 0)
        XCTAssertEqual(draft.chosen.count, 1)
        XCTAssertNil(draft.chosen[0].fixedID)
        XCTAssertEqual(draft.asked.count, 1, "Die beantwortete Zeile behält ihren Platz")
        draft.reply(nil, to: before.id)
        XCTAssertEqual(draft.suggestions[0], before)
        XCTAssertTrue(draft.chosen.isEmpty)
        draft.reply(.belongs(option, movesDay: true), to: before.id)
        XCTAssertEqual(draft.chosen.first?.fixedID, s.fixed[0].id)
        XCTAssertEqual(draft.dayMoves.count, 1)
        draft.reply(.belongs(option, movesDay: false), to: before.id)
        XCTAssertTrue(draft.dayMoves.isEmpty)
        draft.reply(nil, to: before.id)
        XCTAssertTrue(draft.dayMoves.isEmpty)
        XCTAssertEqual(draft.open, 1)
    }

    /// Offene Fragen werden gezählt, nicht gebucht, und kommen beim nächsten Einlesen wieder.
    @MainActor
    func testOpenQuestionsAreNamedAndComeBack() {
        let s = store(d(2026, 12, 23))
        s.setMonthlyIncome(2340)
        let rows = [row(d(2026, 12, 15), "3900", "Firma Beispiel"), row(d(2026, 12, 16), "-5", "Kiosk")]
        let draft = StatementDraft(fileName: "a.csv", suggestions: suggest(rows, s))
        XCTAssertEqual(draft.open, 1)
        XCTAssertEqual(draft.newCount, 1)
        XCTAssertEqual(draft.doubtfulCount, 1)
        _ = s.take(draft)
        XCTAssertEqual(s.entries.map(\.merchant), ["Kiosk"])
        XCTAssertEqual(StatementDraft(fileName: "a.csv", suggestions: suggest(rows, s)).open, 1)
    }

    /// „Ja“ zu schon Abgehaktem wird gemerkt (K4): Derselbe Auszug fragt nicht noch einmal. „Rückgängig“ vergisst es wieder.
    @MainActor
    func testYesToATickedCostIsRemembered() throws {
        let s = store(d(2026, 12, 23))
        s.setMonthlyIncome(2000)
        s.upsertFixed(FixedCost(name: "Strom", amount: 64, category: .energy, firstDue: d(2026, 12, 1)))
        s.bookFixed(s.fixedDues()[0])
        let rest = s.summary().rest
        let rows = [row(d(2026, 12, 15), "-64", "SWN GmbH")]
        var draft = StatementDraft(fileName: "a.csv", suggestions: suggest(rows, s))
        draft.reply(.belongs(try XCTUnwrap(draft.suggestions[0].question?.options.first), movesDay: false), to: draft.suggestions[0].id)
        XCTAssertTrue(draft.chosen.isEmpty)
        XCTAssertEqual(draft.paid.count, 1)
        XCTAssertEqual(draft.knownCount, 1)
        let back = s.take(draft)
        XCTAssertEqual(s.entries.count, 1)
        XCTAssertEqual(s.entries[0].bankKey, draft.suggestions[0].id)
        XCTAssertEqual(suggest(rows, s)[0].match, .imported)
        XCTAssertEqual(s.summary().rest, rest)
        XCTAssertTrue(s.fixedDues()[0].booked)
        back()
        XCTAssertNil(s.entries[0].bankKey)
        guard case .ask = suggest(rows, s)[0].match else { return XCTFail() }
    }

    /// Von Hand 64,00 € abgehakt, die Bank bucht 72,10 €: Nach „Ja, gehört dazu“ gilt ihr Betrag, für Rest, Topf und Vergleich (M2).
    /// Zurücknehmen stellt alles wieder her.
    @MainActor
    func testYesTakesTheAmountOfTheBank() throws {
        let s = store(d(2026, 12, 23))
        s.setMonthlyIncome(2000)
        s.setPot(.energy, limit: 100)
        s.upsertFixed(FixedCost(name: "Strom", amount: 64, category: .energy, firstDue: d(2026, 12, 15)))
        s.bookFixed(s.fixedDues()[0])
        XCTAssertEqual(s.summary().rest, 1936)
        let before = s.data
        let rows = [row(d(2026, 12, 16), "-72.10", "Stadtwerke Nord")]
        var draft = StatementDraft(fileName: "a.csv", suggestions: suggest(rows, s))
        let id = draft.suggestions[0].id
        let option = try XCTUnwrap(draft.suggestions[0].question?.options.first)
        XCTAssertTrue(option.isPaid)
        // Antwort vor dem Übernehmen zurückgenommen: Es ändert sich nichts.
        draft.reply(.belongs(option, movesDay: false), to: id)
        XCTAssertEqual(draft.paid.map { $0.amount }, [dec("72.10")])
        draft.reply(nil, to: id)
        XCTAssertTrue(draft.paid.isEmpty)
        draft.reply(.belongs(option, movesDay: false), to: id)
        let back = s.take(draft)
        XCTAssertEqual(s.entries.count, 1)
        XCTAssertEqual(s.summary().rest, dec("1927.90"))
        XCTAssertEqual(s.ramp().rest.last, dec("1927.90"))
        XCTAssertEqual(s.fixedDues()[0].amount, dec("72.10"))
        XCTAssertEqual(s.remaining(s.pots[0]), dec("27.90"))
        XCTAssertEqual(s.comparison(s.currentMonth).now, 0, "Fixkosten bleiben aus dem Vergleich draußen")
        XCTAssertEqual(suggest(rows, s)[0].match, .imported)
        // Ohne den Vertrag zählt die Zahlung als Ausgabe, auch im Vergleich mit dem Betrag der Bank.
        let contract = try XCTUnwrap(s.fixed.first { !$0.isIncome })
        s.deleteFixed(contract)
        XCTAssertEqual(s.comparison(s.currentMonth).now, dec("72.10"))
        s.upsertFixed(contract)
        back()
        XCTAssertEqual(s.data, before)
        XCTAssertEqual(s.summary().rest, 1936)
        XCTAssertEqual(s.remaining(s.pots[0]), 36)
    }

    /// Abgehakt mit 64,00 €, danach der Vertrag auf 72,10 € geändert, die Bank bucht 72,10 €: Das passt zum Vertrag, aber nicht zur
    /// Buchung. Es wird gefragt, und „Ja“ übernimmt den Betrag der Bank (N1).
    @MainActor
    func testChangedContractAsksWhenTheBookingDiffers() throws {
        let s = store(d(2026, 12, 23))
        s.setMonthlyIncome(2000)
        s.upsertFixed(FixedCost(name: "Strom", amount: 64, category: .energy, firstDue: d(2026, 12, 15)))
        s.bookFixed(s.fixedDues()[0])
        var contract = try XCTUnwrap(s.fixed.first { !$0.isIncome })
        contract.amount = dec("72.10")
        s.upsertFixed(contract)
        XCTAssertEqual(s.summary().rest, 1936, "Gebucht bleibt, was abgehakt wurde")
        let before = s.data
        let rows = [row(d(2026, 12, 16), "-72.10", "Nordlicht", "Strom Dezember")]
        var draft = StatementDraft(fileName: "a.csv", suggestions: suggest(rows, s))
        let option = try XCTUnwrap(draft.suggestions[0].question?.options.first)
        XCTAssertTrue(option.isPaid)
        XCTAssertEqual(option.amount, 64)
        XCTAssertEqual(draft.open, 1)
        draft.reply(.belongs(option, movesDay: false), to: draft.suggestions[0].id)
        let back = s.take(draft)
        XCTAssertEqual(s.entries.count, 1)
        XCTAssertEqual(s.summary().rest, dec("1927.90"))
        XCTAssertEqual(suggest(rows, s)[0].match, .imported)
        back()
        XCTAssertEqual(s.data, before)
        // Bucht die Bank, was abgehakt ist, bleibt es ohne Frage erkannt.
        XCTAssertEqual(suggest([row(d(2026, 12, 16), "-64", "Nordlicht", "Strom Dezember")], s)[0].match, .booked("Strom"))
        // Noch offen gilt weiter der Betrag des Vertrags.
        s.unbookFixed(s.fixedDues()[0])
        guard case .fixed = suggest(rows, s)[0].match else { return XCTFail() }
    }

    /// Dasselbe mit neuem Abbuchungstag: Betrag, Tag und Kennung gehen zusammen hin und zurück.
    @MainActor
    func testYesWithANewDayTakesTheAmountToo() throws {
        let s = store(d(2026, 12, 23))
        s.setMonthlyIncome(2000)
        s.upsertFixed(FixedCost(name: "Strom", amount: 64, category: .energy, firstDue: d(2026, 12, 1)))
        s.bookFixed(s.fixedDues()[0])
        let before = s.data
        var draft = StatementDraft(fileName: "a.csv", suggestions: suggest([row(d(2026, 12, 15), "-72.10", "Nordlicht", "Strom Dezember")], s))
        draft.reply(.belongs(try XCTUnwrap(draft.suggestions[0].question?.options.first), movesDay: true), to: draft.suggestions[0].id)
        let back = s.take(draft)
        XCTAssertEqual(s.summary().rest, dec("1927.90"))
        XCTAssertEqual(cal.component(.day, from: s.fixedDues()[0].due), 15)
        XCTAssertTrue(s.fixedDues()[0].booked)
        back()
        XCTAssertEqual(s.data, before)
    }

    /// „vielleicht schon da“ ohne Haken wird nicht gebucht und darum mitgezählt (K2).
    @MainActor
    func testMaybeRowsAreNamedAsOpen() {
        let s = store(d(2026, 12, 23))
        s.add(Entry(amount: dec("23.40"), category: .groceries, date: d(2026, 12, 20)))
        var draft = StatementDraft(fileName: "a.csv", suggestions: suggest([row(d(2026, 12, 19), "-23.40", "Markt am Eck")], s))
        XCTAssertEqual(draft.suggestions[0].match, .maybe)
        XCTAssertEqual(draft.open, 1)
        XCTAssertTrue(draft.chosen.isEmpty)
        draft.suggestions[0].isOn = true
        XCTAssertEqual(draft.open, 0)
        XCTAssertEqual(draft.chosen.count, 1)
    }

    /// Zahlung am 31.12. für den 1.1.: Der Name in der Bankzeile zählt mehr als der eigene Monat (K3). Das Gehalt bleibt in seinem Monat.
    @MainActor
    func testNameBeatsTheMonthAtItsEnd() {
        let s = store(d(2026, 12, 31))
        s.upsertFixed(FixedCost(name: "Netflix", amount: dec("12.99"), category: .subscriptions, firstDue: d(2026, 10, 28)))
        s.upsertFixed(FixedCost(name: "Spotify", amount: dec("12.99"), category: .subscriptions, firstDue: d(2026, 10, 1)))
        let list = suggest([row(d(2026, 12, 31), "-12.99", "Spotify AB")], s)
        guard case .fixed(_, let due, let name) = list[0].match else { return XCTFail("\(list[0].match)") }
        XCTAssertEqual(name, "Spotify")
        XCTAssertEqual(cal.component(.month, from: due), 1)
        // Beide in einer Datei: jede zu ihrem Vertrag.
        let two = suggest([row(d(2026, 12, 31), "-12.99", "Spotify AB"), row(d(2026, 12, 29), "-12.99", "Netflix")], s)
        XCTAssertEqual(two.map(\.entry.merchant), ["Spotify", "Netflix"])
        s.upsertFixed(FixedCost(name: "Gehalt", amount: 2340, category: .income, firstDue: d(2026, 10, 1), isIncome: true))
        guard case .fixed(_, let payday, _) = suggest([row(d(2026, 12, 31), "2340", "Firma Beispiel", "Gehalt Dezember")], s)[0].match else { return XCTFail() }
        XCTAssertEqual(cal.component(.month, from: payday), 12)
    }

    /// „Rückgängig“ nach einem ganzen Auszug: Buchungen, Abbuchungstag und Rest sind wie vorher.
    @MainActor
    func testUndoAfterAStatementRestoresEverything() {
        let (s, start) = twoContracts(booked: true)
        var draft = start
        let before = s.data
        for q in draft.suggestions where q.isOpen { draft.reply(.belongs(draft.options(for: q.id)[0], movesDay: true), to: q.id) }
        XCTAssertEqual(draft.open, 0)
        let back = s.take(draft)
        XCTAssertNotEqual(s.data, before)
        back()
        XCTAssertEqual(s.data, before)
    }

    /// Eine echte zweite gleiche Zahlung verschwindet nie: Ein Termin fragt nur einmal, die andere Zeile bleibt neu.
    @MainActor
    func testSecondEqualPaymentStaysVisible() {
        let s = store(d(2026, 12, 23))
        s.upsertFixed(FixedCost(name: "Strom", amount: 64, category: .energy, firstDue: d(2026, 12, 1)))
        let list = suggest([row(d(2026, 12, 14), "-64", "Schuhhaus"), row(d(2026, 12, 15), "-64", "Stadtwerke Nord")], s)
        // Gefragt wird beim deutlicheren Umsatz, auch wenn der andere näher liegt.
        guard case .ask = list.first(where: { $0.row.name == "Stadtwerke Nord" })?.match else { return XCTFail() }
        XCTAssertEqual(list.first { $0.row.name == "Schuhhaus" }?.match, .new)
        XCTAssertTrue(list.first { $0.row.name == "Schuhhaus" }?.isOn == true)
        // Im Nachbarmonat gibt es keinen Termin, der fragen könnte.
        XCTAssertEqual(suggest([row(d(2026, 11, 14), "-64", "Schuhhaus")], s)[0].match, .new)
    }

    /// Von Hand abgehakt, und ein fremder Name bucht denselben Betrag: fragen statt still als erledigt ablegen.
    @MainActor
    func testUnrelatedPaymentNextToATickedCostAsks() {
        let s = store(d(2026, 12, 23))
        s.upsertFixed(FixedCost(name: "Handy", amount: 15, category: .phone, firstDue: d(2026, 12, 10)))
        s.bookFixed(s.fixedDues()[0])
        var lunch = suggest([row(d(2026, 12, 11), "-15", "Pizzeria Lago")], s)[0]
        guard case .ask(let q) = lunch.match else { return XCTFail("\(lunch.match)") }
        XCTAssertTrue(q.options[0].isPaid)
        XCTAssertFalse(q.options[0].offersDay)
        lunch.reply(.extra)
        s.add(lunch.entry)
        XCTAssertEqual(s.summary().spent, 15)
    }

    /// Preiserhöhung über 15 %: Der Name genügt für die Frage (K2).
    @MainActor
    func testSameNameAlwaysAsks() {
        let s = store(d(2026, 12, 23))
        s.upsertFixed(FixedCost(name: "Strom", amount: 64, category: .energy, firstDue: d(2026, 12, 1)))
        guard case .ask = suggest([row(d(2026, 12, 2), "-98.50", "Nordlicht", "Strom Nachzahlung")], s)[0].match else { return XCTFail() }
        XCTAssertEqual(suggest([row(d(2026, 12, 2), "-98.50", "Stadtwerke Nord")], s)[0].match, .new)
    }

    /// Gestern gekauft, erst heute mit „Heute“ getippt (K1): vielleicht dieselbe Zahlung, ohne Haken.
    @MainActor
    func testTypedLaterThanBookedIsOnlySuggested() {
        let s = store(d(2026, 12, 23))
        s.add(Entry(amount: dec("23.40"), category: .groceries, date: d(2026, 12, 20)))
        let cases: [(Int, StatementSuggestion.Match)] = [(20, .booked(Category.groceries.title)), (19, .maybe), (18, .maybe), (17, .new)]
        for (day, match) in cases {
            let found = suggest([row(d(2026, 12, day), "-23.40", "Markt am Eck")], s)[0]
            XCTAssertEqual(found.match, match, "Tag \(day)")
            XCTAssertEqual(found.isOn, match == .new)
        }
        // Zwei Umsätze, eine getippte Ausgabe: Der zweite bleibt neu.
        let two = suggest([row(d(2026, 12, 19), "-23.40", "Markt am Eck"), row(d(2026, 12, 18), "-23.40", "Kino")], s)
        XCTAssertEqual(two.filter { $0.match == .maybe }.count, 1)
        XCTAssertEqual(two.filter(\.isOn).count, 1)
    }

    /// „Umsatzart“ ist keine Betragsspalte, und eine leere Betragsspalte verdeckt Soll und Haben nicht (K6).
    func testKindColumnIsNotTheAmount() throws {
        try check("""
        Buchungstag;Umsatzart;Empfänger;Verwendungszweck;Soll;Haben
        18.12.2026;Kartenzahlung;Markt am Eck;Einkauf;23,40;
        01.12.2026;Gutschrift;Firma Beispiel;Lohn;;2.340,55
        """, ["Markt am Eck", "Firma Beispiel"], ["-23.40", "2340.55"])
        try check("""
        Buchungstag;Empfänger;Betrag;Soll;Haben
        18.12.2026;Markt am Eck;;23,40;
        """, ["Markt am Eck"], ["-23.40"])
        try check("""
        Buchungstag;Empfänger;Umsatz (EUR)
        18.12.2026;Markt am Eck;-23,40
        """, ["Markt am Eck"], ["-23.40"])
    }

    /// Derselbe Zeitraum erst als CSV, dann als CAMT: Was auf Tag und Betrag passt, kommt ohne Haken.
    @MainActor
    func testSamePeriodFromAnotherFileFormatIsOnlySuggested() throws {
        let s = store(d(2026, 12, 23))
        s.add(suggest(try StatementReader.read(Data(sparkasse.utf8)), s).filter(\.isOn).map(\.entry))
        let count = s.entries.count
        let list = suggest(try StatementReader.read(Data(camt.utf8)), s)
        XCTAssertEqual(list.map(\.match), [.maybe, .maybe])
        s.add(list.filter(\.isOn).map(\.entry))
        XCTAssertEqual(s.entries.count, count)
    }

    /// Zwei echte gleiche Buchungen bleiben möglich, auch wenn die erste schon übernommen ist.
    @MainActor
    func testTwoRealEqualPaymentsStay() {
        let s = store(d(2026, 12, 23))
        let bus = row(d(2026, 12, 22), "-2.90", "Bus")
        s.add(suggest([bus], s).map(\.entry))
        let list = suggest([bus, bus], s)
        XCTAssertEqual(list.filter(\.isOn).count, 1)
        s.add(list.filter(\.isOn).map(\.entry))
        XCTAssertEqual(s.summary().spent, dec("5.80"))
    }

    // MARK: Banken anderer Länder (M4). Überschriften aus offenen Programmen, die diese Dateien lesen (APP.md), Umsätze erfunden.

    private func check(_ text: String, _ names: [String], _ amounts: [String], encoding: String.Encoding = .utf8, file: StaticString = #filePath,
                       line: UInt = #line) throws {
        let rows = try StatementReader.read(try XCTUnwrap(text.data(using: encoding)))
        XCTAssertEqual(rows.map(\.name), names, file: file, line: line)
        XCTAssertEqual(rows.map(\.amount), amounts.map(dec), file: file, line: line)
        XCTAssertEqual(rows.first?.date, d(2026, 12, 18), file: file, line: line)
    }

    func testDutchBanks() throws {
        try check("""
        "Datum";"Naam / Omschrijving";"Rekening";"Tegenrekening";"Code";"Af Bij";"Bedrag (EUR)";"Mutatiesoort";"Mededelingen"
        "20261218";"Bakker Jansen";"NL00";"";"BA";"Af";"4,60";"Betaalautomaat";"Pasvolgnr"
        "20261201";"Bedrijf BV";"NL00";"NL11";"OV";"Bij";"2.340,55";"Overschrijving";"Salaris"
        """, ["Bakker Jansen", "Bedrijf BV"], ["-4.60", "2340.55"])
        try check("""
        "IBAN/BBAN","Munt","BIC","Volgnr","Datum","Rentedatum","Bedrag","Saldo na trn","Tegenrekening IBAN/BBAN","Naam tegenpartij","Naam uiteindelijke partij","Naam initiërende partij","BIC tegenpartij","Code","Batch ID","Transactiereferentie","Machtigingskenmerk","Incassant ID","Betalingskenmerk","Omschrijving-1","Omschrijving-2","Omschrijving-3","Reden retour","Oorspr bedrag","Oorspr munt","Koers"
        "NL00","EUR","RABO","1","2026-12-18","2026-12-18","-23,40","+100,00","","Markt op de Hoek","","","","bc","","","","","","Betaalautomaat"," ","","","","",""
        """, ["Markt op de Hoek"], ["-23.40"], encoding: .windowsCP1252)
        try check("""
        KNAB EXPORT;;;;;;;;;;;;;;;;
        Rekeningnummer;Transactiedatum;Valutacode;CreditDebet;Bedrag;Tegenrekeningnummer;Tegenrekeninghouder;Valutadatum;Betaalwijze;Omschrijving;Type betaling;Machtigingsnummer;Incassant ID;Adres;Referentie;Boekdatum;
        NL00;18-12-2026;EUR;D;12,50;NL11;Fietsenmaker;18-12-2026;iDEAL;Reparatie;;;;;;18-12-2026;
        NL00;19-12-2026;EUR;C;50,00;NL11;Tante Truus;19-12-2026;;Kerst;;;;;;19-12-2026;
        """, ["Fietsenmaker", "Tante Truus"], ["-12.50", "50"])
    }

    func testFrenchBanks() throws {
        try check("""
        Téléchargement du 23/12/2026;
        Solde au 23/12/2026 1 234,56 €

        Date;Libellé;Débit euros;Crédit euros;
        18/12/2026;"PAIEMENT PAR CARTE Boulangerie Petit";4,60;;
        01/12/2026;"VIREMENT Société Exemple";;2 340,55;
        """, ["PAIEMENT PAR CARTE Boulangerie Petit", "VIREMENT Société Exemple"], ["-4.60", "2340.55"], encoding: .windowsCP1252)
        try check("""
        dateOp;dateVal;label;category;categoryParent;supplierFound;amount;comment;accountNum;accountLabel;accountbalance
        2026-12-18;2026-12-18;"VIR SEPA Loyer";"Virements émis";"Virements émis";"loyer";-1 568,13;;000;"Compte";1 718,70
        """, ["VIR SEPA Loyer"], ["-1568.13"])
        try check("""
        Date de l'opération;Libellé;Détail de l'écriture;Montant de l'opération;Devise
        18/12/2026;CARTE Librairie;CARTE X1234 Librairie du Port;-19,00;EUR
        """, ["CARTE Librairie"], ["-19"])
    }

    func testItalianBanks() throws {
        try check("""
        Data contabile,Data operazione,Descrizione,Accrediti in valuta,Accrediti,Addebiti in valuta,Addebiti
        20/12/2026,18/12/2026,Pagamento Panificio Rossi,,,,"-4,60"
        01/12/2026,01/12/2026,Stipendio Ditta Esempio,,"2.340,55",,
        """, ["Pagamento Panificio Rossi", "Stipendio Ditta Esempio"], ["-4.60", "2340.55"])
        try check("""
        Data Operazione;Data Valuta;Entrate;Uscite;Descrizione;Descrizione Completa
        18/12/2026;18/12/2026;;-12,50;Pagamento Visa Debit;Libreria del Porto Genova
        """, ["Libreria del Porto Genova"], ["-12.50"])
    }

    func testSpanishBanks() throws {
        try check("""
        Fecha operación;Fecha valor;Concepto;Importe;Saldo;Divisa
        18/12/2026;19/12/2026;Compra Panadería Sol;-4,60;1.234,56;EUR
        01/12/2026;01/12/2026;Nómina Empresa Ejemplo;2.340,55;1.239,16;EUR
        """, ["Compra Panadería Sol", "Nómina Empresa Ejemplo"], ["-4.60", "2340.55"])
        try check("""
        Fecha;Descripción;Cargo;Abono;Saldo
        18/12/2026;Farmacia Central;8,95;;100,00
        """, ["Farmacia Central"], ["-8.95"])
    }

    func testPortugueseBank() throws {
        try check("""
        Consultar saldos e movimentos à ordem - 23-12-2026
        Conta ;0000 - EUR - Conta Extracto

        Data mov. ;Data valor ;Descrição ;Débito ;Crédito ;Saldo contabilístico ;Saldo disponível ;Categoria ;
        18-12-2026;18-12-2026;COMPRA Padaria Sol ;4,60;;1.234,56;1.234,56;Diversos;
        01-12-2026;01-12-2026;TFI Empresa Exemplo ;;2.340,55;1.239,16;1.239,16;Diversos;
        """, ["COMPRA Padaria Sol", "TFI Empresa Exemplo"], ["-4.60", "2340.55"], encoding: .windowsCP1252)
    }

    func testPolishBanks() throws {
        try check("""
        mBank S.A. Bankowość Detaliczna;
        #Za okres:;
        01.12.2026;23.12.2026;

        #Data operacji;#Opis operacji;#Rachunek;#Kategoria;#Kwota;#Saldo po operacji;
        2026-12-18;"ŻABKA Kraków  ZAKUP PRZY UŻYCIU KARTY";"eKonto";"Żywność";-4,60 PLN;1 234,56 PLN;
        2026-12-01;"Przykładowa Firma  PRZELEW";"eKonto";"Wpływy";12 340,55 PLN;1 239,16 PLN;
        """, ["ŻABKA Kraków ZAKUP PRZY UŻYCIU KARTY", "Przykładowa Firma PRZELEW"], ["-4.60", "12340.55"], encoding: .windowsCP1250)
        try check("""
        "Data operacji","Data waluty","Typ transakcji","Kwota","Waluta","Saldo po transakcji","Opis transakcji","","",""
        "2026-12-18","2026-12-17","Płatność kartą","-64.10","PLN","+100.00","Tytuł: 000000","Lokalizacja: Adres: Piekarnia Róża Miasto: Kraków Kraj: POLSKA","Data wykonania: 2026-12-17",""
        "2026-12-17","2026-12-17","Przelew na konto","+6600.00","PLN","+164.10","Rachunek nadawcy: 00","Nazwa nadawcy: PRZYKŁADOWA FIRMA","Tytuł: Pensja",""
        """, ["Piekarnia Róża", "PRZYKŁADOWA FIRMA"], ["-64.10", "6600"], encoding: .windowsCP1250)
        try check("""
        Kryteria transakcji: 01.12.2026
        Data transakcji;Data księgowania;Nazwa nadawcy;Nazwa odbiorcy;Szczegóły transakcji;Kwota operacji;Waluta operacji;Kwota w walucie rachunku;Waluta rachunku;Numer rachunku nadawcy;Numer rachunku odbiorcy
        18-12-2026;18-12-2026;Jan Przykład;Księgarnia;Zakup;-5,00;EUR;-21,50;PLN;00;11
        """, ["Księgarnia"], ["-21.50"])
    }

    /// Eine abgebrochene CAMT-Datei wird abgelehnt, statt still nur den Anfang zu übernehmen (K2).
    func testCutOffCamtFileIsRefused() {
        let half = String(camt.prefix(camt.count * 2 / 3))
        XCTAssertThrowsError(try StatementReader.read(Data(half.utf8))) { error in
            XCTAssertEqual(error as? StatementReader.Failure, .cut)
        }
    }

    func testDayWithoutSeparators() {
        XCTAssertEqual(StatementReader.date("20261218"), d(2026, 12, 18))
        XCTAssertNil(StatementReader.date("20261318"))
    }
}

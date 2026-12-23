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
}

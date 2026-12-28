import XCTest
@testable import Handfest

/// Wächter zur Nachprüfung vom 28.12.2026 (N3–N6, K1–K4, K6, K7, K9, K10): Skonto, 0 %, Leistungsdatum, altes Datum, Nummern.
/// Ohne Oberfläche; was im fertigen PDF steht, prüft `NachpruefungBlattTests`.
@MainActor
final class NachpruefungTests: XCTestCase {
    private typealias Cases = EInvoiceCases

    #if canImport(UIKit)
    override func setUp() async throws { LanguageSettings.shared.select(.de) }  // Vergleich mit den deutschen Texten
    override func tearDown() async throws { LanguageSettings.shared.select(.system) }
    #endif

    private func date(_ month: Int, _ day: Int, year: Int = 2026) -> Date { Cases.date(year, month, day) }

    /// Nur der Tag zählt, nicht die Uhrzeit.
    private func day(_ date: Date?) -> String? { date.map(XRechnungCII.germanDate) }

    private func sample(_ name: String) throws -> EInvoiceCases.Sample { try XCTUnwrap(Cases.all().first { $0.name == name }) }

    private func current(_ doc: BillingDocument, _ store: BillingStore) throws -> BillingDocument { try XCTUnwrap(store.document(doc.id)) }

    private func gaps(_ doc: BillingDocument, _ store: BillingStore) -> [ChecklistItem.Key] {
        store.checks(for: doc).filter { !$0.ok }.map(\.key)
    }

    // MARK: N3 Skonto

    /// 214,20 € mit 2 % in 10 Tagen: 4,28 € Abzug, 209,92 € bis zum 11.12.
    func testSkontoIsTheSameOnPaperAndInTheEInvoice() throws {
        let sample = try sample("skonto")
        let text = try XCTUnwrap(sample.document.skontoText(money: { Money.germanText($0) + " €" }, date: XRechnungCII.germanDate))
        for part in ["11.12.2026", "2 % Skonto", "4,28 €", "209,92 €"] { XCTAssertTrue(text.contains(part), part + " fehlt: " + text) }
        XCTAssertTrue(sample.xml.contains("<ram:Description>#SKONTO#TAGE=10#PROZENT=2.00#\nBei Zahlung bis 11.12.2026 2 % Skonto (4,28 EUR), "
            + "zu zahlen dann 209,92 EUR. Sonst zahlbar bis 15.12.2026.</ram:Description>"), sample.xml)
        XCTAssertFalse(sample.xml.contains("ohne Abzug"))
        XCTAssertTrue(sample.xml.contains("<ram:DuePayableAmount>214.20</ram:DuePayableAmount>"), "Skonto ändert die Rechnung nicht")
        XCTAssertEqual(sample.document.totals.dueCents, 21_420)
    }

    /// Schlussrechnung: Skonto auf das, was noch zu zahlen ist (149,94 €; 2,5 % = 3,75 €).
    func testSkontoOfTheFinalInvoiceCountsFromTheRest() throws {
        let sample = try sample("schlussrechnung-skonto")
        XCTAssertEqual(sample.document.skonto?.cents(of: sample.document.totals.dueCents), 375)
        XCTAssertTrue(sample.xml.contains("#SKONTO#TAGE=7#PROZENT=2.50#\n"))
        XCTAssertTrue(sample.xml.contains("(3,75 EUR), zu zahlen dann 146,19 EUR"))
    }

    func testWithoutSkontoNothingChanges() throws {
        let sample = try sample("standard")
        XCTAssertNil(sample.document.skontoText(money: { "\($0)" }, date: XRechnungCII.germanDate))
        XCTAssertTrue(sample.xml.contains("<ram:Description>Zahlbar ohne Abzug bis 15.12.2026</ram:Description>"))
        XCTAssertFalse(sample.xml.contains("SKONTO"))
    }

    func testSkontoOnlyInTheNoteIsPointedOutAndNotContradicted() throws {
        let store = Cases.store()
        var doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        doc.note = "2 % Skonto bei Zahlung innerhalb von 10 Tagen."
        store.save(doc)
        func now() throws -> SendSituation { SendSituation(doc: try current(doc, store), checks: store.checks(for: doc), today: date(12, 1)) }
        XCTAssertTrue(try now().skontoOnlyInNote)
        XCTAssertEqual(try now().step, .send, "ein Hinweis, keine Sperre")
        let xml = XRechnungCII.xml(for: doc, company: store.company)
        XCTAssertTrue(xml.contains("<ram:Description>Zahlbar bis 15.12.2026</ram:Description>"))
        XCTAssertFalse(xml.contains("ohne Abzug"))
        doc.skonto = Skonto()
        store.save(doc)
        XCTAssertFalse(try now().skontoOnlyInNote)
        doc.skonto = nil
        doc.note = "Kein Skonto."
        XCTAssertFalse(doc.hasSkontoOnlyInNote)
        XCTAssertTrue(XRechnungCII.xml(for: doc, company: store.company).contains("Zahlbar ohne Abzug bis"))
    }

    func testSkontoMustMakeSense() {
        let store = Cases.store()
        var doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        XCTAssertFalse(store.checks(for: doc).contains { $0.key == .skonto }, "ohne Skonto keine zusätzliche Zeile")
        doc.skonto = Skonto(basisPoints: 200, days: 14)
        XCTAssertEqual(gaps(doc, store), [])
        for wrong in [Skonto(basisPoints: 200, days: 15), Skonto(basisPoints: 0, days: 10), Skonto(basisPoints: 200, days: 0)] {
            doc.skonto = wrong
            XCTAssertEqual(gaps(doc, store), [.skonto], "\(wrong)")
        }
        doc.dueDate = date(12, 8)
        XCTAssertEqual(Skonto.suggested(for: doc), Skonto(basisPoints: 200, days: 7), "nie länger als das Zahlungsziel")
    }

    func testCopyKeepsSkontoAndStornoDoesNot() throws {
        let store = Cases.store()
        var doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        doc.skonto = Skonto(basisPoints: 300, days: 5)
        store.save(doc)
        store.markSent(doc.id, date: date(12, 1))
        XCTAssertEqual(store.duplicate(doc.id, date: date(12, 2))?.skonto, doc.skonto)
        XCTAssertNil(store.cancel(doc.id, date: date(12, 3))?.skonto)
    }

    // MARK: N4 Steuersatz 0 %

    func testEveryTaxRateIsInTheSums() throws {
        let store = Cases.store()
        var doc = Cases.document(.invoice, in: store, items: Cases.simpleItems(tax: .zero))
        XCTAssertEqual(DocumentSums(doc).head, [
            DocumentSums.Row(title: "Netto", cents: 18_000), DocumentSums.Row(title: "MwSt. 0 % auf 180,00 €", cents: 0)
        ])
        XCTAssertEqual(doc.zeroRateText, "Steuersatz 0 % nach § 12 Abs. 3 UStG (Photovoltaikanlage).")
        XCTAssertTrue(XRechnungCII.xml(for: doc, company: store.company).contains("Steuersatz 0 % nach § 12 Abs. 3 UStG"))
        doc.items += Cases.simpleItems()
        XCTAssertEqual(DocumentSums(doc).head.map(\.title), ["Netto", "MwSt. 19 % auf 180,00 €", "MwSt. 0 % auf 180,00 €"])
        doc.note = "Umsatzsteuer 0 % gemäß § 12 Absatz 3 UStG"
        XCTAssertNil(doc.zeroRateText, "steht schon in der Notiz")
        doc.items = Cases.simpleItems(tax: .reverseCharge)
        XCTAssertEqual(DocumentSums(doc).head.last?.title, "Ohne MwSt. (§ 13b UStG) auf 180,00 €")
        XCTAssertNil(doc.zeroRateText)
        doc.items = Cases.simpleItems(tax: .smallBusiness)
        XCTAssertEqual(DocumentSums(doc).head.last?.title, "Ohne MwSt. (§ 19 UStG) auf 180,00 €")
        XCTAssertEqual([TaxRate.full, .reduced, .zero, .reverseCharge, .smallBusiness].map(\.shortText), ["19 %", "7 %", "0 %", "§ 13b", "§ 19"])
    }

    // MARK: N5 Abschlag vor der Arbeit

    func testPartialBeforeTheWorkInventsNoServiceDate() throws {
        let store = Cases.store()
        var offer = Cases.document(.offer, in: store, items: Cases.simpleItems())
        let partial = try XCTUnwrap(store.partialInvoice(from: offer.id, basisPoints: 3_000, date: date(12, 2)))
        XCTAssertNil(partial.serviceDate)
        XCTAssertTrue(partial.isServicePending)
        XCTAssertEqual(gaps(partial, store), [])
        let xml = XRechnungCII.xml(for: partial, company: store.company)
        XCTAssertFalse(xml.contains("ActualDeliverySupplyChainEvent"))
        XCTAssertTrue(xml.contains("Die Leistung ist noch nicht erbracht."))
        store.markSent(partial.id, date: date(12, 2))
        let storno = try XCTUnwrap(store.cancel(partial.id, date: date(12, 3)))
        XCTAssertTrue(storno.isServicePending, "der Storno erfindet auch keines")
        XCTAssertTrue(try XCTUnwrap(store.duplicate(partial.id, date: date(12, 4))).isServicePending)
        // Steht im Angebot ein Tag, gilt er; die Schlussrechnung hat immer einen.
        offer.serviceDate = date(11, 30)
        store.save(offer)
        let known = try XCTUnwrap(store.partialInvoice(from: offer.id, basisPoints: 1_000, date: date(12, 5)))
        XCTAssertEqual(known.serviceDate, offer.serviceDate)
        XCTAssertFalse(known.isServicePending)
        XCTAssertNotNil(store.convertToInvoice(offer.id, date: date(12, 16))?.serviceDate)
    }

    func testOrdinaryInvoiceStillNeedsAServiceDate() {
        let store = Cases.store()
        var doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        doc.serviceDate = nil
        XCTAssertEqual(gaps(doc, store), [.serviceDate])
    }

    // MARK: N6 Altes Datum

    /// Entwurf vom 1.12., gesendet am 28.12.: erst fragen, dann Datum und Fälligkeit zusammen rücken.
    func testOldDraftIsAskedForAndMovesWithItsDueDate() throws {
        let store = Cases.store()
        let doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        func now(_ day: Date) throws -> SendSituation { SendSituation(doc: try current(doc, store), checks: store.checks(for: doc), today: day) }
        XCTAssertFalse(try now(date(12, 1)).isOld)
        XCTAssertTrue(try now(date(12, 28)).isOld)
        let moved = try XCTUnwrap(store.moveToToday(doc.id, today: date(12, 28)))
        XCTAssertEqual(day(moved.issueDate), "28.12.2026")
        XCTAssertEqual(day(moved.dueDate), "11.01.2027", "14 Tage wie vorher")
        XCTAssertEqual(moved.number, doc.number)
        XCTAssertEqual(moved.serviceDate, doc.serviceDate, "der Leistungstag bleibt")
        XCTAssertFalse(try now(date(12, 28)).isOld)
        store.markSent(doc.id, date: date(12, 28))
        XCTAssertEqual(DocumentStatus.of(try current(doc, store), today: date(12, 28)), .sent, "nicht gleich überfällig")
        XCTAssertFalse(try now(date(12, 30)).isOld, "gesendet ist gesendet")
        XCTAssertNil(store.moveToToday(doc.id, today: date(12, 30)))
        XCTAssertEqual(day(try current(doc, store).issueDate), "28.12.2026")
    }

    func testOldOfferKeepsItsPeriodOfValidity() throws {
        let store = Cases.store()
        let offer = Cases.document(.offer, in: store, items: Cases.simpleItems())
        XCTAssertTrue(offer.hasOldDate(today: date(12, 2)))
        XCTAssertEqual(day(store.moveToToday(offer.id, today: date(12, 11))?.dueDate), "10.01.2027", "wieder 30 Tage")
    }

    // MARK: K1 bis K4

    func testOfferWithASentPartialStays() throws {
        let store = Cases.store()
        let offer = Cases.document(.offer, in: store, items: Cases.simpleItems())
        let partial = try XCTUnwrap(store.partialInvoice(from: offer.id, basisPoints: 3_000, date: date(12, 2)))
        XCTAssertTrue(store.rights(for: offer).delete, "ein Entwurf hält nichts fest")
        store.markSent(partial.id, date: date(12, 2))
        XCTAssertFalse(store.rights(for: offer).delete)
        XCTAssertFalse(store.delete(offer.id))
        XCTAssertEqual(store.convertToInvoice(offer.id, date: date(12, 16))?.totals.dueCents, 14_994, "der Abschlag wird abgezogen")
        let other = Cases.document(.offer, in: store, items: Cases.simpleItems())
        let cancelled = try XCTUnwrap(store.partialInvoice(from: other.id, basisPoints: 3_000, date: date(12, 2)))
        store.markSent(cancelled.id, date: date(12, 2))
        store.cancel(cancelled.id, date: date(12, 3))
        XCTAssertTrue(store.delete(other.id), "nach dem Storno geht es wieder")
    }

    func testCSVHoldsNoDrafts() {
        let store = Cases.store()
        let sent = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        store.markSent(sent.id, date: date(12, 1))
        let draft = Cases.document(.invoice, in: store, items: Cases.items())
        let csv = CSVExport.invoices(store.documents, year: 2026)
        XCTAssertTrue(csv.contains(sent.number))
        XCTAssertFalse(csv.contains(draft.number))
        XCTAssertEqual(CSVExport.years([draft]), [])
        store.addPayment(Payment(date: date(12, 2), amountCents: 100), to: draft.id)
        XCTAssertTrue(CSVExport.invoices(store.documents, year: 2026).contains(draft.number), "mit Geldeingang gehört sie dazu")
    }

    func testStornoFileAsksForNoPayment() throws {
        let stornos = Cases.all().filter { $0.document.cancelsNumber != nil }
        XCTAssertGreaterThan(stornos.count, 4)
        for sample in stornos {
            XCTAssertTrue(sample.xml.contains("<ram:TypeCode>381</ram:TypeCode>"), sample.name)
            for word in ["ahlbar", "IBANID", "DueDateDateTime", "SKONTO"] { XCTAssertFalse(sample.xml.contains(word), sample.name + ": " + word) }
            XCTAssertTrue(sample.xml.contains("Es ist nichts zu überweisen."), sample.name)
        }
    }

    func testNumbersFromADamagedFileStayTaken() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("handfest-nummern-\(UUID().uuidString).json")
        defer { for file in [url, BillingStore.backupURL(for: url)] { try? FileManager.default.removeItem(at: file) } }
        try Data(#"{"documents":[{"number":"RE-2026-007"},{"number" : "2026\/17"}],"usedNumbers":["R 5\"a","2025\/3"],"#.utf8).write(to: url)
        let store = BillingStore(fileURL: url)
        XCTAssertEqual(Set(store.data.usedNumbers), ["RE-2026-007", "2026/17", "R 5\"a", "2025/3"])
        store.saveCompany(Cases.company())
        var doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        XCTAssertEqual(doc.number, "RE-2026-008")
        XCTAssertEqual(gaps(doc, store), [])
        for old in ["RE-2026-007", "2026/17", " re-2026-007 "] {
            doc.number = old
            XCTAssertEqual(gaps(doc, store), [.number], old)
        }
    }

    func testOwnTakenNumberIsNotADuplicate() throws {
        let store = Cases.store()
        let doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        store.markSent(doc.id, date: date(12, 1))
        XCTAssertEqual(gaps(try current(doc, store), store), [])
        let paid = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        let payment = Payment(date: date(12, 2), amountCents: 100)
        store.addPayment(payment, to: paid.id)
        store.removePayment(payment.id, from: paid.id)
        XCTAssertEqual(gaps(try current(paid, store), store), [], "wieder Entwurf, aber die Nummer ist seine")
        XCTAssertTrue(store.delete(paid.id))
        var next = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        next.number = paid.number
        XCTAssertEqual(gaps(next, store), [.number], "eine vergebene Nummer kommt nie wieder")
    }

    // MARK: K6 Eigenes Nummernformat

    func testOwnNumberFormatIsContinued() {
        func next(_ last: String, year: Int = 2026, _ existing: [String] = []) -> String? {
            Numbering.next(after: last, lastYear: 2026, year: year, existing: existing)
        }
        XCTAssertEqual(next("2026/17"), "2026/18")
        XCTAssertEqual(next("17/2026"), "18/2026")
        XCTAssertEqual(next("26-017"), "26-018")
        XCTAssertEqual(next("R 99"), "R 100")
        XCTAssertEqual(next("2026"), "2027", "eine einzige Zahl ist der Zähler")
        XCTAssertEqual(next("2026/2027"), "2026/2028")
        XCTAssertEqual(next("2026/17", ["2026/20", "2026/9", "2025/99"]), "2026/21", "die höchste zählt")
        XCTAssertEqual(next("2026/17", year: 2027), "2027/1")
        XCTAssertEqual(next("RE26-017a", year: 2027), "RE27-001a")
        XCTAssertEqual(next("2027/3"), "2027/4", "schon mit dem neuen Jahr begonnen")
        XCTAssertNil(next("Rechnung"))
        XCTAssertNil(next("12345678901234567890"))
    }

    func testStoreContinuesTheLastFormatPerKind() {
        let store = Cases.store()
        var doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        XCTAssertEqual(store.nextNumber(for: .invoice, date: date(12, 5)), "RE-2026-002", "das Format der App bleibt")
        doc.number = "2026/17"
        store.save(doc)
        XCTAssertEqual(store.nextNumber(for: .invoice, date: date(12, 5)), "2026/18")
        XCTAssertEqual(store.nextNumber(for: .invoice, date: date(1, 5, year: 2027)), "2027/1")
        XCTAssertEqual(store.nextNumber(for: .offer, date: date(12, 5)), "AN-2026-001")
        store.markSent(doc.id, date: date(12, 5))
        XCTAssertEqual(store.cancel(doc.id, date: date(12, 6))?.number, "2026/18")
        XCTAssertEqual(store.lastInvoiceNumber, "2026/18")
    }

    /// „25/26“, „26/26“ → „27/26“: Wo das Jahr steht, sagen die früheren Nummern.
    func testNumberBeforeTheYearIsRecognised() {
        func groups(_ last: String, _ earlier: [(String, Int)] = [], year: Int = 2026) -> [Int] {
            Numbering.yearGroups(in: last, year: year, earlier: earlier.map { (number: $0.0, year: $0.1) })
        }
        XCTAssertEqual(groups("26/26", [("25/26", 2026)]), [1])
        XCTAssertEqual(groups("26/26", [("26/25", 2026)]), [0])
        XCTAssertEqual(groups("26/26", [("26/25", 2025)]), [1], "die 26. aus 2025")
        XCTAssertEqual(groups("27/27", [("26/27", 2027), ("27/26", 2026)], year: 2027), [1], "die jüngere entscheidet")
        XCTAssertEqual(groups("26/26", [("25/25", 2025), ("R 25-26", 2026)]), [0, 1], "anderes Format und Gleichstand helfen nicht")
        XCTAssertEqual(groups("26/26"), [0, 1])
        XCTAssertEqual(groups("26/017"), [0])
        XCTAssertEqual(groups("17/26"), [1])
        XCTAssertEqual(groups("26/2026"), [1])
        XCTAssertEqual(groups("2026/2027"), [0])
        XCTAssertEqual(groups("26"), [])
    }

    func testStoreCountsNumberSlashYearThroughTheYearNumber() {
        let store = Cases.store()
        var doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        doc.number = "24/26"
        store.save(doc)
        var numbers = [doc.number]
        for _ in 0..<4 { numbers.append(Cases.document(.invoice, in: store, items: Cases.simpleItems()).number) }
        XCTAssertEqual(numbers, ["24/26", "25/26", "26/26", "27/26", "28/26"])
        XCTAssertNil(store.numberQuestion(date: date(12, 5)))
        XCTAssertEqual(store.nextNumber(for: .invoice, date: date(1, 5, year: 2027)), "1/27")
    }

    /// „A-12-25“ → „A-12-26“ → „A-12-27“: Der Zähler wird nicht zum Jahr, nur weil er bei der Jahreszahl ankommt.
    func testCounterReachingTheYearNumberStaysTheCounter() {
        for (start, expected, nextYear) in [
            ("A-12-24", ["A-12-25", "A-12-26", "A-12-27", "A-12-28"], "A-12-29"),
            ("2612-25", ["2612-26", "2612-27", "2612-28", "2612-29"], "2612-30"),
            ("26-25", ["26-26", "26-27", "26-28", "26-29"], "27-1"),
            ("24/26", ["25/26", "26/26", "27/26", "28/26"], "1/27"),
        ] {
            let store = Cases.store()
            var doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
            doc.number = start
            store.save(doc)
            let numbers = (0..<4).map { _ in Cases.document(.invoice, in: store, items: Cases.simpleItems()).number }
            XCTAssertEqual(numbers, expected)
            XCTAssertNil(store.numberQuestion(date: date(12, 5)), start)
            XCTAssertEqual(store.nextNumber(for: .invoice, date: date(1, 5, year: 2027)), nextYear)
        }
        func groups(_ last: String, _ earlier: [(String, Int)], year: Int) -> [Int] {
            Numbering.yearGroups(in: last, year: year, earlier: earlier.map { (number: $0.0, year: $0.1) })
        }
        XCTAssertEqual(groups("A-12-27", [("A-12-25", 2026), ("A-12-26", 2026)], year: 2027), [], "auch über den Jahreswechsel")
        XCTAssertEqual(groups("1/27", [("39/26", 2026), ("40/26", 2027)], year: 2027), [1], "neues Jahr, die letzte alte Nummer am 2. Januar")
        XCTAssertEqual(groups("1/27", [("1/26", 2026)], year: 2027), [1], "eine Rechnung im Jahr")
    }

    func testAmbiguousNumberIsAskedOnceAndNeverRepeats() throws {
        for (group, expected, nextYear) in [(0, "26/27", "27/1"), (1, "27/26", "1/27")] {
            let store = Cases.store()
            var doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
            doc.number = "26/26"
            store.save(doc)
            let question = try XCTUnwrap(store.numberQuestion(date: date(12, 5)))
            XCTAssertEqual(question.number, "26/26")
            XCTAssertEqual(question.options.map(\.next), ["26/27", "27/26"])
            store.answer(question, with: question.options[group])
            XCTAssertNil(store.numberQuestion(date: date(12, 5)), "nur einmal")
            XCTAssertEqual(store.nextNumber(for: .invoice, date: date(12, 5)), expected)
            XCTAssertEqual(store.nextNumber(for: .invoice, date: date(1, 5, year: 2027)), nextYear)
            // Die Antwort bleibt gespeichert; ältere Dateien ohne das Feld laden weiter.
            let raw = try JSONEncoder().encode(store.data)
            XCTAssertEqual(try JSONDecoder().decode(BillingData.self, from: raw).numberYearGroups, store.data.numberYearGroups)
            var json = try XCTUnwrap(JSONSerialization.jsonObject(with: raw) as? [String: Any])
            json["numberYearGroups"] = nil
            XCTAssertEqual(try JSONDecoder().decode(BillingData.self, from: JSONSerialization.data(withJSONObject: json)).numberYearGroups, [:])
        }
        // Keine doppelte Nummer, auch wenn die nächste schon vergeben ist, für jedes Format und jeden Jahreswechsel.
        for start in ["26/26", "26-026", "1/26", "26/1", "25/26", "R26.26", "2026/2026", "26/26/26"] {
            for answer in 0...1 {
                let store = Cases.store()
                var doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
                doc.number = start
                store.save(doc)
                if let question = store.numberQuestion(date: date(12, 5)) { store.answer(question, with: question.options[answer]) }
                for run in 0..<60 {
                    let day = run < 30 ? date(12, 5) : Cases.date(2027, 1, 5)
                    var next = store.draft(.invoice, date: day)
                    next.items = Cases.simpleItems()
                    store.save(next)
                }
                let all = store.documents.map(\.number)
                XCTAssertEqual(Set(all).count, 61, start + " " + all.joined(separator: ", "))
            }
        }
    }

    // MARK: K7 Zeitraum

    func testServicePeriodIsInTheFileInsteadOfADay() throws {
        let sample = try sample("null-prozent-zeitraum")
        XCTAssertEqual(sample.document.serviceText(XRechnungCII.germanDate), "23.11.2026 – 27.11.2026")
        XCTAssertFalse(sample.xml.contains("ActualDeliverySupplyChainEvent"))
        let period = sample.xml.components(separatedBy: "<ram:BillingSpecifiedPeriod>").dropFirst().first?
            .components(separatedBy: "</ram:BillingSpecifiedPeriod>").first ?? ""
        XCTAssertTrue(period.contains(">20261123<") && period.contains(">20261127<"), period)
        let store = Cases.store()
        var doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        doc.serviceEnd = date(11, 1)
        XCTAssertEqual(gaps(doc, store), [.serviceDate], "Ende vor dem Beginn")
        doc.serviceEnd = doc.serviceDate
        XCTAssertNil(doc.servicePeriod, "ein Tag ist kein Zeitraum")
        XCTAssertEqual(gaps(doc, store), [])
    }

    // MARK: K9 und K10 Angebote

    func testEmptyOfferIsNotReadyToSend() throws {
        let store = BillingStore(fileURL: nil)
        var offer = store.draft(.offer, date: date(12, 1))
        func now() -> SendSituation { SendSituation(doc: offer, checks: store.checks(for: offer), today: date(12, 1)) }
        XCTAssertEqual(now().step, .fix(.sellerName))
        store.saveCompany(Cases.company())
        XCTAssertEqual(now().step, .fix(.items))
        XCTAssertFalse(now().allowsPDFOnly)
        offer.items = [LineItem(title: "Vorschlag", unitPriceCents: 100, isSuggestion: true)]
        XCTAssertEqual(now().step, .fix(.items), "ein Vorschlag allein genügt nicht")
        offer.items += Cases.simpleItems()
        XCTAssertEqual(now().step, .send, "ein Kunde ist beim Angebot nicht Pflicht")
        offer.items = []
        offer.sentAt = date(12, 1)
        XCTAssertEqual(now().step, .send, "schon gesendete gehen weiter noch einmal hinaus")
    }

    func testSentOfferChangesItsLetterheadWithItsTax() throws {
        let store = Cases.store()
        let offer = Cases.document(.offer, in: store, items: Cases.simpleItems())
        store.markSent(offer.id, date: date(12, 1))
        var company = Cases.company(smallBusiness: true)
        company.party.name = "Kraus klein"
        store.saveCompany(company)
        let after = try current(offer, store)
        XCTAssertEqual(after.totals.taxCents, 0)
        XCTAssertEqual(store.issuer(for: after), company)
        // Nur der Name geändert: Das gesendete Angebot behält seinen Briefkopf.
        company.party.name = "Kraus neu"
        store.saveCompany(company)
        XCTAssertEqual(store.issuer(for: try current(offer, store)).party.name, "Kraus klein")
        // Aus einer älteren Fassung gespeichert: beim Laden berichtigt.
        var old = after
        old.issuer = Cases.company()
        let data = BillingData.stored(documents: [old], company: company).migrated()
        XCTAssertEqual(data.documents.first?.issuer, company)
    }

    /// Dokumente aus früheren Fassungen kennen die neuen Felder nicht.
    func testOldDocumentsLoadWithoutTheNewFields() throws {
        let doc = Cases.document(.invoice, in: Cases.store(), items: Cases.simpleItems())
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(doc)) as? [String: Any])
        for key in ["skonto", "serviceEnd", "servicePending", "registeredNumber"] { json[key] = nil }
        XCTAssertEqual(try JSONDecoder().decode(BillingDocument.self, from: JSONSerialization.data(withJSONObject: json)), doc)
    }
}

private extension BillingData {
    static func stored(documents: [BillingDocument], company: Company) -> BillingData {
        var data = BillingData()
        data.documents = documents
        data.company = company
        return data
    }
}

import XCTest
@testable import Handfest

/// Skonto beim Zahlungseingang: Der Abzug bleibt nicht als offener Rest stehen, steht getrennt von Geld und Rechnung und geht
/// je Steuersatz auf den Cent auf.
@MainActor
final class SkontoZahlungTests: XCTestCase {
    private typealias Cases = EInvoiceCases

    override func setUp() async throws { await MainActor.run { LanguageSettings.shared.select(.de) } }

    private func date(_ month: Int, _ day: Int) -> Date { Cases.date(2026, month, day) }

    /// Gesendete Rechnung vom 1. Dezember, 2 % in 10 Tagen: 214,20 €, mit Skonto 209,92 €, letzter Tag 11. Dezember.
    private func sent(_ store: BillingStore, items: [LineItem]? = nil, skonto: Skonto? = Skonto(basisPoints: 200, days: 10)) -> UUID {
        var doc = store.draft(.invoice, date: date(12, 1))
        doc.customer = Cases.customer()
        doc.items = items ?? Cases.simpleItems()
        doc.skonto = skonto
        store.save(doc)
        store.markSent(doc.id, date: date(12, 1))
        return doc.id
    }

    private func gross(_ parts: [Deduction.Part]) -> Int { parts.reduce(0) { $0 + $1.netCents + $1.taxCents } }

    private func rows(_ store: BillingStore) -> [[String]] {
        CSVExport.invoices(store.documents, year: 2026).components(separatedBy: "\r\n").dropFirst().filter { !$0.isEmpty }
            .map { $0.components(separatedBy: ";") }
    }

    func testDiscountedAmountIsOfferedOnlyWithinTheTerm() throws {
        let store = Cases.store()
        let id = sent(store)
        let doc = try XCTUnwrap(store.document(id))
        XCTAssertEqual(doc.skontoOffer(on: date(12, 11))?.payCents, 20_992)
        XCTAssertNil(doc.skontoOffer(on: date(12, 12)))
        XCTAssertEqual(doc.skontoOutcome(paying: 20_992, on: date(12, 11)), .granted(428))
        XCTAssertEqual(doc.skontoOutcome(paying: 20_992, on: date(12, 12)), .ask(428), "zu spät: der Nutzer entscheidet")
        XCTAssertEqual(doc.skontoOutcome(paying: 20_900, on: date(12, 5)), .ask(520), "anderer Betrag")
        XCTAssertEqual(doc.skontoOutcome(paying: 21_420, on: date(12, 5)), .none)
        XCTAssertEqual(doc.skontoOutcome(paying: 10_000, on: date(12, 5)), .none, "die Hälfte ist eine Teilzahlung")
        let plain = try XCTUnwrap(store.document(sent(store, skonto: nil)))
        XCTAssertNil(plain.skontoOffer(on: date(12, 2)))
        XCTAssertEqual(plain.skontoOutcome(paying: 20_992, on: date(12, 2)), .none, "ohne Vereinbarung wird nicht gefragt")
    }

    func testPaidWithSkontoLeavesNothingOpenAndTheInvoiceUnchanged() throws {
        let store = Cases.store()
        let id = sent(store)
        let before = try XCTUnwrap(store.document(id))
        let xml = XRechnungCII.xml(for: before.asIssued, company: store.issuer(for: before))
        store.markPaid(id, date: date(12, 8), withSkonto: true)
        let doc = try XCTUnwrap(store.document(id))
        XCTAssertEqual(doc.paidCents, 20_992)
        XCTAssertEqual(doc.grantedSkontoCents, 428)
        XCTAssertEqual(doc.totals.dueCents, 0)
        XCTAssertEqual(DocumentStatus.of(doc, today: date(12, 31)), .paid, "kein überfälliger Rest")
        XCTAssertEqual(store.openSummary(today: date(12, 31)).open, 0)
        XCTAssertEqual(store.paidThisYear(today: date(12, 31)), 20_992, "nur echtes Geld")
        XCTAssertEqual(doc.asIssued.payments, [], "auf der gestellten Rechnung steht weder Zahlung noch Skonto")
        XCTAssertEqual(XRechnungCII.xml(for: doc.asIssued, company: store.issuer(for: doc)), xml)
        XCTAssertEqual(doc.totals.grossCents, 21_420)
        let sums = DocumentSums(doc)
        XCTAssertEqual(sums.rest.last?.cents, -428)
        XCTAssertEqual(sums.total.cents, 0)
        // Gespeichert und wieder geladen; Zahlungen älterer Fassungen kennen das Feld nicht.
        XCTAssertEqual(try JSONDecoder().decode(BillingDocument.self, from: JSONEncoder().encode(doc)), doc)
        let old = try JSONEncoder().encode(Payment(date: date(12, 8), amountCents: 5))
        XCTAssertFalse(String(decoding: old, as: UTF8.self).contains("skonto"))
        XCTAssertNil(try JSONDecoder().decode(Payment.self, from: old).skontoCents)
    }

    /// Erst am 14. nachgetragen, das Geld kam aber rechtzeitig mit Abzug: Auch nach der Frist wird gefragt.
    func testAfterTheTermTheAppStillAsks() throws {
        let store = Cases.store()
        let id = sent(store)
        var doc = try XCTUnwrap(store.document(id))
        XCTAssertEqual(doc.openSkonto, 428)
        XCTAssertEqual(doc.suggestedSkontoDay(today: date(12, 14)).days(to: date(12, 11)), 0, "Vorschlag: letzter Tag der Frist")
        XCTAssertEqual(doc.suggestedSkontoDay(today: date(12, 5)).days(to: date(12, 5)), 0, "in der Frist: heute")
        // „Mit Skonto“, Zahltag auf den 9. gesetzt.
        store.markPaid(id, date: date(12, 9), withSkonto: true)
        doc = try XCTUnwrap(store.document(id))
        XCTAssertEqual([doc.paidCents, doc.grantedSkontoCents, doc.totals.dueCents], [20_992, 428, 0])
        XCTAssertEqual(doc.lastPaymentDate.days(to: date(12, 9)), 0)
        XCTAssertNil(doc.openSkonto, "eindeutig, keine Frage mehr")
        // Dasselbe mit einem Zahltag nach der Frist: Der Nutzer hat es so gewollt.
        let late = sent(store)
        store.markPaid(late, date: date(12, 14), withSkonto: true)
        XCTAssertEqual(store.document(late)?.grantedSkontoCents, 428)
        // „Voller Betrag“.
        let full = sent(store)
        store.markPaid(full, date: date(12, 14))
        XCTAssertEqual(store.document(full)?.paidCents, 21_420)
        XCTAssertEqual(store.document(full)?.grantedSkontoCents, 0)
        XCTAssertNil(try XCTUnwrap(store.document(sent(store, skonto: nil))).openSkonto, "ohne Vereinbarung keine Frage")
    }

    /// Skonto nur frei in der Notiz, auch aus der Zeit vor dem Feld: Ein Tipp bucht nicht, es öffnet sich das Zahlungsblatt.
    func testSkontoInTheNoteIsNotBookedAtOnce() throws {
        let store = Cases.store()
        func noted(_ note: String) -> UUID {
            var doc = store.draft(.invoice, date: date(12, 1))
            doc.customer = Cases.customer()
            doc.items = Cases.simpleItems()
            doc.note = note
            store.save(doc)
            store.markSent(doc.id, date: date(12, 1))
            return doc.id
        }
        let id = noted("Bei Zahlung in 10 Tagen 2 % Skonto.")
        XCTAssertFalse(store.markPaidIfClear(id, date: date(12, 8)), "erst fragen")
        XCTAssertEqual(store.document(id)?.payments, [])
        store.addPayment(Payment(date: date(12, 8), amountCents: 20_992), to: id)
        XCTAssertFalse(store.markPaidIfClear(id, date: date(12, 9)), "auch der Rest wird nicht still gebucht")
        XCTAssertEqual(store.document(id)?.paidCents, 20_992)
        store.addPayment(Payment(date: date(12, 9), amountCents: 428), to: id)
        XCTAssertEqual(store.document(id)?.asksBeforePaid, false, "nichts mehr offen")
        XCTAssertFalse(store.markPaidIfClear(sent(store), date: date(12, 8)), "vereinbartes Skonto fragt wie bisher")
        for note in ["", "Zahlbar ohne Skonto."] {
            let plain = noted(note)
            XCTAssertTrue(store.markPaidIfClear(plain, date: date(12, 8)), note)
            XCTAssertEqual(store.document(plain)?.totals.dueCents, 0)
        }
    }

    /// Der stehen gebliebene Rest wird nie still als Geld gebucht.
    func testARemainingRestIsAskedToo() throws {
        let store = Cases.store()
        let id = sent(store)
        store.addPayment(Payment(date: date(12, 9), amountCents: 20_992), to: id)
        XCTAssertEqual(store.document(id)?.openSkonto, 428)
        store.markPaid(id, date: date(12, 20), withSkonto: true)
        let doc = try XCTUnwrap(store.document(id))
        XCTAssertEqual(doc.payments.map(\.amountCents), [20_992], "keine zweite Zahlung")
        XCTAssertEqual(doc.payments[0].date.days(to: date(12, 9)), 0, "der Zahltag bleibt")
        XCTAssertEqual(doc.grantedSkontoCents, 428)
    }

    func testThePaymentDateCanBeChangedLater() throws {
        let store = Cases.store()
        let id = sent(store)
        store.markPaid(id, date: date(12, 14), withSkonto: true)
        var doc = try XCTUnwrap(store.document(id))
        doc.payments[0].date = Cases.date(2027, 1, 4)
        store.save(doc)
        XCTAssertEqual(store.skontoThisYear(today: date(12, 31)), [])
        XCTAssertEqual(store.skontoThisYear(today: Cases.date(2027, 1, 5)), [Deduction.Part(rate: .full, netCents: 360, taxCents: 68)])
        XCTAssertEqual(store.document(id)?.grantedSkontoCents, 428)
    }

    // MARK: Beschriftung nach Zahltag und nach Rechnungsdatum

    func testOverviewAndCSVSayWhichDateCounts() throws {
        XCTAssertTrue(T("overview.byPayday").contains("nach Zahltag"))
        XCTAssertFalse(T("overview.skonto").contains("nach Zahltag"))
        XCTAssertTrue(T("csv.footer").contains("nach Rechnungsdatum"))
        XCTAssertEqual(T("csv.header").components(separatedBy: ";")[2], "Rechnungsdatum")
    }

    func testUndoAndDeletingAPartPaymentTakeTheSkontoBack() throws {
        let store = Cases.store()
        let id = sent(store)
        store.markPaid(id, date: date(12, 8), withSkonto: true)
        store.removePayment(try XCTUnwrap(store.document(id)?.payments.first?.id), from: id)
        XCTAssertEqual(store.document(id)?.totals.dueCents, 21_420)
        // Teilzahlung, dann der Rest mit Skonto; die Teilzahlung war ein Versehen.
        store.addPayment(Payment(date: date(12, 3), amountCents: 10_000), to: id)
        store.markPaid(id, date: date(12, 8), withSkonto: true)
        var doc = try XCTUnwrap(store.document(id))
        XCTAssertEqual(doc.payments.map(\.amountCents), [10_000, 10_992])
        XCTAssertEqual(doc.totals.dueCents, 0)
        store.removePayment(doc.payments[0].id, from: id)
        doc = try XCTUnwrap(store.document(id))
        XCTAssertEqual(doc.grantedSkontoCents, 0, "wieder offen, also kein Skonto")
        XCTAssertEqual(doc.totals.dueCents, 10_428)
    }

    func testPartPaymentsCountTowardsTheDiscountOnlyInTime() throws {
        let store = Cases.store()
        let id = sent(store)
        store.addPayment(Payment(date: date(12, 5), amountCents: 5_000), to: id)
        var doc = try XCTUnwrap(store.document(id))
        XCTAssertEqual(doc.skontoOffer(on: date(12, 11))?.payCents, 15_992)
        XCTAssertNil(doc.skontoRest, "nach einer Teilzahlung ist der Rest kein Skonto")
        store.addPayment(Payment(date: date(12, 14), amountCents: 5_000), to: id)
        doc = try XCTUnwrap(store.document(id))
        XCTAssertNil(doc.skontoOffer(on: date(12, 11)), "eine Teilzahlung kam zu spät")
    }

    func testOpenRestCanBeAcceptedLater() throws {
        let store = Cases.store()
        let id = sent(store)
        store.addPayment(Payment(date: date(12, 15), amountCents: 20_992), to: id)
        var doc = try XCTUnwrap(store.document(id))
        XCTAssertEqual(DocumentStatus.of(doc, today: date(12, 15)), .partlyPaid, "„Rest bleibt offen“")
        XCTAssertEqual(doc.skontoRest, 428)
        doc.acceptRestAsSkonto()
        store.save(doc)
        let saved = try XCTUnwrap(store.document(id))
        XCTAssertEqual(saved.grantedSkontoCents, 428)
        XCTAssertEqual(DocumentStatus.of(saved, today: date(12, 31)), .paid)
        XCTAssertNil(saved.skontoRest)
    }

    func testCSVAndYearShowSkontoSeparatelyPerRate() throws {
        let store = Cases.store()
        let items = [LineItem(title: "Arbeit", unitPriceCents: 100_00, tax: .full), LineItem(title: "Pflanzen", unitPriceCents: 100_00, tax: .reduced)]
        let id = sent(store, items: items)
        store.markPaid(id, date: date(12, 8), withSkonto: true)
        let doc = try XCTUnwrap(store.document(id))
        // 226,00 €, davon 2 % = 4,52 €: 2,38 € auf 119,00 € und 2,14 € auf 107,00 €.
        XCTAssertEqual(doc.skontoParts, [Deduction.Part(rate: .full, netCents: 200, taxCents: 38), Deduction.Part(rate: .reduced, netCents: 200, taxCents: 14)])
        XCTAssertEqual(store.skontoThisYear(today: date(12, 31)), doc.skontoParts)
        XCTAssertEqual(store.skontoThisYear(today: Cases.date(2027, 1, 2)), [])
        let row = try XCTUnwrap(rows(store).first)
        XCTAssertEqual(T("csv.header").components(separatedBy: ";").count, row.count)
        XCTAssertEqual(Array(row[7...12]), ["200,00", "26,00", "226,00", "221,48", "0,00", "bezahlt mit Skonto"])
        XCTAssertEqual(Array(row[15...]), ["4,00", "0,52", "19 %: 2,00 + 0,38 | 7 %: 2,00 + 0,14"])
    }

    func testFinalInvoiceTakesSkontoFromTheRestOnly() throws {
        let store = Cases.store()
        let offer = Cases.document(.offer, in: store, items: Cases.simpleItems())
        var partial = try XCTUnwrap(store.partialInvoice(from: offer.id, basisPoints: 3000, date: date(11, 20)))
        partial.skonto = Skonto(basisPoints: 200, days: 10)
        store.save(partial)
        store.markSent(partial.id, date: date(11, 20))
        // Der Abschlag ist mit Skonto bezahlt; die Schlussrechnung zieht ihn trotzdem ganz ab.
        store.markPaid(partial.id, date: date(11, 25), withSkonto: true)
        XCTAssertEqual(store.document(partial.id)?.grantedSkontoCents, 129)
        var final = try XCTUnwrap(store.convertToInvoice(offer.id, date: date(12, 1)))
        final.skonto = Skonto(basisPoints: 200, days: 10)
        store.save(final)
        store.markSent(final.id, date: date(12, 1))
        final = try XCTUnwrap(store.document(final.id))
        XCTAssertEqual(store.openDeductions(of: final), [], "mit Skonto bezahlt ist bezahlt")
        XCTAssertEqual(final.totals.dueCents, 14_994)
        XCTAssertEqual(final.skontoOffer(on: date(12, 5))?.skontoCents, 300)
        store.markPaid(final.id, date: date(12, 5), withSkonto: true)
        final = try XCTUnwrap(store.document(final.id))
        XCTAssertEqual(final.totals.dueCents, 0)
        XCTAssertEqual(gross(final.skontoParts), 300)
        XCTAssertEqual(gross(store.skontoThisYear(today: date(12, 31))), 429)
    }

    func testCancelledInvoiceGrantsNothing() throws {
        let store = Cases.store()
        let id = sent(store)
        store.markPaid(id, date: date(12, 8), withSkonto: true)
        let storno = try XCTUnwrap(store.cancel(id, date: date(12, 20)))
        let original = try XCTUnwrap(store.document(id))
        XCTAssertEqual(original.skontoParts, [])
        XCTAssertNil(storno.skontoOffer(on: date(12, 20)))
        XCTAssertEqual(storno.grantedSkontoCents, 0)
        XCTAssertEqual(storno.totals.grossCents, 21_420, "der Storno hebt die ganze Rechnung auf")
        XCTAssertEqual(store.skontoThisYear(today: date(12, 31)), [])
        XCTAssertEqual(rows(store).map { $0[15] }, ["0,00", "0,00"])
    }

    /// Eigene Zufallsfälle: bezahlt + Skonto + offen = Rechnungsbetrag, und je Steuersatz bleibt nach dem Skonto genau das übrig,
    /// was an Geld kam.
    func testRandomPaymentsAddUpToTheCent() throws {
        var random = Seeded(state: 20_261_228)
        let pools: [[TaxRate]] = [[.full], [.full, .reduced], [.full, .reduced, .zero], [.zero], [.reverseCharge]]
        var granted = 0, asked = 0
        for run in 0..<400 {
            let store = Cases.store(), pool = pools[run % pools.count]
            var offer = store.draft(.offer, date: date(11, 1))
            offer.customer = Cases.customer()
            for index in 0..<Int.random(in: 1...6, using: &random) {
                offer.items.append(LineItem(title: "Arbeit \(index)", quantityMilli: Int.random(in: 1...20_000, using: &random),
                                            unitPriceCents: Int.random(in: 1...30_000, using: &random), tax: pool.randomElement(using: &random)!))
            }
            offer.discountBasisPoints = [0, 0, 333].randomElement(using: &random)!
            store.save(offer)
            if run % 2 == 0, let partial = store.partialInvoice(from: offer.id, basisPoints: Int.random(in: 500...6000, using: &random), date: date(11, 5)) {
                store.markSent(partial.id, date: date(11, 5))
            }
            var doc = try XCTUnwrap(store.convertToInvoice(offer.id, date: date(12, 1)))
            doc.skonto = Skonto(basisPoints: Int.random(in: 50...1000, using: &random), days: 10)
            store.save(doc)
            store.markSent(doc.id, date: date(12, 1))
            let claim = try XCTUnwrap(store.document(doc.id)).claimCents
            if Bool.random(using: &random), claim > 10 {
                store.addPayment(Payment(date: date(12, 3), amountCents: Int.random(in: 1...claim / 2, using: &random)), to: doc.id)
            }
            doc = try XCTUnwrap(store.document(doc.id))
            let day = date(12, Int.random(in: 4...20, using: &random))
            var amount = doc.skontoOffer(on: day)?.payCents ?? max(1, doc.totals.dueCents - Int.random(in: 0...200, using: &random))
            if Int.random(in: 0...3, using: &random) == 0 { amount = max(1, amount - 1) }
            var payment = Payment(date: day, amountCents: min(amount, max(1, doc.totals.dueCents)))
            switch doc.skontoOutcome(paying: payment.amountCents, on: day) {
            case .granted(let cents): payment.skontoCents = cents; granted += 1
            case .ask(let cents): if Bool.random(using: &random) { payment.skontoCents = cents; asked += 1 }
            case .none: break
            }
            store.addPayment(payment, to: doc.id)
            doc = try XCTUnwrap(store.document(doc.id))
            XCTAssertEqual(doc.paidCents + doc.grantedSkontoCents + doc.totals.dueCents, claim, "Lauf \(run)")
            let parts = doc.skontoParts
            XCTAssertEqual(gross(parts), doc.grantedSkontoCents, "Lauf \(run): je Satz verteilt ergibt den ganzen Abzug")
            guard doc.isPaidWithSkonto else { continue }
            XCTAssertEqual(doc.totals.dueCents, 0)
            let kept = doc.remainder.map { claim in
                let off = parts.first { $0.rate == claim.rate }
                return Deduction.Part(rate: claim.rate, netCents: claim.netCents - (off?.netCents ?? 0), taxCents: claim.taxCents - (off?.taxCents ?? 0))
            }
            XCTAssertEqual(gross(kept), doc.paidCents, "Lauf \(run): Netto und Steuer nach dem Skonto sind genau das Geld")
            for (part, claim) in zip(kept, doc.remainder) where claim.netCents > 0 && claim.taxCents >= 0 {
                XCTAssertGreaterThanOrEqual(part.netCents, 0)
                XCTAssertGreaterThanOrEqual(part.taxCents, 0)
                // Der Anteil weicht höchstens um den verteilten Cent vom genauen Wert ab.
                let whole = doc.remainder.reduce(0) { $0 + max(0, $1.netCents + $1.taxCents) }
                let exact = Double(doc.grantedSkontoCents) * Double(claim.netCents + claim.taxCents) / Double(whole)
                XCTAssertEqual(Double(claim.netCents + claim.taxCents - part.netCents - part.taxCents), exact, accuracy: 1)
            }
        }
        XCTAssertGreaterThan(granted, 50)
        XCTAssertGreaterThan(asked, 20)
    }
}

/// Immer dieselben Zufallszahlen, damit ein Fehler wieder auftaucht.
private struct Seeded: RandomNumberGenerator {
    var state: UInt64
    mutating func next() -> UInt64 {
        state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        return (state >> 33) ^ (state << 31) ^ (state >> 11)
    }
}

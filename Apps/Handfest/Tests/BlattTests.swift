import PDFKit
import PhotoCore
import SwiftUI
import XCTest
@testable import Handfest

/// Prüfbericht P3, D3 und D5: Was wirklich im PDF steht, wie das Maßband rechnet und was „Alle Daten löschen“ entfernt.
@MainActor
final class BlattTests: XCTestCase {
    private typealias Cases = EInvoiceCases

    override func setUp() async throws { LanguageSettings.shared.select(.de) }  // Vergleich mit den deutschen Texten
    override func tearDown() async throws { LanguageSettings.shared.select(.system) }

    private func text(_ sample: EInvoiceCases.Sample) throws -> String {
        let pdf = try XCTUnwrap(PDFDocument(data: DocumentPDF.data(for: sample.document, company: sample.company)))
        // PDFKit setzt zwischen Spalten mal Leerzeichen, mal Zeilenwechsel; für den Vergleich zählt nur die Reihenfolge.
        return try XCTUnwrap(pdf.string).replacingOccurrences(of: "\u{a0}", with: " ")
    }

    private func sample(_ name: String) throws -> EInvoiceCases.Sample {
        try XCTUnwrap(Cases.all().first { $0.name == name })
    }

    /// Zwei Abschläge, zwei Steuersätze: Jede Nummer, jedes Netto und jeder Steuerbetrag stehen im PDF (§ 14 Abs. 5 UStG).
    func testFinalInvoicePDFListsEveryPartialWithNetAndTax() throws {
        let sample = try sample("schlussrechnung-zwei-abschlaege")
        let text = try text(sample)
        for number in try XCTUnwrap(sample.document.deductions).map(\.number) { XCTAssertTrue(text.contains(number), number) }
        for amount in ["245,19", "46,59", "5,85", "0,41", "163,46", "31,06", "3,90", "0,27",   // je Abschlag Netto und Steuer
                       "993,45", "418,39", "77,64", "0,69", "496,72", "396,72"] {               // Summe, Rest, offen
            XCTAssertTrue(text.contains(amount), amount)
        }
        XCTAssertTrue(text.contains(T("sum.deductions")))
    }

    func testFinalInvoicePDFDoesNotCallPartialsPaid() throws {
        let text = try text(sample("schlussrechnung"))
        for amount in ["54,00", "10,26", "64,26", "126,00", "23,94", "149,94"] { XCTAssertTrue(text.contains(amount), amount) }
        XCTAssertFalse(text.contains(T("sum.paid")))
    }

    func testStornoPDFNamesTheOriginalAndAsksForNoPayment() throws {
        let sample = try sample("storno")
        let text = try text(sample)
        let original = try XCTUnwrap(sample.document.cancelsNumber)
        XCTAssertTrue(text.contains(original))
        XCTAssertTrue(text.contains(T("pdf.title.storno")))
        XCTAssertFalse(text.contains(T("pdf.payCode")), "auf einer Stornorechnung steht keine Zahlungsaufforderung")
    }

    func testReverseChargePDFCarriesNoteAndVatID() throws {
        let sample = try sample("par13b")
        let text = try text(sample)
        XCTAssertTrue(text.contains("Steuerschuldnerschaft des Leistungsempfängers"))
        XCTAssertTrue(text.contains(FieldFormat.compact(sample.document.customer.vatID)))
        XCTAssertTrue(text.contains("§ 13b"))
    }

    /// 60 Positionen brauchen mehrere Seiten; jede Position und die Summe bleiben im PDF.
    func testLongInvoiceBreaksPagesWithoutLosingItems() throws {
        let store = Cases.store()
        var doc = Cases.document(.invoice, in: store, items: Cases.items())
        doc.items = (1...60).map { LineItem(title: "Leistung Nr. \($0)", unitPriceCents: 1_000) }
        let pdf = try XCTUnwrap(PDFDocument(data: DocumentPDF.data(for: doc, company: store.company)))
        XCTAssertGreaterThan(pdf.pageCount, 1)
        let text = try XCTUnwrap(pdf.string)
        for index in 1...60 { XCTAssertTrue(text.contains("Leistung Nr. \(index)"), "\(index)") }
        XCTAssertTrue(text.contains("714,00"))                       // 600,00 + 114,00
        XCTAssertTrue(text.contains("1 / \(pdf.pageCount)"))
    }

    // MARK: Maßband

    private var today: Date { Cases.date(2026, 12, 10) }

    private func entry(_ day: Int?, _ cents: Int, isPlanned: Bool = false) -> TapeModel.Entry {
        TapeModel.Entry(id: UUID(), due: day.flatMap { Calendar.current.date(byAdding: .day, value: $0, to: today) }, cents: cents, isPlanned: isPlanned)
    }

    /// Höhe des gezeichneten Bands auf einem iPhone mit normaler Schrift.
    private func height(_ model: TapeModel) -> CGFloat {
        let list = TapeList(model: model, today: today) { _ in
            TapeText(title: "Kita Sonnenhang", amount: "459,94 €", details: [TapeText.Detail(text: "in 4 Tagen fällig")])
        }
        let host = UIHostingController(rootView: list.environment(\.dynamicTypeSize, .large))
        return host.sizeThatFits(in: CGSize(width: 393, height: 10_000)).height
    }

    func testTapeAddsUpToTheBigNumber() {
        let model = TapeModel([entry(-9, 134_887), entry(4, 45_994), entry(4, 1_000), entry(8, 101_471), entry(-40, 5_000), entry(nil, 700),
                               entry(14, 120_497, isPlanned: true)], today: today)
        XCTAssertEqual(model.totalCents, 289_052, "der Entwurf zählt nicht mit")
        XCTAssertEqual(model.stops.map(\.day), [-40, -9, 0, 4, 8, 14], "nach Datum, „Heute“ gehört immer dazu")
        XCTAssertEqual(model.stops.filter(\.isLate).count, 2)
        XCTAssertEqual(TapeModel([], today: today).stops.map(\.day), [0])
    }

    func testSameDayIsOneStopWithEveryInvoice() {
        let entries = [entry(2, 100), entry(2, 200), entry(2, 300)]
        let model = TapeModel(entries, today: today)
        XCTAssertEqual(model.stops.map(\.day), [0, 2])
        XCTAssertEqual(model.stops[1].entries, entries, "ein Datum, darunter alle drei")
    }

    /// Dicht: Drei Rechnungen an drei Tagen hintereinander brauchen mehr Platz als drei Tageshöhen; keine überdeckt die nächste.
    func testCrowdedDaysGrowInsteadOfOverlapping() {
        let one = height(TapeModel([entry(2, 100)], today: today))
        let next = height(TapeModel([entry(2, 100), entry(3, 100), entry(4, 100)], today: today))
        XCTAssertGreaterThanOrEqual(next - one, 2 * 60, "jede Rechnung bekommt ihre volle Höhe")
        let same = height(TapeModel([entry(2, 100), entry(2, 100), entry(2, 100)], today: today))
        XCTAssertGreaterThanOrEqual(same - one, 2 * 60)
    }

    /// Lange überfällig: 62 und 400 Tage sind gleich hoch gestaucht, 9 Tage stehen im Maßstab.
    func testLongGapsAreSqueezed() {
        let near = TapeModel([entry(-9, 100)], today: today).stops[0]
        XCTAssertFalse(near.isSqueezed)
        XCTAssertEqual(near.minHeight, 9 * 16)
        let far = TapeModel([entry(-62, 100)], today: today)
        XCTAssertTrue(far.stops[0].isSqueezed)
        XCTAssertLessThan(far.stops[0].minHeight, near.minHeight)
        XCTAssertEqual(height(far), height(TapeModel([entry(-400, 100)], today: today)), accuracy: 0.5)
        XCTAssertFalse(TapeModel([entry(23, 100)], today: today, pace: 8, longest: 30).stops[0].isSqueezed, "Angebote laufen länger")
    }

    func testTodayKeepsRoomForItsCapsule() {
        let model = TapeModel([entry(1, 100)], today: today)
        XCTAssertGreaterThanOrEqual(model.stops[0].minHeight, 40, "„Heute“ berührt das Datum von morgen nicht")
    }

    func testDraftsAreNeverLate() {
        let old = entry(-20, 900, isPlanned: true)
        let model = TapeModel([old, entry(3, 300)], today: today)
        XCTAssertEqual(model.stops.map(\.day), [0, 3])
        XCTAssertNil(model.oldestLate)
        XCTAssertEqual(model.totalCents, 300, "und zählt nicht mit")
    }

    func testOnlyTheOldestLateInvoiceIsFirst() {
        let oldest = entry(-62, 100)
        XCTAssertEqual(TapeModel([entry(-9, 900), oldest, entry(-3, 100)], today: today).oldestLate, oldest.id)
        XCTAssertNil(TapeModel([entry(0, 900)], today: today).oldestLate, "heute fällig ist noch nicht zu spät")
    }

    /// Auf der ganzen Leiste ist ein Tag gleich hoch und jeder Tag hat seinen Strich; wird es dicht, wächst das Maß für alle.
    func testEveryDayIsEquallyHighAndTicked() {
        let calm = TapeModel([entry(-9, 100), entry(4, 100), entry(8, 100)], today: today)
        let plain = calm.scale(contents: [122, 0, 60, 60], isEven: true)
        XCTAssertEqual(plain.pace, 16)
        XCTAssertEqual(plain.heights, [144, 64, 64, 60])
        XCTAssertEqual(plain.isCut, [false, false, false, false])
        // Die Rechnungen des Beispiels „dense“: 62 und 3 Tage zu spät, drei morgen fällig.
        let dense = TapeModel([entry(-62, 100), entry(-3, 100), entry(1, 100), entry(1, 200)], today: today)
        let scale = dense.scale(contents: [122, 123, 0, 190], isEven: true)
        XCTAssertEqual(scale.pace, 41)
        XCTAssertEqual(scale.heights, [122, 123, 41, 190])
        XCTAssertEqual(scale.isCut, [true, false, false, false], "nur die 59 Tage davor sind durchtrennt")
        XCTAssertEqual(TapeModel.ticks(height: 123, days: 3, pace: 41).map(\.y), [41, 82])
        XCTAssertEqual(TapeModel.ticks(height: 41, days: 1, pace: 41), [], "morgen: kein Tag dazwischen")
        XCTAssertEqual(TapeModel.ticks(height: 190, days: nil, pace: 41).count, 4, "nach dem letzten Datum läuft das Maß weiter")
        // Angebote: bis zum 15.12. sind es fünf Tage zu 8 Punkten, genau so viel, wie die Kapsel „Heute“ braucht.
        let offers = TapeModel([entry(5, 100), entry(23, 100)], today: today, pace: 8, longest: 30)
        XCTAssertEqual(offers.scale(contents: [0, 138, 84], isEven: true).heights, [40, 144, 84])
        XCTAssertEqual(TapeModel.ticks(height: 144, days: 18, pace: 8).count, 17)
    }

    /// Durchtrennt ist nur eine lange leere Strecke. Zu viel Inhalt für einen Tag dehnt allein dieses Stück, zieht die übrigen Tage nicht
    /// mit und trägt keinen falschen Strich.
    func testPiecesOutOfScaleAreCut() {
        let model = TapeModel([entry(1, 100), entry(2, 100), entry(10, 100)], today: today)
        let scale = model.scale(contents: [0, 190, 60, 60], isEven: true)
        XCTAssertEqual(scale.pace, 40, "so viel braucht „Heute“ bis morgen, die 190 zählen nicht")
        XCTAssertEqual(scale.isCut, [false, false, true, false], "keine Unterbrechung für einen Tag, nur für die zu lange Strecke")
        XCTAssertEqual(scale.heights, [40, 190, 96, 60])
        XCTAssertEqual(model.stops[1].daysToNext, 1, "das gedehnte Stück ist weiter genau ein Tag")
        XCTAssertEqual(TapeModel.pace(height: 190, days: 1, pace: scale.pace, isCut: false), 190, "die Striche teilen das gedehnte Stück gleichmäßig")
        XCTAssertEqual(TapeModel.pace(height: 40, days: 1, pace: scale.pace, isCut: false), scale.pace, "alle übrigen stehen im Maß der Leiste")
        XCTAssertEqual(TapeModel.pace(height: 96, days: 8, pace: scale.pace, isCut: true), scale.pace)
        for tick in TapeModel.ticks(height: 122, days: 59, pace: 41, isCut: true) {
            XCTAssertGreaterThan(abs(tick.y - 61), TapeModel.hole, "in der Lücke steht kein Strich")
        }
        let end = Cases.date(2026, 12, 7)
        XCTAssertEqual(TapeModel.gapLines(59, until: end), [T("more.grid.days", 59), T("tape.gap.until", ScalePen.shortDate(end))])
    }

    /// Sechs Tage stehen auch dicht gedrängt ganz im Maß; ab sieben darf die leere Strecke durchtrennt sein.
    func testShortStretchesAreNeverCut() {
        for days in 1...6 {
            let model = TapeModel([entry(1, 100), entry(1 + days, 100)], today: today)
            let scale = model.scale(contents: [0, 60, 60], isEven: true)
            XCTAssertEqual(scale.isCut, [false, false, false], "\(days) Tage")
            XCTAssertEqual(scale.heights[1], CGFloat(days) * scale.pace, accuracy: 0.01, "\(days) Tage im Maß")
        }
        let long = TapeModel([entry(1, 100), entry(8, 100)], today: today).scale(contents: [0, 60, 60], isEven: true)
        XCTAssertEqual(long.isCut, [false, true, false])
    }

    /// Drei Rechnungen eines Tages sind eine Zeile mit ihrer Summe; die ganze Leiste bleibt im Maß, nichts zwischen den Terminen ist
    /// durchtrennt. Die älteste überfällige und Entwürfe stehen immer einzeln.
    func testInvoicesOfOneDayAreBundled() throws {
        let store = BillingStore(fileURL: nil)
        store.replaceAll(with: SampleData.dense())
        let model = TapeModel(store.outstandingEntries, today: store.today)
        XCTAssertEqual(model.stops.map(\.day), [-62, -3, 0, 1, 2])
        let lines = model.stops.map(model.lines)
        XCTAssertEqual(lines.map(\.count), [1, 1, 0, 1, 1])
        let bundle = try XCTUnwrap(lines[3].first)
        XCTAssertEqual(bundle, .bundle(model.stops[3].entries))
        XCTAssertEqual(bundle.entries.count, 3)
        XCTAssertEqual(lines.flatMap { $0 }.flatMap(\.entries).reduce(0) { $0 + $1.cents }, model.totalCents, "kein Betrag geht verloren")
        let scale = model.scale(contents: [122, 122, 0, 62, 62], isEven: true)
        XCTAssertEqual(scale.isCut, [true, false, false, false, false])
        XCTAssertEqual(scale.pace, 62)
        XCTAssertEqual(scale.heights, [122, 186, 62, 62, 62])

        let oldest = entry(-9, 100), planned = entry(2, 5, isPlanned: true)
        let mixed = TapeModel([oldest, entry(-9, 200), entry(-9, 300), entry(2, 1), planned], today: today)
        XCTAssertEqual(mixed.lines(of: mixed.stops[0]).map(\.entries.count), [1, 2])
        XCTAssertEqual(mixed.lines(of: mixed.stops[0]).first, .single(oldest))
        XCTAssertEqual(mixed.lines(of: mixed.stops[2]).map(\.entries.count), [1, 1], "ein Entwurf zählt nicht mit")
    }

    /// Das eigene Foto geht vor, dann die gemessene Wand, dann ein Zeichen der Leistung; auch aus dem Angebot desselben Auftrags.
    func testWorkPictureShowsPhotoThenWallThenDrawing() throws {
        let store = BillingStore(fileURL: nil)
        var data = SampleData.make()
        store.replaceAll(with: data)
        let offer = try XCTUnwrap(store.offers.first { $0.customer.name == SampleData.finalCustomer })
        let partial = try XCTUnwrap(store.invoices(fromOffer: offer.id).first)
        let sketch = try XCTUnwrap(offer.items.compactMap(\.sketch).first)
        XCTAssertEqual(store.workPicture(for: partial.id), .sketch(sketch), "der Abschlag selbst hat kein Aufmaß")
        let showers = try XCTUnwrap(store.offers.first { $0.customer.name == "Hotel Drusel" })
        XCTAssertEqual(store.workPicture(for: showers.id), .drawing(.wood))
        XCTAssertEqual(store.workPicture(for: nil), WorkPicture.none)
        XCTAssertEqual(WorkPicture([]), WorkPicture.none)
        let index = try XCTUnwrap(data.documents.firstIndex { $0.id == offer.id })
        data.documents[index].photoFileNames = ["foto-1.jpg", "foto-2.jpg"]
        store.replaceAll(with: data)
        XCTAssertEqual(store.workPicture(for: partial.id), .photo("foto-1.jpg"))
    }

    /// Passen die Einträge in ihre Tage, bleibt es beim Grundmaß, und kein Tag bleibt ohne Strich.
    func testTapeKeepsItsBaseScaleWhenEverythingFits() {
        let model = TapeModel([entry(4, 100), entry(8, 100)], today: today, pace: PaidSpan.pace)
        let scale = model.scale(contents: [43, 60, 60], isEven: true)
        XCTAssertEqual(scale.pace, 17)
        XCTAssertEqual(scale.heights, [68, 68, 60])
        XCTAssertEqual(scale.isCut, [false, false, false])
        XCTAssertEqual(TapeModel.ticks(height: 68, days: 4, pace: 17).map(\.y), [17, 34, 51])
        XCTAssertEqual(model.scale(contents: scale.heights, isEven: true), scale)
    }

    /// Unter „… hat bezahlt.“ läuft das Maß des Blocks weiter: 24 Punkte seit „Heute“ stehen schon im Block, bis zum 14.12. sind es
    /// zusammen vier Tage zu 17, und kein Tag bleibt ohne Strich.
    func testTapeUnderThePaidBlockKeepsItsScale() {
        let model = TapeModel([entry(4, 100), entry(8, 100)], today: today, pace: PaidSpan.pace)
        let scale = model.scale(contents: [43, 60, 60], isEven: true, above: PaidSpan.below)
        XCTAssertEqual(scale.pace, 17)
        XCTAssertEqual(scale.heights, [44, 68, 60])
        XCTAssertEqual(scale.isCut, [false, false, false])
        XCTAssertEqual(TapeModel.ticks(height: 44, days: 4, pace: 17, above: 24).map(\.y), [10, 27], "der erste Tag liegt noch im Block")
        XCTAssertEqual(model.scale(contents: scale.heights, isEven: true, above: PaidSpan.below), scale)
        let near = TapeModel([entry(1, 100), entry(8, 100)], today: today, pace: PaidSpan.pace)
        let crowded = near.scale(contents: [43, 60, 60], isEven: true, above: PaidSpan.below)
        XCTAssertEqual(crowded.pace, 17, "das Maß des Blocks gilt weiter")
        XCTAssertEqual(crowded.heights, [43, 119, 60])
        XCTAssertEqual(PaidSpan(due: Cases.date(2026, 12, 5), paid: today).dayPace, PaidSpan.least / 5, accuracy: 0.01)
        XCTAssertEqual(PaidSpan(due: Cases.date(2026, 12, 1), paid: today).dayPace, 17)
    }

    /// Das Zahlungsziel als liegendes Band: 14 Tage haben 13 Striche, sehr lange Fristen nur die Montage.
    func testTermRulerCountsEveryDay() {
        XCTAssertEqual(TermRuler.ticks(today, days: 14, width: 353), Array(1...13))
        XCTAssertEqual(TermRuler.ticks(today, days: 1, width: 353), [])
        XCTAssertEqual(Array(TermRuler.ticks(today, days: 200, width: 353).prefix(2)), [4, 11], "der 10.12.2026 ist ein Donnerstag")
        XCTAssertEqual(TermRuler.text(1), "")
    }

    /// Das Verzeichnis zeigt jeden Kunden genau einmal: erst wer zahlen muss, dann noch Abzurechnendes, dann alle übrigen; die Beträge
    /// sind die der Gruppen, und zu jeder Arbeit gehört das Dokument, aus dem die Zeichnung kommt.
    func testCustomerRowsNameWorkAmountAndDocument() throws {
        let store = BillingStore(fileURL: nil)
        store.replaceAll(with: SampleData.make())
        let groups = CustomerGroups(store.customers, store: store)
        let rows = groups.rows(store: store)
        XCTAssertEqual(rows.count, store.customers.count)
        XCTAssertEqual(Set(rows.map(\.id)).count, rows.count)
        XCTAssertEqual(rows.prefix(5).map(\.state), [.owing(days: -9), .owing(days: 8), .owing(days: 4), .draft, .unbilled])
        XCTAssertEqual(rows.dropFirst(5).prefix(2).map(\.state), [.waiting(daysLeft: 5), .waiting(daysLeft: 23)], "laufende Angebote haben ihren Stand")
        XCTAssertTrue(rows.dropFirst(5).prefix(2).allSatisfy { $0.cents > 0 })
        XCTAssertTrue(rows.dropFirst(7).allSatisfy { $0.state == .settled && $0.cents == 0 })
        XCTAssertEqual(rows.map(\.section), [.owing, .owing, .owing, .unbilled, .unbilled, .waiting, .waiting, .others])
        XCTAssertEqual(rows.prefix(3).reduce(0) { $0 + $1.cents }, store.openSummary().open)
        for row in rows {
            let doc = try XCTUnwrap(row.documentID.flatMap { store.document($0) })
            XCTAssertEqual(doc.customer.name, row.customer.party.name)
        }
        let late = try XCTUnwrap(rows.first)
        guard case .sketch = store.workPicture(for: late.documentID) else { return XCTFail("die Wand aus dem Aufmaß fehlt") }
    }

    /// Hat der Auftrag ein Foto, geht es dem Aufmaß vor.
    func testCustomerListPrefersThePhoto() throws {
        let store = BillingStore(fileURL: nil)
        var data = SampleData.make()
        let index = try XCTUnwrap(data.documents.firstIndex { $0.kind == .offer && $0.customer.name == SampleData.finalCustomer })
        data.documents[index].photoFileNames = ["foto-1.jpg"]
        store.replaceAll(with: data)
        let offer = data.documents[index]
        XCTAssertNotNil(offer.items.compactMap(\.sketch).first)
        XCTAssertEqual(store.workPicture(for: offer.id), .photo("foto-1.jpg"))
    }

    /// Mehrere Aufträge: Die Liste nennt die Summe, die Seite des Kunden jeden mit seinem Betrag.
    func testUnbilledJobsAddUpToTheWork() throws {
        let store = BillingStore(fileURL: nil)
        store.replaceAll(with: SampleData.make())
        let customer = try XCTUnwrap(store.customers.first { $0.party.name == SampleData.finalCustomer })
        var draft = store.draft(.invoice)
        draft.customer = customer.party
        draft.items = [LineItem(title: "Test", quantityMilli: 1000, unit: .piece, unitPriceCents: 1_000)]
        store.save(draft)
        let jobs = store.unbilledJobs(for: customer)
        XCTAssertEqual(jobs.count, 2)
        XCTAssertGreaterThan(jobs[0].cents, jobs[1].cents)
        let work = try XCTUnwrap(store.unbilledWork(for: customer))
        XCTAssertEqual(work.cents, jobs.reduce(0) { $0 + $1.cents })
        XCTAssertEqual(work.documentID, jobs[0].documentID)
    }

    func testCustomerListKnowsTheEarliestDueDay() throws {
        let store = BillingStore(fileURL: nil)
        store.replaceAll(with: SampleData.make())
        let late = try XCTUnwrap(store.customers.first { $0.party.name == "Lenz Immobilien" })
        XCTAssertEqual(CustomerSums(store.documents(for: late), store: store).nextDue, -9)
        let settled = try XCTUnwrap(store.customers.first { $0.party.name == SampleData.finalCustomer })
        XCTAssertNil(CustomerSums(store.documents(for: settled), store: store).nextDue)
    }

    /// Jeder Kunde steht in genau einer Gruppe; „Noch abzurechnen“ nennt den Betrag, den auch der Auftrag selbst nennt.
    func testCustomersWithUnbilledWorkHaveTheirOwnGroup() throws {
        let store = BillingStore(fileURL: nil)
        store.replaceAll(with: SampleData.make())
        let groups = CustomerGroups(store.customers, store: store)
        XCTAssertEqual(groups.owing.map { $0.customer.party.name }, ["Lenz Immobilien", "Petra Wagner", "Kita Sonnenhang"])
        XCTAssertEqual(groups.unbilled.map { $0.customer.party.name }, [SampleData.draftCustomer, SampleData.finalCustomer])
        XCTAssertEqual(groups.settled.map(\.party.name), ["Autohaus Brenner"])
        XCTAssertEqual(groups.waiting.map { $0.customer.party.name }, ["Hotel Drusel", "Zahnarztpraxis Seidel"])
        let offer = try XCTUnwrap(store.offers.first { $0.customer.name == SampleData.finalCustomer })
        let job = try XCTUnwrap(groups.unbilled.last)
        XCTAssertEqual(job.work.cents, store.timeline(forOffer: offer.id)?.unbilledCents)
        XCTAssertEqual(job.work.title, T("sample.work.bathroom"))
        let draft = try XCTUnwrap(store.convertToInvoice(offer.id))
        XCTAssertNil(draft.sentAt)
        XCTAssertEqual(store.unbilledWork(for: job.customer), job.work, "der Entwurf zum Auftrag zählt nicht doppelt")
    }

    /// Unter dem Namen steht die Arbeit der Rechnung, die zuerst fällig war; sonst die letzte mit einem Namen, nie nur „Arbeitsstunde“.
    func testCustomersNameTheirWork() throws {
        let store = BillingStore(fileURL: nil)
        store.replaceAll(with: SampleData.make())
        let late = try XCTUnwrap(store.customers.first { $0.party.name == "Lenz Immobilien" })
        XCTAssertEqual(CustomerSums(store.documents(for: late), store: store).work, T("sample.tiles"))
        let settled = try XCTUnwrap(store.customers.first { $0.party.name == "Autohaus Brenner" })
        XCTAssertEqual(store.documents(for: settled).lastWork, T("sample.work.tap"))
        XCTAssertEqual([BillingDocument]().lastWork, "")
    }

    /// Die Position der Bezahlseite ist genau die Wand, an der das Maßband liegt: 1,60 × 1,25 m sind 2,00 m².
    func testPaywallSampleAddsUp() {
        let wall = MetrivaPaywall.sampleWall
        let sketch = SiteMeasurement(parts: [.init(length: SiteMeasurement.metres(wall.length), height: SiteMeasurement.metres(wall.height))])
        XCTAssertEqual(MetrivaPaywall.sampleItem.quantityMilli, sketch.quantityMilli)
        XCTAssertEqual(MetrivaPaywall.sampleItem.quantityMilli, 2_000)
        XCTAssertEqual(MetrivaPaywall.sampleItem.netCents, 15_600)
    }

    /// Das Foto füllt genau, was Text und Fuß übrig lassen, damit keine Preiszeile angeschnitten ist.
    func testPaywallPhotoFollowsTheRoom() {
        XCTAssertEqual(MetrivaPaywall.photoHeight(page: 763, below: 480), 275)
        XCTAssertEqual(MetrivaPaywall.photoHeight(page: 763, below: 502), 253, "eine Zeile mehr Text: das Foto gibt sie her")
        XCTAssertEqual(MetrivaPaywall.photoHeight(page: 647, below: 480), 200)
        XCTAssertEqual(MetrivaPaywall.photoHeight(page: 1_200, below: 480), 280)
        XCTAssertEqual(MetrivaPaywall.photoHeight(page: 763, below: 0), 272, "vor dem Messen")
    }

    /// Verzug und Restzeit stehen bei allen Kunden im selben Maß, höchstens zwei Wochen lang.
    func testDayTapeIsLimited() {
        XCTAssertEqual([-62, -9, 0, 4, 23].map { DayTape.shown($0) }, [14, 9, 0, 4, 14])
        XCTAssertEqual((1...8).map { DayTape(today: today, days: -9).offset($0) }, Array(-8 ... -1), "rot endet heute")
        XCTAssertEqual([1, 7, 13].map { DayTape(today: today, days: 23).offset($0) }, [1, 7, 22], "nach der Lücke zählt es bis zum letzten Tag")
    }

    /// Das Leistungsdatum der Beispiele ist immer ein Werktag, auch gleich nach Weihnachten.
    func testSampleServiceDatesAreWorkdays() {
        for offset in 0..<14 {
            let day = Calendar.current.date(byAdding: .day, value: offset, to: Cases.date(2026, 12, 24)) ?? today
            for doc in SampleData.make(today: day).documents where doc.kind == .invoice {
                guard let service = doc.serviceDate else { continue }
                let parts = Calendar.current.dateComponents([.weekday, .day, .month], from: service)
                XCTAssertFalse([1, 7].contains(parts.weekday ?? 0), doc.number)
                XCTAssertFalse(parts.month == 12 && [24, 25, 26].contains(parts.day ?? 0), doc.number)
                XCTAssertLessThan(service, doc.issueDate, doc.number)
            }
        }
    }

    /// Ohne Foto und Aufmaß zeigt ein Zeichen die Leistung, erkannt am Namen; Unbekanntes bekommt das Werkzeug.
    func testDrawingFollowsTheNameOfTheWork() {
        let cases: [(String, WorkDrawing)] = [
            ("Küchenarmatur tauschen", .water), ("Replace kitchen tap", .water), ("Tapete entfernen", .paint), ("Gruppenraum streichen", .paint),
            ("Terrasse erneuern", .wood), ("Płytki w łazience", .tiles), ("Steckdosen setzen", .electric), ("Entrümpelung", .tool), ("", .tool)
        ]
        for (title, drawing) in cases { XCTAssertEqual(WorkDrawing(title: title), drawing, title) }
        for drawing in WorkDrawing.allCases { XCTAssertNotNil(UIImage(systemName: drawing.symbol), drawing.symbol) }
    }

    /// Jedes Beispielfoto gehört zu genau einem Auftrag, den es in den Beispieldaten gibt.
    func testSamplePhotosBelongToSampleJobs() {
        let documents = SampleData.make().documents
        for entry in SampleData.photos {
            XCTAssertTrue(documents.contains { $0.kind == entry.kind && $0.customer.name == entry.customer }, entry.file)
        }
    }

    /// Das Band zeichnet aus den fertigen Höhen dasselbe Maß, das die Anordnung gewählt hat.
    func testScaleOfTheFinishedTapeIsTheSame() {
        let days: [[Int]] = [[-62, -3, 0, 1, 1, 2], [-9, 4, 8, 14], [-2, -1, 3, 30], [1, 2, 3, 12]]
        for index in 0..<(2 * days.count) {
            let list = days[index / 2], isEven = index % 2 == 0
            let model = TapeModel(list.map { entry($0, 100) }, today: today)
            let first = model.scale(contents: model.stops.map { stop -> CGFloat in stop.isLate ? 122 : 61 * CGFloat(stop.entries.count) }, isEven: isEven)
            let again = model.scale(contents: first.heights, isEven: isEven)
            XCTAssertEqual(again.isCut, first.isCut, "\(list)")
            XCTAssertEqual(again.pace, first.pace, accuracy: 0.01, "\(list)")
            for (new, old) in zip(again.heights, first.heights) { XCTAssertEqual(new, old, accuracy: 0.1, "\(list)") }
        }
    }

    /// Die Rechnungen des Entwurfs stehen im Maß: Keine Zeile ist höher als ihre Tage.
    func testPlainRowsFitFourDays() {
        let model = TapeModel([entry(4, 45_994), entry(8, 101_471)], today: today)
        let last = height(TapeModel([entry(4, 45_994)], today: today))
        XCTAssertEqual(height(model) - last, 64, accuracy: 1)
    }

    func testDueTextCountsWithSingular() {
        XCTAssertEqual(TapeModel.dueText(-9), T("start.overdueDays", 9))
        XCTAssertEqual(TapeModel.dueText(-1), T("start.overdueOne"))
        XCTAssertEqual(TapeModel.dueText(0), T("tape.due.today"))
        XCTAssertEqual(TapeModel.dueText(1), T("tape.due.tomorrow"))
        XCTAssertEqual(TapeModel.dueText(4), T("tape.due.days", 4))
    }

    func testPaidSpanCountsFromTheDueDate() {
        let due = Cases.date(2026, 12, 1)
        let late = PaidSpan(due: due, paid: Cases.date(2026, 12, 10))
        XCTAssertEqual(late.late, 9)
        XCTAssertFalse(late.isSqueezed)
        XCTAssertEqual(late.height, 9 * 17)
        XCTAssertEqual(late.tickedDays, Array(1...8))
        let long = PaidSpan(due: due, paid: Cases.date(2027, 1, 30))
        XCTAssertTrue(long.isSqueezed)
        XCTAssertEqual(long.height, late.height, "höher wird der Block nicht")
        XCTAssertEqual(long.tickedDays, [], "und trägt dann keine Striche")
        XCTAssertEqual(PaidSpan(due: due, paid: Cases.date(2026, 12, 4)).tickedDays, [1, 2], "auch drei Tage haben ihre Striche")
        let early = PaidSpan(due: due, paid: Cases.date(2026, 11, 28))
        XCTAssertEqual(early.text, T("paid.early.days", 3))
        XCTAssertEqual(early.height, PaidSpan.least)
        XCTAssertEqual(PaidSpan(due: due, paid: Cases.date(2026, 12, 2)).text, T("paid.late.one"))
        XCTAssertEqual(PaidSpan(due: due, paid: due).text, T("paid.onTime"))
        XCTAssertEqual(PaidView.countText(2, late: 0), T("paid.open.both"))
        XCTAssertEqual(PaidView.countText(1, late: 1), T("paid.open.oneLate"))
        XCTAssertEqual(PaidView.countText(3, late: 1), T("paid.open.some", 3, 1))
    }

    /// Nach der Zahlung von Lenz: „Noch offen 1.474,65 €“.
    func testStillOpenAfterThePayment() throws {
        let store = BillingStore(fileURL: nil)
        store.replaceAll(with: SampleData.make())
        let late = try XCTUnwrap(store.invoices(in: .overdue).first)
        store.markPaid(late.id)
        XCTAssertEqual(store.outstandingEntries.reduce(0) { $0 + $1.cents }, 147_465)
        XCTAssertFalse(store.outstandingEntries.contains { $0.id == late.id })
        XCTAssertEqual(PaidView.countText(store.outstandingInvoices.count, late: store.invoices(in: .overdue).count), T("paid.open.both"))
    }

    /// „Rückgängig“ auf der Seite „… hat bezahlt.“: Die Rechnung steht wieder genau so da wie vorher, frühere Zahlungen bleiben.
    func testUndoTakesBackOnlyTheLastPayment() throws {
        let store = BillingStore(fileURL: nil), navigator = Navigator()
        store.replaceAll(with: SampleData.make())
        let id = try XCTUnwrap(store.invoices(in: .overdue).first).id
        store.addPayment(Payment(date: today, amountCents: 10_000), to: id)
        navigator.celebrate(id, in: store)
        XCTAssertNil(navigator.paid, "eine Teilzahlung ist noch kein „hat bezahlt“")
        let before = try XCTUnwrap(store.document(id))
        store.markPaid(id)
        navigator.celebrate(id, in: store)
        let moment = try XCTUnwrap(navigator.paid)
        XCTAssertEqual(moment.cents, before.totals.dueCents)
        navigator.undoPaid(in: store)
        XCTAssertNil(navigator.paid)
        XCTAssertEqual(store.document(id), before)
        XCTAssertEqual(store.invoices(in: .overdue).map(\.id), [id])
        XCTAssertFalse(store.removePayment(moment.paymentID, from: id), "ein zweites Mal ändert nichts mehr")
        XCTAssertEqual(store.document(id), before)
    }

    /// Der Knopf nennt eine Handlung, die Rückfrage Kunde und Betrag.
    func testPaidQuestionNamesCustomerAndAmount() throws {
        let store = BillingStore(fileURL: nil)
        store.replaceAll(with: SampleData.make())
        let late = try XCTUnwrap(store.invoices(in: .overdue).first)
        let question = PaidQuestion(doc: late, name: late.customer.name)
        XCTAssertEqual(question.title, "Lenz Immobilien: " + 134_887.euro.unbroken + " bezahlt?")
        XCTAssertNotEqual(T("pay.add"), T("status.paid"))
    }

    /// „Antwort eintragen“ bringt ein wartendes Angebot nach „Zugesagt“ oder „Erledigt“.
    func testRecordingTheAnswerMovesTheOffer() throws {
        let store = BillingStore(fileURL: nil)
        store.replaceAll(with: SampleData.make())
        let waiting = store.offers.filter { store.status(of: $0) == .sent }
        XCTAssertEqual(waiting.count, 2)
        store.setDecision(.accepted, for: waiting[0].id)
        store.setDecision(.declined, for: waiting[1].id)
        let groups = try waiting.map { OfferListView.group(status: store.status(of: try XCTUnwrap(store.document($0.id))), isBilled: false) }
        XCTAssertEqual(groups, [.accepted, .done])
    }

    func testBarSymbolsExist() {
        for name in ["doc.text", "checkmark.rectangle.portrait", "person.2"] { XCTAssertNotNil(UIImage(systemName: name), name) }
    }

    func testOfferValidityCountsTheDaysLeft() {
        let end = Cases.date(2026, 12, 15)
        let five = OfferValidity(end: end, today: Cases.date(2026, 12, 10))
        XCTAssertEqual(five.daysLeft, 5)
        XCTAssertTrue(five.isSoon)
        XCTAssertEqual(OfferValidity(end: end, today: Cases.date(2026, 12, 14)).text, T("offer.valid.one"))
        XCTAssertEqual(OfferValidity(end: end, today: end).text, T("offer.valid.today"))
        let expired = OfferValidity(end: end, today: Cases.date(2026, 12, 16))
        XCTAssertTrue(expired.isExpired)
        XCTAssertFalse(expired.isSoon)
        XCTAssertEqual(expired.text, T("offer.state.expired"))
        XCTAssertEqual([7, 8, 15, 16].map { OfferValidity(end: end, today: Cases.date(2026, 12, $0)).isSoon }, [false, true, true, false])
    }

    func testPaidInvoicesAreNotOnTheTape() throws {
        let store = BillingStore(fileURL: nil)
        store.replaceAll(with: SampleData.make())
        let paid = Set(store.invoices(in: .paid).map(\.id))
        XCTAssertFalse(paid.isEmpty)
        let model = TapeModel(store.outstandingEntries, today: store.today)
        XCTAssertTrue(paid.isDisjoint(with: model.stops.flatMap(\.entries).map(\.id)), "unter „stehen noch aus“ steht kein bezahltes Geld")
    }

    func testRulerNamesEveryWholeMetre() {
        XCTAssertEqual(WallSketch.metreNumbers(4.8, every: 1), [1, 2, 3, 4])
        XCTAssertEqual(WallSketch.metreNumbers(4, every: 1), [1, 2, 3, 4], "auch genau am Ende")
        XCTAssertEqual(WallSketch.metreNumbers(7.5, every: 2), [2, 4, 6])
        XCTAssertEqual(WallSketch.metreNumbers(0.9, every: 1), [])
        XCTAssertEqual(WallSketch.metreNumbers(3, every: 0), [])
    }

    func testEachMeasuredPartShowsItsArea() {
        let example = SiteMeasurement.example
        XCTAssertEqual(example.parts.map { example.areaMilli(of: $0) }, [12_000, -1_890])
        XCTAssertEqual(example.parts.compactMap { example.areaMilli(of: $0) }.reduce(0, +), example.quantityMilli)
        XCTAssertNil(example.areaMilli(of: SiteMeasurement.Part(length: "4,80")), "halbe Eingabe")
        XCTAssertTrue(example.isBlank(SiteMeasurement.Part()))
    }

    // MARK: Auszug vor dem Senden

    /// Der Auszug zeigt genau die Zahlen des Dokuments, auch bei Rabatt, Abschlägen, § 13b und Storno.
    func testExcerptShowsTheAmountsOfTheDocument() throws {
        for sample in Cases.all() {
            let doc = sample.document
            let excerpt = SendExcerpt(doc), sums = DocumentSums(doc)
            XCTAssertEqual(excerpt.total, sums.total, sample.name)
            let items = doc.items.filter { !$0.isSuggestion }
            XCTAssertEqual(excerpt.lines.count + excerpt.hidden, items.count, sample.name)
            XCTAssertEqual(excerpt.lines.map(\.cents), Array(items.map(\.netCents).prefix(excerpt.lines.count)), sample.name)
            XCTAssertNotEqual(excerpt.hidden, 1, "eine einzelne Position wird nicht zusammengefasst")
            for row in sums.head + sums.rest { XCTAssertTrue(excerpt.sums.contains(row), sample.name + ": " + row.title) }
        }
    }

    /// Beträge in der App stehen da wie auf dem Blatt, gleich welches Land am iPhone eingestellt ist (Prüf-Mac: USA).
    func testAmountsInTheAppReadLikeTheSheet() {
        XCTAssertEqual(120_497.euro, "1.204,97\u{00A0}€")
        XCTAssertEqual((-5_400).euro, "-54,00\u{00A0}€")
        XCTAssertEqual(120_400.wholeEuro, "1.204\u{00A0}€")
        XCTAssertEqual(83_825.euroInText, "838,25 €")
        for choice in AppLanguageChoice.allCases {
            LanguageSettings.shared.select(choice)
            for cents in [0, 5, 83_825, 120_497, -5_400, 123_456_789] {
                XCTAssertEqual(cents.euroInText, DocumentPDF.euro(cents), choice.rawValue)
                XCTAssertEqual(cents.euro, DocumentPDF.money(cents) + "\u{00A0}€", choice.rawValue)
            }
        }
    }

    func testExcerptSumsUpLongLists() {
        var doc = BillingDocument(kind: .invoice, number: "RE-1", issueDate: today)
        doc.items = (1...60).map { LineItem(title: "Leistung Nr. \($0)", unitPriceCents: 1_000) }
        let excerpt = SendExcerpt(doc)
        XCTAssertEqual(excerpt.lines.count, 3)
        XCTAssertEqual(excerpt.hidden, 57)
        XCTAssertEqual(excerpt.lines[0].detail, "", "ein Stück: der Preis steht schon rechts")
        doc.items = Array(doc.items.prefix(4))
        XCTAssertEqual(SendExcerpt(doc).lines.count, 4)
        XCTAssertEqual(SendExcerpt(doc).hidden, 0)
        XCTAssertEqual(SendExcerpt(doc).summary, T("send.items", 4, 4_000.euro.unbroken))
        doc.items = []
        XCTAssertEqual(SendExcerpt(doc).summary, "")
    }

    /// Ohne „Rechnungsbetrag“ darunter ist die große Zahl genau Netto plus Steuer.
    func testExcerptNamesTheTotalWhenItIsNotJustNetPlusTax() throws {
        for sample in Cases.all() {
            let excerpt = SendExcerpt(sample.document)
            if !excerpt.showsTotal { XCTAssertEqual(excerpt.sums.reduce(0) { $0 + $1.cents }, excerpt.total.cents, sample.name) }
        }
        for name in ["schlussrechnung", "schlussrechnung-zwei-abschlaege", "storno"] {
            XCTAssertTrue(SendExcerpt(try sample(name).document).showsTotal, name)
        }
    }

    func testAreasAlwaysShowTwoDigits() {
        XCTAssertEqual(LineItem(title: "", quantityMilli: 12_000, unit: .squareMetre, unitPriceCents: 1).quantityText, "12,00\u{00A0}m²")
        XCTAssertEqual(LineItem(title: "", quantityMilli: 2_500, unit: .hour, unitPriceCents: 1).quantityText.hasPrefix("2,5\u{00A0}"), true)
        XCTAssertEqual("DE02120300000000202051".inGroupsOfFour, "DE02 1203 0000 0000 2020 51")
    }

    func testNextStepIsWhatIsMissing() throws {
        let store = BillingStore(fileURL: nil)
        store.replaceAll(with: SampleData.make())
        let offer = try XCTUnwrap(store.offers.first { $0.customer.name == SampleData.finalCustomer })
        XCTAssertEqual(store.nextStep(forOffer: offer.id), .write(offer: offer.id, isFinal: true))
        let customer = try XCTUnwrap(store.customers.first { $0.party.name == SampleData.finalCustomer })
        XCTAssertEqual(store.nextStep(for: customer), .write(offer: offer.id, isFinal: true))
        let late = try XCTUnwrap(store.invoices.first { store.status(of: $0) == .overdue })
        let debtor = try XCTUnwrap(store.customers.first { $0.party.name == late.customer.name })
        XCTAssertEqual(store.nextStep(for: debtor), .remind(late.id), "eine überfällige Rechnung geht vor")
    }

    func testSketchTicksAreWholeMetres() {
        XCTAssertEqual(WallMini.metreStep(12), 1)
        XCTAssertEqual(WallMini.metreStep(1), 5)
        XCTAssertEqual(WallMini.metreStep(0.4), 10)
    }

    func testEInvoiceStaysOnOneLine() {
        XCTAssertEqual("Die E-Rechnung".keepsHyphen, "Die E-\u{2060}Rechnung")
        XCTAssertEqual("AN-1 und PDF".keepsHyphen, "AN-1 und PDF")
    }

    func testSafetyNoteSaysWhatToDo() {
        XCTAssertEqual(PhotoSuggestionView.warning("wasser", advice: "Hahn zudrehen"), T("photo.safety.do", "Wasser", "Hahn zudrehen"))
    }

    func testJobShareAddsUpToTheOrder() throws {
        let store = BillingStore(fileURL: nil)
        store.replaceAll(with: SampleData.make())
        let offer = try XCTUnwrap(store.offers.first { $0.customer.name == SampleData.finalCustomer })
        let share = try XCTUnwrap(JobShare(try XCTUnwrap(store.timeline(forOffer: offer.id))))
        XCTAssertEqual(share.paid, 0.3, accuracy: 0.001)
        XCTAssertEqual(share.open, 0)
        XCTAssertFalse(share.isOverdue)
        let waiting = try XCTUnwrap(store.offers.first { store.status(of: $0) == .sent })
        XCTAssertNil(JobShare(try XCTUnwrap(store.timeline(forOffer: waiting.id))), "noch nichts berechnet: kein Maßstab")
    }

    /// Barlow hat kein schmales Leerzeichen; im Französischen riss es eine Lücke in „2 823,52 €“.
    func testFrenchAmountsUseSpacesTheFontKnows() {
        LanguageSettings.shared.select(.fr)
        for text in [282_352.euro, 282_352.wholeEuro] {
            XCTAssertFalse(text.contains("\u{202F}") || text.contains("\u{2009}"), text)
        }
        XCTAssertEqual("2\u{202F}823".plainSpaces, "2\u{00A0}823")
    }

    /// Das Blatt schreibt Zahlen wie seine Sprache; das deutsche Blatt und die Werte der E-Rechnung bleiben, wie sie sind.
    func testSheetWritesNumbersInItsLanguage() throws {
        XCTAssertEqual(DocumentPDF.euro(120_497), "1.204,97 €")
        XCTAssertEqual(DocumentPDF.date(Cases.date(2026, 12, 4)), "04.12.2026")
        var doc = try XCTUnwrap(SampleData.make().documents.first { $0.customer.name == SampleData.draftCustomer })
        doc.homeownerHints = false  // die Sätze stehen in der Sprache der App
        let german = XRechnungCII.xml(for: doc, company: SampleData.company)
        LanguageSettings.shared.select(.fr)
        XCTAssertEqual(DocumentPDF.euro(120_497), "1\u{00A0}204,97 €")
        XCTAssertEqual(DocumentPDF.quantity(milli: 10_110), "10,11")
        XCTAssertEqual(XRechnungCII.xml(for: doc, company: SampleData.company), german)
        let pdf = try XCTUnwrap(PDFDocument(data: DocumentPDF.data(for: doc, company: SampleData.company))?.string)
        XCTAssertFalse(pdf.contains("1.204,97"))
        LanguageSettings.shared.select(.en)
        XCTAssertEqual(DocumentPDF.quantity(milli: 10_110).filter(\.isNumber), "1011")
    }

    /// Was fest am Kaufknopf steht, nennt immer Betrag, Zeitraum und Verlängerung, passend zum gewählten Abo.
    func testBuyButtonNamesPriceAndRenewal() {
        let year = MetrivaPaywall.Offer(id: "y", isYearly: true, price: "134,99 €", perMonth: nil, saving: nil, trialDays: 7)
        let month = MetrivaPaywall.Offer(id: "m", isYearly: false, price: "12,99 €", perMonth: nil, saving: nil, trialDays: 0)
        for offer in [year, month] {
            for line in [offer.renewalLine, offer.largeRenewalLine] {
                XCTAssertTrue(line.contains(offer.price.unbroken) && line.contains(offer.period), line)
                XCTAssertTrue(line.hasSuffix(T("paywall.renewsLine", "")), line)
                XCTAssertFalse(line.contains("%"), line)
            }
        }
        XCTAssertTrue(year.largeRenewalLine.contains("7"))
    }

    func testYearlySavingAndContactLinks() {
        XCTAssertEqual(MetrivaPaywall.saving(yearly: Decimal(13_499) / 100, monthly: Decimal(1_299) / 100), Decimal(2_089) / 100)
        XCTAssertNil(MetrivaPaywall.saving(yearly: 156, monthly: 13), "kein Vorteil: kein Satz")
        XCTAssertEqual(CustomerDetailView.contactURL("tel", "+49 (0)171 / 39 200-12")?.absoluteString, "tel:+491713920012")
        XCTAssertEqual(CustomerDetailView.contactURL("sms", "0171 3920012")?.absoluteString, "sms:01713920012")
        XCTAssertNil(CustomerDetailView.contactURL("tel", " "))
    }

    // MARK: Menüleiste

    func testBarDisappearsOnWritingAndSendingPages() {
        let navigator = Navigator()
        XCTAssertFalse(navigator.hidesBar)
        navigator.open(BillingDocument(kind: .invoice, number: "RE-1", issueDate: .now))
        XCTAssertTrue(navigator.hidesBar)
        navigator.closeAll()
        XCTAssertFalse(navigator.hidesBar)
    }

    /// „Senden“ ist ein eigener Schritt im Pfad, liegt über dem Dokument und kommt bei einem Doppeltipp nur einmal.
    func testSendingIsOneStepAboveItsDocument() {
        let navigator = Navigator()
        let invoice = BillingDocument(kind: .invoice, number: "RE-1", issueDate: .now)
        navigator.open(invoice)
        navigator.send(invoice.id)
        navigator.send(invoice.id)
        XCTAssertEqual(navigator.invoicePath, [DocRoute(id: invoice.id), DocRoute(id: invoice.id, sends: true)])
        let offer = BillingDocument(kind: .offer, number: "AN-1", issueDate: .now)
        navigator.open(offer)
        navigator.send(offer.id)
        XCTAssertEqual(navigator.offerPath, [DocRoute(id: offer.id), DocRoute(id: offer.id, sends: true)])
        XCTAssertEqual(navigator.invoicePath.count, 2, "der andere Bereich bleibt, wie er ist")
    }

    // MARK: Dateien und Fragebogen

    func testSendFilesHoldXMLOnlyWhenAsked() throws {
        let sample = try sample("standard")
        let both = SendFiles.write(doc: sample.document, company: sample.company, includeXML: true)
        XCTAssertEqual(both.map(\.pathExtension), ["pdf", "xml"])
        let pdf = SendFiles.write(doc: sample.document, company: sample.company, includeXML: false)
        XCTAssertEqual(pdf.map(\.pathExtension), ["pdf"])
        XCTAssertFalse(FileManager.default.fileExists(atPath: both[1].path), "die alte XML bleibt nicht liegen")
        SharedFiles.removeAll()
        XCTAssertFalse(FileManager.default.fileExists(atPath: pdf[0].path))
    }

    /// P15: Zahlung, neues Logo und andere Sprache ändern die gesendete Rechnung nicht; heraus kommen dieselben Bytes.
    func testSentInvoiceComesOutAsItWasSent() throws {
        let store = Cases.store()
        let doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        defer {
            SharedFiles.removeAll()
            if let kept = SentArchive.directory?.appendingPathComponent(doc.id.uuidString) { try? FileManager.default.removeItem(at: kept) }
        }
        let files = SendFiles.write(doc: doc, company: store.company, includeXML: true)
        let sent = try files.map { try Data(contentsOf: $0) }
        store.markSent(doc.id, files: files)
        store.addPayment(Payment(date: .now, amountCents: 10_000), to: doc.id)
        var company = store.company
        company.party.name = "Neuer Name"
        store.saveCompany(company)
        LanguageSettings.shared.select(.en)
        let current = try XCTUnwrap(store.document(doc.id))
        let again = SendFiles.write(doc: current, company: store.issuer(for: current), includeXML: true)
        XCTAssertEqual(again.map(\.lastPathComponent), files.map(\.lastPathComponent))
        XCTAssertEqual(try again.map { try Data(contentsOf: $0) }, sent)
        XCTAssertEqual(SendFiles.pdf(doc: current, company: store.company).data, sent[0], "auch die Vorschau")
    }

    /// Ohne abgelegte Datei (von einer älteren Fassung gesendet) entsteht sie einmal mit den Beträgen vom Versand: 214,20 statt 114,20.
    func testOldSentInvoiceIsRebuiltWithTheAmountsOfItsDay() throws {
        let store = Cases.store()
        let doc = Cases.document(.invoice, in: store, items: Cases.simpleItems())
        defer { if let kept = SentArchive.directory?.appendingPathComponent(doc.id.uuidString) { try? FileManager.default.removeItem(at: kept) } }
        store.markSent(doc.id, date: Cases.date(2026, 12, 2))
        store.addPayment(Payment(date: Cases.date(2026, 12, 9), amountCents: 10_000), to: doc.id)
        let current = try XCTUnwrap(store.document(doc.id))
        let made = SendFiles.pdf(doc: current, company: store.company).data
        let text = try XCTUnwrap(PDFDocument(data: made)?.string)
        XCTAssertTrue(text.contains("214,20"))
        XCTAssertFalse(text.contains("114,20"))
        XCTAssertEqual(SendFiles.pdf(doc: current, company: store.company).data, made)
    }

    /// P11: Abschlag mit Steuer, Rechnung ohne. Im PDF stehen alle Zahlen, die 115,74 ergeben.
    func testPDFExplainsPartialWithVATBeforeSmallBusiness() throws {
        let text = try text(sample("abschlag-vor-kleinunternehmer"))
        for amount in ["180,00", "54,00", "10,26", "64,26", "126,00", "115,74"] { XCTAssertTrue(text.contains(amount), amount) }
    }

    func testForeignCustomerShowsTheCountry() throws {
        XCTAssertTrue(DocumentPDF.lines(try sample("kunde-oesterreich").document.customer).hasSuffix("Österreich"))
        XCTAssertFalse(DocumentPDF.lines(Cases.customer()).contains("Deutschland"))
    }

    func testDeleteAllAlsoClearsSharedFiles() throws {
        let sample = try sample("standard")
        let files = SendFiles.write(doc: sample.document, company: sample.company, includeXML: true)
        XCTAssertTrue(FileManager.default.fileExists(atPath: files[0].path))
        let store = BillingStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent("handfest-loeschen-\(UUID().uuidString).json"))
        store.saveCompany(Cases.company())
        store.deleteAll()
        XCTAssertFalse(FileManager.default.fileExists(atPath: files[0].path))
        XCTAssertTrue(store.company.party.name.isEmpty)
    }

    /// Jede Antwort ändert etwas: „nur Firmen“ schaltet die XRechnung für neue Rechnungen ein.
    func testAnswerBusinessClientsTurnsOnEInvoice() {
        let store = BillingStore(fileURL: nil)
        AppRecipe.apply(OnboardingAnswers(values: ["clients": "private"]), to: store)
        XCTAssertFalse(store.company.prefersEInvoice)
        XCTAssertNil(store.draft(.invoice).wantsEInvoice)
        AppRecipe.apply(OnboardingAnswers(values: ["clients": "business"]), to: store)
        XCTAssertTrue(store.company.prefersEInvoice)
        XCTAssertEqual(store.draft(.invoice).wantsEInvoice, true)
    }

    // MARK: Beispieldaten

    func testSampleDocumentsForTheShotsExist() throws {
        let data = SampleData.make()
        let final = try XCTUnwrap(data.documents.first { $0.kind == .finalInvoice })
        XCTAssertEqual(final.deductions?.count, 1)
        XCTAssertTrue(data.documents.contains { $0.cancelledByNumber != nil })
        let draft = try XCTUnwrap(data.documents.first { $0.customer.name == SampleData.draftCustomer && $0.kind.isInvoice })
        XCTAssertTrue(Checklist.readyForEInvoice(draft, company: data.company))
        var gap = draft
        gap.customer.email = ""
        XCTAssertFalse(Checklist.readyForEInvoice(gap, company: data.company))
    }

    /// Die Beträge der Bilder: offen 2.823,52 €, davon 1.348,87 € überfällig; Auftrag Öztürk 1.072,41 € noch abzurechnen.
    func testSampleAmountsMatchTheDesign() throws {
        let store = BillingStore(fileURL: nil)
        store.replaceAll(with: SampleData.make())
        XCTAssertEqual(store.openSummary().open, 282_352)
        XCTAssertEqual(store.openSummary().overdue, 134_887)
        XCTAssertEqual(store.invoices(in: .drafts).map(\.totals.grossCents), [120_497])
        XCTAssertEqual(store.offers.filter { store.status(of: $0) == .sent }.reduce(0) { $0 + $1.totals.grossCents }, 507_416)
        let offer = try XCTUnwrap(store.offers.first { $0.customer.name == SampleData.finalCustomer })
        XCTAssertEqual(store.timeline(forOffer: offer.id)?.headline, .unbilled(107_241, paid: 45_960, of: 153_201))
        XCTAssertEqual(offer.workTitle, T("sample.work.bathroom"))
        XCTAssertEqual(SampleData.starter().documents.count, NewDocument.freeDocuments)
    }
}

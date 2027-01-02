import XCTest
import PhotoCore
@testable import Handfest

/// Neue Gestaltung der Angebote: die Aussage oben, die Summen der Gruppen, die Reihenfolge und die Höhe des Bildes.
@MainActor
final class OfferBoardTests: XCTestCase {
    private func makeStore(_ data: BillingData) -> BillingStore {
        let store = BillingStore(fileURL: nil)
        store.replaceAll(with: data)
        return store
    }

    /// Unabhängig nachgerechnet: zugesagt, keine gesendete Rechnung, abzüglich der gesendeten, nicht stornierten Abschläge.
    private func expected(_ store: BillingStore) -> Int {
        var sum = 0
        for offer in store.offers where offer.decision == .accepted {
            let own = store.documents.filter { $0.convertedFrom == offer.id && $0.sentAt != nil && $0.cancelledByNumber == nil }
            if own.contains(where: { $0.kind == .invoice || $0.kind == .finalInvoice }) { continue }
            let billed = own.reduce(0) { $0 + $1.totals.grossCents }
            sum += offer.totals.grossCents - billed
        }
        return sum
    }

    func testNumberOnTopIsTheSumOfTheRowsBelow() throws {
        let store = makeStore(SampleData.make())
        let board = store.offerBoard
        XCTAssertEqual(board.accepted.map(\.offer.customer.name), ["Familie Öztürk", "Lenz Immobilien"], "der größte Betrag zuerst")
        XCTAssertEqual(board.accepted.map(\.cents), [107_241, 57_596])
        XCTAssertEqual(board.toBillCents, 164_837)
        XCTAssertEqual(board.toBillCents, expected(store))
        XCTAssertEqual(board.waitingCents, 507_416)
        XCTAssertEqual(board.waiting.map(\.customer.name), ["Hotel Drusel", "Zahnarztpraxis Seidel"], "was zuerst abläuft, zuerst")
        XCTAssertEqual(board.count, store.offers.count, "kein Angebot fehlt")
        let first = try XCTUnwrap(board.accepted.first)
        XCTAssertEqual(board.lead, .bill(first))
        XCTAssertTrue(first.isPartlyBilled)
        XCTAssertEqual(first.billedCents, 45_960)
    }

    func testNumberFollowsEveryStep() throws {
        let store = makeStore(SampleData.make())
        let job = try XCTUnwrap(store.offerBoard.accepted.last)
        // Ein angefangener Abschlag ist noch keine Rechnung.
        let partial = try XCTUnwrap(store.partialInvoice(from: job.id, basisPoints: 3_000))
        XCTAssertEqual(store.offerBoard.toBillCents, 164_837)
        XCTAssertEqual(store.offerBoard.accepted.last?.isPartlyBilled, false)
        XCTAssertTrue(store.markSent(partial.id))
        XCTAssertEqual(store.offerBoard.toBillCents, 164_837 - partial.totals.grossCents)
        XCTAssertEqual(store.offerBoard.toBillCents, expected(store))
        XCTAssertNotNil(store.cancel(partial.id))
        XCTAssertEqual(store.offerBoard.toBillCents, 164_837, "storniert zählt wieder mit")
        // Die Rechnung im Entwurf ändert nichts, die gesendete nimmt den Auftrag heraus.
        let invoice = try XCTUnwrap(store.convertToInvoice(job.id))
        XCTAssertEqual(store.offerBoard.toBillCents, 164_837)
        XCTAssertEqual(store.offerBoard.accepted.last?.hasDraft, true)
        XCTAssertTrue(store.markSent(invoice.id))
        XCTAssertEqual(store.offerBoard.toBillCents, 107_241)
        XCTAssertEqual(store.offerBoard.toBillCents, expected(store))
        XCTAssertTrue(store.offerBoard.done.contains { $0.id == job.id })
    }

    func testAnswerMovesTheOffer() throws {
        let store = makeStore(SampleData.make())
        let waiting = try XCTUnwrap(store.offerBoard.waiting.first)
        store.setDecision(.accepted, for: waiting.id)
        XCTAssertEqual(store.offerBoard.toBillCents, 164_837 + waiting.totals.grossCents)
        XCTAssertEqual(store.offerBoard.toBillCents, expected(store))
        store.setDecision(.declined, for: waiting.id)
        XCTAssertEqual(store.offerBoard.toBillCents, 164_837)
        XCTAssertTrue(store.offerBoard.done.contains { $0.id == waiting.id })
    }

    func testWithoutAcceptedOffersTheNextToExpireLeads() throws {
        let store = makeStore(SampleData.oneOffer())
        let board = store.offerBoard
        let only = try XCTUnwrap(board.waiting.first)
        XCTAssertEqual(board.count, 1)
        XCTAssertEqual(board.lead, .answer(only))
        XCTAssertTrue(board.otherWaiting.isEmpty)
        XCTAssertEqual(board.waitingCents, 210_868)
        XCTAssertEqual(OfferBoard(documents: [], today: .now).lead, OfferBoard.Lead.none)
    }

    func testMixedOffersKeepTheirPictureAndExpiredComesFirst() throws {
        let store = makeStore(SampleData.offerMix())
        let board = store.offerBoard
        XCTAssertEqual(board.toBillCents, expected(store))
        XCTAssertEqual(board.drafts.count, 1)
        let expired = try XCTUnwrap(board.waiting.first)
        XCTAssertTrue(store.isExpired(expired))
        guard case .sketch = store.workPicture(for: board.accepted.first?.id) else { return XCTFail("gemessene Wand") }
        XCTAssertEqual(store.workPicture(for: board.accepted.last?.id), .drawing(WorkDrawing(title: T("sample.work.tap"))))
        XCTAssertGreaterThan(board.accepted.first?.line.openCents ?? 0, 0, "Abschlag gesendet, noch nicht bezahlt")
    }

    /// In der Liste gibt es nur Fotos und Zeichen, keine winzige Wand; das Foto bleibt das Foto.
    func testRowsShowPhotoOrSymbolOnly() throws {
        for data in [SampleData.make(), SampleData.offerMix()] {
            let store = makeStore(data)
            let board = store.offerBoard
            let rows: [BillingDocument] = board.waiting + board.otherAccepted.map(\.offer)
            XCTAssertFalse(rows.isEmpty)
            for doc in rows {
                let picture = store.workPicture(for: doc.id), shown = picture.inRow(title: doc.workTitle)
                if case .sketch = picture {
                    XCTAssertEqual(shown, .drawing(WorkDrawing(title: doc.workTitle)), doc.workTitle)
                } else {
                    XCTAssertEqual(shown, picture, doc.workTitle)
                }
            }
        }
        let store = makeStore(SampleData.make())
        let wall = try XCTUnwrap(store.offerBoard.waiting.last)
        guard case .sketch = store.workPicture(for: wall.id) else { return XCTFail("gemessene Wand") }
        XCTAssertEqual(WorkPicture.photo("a").inRow(title: wall.workTitle), .photo("a"))
    }

    /// Ohne Foto ist der Streifen flach, das Foto behält seine Höhe.
    func testOnlyPhotosAreTall() throws {
        let store = makeStore(SampleData.offerMix())
        let wall = store.workPicture(for: store.offerBoard.accepted.first?.id)
        guard case .sketch(let measurement) = wall else { return XCTFail("gemessene Wand") }
        XCTAssertEqual(measurement.areaText, "24,00 m²".unbroken)
        for photo in [CGFloat(104), 136, 176, 300] {
            XCTAssertEqual(LeadPicture.height(for: .photo("a"), photo: photo), photo)
            for picture in [wall, .drawing(.tool), WorkPicture.none] {
                XCTAssertEqual(LeadPicture.height(for: picture, photo: photo), LeadPicture.strip)
            }
        }
    }

    /// Die Aussage oben stimmt: bezahlt und Rest ergeben das Angebot, und jede Gruppe enthält, was ihre Überschrift sagt.
    func testLeadStatementAndGroupsAddUp() throws {
        let board = makeStore(SampleData.make()).offerBoard
        guard case .bill(let job) = board.lead else { return XCTFail("zugesagter Auftrag oben") }
        XCTAssertEqual(job.line.paidCents, 45_960)
        XCTAssertEqual(job.line.offerCents, 153_201)
        XCTAssertEqual(job.line.openCents, 0)
        XCTAssertEqual(job.cents + job.line.paidCents, job.line.offerCents)
        XCTAssertEqual(board.otherToBill.map(\.cents), [57_596])
        XCTAssertTrue(board.settled.isEmpty)
        XCTAssertEqual(job.cents + board.otherToBill.reduce(0) { $0 + $1.cents }, board.toBillCents, "samt dem Auftrag oben")
    }

    /// Rechts in der Überschrift steht genau die Summe der Zeilen darunter, erst ab zwei Zeilen.
    func testGroupSumsAreTheRowsBelow() throws {
        let store = makeStore(SampleData.make())
        XCTAssertNil(store.offerBoard.billSum, "nur ein weiterer Auftrag: sein Betrag steht schon daneben")
        XCTAssertEqual(store.offerBoard.waitingSum, OfferBoard.GroupSum(cents: 507_416, isRest: false), "keines davon steht oben")
        let first = try XCTUnwrap(store.offerBoard.waiting.first)
        store.setDecision(.accepted, for: first.id)
        let board = store.offerBoard
        XCTAssertEqual(board.otherToBill.count, 2)
        guard case .bill(let top) = board.lead else { return XCTFail("zugesagter Auftrag oben") }
        let sum = try XCTUnwrap(board.billSum)
        XCTAssertTrue(sum.isRest)
        XCTAssertEqual(sum.cents, board.otherToBill.reduce(0) { $0 + $1.cents })
        XCTAssertEqual(sum.cents, board.toBillCents - top.cents, "ohne den Betrag, der oben steht")
        XCTAssertNil(board.waitingSum, "nur noch eines wartet")
    }

    /// Steht das erste wartende Angebot groß oben, zählt die Überschrift nur die übrigen.
    func testWaitingSumLeavesOutTheLead() throws {
        let store = makeStore(SampleData.offersWaiting())
        XCTAssertNil(store.offerBoard.waitingSum, "nur ein weiteres")
        XCTAssertNil(OfferBoard(documents: [], today: .now).billSum)
        let mixed = makeStore(SampleData.offerMix())
        for job in mixed.offerBoard.accepted { mixed.setDecision(.declined, for: job.id) }
        let board = mixed.offerBoard
        guard case .answer(let top) = board.lead else { return XCTFail("nichts zugesagt: ein wartendes steht oben") }
        let sum = try XCTUnwrap(board.waitingSum)
        XCTAssertTrue(sum.isRest)
        XCTAssertEqual(sum.cents, board.waitingCents - top.totals.grossCents)
    }

    /// Die Aussage oben und die Rechnung, die der Knopf öffnet, nennen denselben Betrag.
    private func assertMatchesInvoice(_ store: BillingStore, _ id: UUID, line: UInt = #line) throws {
        let board = store.offerBoard
        let job = try XCTUnwrap(board.accepted.first { $0.id == id }, line: line)
        XCTAssertEqual(board.toBillCents, board.accepted.reduce(0) { $0 + $1.cents }, line: line)
        let invoice = try XCTUnwrap(store.convertToInvoice(id), line: line)
        XCTAssertEqual(job.cents, invoice.totals.dueCents, line: line)
        XCTAssertEqual(store.offerBoard.accepted.first { $0.id == id }?.cents, invoice.totals.dueCents, "auch mit dem Entwurf", line: line)
    }

    func testStatementEqualsTheInvoice() throws {
        for data in [SampleData.make(), SampleData.offerMix()] {
            for id in makeStore(data).offerBoard.accepted.map(\.id) { try assertMatchesInvoice(makeStore(data), id) }
        }
    }

    /// Geld auf einem nicht gesendeten Abschlag: Die Schlussrechnung zieht es nicht ab, die Seite nennt es.
    func testMoneyOnAnUnsentPartialIsNamedNotDeducted() throws {
        let store = makeStore(SampleData.make())
        let id = try XCTUnwrap(store.offerBoard.accepted.last?.id)
        let partial = try XCTUnwrap(store.partialInvoice(from: id, basisPoints: 3_000))
        store.addPayment(Payment(date: .now, amountCents: 10_000), to: partial.id)
        let job = try XCTUnwrap(store.offerBoard.accepted.first { $0.id == id })
        XCTAssertEqual(job.cents, 57_596)
        XCTAssertEqual(job.billedCents, 0, "nichts gesendet, also nichts berechnet")
        XCTAssertEqual(job.apartCents, 10_000)
        XCTAssertEqual(job.paidCents, 0)
        try assertMatchesInvoice(store, id)
    }

    /// Geld auf einem stornierten Abschlag bleibt dort; berechnet ist danach nichts mehr.
    func testMoneyOnACancelledPartialIsNamedNotDeducted() throws {
        let store = makeStore(SampleData.make())
        let id = try XCTUnwrap(store.offerBoard.accepted.first?.id)
        let partial = try XCTUnwrap(store.partialInvoices(for: id).first)
        XCTAssertNotNil(store.cancel(partial.id))
        let job = try XCTUnwrap(store.offerBoard.accepted.first { $0.id == id })
        XCTAssertEqual(job.cents, 153_201)
        XCTAssertEqual(job.billedCents, 0)
        XCTAssertEqual(job.apartCents, 45_960)
        XCTAssertEqual(job.paidCents, 0)
        try assertMatchesInvoice(store, id)
    }

    /// Mehr bezahlt als berechnet: „schon berechnet“ nennt den gesendeten Abschlag, nicht die Zahlung.
    func testBilledIsWhatWasSent() throws {
        let store = makeStore(SampleData.make())
        let id = try XCTUnwrap(store.offerBoard.accepted.first?.id)
        let partial = try XCTUnwrap(store.partialInvoices(for: id).first)
        store.addPayment(Payment(date: .now, amountCents: 5_000), to: partial.id)
        let job = try XCTUnwrap(store.offerBoard.accepted.first { $0.id == id })
        XCTAssertEqual(job.billedCents, 45_960)
        XCTAssertEqual(job.paidCents, 50_960)
        XCTAssertEqual(job.cents, 107_241)
        try assertMatchesInvoice(store, id)
    }

    /// Alte Messungen eines Auftrags, der jetzt oben steht, oder eines gelöschten zählen nicht.
    func testOnlyVisibleRowsAreMeasured() throws {
        let store = makeStore(SampleData.make())
        let board = store.offerBoard
        let lead = try XCTUnwrap(board.accepted.first?.id), row = try XCTUnwrap(board.otherToBill.first?.id)
        XCTAssertEqual(board.rowEnds([lead: 50, row: 126, UUID(): 300]), [126])
        XCTAssertEqual(board.rowIDs.count, board.count - 1)
        let waiting = makeStore(SampleData.offersWaiting()).offerBoard
        XCTAssertEqual(waiting.rowIDs, Set(waiting.otherWaiting.map(\.id)))
    }

    func testOnlyWaitingOffersAskForTheAnswer() throws {
        let board = makeStore(SampleData.offersWaiting()).offerBoard
        let first = try XCTUnwrap(board.waiting.first)
        XCTAssertEqual(board.lead, .answer(first))
        XCTAssertEqual(board.waiting.count, 2)
        XCTAssertEqual(board.otherWaiting.count, 1)
        XCTAssertTrue(board.otherToBill.isEmpty)
    }

    /// Der erste Blick endet unter einer ganzen Zeile, auf dem kleinen wie auf großen iPhones.
    func testPictureLeavesWholeRows() {
        let rows: [CGFloat] = [126, 252, 332, 412]
        for (screen, visible) in [(CGFloat(667), CGFloat(601)), (812, 712), (852, 752), (956, 856)] {
            let text: CGFloat = 186
            let height = OfferFit.height(screen: screen, visible: visible, text: text, rowEnds: rows)
            XCTAssertTrue(rows.contains(visible - text - height), "\(screen): \(height)")
            XCTAssertGreaterThanOrEqual(height, 160)
            XCTAssertLessThanOrEqual(height, screen * 0.42 + 1)
            XCTAssertLessThan(height + text, visible, "Hauptknopf zu sehen")
        }
    }

    func testPictureWithoutRows() {
        XCTAssertEqual(OfferFit.height(screen: 0, visible: 0, text: 0, rowEnds: []), 290, "vor dem Messen")
        XCTAssertEqual(OfferFit.height(screen: 800, visible: 700, text: 200, rowEnds: [], isAlone: true), 448, accuracy: 1)
        XCTAssertEqual(OfferFit.height(screen: 800, visible: 700, text: 400, rowEnds: [], isAlone: true), 300, "füllt genau den Rest")
        XCTAssertEqual(OfferFit.height(screen: 800, visible: 700, text: 450, rowEnds: [900]), 250, "der Knopf bleibt sichtbar")
        // Nur ein Zeichen: niedriger als ein Foto.
        let quiet = OfferFit.height(screen: 852, visible: 752, text: 186, rowEnds: [], isQuiet: true)
        XCTAssertLessThan(quiet, OfferFit.height(screen: 852, visible: 752, text: 186, rowEnds: []))
    }

    /// Mit den echten Zeilen: auf dem SE und auf großen iPhones ist in „Wartet auf Antwort“ mindestens ein Angebot ganz zu sehen.
    func testThePictureLeavesRoomForAWaitingOffer() {
        let small = OfferFit.height(screen: 667, visible: 613, text: 175, rowEnds: [118, 236, 320])
        XCTAssertEqual(small, 202)
        for (screen, visible) in [(CGFloat(812), CGFloat(724)), (852, 764), (874, 786), (956, 868)] {
            let height = OfferFit.height(screen: screen, visible: visible, text: 174, rowEnds: [111, 225, 322])
            XCTAssertLessThanOrEqual(height, screen * 0.38 + 1, "\(screen)")
            XCTAssertGreaterThanOrEqual(height, 216, "\(screen)")
            XCTAssertLessThanOrEqual(height + 174 + 225, visible, "\(screen)")
        }
    }

    /// Über einer flachen Wand bleibt kein leerer Raum, und sie wird nie zu klein zum Lesen.
    func testAMeasuredWallGetsOnlyTheHeightItNeeds() throws {
        let flat = SiteMeasurement(parts: [SiteMeasurement.Part(length: "9,60", height: "2,50")])
        let range = WallSketch.heights(flat, width: 402, top: 109)
        XCTAssertEqual(range.upperBound, 109 + 78 + 2.5 * 336 / 9.6, accuracy: 0.5)
        let height = OfferFit.height(screen: 874, visible: 786, text: 190, rowEnds: [], sketch: range)
        XCTAssertLessThanOrEqual(height, range.upperBound + 1)
        XCTAssertGreaterThanOrEqual(height, range.lowerBound)
        let fitted = OfferFit.height(screen: 874, visible: 786, text: 190, rowEnds: [111, 225, 322], sketch: range)
        XCTAssertEqual(fitted, 274)
        for width in [CGFloat(0), 375, 440] {
            for wall in [flat, .example, SiteMeasurement(), SiteMeasurement(parts: [SiteMeasurement.Part(length: "40", height: "1")])] {
                let shown = WallSketch.heights(wall, width: width, top: 76)
                XCTAssertGreaterThan(shown.lowerBound, 76 + 78)
                XCTAssertTrue(shown.upperBound.isFinite)
            }
        }
        XCTAssertEqual(flat.caption, T("measure.detail", T("measure.wall")))
    }
}

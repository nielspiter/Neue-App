import XCTest
import PhotoCore
@testable import Handfest

/// Neue Gestaltung der Angebote: die Zahl oben, was groß steht und die Reihenfolge darunter.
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

    func testTermRunsFromSendingToTheLastDay() throws {
        let calendar = Calendar.inApp
        let today = Date.now
        func day(_ offset: Int) -> Date { calendar.date(byAdding: .day, value: offset, to: today) ?? today }
        let term = try XCTUnwrap(OfferTerm(start: day(-25), end: day(5), today: today))
        XCTAssertEqual(term.days, 30)
        XCTAssertEqual(term.left, 5)
        XCTAssertEqual(term.elapsedShare, 25.0 / 30, accuracy: 0.0001)
        XCTAssertEqual(OfferTerm(start: day(-33), end: day(-3), today: today)?.left, 0, "abgelaufen")
        XCTAssertNil(OfferTerm(start: today, end: today, today: today))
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

    /// Der Balken ist im Maß: bezahlt und berechnet zusammen nie mehr als das Ganze.
    func testPlainBarIsTrueToScale() {
        XCTAssertEqual(PlainBar.widths([0.3, 0.2], in: 200), [60, 40])
        XCTAssertEqual(PlainBar.widths([0.75, 0.5], in: 200), [150, 50])
        XCTAssertEqual(PlainBar.widths([-1, 1], in: 200), [0, 200])
        XCTAssertEqual(PlainBar.widths([0.5], in: 0), [0])
    }
}

import XCTest
import ImageIO
import UniformTypeIdentifiers
import UIKit
@testable import Restitu

/// Neue und vorgemerkte Klagen, Belege an einer Akte (28.12.2026).
@MainActor
final class BelegeUndKlagenTests: XCTestCase {
    private var suite = ""
    private var defaults = UserDefaults.standard
    private var folder = FileManager.default.temporaryDirectory

    override func setUp() async throws {
        suite = "restitu-test-\(UUID().uuidString)"
        defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        folder = FileManager.default.temporaryDirectory.appendingPathComponent(suite, isDirectory: true)
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suite)
        try? FileManager.default.removeItem(at: folder)
    }

    private func local(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12) -> Date {
        Calendar.current.date(from: DateComponents(year: y, month: m, day: d, hour: h))!
    }

    /// Ferndatei: der mitgelieferte Stand mit einem weiteren Eintrag „test-bald“ im genannten Stand.
    private func remote(_ registration: String, updated: String) throws -> Data {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "verfahren", withExtension: "json"))
        var file = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
        var list = try XCTUnwrap(file["proceedings"] as? [[String: Any]])
        list.append(["id": "test-bald", "kind": "consumer", "title": "Testklage", "plaintiff": "Verband", "defendant": "Firma", "affected": "Test",
                     "source": "https://example.com", "verified": false, "remedy": true, "registration": registration])
        file["proceedings"] = list
        file["updated"] = updated
        return try JSONSerialization.data(withJSONObject: file)
    }

    // MARK: Klagen

    func testNewRemoteEntryIsMarkedNewUntilOpened() async throws {
        let data = try remote("soon", updated: "2099-01-01"), now = local(2027, 1, 10)
        let store = CatalogStore(cacheURL: nil, defaults: defaults, now: now) { data }
        XCTAssertTrue(store.proceedings.allSatisfy { !store.memory.isNew($0.id, now: now) }, "beim ersten Mal ist nichts neu")
        await store.refresh(now: now)
        XCTAssertEqual(store.proceedings.filter { store.memory.isNew($0.id, now: now) }.map(\.id), ["test-bald"])
        XCTAssertTrue(ClaimMemory.load(defaults).isNew("test-bald", now: now), "gilt auch nach einem Neustart")
        XCTAssertFalse(store.memory.isNew("test-bald", now: local(2027, 3, 1)), "nach 30 Tagen nicht mehr neu")
        store.markSeen("test-bald")
        XCTAssertFalse(store.memory.isNew("test-bald", now: now))
    }

    func testWatchedClaimReportsTheOpening() async throws {
        final class Remote { var data = Data() }
        let source = Remote()
        source.data = try remote("soon", updated: "2099-01-01")
        let store = CatalogStore(cacheURL: nil, defaults: defaults, now: local(2027, 1, 10)) { source.data }
        await store.refresh(now: local(2027, 1, 10))
        func plans(_ now: Date, _ cases: [CaseFile] = []) -> [ReminderPlanner.Plan] {
            ReminderPlanner.watchPlans(store.proceedings, memory: store.memory, cases: cases, now: now)
        }
        XCTAssertTrue(plans(local(2027, 1, 10)).isEmpty, "ohne Vormerken keine Erinnerung")

        store.setWatched("test-bald", true, now: local(2027, 1, 10))
        XCTAssertEqual(plans(local(2027, 1, 10)).map(\.id), ["restitu.look.test-bald"])
        XCTAssertEqual(plans(local(2027, 1, 10)).first?.date, local(2027, 2, 7, 9))

        // Ein Abruf ohne neuen Stand verschiebt nur den Tag zum Nachsehen.
        await store.refresh(now: local(2027, 1, 20))
        XCTAssertEqual(plans(local(2027, 1, 20)).first?.date, local(2027, 2, 17, 9))

        source.data = try remote("open", updated: "2099-02-01")
        await store.refresh(now: local(2027, 1, 25))
        XCTAssertTrue(store.memory.hasOpened("test-bald"))
        let open = plans(local(2027, 1, 25))
        XCTAssertEqual(open.map(\.id), ["restitu.open.test-bald"])
        XCTAssertEqual(open.first?.date, local(2027, 1, 26, 9))
        // Schon angemeldet: nichts mehr zu erinnern.
        let joined = CaseFile(kind: .proceeding, counterparty: "Firma")
        joined.proceedingID = "test-bald"; joined.markRegistered(local(2027, 1, 25))
        XCTAssertTrue(plans(local(2027, 1, 25), [joined]).isEmpty)

        store.markSeen("test-bald")
        XCTAssertTrue(plans(local(2027, 1, 25)).isEmpty, "gelesen heißt erledigt")
    }

    func testDeletingForgetsClaims() async throws {
        let data = try remote("soon", updated: "2099-01-01")
        let store = CatalogStore(cacheURL: nil, defaults: defaults) { data }
        await store.refresh()
        store.setWatched("test-bald", true)
        store.forget()
        XCTAssertNil(defaults.data(forKey: ClaimMemory.key))
        XCTAssertFalse(store.memory.isWatched("test-bald")); XCTAssertFalse(store.memory.isNew("test-bald", now: .now))
    }

    // MARK: Belege

    private func pdf() -> Data {
        UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: 200, height: 200)).pdfData { $0.beginPage() }
    }

    /// Ein Foto mit Aufnahmeort, wie es aus der Mediathek kommt.
    private func photo() throws -> Data {
        let format = UIGraphicsImageRendererFormat(); format.scale = 1
        let image = UIGraphicsImageRenderer(size: CGSize(width: 3000, height: 1500), format: format).image { context in
            UIColor.red.setFill(); context.fill(CGRect(x: 0, y: 0, width: 3000, height: 1500))
        }
        let out = NSMutableData()
        let target = try XCTUnwrap(CGImageDestinationCreateWithData(out, UTType.jpeg.identifier as CFString, 1, nil))
        let place: [CFString: Any] = [kCGImagePropertyGPSDictionary: [kCGImagePropertyGPSLatitude: 50.1, kCGImagePropertyGPSLatitudeRef: "N"]]
        CGImageDestinationAddImage(target, try XCTUnwrap(image.cgImage), place as CFDictionary)
        XCTAssertTrue(CGImageDestinationFinalize(target))
        return out as Data
    }

    private func properties(_ data: Data) throws -> [CFString: Any] {
        let source = try XCTUnwrap(CGImageSourceCreateWithData(data as CFData, nil))
        return try XCTUnwrap(CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any])
    }

    func testReceiptsSurviveARestartAndGoWithTheCase() throws {
        let mine = UUID(), other = UUID()
        let store = ReceiptStore(folder: folder)
        try store.add(ReceiptFile(pdf()), name: "Ticket.pdf", to: mine)
        try store.add(ReceiptFile(pdf()), name: "Ticket.pdf", to: mine)
        try store.add(ReceiptFile(photo()), name: "../../Boarding.heic", to: other)

        let again = ReceiptStore(folder: folder)
        XCTAssertEqual(Set(again.list(mine).map(\.lastPathComponent)), ["Ticket.pdf", "Ticket 2.pdf"])
        XCTAssertEqual(again.list(other).count, 1)
        XCTAssertEqual(again.list(other).first?.deletingLastPathComponent().lastPathComponent, other.uuidString, "bleibt im Ordner der Akte")

        again.removeAll(of: mine)
        XCTAssertTrue(ReceiptStore(folder: folder).list(mine).isEmpty); XCTAssertEqual(again.list(other).count, 1)
        again.sweep(keep: [mine])
        XCTAssertTrue(again.list(other).isEmpty, "Belege ohne Akte verschwinden")
    }

    func testPhotosLoseTheirLocation() throws {
        let raw = try photo()
        XCTAssertNotNil(try properties(raw)[kCGImagePropertyGPSDictionary])
        let file = try ReceiptFile(raw)
        XCTAssertEqual(file.ext, "jpg")
        XCTAssertNil(try properties(file.data)[kCGImagePropertyGPSDictionary])
        XCTAssertEqual(try properties(file.data)[kCGImagePropertyPixelWidth] as? Int, ReceiptFile.maxPixels)
    }

    func testReceiptLimits() throws {
        XCTAssertThrowsError(try ReceiptFile(Data("kein Bild".utf8))) { XCTAssertEqual($0 as? ReceiptFile.Problem, .unreadable) }
        let big = Data("%PDF".utf8) + Data(count: ReceiptFile.maxBytes)
        XCTAssertThrowsError(try ReceiptFile(big)) { XCTAssertEqual($0 as? ReceiptFile.Problem, .large) }
        let id = UUID(), store = ReceiptStore(folder: folder), file = try ReceiptFile(pdf())
        for _ in 0..<ReceiptStore.maxPerCase { try store.add(file, name: "", to: id) }
        XCTAssertEqual(store.list(id).count, ReceiptStore.maxPerCase)
        XCTAssertThrowsError(try store.add(file, name: "", to: id)) { XCTAssertEqual($0 as? ReceiptFile.Problem, .full) }
    }

    func testBackupCarriesReceipts() throws {
        let c = CaseFile(kind: .flight, counterparty: "Lufthansa")
        let store = ReceiptStore(folder: folder)
        try store.add(ReceiptFile(pdf()), name: "Ticket.pdf", to: c.uuid)
        let data = BackupDocument(cases: [c], receipts: [c.uuid: store.records(c.uuid)]).data
        store.removeAll()
        let record = try XCTUnwrap(BackupDocument.read(data)?.first)
        XCTAssertEqual(store.restore(record.receipts ?? [], to: record.uuid), 0)
        XCTAssertEqual(store.list(c.uuid).map(\.lastPathComponent), ["Ticket.pdf"])
        // Ältere Sicherungen kennen keine Belege und bleiben lesbar.
        XCTAssertNil(try XCTUnwrap(BackupDocument.read(BackupDocument(cases: [c]).data)?.first).receipts)
    }
}

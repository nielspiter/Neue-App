import XCTest
@testable import Wiederwert

/// WW-0110: Sicherung des Stapels als Datei und Einlesen, ohne Datenverlust. Fester Zeitpunkt und Zeitzone, nie `Date()`.
final class WW0110BackupTests: XCTestCase {
    /// 8.12.2026, 12:00 UTC.
    private let now = Date(timeIntervalSince1970: 1_796_731_200)

    private func fullItem() throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: Data([1, 2, 3]), strategy: .fair)
        item.createdAt = now.addingTimeInterval(-86_400 * 10)
        item.studioPhoto = Data([4]); item.useStudioPhoto = true; item.croppedPhoto = Data([5])
        item.stage = .sold; item.askingPrice = 30; item.priceOrigin = PriceOrigin.own.rawValue
        item.listedAt = now.addingTimeInterval(-86_400 * 5); item.soldAt = now.addingTimeInterval(-86_400)
        item.soldPrice = 28; item.shippedAt = now; item.listingReadyAt = now.addingTimeInterval(-86_400 * 6)
        item.parcelSize = "small"; item.shippingIncluded = true; item.confirmedFactsRaw = "brand,size"
        item.priceKindRaw = "negotiable"; item.quantity = 2; item.lengthCm = 30; item.widthCm = 20; item.heightCm = 5
        item.purchasePrice = 12; item.onlinePlatformsRaw = "vinted"; item.soldPlatformRaw = "vinted"
        item.removedPlatformsRaw = "ebay"; item.listedBoersenRaw = "vinted"; item.listingsData = Data([6])
        item.scanPhotosData = Data([7, 8])
        return item
    }

    func testHinUndZurueckOhneVerlust() throws {
        let original = try fullItem()
        let data = try StackBackup.encode(StackBackup.make([original], now: now))
        let file = try StackBackup.decode(data)
        XCTAssertEqual(file.createdAt, now)
        let result = StackBackup.restore(file, existing: [], make: StackBackup.item(from:))
        XCTAssertEqual(result.outcome, StackBackup.Outcome(added: 1, skipped: 0))
        let restored = try XCTUnwrap(result.items.first)
        XCTAssertEqual(StackBackup.Item(restored), StackBackup.Item(original), "jedes Feld kommt zurück")
        XCTAssertEqual(restored.purchasePrice, 12)
        XCTAssertEqual(restored.scanPhotosData, Data([7, 8]))
    }

    func testVorhandeneTeileBleiben() throws {
        let a = try fullItem(), b = try fullItem()
        let file = StackBackup.make([a, b], now: now)
        let result = StackBackup.restore(file, existing: [a.id], make: StackBackup.item(from:))
        XCTAssertEqual(result.outcome, StackBackup.Outcome(added: 1, skipped: 1))
        XCTAssertEqual(result.items.map(\.id), [b.id])
        let twice = StackBackup.restore(StackBackup.File(app: "Wiederwert", version: 1, createdAt: now,
                                                         items: file.items + file.items), existing: [], make: StackBackup.item(from:))
        XCTAssertEqual(twice.outcome.added, 2, "doppelte Einträge nur einmal")
    }

    func testFremdeOderNeuereDatei() throws {
        XCTAssertThrowsError(try StackBackup.decode(Data("{}".utf8))) { XCTAssertEqual($0 as? StackBackup.Failure, .unreadable) }
        var other = StackBackup.make([], now: now)
        other.app = "GainPlate"
        XCTAssertThrowsError(try StackBackup.decode(try StackBackup.encode(other))) {
            XCTAssertEqual($0 as? StackBackup.Failure, .unreadable)
        }
        var newer = StackBackup.make([], now: now)
        newer.version = StackBackup.version + 1
        XCTAssertThrowsError(try StackBackup.decode(try StackBackup.encode(newer))) {
            XCTAssertEqual($0 as? StackBackup.Failure, .tooNew)
        }
    }

    /// Jedes gespeicherte Feld von `ClosetItem` steht in der Sicherung (sonst ginge es beim Umzug verloren).
    func testJedesFeldIstGesichert() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Models.swift")
        let source = try String(contentsOf: url, encoding: .utf8)
        let start = try XCTUnwrap(source.range(of: "final class ClosetItem"))
        let body = source[start.upperBound...]
        let end = body.range(of: "\n    init(")?.lowerBound ?? body.endIndex
        let regex = try NSRegularExpression(pattern: "^    (?:@Attribute\\([^)]*\\) )?var ([A-Za-z]+)\\s*:", options: [.anchorsMatchLines])
        let text = String(body[..<end])
        let stored = Set(regex.matches(in: text, range: NSRange(text.startIndex..., in: text)).compactMap {
            Range($0.range(at: 1), in: text).map { String(text[$0]) }
        })
        XCTAssertGreaterThan(stored.count, 30)
        let backed = Set(Mirror(reflecting: StackBackup.Item(try fullItem())).children.compactMap(\.label))
        XCTAssertEqual(stored.subtracting(backed), [], "Felder fehlen in der Sicherung")
    }

    func testDateinameMitDatum() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        XCTAssertEqual(StackBackup.fileName(now: now, calendar: calendar), "Wiederwert-Sicherung-2026-12-08.json")
    }

    func testTexteZweisprachig() throws {
        let keys = ["backup.title", "backup.profile.note", "backup.lead", "backup.privacy", "backup.make", "backup.read",
                    "backup.read.note", "backup.read.done", "backup.tooNew", "backup.failed"]
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            for key in keys {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", "\(key) \(lang)")
            }
        }
    }
}

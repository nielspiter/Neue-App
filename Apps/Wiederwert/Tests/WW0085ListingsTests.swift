import XCTest
import SwiftData
@testable import Wiederwert

/// WW-0085: Artikel und Anzeige im Speicher getrennt. Fester Zeitpunkt (nie `Date()`), eigene Speicher je Test.
final class WW0085ListingsTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_796_644_800)

    private func analysis() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    func testAeltereTeileAusBisherigenFeldern() throws {
        let item = ClosetItem(analysis: try analysis(), photo: nil, strategy: .fair)
        XCTAssertEqual(item.listings, [])
        item.listedBoersen = [.kleinanzeigen, .willhaben]
        item.onlinePlatformsRaw = "ebay"
        XCTAssertEqual(item.listings.map(\.boerse), [.kleinanzeigen, .ebay, .willhaben])
        XCTAssertTrue(item.listings.allSatisfy { $0.status == .listed && $0.updatedAt == nil })
        item.stage = .sold
        item.soldPlatformRaw = "ebay"
        item.removedPlatformsRaw = "kleinanzeigen"
        XCTAssertEqual(item.listing(on: .ebay)?.status, .sold)
        XCTAssertEqual(item.listing(on: .kleinanzeigen)?.status, .removed)
        XCTAssertNil(item.listingsData, "Lesen schreibt nichts")
    }

    func testEingestelltMitZeitpunktUndZuruecknehmen() throws {
        let item = ClosetItem(analysis: try analysis(), photo: nil, strategy: .fair)
        item.listedBoersen = [.vinted]
        item.recordListed(.vinted, listed: true, now: now)
        XCTAssertEqual(item.listing(on: .vinted)?.updatedAt, now)
        XCTAssertNotNil(item.listingsData)
        item.listedBoersen = []
        item.recordListed(.vinted, listed: false, now: now)
        XCTAssertNil(item.listing(on: .vinted))
    }

    func testGespeichertesBehaeltKennungVerkaufGehtVor() {
        let stored = BoerseListings.setting([], .ebay, status: .listed, now: now, externalID: "L-9")
        let merged = BoerseListings.merged(stored: stored, derived: [BoerseListing(boerse: .ebay, status: .sold),
                                                                     BoerseListing(boerse: .vinted, status: .listed)])
        XCTAssertEqual(merged.map(\.boerse), [.vinted, .ebay])
        XCTAssertEqual(merged.first { $0.boerse == .ebay }?.status, .sold)
        XCTAssertEqual(merged.first { $0.boerse == .ebay }?.externalID, "L-9", "Kennung bleibt")
        XCTAssertNil(BoerseListings.decode(Data("kaputt".utf8)), "beschädigt: wie ohne gespeicherte Anzeigen")
    }

    func testSpeicherNachNeustartUndAltbestand() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("WW0085-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appendingPathComponent("Teile.store")
        let oldID = UUID()
        // Altbestand (Modell vor WW-0005, aus WW-0062).
        try autoreleasepool {
            let container = try ModelContainer(for: WW0062OldStore.ClosetItem.self, configurations: ModelConfiguration(url: url))
            let context = ModelContext(container)
            let old = WW0062OldStore.ClosetItem()
            old.id = oldID
            old.title = "Wollmantel"
            context.insert(old)
            try context.save()
        }
        try autoreleasepool {
            let container = try ModelContainer(for: ClosetItem.self, configurations: ModelConfiguration(url: url))
            let context = ModelContext(container)
            let item = try XCTUnwrap(try context.fetch(FetchDescriptor<ClosetItem>()).first { $0.id == oldID })
            XCTAssertEqual(item.title, "Wollmantel")
            XCTAssertNil(item.listingsData)
            XCTAssertEqual(item.listings, [])
            item.listings = BoerseListings.setting([], .kleinanzeigen, status: .listed, now: now, url: URL(string: "https://www.kleinanzeigen.de"))
            try context.save()
        }
        try autoreleasepool {
            let container = try ModelContainer(for: ClosetItem.self, configurations: ModelConfiguration(url: url))
            let item = try XCTUnwrap(try ModelContext(container).fetch(FetchDescriptor<ClosetItem>()).first { $0.id == oldID })
            XCTAssertEqual(item.listing(on: .kleinanzeigen)?.updatedAt, now)
            XCTAssertEqual(item.listing(on: .kleinanzeigen)?.url?.host, "www.kleinanzeigen.de")
        }
    }
}

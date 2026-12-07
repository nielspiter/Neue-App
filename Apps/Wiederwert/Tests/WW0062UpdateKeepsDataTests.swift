import XCTest
import SwiftData
import CoreData
@testable import Wiederwert

/// Das heutige Modell der App (außerhalb des Namensraums unten heißt `ClosetItem` immer das der App).
private typealias CurrentItem = ClosetItem

/// WW-0062: Nachbildung von `ClosetItem`, wie es vor WW-0005 (c539ae5f) gespeichert wurde – ohne `priceKindRaw`,
/// `onlinePlatformsRaw`, `soldPlatformRaw` und `removedPlatformsRaw`. Gleicher Name „ClosetItem“ (der Namensraum zählt in
/// SwiftData nicht mit, wie bei `VersionedSchema`), gleiche Felder und Standardwerte wie damals. Nur für diesen Test.
enum WW0062OldStore {
    @Model
    final class ClosetItem {
        var id: UUID = UUID()
        var createdAt: Date = Date()
        var title: String = ""
        var brand: String = ""
        var analysisData: Data?
        @Attribute(.externalStorage) var photo: Data?
        @Attribute(.externalStorage) var studioPhoto: Data?
        var useStudioPhoto: Bool = false
        var stageRaw: Int = 0
        var strategyRaw: String = "fair"
        var askingPrice: Double = 0
        var priceOrigin: String = ""
        var marketplace: String = ""
        var listedAt: Date?
        var soldAt: Date?
        var soldPrice: Double = 0
        var shippedAt: Date?
        var listingReadyAt: Date?
        var parcelSize: String = ""
        var shippingIncluded: Bool = false
        var confirmedFactsRaw: String = ""

        init() {}
    }
}

/// WW-0062: Ein Bestand aus einer älteren App-Fassung öffnet nach dem Update ohne Verlust. Die App öffnet ihren Speicher
/// ohne `VersionedSchema` (`.modelContainer(for: ClosetItem.self)`); SwiftData passt ihn dann selbst an (leichte Anpassung),
/// weil alle neuen Felder einen Standardwert haben. Dieser Test legt einen echten Speicher als Datei mit dem alten Modell an
/// und öffnet dieselbe Datei danach mit dem heutigen Modell.
final class WW0062UpdateKeepsDataTests: XCTestCase {
    private var folder: URL!
    private var storeURL: URL { folder.appendingPathComponent("Altbestand.store") }

    override func setUpWithError() throws {
        folder = FileManager.default.temporaryDirectory.appendingPathComponent("WW0062-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: folder)
    }

    private func modelHash(_ metadata: [String: Any]) -> Data? {
        (metadata[NSStoreModelVersionHashesKey] as? [String: Any])?["ClosetItem"] as? Data
    }

    func testStoreFromOlderVersionOpensAfterUpdateWithoutLoss() throws {
        let soldID = UUID()
        let openID = UUID()
        let created = Date(timeIntervalSinceReferenceDate: 780_000_000)
        let sold = Date(timeIntervalSinceReferenceDate: 781_000_000)
        // Groß genug, dass SwiftData das Foto als eigene Datei neben dem Speicher ablegt (externalStorage).
        let bigPhoto = Data((0..<300_000).map { UInt8($0 % 251) })
        let analysis = Data("{\"alt\":true}".utf8)

        // 1. Alte Fassung: Speicher mit dem alten Modell anlegen und schließen.
        try autoreleasepool {
            let container = try ModelContainer(for: WW0062OldStore.ClosetItem.self,
                                               configurations: ModelConfiguration(url: storeURL))
            let context = ModelContext(container)
            let soldItem = WW0062OldStore.ClosetItem()
            soldItem.id = soldID
            soldItem.createdAt = created
            soldItem.title = "Wollmantel"
            soldItem.brand = "COS"
            soldItem.analysisData = analysis
            soldItem.photo = bigPhoto
            soldItem.studioPhoto = Data([7, 8, 9])
            soldItem.useStudioPhoto = true
            soldItem.stageRaw = SaleStage.done.rawValue
            soldItem.strategyRaw = "quick"
            soldItem.askingPrice = 45
            soldItem.priceOrigin = "chosen"
            soldItem.marketplace = "kleinanzeigen"
            soldItem.listedAt = created
            soldItem.soldAt = sold
            soldItem.soldPrice = 40.5
            soldItem.shippedAt = sold
            soldItem.listingReadyAt = created
            soldItem.parcelSize = "m"
            soldItem.shippingIncluded = true
            soldItem.confirmedFactsRaw = "brand,kind"
            let openItem = WW0062OldStore.ClosetItem()
            openItem.id = openID
            openItem.title = "Sneaker"
            context.insert(soldItem)
            context.insert(openItem)
            try context.save()
        }
        let oldMetadata = try NSPersistentStoreCoordinator.metadataForPersistentStore(type: .sqlite, at: storeURL)
        let oldHash = try XCTUnwrap(modelHash(oldMetadata), "Der alte Speicher wurde nicht als Datei angelegt.")

        // 2. Nach dem Update: dieselbe Datei mit dem heutigen Modell öffnen, wie die App es tut (ohne VersionedSchema).
        try autoreleasepool {
            let container = try ModelContainer(for: CurrentItem.self, configurations: ModelConfiguration(url: storeURL))
            let context = ModelContext(container)
            let items = try context.fetch(FetchDescriptor<CurrentItem>())
            XCTAssertEqual(items.count, 2, "Teile gingen beim Update verloren.")

            let item = try XCTUnwrap(items.first { $0.id == soldID })
            XCTAssertEqual(item.createdAt, created)
            XCTAssertEqual(item.title, "Wollmantel")
            XCTAssertEqual(item.brand, "COS")
            XCTAssertEqual(item.analysisData, analysis)
            XCTAssertEqual(item.photo, bigPhoto, "Das Originalfoto ging beim Update verloren.")
            XCTAssertEqual(item.studioPhoto, Data([7, 8, 9]))
            XCTAssertTrue(item.useStudioPhoto)
            XCTAssertEqual(item.stage, .done)
            XCTAssertEqual(item.strategyRaw, "quick")
            XCTAssertEqual(item.askingPrice, 45)
            XCTAssertEqual(item.origin, .chosen)
            XCTAssertEqual(item.marketplace, "kleinanzeigen")
            XCTAssertEqual(item.listedAt, created)
            XCTAssertEqual(item.soldAt, sold)
            XCTAssertEqual(item.soldPrice, 40.5)
            XCTAssertEqual(item.shippedAt, sold)
            XCTAssertEqual(item.listingReadyAt, created)
            XCTAssertEqual(item.parcelSize, "m")
            XCTAssertTrue(item.shippingIncluded)
            XCTAssertEqual(item.confirmedFacts, ["brand", "kind"])

            // Die neuen Felder kommen leer an und verhalten sich wie „nicht angegeben“.
            XCTAssertEqual(item.priceKindRaw, "")
            XCTAssertNil(item.priceKind)
            XCTAssertEqual(item.onlinePlatformsRaw, "")
            XCTAssertEqual(item.soldPlatformRaw, "")
            XCTAssertEqual(item.removedPlatformsRaw, "")
            XCTAssertEqual(SoldElsewhere.soldPlatform(item), .kleinanzeigen)
            XCTAssertEqual(SoldElsewhere.openCount(of: item), 0)

            let open = try XCTUnwrap(items.first { $0.id == openID })
            XCTAssertEqual(open.title, "Sneaker")
            XCTAssertEqual(open.stage, SaleStage(rawValue: 0) ?? .valued)
            XCTAssertNil(open.photo)

            // Die neuen Felder lassen sich danach auch speichern.
            open.priceKind = .negotiable
            open.onlinePlatformsRaw = "ebay,vinted"
            open.soldPlatformRaw = "vinted"
            open.removedPlatformsRaw = "ebay"
            try context.save()
        }
        let newMetadata = try NSPersistentStoreCoordinator.metadataForPersistentStore(type: .sqlite, at: storeURL)
        // Gegenprobe: Die Datei hatte wirklich das alte Modell und wurde beim Öffnen angepasst.
        XCTAssertNotEqual(modelHash(newMetadata), oldHash, "Der Test hat kein altes Modell nachgebildet.")

        // 3. Noch einmal öffnen: alles da, auch das neu Gespeicherte.
        try autoreleasepool {
            let container = try ModelContainer(for: CurrentItem.self, configurations: ModelConfiguration(url: storeURL))
            let items = try ModelContext(container).fetch(FetchDescriptor<CurrentItem>())
            XCTAssertEqual(items.count, 2)
            let open = try XCTUnwrap(items.first { $0.id == openID })
            XCTAssertEqual(open.priceKind, .negotiable)
            XCTAssertEqual(open.onlinePlatformsRaw, "ebay,vinted")
            XCTAssertEqual(open.removedPlatformsRaw, "ebay")
            XCTAssertEqual(items.first { $0.id == soldID }?.photo, bigPhoto)
        }
    }
}

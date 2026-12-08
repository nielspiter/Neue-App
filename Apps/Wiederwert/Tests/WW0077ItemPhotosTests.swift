import XCTest
import SwiftData
import UIKit
@testable import Wiederwert

/// WW-0077: bis 10 Fotos je Teil lokal speichern (verkleinert auf 2048 Pixel), leichte Migration ohne Datenverlust, und der
/// Einstell-Assistent legt die gespeicherten Fotos auch aus dem Stapel heraus ab. Fester Zeitpunkt (nie `Date()`), feste
/// Zeitzone nicht nötig (es wird kein Kalendertag gerechnet), eigene Speicher je Test.
@MainActor
final class WW0077ItemPhotosTests: XCTestCase {
    /// Fester Zeitpunkt.
    private let now = Date(timeIntervalSince1970: 1_796_000_000)

    private final class FakeLibrary: PhotoLibrary {
        var added: [PhotoPrep.Photo] = []
        func requestAddAccess() async -> PhotoPrep.Access { .granted }
        func add(_ photos: [PhotoPrep.Photo]) async -> Bool { added = photos; return true }
    }

    private func freshDefaults() -> UserDefaults {
        let name = "WW0077Tests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    private func analysis() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    private func image(width: CGFloat, height: CGFloat) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).image { context in
            UIColor.systemTeal.setFill()
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        }
    }

    private func pixels(_ data: Data) -> CGSize? {
        guard let image = UIImage(data: data), let cg = image.cgImage else { return nil }
        return CGSize(width: cg.width, height: cg.height)
    }

    // MARK: Speichern und Lesen

    func testListeHinUndZurueck() {
        let list = [Data([1]), Data([2, 3]), Data([4])]
        XCTAssertEqual(ItemPhotos.decode(ItemPhotos.encode(list)), list)
        XCTAssertNil(ItemPhotos.encode([]), "leer = nichts gespeichert")
        XCTAssertNil(ItemPhotos.encode([Data()]), "leere Fotos zählen nicht")
        XCTAssertEqual(ItemPhotos.decode(nil), [])
        XCTAssertEqual(ItemPhotos.decode(Data("kaputt".utf8)), [], "beschädigter Block = keine Fotos, kein Absturz")
    }

    func testHoechstensZehnFotos() {
        let many = (0..<14).map { Data([UInt8($0) + 1]) }
        XCTAssertEqual(ItemPhotos.decode(ItemPhotos.encode(many)).count, ItemPhotos.maxPhotos)
        XCTAssertEqual(ItemPhotos.maxPhotos, 10)
        let images = (0..<12).map { _ in image(width: 20, height: 20) }
        XCTAssertEqual(ItemPhotos.stored(from: images).count, 10)
    }

    func testGrosseFotosWerdenVerkleinertKleineBleiben() throws {
        let stored = ItemPhotos.stored(from: [image(width: 4032, height: 3024), image(width: 800, height: 600)])
        XCTAssertEqual(stored.count, 2)
        XCTAssertEqual(try XCTUnwrap(pixels(stored[0])), CGSize(width: 2048, height: 1536), "lange Kante 2048 Pixel")
        XCTAssertEqual(try XCTUnwrap(pixels(stored[1])), CGSize(width: 800, height: 600), "kleine Fotos nicht vergrößert")
        // Speicherbedarf: einfarbiges 12-Megapixel-Bild nach Verkleinerung deutlich unter 1 MB.
        XCTAssertLessThan(stored[0].count, 1_000_000)
    }

    func testSpeicherBleibtNachNeustart() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("WW0077-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appendingPathComponent("Teile.store")
        // Groß genug, dass SwiftData den Block als eigene Datei ablegt (externalStorage).
        let big = Data((0..<300_000).map { UInt8($0 % 251) })
        let photos = [big, Data([5, 6]), Data([7])]
        var id = UUID()
        try autoreleasepool {
            let container = try ModelContainer(for: ClosetItem.self, configurations: ModelConfiguration(url: url))
            let context = ModelContext(container)
            let item = ClosetItem(analysis: try analysis(), photo: Data([9]), strategy: .fair)
            id = item.id
            XCTAssertEqual(item.scanPhotos, [], "neu: keine gespeicherten Fotos")
            item.scanPhotos = photos
            context.insert(item)
            try context.save()
        }
        try autoreleasepool {
            let container = try ModelContainer(for: ClosetItem.self, configurations: ModelConfiguration(url: url))
            let items = try ModelContext(container).fetch(FetchDescriptor<ClosetItem>())
            let item = try XCTUnwrap(items.first { $0.id == id })
            XCTAssertEqual(item.scanPhotos, photos)
            XCTAssertEqual(item.photo, Data([9]), "Übergabefoto unverändert")
        }
    }

    /// Altbestand (Modell vor WW-0005, aus WW-0062) öffnet mit dem heutigen Modell: nichts geht verloren, keine Fotos-Liste.
    func testAltbestandOhneDatenverlust() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("WW0077alt-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appendingPathComponent("Altbestand.store")
        let id = UUID()
        let bigPhoto = Data((0..<300_000).map { UInt8($0 % 251) })
        try autoreleasepool {
            let container = try ModelContainer(for: WW0062OldStore.ClosetItem.self, configurations: ModelConfiguration(url: url))
            let context = ModelContext(container)
            let old = WW0062OldStore.ClosetItem()
            old.id = id
            old.title = "Wollmantel"
            old.photo = bigPhoto
            old.askingPrice = 45
            context.insert(old)
            try context.save()
        }
        try autoreleasepool {
            let container = try ModelContainer(for: ClosetItem.self, configurations: ModelConfiguration(url: url))
            let items = try ModelContext(container).fetch(FetchDescriptor<ClosetItem>())
            XCTAssertEqual(items.count, 1)
            let item = try XCTUnwrap(items.first { $0.id == id })
            XCTAssertEqual(item.title, "Wollmantel")
            XCTAssertEqual(item.photo, bigPhoto)
            XCTAssertEqual(item.askingPrice, 45)
            XCTAssertNil(item.scanPhotosData)
            XCTAssertEqual(item.scanPhotos, [])
            XCTAssertEqual(item.boersePhotos(), [bigPhoto], "ältere Teile: wie bisher nur das Übergabefoto")
        }
    }

    func testAblegenSpeichertAufnahmeFotos() throws {
        let container = try ModelContainer(for: ClosetItem.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        let item = ResultSave.store(existing: nil, analysis: try analysis(), photo: Data([1]), strategy: .fair,
                                    studioPhoto: nil, useStudio: false, confirmed: [],
                                    scanPhotos: [Data([10]), Data([11])], in: context)
        XCTAssertEqual(item?.scanPhotos, [Data([10]), Data([11])])
        let plain = ResultSave.store(existing: nil, analysis: try analysis(), photo: Data([1]), strategy: .fair,
                                     studioPhoto: nil, useStudio: false, confirmed: [], in: context)
        XCTAssertNil(plain?.scanPhotosData, "ohne Liste (alte Oberfläche) bleibt das Feld leer")
    }

    // MARK: Reihenfolge für die Börse

    func testReihenfolgeFuerDieBoerse() {
        let stored = [Data([1]), Data([2]), Data([3])]
        XCTAssertEqual(ItemPhotos.forBoerse(handover: Data([9]), stored: stored, ownPick: false, fresh: [Data([7])]),
                       [Data([1]), Data([2]), Data([3])], "großes Original vorn, gespeicherte gehen vor frischen")
        XCTAssertEqual(ItemPhotos.forBoerse(handover: Data([9]), stored: stored, ownPick: true, fresh: []),
                       [Data([9]), Data([2]), Data([3])], "freigestellt oder zugeschnitten: dieses Bild vorn")
        XCTAssertEqual(ItemPhotos.forBoerse(handover: Data([9]), stored: [], ownPick: false, fresh: [Data([7])]),
                       [Data([9]), Data([7])], "ohne Speicher wie bisher")
        XCTAssertEqual(ItemPhotos.forBoerse(handover: nil, stored: [], ownPick: false, fresh: [Data([7])]), [])
    }

    func testEigeneWahlFreigestelltOderZugeschnitten() throws {
        let item = ClosetItem(analysis: try analysis(), photo: Data([9]), strategy: .fair)
        XCTAssertFalse(item.hasOwnHandoverPick)
        item.useStudioPhoto = true
        XCTAssertFalse(item.hasOwnHandoverPick, "gewählt, aber kein freigestelltes Bild da")
        item.studioPhoto = Data([4])
        XCTAssertTrue(item.hasOwnHandoverPick)
        item.useStudioPhoto = false
        item.croppedPhoto = Data([5])
        XCTAssertTrue(item.hasOwnHandoverPick)
    }

    func testAssistentLegtGespeicherteFotosAusDemStapelAb() async throws {
        let item = ClosetItem(analysis: try analysis(), photo: Data([9]), strategy: .fair)
        item.scanPhotos = [Data([1]), Data([2]), Data([3]), Data([4])]
        let library = FakeLibrary()
        // Aus dem Stapel heraus gibt es keine frischen Fotos (`more` leer).
        let outcome = await BoersePhotoHook.prepare(item: item, now: now, library: library, defaults: freshDefaults(), surfaceOn: true)
        XCTAssertEqual(outcome, .saved(count: 4))
        XCTAssertEqual(library.added.map(\.data), [Data([4]), Data([3]), Data([2]), Data([1])], "Hauptfoto zuletzt = neuestes")
        XCTAssertEqual(library.added.last?.date, now)
    }

    func testAlteOberflaecheLegtNichtsAb() async throws {
        let item = ClosetItem(analysis: try analysis(), photo: Data([9]), strategy: .fair)
        item.scanPhotos = [Data([1])]
        let library = FakeLibrary()
        let outcome = await BoersePhotoHook.prepare(item: item, now: now, library: library, defaults: freshDefaults(), surfaceOn: false)
        XCTAssertEqual(outcome, .skipped)
        XCTAssertTrue(library.added.isEmpty)
    }
}

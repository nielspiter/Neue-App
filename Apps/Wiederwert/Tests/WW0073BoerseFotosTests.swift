import XCTest
import UIKit
@testable import Wiederwert

/// Paket WW-0073: Fotos-Vorbereitung im Einstell-Assistenten (`BoersePhotoHook` mit `PhotoPrep`). Ohne echte Mediathek
/// (Attrappe hinter `PhotoLibrary`), mit festem Zeitpunkt (nie `Date()`) und eigenem Speicher für „zuletzt abgelegt“.
@MainActor
final class WW0073BoerseFotosTests: XCTestCase {
    /// Fester Zeitpunkt.
    private let now = Date(timeIntervalSince1970: 1_796_000_000)

    private final class FakeLibrary: PhotoLibrary {
        var access: PhotoPrep.Access
        var succeeds: Bool
        var accessAsked = 0
        var added: [PhotoPrep.Photo] = []
        init(access: PhotoPrep.Access = .granted, succeeds: Bool = true) { self.access = access; self.succeeds = succeeds }
        func requestAddAccess() async -> PhotoPrep.Access { accessAsked += 1; return access }
        func add(_ photos: [PhotoPrep.Photo]) async -> Bool {
            added = photos
            return succeeds
        }
    }

    private func freshDefaults() -> UserDefaults {
        let name = "WW0073Tests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    private func closetItem() throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        return ClosetItem(analysis: analysis, photo: Data([9]), strategy: .fair)
    }

    func testLegtUebergabefotoUndWeitereAb() async throws {
        let item = try closetItem()
        let library = FakeLibrary()
        let outcome = await BoersePhotoHook.prepare(item: item, more: [Data([1]), Data([2])], now: now, library: library,
                                                    defaults: freshDefaults(), surfaceOn: true)
        XCTAssertEqual(outcome, .saved(count: 3))
        XCTAssertEqual(library.added.map(\.data), [Data([2]), Data([1]), Data([9])], "Übergabefoto zuletzt angelegt = neuestes")
        XCTAssertEqual(library.added.last?.date, now)
        XCTAssertNil(outcome.notice(surfaceOn: true), "bei Erfolg kein Hinweis")
    }

    func testOhneWeitereFotosNurUebergabefoto() async throws {
        let library = FakeLibrary()
        let outcome = await BoersePhotoHook.prepare(item: try closetItem(), now: now, library: library,
                                                    defaults: freshDefaults(), surfaceOn: true)
        XCTAssertEqual(outcome, .saved(count: 1))
        XCTAssertEqual(library.added.map(\.data), [Data([9])])
    }

    func testZugriffVerweigertGibtRuhigenHinweis() async throws {
        let library = FakeLibrary(access: .denied)
        let outcome = await BoersePhotoHook.prepare(item: try closetItem(), now: now, library: library,
                                                    defaults: freshDefaults(), surfaceOn: true)
        XCTAssertEqual(outcome, .noAccess)
        XCTAssertTrue(library.added.isEmpty)
        let notice = try XCTUnwrap(outcome.notice(surfaceOn: true))
        XCTAssertEqual(notice.action, .openSettings)
        XCTAssertFalse(notice.title.isEmpty)
        XCTAssertFalse(notice.body.isEmpty)
    }

    func testFehlerGibtRuhigenHinweisUndMerktNichts() async throws {
        let item = try closetItem()
        let defaults = freshDefaults()
        let outcome = await BoersePhotoHook.prepare(item: item, now: now, library: FakeLibrary(succeeds: false),
                                                    defaults: defaults, surfaceOn: true)
        XCTAssertEqual(outcome, .failed)
        XCTAssertEqual(outcome.notice(surfaceOn: true)?.action, .dismiss)
        XCTAssertFalse(PhotoPrep.isRecent(itemID: item.id, now: now, defaults: defaults), "nach Fehler nicht als abgelegt gemerkt")
    }

    func testZweiterKnopfInnerhalbZehnMinutenLegtNichtDoppeltAb() async throws {
        let item = try closetItem()
        let defaults = freshDefaults()
        let library = FakeLibrary()
        _ = await BoersePhotoHook.prepare(item: item, now: now, library: library, defaults: defaults, surfaceOn: true)
        let second = FakeLibrary()
        let outcome = await BoersePhotoHook.prepare(item: item, now: now.addingTimeInterval(120), library: second,
                                                    defaults: defaults, surfaceOn: true)
        XCTAssertEqual(outcome, .alreadyPrepared)
        XCTAssertTrue(second.added.isEmpty)
        XCTAssertNil(outcome.notice(surfaceOn: true))
    }

    func testAlteOberflaecheTutNichts() async throws {
        let library = FakeLibrary()
        let outcome = await BoersePhotoHook.prepare(item: try closetItem(), now: now, library: library,
                                                    defaults: freshDefaults(), surfaceOn: false)
        XCTAssertEqual(outcome, .skipped)
        XCTAssertEqual(library.accessAsked, 0)
        XCTAssertNil(outcome.notice(surfaceOn: false))
    }

    func testWeitereDatenLassenHauptfotoWeg() {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4))
        let images = (0..<3).map { _ in renderer.image { _ in } }
        XCTAssertEqual(BoersePhotoHook.moreData(from: images).count, 2)
        XCTAssertTrue(BoersePhotoHook.moreData(from: Array(images.prefix(1))).isEmpty)
        XCTAssertTrue(BoersePhotoHook.moreData(from: []).isEmpty)
    }
}

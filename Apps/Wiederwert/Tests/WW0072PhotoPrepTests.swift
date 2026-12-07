import XCTest
@testable import Wiederwert

/// Paket WW-0072: Fotos fertig sortiert als neueste Bilder ablegen. Alles ohne echte Mediathek (Attrappe hinter `PhotoLibrary`),
/// mit festem Zeitpunkt und eigenem Speicher für „zuletzt abgelegt“.
final class WW0072PhotoPrepTests: XCTestCase {
    /// Fester Zeitpunkt (nie `Date()`).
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

    private func photos(_ count: Int) -> [Data] { (0..<count).map { Data([UInt8($0 + 1)]) } }

    private func freshDefaults() -> UserDefaults {
        let name = "WW0072Tests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    private func closetItem() throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        return ClosetItem(analysis: analysis, photo: Data([9]), strategy: .fair)
    }

    func testBestPhotoIsCreatedLastAndNewest() {
        let plan = PhotoPrep.creationPlan(photos(3), now: now)
        XCTAssertEqual(plan.map(\.data), [Data([3]), Data([2]), Data([1])], "bestes Foto zuletzt angelegt")
        XCTAssertEqual(plan.last?.date, now, "das beste Foto ist das neueste")
        XCTAssertEqual(plan.map(\.date), [now.addingTimeInterval(-2), now.addingTimeInterval(-1), now])
    }

    func testMaximumIsTwentyKeepingTheFirstOnes() {
        let list = PhotoPrep.ordered(photos(25))
        XCTAssertEqual(list.count, 20)
        XCTAssertEqual(list.first, Data([1]))
        XCTAssertEqual(list.last, Data([20]))
        XCTAssertEqual(PhotoPrep.creationPlan(photos(25), now: now).last?.data, Data([1]))
    }

    func testEmptyDataIsDropped() {
        XCTAssertEqual(PhotoPrep.ordered([Data(), Data([1]), Data()]), [Data([1])])
    }

    func testPhotoListNeedsMainPhoto() {
        XCTAssertEqual(PhotoPrep.photoList(main: nil, more: photos(2)), [])
        XCTAssertEqual(PhotoPrep.photoList(main: Data([9]), more: photos(2)), [Data([9]), Data([1]), Data([2])])
        XCTAssertEqual(PhotoPrep.photoList(main: Data([9]), more: photos(30)).count, 20)
    }

    func testSavesInOrder() async {
        let library = FakeLibrary()
        let outcome = await PhotoPrep.preparePhotos(photos: photos(3), now: now, library: library, defaults: freshDefaults(), surfaceOn: true)
        XCTAssertEqual(outcome, .saved(count: 3))
        XCTAssertEqual(library.added.map(\.data), [Data([3]), Data([2]), Data([1])])
        XCTAssertEqual(library.accessAsked, 1)
    }

    func testMoreThanTwentyOnlyTwentyReachLibrary() async {
        let library = FakeLibrary()
        let outcome = await PhotoPrep.preparePhotos(photos: photos(23), now: now, library: library, defaults: freshDefaults(), surfaceOn: true)
        XCTAssertEqual(outcome, .saved(count: 20))
        XCTAssertEqual(library.added.count, 20)
    }

    func testForItemPutsHandoverPhotoFirstThenMore() async throws {
        let item = try closetItem()
        let library = FakeLibrary()
        let outcome = await PhotoPrep.preparePhotos(for: item, more: [Data([1]), Data([2])], now: now, library: library,
                                                    defaults: freshDefaults(), surfaceOn: true)
        XCTAssertEqual(outcome, .saved(count: 3))
        XCTAssertEqual(library.added.map(\.data), [Data([2]), Data([1]), Data([9])], "Übergabefoto zuletzt angelegt = neuestes")
        XCTAssertEqual(library.added.last?.date, now)
    }

    func testForItemWithoutPhotoDoesNothing() async throws {
        let item = try closetItem()
        item.photo = nil
        let library = FakeLibrary()
        let outcome = await PhotoPrep.preparePhotos(for: item, now: now, library: library, defaults: freshDefaults(), surfaceOn: true)
        XCTAssertEqual(outcome, .noPhotos)
        XCTAssertEqual(library.accessAsked, 0)
    }

    func testSameItemWithinTenMinutesIsNotAddedTwice() async throws {
        let item = try closetItem()
        let defaults = freshDefaults()
        let library = FakeLibrary()
        let first = await PhotoPrep.preparePhotos(for: item, now: now, library: library, defaults: defaults, surfaceOn: true)
        XCTAssertEqual(first, .saved(count: 1))
        library.added = []
        let soon = await PhotoPrep.preparePhotos(for: item, now: now.addingTimeInterval(599), library: library, defaults: defaults, surfaceOn: true)
        XCTAssertEqual(soon, .alreadyPrepared)
        XCTAssertTrue(library.added.isEmpty)
        XCTAssertEqual(library.accessAsked, 1)
        let later = await PhotoPrep.preparePhotos(for: item, now: now.addingTimeInterval(600), library: library, defaults: defaults, surfaceOn: true)
        XCTAssertEqual(later, .saved(count: 1), "nach 10 Minuten wieder erlaubt")
    }

    func testOtherItemIsNotBlockedByRecentOne() async throws {
        let defaults = freshDefaults()
        let library = FakeLibrary()
        _ = await PhotoPrep.preparePhotos(for: try closetItem(), now: now, library: library, defaults: defaults, surfaceOn: true)
        let other = await PhotoPrep.preparePhotos(for: try closetItem(), now: now, library: library, defaults: defaults, surfaceOn: true)
        XCTAssertEqual(other, .saved(count: 1))
    }

    func testFailedAttemptIsNotRemembered() async throws {
        let item = try closetItem()
        let defaults = freshDefaults()
        let failing = FakeLibrary(succeeds: false)
        let first = await PhotoPrep.preparePhotos(for: item, now: now, library: failing, defaults: defaults, surfaceOn: true)
        XCTAssertEqual(first, .failed)
        let retry = await PhotoPrep.preparePhotos(for: item, now: now.addingTimeInterval(5), library: FakeLibrary(), defaults: defaults, surfaceOn: true)
        XCTAssertEqual(retry, .saved(count: 1))
    }

    func testDeniedAccessContinuesWithoutSaving() async {
        let library = FakeLibrary(access: .denied)
        let outcome = await PhotoPrep.preparePhotos(photos: photos(2), now: now, library: library, defaults: freshDefaults(), surfaceOn: true)
        XCTAssertEqual(outcome, .noAccess)
        XCTAssertTrue(library.added.isEmpty)
        let notice = outcome.notice(surfaceOn: true)
        XCTAssertEqual(notice?.action, .openSettings)
        XCTAssertFalse(notice?.body.hasPrefix("photoPrep.") ?? true, "Übersetzung fehlt")
    }

    func testLibraryFailureIsReported() async {
        let library = FakeLibrary(succeeds: false)
        let outcome = await PhotoPrep.preparePhotos(photos: photos(1), now: now, library: library, defaults: freshDefaults(), surfaceOn: true)
        XCTAssertEqual(outcome, .failed)
        let notice = outcome.notice(surfaceOn: true)
        XCTAssertEqual(notice?.action, .dismiss)
        XCTAssertFalse(notice?.title.hasPrefix("photoPrep.") ?? true, "Übersetzung fehlt")
    }

    func testNoPhotosDoesNotAskForAccess() async {
        let library = FakeLibrary()
        let outcome = await PhotoPrep.preparePhotos(photos: [], now: now, library: library, defaults: freshDefaults(), surfaceOn: true)
        XCTAssertEqual(outcome, .noPhotos)
        XCTAssertEqual(library.accessAsked, 0, "erst im Moment der Nutzung fragen, nie ohne Fotos")
    }

    func testOldSurfaceDoesNothing() async {
        let library = FakeLibrary()
        let outcome = await PhotoPrep.preparePhotos(photos: photos(3), now: now, library: library, defaults: freshDefaults(), surfaceOn: false)
        XCTAssertEqual(outcome, .skipped)
        XCTAssertEqual(library.accessAsked, 0)
        XCTAssertTrue(library.added.isEmpty)
        XCTAssertNil(PhotoPrep.Outcome.noAccess.notice(surfaceOn: false))
        XCTAssertNil(PhotoPrep.Outcome.failed.notice(surfaceOn: false))
    }

    func testSuccessAndQuietCasesHaveNoNotice() {
        XCTAssertNil(PhotoPrep.Outcome.saved(count: 2).notice(surfaceOn: true))
        XCTAssertNil(PhotoPrep.Outcome.noPhotos.notice(surfaceOn: true))
        XCTAssertNil(PhotoPrep.Outcome.alreadyPrepared.notice(surfaceOn: true))
    }

    func testInfoPlistTextHasNoAlbumAndNamesNewestPicturesInBothLanguages() throws {
        let base = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        for lang in ["de", "en"] {
            let text = try String(contentsOf: base.appendingPathComponent("Resources/\(lang).lproj/InfoPlist.strings"), encoding: .utf8)
            XCTAssertTrue(text.contains("NSPhotoLibraryAddUsageDescription"))
            XCTAssertFalse(text.lowercased().contains("album"), lang)
            XCTAssertTrue(text.contains(lang == "de" ? "neueste Bilder" : "newest pictures"), lang)
        }
    }
}

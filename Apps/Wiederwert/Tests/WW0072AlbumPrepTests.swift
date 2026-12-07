import XCTest
@testable import Wiederwert

/// Paket WW-0072: Fotos fertig sortiert im Album „Wiederwert“. Alles ohne echte Mediathek (Attrappe hinter `AlbumLibrary`),
/// mit festem Zeitpunkt.
final class WW0072AlbumPrepTests: XCTestCase {
    /// Fester Zeitpunkt (nie `Date()`).
    private let now = Date(timeIntervalSince1970: 1_796_000_000)

    private final class FakeLibrary: AlbumLibrary {
        var access: AlbumPrep.Access
        var succeeds: Bool
        var accessAsked = 0
        var added: [AlbumPrep.Photo] = []
        var albumName: String?
        init(access: AlbumPrep.Access = .granted, succeeds: Bool = true) { self.access = access; self.succeeds = succeeds }
        func requestAddAccess() async -> AlbumPrep.Access { accessAsked += 1; return access }
        func add(_ photos: [AlbumPrep.Photo], toAlbum name: String) async -> Bool {
            added = photos; albumName = name
            return succeeds
        }
    }

    private func photos(_ count: Int) -> [Data] { (0..<count).map { Data([UInt8($0 + 1)]) } }

    func testBestPhotoIsCreatedLastAndNewest() {
        let plan = AlbumPrep.creationPlan(photos(3), now: now)
        XCTAssertEqual(plan.map(\.data), [Data([3]), Data([2]), Data([1])], "bestes Foto zuletzt angelegt")
        XCTAssertEqual(plan.last?.date, now, "das beste Foto ist das neueste")
        XCTAssertEqual(plan.map(\.date), [now.addingTimeInterval(-2), now.addingTimeInterval(-1), now])
        XCTAssertEqual(plan.map(\.date), plan.map(\.date).sorted(), "Aufnahmezeiten steigen mit der Anlage")
    }

    func testMaximumIsTwentyKeepingTheFirstOnes() {
        let list = AlbumPrep.ordered(photos(25))
        XCTAssertEqual(list.count, 20)
        XCTAssertEqual(list.first, Data([1]))
        XCTAssertEqual(list.last, Data([20]))
        XCTAssertEqual(AlbumPrep.creationPlan(photos(25), now: now).last?.data, Data([1]))
    }

    func testEmptyDataIsDropped() {
        XCTAssertEqual(AlbumPrep.ordered([Data(), Data([1]), Data()]), [Data([1])])
    }

    func testPhotoListNeedsMainPhoto() {
        XCTAssertEqual(AlbumPrep.photoList(main: nil, more: photos(2)), [])
        XCTAssertEqual(AlbumPrep.photoList(main: Data([9]), more: photos(2)), [Data([9]), Data([1]), Data([2])])
        XCTAssertEqual(AlbumPrep.photoList(main: Data([9]), more: photos(30)).count, 20)
    }

    func testSavesInOrderToAlbum() async {
        let library = FakeLibrary()
        let outcome = await AlbumPrep.prepareAlbum(photos: photos(3), now: now, library: library, surfaceOn: true)
        XCTAssertEqual(outcome, .saved(count: 3))
        XCTAssertEqual(library.albumName, "Wiederwert")
        XCTAssertEqual(library.added.map(\.data), [Data([3]), Data([2]), Data([1])])
        XCTAssertEqual(library.accessAsked, 1)
    }

    func testMoreThanTwentyOnlyTwentyReachLibrary() async {
        let library = FakeLibrary()
        let outcome = await AlbumPrep.prepareAlbum(photos: photos(23), now: now, library: library, surfaceOn: true)
        XCTAssertEqual(outcome, .saved(count: 20))
        XCTAssertEqual(library.added.count, 20)
    }

    func testDeniedAccessContinuesWithoutAlbum() async {
        let library = FakeLibrary(access: .denied)
        let outcome = await AlbumPrep.prepareAlbum(photos: photos(2), now: now, library: library, surfaceOn: true)
        XCTAssertEqual(outcome, .noAccess)
        XCTAssertTrue(library.added.isEmpty)
        let notice = outcome.notice(surfaceOn: true)
        XCTAssertEqual(notice?.action, .openSettings)
        XCTAssertFalse(notice?.body.hasPrefix("album.") ?? true, "Übersetzung fehlt")
    }

    func testLibraryFailureIsReported() async {
        let library = FakeLibrary(succeeds: false)
        let outcome = await AlbumPrep.prepareAlbum(photos: photos(1), now: now, library: library, surfaceOn: true)
        XCTAssertEqual(outcome, .failed)
        XCTAssertEqual(outcome.notice(surfaceOn: true)?.action, .dismiss)
    }

    func testNoPhotosDoesNotAskForAccess() async {
        let library = FakeLibrary()
        let outcome = await AlbumPrep.prepareAlbum(photos: [], now: now, library: library, surfaceOn: true)
        XCTAssertEqual(outcome, .noPhotos)
        XCTAssertEqual(library.accessAsked, 0, "erst im Moment der Nutzung fragen, nie ohne Fotos")
    }

    func testOldSurfaceDoesNothing() async {
        let library = FakeLibrary()
        let outcome = await AlbumPrep.prepareAlbum(photos: photos(3), now: now, library: library, surfaceOn: false)
        XCTAssertEqual(outcome, .skipped)
        XCTAssertEqual(library.accessAsked, 0)
        XCTAssertTrue(library.added.isEmpty)
        XCTAssertNil(AlbumPrep.Outcome.noAccess.notice(surfaceOn: false))
        XCTAssertNil(AlbumPrep.Outcome.failed.notice(surfaceOn: false))
    }

    func testSuccessAndSkippedHaveNoNotice() {
        XCTAssertNil(AlbumPrep.Outcome.saved(count: 2).notice(surfaceOn: true))
        XCTAssertNil(AlbumPrep.Outcome.noPhotos.notice(surfaceOn: true))
    }

    func testInfoPlistTextMentionsAlbumInBothLanguages() throws {
        let base = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        for lang in ["de", "en"] {
            let text = try String(contentsOf: base.appendingPathComponent("Resources/\(lang).lproj/InfoPlist.strings"), encoding: .utf8)
            XCTAssertTrue(text.contains("NSPhotoLibraryAddUsageDescription"))
            XCTAssertTrue(text.contains("Wiederwert\u{201C} album") || text.contains("Album \u{201E}Wiederwert\u{201C}"), lang)
        }
    }
}

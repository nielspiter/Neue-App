import Photos
import XCTest
@testable import Lichtung

/// Ersatz für die Fotos-Mediathek: weiß, was es gibt, und kann wie iOS löschen, ablehnen oder scheitern.
final class FakeLibrary: PhotoLibraryServing, @unchecked Sendable {
    var photos: [String: Bool]
    var failure: Error?
    /// Diese Kennungen bleiben trotz Löschauftrag da.
    var stubborn: Set<String> = []
    private(set) var deleteCalls: [[String]] = []
    private var onChange: (@Sendable () -> Void)?

    init(_ ids: [String], favorites: Set<String> = []) {
        photos = Dictionary(uniqueKeysWithValues: ids.map { ($0, favorites.contains($0)) })
    }

    func status(of ids: [String]) -> [String: Bool] { photos.filter { ids.contains($0.key) } }
    func assetCount() -> Int { photos.count }
    func delete(_ ids: [String]) async throws -> Set<String> {
        deleteCalls.append(ids)
        if let failure { throw failure }
        let gone = Set(ids).subtracting(stubborn).intersection(photos.keys)
        for id in gone { photos[id] = nil }
        return gone
    }
    func observe(_ onChange: @escaping @Sendable () -> Void) { self.onChange = onChange }
}

@MainActor
final class DeletionSafetyTests: XCTestCase {
    private var defaults: UserDefaults!
    private let suite = "lichtung.tests"

    override func setUp() async throws {
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    private func item(_ id: String, bytes: Int64 = 1_000_000, favorite: Bool = false, screenshot: Bool = false, date: Date = .now) -> LibItem {
        LibItem(id: id, bytes: bytes, date: date, isVideo: false, duration: 0, pixelWidth: 4032, pixelHeight: 3024,
                isScreenshot: screenshot, isFavorite: favorite)
    }

    /// Serie, in der `best` das schärfste Bild ist.
    private func series(_ ids: [String], best: String, favorites: Set<String> = []) -> PhotoSeries? {
        PhotoSeries.make(id: ids[0], members: ids.map {
            SeriesMember(item: item($0, favorite: favorites.contains($0)),
                         metrics: ShotMetrics(sharpness: $0 == best ? 1000 : 300, faceQuality: nil, eyesOpen: 0, faces: 0, brightness: 0.5))
        })
    }

    private func store(_ library: FakeLibrary, _ report: LibraryReport) -> LibraryStore {
        let s = LibraryStore(demo: false, library: library, defaults: defaults, folder: ownFolder)
        s.report = report
        return s
    }

    private func report(series: [PhotoSeries]) -> LibraryReport {
        var r = LibraryReport()
        r.series = series
        r.items = series.flatMap { $0.members.map(\.item) }
        return r
    }

    // MARK: P2 – das bleibende Bild

    /// Bestes Bild wurde in der Fotos-App gelöscht, die Liste der App ist alt: Es wird nichts gelöscht.
    func testKeeperGoneAbortsDeletion() async throws {
        let s = try XCTUnwrap(series(["a", "b", "c"], best: "b"))
        let library = FakeLibrary(["a", "c"])
        let store = store(library, report(series: [s]))
        let ok = await store.delete(s.deletable().map(\.item), area: .series, premium: true)
        XCTAssertFalse(ok)
        XCTAssertTrue(library.deleteCalls.isEmpty, "Es darf keinen Löschauftrag geben")
        XCTAssertEqual(Set(library.photos.keys), ["a", "c"])
        XCTAssertTrue(store.libraryChanged, "Hinweis fehlt")
        XCTAssertNil(store.lastDeletion)
        XCTAssertEqual(store.ledger.totalFreed, 0)
        // Vorschlag ist erneuert: höchstens eines der beiden übrigen Bilder.
        XCTAssertEqual(store.report?.proposal(.series).count, 1)
    }

    func testDuplicateOriginalGoneAbortsDeletion() async {
        var r = LibraryReport()
        r.duplicates = [DuplicateGroup(items: [item("original"), item("kopie")])]
        let library = FakeLibrary(["kopie"])
        let store = store(library, r)
        let ok = await store.delete(r.proposal(.duplicates), area: .duplicates, premium: true)
        XCTAssertFalse(ok)
        XCTAssertTrue(library.deleteCalls.isEmpty)
        XCTAssertEqual(store.report?.duplicates.count, 0)
    }

    func testSyncRemovesExternallyDeletedAndRecomputesBest() async throws {
        let s = try XCTUnwrap(series(["a", "b", "c"], best: "b"))
        let store = store(FakeLibrary(["a", "c"]), report(series: [s]))
        await store.sync()
        let left = try XCTUnwrap(store.report?.series.first)
        XCTAssertEqual(left.members.map(\.id), ["a", "c"])
        XCTAssertEqual(left.deletable().count, 1)
    }

    /// Die eigene Wahl gilt dem Bild, nicht seinem Platz: Fällt ein anderes weg, bleibt es dabei.
    func testChosenKeeperIsRememberedByID() throws {
        let s = try XCTUnwrap(series(["a", "b", "c"], best: "b"))
        let own = try XCTUnwrap(PhotoSeries.make(id: "a", members: s.members, chosen: ["c"]))
        XCTAssertEqual(own.members[own.keepIndex].id, "c")
        XCTAssertEqual(own.keepReasons, [.yourChoice])
        XCTAssertEqual(own.deletable().map(\.id), ["a", "b"])
        let shorter = try XCTUnwrap(PhotoSeries.make(id: "a", members: Array(s.members.dropFirst()), chosen: ["c"]))
        XCTAssertEqual(shorter.members[shorter.keepIndex].id, "c")
        let gone = try XCTUnwrap(PhotoSeries.make(id: "a", members: s.members, chosen: ["gibt es nicht"]))
        XCTAssertEqual(gone.keepIndex, s.keepIndex)
    }

    /// Im Durchgang darf man alle Bilder einer Serie wegwischen, aber die App fragt vorher ausdrücklich. In den Vorschlägen nie.
    func testPassAsksBeforeRemovingWholeSeries() throws {
        let s = try XCTUnwrap(series(["a", "b", "c"], best: "b"))
        let r = report(series: [s])
        let all: [String: Bool] = ["a": false, "b": false, "c": false]
        XCTAssertEqual(DeletionGuard.check(["a", "b", "c"], area: nil, report: r, library: all), .wipes(keep: ["b"]))
        XCTAssertEqual(DeletionGuard.check(["a", "b", "c"], area: nil, report: r, library: all, allowWipe: true), .allowed(["a", "b", "c"]))
        XCTAssertEqual(DeletionGuard.check(["a", "b", "c"], area: .series, report: r, library: all), .changed)
        // Das beste ist schon außerhalb gelöscht: Auch dann nicht still die letzten beiden.
        XCTAssertEqual(DeletionGuard.check(["a", "c"], area: nil, report: r, library: ["a": false, "c": false]), .wipes(keep: ["a"]))
        XCTAssertEqual(DeletionGuard.check(["a"], area: nil, report: r, library: all), .allowed(["a"]))
    }

    // MARK: P2 – Favoriten

    func testFavoriteIsNeverProposed() throws {
        let s = try XCTUnwrap(series(["a", "b", "c"], best: "b", favorites: ["a"]))
        XCTAssertEqual(s.members[s.keepIndex].id, "a", "Der Favorit bleibt, auch wenn ein anderes Bild schärfer ist")
        XCTAssertEqual(s.keepReasons, [.favorite])
        let own = try XCTUnwrap(PhotoSeries.make(id: "a", members: s.members, chosen: ["b"]))
        XCTAssertEqual(own.deletable().map(\.id), ["c"], "Favorit bleibt auch bei eigener Wahl")
        XCTAssertNil(series(["a", "b"], best: "b", favorites: ["a", "b"]))

        let group = DuplicateGroup(items: [item("x"), item("y", favorite: true), item("z")])
        XCTAssertEqual(group.items.first?.id, "y")
        XCTAssertEqual(group.extras.map(\.id), ["x", "z"])

        var r = report(series: [s])
        r.duplicates = [group]
        let old = Date.now.addingTimeInterval(-900 * 86_400)
        r.items += [item("alt", favorite: true, screenshot: true, date: old), item("bord", favorite: true, screenshot: true, date: old)]
        r.readings = ["alt": ScreenshotReading(), "bord": ScreenshotReading(
            finding: ExpiryFinding(kind: .boardingPass, expiresOn: old, dateFromText: true, confidence: 0.9), headline: "Bordkarte")]
        r.placeScreenshots(now: .now)
        XCTAssertTrue(r.expired.isEmpty)
        XCTAssertTrue(r.oldScreenshots.isEmpty)
        let proposed = AreaKind.allCases.flatMap { r.proposal($0) } + AreaKind.allCases.flatMap { r.candidates($0) }
        XCTAssertFalse(proposed.contains(where: \.isFavorite))
    }

    /// Erst nach der Durchsicht zum Favoriten gemacht: Löschen bricht ab, der Vorschlag verschwindet.
    func testNewFavoriteStopsDeletion() async throws {
        let s = try XCTUnwrap(series(["a", "b", "c"], best: "b"))
        let library = FakeLibrary(["a", "b", "c"], favorites: ["c"])
        let store = store(library, report(series: [s]))
        let ok = await store.delete(s.deletable().map(\.item), area: .series, premium: true)
        XCTAssertFalse(ok)
        XCTAssertTrue(library.deleteCalls.isEmpty)
        XCTAssertEqual(store.report?.series.first?.keepReasons, [.favorite])
    }

    // MARK: Summen nur aus wirklich Gelöschtem

    func testTotalsCountOnlyReallyDeleted() async {
        var r = LibraryReport()
        r.oldScreenshots = [item("a", bytes: 5_000_000), item("b", bytes: 7_000_000), item("schon weg", bytes: 9_000_000)]
        r.items = r.oldScreenshots
        let library = FakeLibrary(["a", "b"])
        library.stubborn = ["b"]
        let store = store(library, r)
        let ok = await store.delete(r.oldScreenshots, area: .oldScreenshots, premium: false)
        XCTAssertTrue(ok)
        XCTAssertEqual(library.deleteCalls, [["a", "b"]])
        XCTAssertEqual(store.lastDeletion?.bytes, 5_000_000)
        XCTAssertEqual(store.lastDeletion?.count, 1)
        XCTAssertEqual(store.lastDeletion?.refused, 1, "Was iOS nicht löschen ließ, wird genannt; schon Verschwundenes nicht")
        XCTAssertEqual(store.lastDeletion?.areas.reduce(0) { $0 + $1.freed }, 5_000_000)
        XCTAssertEqual(store.ledger.totalFreed, 5_000_000)
        XCTAssertEqual(store.freeLeft, FreeAllowance.limit - 1)
    }

    // MARK: P8 – Fehler, Abbruch, Gratis-Grenze

    func testUserCancelIsNoError() async {
        var r = LibraryReport()
        r.oldScreenshots = [item("a")]
        let library = FakeLibrary(["a"])
        library.failure = NSError(domain: PHPhotosErrorDomain, code: PHPhotosError.Code.userCancelled.rawValue)
        let store = store(library, r)
        let ok = await store.delete(r.oldScreenshots, area: .oldScreenshots, premium: false)
        XCTAssertFalse(ok)
        XCTAssertFalse(store.deleteFailed)
        XCTAssertEqual(store.ledger.totalFreed, 0)
        XCTAssertEqual(store.freeLeft, FreeAllowance.limit)
    }

    func testRealErrorIsReported() async {
        var r = LibraryReport()
        r.oldScreenshots = [item("a")]
        let library = FakeLibrary(["a"])
        library.failure = NSError(domain: PHPhotosErrorDomain, code: PHPhotosError.Code.internalError.rawValue)
        let store = store(library, r)
        let ok = await store.delete(r.oldScreenshots, area: .oldScreenshots, premium: false)
        XCTAssertFalse(ok)
        XCTAssertTrue(store.deleteFailed)
        XCTAssertNil(store.lastDeletion)
        XCTAssertEqual(store.ledger.totalFreed, 0)
    }

    func testMoreThanFreeLimitOffersPart() async {
        let many = (0..<200).map { item("s\($0)") }
        var r = LibraryReport()
        r.oldScreenshots = many
        r.items = many
        let library = FakeLibrary(many.map(\.id))
        let store = store(library, r)
        let all = await store.delete(many, area: .oldScreenshots, premium: false)
        XCTAssertFalse(all)
        XCTAssertTrue(store.limitReached)
        XCTAssertEqual(store.pending?.items.count, 200)
        XCTAssertTrue(library.deleteCalls.isEmpty)
        let part = await store.deletePendingWithinLimit()
        XCTAssertTrue(part)
        XCTAssertEqual(library.deleteCalls, [many.prefix(150).map(\.id)], "Die ersten 150 in der gezeigten Reihenfolge")
        XCTAssertEqual(store.freeLeft, 0)
        XCTAssertNil(store.pending)
        let more = await store.deletePendingWithinLimit()
        XCTAssertFalse(more)
    }

    func testReasonsAreOnlyClaimedWhenTrue() {
        let same = ShotMetrics(sharpness: 500, faceQuality: nil, eyesOpen: 0, faces: 0, brightness: 0.5)
        XCTAssertEqual(SeriesGrouping.best([same, same]).reasons, [.similar])
        // Schärfer ist hier das andere Bild: Augen offen gewinnt, „am schärfsten“ wird nicht behauptet.
        let open = ShotMetrics(sharpness: 400, faceQuality: 0.5, eyesOpen: 1, faces: 1, brightness: 0.5)
        let closed = ShotMetrics(sharpness: 600, faceQuality: 0.5, eyesOpen: 0, faces: 1, brightness: 0.5)
        XCTAssertEqual(SeriesGrouping.best([open, closed]).reasons, [.eyesOpen])
        // Nur verkleinerte Fassung gelesen: keine Aussage zur Schärfe.
        var small = same
        small.sharpness = 100
        small.reliable = false
        XCTAssertEqual(SeriesGrouping.best([same, small]).reasons, [.similar])
        XCTAssertEqual(SeriesGrouping.rejectReason(small, best: same), .nearDuplicate)
    }
}

final class LibraryScopeTests: XCTestCase {
    private var cal: Calendar = .current
    private func day(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12) -> Date { cal.date(from: DateComponents(year: y, month: m, day: d, hour: h))! }
    private func photo(_ id: String, _ date: Date, screenshot: Bool = false) -> LibItem {
        LibItem(id: id, bytes: 1_000_000, date: date, isVideo: false, duration: 0, pixelWidth: 100, pixelHeight: 100, isScreenshot: screenshot)
    }

    // MARK: P3 – Monat des Durchgangs

    /// Die Erinnerung am 1. meint den letzten Monat: Der Durchgang zeigt ihn dann auch.
    func testFirstOfMonthShowsLastMonth() {
        let now = day(2027, 1, 1, 9)
        var r = LibraryReport()
        r.items = [photo("heute", day(2027, 1, 1, 8)), photo("silvester", day(2026, 12, 31, 23)), photo("advent", day(2026, 12, 1, 0)),
                   photo("november", day(2026, 11, 30, 23))]
        r.passMonth = PassMonth.preset(now: now)
        XCTAssertEqual(r.monthItems.map(\.id), ["silvester", "advent"])
        XCTAssertEqual(PassMonth.preset(now: day(2027, 1, 7)), day(2026, 12, 1, 0))
        XCTAssertEqual(PassMonth.preset(now: day(2027, 1, 8)), day(2027, 1, 1, 0))
    }

    func testMonthsToChooseFrom() {
        var r = LibraryReport()
        r.items = [photo("a", day(2027, 1, 1)), photo("b", day(2026, 12, 31)), photo("c", day(2026, 12, 2)), photo("d", day(2025, 3, 5))]
        XCTAssertEqual(r.months(), [day(2027, 1, 1, 0), day(2026, 12, 1, 0), day(2025, 3, 1, 0)])
        r.passMonth = day(2025, 3, 1, 0)
        XCTAssertEqual(r.passOrder.map(\.id), ["d"])
    }

    // MARK: P4 – alte Screenshots

    func testUnreadScreenshotIsMarkedAndNothingIsPreselected() {
        let now = day(2026, 12, 22)
        let start = day(2024, 1, 1)
        var r = LibraryReport()
        r.items = (0..<401).map { photo("s\($0)", start.addingTimeInterval(Double(-$0) * 3_600), screenshot: true) }
        r.placeScreenshots(now: now)
        let first = r.nextUnread(limit: LibraryScanner.screenshotsPerRun)
        XCTAssertEqual(first.count, 400)
        r.take(Dictionary(uniqueKeysWithValues: first.map { ($0.id, ScreenshotReading()) }), tried: first, now: now)
        XCTAssertEqual(r.oldScreenshots.count, 401)
        XCTAssertEqual(r.unread, ["s400"], "Der 401. ist als nicht gelesen gekennzeichnet")
        XCTAssertTrue(r.proposal(.oldScreenshots).isEmpty, "Nichts vorausgewählt")
        // Nachlesen: Der 401. ist ein noch gültiges Ticket und verschwindet aus der Liste.
        let next = r.nextUnread(limit: 400)
        XCTAssertEqual(next.map(\.id), ["s400"])
        r.take(["s400": ScreenshotReading(finding: ExpiryFinding(kind: .ticket, expiresOn: day(2027, 5, 1), dateFromText: true, confidence: 0.9),
                                          headline: "Konzert")], tried: next, now: now)
        XCTAssertEqual(r.oldScreenshots.count, 400)
        XCTAssertTrue(r.unread.isEmpty)
        XCTAssertTrue(r.expired.isEmpty)
    }

    /// Nicht lesbare (nur in iCloud) blockieren das Nachlesen der übrigen nicht.
    func testUnreadableIsNotTriedAgain() {
        var r = LibraryReport()
        r.items = [photo("wolke", day(2024, 2, 1), screenshot: true), photo("da", day(2024, 1, 1), screenshot: true)]
        r.placeScreenshots(now: day(2026, 12, 22))
        r.take([:], tried: r.nextUnread(limit: 1), now: day(2026, 12, 22))
        XCTAssertEqual(r.nextUnread(limit: 1).map(\.id), ["da"])
        XCTAssertTrue(r.unread.contains("wolke"))
    }

    func testReadingsAreRemembered() throws {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: file) }
        let readings = ["a": ScreenshotReading(), "b": ScreenshotReading(
            finding: ExpiryFinding(kind: .ticket, expiresOn: day(2026, 5, 12), dateFromText: true, confidence: 0.9), headline: "Konzert")]
        ReadingCache.save(readings, to: file)
        XCTAssertEqual(ReadingCache.load(from: file), readings)
    }

    // MARK: Start – Feld und Hauptknopf

    @MainActor
    func testFieldSharesAddUp() {
        let r = DemoLibrary.report()
        // Das Feld zeigt genau die Bereiche der großen Zahl, der größte zuerst.
        let rows = StartView.rows(r), shares = StartView.shares(r)
        XCTAssertEqual(Set(rows), Set(LibraryReport.counted))
        XCTAssertEqual(shares.count, rows.count)
        XCTAssertEqual(shares.reduce(0, +), 1, accuracy: 0.0001)
        XCTAssertEqual(shares, shares.sorted(by: >))
        for (area, share) in zip(rows, shares) { XCTAssertEqual(share * Double(r.proposedBytes), Double(r.bytes(area)), accuracy: 10) }
        XCTAssertEqual(StartView.primary(r)?.area, rows.first)
        XCTAssertEqual(StartView.primary(r, goal: "screenshots")?.area, .expired)
        XCTAssertEqual(StartView.primary(r, goal: "videos")?.area, .videos)
    }

    /// Nichts ist sicher vorbei: Der Start fängt dann nicht mit „Abgelaufen · 0 MB“ an, sondern mit dem größten Posten.
    @MainActor
    func testStartWithoutAnythingSure() {
        var r = DemoLibrary.report()
        r.expired.removeAll(where: \.isSure)
        XCTAssertGreaterThan(r.expired.count, 0)
        XCTAssertEqual(StartView.rows(r).last, .expired)
        XCTAssertEqual(StartView.shares(r).count, 3)
        XCTAssertNotEqual(StartView.primary(r, goal: "screenshots")?.area, .expired)
        XCTAssertNil(StartView.primary(DemoLibrary.empty()))
        XCTAssertTrue(StartView.shares(LibraryReport()).isEmpty)
    }
}

/// Lichtung-P7: Laden endet immer.
final class TimedImageTests: XCTestCase {
    private func dot() -> CGImage {
        UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2)).image { _ in }.cgImage!
    }

    func testEndsWhenNothingEverArrives() async {
        let start = Date()
        var cancelled = false
        let result = await TimedImage.load(timeout: 0.2) { _ in { cancelled = true } }
        XCTAssertTrue(result.timedOut)
        XCTAssertNil(result.image)
        XCTAssertTrue(cancelled)
        XCTAssertLessThan(Date().timeIntervalSince(start), 3)
    }

    /// Nur die verkleinerte Fassung kommt („Speicher optimieren“): Sie wird nach Ablauf genommen und gekennzeichnet.
    func testTakesReducedImageAfterTimeout() async {
        let image = dot()
        let result = await TimedImage.load(timeout: 0.2) { deliver in
            deliver(image, true, false)
            return {}
        }
        XCTAssertNotNil(result.image)
        XCTAssertTrue(result.degraded)
    }

    func testFullImageWinsAndLateCallsAreIgnored() async {
        let image = dot()
        let result = await TimedImage.load(timeout: 5) { deliver in
            deliver(image, true, false)
            deliver(image, false, true)
            deliver(nil, false, true)
            return {}
        }
        XCTAssertNotNil(result.image)
        XCTAssertFalse(result.degraded)
        XCTAssertFalse(result.timedOut)
    }

    func testCloudOnlyEndsAtOnce() async {
        let result = await TimedImage.load(timeout: 5) { deliver in
            deliver(nil, false, true)
            return {}
        }
        XCTAssertNil(result.image)
        XCTAssertFalse(result.timedOut)
    }
}

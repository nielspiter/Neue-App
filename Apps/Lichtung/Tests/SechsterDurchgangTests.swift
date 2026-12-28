import Foundation
import XCTest
@testable import Lichtung

/// Nachprüfung 27.12.2026: N1 bis N3 und K1 bis K7. Jeder Test hier wäre mit dem Stand davor rot.
/// Die Ticket-Sätze zu N2 und die Datums-Sätze zu N3 stehen bei den übrigen in `GegenbeispieleTests`.
@MainActor
final class SechsterDurchgangTests: XCTestCase {
    private var defaults: UserDefaults!
    private let suite = "lichtung.tests.sechster"

    override func setUp() async throws {
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    private func item(_ id: String, favorite: Bool = false) -> LibItem {
        LibItem(id: id, bytes: 1_000_000, date: .now, isVideo: false, duration: 0, pixelWidth: 4032, pixelHeight: 3024, isFavorite: favorite)
    }

    private func series(_ ids: [String]) throws -> PhotoSeries {
        try XCTUnwrap(PhotoSeries.make(id: ids[0], members: ids.enumerated().map { i, id in
            SeriesMember(item: item(id), metrics: ShotMetrics(sharpness: Double(1000 - i * 100), faceQuality: nil, eyesOpen: 0, faces: 0, brightness: 0.5))
        }))
    }

    private func store(_ library: FakeLibrary, _ ids: [String], series: [PhotoSeries] = [], copies: [DuplicateGroup] = []) -> LibraryStore {
        let s = LibraryStore(demo: false, library: library, defaults: defaults, cancelReminder: {}, folder: ownFolder)
        var r = LibraryReport()
        r.items = ids.map { item($0) }
        r.series = series
        r.duplicates = copies
        s.report = r
        return s
    }

    // MARK: N1 – „Doch behalten“ und „Zurücknehmen“

    func testRescuedPhotoStaysAfterUndo() async {
        let library = FakeLibrary(["x", "y"])
        let store = self.store(library, ["x", "y"])
        store.decideInPass("x", keep: false)
        store.decideInPass("y", keep: false)
        store.rescue("x")
        store.undoPass()
        XCTAssertEqual(store.choices.kept, ["x"], "Gerettet bleibt gerettet")
        XCTAssertTrue(store.choices.trash.isEmpty, "Y ist wieder offen, X nicht vorgemerkt")
        // Auch der Schritt davor ändert daran nichts, und ein Löschauftrag geht ins Leere.
        store.undoPass()
        XCTAssertEqual(store.choices.kept, ["x"])
        XCTAssertTrue(store.trashItems().isEmpty)
        XCTAssertEqual(Set(library.photos.keys), ["x", "y"])
    }

    func testRescuedPhotoStaysAfterUndoInSeries() throws {
        let first = try series(["a", "b", "c"]), second = try series(["d", "e"])
        let store = self.store(FakeLibrary(["a", "b", "c", "d", "e"]), ["a", "b", "c", "d", "e"], series: [first, second])
        store.markSeries(first)
        store.markSeries(second)
        XCTAssertEqual(store.choices.trashIDs, ["b", "c", "e"])
        store.rescue("b")
        store.undoPass()
        XCTAssertEqual(store.choices.trashIDs, ["c"], "Nur der letzte Schritt ist zurück")
        XCTAssertEqual(store.choices.kept, ["b"])
    }

    /// „Je ein Bild behalten“, dann „Nicht erlauben“ in der iOS-Rückfrage: Auch dieses Behalten übersteht den Pfeil.
    func testKeepOneStaysAfterCancelAndUndo() async throws {
        let library = FakeLibrary(["a", "b"])
        library.failure = CocoaError(.userCancelled)
        let store = self.store(library, ["a", "b"], series: [try series(["a", "b"])])
        store.decideInPass("a", keep: false)
        store.decideInPass("b", keep: false)
        _ = await store.delete(store.trashItems(), area: nil, premium: true)
        let warning = try XCTUnwrap(store.wipe)
        XCTAssertEqual(warning.keep.count, 1)
        let done = await store.resolveWipe(warning, keepOne: true)
        XCTAssertFalse(done)
        store.undoPass()
        XCTAssertEqual(store.choices.kept, Set(warning.keep))
        XCTAssertTrue(store.choices.trashIDs.isDisjoint(with: warning.keep))
    }

    /// Ein gewöhnliches „Behalten“ im Durchgang lässt sich weiter zurücknehmen.
    func testPlainKeepCanStillBeUndone() {
        let store = self.store(FakeLibrary(["x"]), ["x"])
        store.decideInPass("x", keep: true)
        store.undoPass()
        XCTAssertTrue(store.choices.kept.isEmpty)
    }

    // MARK: N2 – höchstens eine Strecke

    func testOneWayOnly() {
        for text in ["Wien nach Graz", "VIE BER", "Wien (VIE) nach Berlin (BER)", "Vienna VIE\nBerlin BER", "London LHR", "VIE BER\nMUSTER/ANNA MRS", "ohne Ort"] {
            XCTAssertTrue(SureRule.isOneWay(text), text)
        }
        for text in ["Wien nach Graz, Graz nach Wien", "VIE BER VIE", "VIE BER\nBER JFK", "Wien nach Graz\nWien nach Graz", "Wien ↔ Graz", "VIE <-> BER",
                     "Paris Lyon Marseille", "LYS/CDG MRS"] {
            XCTAssertFalse(SureRule.isOneWay(text), text)
        }
    }

    // MARK: K1 – abgewählt bleibt abgewählt

    func testSparedCopyStaysSpared() throws {
        let copies = [DuplicateGroup(items: [item("o"), item("k"), item("l")])]
        let before = store(FakeLibrary(["o", "k", "l"]), ["o", "k", "l"], copies: copies)
        before.spare("k", true)
        // Seite neu geöffnet, sogar nach einem Neustart
        let after = store(FakeLibrary(["o", "k", "l"]), ["o", "k", "l"], copies: copies)
        XCTAssertTrue(after.choices.isSpared("k"))
        XCTAssertFalse(after.choices.isSpared("l"))
        XCTAssertEqual(after.report?.duplicates.first?.extras.map(\.id), ["k", "l"], "Sie steht weiter in der Liste")
        after.spare("k", false)
        XCTAssertEqual(after.choices, Choices())
    }

    /// „Zurücknehmen“ in den Serien wählt eine verschonte Kopie nicht wieder vor, Gelöschtes wird vergessen.
    func testSparedSurvivesUndoAndIsForgottenWithThePhoto() async {
        let store = self.store(FakeLibrary(["x", "k"]), ["x", "k"])
        store.decideInPass("x", keep: false)
        store.spare("k", true)
        store.undoPass()
        XCTAssertTrue(store.choices.isSpared("k"))
        let done = await store.delete([item("k")], area: nil, premium: true)
        XCTAssertTrue(done)
        XCTAssertNil(store.choices.spared)
    }

    /// Entscheidungen einer früheren Fassung (ohne das neue Feld) bleiben lesbar.
    func testChoicesOfEarlierVersionsAreKept() throws {
        defaults.set(Data(#"{"kept":["a"],"keepers":["b"],"trash":[{"id":"c","because":[]}]}"#.utf8), forKey: Choices.key)
        let loaded = Choices.load(defaults)
        XCTAssertEqual(loaded.kept, ["a"])
        XCTAssertEqual(loaded.keepers, ["b"])
        XCTAssertEqual(loaded.trashIDs, ["c"])
        XCTAssertNil(loaded.spared)
    }

    // MARK: K2 – iCloud

    /// Der Hinweis am Ende jeder Liste nennt in jeder Sprache beides: wenig Platz bei reinen iCloud-Bildern und die Wirkung auf allen Geräten.
    func testHintNamesAllDevices() throws {
        let words = ["de": "allen deinen Geräten", "en": "all your devices", "fr": "tous tes appareils", "es": "todos tus dispositivos", "it": "tutti i tuoi dispositivi",
                     "pt": "todos os teus dispositivos", "nl": "al je apparaten", "pl": "wszystkich twoich urządzeniach"]
        for code in LichtLanguage.codes {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"), code)
            let text = try XCTUnwrap(Bundle(path: path)).localizedString(forKey: "expired.hint", value: nil, table: nil)
            XCTAssertTrue(text.contains(try XCTUnwrap(words[code])), code)
        }
    }

    /// Der Kern liest Dateizeiten für seinen Zwischenspeicher; Apple verlangt dafür einen Grund.
    func testPrivacyFileNamesFileTimes() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let text = try String(contentsOf: url, encoding: .utf8)
        for word in ["NSPrivacyAccessedAPICategoryFileTimestamp", "C617.1", "NSPrivacyAccessedAPICategoryUserDefaults", "CA92.1"] { XCTAssertTrue(text.contains(word), word) }
    }

    // MARK: K3 – Grenz-Blatt nach dem Kauf

    func testLimitSheetClosesOnceUnlocked() async {
        let ids = (0..<160).map { "p\($0)" }
        let library = FakeLibrary(ids)
        let store = self.store(library, ids)
        for id in ids { store.mark(id) }
        _ = await store.delete(store.trashItems(), area: nil, premium: false)
        XCTAssertTrue(store.limitReached)
        store.limitLifted(hasAccess: false)
        XCTAssertTrue(store.limitReached, "Ohne Abo bleibt das Blatt")
        XCTAssertNotNil(store.pending)
        store.limitLifted(hasAccess: true)
        XCTAssertFalse(store.limitReached)
        XCTAssertNil(store.pending)
        XCTAssertTrue(library.deleteCalls.isEmpty, "Der Kauf löscht nichts")
        // Die Auswahl steht noch da und lässt sich jetzt ganz löschen.
        XCTAssertEqual(store.trashItems().count, 160)
        let done = await store.delete(store.trashItems(), area: nil, premium: true)
        XCTAssertTrue(done)
        XCTAssertTrue(library.photos.isEmpty)
    }

    // MARK: K5 – auch angezeigte Mitteilungen

    func testReminderIsRemovedPlannedAndShown() {
        final class Center: ReminderCenter {
            var pending: [String] = [], delivered: [String] = []
            func removePendingNotificationRequests(withIdentifiers identifiers: [String]) { pending += identifiers }
            func removeDeliveredNotifications(withIdentifiers identifiers: [String]) { delivered += identifiers }
        }
        let center = Center()
        LibraryStore.clearReminder(in: center)
        XCTAssertEqual(center.pending, [LibraryStore.reminderID])
        XCTAssertEqual(center.delivered, [LibraryStore.reminderID])
    }

    // MARK: K6 – feste Reihenfolge im Durchgang

    func testOrderStaysWhileThePassIsOpen() {
        let shown = ["a", "b", "c"].map { item($0) }
        var changed = item("b")
        changed.bytes = 5
        let next = LibraryReport.steady(shown, fresh: [item("neu"), changed, item("a")])
        XCTAssertEqual(next.map(\.id), ["a", "b", "neu"], "Neues hinten, Gelöschtes weg, der Rest an seinem Platz")
        XCTAssertEqual(next[1].bytes, 5, "aber mit den neuen Angaben")
        XCTAssertEqual(LibraryReport.steady([], fresh: shown).map(\.id), ["a", "b", "c"])
    }

    // MARK: K7 – die Fassung im Album bleibt

    func testCopyInAnAlbumIsKept() async {
        let source = AlbumSource(albums: ["neu": 1])
        let report = await LibraryScanner(source: source).scan(now: .now, readings: [:]) { _ in }
        XCTAssertEqual(report.duplicates.first?.items.map(\.id), ["neu", "alt"])
        XCTAssertEqual(report.proposal(.duplicates).map(\.id), ["alt"])
        let plain = await LibraryScanner(source: AlbumSource(albums: [:])).scan(now: .now, readings: [:]) { _ in }
        XCTAssertEqual(plain.proposal(.duplicates).map(\.id), ["neu"], "Ohne Album bleibt wie bisher das ältere")
        XCTAssertEqual(DuplicateGroup.albumsFirst(["a", "b", "c", "d"].map { item($0) }) { ["b": 1, "d": 2][$0] ?? 0 }.map(\.id), ["d", "b", "a", "c"])
    }
}

/// Dieselbe Datei zweimal, die ältere zuletzt.
private final class AlbumSource: PhotoSource {
    private let albums: [String: Int]
    private let list: [LibItem]

    init(albums: [String: Int]) {
        self.albums = albums
        list = [("neu", 0.0), ("alt", 90_000.0)].map { id, age in
            LibItem(id: id, bytes: 1_000_000, date: Date.now.addingTimeInterval(-age), isVideo: false, duration: 0, pixelWidth: 4032, pixelHeight: 3024)
        }
    }

    func items() -> [LibItem] { list }
    func size(of item: LibItem) async -> Int64? { item.bytes }
    func digest(of item: LibItem) async -> FileDigest? { FileDigest(sum: "gleich", bytes: 1_000_000) }
    func thumbprint(of id: String) -> UInt64? { 7 }
    func text(of id: String) async -> String? { "" }
    func look(at id: String) async -> ShotMetrics? { nil }
    func distance(_ a: String, _ b: String) -> Float? { nil }
    func albums(of id: String) -> Int { albums[id] ?? 0 }
    func finish() {}
}

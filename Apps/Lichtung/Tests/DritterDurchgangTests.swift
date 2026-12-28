import XCTest
import PhotoCore
@testable import Lichtung

/// Nachprüfung 22.12.2026, Lauf 2, Fehler 4.3–4.6 und 4.8. Jeder Test hier wäre mit dem Stand davor rot (4.1 und 4.2: `GegenbeispieleTests`).
@MainActor
final class DritterDurchgangTests: XCTestCase {
    private var defaults: UserDefaults!
    private let suite = "lichtung.tests.dritter"

    override func setUp() async throws {
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    private func item(_ id: String, favorite: Bool = false) -> LibItem {
        LibItem(id: id, bytes: 1_000_000, date: .now, isVideo: false, duration: 0, pixelWidth: 4032, pixelHeight: 3024, isFavorite: favorite)
    }

    private func report(_ ids: [String], series: Bool = false, favorites: Set<String> = []) throws -> LibraryReport {
        var r = LibraryReport()
        r.items = ids.map { item($0, favorite: favorites.contains($0)) }
        if series {
            r.series = [try XCTUnwrap(PhotoSeries.make(id: ids[0], members: r.items.enumerated().map { i, item in
                SeriesMember(item: item, metrics: ShotMetrics(sharpness: Double(1000 - i * 100), faceQuality: nil, eyesOpen: 0, faces: 0, brightness: 0.5))
            }))]
        }
        return r
    }

    private func store(_ library: FakeLibrary, _ report: LibraryReport) -> LibraryStore {
        let s = LibraryStore(demo: false, library: library, defaults: defaults, cancelReminder: {}, folder: ownFolder)
        s.report = report
        return s
    }

    private func stack(_ store: LibraryStore) -> [LibItem] {
        store.trashItems()
    }

    // MARK: Fehler 4.3 – Rückgängig nach dem Löschen

    /// „Je ein Bild behalten“, danach Rückgängig: Gelöschtes kommt nicht als „vorgemerkt“ zurück, das behaltene Bild bleibt behalten.
    func testUndoAfterKeepOneBringsNothingBack() async throws {
        let library = FakeLibrary(["a", "b", "c"])
        let store = self.store(library, try report(["a", "b", "c"], series: true))
        for id in ["a", "b", "c"] { store.decideInPass(id, keep: false) }
        XCTAssertEqual(store.passHistory.count, 3)
        _ = await store.delete(stack(store), area: nil, premium: true)
        let done = await store.resolveWipe(try XCTUnwrap(store.wipe), keepOne: true)
        XCTAssertTrue(done)
        XCTAssertEqual(Set(library.photos.keys), ["a"])
        XCTAssertTrue(store.passHistory.isEmpty, "Der Pfeil muss weg sein")
        store.undoPass()
        XCTAssertTrue(store.choices.trash.isEmpty)
        XCTAssertEqual(store.choices.kept, ["a"])
    }

    /// Dasselbe nach „Nur die ersten 150 löschen“: Der Rest bleibt vorgemerkt, das Gelöschte nicht.
    func testUndoAfterPartialDeletion() async throws {
        let ids = (0..<160).map { "p\($0)" }
        let library = FakeLibrary(ids)
        let store = self.store(library, try report(ids))
        for id in ids { store.decideInPass(id, keep: false) }
        _ = await store.delete(stack(store), area: nil, premium: false)
        XCTAssertTrue(store.limitReached)
        let part = await store.deletePendingWithinLimit()
        XCTAssertTrue(part)
        XCTAssertTrue(store.passHistory.isEmpty)
        store.undoPass()
        XCTAssertEqual(store.choices.trash.count, 10)
        XCTAssertTrue(store.choices.trashIDs.isSubset(of: Set(library.photos.keys)))
    }

    /// Selbst ein aufgehobener alter Stand bringt keine Vormerkung für ein Bild zurück, das es nicht mehr gibt.
    func testRestoreIgnoresMissingPhotos() async throws {
        let library = FakeLibrary(["a", "b"])
        let store = self.store(library, try report(["a", "b"]))
        store.decideInPass("a", keep: false)
        let earlier = store.choices
        store.decideInPass("b", keep: false)
        library.photos["a"] = nil
        await store.sync()
        store.undoPass()
        XCTAssertTrue(store.choices.trash.isEmpty)
        store.restore(earlier)
        XCTAssertTrue(store.choices.trash.isEmpty)
    }

    func testUndoStillWorksWithinThePass() throws {
        let store = self.store(FakeLibrary(["a", "b"]), try report(["a", "b"]))
        store.showsPass = true
        store.decideInPass("a", keep: false)
        store.decideInPass("b", keep: true)
        store.undoPass()
        XCTAssertEqual(store.choices.trashIDs, ["a"])
        XCTAssertTrue(store.choices.kept.isEmpty)
        store.showsPass = false
        XCTAssertTrue(store.passHistory.isEmpty, "Ein neuer Durchgang nimmt nichts Früheres zurück")
    }

    // MARK: Fehler 4.4 – nachträglich zum Favoriten gemacht

    /// Im Durchgang vorgemerkt, dann in der Fotos-App das Herz gesetzt, die App hat davon noch nichts mitbekommen: nichts löschen.
    func testNewFavoriteLeavesTheStack() async throws {
        let library = FakeLibrary(["a", "b"])
        let store = self.store(library, try report(["a", "b"]))
        store.mark("a")
        store.mark("b")
        library.photos["a"] = true
        let first = await store.delete(stack(store), area: nil, premium: true)
        XCTAssertFalse(first)
        XCTAssertTrue(library.deleteCalls.isEmpty)
        XCTAssertTrue(store.libraryChanged, "Die App sagt, dass sich etwas geändert hat")
        XCTAssertEqual(store.choices.trashIDs, ["b"])
        let second = await store.delete(stack(store), area: nil, premium: true)
        XCTAssertTrue(second)
        XCTAssertEqual(Set(library.photos.keys), ["a"])
    }

    /// Auch die ausdrückliche Antwort „Alle löschen“ gilt nicht für einen neuen Favoriten.
    func testNewFavoriteSurvivesDeleteAll() async throws {
        let library = FakeLibrary(["a", "b"])
        let store = self.store(library, try report(["a", "b"], series: true))
        store.mark("a")
        store.mark("b")
        library.photos["b"] = true
        let ok = await store.delete(stack(store), area: nil, premium: true, allowWipe: true)
        XCTAssertFalse(ok)
        XCTAssertEqual(library.photos.count, 2)
    }

    func testSyncTakesNewFavoriteFromTheStack() async throws {
        let library = FakeLibrary(["a", "b"])
        let store = self.store(library, try report(["a", "b"]))
        store.mark("a")
        library.photos["a"] = true
        await store.sync()
        XCTAssertTrue(store.choices.trash.isEmpty)
    }

    /// Wer einen Favoriten bewusst wegwischt (das Herz steht dabei am Bild), darf das.
    func testFavoriteMarkedOnPurposeCanBeDeleted() async throws {
        let library = FakeLibrary(["a"], favorites: ["a"])
        let store = self.store(library, try report(["a"], favorites: ["a"]))
        store.mark("a")
        await store.sync()
        XCTAssertEqual(store.choices.trashIDs, ["a"])
        let ok = await store.delete(stack(store), area: nil, premium: true)
        XCTAssertTrue(ok)
        XCTAssertTrue(library.photos.isEmpty)
    }

    /// Vormerkungen früherer Fassungen (ohne die neue Angabe) bleiben lesbar.
    func testOldChoicesStillLoad() throws {
        let old = #"{"kept":["k"],"keepers":[],"trash":[{"id":"t","because":["x"]}]}"#
        let choices = try JSONDecoder().decode(Choices.self, from: Data(old.utf8))
        XCTAssertEqual(choices.trashIDs, ["t"])
        XCTAssertNil(choices.trash[0].favorite)
    }

    // MARK: Fehler 4.6 – „Alle Daten löschen“ während einer Durchsicht

    func testResetDuringScanStartsANewOne() async throws {
        let fresh = try report(["neu"])
        let gate = Gate()
        let store = LibraryStore(demo: false, library: FakeLibrary(["neu"]), defaults: defaults, cancelReminder: {}, folder: ownFolder, scanner: {
            // Nur die erste Durchsicht wartet, bis „Alle Daten löschen“ dazwischenkam.
            if await gate.enter() == 1 { await gate.wait() }
            return fresh
        })
        store.access = .full
        let running = Task { await store.scan() }
        while await gate.count == 0 { await Task.yield() }
        XCTAssertTrue(store.isScanning)
        store.resetLocalData()
        XCTAssertNil(store.report)
        await gate.open()
        await running.value
        let count = await gate.count
        XCTAssertEqual(count, 2, "Die neue Durchsicht muss von selbst starten")
        XCTAssertEqual(store.report?.items.map(\.id), ["neu"])
        XCTAssertFalse(store.isScanning)
    }
}

private actor Gate {
    private(set) var count = 0
    private var isOpen = false
    private var waiting: [CheckedContinuation<Void, Never>] = []

    func enter() -> Int {
        count += 1
        return count
    }

    func wait() async {
        if isOpen { return }
        await withCheckedContinuation { waiting.append($0) }
    }

    func open() {
        isOpen = true
        waiting.forEach { $0.resume() }
        waiting = []
    }
}

final class EinstiegTests: XCTestCase {
    /// Die eigene Begrüßung hängt an einem Schlüssel des Kerns. Benennt der Kern ihn um, wird dieser Test rot.
    func testCoreStillUsesTheSameStageKey() {
        let saved = UserDefaults.standard.object(forKey: IntroStage.key)
        let answers = OnboardingStore.load()
        defer {
            UserDefaults.standard.set(saved, forKey: IntroStage.key)
            OnboardingStore.save(answers)
        }
        UserDefaults.standard.set(2, forKey: IntroStage.key)
        OnboardingStore.reset()
        XCTAssertNil(UserDefaults.standard.object(forKey: IntroStage.key))
    }

    /// Fehler 4.8: Blaue Schrift muss auf Weiß und auf dem hellen Grund gut lesbar sein, auch klein.
    @MainActor
    func testLinkContrast() {
        for style in [UIUserInterfaceStyle.light, .dark] {
            for ground in [LStyle.card, LStyle.bg] {
                XCTAssertGreaterThanOrEqual(Theme.contrast(LStyle.link, ground, style: style), 4.5)
                XCTAssertGreaterThanOrEqual(Theme.contrast(LStyle.mute, ground, style: style), 4.5)
            }
        }
    }

    /// Fehler 4.7: Die Hilfeseite darf nicht empfehlen, wovor die App warnt, und „Abo kündigen“ muss so heißen wie in der App.
    func testWebPagesMatchTheApp() throws {
        let docs = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("docs/lichtung")
        let support = try String(contentsOf: docs.appendingPathComponent("support.html"), encoding: .utf8)
        XCTAssertFalse(support.contains("Alle löschen"))
        XCTAssertTrue(support.contains("Abo verwalten oder kündigen"))
        // Was gehen kann, ist seit dem 25.12.2026 rot (Nachprüfung 27.12.2026, K4).
        let shop = try String(contentsOf: docs.deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Apps/Lichtung/STORE.md"), encoding: .utf8)
        for text in [support, shop] {
            XCTAssertNil(text.range(of: "\\b(blau|blue)", options: [.regularExpression, .caseInsensitive]))
        }
        let privacy = try String(contentsOf: docs.appendingPathComponent("privacy.html"), encoding: .utf8)
        XCTAssertTrue(privacy.contains("nach einer Bewertung"))
    }
}

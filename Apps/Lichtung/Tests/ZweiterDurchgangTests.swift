import XCTest
@testable import Lichtung

/// Nachprüfung 22.12.2026, Fehler 2–4 und 8–17. Jeder Test hier wäre mit dem Stand davor rot.
@MainActor
final class ReihenfolgenTests: XCTestCase {
    private var defaults: UserDefaults!
    private let suite = "lichtung.tests.reihenfolgen"

    override func setUp() async throws {
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    private func item(_ id: String, screenshot: Bool = false, video: Bool = false, favorite: Bool = false, bytes: Int64 = 1_000_000) -> LibItem {
        LibItem(id: id, bytes: bytes, date: .now, isVideo: video, duration: 0, pixelWidth: 4032, pixelHeight: 3024, isScreenshot: screenshot,
                isFavorite: favorite)
    }

    private func series(_ ids: [String], best: String) throws -> PhotoSeries {
        try XCTUnwrap(PhotoSeries.make(id: ids[0], members: ids.map {
            SeriesMember(item: item($0), metrics: ShotMetrics(sharpness: $0 == best ? 1000 : 300, faceQuality: nil, eyesOpen: 0, faces: 0, brightness: 0.5))
        }))
    }

    private func report(_ series: [PhotoSeries], copies: [DuplicateGroup] = []) -> LibraryReport {
        var r = LibraryReport()
        r.series = series
        r.duplicates = copies
        var seen = Set<String>()
        r.items = (series.flatMap { $0.members.map(\.item) } + copies.flatMap(\.items)).filter { seen.insert($0.id).inserted }
        return r
    }

    private func store(_ library: FakeLibrary, _ report: LibraryReport?) -> LibraryStore {
        let s = LibraryStore(demo: false, library: library, defaults: defaults, cancelReminder: {}, folder: ownFolder)
        s.report = report
        return s
    }

    private func stack(_ store: LibraryStore) -> [LibItem] {
        store.trashItems()
    }

    // MARK: Fehler 2 – ganze Serie weg

    /// Genau die Reihenfolge der Nachprüfung: bestes Bild im Durchgang auf „Weg“, dann die übrigen unter Serien, dann den Stapel.
    func testBestInStackThenSeriesThenStackLeavesOnePhoto() async throws {
        let library = FakeLibrary(["a", "b", "c"])
        let store = self.store(library, report([try series(["a", "b", "c"], best: "b")]))
        store.mark("b")
        let shown = try XCTUnwrap(store.report?.series.first)
        XCTAssertFalse(shown.members.contains { $0.id == "b" }, "Vorgemerktes steht nicht mehr als „Bleibt“ da")
        let first = await store.delete(store.report?.proposal(.series) ?? [], area: .series, premium: true)
        XCTAssertTrue(first)
        let second = await store.delete(stack(store), area: nil, premium: true)
        XCTAssertTrue(second)
        XCTAssertEqual(library.photos.count, 1, "Ein Bild der Serie muss bleiben")
    }

    /// Selbst wenn eine Ansicht noch die alte Liste hätte, hält die letzte Prüfung es auf.
    func testGuardKnowsTheStack() async throws {
        let s = try series(["a", "b", "c"], best: "b")
        let library = FakeLibrary(["a", "b", "c"])
        let store = self.store(library, report([s]))
        store.mark("b")
        let ok = await store.delete(s.deletable().map(\.item), area: .series, premium: true)
        XCTAssertFalse(ok)
        XCTAssertTrue(library.deleteCalls.isEmpty)
        XCTAssertTrue(store.libraryChanged)
    }

    /// Ganze Serie auf dem Stapel: nicht still löschen, sondern fragen. „Je ein Bild behalten“ behält das beste.
    func testWholeMotifInStackAsksFirst() async throws {
        let library = FakeLibrary(["a", "b", "c"])
        let store = self.store(library, report([try series(["a", "b", "c"], best: "b")]))
        for id in ["a", "b", "c"] { store.mark(id) }
        let ok = await store.delete(stack(store), area: nil, premium: true)
        XCTAssertFalse(ok)
        XCTAssertTrue(library.deleteCalls.isEmpty)
        let warning = try XCTUnwrap(store.wipe)
        XCTAssertEqual(warning.keep, ["b"])
        let done = await store.resolveWipe(warning, keepOne: true)
        XCTAssertTrue(done)
        XCTAssertEqual(Set(library.photos.keys), ["b"])
        XCTAssertTrue(store.choices.kept.contains("b"))
    }

    func testWholeMotifCanStillBeDeletedOnPurpose() async throws {
        let library = FakeLibrary(["a", "b"])
        let store = self.store(library, report([try series(["a", "b"], best: "b")]))
        store.mark("a")
        store.mark("b")
        _ = await store.delete(stack(store), area: nil, premium: true)
        let warning = try XCTUnwrap(store.wipe)
        let done = await store.resolveWipe(warning, keepOne: false)
        XCTAssertTrue(done)
        XCTAssertTrue(library.photos.isEmpty)
    }

    /// Vorgemerkt, weil „ein besseres Bild bleibt“. Das bessere wird danach in der Fotos-App gelöscht: nachfragen.
    func testStackRemembersWhatWasPromised() async throws {
        let library = FakeLibrary(["a", "b"])
        let store = self.store(library, report([try series(["a", "b"], best: "b")]))
        store.mark("a")
        library.photos["b"] = nil
        await store.sync()
        _ = await store.delete(stack(store), area: nil, premium: true)
        XCTAssertEqual(store.wipe?.keep, ["a"])
        XCTAssertEqual(Set(library.photos.keys), ["a"])
    }

    /// Kopien und Serie desselben Motivs: Kopie über den Durchgang, Original als schlechteres Bild der Serie, dann das beste.
    func testCopiesAndSeriesAreOneMotif() async throws {
        let library = FakeLibrary(["o", "k", "x"])
        let r = report([try series(["o", "x"], best: "x")], copies: [DuplicateGroup(items: [item("o"), item("k")])])
        XCTAssertEqual(r.linkedMotifs().map(Set.init), [["o", "k", "x"]])
        let store = self.store(library, r)
        store.mark("k")
        store.mark("x")
        _ = await store.delete(store.report?.proposal(.series) ?? [], area: .series, premium: true)
        _ = await store.delete(store.report?.proposal(.duplicates) ?? [], area: .duplicates, premium: true)
        _ = await store.delete(stack(store), area: nil, premium: true)
        XCTAssertGreaterThanOrEqual(library.photos.count, 1)
    }

    // MARK: Fehler 3 – „Behalten“ gilt überall

    func testKeptInPassIsInNoProposal() async throws {
        var r = report([try series(["a", "b", "c"], best: "b")], copies: [DuplicateGroup(items: [item("o"), item("k")])])
        r.expired = [ExpiredShot(item: item("e", screenshot: true), kind: .ticket, expiresOn: .distantPast, dateFromText: true, confidence: 0.9, headline: "")]
        r.oldScreenshots = [item("alt", screenshot: true)]
        r.videos = [item("v", video: true)]
        r.blurry = [item("u")]
        r.items += [r.expired[0].item] + r.oldScreenshots + r.videos + r.blurry
        let ids = r.items.map(\.id)
        let library = FakeLibrary(ids)
        let store = self.store(library, r)
        for id in ids { store.keep(id) }
        for area in AreaKind.allCases {
            XCTAssertTrue(store.report?.proposal(area).isEmpty ?? false, area.rawValue)
            XCTAssertTrue(store.report?.candidates(area).isEmpty ?? false, area.rawValue)
        }
        XCTAssertEqual(store.report?.proposedBytes, 0)
        XCTAssertTrue(store.report?.passHints().isEmpty ?? false)
        // Auch nach einem Neustart.
        let next = self.store(library, r)
        XCTAssertEqual(next.report?.proposedBytes, 0)
        XCTAssertEqual(next.keptCount, ids.count)
        // Und die letzte Prüfung lässt es selbst dann nicht durch, wenn jemand es ihr vorlegt.
        let ok = await next.delete([item("k")], area: .duplicates, premium: true)
        XCTAssertFalse(ok)
        XCTAssertEqual(library.photos.count, ids.count)
        next.forgetKept()
        XCTAssertGreaterThan(next.report?.proposedBytes ?? 0, 0)
    }

    /// Ein behaltenes Bild ist auch in seiner Serie das, das bleibt.
    func testKeptPhotoIsTheKeeperOfItsSeries() throws {
        let store = self.store(FakeLibrary(["a", "b", "c"]), report([try series(["a", "b", "c"], best: "b")]))
        store.keep("a")
        let s = try XCTUnwrap(store.report?.series.first)
        XCTAssertEqual(s.members[s.keepIndex].id, "a")
        XCTAssertEqual(s.keepReasons, [.kept])
        XCTAssertEqual(s.deletable().map(\.id), ["b", "c"])
    }

    // MARK: Fehler 4 – eigene Wahl

    func testOwnChoiceIsSavedAndRespectedByDeleteAll() async throws {
        let library = FakeLibrary(["a", "b", "c", "x", "y"])
        let r = report([try series(["a", "b", "c"], best: "b"), try series(["x", "y"], best: "y")])
        let before = self.store(library, r)
        before.choose("c", in: try XCTUnwrap(before.report?.series.first))
        before.choose("a", in: try XCTUnwrap(before.report?.series.first))
        // Zurück und App neu gestartet
        let store = self.store(library, r)
        let s = try XCTUnwrap(store.report?.series.first)
        XCTAssertEqual(s.members[s.keepIndex].id, "a")
        XCTAssertEqual(s.keepReasons, [.yourChoice])
        XCTAssertEqual(s.deletable().map(\.id), ["b", "c"], "Nur die letzte Wahl zählt")
        let ok = await store.delete(store.report?.proposal(.series) ?? [], area: .series, premium: true)
        XCTAssertTrue(ok)
        XCTAssertEqual(Set(library.photos.keys), ["a", "y"])
    }

    func testKeepAllProtectsEverywhere() throws {
        let store = self.store(FakeLibrary(["a", "b"]), report([try series(["a", "b"], best: "b")]))
        store.keepSeries(try XCTUnwrap(store.report?.series.first))
        XCTAssertTrue(store.report?.series.isEmpty ?? false)
        XCTAssertTrue(store.report?.passHints().isEmpty ?? false)
    }

    func testUndoInPassRestoresEverything() throws {
        let store = self.store(FakeLibrary(["a", "b"]), report([try series(["a", "b"], best: "b")]))
        store.choose("a", in: try XCTUnwrap(store.report?.series.first))
        let earlier = store.choices
        store.mark("a")
        XCTAssertFalse(store.choices.keepers.contains("a"))
        store.restore(earlier)
        XCTAssertEqual(store.report?.series.first?.keepReasons, [.yourChoice])
    }

    // MARK: Beliebige Reihenfolgen

    /// 120 zufällige, aber wiederholbare Abläufe aus Durchgang, Serien, Kopien, eigener Wahl, Löschen in jedem Bereich und Löschen von
    /// außen. Nach jedem Löschen der App gilt: Von jedem Motiv, von dem es vorher ein Bild gab, gibt es noch eines, und nichts bewusst
    /// Behaltenes ist weg.
    func testNoOrderOfStepsRemovesTheLastPhoto() async throws {
        for seed in 0..<120 {
            var state = UInt64(seed + 1) &* 0x9E37_79B9_7F4A_7C15
            func random(_ n: Int) -> Int {
                state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
                return Int((state >> 33) % UInt64(n))
            }
            defaults.removePersistentDomain(forName: suite)
            // Zwei Serien; „a1“ und „b1“ haben außerdem exakte Kopien; „e“, „f“ sind Kopien ohne Serie.
            let r = report([try series(["a1", "a2", "a3"], best: "a2"), try series(["b1", "b2"], best: "b1")],
                           copies: [DuplicateGroup(items: [item("a1"), item("a1k")]), DuplicateGroup(items: [item("b1"), item("b1k"), item("b1m")]),
                                    DuplicateGroup(items: [item("e"), item("f")])])
            let motifs = r.linkedMotifs()
            XCTAssertEqual(motifs.count, 3)
            let ids = r.items.map(\.id)
            let library = FakeLibrary(ids)
            let store = self.store(library, r)
            var log: [String] = []
            for _ in 0..<18 {
                let id = ids[random(ids.count)]
                let there = library.photos[id] != nil
                let before = Set(library.photos.keys)
                let protected = store.choices.protected
                switch random(9) {
                case 0, 1, 2:
                    guard there, !store.choices.kept.contains(id) else { continue }
                    log.append("weg \(id)"); store.mark(id); continue
                case 3:
                    guard there, !store.choices.trashIDs.contains(id) else { continue }
                    log.append("behalten \(id)"); store.keep(id); continue
                case 4:
                    guard let s = store.report?.series.first(where: { $0.members.contains { $0.id == id } }) else { continue }
                    log.append("wählt \(id)"); store.choose(id, in: s); continue
                case 5:
                    log.append("außen \(id)"); library.photos[id] = nil; await store.sync(); continue
                case 6:
                    log.append("Serien"); _ = await store.delete(store.report?.proposal(.series) ?? [], area: .series, premium: true)
                case 7:
                    log.append("Kopien"); _ = await store.delete(store.report?.proposal(.duplicates) ?? [], area: .duplicates, premium: true)
                case 8:
                    log.append("Stapel")
                    _ = await store.delete(stack(store), area: nil, premium: true)
                    if let warning = store.wipe { _ = await store.resolveWipe(warning, keepOne: true) }
                default: continue
                }
                let after = Set(library.photos.keys)
                for motif in motifs where !before.isDisjoint(with: motif) {
                    XCTAssertFalse(after.isDisjoint(with: motif), "Motiv \(motif) ganz weg, Ablauf \(seed): \(log)")
                }
                XCTAssertTrue(before.subtracting(after).isDisjoint(with: protected), "Behaltenes gelöscht, Ablauf \(seed): \(log)")
            }
        }
    }

    // MARK: Fehler 8 – eine Rechenregel

    func testBigNumberIsTheSumOfTheRowsWithoutVideos() async throws {
        var r = report([try series(["a", "b", "c"], best: "b")], copies: [DuplicateGroup(items: [item("o"), item("k")])])
        r.oldScreenshots = [item("alt", screenshot: true), item("ungelesen", screenshot: true, bytes: 50_000_000)]
        r.unread = ["ungelesen"]
        r.videos = [item("v", video: true, bytes: 500_000_000), item("vf", video: true, favorite: true, bytes: 900_000_000)]
        r.items += r.oldScreenshots + r.videos
        let library = FakeLibrary(r.items.map(\.id), favorites: ["vf"])
        let store = self.store(library, r)
        let shown = try XCTUnwrap(store.report)
        XCTAssertEqual(shown.proposedBytes, 4_000_000, "zwei aus der Serie, eine Kopie, ein gelesener Screenshot")
        XCTAssertEqual(LibraryReport.counted.reduce(0) { $0 + shown.bytes($1) }, shown.proposedBytes)
        XCTAssertEqual(shown.bytes(.videos), 500_000_000, "ohne Favorit")
        // Die Bilanz rechnet genauso.
        _ = await store.delete(shown.proposal(.duplicates), area: .duplicates, premium: true)
        XCTAssertEqual(store.lastDeletion?.remaining, ByteSum(bytes: 3_000_000))
        XCTAssertEqual(store.lastDeletion?.remaining, store.report?.proposed)
    }

    /// Fehler 7 und 9: Geschätztes ist immer als solches zu erkennen, auch in Summen und in der Bilanz.
    func testEstimatesAreAlwaysMarked() async {
        var guess = item("g")
        guess.isEstimate = true
        XCTAssertTrue(ByteSum([item("a"), guess]).isEstimate)
        XCTAssertFalse(ByteSum([item("a")]).isEstimate)
        XCTAssertNotEqual(Fmt.size(guess), Fmt.size(item("a")))
        XCTAssertTrue(Fmt.size(guess).contains(Fmt.size(item("a"))))
        XCTAssertFalse(guess.sized(5).isEstimate)
        var r = LibraryReport()
        r.oldScreenshots = [guess]
        XCTAssertTrue(r.proposed.isEstimate)
        r.items = [guess]
        let store = self.store(FakeLibrary(["g"]), r)
        let done = await store.delete([guess], area: .oldScreenshots, premium: true)
        XCTAssertTrue(done)
        XCTAssertEqual(store.lastDeletion?.isEstimate, true)
    }

    // MARK: Fehler 15 – „Alle Daten löschen“

    func testResetLeavesOnlyTheFreeCounter() throws {
        var cancelled = false
        let store = LibraryStore(demo: false, library: FakeLibrary(["a", "b"]), defaults: defaults, cancelReminder: { cancelled = true }, folder: ownFolder)
        store.report = report([try series(["a", "b"], best: "b")])
        store.keep("a")
        store.mark("b")
        store.ledger.record(bytes: 5, count: 1, area: nil, now: .now)
        store.ledger.save(defaults)
        store.allowance = FreeAllowance(month: FreeAllowance.monthKey(.now), used: 7)
        store.allowance.save(defaults)
        defaults.set("fr", forKey: LichtLanguage.key)
        // Bewertungs-Merker des Kerns: Die Datenschutzseite verspricht, dass auch er verschwindet (Fehler 4.7).
        defaults.set("1.0.0", forKey: "core.reviewAskedVersion")
        defaults.set(true, forKey: LibraryStore.reminderKey)
        ReportArchive.save(try XCTUnwrap(store.report), in: ownFolder)
        ReadingCache.save(["a": ScreenshotReading()], in: ownFolder)
        FileCache.save(["a": FileCache.Entry(changed: 1)], in: ownFolder)
        XCTAssertNotNil(ReportArchive.load(in: ownFolder), "Sonst prüfte der Test nichts")
        XCTAssertFalse(ReadingCache.load(in: ownFolder).isEmpty)
        XCTAssertFalse(FileCache.load(in: ownFolder).isEmpty)

        store.resetLocalData()

        XCTAssertEqual(Set((defaults.persistentDomain(forName: suite) ?? [:]).keys), ["lichtung.freeAllowance"])
        XCTAssertTrue(cancelled, "Geplante Mitteilung muss weg")
        XCTAssertNil(store.report)
        XCTAssertEqual(store.choices, Choices())
        XCTAssertEqual(store.ledger, Ledger())
        XCTAssertNil(ReportArchive.load(in: ownFolder))
        XCTAssertTrue(ReadingCache.load(in: ownFolder).isEmpty)
        XCTAssertTrue(FileCache.load(in: ownFolder).isEmpty)
        XCTAssertEqual(store.freeLeft, FreeAllowance.limit - 7)
    }
}

/// Fehler 16: App-Sprache anders als iPhone-Sprache.
final class SprachTests: XCTestCase {
    func testCoreTextsExistInEveryAppLanguage() {
        let german = CoreStrings.table("de")
        XCTAssertGreaterThan(german.count, 100, "Texte des Kerns nicht gefunden")
        for code in LichtLanguage.codes {
            let table = CoreStrings.table(code)
            XCTAssertEqual(Set(table.keys), Set(german.keys), code)
            if code != "de" { XCTAssertNotEqual(table["settings.delete"], german["settings.delete"], code) }
        }
    }

    func testCoreFollowsTheAppLanguage() {
        let saved = UserDefaults.standard.string(forKey: LichtLanguage.key)
        defer { UserDefaults.standard.set(saved, forKey: LichtLanguage.key) }
        UserDefaults.standard.set("fr", forKey: LichtLanguage.key)
        let french = AppRecipe.texts
        XCTAssertEqual(french["settings.delete"], CoreStrings.table("fr")["settings.delete"])
        XCTAssertFalse(french.values.contains { $0.contains("Premium") }, "Das Abo heißt überall gleich")
        UserDefaults.standard.set("nl", forKey: LichtLanguage.key)
        XCTAssertEqual(AppRecipe.texts["settings.delete"], CoreStrings.table("nl")["settings.delete"], "wechselt ohne Neustart")
    }
}

/// Fehler 7: keine nicht öffentlichen Schnittstellen.
final class QuelltextTests: XCTestCase {
    func testNoPrivateInterfaces() throws {
        let sources = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Sources")
        let files = FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil)?.compactMap { $0 as? URL }.filter { $0.pathExtension == "swift" } ?? []
        XCTAssertGreaterThan(files.count, 15)
        for file in files {
            let text = try String(contentsOf: file, encoding: .utf8)
            for banned in ["value(forKey", "NSSelectorFromString", "photos-redirect", "perform(Selector"] {
                XCTAssertFalse(text.contains(banned), "\(file.lastPathComponent): \(banned)")
            }
        }
    }
}

// MARK: - Durchsicht mit 6000 Bildern (Lichtung-P6)

/// Nachgebaute Mediathek mit 6000 Einträgen. Das Interessante liegt absichtlich hinter Platz 5000.
final class FakeSource: PhotoSource {
    static let now = DemoLibrary.date(2026, 12, 22)
    let list: [LibItem]
    var texts: [String: String] = [:]
    var contents: [String: String] = [:]
    var twins: [String: UInt64] = [:]
    var cloudOnly: Set<String> = []
    private(set) var looked: [String] = []
    private(set) var digested: [String] = []

    init(count: Int = 6000) {
        list = (0..<count).map { i in
            // Alle 2 Stunden ein Bild; 5950–5952 liegen als Serie eine Sekunde auseinander.
            var age = Double(i) * 7_200
            if (5951...5952).contains(i) { age = 5950 * 7_200 + Double(i - 5950) }
            let video = i == 5700, shot = i == 5990
            return LibItem(id: "p\(i)", bytes: 3_000_000, date: Self.now.addingTimeInterval(-age), isVideo: video, duration: video ? 90 : 0,
                           pixelWidth: 4032, pixelHeight: 3024 + (i < 5000 ? i % 50 : 0), isScreenshot: shot, isEstimate: true)
        }
        twins = ["p5900": 7, "p5901": 7, "p5800": 9, "p5801": 9, "p5600": 11, "p5601": 11]
        contents = ["p5900": "gleich", "p5901": "gleich", "p5600": "wolke", "p5601": "wolke"]
        cloudOnly = ["p5601"]
    }

    func items() -> [LibItem] { list }
    func size(of item: LibItem) async -> Int64? { cloudOnly.contains(item.id) ? nil : (item.isVideo ? 200_000_000 : 4_000_000) }
    func digest(of item: LibItem) async -> FileDigest? {
        digested.append(item.id)
        return cloudOnly.contains(item.id) ? nil : FileDigest(sum: contents[item.id] ?? item.id, bytes: 4_000_000)
    }
    func thumbprint(of id: String) -> UInt64? {
        if let twin = twins[id] { return twin &* 0x9E37_79B9_7F4A_7C15 }
        // Weit gestreute Werte, damit zufällige Ähnlichkeit praktisch ausgeschlossen ist.
        var z = (UInt64(id.dropFirst()) ?? 0) &+ 0x1234_5678_9ABC_DEF1
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
    func text(of id: String) async -> String? { texts[id] ?? "" }
    func look(at id: String) async -> ShotMetrics? {
        looked.append(id)
        return ShotMetrics(sharpness: id == "p5951" ? 900 : 300, faceQuality: nil, eyesOpen: 0, faces: 0, brightness: 0.5)
    }
    func distance(_ a: String, _ b: String) -> Float? { 0.1 }
    func finish() {}
}

final class GrosseMediathekTests: XCTestCase {
    func testSixThousandPhotosAreAllChecked() async throws {
        let source = FakeSource()
        let old = try XCTUnwrap(source.list[5990].date)
        let event = Calendar.current.date(byAdding: .day, value: 3, to: old) ?? old
        let c = Calendar.current.dateComponents([.year, .month, .day], from: event)
        source.texts["p5990"] = String(format: "Bordkarte\nFlug OS 231\n%02d.%02d.%04d\nGate C36", c.day ?? 1, c.month ?? 1, c.year ?? 2025)

        let report = await LibraryScanner(source: source).scan(now: FakeSource.now, readings: [:]) { _ in }

        XCTAssertEqual(report.scannedCount, 6000)
        XCTAssertEqual(report.items.count, 6000)
        XCTAssertEqual(report.seriesUnchecked, 0)
        XCTAssertEqual(report.expired.map(\.id), ["p5990"])
        XCTAssertEqual(report.series.map { $0.members.map(\.id) }, [["p5952", "p5951", "p5950"]])
        XCTAssertEqual(report.series.first.map { $0.members[$0.keepIndex].id }, "p5951")
        // Kopien nur bei gleichem Inhalt, das ältere bleibt; ähnlich aussehende (5800/5801) und solche in iCloud (5600/5601) nicht.
        XCTAssertEqual(report.duplicates.map { $0.items.map(\.id) }, [["p5901", "p5900"]])
        XCTAssertEqual(report.copiesUnchecked, 1, "p5601 liegt nur in iCloud")
        XCTAssertEqual(Set(source.digested), ["p5900", "p5901", "p5800", "p5801", "p5600", "p5601"], "Nur mögliche Kopien werden gelesen")
        XCTAssertEqual(Set(source.looked), ["p5950", "p5951", "p5952"], "Nur Nachbarn brauchen die Bilderkennung")
        XCTAssertEqual(report.videos.map(\.id), ["p5700"])
        // Vorschläge sind gemessen, die Summe der Mediathek ist als geschätzt gekennzeichnet.
        XCTAssertFalse(report.proposed.isEstimate)
        XCTAssertFalse(report.sum(.videos).isEstimate)
        XCTAssertTrue(report.scannedIsEstimate)
        // 6000 Bilder über 500 Tage: Auch die ältesten Monate stehen im Durchgang zur Wahl.
        XCTAssertGreaterThanOrEqual(report.months().count, 16)
    }

    /// Mehr als 12 Kopien einer Datei: alle werden gefunden.
    func testMoreThanTwelveCopiesAreFound() {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        let items = (0..<30).map { SeriesCandidate(id: String(format: "%02d", $0), date: start.addingTimeInterval(Double($0)), pixelWidth: 10, pixelHeight: 10) }
        XCTAssertEqual(SeriesGrouping.possibleCopies(items) { _ in 1 }.count, 30)
        XCTAssertEqual(SeriesGrouping.copies(items) { _ in "gleich" }.first?.count, 30)
    }

    /// Ist die Zeit um, sagt der Bericht, wie viele Bilder nicht geprüft wurden, statt „keine Kopien“ zu behaupten.
    func testTimeLimitIsReported() async {
        let report = await LibraryScanner(source: FakeSource(), budget: 0).scan(now: FakeSource.now, readings: [:]) { _ in }
        XCTAssertTrue(report.duplicates.isEmpty)
        XCTAssertGreaterThan(report.copiesUnchecked, 5_900)
        XCTAssertTrue(report.proposed.isEstimate, "Nicht gemessen heißt geschätzt")
    }

    /// Fehler 17: Die letzte Durchsicht ist beim nächsten Start sofort da, und was seither abgelaufen ist, zählt schon mit.
    func testLastScanIsRemembered() async throws {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: file) }
        let source = FakeSource()
        source.texts["p5990"] = "Konzert\nEinlass 24.12.2026 19:00"
        let report = await LibraryScanner(source: source).scan(now: FakeSource.now, readings: [:]) { _ in }
        XCTAssertTrue(report.expired.isEmpty)
        ReportArchive.save(report, to: file)
        let later = DemoLibrary.date(2026, 12, 28)
        let loaded = try XCTUnwrap(ReportArchive.load(from: file, now: later))
        XCTAssertEqual(loaded.items.count, 6000)
        XCTAssertEqual(loaded.series, report.series)
        XCTAssertEqual(loaded.motifs, report.motifs)
        XCTAssertEqual(loaded.duplicates, report.duplicates)
        XCTAssertEqual(loaded.expired.map(\.id), ["p5990"])
        XCTAssertNil(ReportArchive.load(from: file.appendingPathExtension("fehlt")))
    }
}

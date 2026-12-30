import PhotoCore
import XCTest
@testable import Lichtung

/// Monate abhaken, erste Funde schon beim Suchen, Vergleich groß.
final class VorteileTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suite = ""

    override func setUp() async throws {
        suite = "lichtung-test-" + UUID().uuidString
        defaults = UserDefaults(suiteName: suite)
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suite)
    }

    private func item(_ id: String, _ date: Date?, favorite: Bool = false) -> LibItem {
        LibItem(id: id, bytes: 1_000_000, date: date, isVideo: false, duration: 0, pixelWidth: 10, pixelHeight: 10, isFavorite: favorite)
    }

    private func twoMonths() -> LibraryReport {
        var r = LibraryReport()
        r.items = [item("a", DemoLibrary.date(2025, 5, 20)), item("b", DemoLibrary.date(2025, 5, 2)),
                   item("c", DemoLibrary.date(2025, 3, 9)), item("x", nil)]
        return r
    }

    func testOpenPicturesPerMonth() {
        let may = PassMonth.start(DemoLibrary.date(2025, 5, 20)), march = PassMonth.start(DemoLibrary.date(2025, 3, 9))
        XCTAssertEqual(twoMonths().openByMonth(decided: []), [may: 2, march: 1])
        XCTAssertEqual(twoMonths().openByMonth(decided: ["a", "c", "unbekannt"]), [may: 1, march: 0])
        XCTAssertTrue(LibraryReport().openByMonth(decided: []).isEmpty)
    }

    @MainActor private func store(_ report: LibraryReport) -> LibraryStore {
        let store = LibraryStore(demo: false, library: FakeLibrary(["a", "b", "c", "x"]), defaults: defaults, cancelReminder: {},
                                 folder: ownFolder, scanner: { report })
        store.access = .full
        return store
    }

    /// Nach einem Neustart steht derselbe Monat, und Entschiedenes bleibt entschieden.
    @MainActor func testMonthAndPlaceSurviveRestart() async {
        let report = twoMonths()
        let march = PassMonth.start(DemoLibrary.date(2025, 3, 9)), may = PassMonth.start(DemoLibrary.date(2025, 5, 20))
        let first = store(report)
        await first.scan()
        first.choosePassMonth(may)
        first.decideInPass("a", keep: true)

        let second = store(report)
        await second.scan()
        XCTAssertEqual(second.report?.passMonth, may)
        XCTAssertTrue(second.choices.kept.contains("a"))

        // Ein erledigter Monat hält niemanden fest.
        second.choosePassMonth(march)
        second.decideInPass("c", keep: true)
        let third = store(report)
        await third.scan()
        XCTAssertNotEqual(third.report?.passMonth, march)
        XCTAssertNil(defaults.object(forKey: LibraryStore.passMonthKey))
    }

    @MainActor func testDeletingAllDataForgetsTheMonth() {
        let store = store(twoMonths())
        store.choosePassMonth(DemoLibrary.date(2025, 3, 1))
        XCTAssertNotNil(defaults.object(forKey: LibraryStore.passMonthKey))
        store.resetLocalData()
        XCTAssertNil(defaults.object(forKey: LibraryStore.passMonthKey))
    }

    /// Funde sind nie Favoriten oder Behaltenes und zählen jedes Bild einmal.
    func testFindsLeaveOutKeptAndFavorites() {
        var r = LibraryReport()
        r.duplicates = [DuplicateGroup(items: [item("o", nil), item("k1", nil), item("k2", nil), item("fav", nil, favorite: true)])]
        var choices = Choices()
        XCTAssertEqual(Set(LibraryStore.finds(in: r, choices: choices).map(\.id)), ["o", "k1", "k2"])
        choices.keep(["k1"])
        XCTAssertEqual(Set(LibraryStore.finds(in: r, choices: choices).map(\.id)), ["o", "k2"])
    }

    /// Erste Funde kommen, bevor die Durchsicht fertig ist.
    func testScannerReportsBeforeItIsDone() async {
        var snapshots: [LibraryReport] = []
        var shares: [Double] = []
        var shareAtFirstFind: Double?
        let scanner = LibraryScanner(source: FakeSource())
        scanner.onFound = { report in
            snapshots.append(report)
            if shareAtFirstFind == nil, !report.duplicates.isEmpty { shareAtFirstFind = shares.last }
        }
        let done = await scanner.scan(now: FakeSource.now, readings: [:]) { shares.append($0) }
        XCTAssertGreaterThanOrEqual(snapshots.count, 3)
        XCTAssertFalse(done.duplicates.isEmpty)
        XCTAssertLessThan(shareAtFirstFind ?? 1, 1)
        XCTAssertFalse(LibraryStore.finds(in: snapshots[snapshots.count - 1], choices: Choices()).isEmpty)
    }

    // MARK: Fremder Kalender und eigene Sprachwahl (30.12.2026)

    /// Region Saudi-Arabien oder Thailand: Monat und Jahr stehen trotzdem gregorianisch da.
    func testDatesIgnoreForeignCalendars() {
        for name in ["ar_SA", "de_DE@calendar=islamic-umalqura", "en_TH@calendar=buddhist"] {
            let locale = Fmt.gregorian(Locale(identifier: name))
            XCTAssertEqual(locale.calendar.identifier, .gregorian, name)
        }
        let german = Locale(identifier: "de_DE")
        XCTAssertEqual(Fmt.gregorian(german), german)
    }

    /// Die Erinnerung am 1. meint den gregorianischen 1., denn danach zeigt der Durchgang den Vormonat.
    @MainActor func testReminderDayIsGregorian() {
        let day = LibraryStore.reminderDay
        XCTAssertEqual(day.calendar?.identifier, .gregorian)
        XCTAssertEqual(day.day, 1)
        XCTAssertEqual(day.hour, 9)
        XCTAssertNil(day.month)
    }

    /// „gelöscht seit September“ reicht nur im laufenden Jahr.
    func testSinceNamesTheYearOfEarlierYears() {
        let now = DemoLibrary.date(2026, 12, 14)
        XCTAssertFalse(Fmt.since(DemoLibrary.date(2026, 9, 1), now: now).contains("2026"))
        XCTAssertTrue(Fmt.since(DemoLibrary.date(2025, 9, 1), now: now).contains("2025"))
    }

    /// Preise des Kerns folgen der in der App gewählten Sprache.
    func testCoreFollowsTheChosenLanguage() {
        let saved = UserDefaults.standard.string(forKey: LichtLanguage.key)
        defer {
            UserDefaults.standard.set(saved, forKey: LichtLanguage.key)
            LichtLanguage.tellCore()
        }
        UserDefaults.standard.set("fr", forKey: LichtLanguage.key)
        LichtLanguage.tellCore()
        XCTAssertEqual(TextLanguage.code, "fr")
        UserDefaults.standard.set("", forKey: LichtLanguage.key)
        LichtLanguage.tellCore()
        XCTAssertNil(TextLanguage.chosen)
    }

    func testCompareShowsEveryOtherPicture() throws {
        let members = (0..<3).map { i in
            SeriesMember(item: item("s\(i)", nil),
                         metrics: ShotMetrics(sharpness: i == 1 ? 900 : 100, faceQuality: nil, eyesOpen: 0, faces: 0, brightness: 0.5))
        }
        let series = try XCTUnwrap(PhotoSeries.make(id: "s0", members: members))
        XCTAssertEqual(SeriesCompareView.others(of: series).count, 2)
        XCTAssertFalse(SeriesCompareView.others(of: series).contains(series.keepIndex))
    }
}

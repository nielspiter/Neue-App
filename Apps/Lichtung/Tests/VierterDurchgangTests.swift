import CoreText
import PhotoCore
import UIKit
import XCTest
@testable import Lichtung

/// Vierter Durchgang (24.12.2026): Lücken beim Löschen, Tageswechsel, Serienaufnahmen, Wiederherstellen, eigene Schrift.
@MainActor
final class VierterDurchgangTests: XCTestCase {
    private var defaults: UserDefaults!
    private let suite = "lichtung.tests.vierter"

    override func setUp() async throws {
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    private func day(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12) -> Date { DemoLibrary.date(y, m, d, h) }

    private func item(_ id: String, date: Date = .now, video: Bool = false, screenshot: Bool = false, burst: Bool = false) -> LibItem {
        LibItem(id: id, bytes: 1_000_000, date: date, isVideo: video, duration: video ? 60 : 0, pixelWidth: 4032, pixelHeight: 3024,
                isScreenshot: screenshot, isBurst: burst)
    }

    private func store(_ library: FakeLibrary, _ report: LibraryReport) -> LibraryStore {
        let s = LibraryStore(demo: false, library: library, defaults: defaults, cancelReminder: {}, folder: ownFolder)
        s.report = report
        return s
    }

    // MARK: Löschen

    /// Ausgewählt, dann in der Fotos-App das Herz gesetzt: Auch alte Screenshots und Videos bleiben dann stehen.
    func testNewFavoriteStopsDeletionInEveryArea() async {
        for area in [AreaKind.oldScreenshots, .videos, .blurry] {
            var r = LibraryReport()
            let chosen = [item("a", video: area == .videos), item("b", video: area == .videos)]
            r.items = chosen
            if area == .videos { r.videos = chosen } else if area == .blurry { r.blurry = chosen } else { r.oldScreenshots = chosen }
            let library = FakeLibrary(["a", "b"], favorites: ["a"])
            let ok = await store(library, r).delete(chosen, area: area, premium: true)
            XCTAssertFalse(ok, area.rawValue)
            XCTAssertTrue(library.deleteCalls.isEmpty, area.rawValue)
        }
    }

    func testKeptPhotoIsNeverDeletedFromAnyArea() {
        var choices = Choices()
        choices.keep(["a"])
        for area in AreaKind.allCases {
            XCTAssertEqual(DeletionGuard.check(["a"], area: area, report: LibraryReport(), choices: choices, library: ["a": false]), .changed, area.rawValue)
        }
    }

    // MARK: Vorbei erst mit Abstand

    /// Nachtflug, Konzert bis nach Mitternacht, andere Zeitzone: Am Tag danach ist noch nichts vorbei.
    func testNothingIsOverOnTheDayAfter() {
        let f = ExpiryFinding(kind: .boardingPass, expiresOn: day(2026, 12, 24), dateFromText: true, confidence: 0.9)
        XCTAssertFalse(f.isExpired(now: day(2026, 12, 24, 23)))
        XCTAssertFalse(f.isExpired(now: day(2026, 12, 25, 0)))
        XCTAssertFalse(f.isExpired(now: day(2026, 12, 25, 23)))
        XCTAssertTrue(f.isExpired(now: day(2026, 12, 26, 0)))
    }

    /// Dasselbe für den spätesten Tag im Bild (Rückflug gestern).
    func testLatestDayAlsoGetsTheMargin() {
        var r = LibraryReport()
        r.items = [item("s", date: day(2026, 12, 1), screenshot: true)]
        r.readings = ["s": ScreenshotReading(finding: ExpiryFinding(kind: .boardingPass, expiresOn: day(2026, 12, 10), dateFromText: true, confidence: 0.5),
                                             latest: day(2026, 12, 20))]
        r.placeScreenshots(now: day(2026, 12, 21))
        XCTAssertTrue(r.expired.isEmpty)
        r.placeScreenshots(now: day(2026, 12, 22))
        XCTAssertEqual(r.expired.map(\.id), ["s"])
    }

    // MARK: Tageswechsel

    func testNewDayUpdatesExpiredAndMonth() {
        let library = FakeLibrary(["s"])
        var r = LibraryReport()
        r.items = [item("s", date: day(2027, 3, 1), screenshot: true)]
        r.readings = ["s": ScreenshotReading(finding: ExpiryFinding(kind: .ticket, expiresOn: day(2027, 3, 10), dateFromText: true, confidence: 0.9),
                                             latest: day(2027, 3, 10))]
        let store = self.store(library, r)
        store.dayChanged(now: day(2027, 3, 11))
        XCTAssertTrue(store.report?.expired.isEmpty ?? false)
        XCTAssertEqual(store.report?.passMonth, day(2027, 3, 1, 0))
        store.dayChanged(now: day(2027, 3, 12))
        XCTAssertEqual(store.report?.expired.map(\.id), ["s"])
        let version = store.reportVersion
        store.dayChanged(now: day(2027, 3, 13))
        XCTAssertEqual(store.reportVersion, version, "Ohne Änderung nichts neu zeichnen")
        store.dayChanged(now: day(2027, 4, 9))
        XCTAssertEqual(store.report?.passMonth, day(2027, 4, 1, 0))
    }

    /// Der Gratis-Zähler beginnt um Mitternacht des Monatsersten neu, auch wenn die App offen bleibt.
    func testFreeAllowanceRestartsWithTheNewMonth() {
        let store = self.store(FakeLibrary([]), LibraryReport())
        store.allowance = FreeAllowance(month: FreeAllowance.monthKey(.now), used: FreeAllowance.limit)
        XCTAssertEqual(store.freeLeft, 0)
        store.dayChanged(now: Calendar.current.date(byAdding: .month, value: 2, to: .now)!)
        XCTAssertEqual(store.freeLeft, FreeAllowance.limit)
    }

    func testChosenMonthAndOpenPassStay() {
        let store = self.store(FakeLibrary([]), LibraryReport())
        store.choosePassMonth(day(2025, 5, 1, 0))
        store.dayChanged(now: day(2027, 4, 9))
        XCTAssertEqual(store.report?.passMonth, day(2025, 5, 1, 0))

        let open = self.store(FakeLibrary([]), LibraryReport())
        let before = open.report?.passMonth
        open.showsPass = true
        open.dayChanged(now: day(2027, 4, 9))
        XCTAssertEqual(open.report?.passMonth, before, "Nicht mitten im Durchgang den Monat wechseln")
    }

    // MARK: Serienaufnahmen

    /// Zwei Serienaufnahmen kurz hintereinander mit gleichem Titelbild: weder Serie noch Kopie, denn dahinter stecken ganze Stapel.
    func testBurstsAreNeverSuggested() async {
        let now = day(2026, 12, 20)
        let plain = await LibraryScanner(source: PairSource(burst: false, now: now)).scan(now: now, readings: [:]) { _ in }
        XCTAssertEqual(plain.proposal(.duplicates).count, 1, "Gegenprobe: gewöhnliche Kopien werden gefunden")
        let bursts = await LibraryScanner(source: PairSource(burst: true, now: now)).scan(now: now, readings: [:]) { _ in }
        XCTAssertEqual(bursts.items.count, 2)
        XCTAssertTrue(bursts.duplicates.isEmpty)
        XCTAssertTrue(bursts.series.isEmpty)
        XCTAssertTrue(bursts.passHints().isEmpty)
    }

    // MARK: Abo

    func testRestoreAlwaysAnswers() {
        XCTAssertNil(RestoreNote(.cancelled), "Abbrechen war Absicht")
        let notes = [RestoreNote(.restored), RestoreNote(.notFound), RestoreNote(.unreachable)].compactMap { $0 }
        XCTAssertEqual(notes.count, 3)
        XCTAssertEqual(Set(notes.map(\.title)).count, 3)
        XCTAssertTrue(notes.allSatisfy { !$0.title.isEmpty && !$0.message.isEmpty })
    }

    /// Die Mitteilung kommt zwei Tage vor dem Ende. „Morgen“ wäre falsch und „du musst nichts tun“ verschweigt die Frist.
    func testTrialTextsMatchTheReminder() {
        let saved = UserDefaults.standard.string(forKey: LichtLanguage.key)
        defer { UserDefaults.standard.set(saved, forKey: LichtLanguage.key) }
        let tomorrow = ["de": "morgen", "en": "tomorrow", "fr": "demain", "es": "mañana", "it": "domani", "pt": "amanhã", "nl": "morgen", "pl": "jutro"]
        for code in LichtLanguage.codes {
            UserDefaults.standard.set(code, forKey: LichtLanguage.key)
            let texts = AppRecipe.texts
            let text = texts["trial.notification"] ?? ""
            XCTAssertTrue(text.contains("24"), code)
            XCTAssertFalse(text.lowercased().contains(tomorrow[code] ?? "?"), code)
            XCTAssertEqual(texts["paywall.restore.unreachable"], T("kern.du.unreachable"), code)
            XCTAssertNotEqual(T("kern.du.unreachable"), "kern.du.unreachable", code)
        }
    }

    // MARK: Schrift

    /// Fehlt eine Schriftdatei oder ihr Eintrag in `UIAppFonts`, zeigt iOS stillschweigend eine andere Schrift.
    func testFontsAreBundled() {
        for name in [LType.light, LType.regular, LType.strong] {
            XCTAssertEqual(UIFont(name: name, size: 17)?.fontName, name)
        }
        XCTAssertEqual(AppRecipe.theme.typeface, LType.core)
        XCTAssertNotNil(Bundle.main.url(forResource: "IBMPlexSans-OFL", withExtension: "txt"), "Die Lizenz muss beiliegen")
    }

    /// Alle Zeichen der acht Sprachen und die eigenen Zeichen sind in der Schrift, sonst mischt iOS eine zweite hinein.
    func testFontHasEveryCharacter() throws {
        let font = try XCTUnwrap(UIFont(name: LType.regular, size: 17)) as CTFont
        for sign in "äöüßéèêàçñáíóúãõâôłąęśżźćń„“”«»‘’…–−→·€✓∞0123456789" {
            var characters = Array(String(sign).utf16)
            var glyphs = [CGGlyph](repeating: 0, count: characters.count)
            XCTAssertTrue(CTFontGetGlyphsForCharacters(font, &characters, &glyphs, characters.count), String(sign))
        }
    }

    /// Beträge stehen untereinander: Alle Ziffern sind gleich breit.
    func testDigitsHaveTheSameWidth() throws {
        for name in [LType.light, LType.regular, LType.strong] {
            let font = try XCTUnwrap(UIFont(name: name, size: 40))
            let widths = "0123456789".map { (String($0) as NSString).size(withAttributes: [.font: font]).width }
            XCTAssertEqual(widths.max() ?? 0, widths.min() ?? 1, accuracy: 0.1, name)
        }
    }
}

/// Zwei Bilder im Abstand einer Sekunde mit gleichem Inhalt, wahlweise als Serienaufnahmen.
private final class PairSource: PhotoSource {
    private let list: [LibItem]

    init(burst: Bool, now: Date) {
        list = (0..<2).map { i in
            LibItem(id: "b\(i)", bytes: 1_000_000, date: now.addingTimeInterval(Double(-i)), isVideo: false, duration: 0,
                    pixelWidth: 4032, pixelHeight: 3024, isBurst: burst)
        }
    }

    func items() -> [LibItem] { list }
    func size(of item: LibItem) async -> Int64? { item.bytes }
    func digest(of item: LibItem) async -> FileDigest? { FileDigest(sum: "gleich", bytes: 1_000_000) }
    func thumbprint(of id: String) -> UInt64? { 7 }
    func text(of id: String) async -> String? { "" }
    func look(at id: String) async -> ShotMetrics? { ShotMetrics(sharpness: 300, faceQuality: nil, eyesOpen: 0, faces: 0, brightness: 0.5) }
    func distance(_ a: String, _ b: String) -> Float? { 0.1 }
    func finish() {}
}

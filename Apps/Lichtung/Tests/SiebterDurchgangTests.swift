import Foundation
import XCTest
@testable import Lichtung

/// Lauf 3 (28.12.2026): F1 bis F5 der Nachprüfung und die gerechneten Teile der Gestaltung. Jeder Test hier wäre mit dem Stand davor rot.
/// Die Sätze zu F2 und F3 stehen bei den übrigen in `GegenbeispieleTests`.
@MainActor
final class SiebterDurchgangTests: XCTestCase {
    private var defaults: UserDefaults!
    private let suite = "lichtung.tests.siebter"

    override func setUp() async throws {
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    private func item(_ id: String, bytes: Int64 = 1_000_000) -> LibItem {
        LibItem(id: id, bytes: bytes, date: .now, isVideo: false, duration: 0, pixelWidth: 4032, pixelHeight: 3024)
    }

    /// Das erste Bild ist das schärfste.
    private func series(_ ids: [String]) throws -> PhotoSeries {
        try XCTUnwrap(PhotoSeries.make(id: ids[0], members: ids.enumerated().map { i, id in
            SeriesMember(item: item(id), metrics: ShotMetrics(sharpness: Double(1000 - i * 100), faceQuality: nil, eyesOpen: 0, faces: 0, brightness: 0.5))
        }))
    }

    private func store(_ report: LibraryReport) -> LibraryStore {
        let s = LibraryStore(demo: false, library: FakeLibrary(report.items.map(\.id)), defaults: defaults, cancelReminder: {}, folder: ownFolder)
        s.report = report
        return s
    }

    private func text(_ key: String, _ language: String) throws -> String {
        let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"))
        return try XCTUnwrap(Bundle(path: path)).localizedString(forKey: key, value: "fehlt", table: nil)
    }

    // MARK: F1 – eigene Wahl und „Zurücknehmen“

    func testOwnChoiceStaysAfterUndo() throws {
        var r = LibraryReport()
        r.items = ["a", "b", "c", "d"].map { item($0) }
        r.series = [try series(["a", "b"]), try series(["c", "d"])]
        let s = store(r)
        s.markSeries(try XCTUnwrap(s.report?.series.first { $0.id == "a" }))
        s.choose("d", in: try XCTUnwrap(s.report?.series.first { $0.id == "c" }))
        s.undoPass()
        let second = try XCTUnwrap(s.report?.series.first { $0.id == "c" })
        XCTAssertEqual(second.members[second.keepIndex].id, "d", "Das gewählte Bild bleibt gewählt")
        XCTAssertEqual(second.deletable().map(\.id), ["c"])
        XCTAssertTrue(s.choices.trash.isEmpty, "Zurückgenommen ist nur das Vormerken")
    }

    // MARK: F4 – Verschontes zählt nicht zu „können weg“

    func testSparedCopyIsNotCounted() {
        var r = LibraryReport()
        r.items = [item("o"), item("k")]
        r.duplicates = [DuplicateGroup(items: [item("o"), item("k")])]
        let s = store(r)
        XCTAssertEqual(s.report?.proposedBytes, 1_000_000)
        s.spare("k", true)
        XCTAssertEqual(s.report?.proposedBytes, 0)
        XCTAssertEqual(s.report?.proposedCount, 0)
        XCTAssertEqual(s.report?.duplicates.first?.extras.map(\.id), ["k"], "steht weiter auf der Seite")
        XCTAssertEqual(s.report?.count(.duplicates), 1)
        s.spare("k", false)
        XCTAssertEqual(s.report?.proposedBytes, 1_000_000)
    }

    func testSparedTicketIsNotCounted() {
        let shot = ExpiredShot(item: item("t"), kind: .ticket, expiresOn: .now, dateFromText: true, confidence: 0.9, headline: "")
        var r = LibraryReport()
        r.items = [item("t")]
        r.expired = [shot]
        let s = store(r)
        XCTAssertTrue(shot.isSure)
        XCTAssertEqual(s.report?.proposedBytes, 1_000_000)
        s.spare("t", true)
        XCTAssertEqual(s.report?.proposedBytes, 0)
        XCTAssertEqual(s.report?.expired.count, 1)
    }

    // MARK: F5 – Welches Bild das Original war, weiß die App nicht

    func testNoTextClaimsToKnowTheOriginal() throws {
        for language in LichtLanguage.codes {
            for key in ["dups.count", "dups.count.one", "intro.copy", "pass.hint.duplicate"] {
                let text = try text(key, language).lowercased()
                XCTAssertNotEqual(text, "fehlt")
                for word in ["original", "origineel", "oryginał"] { XCTAssertFalse(text.contains(word), "\(language) \(key): \(text)") }
            }
        }
    }
}

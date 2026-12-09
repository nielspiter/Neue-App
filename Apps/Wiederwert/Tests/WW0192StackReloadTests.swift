import XCTest
@testable import Wiederwert

/// WW-0192: Nach „Sicherung einlesen“ stellen Stapel und Einnahmen ihre Abfrage neu, wenn Teile dazugekommen sind –
/// ohne die Ansicht neu aufzubauen (WW-0161: offenes Teil, Eingaben, Filter, Scroll-Stelle bleiben).
final class WW0192StackReloadTests: XCTestCase {
    func testNurBeiNeuenTeilen() {
        XCTAssertTrue(StackReload.needed(added: 3))
        XCTAssertTrue(StackReload.needed(added: 1), "auch Teilerfolg mit einem gespeicherten Teil")
        XCTAssertFalse(StackReload.needed(added: 0), "alles schon vorhanden: nichts neu aufbauen")
    }

    func testMeldungNurWennNoetig() {
        let center = NotificationCenter()
        let counter = Counter()
        let token = center.addObserver(forName: StackReload.notification, object: nil, queue: nil) { _ in counter.value += 1 }
        StackReload.postIfNeeded(added: 0, center: center)
        XCTAssertEqual(counter.value, 0)
        StackReload.postIfNeeded(added: 2, center: center)
        XCTAssertEqual(counter.value, 1)
        center.removeObserver(token)
    }

    func testAbfrageJeZaehlerVerschieden() {
        let first = StackReload.descriptor(token: 0, newestFirst: true)
        let second = StackReload.descriptor(token: 1, newestFirst: true)
        XCTAssertNotEqual(first.fetchLimit, second.fetchLimit, "neuer Zähler = neue Abfrage")
        XCTAssertGreaterThanOrEqual(StackReload.fetchLimit(token: 999), 999_000, "praktisch unbegrenzt")
        XCTAssertGreaterThanOrEqual(StackReload.fetchLimit(token: -5), 999_000, "auch bei ungewöhnlichem Zähler")
        XCTAssertEqual(first.sortBy.count, 1)
    }

    func testAnsichtenHaengenAmZaehler() throws {
        // Quelltext-Prüfung: Stapel und Einnahmen bekommen den Zähler (kein `.id`-Neuaufbau), das Einlesen meldet sich.
        let sources = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views")
        guard let root = try? String(contentsOf: sources.appendingPathComponent("RootView.swift"), encoding: .utf8),
              let backup = try? String(contentsOf: sources.appendingPathComponent("BackupView.swift"), encoding: .utf8)
        else { throw XCTSkip("Quelltext nicht lesbar") }
        XCTAssertEqual(root.components(separatedBy: "reloadToken: stackGeneration").count - 1, 2)
        XCTAssertFalse(root.contains(".id(stackGeneration)"), "kein Neuaufbau der ganzen Ansicht (WW-0161)")
        XCTAssertTrue(root.contains("StackReload.notification"))
        XCTAssertEqual(backup.components(separatedBy: "StackReload.postIfNeeded").count - 1, 2)
    }
}

/// Zähler für die Meldungen (Klasse, weil der Beobachter-Block nichts Lokales verändern darf).
private final class Counter: @unchecked Sendable {
    var value = 0
}

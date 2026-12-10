import XCTest
@testable import Wiederwert

/// WW-0237: Die Folge „Alle der Reihe nach auswerten“ sagt, warum sie endete; an der Grenze kein zweites Blatt;
/// der Startdialog nennt, wie viele heute noch gehen.
final class WW0237SequenceEndTests: XCTestCase {
    func testEndeMitGrund() {
        let running = PhotoSequence(done: 1, total: 3)
        XCTAssertNil(PhotoSequence.end(before: nil, after: nil, finished: true, remaining: 2), "ohne Folge nichts")
        XCTAssertNil(PhotoSequence.end(before: running, after: PhotoSequence(done: 2, total: 3), finished: true, remaining: 1),
                     "läuft weiter: kein Satz")
        XCTAssertEqual(PhotoSequence.end(before: running, after: nil, finished: false, remaining: 2), .stopped(remaining: 2))
        let last = PhotoSequence(done: 2, total: 3)
        XCTAssertEqual(PhotoSequence.end(before: last, after: nil, finished: true, remaining: 0), .finished(total: 3))
        for end in [PhotoSequence.End.finished(total: 3), .stopped(remaining: 2), .capReached(remaining: 4)] {
            XCTAssertFalse(end.text.contains("photoStack."), "Text vorhanden: \(end)")
        }
    }

    func testHeuteNoch() {
        XCTAssertNil(PhotoSequence.leftNote(left: nil, count: 5), "ohne Abo keine Zahl")
        XCTAssertNil(PhotoSequence.leftNote(left: 8, count: 5), "reicht: nichts sagen")
        XCTAssertNotNil(PhotoSequence.leftNote(left: 3, count: 5))
    }

    func testQuelltext() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/RootView.swift")
        guard let root = try? String(contentsOf: url, encoding: .utf8) else { throw XCTSkip("Quelltext nicht lesbar") }
        XCTAssertTrue(root.contains("skipStackReopen = true"), "an der Grenze in der Folge kein zweites Blatt")
        XCTAssertTrue(root.contains("presetImages: scanPreset"), "weiter über den Ablauf des Kerns")
    }
}

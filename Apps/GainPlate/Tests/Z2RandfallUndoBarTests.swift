import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// DA-Z2-0008: Randfälle der Rückgängig-Leiste (D199): Frist genau an der Grenze, neue Aktion bei offener, Abschließen
/// beim Hintergrund (`commitPending`), veraltete Kennung.
@MainActor
final class Z2RandfallUndoBarTests: XCTestCase {
    private var containers: [ModelContainer] = []
    private let t0 = Date(timeIntervalSince1970: 1_800_000_000)

    /// Zählt Aufrufe, ohne veränderliche Variablen in Schließungen zu fangen.
    private final class Log {
        var events: [String] = []
    }

    private func context() throws -> ModelContext {
        let schema = Schema(GainPlateStore.modelTypes)
        let made = try ModelContainer(for: schema, configurations: [ModelConfiguration(UUID().uuidString, isStoredInMemoryOnly: true)])
        containers.append(made)
        return made.mainContext
    }

    // MARK: Frist

    func testDeadlineExactlyAtEightSecondsExpires() {
        let bar = UndoBar()
        let log = Log()
        bar.show(.deleted, text: "x", now: t0, commit: { log.events.append("commit") })
        XCTAssertEqual(bar.pending?.deadline, t0.addingTimeInterval(8))
        XCTAssertFalse(bar.expire(now: t0.addingTimeInterval(7.999)))
        XCTAssertNotNil(bar.pending)
        XCTAssertEqual(log.events, [])
        XCTAssertTrue(bar.expire(now: t0.addingTimeInterval(8.0)))
        XCTAssertNil(bar.pending)
        XCTAssertEqual(log.events, ["commit"])
    }

    func testRemainingNeverNegativeAndZeroAtDeadline() {
        let bar = UndoBar()
        XCTAssertEqual(bar.remaining(now: t0), 0, "ohne Aktion")
        bar.show(.changed, text: "x", now: t0)
        XCTAssertEqual(bar.remaining(now: t0), 8, accuracy: 0.0001)
        XCTAssertGreaterThan(bar.remaining(now: t0.addingTimeInterval(7.999)), 0)
        XCTAssertEqual(bar.remaining(now: t0.addingTimeInterval(8)), 0)
        XCTAssertEqual(bar.remaining(now: t0.addingTimeInterval(500)), 0)
        // Vor dem Start (Uhr zurückgestellt): höchstens die Frist plus der Abstand, nie negativ.
        XCTAssertGreaterThanOrEqual(bar.remaining(now: t0.addingTimeInterval(-5)), 0)
    }

    func testExpireWithoutActionDoesNothing() {
        let bar = UndoBar()
        XCTAssertFalse(bar.expire(now: t0))
        XCTAssertNil(bar.pending)
    }

    func testExpireRunsCommitOnlyOnce() {
        let bar = UndoBar()
        let log = Log()
        bar.show(.deleted, text: "x", now: t0, commit: { log.events.append("c") })
        XCTAssertTrue(bar.expire(now: t0.addingTimeInterval(8)))
        XCTAssertFalse(bar.expire(now: t0.addingTimeInterval(9)))
        bar.commitPending()
        XCTAssertEqual(log.events, ["c"])
    }

    // MARK: Neue Aktion bei offener

    func testNewActionCommitsOpenOneWithDifferentKey() {
        let bar = UndoBar()
        let log = Log()
        bar.show(.deleted, text: "a", hiding: ["k1"], mergeKey: "m1", now: t0, commit: { log.events.append("c1") })
        bar.show(.deleted, text: "b", hiding: ["k2"], mergeKey: "m2", now: t0.addingTimeInterval(1),
                 commit: { log.events.append("c2") })
        XCTAssertEqual(log.events, ["c1"])
        XCTAssertEqual(bar.pending?.text, "b")
        XCTAssertFalse(bar.hidesKey("k1"))
        XCTAssertTrue(bar.hidesKey("k2"))
        XCTAssertEqual(bar.pending?.deadline, t0.addingTimeInterval(9))
    }

    func testNewActionWithoutMergeKeysNeverMerges() {
        let bar = UndoBar()
        let log = Log()
        bar.show(.added, text: "a", now: t0, commit: { log.events.append("c1") })
        bar.show(.added, text: "b", now: t0.addingTimeInterval(1), commit: { log.events.append("c2") })
        XCTAssertEqual(log.events, ["c1"], "zwei Aktionen ohne Schlüssel werden nicht zusammengelegt")
    }

    func testMergeKeyOfDifferentTypeDoesNotMerge() {
        let bar = UndoBar()
        let log = Log()
        bar.show(.changed, text: "a", mergeKey: "1", now: t0, commit: { log.events.append("c1") })
        bar.show(.changed, text: "b", mergeKey: 1, now: t0.addingTimeInterval(1), commit: { log.events.append("c2") })
        XCTAssertEqual(log.events, ["c1"])
    }

    func testSameMergeKeyKeepsFirstUndoAndChainsCommitsInOrder() throws {
        let ctx = try context()
        let bar = UndoBar()
        let log = Log()
        bar.show(.changed, text: "a", hiding: ["h1"], mergeKey: "meal", now: t0,
                 undo: { _ in log.events.append("u1") }, commit: { log.events.append("c1") })
        bar.show(.changed, text: "b", hiding: ["h2"], mergeKey: "meal", now: t0.addingTimeInterval(3),
                 undo: { _ in log.events.append("u2") }, commit: { log.events.append("c2") })
        XCTAssertEqual(log.events, [], "nichts abgeschlossen")
        XCTAssertEqual(bar.pending?.text, "b")
        XCTAssertEqual(bar.pending?.deadline, t0.addingTimeInterval(11), "Frist zählt ab der letzten Änderung")
        XCTAssertTrue(bar.hidesKey("h1"))
        XCTAssertTrue(bar.hidesKey("h2"))

        XCTAssertFalse(bar.expire(now: t0.addingTimeInterval(10.999)))
        XCTAssertTrue(bar.expire(now: t0.addingTimeInterval(11)))
        XCTAssertEqual(log.events, ["c1", "c2"])

        // Rückgängig statt Frist: nur der erste Stand wird hergestellt.
        let other = UndoBar()
        let log2 = Log()
        other.show(.changed, text: "a", mergeKey: "m", now: t0, undo: { _ in log2.events.append("u1") },
                   commit: { log2.events.append("c1") })
        other.show(.changed, text: "b", mergeKey: "m", now: t0, undo: { _ in log2.events.append("u2") },
                   commit: { log2.events.append("c2") })
        other.undo(in: ctx)
        XCTAssertEqual(log2.events, ["u1"])
        XCTAssertNil(other.pending)
    }

    func testNewActionAfterDeadlineButBeforeExpireStillCommitsOldOne() {
        let bar = UndoBar()
        let log = Log()
        bar.show(.deleted, text: "a", mergeKey: "m1", now: t0, commit: { log.events.append("c1") })
        // Die Frist ist vorbei, `expire` wurde aber noch nicht gerufen.
        bar.show(.deleted, text: "b", mergeKey: "m2", now: t0.addingTimeInterval(20), commit: { log.events.append("c2") })
        XCTAssertEqual(log.events, ["c1"])
        XCTAssertEqual(bar.remaining(now: t0.addingTimeInterval(20)), 8, accuracy: 0.0001)
    }

    // MARK: Hintergrund und Schließen

    func testCommitPendingForBackgroundRunsCommitOnceAndClosesBar() {
        let bar = UndoBar()
        let log = Log()
        bar.show(.deleted, text: "x", hiding: ["k"], now: t0, commit: { log.events.append("c") })
        bar.commitPending()
        XCTAssertNil(bar.pending)
        XCTAssertFalse(bar.hidesKey("k"))
        bar.commitPending()
        XCTAssertEqual(log.events, ["c"])
    }

    func testCommitPendingWithoutActionIsHarmless() {
        let bar = UndoBar()
        bar.commitPending()
        XCTAssertNil(bar.pending)
    }

    func testCommitMergedChainWhenGoingToBackground() {
        let bar = UndoBar()
        let log = Log()
        bar.show(.changed, text: "a", mergeKey: "m", now: t0, commit: { log.events.append("c1") })
        bar.show(.changed, text: "b", mergeKey: "m", now: t0.addingTimeInterval(1), commit: { log.events.append("c2") })
        bar.commitPending()
        XCTAssertEqual(log.events, ["c1", "c2"])
    }

    func testCloseWithStaleTokenKeepsNewerAction() {
        let bar = UndoBar()
        let log = Log()
        let first = bar.show(.added, text: "a", now: t0, commit: { log.events.append("c1") })
        let second = bar.show(.deleted, text: "b", now: t0.addingTimeInterval(1), commit: { log.events.append("c2") })
        XCTAssertNotEqual(first, second)
        bar.close(first)
        XCTAssertEqual(bar.pending?.token, second)
        XCTAssertEqual(log.events, ["c1"], "nur das Abschließen durch die neue Aktion, nicht durch das alte Schließen")
        bar.close(second)
        XCTAssertNil(bar.pending)
        XCTAssertEqual(log.events, ["c1", "c2"])
    }

    func testUndoDoesNotCommitAndBarIsEmptyAfterwards() throws {
        let ctx = try context()
        let bar = UndoBar()
        let log = Log()
        bar.show(.deleted, text: "x", hiding: ["k"], now: t0, undo: { _ in log.events.append("u") },
                 commit: { log.events.append("c") })
        bar.undo(in: ctx)
        XCTAssertEqual(log.events, ["u"])
        XCTAssertFalse(bar.hidesKey("k"))
        // Ein zweites Rückgängig ohne offene Aktion tut nichts.
        bar.undo(in: ctx)
        XCTAssertEqual(log.events, ["u"])
    }
}

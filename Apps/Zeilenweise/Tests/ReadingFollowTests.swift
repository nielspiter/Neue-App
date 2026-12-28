import XCTest
#if canImport(UIKit)
@testable import Zeilenweise
#endif

/// Rollstand zu Zeile als reine Rechnung: eine Seite, deren Zeilen nach und nach ihre Höhe bekommen, wie auf einem beliebig langsamen Gerät.
final class ReadingFollowTests: XCTestCase {
    /// Seite im Kleinen: Zeilen unter einem Kopf, dazu die Rollfläche. Jede Änderung geht wie in der App durch `update`.
    private struct Desk {
        var follow = ReadingFollow()
        var ids: [String]
        var heights: [CGFloat]
        var offset: CGFloat = 0
        var saved: String
        let head: CGFloat = 180
        let foot: CGFloat = 900
        let visible: CGFloat = 600

        init(pages: Int, lines: Int, saved: String, height: CGFloat = 60) {
            ids = (1...pages).flatMap { page in (1...lines).map { "\(page)-\($0)" } }
            heights = [CGFloat](repeating: height, count: ids.count)
            self.saved = saved
            _ = follow.update(snapshot)
        }

        var snapshot: ScrollSnapshot {
            var top = head - offset
            return ScrollSnapshot(offset: offset, frames: zip(ids, heights).map { id, height in
                defer { top += height }
                return LineFrame(id: id, top: top, bottom: top + height)
            })
        }

        func top(_ id: String) -> CGFloat { snapshot.frames.first { $0.id == id }?.top ?? .nan }
        private var end: CGFloat { head + heights.reduce(0, +) + foot - visible }

        /// Neue Lage melden und nachrücken, bis Ruhe ist.
        mutating func report(isTouched: Bool = false) {
            var isTouched = isTouched
            for _ in 0..<5 {
                let outcome = follow.update(snapshot, isTouched: isTouched)
                if let line = outcome.line { saved = line }
                guard outcome.needsMove else { return }
                isTouched = false
                move()
            }
        }

        mutating func move() {
            let target = follow.target(from: offset, top: 0, visible: visible, end: end)
            let distance = target - offset
            follow.moved(by: distance)
            offset = target
        }

        mutating func grow(_ index: Int, to height: CGFloat) { heights[index] = height; report() }

        mutating func scroll(to id: String, isTouched: Bool = false) {
            offset = min(end, offset + top(id))
            report(isTouched: isTouched)
        }

        mutating func hold(_ id: String) { follow.hold(id); move(); report() }
    }

    /// Reihenfolge der App: ab der gemerkten Zeile nach unten, dann rückwärts nach oben.
    private func order(_ desk: Desk, from id: String) -> [Int] {
        let first = desk.ids.firstIndex(of: id) ?? 0
        return Array(first..<desk.ids.count) + (0..<first).reversed()
    }

    /// Die drei Fälle, die auf dem GitHub-Mac rot waren: erste, zweite und vierte Seite. Öffnen ändert nichts, Rollen merkt genau die Zeile.
    func testOpeningKeepsTheLineAndScrollingSavesIt() {
        for (pages, lines, start, goal) in [(1, 14, "1-3", "1-5"), (2, 14, "2-2", "2-5"), (4, 30, "4-10", "4-14")] {
            var desk = Desk(pages: pages, lines: lines, saved: start)
            desk.hold(start)
            for index in order(desk, from: start) {
                desk.grow(index, to: 95 + CGFloat(index % 4) * 13)
                XCTAssertEqual(desk.top(start), 0, accuracy: 1, "\(start) bleibt beim Wachsen oben")
                XCTAssertEqual(desk.saved, start)
            }
            desk.follow.complete()
            desk.report()
            XCTAssertEqual(desk.saved, start, "Öffnen allein ändert den Lesestand nicht")
            desk.scroll(to: goal)
            XCTAssertEqual(desk.saved, goal)
        }
    }

    /// Der Nutzer rollt, bevor alle Zeilen fertig sind: Seine Stelle gilt sofort, wird nicht zurückgezogen und bleibt beim Weiterwachsen.
    func testScrollingBeforeThePageIsReadyCountsAtOnce() {
        for ready in [0, 1, 7, 30, 60, 119] {
            var desk = Desk(pages: 4, lines: 30, saved: "4-10")
            desk.hold("4-10")
            let order = order(desk, from: "4-10")
            for index in order.prefix(ready) { desk.grow(index, to: 110) }
            desk.scroll(to: "4-14", isTouched: true)
            XCTAssertEqual(desk.saved, "4-14", "\(ready) Zeilen fertig")
            for index in order.dropFirst(ready) {
                desk.grow(index, to: 110)
                XCTAssertEqual(desk.saved, "4-14", "\(ready) Zeilen fertig, dann Zeile \(index)")
                XCTAssertEqual(desk.top("4-14"), 0, accuracy: 1)
            }
            desk.follow.complete()
            desk.scroll(to: "4-12")
            XCTAssertEqual(desk.saved, "4-12")
        }
    }

    /// Beginnt die Seite oben, wird nichts gehalten: Auch Rollen ohne Finger (VoiceOver, Tastatur) zählt, bevor alles fertig ist.
    func testScrollingWithoutTouchCountsFromTheTop() {
        var desk = Desk(pages: 1, lines: 40, saved: "1-1")
        desk.follow.free(at: 0)
        for index in 0..<10 { desk.grow(index, to: 110) }
        XCTAssertEqual(desk.saved, "1-1", "Wachsen ist kein Lesen")
        desk.scroll(to: "1-8")
        XCTAssertEqual(desk.saved, "1-8")
        for index in 10..<40 { desk.grow(index, to: 110) }
        XCTAssertEqual(desk.saved, "1-8")
        desk.follow.complete()
        desk.report()
        XCTAssertEqual(desk.saved, "1-8")
    }

    /// Ohne Finger und mit gehaltener Zeile bleibt die Seite stehen, bis sie fertig ist.
    func testHeldLineComesBackUntilThePageIsReady() {
        var desk = Desk(pages: 1, lines: 40, saved: "1-20")
        desk.hold("1-20")
        desk.offset += 300
        desk.report()
        XCTAssertEqual(desk.top("1-20"), 0, accuracy: 1)
        XCTAssertEqual(desk.saved, "1-20")
        desk.follow.free(at: desk.offset)
        desk.scroll(to: "1-23")
        XCTAssertEqual(desk.saved, "1-23", "Mit VoiceOver wird die Zeile losgelassen, Weiterblättern zählt")
    }

    /// Losgelassen, aber noch nicht weitergeblättert: Wächst darüber etwas, rückt die Seite nach, und das ist kein Lesen.
    func testMovingAfterGrowthIsNotReading() {
        var desk = Desk(pages: 1, lines: 40, saved: "1-20")
        desk.hold("1-20")
        // Zwei Drittel der Zeile sind schon oben hinaus: Eine falsche Meldung nennt 1-21 und fällt auf.
        desk.offset += 40
        desk.follow = { var follow = ReadingFollow(); _ = follow.update(desk.snapshot); follow.free(at: desk.offset); return follow }()
        for index in (0..<19).reversed() {
            desk.grow(index, to: 110)
            XCTAssertEqual(desk.saved, "1-20", "Zeile \(index) ist gewachsen, oben steht 1-21")
        }
        desk.scroll(to: "1-25")
        XCTAssertEqual(desk.saved, "1-25")
    }

    /// Jede Zeile, jede Richtung: Gemerkt wird die oberste, die noch mindestens zur Hälfte zu sehen ist.
    func testEveryScrollPositionNamesTheTopLine() {
        var desk = Desk(pages: 2, lines: 20, saved: "1-1")
        for index in desk.ids.indices { desk.heights[index] = 40 + CGFloat(index * 37 % 90) }
        _ = desk.follow.update(desk.snapshot)
        desk.follow.moved(by: 0)
        desk.follow.complete()
        for id in desk.ids.dropFirst() + desk.ids.dropFirst().reversed() {
            let height = desk.heights[desk.ids.firstIndex(of: id) ?? 0]
            desk.scroll(to: id)
            XCTAssertEqual(desk.saved, id)
            desk.offset += height * 0.45
            desk.report()
            XCTAssertEqual(desk.saved, id, "Noch mehr als halb zu sehen")
            guard id != desk.ids.last else { continue }
            desk.offset += height * 0.1
            desk.report()
            XCTAssertEqual(desk.saved, desk.ids[(desk.ids.firstIndex(of: id) ?? 0) + 1])
        }
    }

    /// Am Ende der Seite rückt nichts über den Rand hinaus.
    func testMovesStayInsideThePage() {
        var follow = ReadingFollow()
        _ = follow.update(ScrollSnapshot(offset: 0, frames: [LineFrame(id: "a", top: 0, bottom: 300), LineFrame(id: "b", top: 300, bottom: 700)]))
        follow.hold("b")
        XCTAssertEqual(follow.target(from: 0, top: 0, visible: 600, end: 50), 100, "Die Zeilen reichen weiter als die Rollfläche meldet")
        XCTAssertEqual(follow.target(from: 0, top: 0, visible: 600, end: 500), 300)
        XCTAssertEqual(follow.target(from: 0, top: -20, visible: 900, end: -200), -20)
    }
}

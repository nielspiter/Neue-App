import XCTest
import PhotoCore
@testable import BibelGlaube

/// „Pläne“ in der neuen Gestaltung: die Zahlen am Buch und die Lage der Beschriftungen.
final class BoldPlansTests: XCTestCase {
    private let calendar = TextLanguage.calendar

    private func day(_ month: Int, _ day: Int, _ year: Int = 2026) throws -> Date {
        try XCTUnwrap(calendar.inGregorian.date(from: DateComponents(year: year, month: month, day: day)))
    }

    /// Psalmen in 30 Tagen, begonnen am 23. Dezember, heute ist der 27.
    private func facts(_ done: Set<Int>, length: Int = 30, start: Date? = nil) throws -> PlanFacts {
        let progress = PlanProgress(length: length, startDate: try start ?? day(12, 23), completed: done)
        return PlanFacts(progress, now: try day(12, 27), calendar: calendar)
    }

    func testFactsWhileTodayIsDue() throws {
        let made = try facts([0, 1, 2, 3])
        XCTAssertEqual(made.day, 4)
        XCTAssertEqual(made.done, 4)
        XCTAssertEqual(made.toCome, 25)
        XCTAssertEqual(made.done + 1 + made.toCome, 30)
        XCTAssertEqual(made.nowTitle, T("tab.today"))
        XCTAssertEqual(made.end, try day(1, 21, 2027))
    }

    /// Heute ist gelesen: Das blaue Blatt gehört zu morgen und zählt zu dem, was noch kommt.
    func testFactsWhenTodayIsRead() throws {
        let made = try facts([0, 1, 2, 3, 4])
        XCTAssertEqual(made.done, 5)
        XCTAssertEqual(made.toCome, 25)
        XCTAssertEqual(made.nowTitle, T("common.tomorrow"))
        // Einen Tag vorausgelesen: kein falsches „Morgen“.
        XCTAssertEqual(try facts([0, 1, 2, 3, 4, 5]).nowTitle, T("plan.day", 7))
    }

    func testFactsAtBothEnds() throws {
        let first = try facts([], start: day(12, 27))
        XCTAssertEqual(first.done, 0)
        XCTAssertEqual(first.toCome, 29)
        XCTAssertEqual(first.nowTitle, T("tab.today"))
        let upcoming = try facts([], start: day(1, 1, 2027))
        XCTAssertEqual(upcoming.toCome, 30)
        XCTAssertEqual(upcoming.nowTitle, T("plan.day", 1))
        let last = try facts(Set(0..<4), length: 5)
        XCTAssertEqual(last.toCome, 0)
        XCTAssertEqual(last.end, try day(12, 27))
        let finished = PlanFacts(finished: 16)
        XCTAssertEqual(finished.done, 16)
        XCTAssertEqual(finished.toCome, 0)
        XCTAssertNil(finished.nowTitle)
    }

    func testBookTexts() throws {
        XCTAssertNil(PlanBookStage.readText(0))
        XCTAssertNil(PlanBookStage.toComeText(0))
        for text in [PlanBookStage.readText(1), PlanBookStage.readText(4), PlanBookStage.toComeText(1), PlanBookStage.toComeText(25)] {
            let lines = try XCTUnwrap(text).lines
            XCTAssertEqual(lines.count, 2)
            XCTAssertEqual(lines.filter(\.isBig).count, 1, "Die Zeile mit der Zahl ist groß")
        }
        let long = PlanBookText(word: "Aujourd’hui")
        XCTAssertLessThan(long.size(isLow: false).width, 100)
    }

    func testOutlineFollowsTheLeaves() throws {
        for count in PlanBook.sets {
            let outline = try XCTUnwrap(PlanBookOutline.load(count), "\(count)")
            XCTAssertEqual(outline.tips.count, count)
            XCTAssertEqual(outline.top.count, Int(PlanBook.size.width))
            for (left, right) in zip(outline.tips, outline.tips.dropFirst()) { XCTAssertLessThanOrEqual(left.x, right.x + 3, "\(count)") }
            // In der Mitte stehen die Blätter am höchsten, neben dem Fächer steht keins.
            let middle = outline.tips[count / 2]
            XCTAssertLessThan(middle.y, outline.tips[0].y)
            XCTAssertLessThan(middle.y, outline.tips[count - 1].y)
            XCTAssertEqual(outline.top.first, .infinity)
        }
        XCTAssertNil(PlanBookOutline.load(12))
    }

    /// Jede Planlänge, jeder Tag, jede Bildschirmbreite: nichts deckt ein Blatt oder eine andere Beschriftung zu, nichts ragt hinaus.
    func testLabelsNeverTouch() throws {
        let words = [T("tab.today"), "Aujourd’hui", "Vandaag"]
        let pages: [(CGFloat, Bool)] = [(320, true), (375, true), (375, false), (393, false), (430, false), (440, false)]
        for length in PlanBook.sets + [90, 365] {
            let count = PlanBook.sets.contains(length) ? length : 30
            let outline = try XCTUnwrap(PlanBookOutline.load(count))
            for (width, isLow) in pages {
                let imageWidth = PlanBookStage.imageWidth(page: width, isLow: isLow)
                let imageHeight = imageWidth * PlanBook.size.height / PlanBook.size.width
                let image = CGRect(x: (width - imageWidth) / 2, y: PlanBookLabels.lift, width: imageWidth, height: imageHeight)
                for slot in 0..<count {
                    let done = PlanBook.span(slot, of: count, length: length).lowerBound
                    let read = PlanBookStage.readText(done)?.size(isLow: isLow)
                    let toCome = PlanBookStage.toComeText(length - done - 1)?.size(isLow: isLow)
                    for word in words {
                        let now = PlanBookText(word: word).size(isLow: isLow)
                        let made = PlanBookLabels.place(outline, image: image, width: width, slot: slot, read: read, now: now, toCome: toCome)
                        let name = "\(length) Tage, Blatt \(slot + 1), Breite \(width), \(word)"
                        check(made, outline: outline, image: image, width: width, name: name)
                    }
                }
            }
        }
    }

    private func check(_ made: PlanBookLabels, outline: PlanBookOutline, image: CGRect, width: CGFloat, name: String) {
        let shown = [made.read, made.now, made.toCome].compactMap { $0 }
        XCTAssertNotNil(made.now, name)
        let scale = image.width / PlanBook.size.width
        for (index, rect) in shown.enumerated() {
            XCTAssertGreaterThanOrEqual(rect.minX, PlanBookLabels.margin - 0.01, name)
            XCTAssertLessThanOrEqual(rect.maxX, width - PlanBookLabels.margin + 0.01, name)
            XCTAssertGreaterThanOrEqual(rect.minY, 0, name)
            for other in shown.dropFirst(index + 1) { XCTAssertFalse(rect.intersects(other), name) }
            var highest: CGFloat = .infinity
            for (x, y) in outline.top.enumerated() {
                let place = image.minX + (CGFloat(x) + 0.5) * scale
                if place > rect.minX, place < rect.maxX { highest = min(highest, image.minY + y * scale) }
            }
            XCTAssertLessThanOrEqual(rect.maxY, highest, name)
        }
    }

    /// Mitte des Plans im Beispiel: „Heute“ steht über seinem Blatt.
    func testNowStandsAtItsLeaf() throws {
        let outline = try XCTUnwrap(PlanBookOutline.load(30))
        let image = CGRect(x: 0, y: PlanBookLabels.lift, width: 420, height: 420 * 256 / 393)
        let now = CGSize(width: 62, height: 26)
        for slot in 0..<30 {
            let made = PlanBookLabels.place(outline, image: image, width: 420, slot: slot, read: CGSize(width: 72, height: 45), now: now,
                                            toCome: CGSize(width: 84, height: 45))
            let rect = try XCTUnwrap(made.now)
            let tip = outline.tips[slot].x * 420 / 393
            XCTAssertLessThan(abs(rect.midX - tip), 40, "Blatt \(slot + 1)")
        }
    }
}

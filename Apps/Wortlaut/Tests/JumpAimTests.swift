import CoreGraphics
import XCTest
@testable import Wortlaut

/// Der Sprung zu einem Absatz kommt auch an, wenn das iPhone jeden Befehl erst später umsetzt.
final class JumpAimTests: XCTestCase {
    /// Eine Seite, die Befehle um `lag` Blicke verspätet ausführt und weit entfernte Absätze nicht kennt.
    private struct Page {
        var top: CGFloat
        let height: CGFloat
        let lag: Int
        /// Fester Versatz zwischen gerechneter und echter Lage.
        var offset: CGFloat = 0
        /// Weiter lässt sich nicht blättern.
        var end: CGFloat?
        let view: CGFloat = 700
        private var orders: [(wait: Int, top: CGFloat)] = []

        init(top: CGFloat, height: CGFloat, lag: Int, offset: CGFloat = 0, end: CGFloat? = nil) {
            self.top = top
            self.height = height
            self.lag = lag
            self.offset = offset
            self.end = end
        }

        var look: JumpAim.Look? { abs(top) < 1500 ? JumpAim.Look(top: top, height: height) : nil }

        mutating func scroll(_ share: CGFloat, toTop: Bool) {
            // Ein noch nicht gezeichnetes Ziel liegt nur ungefähr richtig.
            let landed = share * (view - (toTop ? 1 : height)) + offset + (look == nil ? 300 : 0)
            orders.append((lag, end.map { max(landed, $0) } ?? landed))
        }

        mutating func pass() {
            for index in orders.indices { orders[index].wait -= 1 }
            for order in orders where order.wait < 0 { top = order.top }
            orders.removeAll { $0.wait < 0 }
        }
    }

    private func jump(_ start: Page, goal: CGFloat = 150) -> (top: CGFloat, looks: Int) {
        var page = start
        var aim = JumpAim(goal: goal, view: page.view, guess: 150, now: page.look)
        page.scroll(aim.share, toTop: false)
        for looks in 1...JumpAim.limit {
            page.pass()
            switch aim.next(page.look, goal: goal, view: page.view) {
            case .done: return (page.top, looks)
            case .wait: break
            case .scroll(let share, let toTop): page.scroll(share, toTop: toTop)
            }
        }
        return (page.top, JumpAim.limit)
    }

    func testJumpLandsHoweverSlowThePhoneIs() {
        for lag in 0...6 {
            for start in [CGFloat(200), 9000] {
                for height in [CGFloat(60), 400, 900] {
                    for offset in [CGFloat(0), -59] {
                        let result = jump(Page(top: start, height: height, lag: lag, offset: offset))
                        XCTAssertEqual(result.top, 150, accuracy: 1.5, "Verzug \(lag), Anfang \(start), Höhe \(height), Versatz \(offset)")
                        XCTAssertLessThan(result.looks, JumpAim.limit)
                    }
                }
            }
        }
    }

    /// Lässt sich der letzte Absatz nicht weiter hochrücken, hört das Nachmessen auf, statt den Nutzer festzuhalten.
    func testJumpGivesUpAtTheEndOfTheText() {
        let result = jump(Page(top: 9000, height: 60, lag: 0, end: 400))
        XCTAssertEqual(result.top, 400)
        XCTAssertLessThan(result.looks, JumpAim.limit)
    }

    /// Wo der Absatz schon steht, wird nicht noch einmal geblättert.
    func testNothingMovesAtTheGoal() {
        let look = JumpAim.Look(top: 150, height: 80)
        var aim = JumpAim(goal: 150, view: 700, guess: 150, now: look)
        XCTAssertEqual((0..<3).map { _ in aim.next(look, goal: 150, view: 700) }, [.wait, .wait, .done])
    }
}

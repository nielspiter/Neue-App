import CoreGraphics
import PhotoCore
import SwiftUI
import XCTest
@testable import Pfotencheck

/// Neue Gestaltung des Ergebnisses: Leiste der Stufen, Blatt über dem Foto und Aufteilung der ersten Seite.
@MainActor
final class BoldResultTests: XCTestCase {
    private func sizes(_ widths: [CGFloat], height: CGFloat = 18) -> [CGSize] { widths.map { CGSize(width: $0, height: height) } }

    func testOnlyRealLevelsAreOnTheScale() {
        XCTAssertEqual(UrgencyScale.levels.map { UrgencyScale.index($0) }, [0, 1, 2, 3])
        XCTAssertNil(UrgencyScale.index(.noted))
        XCTAssertNil(UrgencyScale.index(.unsure))
        XCTAssertEqual(UrgencyScale.levels, UrgencyScale.levels.sorted())
    }

    /// Die Wörter aller Stufen bleiben auf dem Blatt, unter ihrem Abschnitt und getrennt.
    func testLabelsStayApartAndUnderTheirPart() {
        for width in [CGFloat(335), 380] {
            for current in 0...3 {
                let labels = UrgencyScale.labels(width: width, current: current, sizes: sizes([79, 62, 40, 70]))
                XCTAssertEqual(labels.count, 4)
                for label in labels {
                    XCTAssertGreaterThanOrEqual(label.frame.minX, 0)
                    XCTAssertLessThanOrEqual(label.frame.maxX, width)
                    XCTAssertEqual(label.frame.midX, UrgencyScale.middle(label.id, width: width), accuracy: 1)
                    XCTAssertEqual(label.isCurrent, label.id == current)
                }
            }
        }
    }

    /// Die gültige Stufe steht immer da, nie ein Wort unter 14 Punkt; auf Deutsch stehen auf jedem iPhone alle vier da.
    func testAllFourWordsAreReadable() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            for width in [CGFloat(335), 380] {
                for current in 0...3 {
                    let fit = ScaleBar.fit(UrgencyScale.levels.map(\.short), current: current, width: width)
                    XCTAssertTrue(fit.labels.contains { $0.id == current }, "\(code), \(width), Stufe \(current)")
                    XCTAssertGreaterThanOrEqual(fit.small, 14, "\(code), \(width)")
                    if code == "de" { XCTAssertEqual(fit.labels.count, 4, "\(width), Stufe \(current)") }
                }
            }
        }
    }

    func testOnlyTheCurrentWordWhenTheyWouldTouch() {
        let labels = UrgencyScale.labels(width: 335, current: 3, sizes: sizes([170, 90, 80, 220], height: 40))
        XCTAssertEqual(labels.map(\.id), [3])
        XCTAssertLessThanOrEqual(labels[0].frame.maxX, 335)
    }

    /// Vor der ersten Messung ist die Breite 0; daraus wird keine negative Lage.
    func testEmptyWidthIsHarmless() {
        XCTAssertGreaterThanOrEqual(UrgencyScale.middle(0, width: 0), 0)
        XCTAssertEqual(ResultSheet.anchor(clock: 0, height: 0), .top)
        XCTAssertEqual(ResultSheet.anchor(clock: 59, height: 60), .top)
    }

    /// Die Uhr wird wieder dunkel, sobald das Blatt sie erreicht; der Schließen-Knopf etwas früher.
    func testClockFollowsTheSheet() {
        XCTAssertEqual(ResultSheet.reach(top: 300, clock: 59), ResultSheet.Reach(clock: true, close: true))
        XCTAssertEqual(ResultSheet.reach(top: 80, clock: 59), ResultSheet.Reach(clock: true, close: false))
        XCTAssertEqual(ResultSheet.reach(top: 59, clock: 59), ResultSheet.Reach(clock: false, close: false))
    }

    /// Auf dem kleinsten Foto liegt der Schließen-Knopf (8 Punkt unter der Uhr, 44 hoch) ganz über dem Blatt.
    func testCloseButtonFitsOnTheSmallestPhoto() {
        for clock in [CGFloat(20), 50, 68] { XCTAssertGreaterThan(ResultSheet.least(clock: clock), clock + 52) }
    }

    /// Die Marke landet genau unter der Uhr: Lage im Ausschnitt minus Lage in der 1 Punkt hohen Marke.
    func testJumpStopsBelowTheClock() {
        let anchor = ResultSheet.anchor(clock: 59, height: 700)
        XCTAssertEqual(anchor.y * 700 - anchor.y * 1, 59, accuracy: 0.01)
    }

    /// iPhone SE, Deutsch, unsichere Einschätzung: Skala, Aussage, Befund und alle Zeichen passen neben das kleinste Foto.
    func testSmallPhoneShowsAllWarnings() {
        let plan = PictureFirst.plan([58, 76, 97, 90, 62], viewport: 527, least: ResultSheet.least(clock: 20), most: 394, fills: true)
        XCTAssertEqual(plan.picture, 124)
        XCTAssertEqual(plan.total, 527)
        XCTAssertLessThanOrEqual((plan.tops.last ?? 0) + 62, 527 - PictureFirst.edge)
    }

    /// Passt alles, füllt das Bild den Rest; Zeilen, die nicht passen, beginnen unter dem Ausschnitt.
    func testPictureTakesTheRoomThatIsLeft() {
        let all = PictureFirst.plan([100, 200], viewport: 600, least: 150, most: 380, fills: true)
        XCTAssertEqual(all.picture, 280)
        XCTAssertEqual(all.tops, [280, 380])
        XCTAssertEqual(all.total, 600)
        let cut = PictureFirst.plan([100, 200, 160, 40], viewport: 600, least: 150, most: 380, fills: true)
        XCTAssertEqual(cut.picture, 280)
        XCTAssertEqual(cut.tops, [280, 380, 600, 760])
        XCTAssertEqual(cut.total, 800)
        let little = PictureFirst.plan([100], viewport: 600, least: 150, most: 380, fills: true)
        XCTAssertEqual(little.picture, 380)
        XCTAssertEqual(little.total, 600)
        let large = PictureFirst.plan([700, 200], viewport: 600, least: 130, most: 380, fills: false)
        XCTAssertEqual(large.tops, [130, 830])
        XCTAssertEqual(PictureFirst.plan([700, 200], viewport: 600, least: 130, most: 380, fills: true).tops, [130, 830])
    }

    /// Der Rat rückt nur hinter „Bis zum Termin“, wenn darüber die Zeichen für den Notfall stehen.
    func testAdviceStaysOpenWithoutAnAppointment() {
        for level in [Urgency.watch, .noted, .unsure, .emergency] { XCTAssertFalse(CheckResultView.hasUntilRow(level, warnings: 3), level.rawValue) }
        XCTAssertTrue(CheckResultView.hasUntilRow(.soon, warnings: 2))
        XCTAssertTrue(CheckResultView.hasUntilRow(.today, warnings: 1))
        XCTAssertFalse(CheckResultView.hasUntilRow(.soon, warnings: 0))
    }

    /// Die Zeichen zum sofortigen Anrufen stehen ohne Befund einzeln da, keines geht verloren.
    @MainActor
    func testCallSignsStandOnePerLine() {
        XCTAssertEqual(CheckResultView.callSigns.count, 4)
        for sign in CheckResultView.callSigns { XCTAssertFalse(sign.isEmpty || sign.contains("|")) }
        XCTAssertNotEqual(T("result.call.title"), "result.call.title")
    }
}

import CoreGraphics
import PhotoCore
import XCTest
@testable import Pfotencheck

/// Neue Gestaltung des Ergebnisses: Skala auf dem Ring und Aufteilung der ersten Seite.
@MainActor
final class BoldResultTests: XCTestCase {
    private func sizes(_ widths: [CGFloat], height: CGFloat = 18) -> [CGSize] { widths.map { CGSize(width: $0, height: height) } }

    func testOnlyRealLevelsAreOnTheScale() {
        XCTAssertEqual(UrgencyScale.levels.map { UrgencyScale.index($0) }, [0, 1, 2, 3])
        XCTAssertNil(UrgencyScale.index(.noted))
        XCTAssertNil(UrgencyScale.index(.unsure))
        XCTAssertEqual(UrgencyScale.levels, UrgencyScale.levels.sorted())
    }

    /// Die Wörter aller Stufen bleiben auf der Seite, unter dem Bogen und getrennt.
    func testLabelsStayApartAndBelowTheArc() {
        for width in [CGFloat(375), 420] {
            for current in 0...3 {
                let labels = UrgencyScale.labels(width: width, current: current, sizes: sizes([78, 62, 40, 80]))
                XCTAssertEqual(labels.count, 4)
                for label in labels {
                    XCTAssertGreaterThanOrEqual(label.frame.minX, 12)
                    XCTAssertLessThanOrEqual(label.frame.maxX, width - 12)
                    let radius: CGFloat = LensArc.radius(width: width)
                    for x in stride(from: label.frame.minX, through: label.frame.maxX, by: 4) {
                        let arc: CGFloat = -LensArc.inset - UrgencyScale.rise(x - width / 2, radius: radius)
                        XCTAssertGreaterThan(label.frame.minY, arc + 3, "liegt auf dem Bogen")
                    }
                }
            }
        }
    }

    /// Die gültige Stufe steht immer da, nie ein Wort unter 14 Punkt; auf Deutsch stehen auf jedem iPhone alle vier groß da.
    func testAllFourWordsAreReadable() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            for width in [CGFloat(375), 420] {
                for current in 0...3 {
                    let fit = ScaleLabels.fit(UrgencyScale.levels.map(\.short), current: current, width: width)
                    XCTAssertTrue(fit.labels.contains { $0.id == current }, "\(code), \(width), Stufe \(current)")
                    XCTAssertGreaterThanOrEqual(fit.small, 14, "\(code), \(width)")
                    guard code == "de" else { continue }
                    XCTAssertEqual(fit.labels.count, 4, "\(width), Stufe \(current)")
                    if current > 0 { XCTAssertEqual(fit.small, 16, "\(width), Stufe \(current)") }
                }
            }
        }
    }

    func testOnlyTheCurrentWordWhenTheyWouldTouch() {
        let labels = UrgencyScale.labels(width: 375, current: 3, sizes: sizes([170, 90, 80, 220], height: 40))
        XCTAssertEqual(labels.map(\.id), [3])
        XCTAssertLessThanOrEqual(labels[0].frame.maxX, 363)
        XCTAssertGreaterThan(UrgencyScale.height(labels), 0)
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
}

import XCTest
import SwiftUI
import UIKit
@testable import PhotoCore

/// Neue Bausteine für Kamera, Zustimmung und Bezahlseite: ab Werk aus, und wo sie an sind, lesbar und richtig gerechnet.
@MainActor
final class CaptureFramedTests: XCTestCase {
    func testOtherAppsKeepTheirPages() {
        let config = ScanFlowConfig(title: "Foto", tips: [], analyzingSteps: [])
        XCTAssertEqual(config.captureStyle, .fullScreen)
        XCTAssertNil(config.capturePrivacyShort)
        XCTAssertNil(config.consentGuide)
        XCTAssertFalse(PaywallContent(headline: "x", benefits: []).calmTiles)
    }

    func testOtherAppsKeepTheRaisedScanButton() {
        let bar = TabShell(tabs: [], selection: .constant("a"), scanLabel: "Foto") {}
        XCTAssertTrue(bar.liftsScanButton)
        XCTAssertFalse(TabShell(tabs: [], selection: .constant("a"), scanLabel: "Foto", liftsScanButton: false) {}.liftsScanButton)
    }

    /// Weiße Schrift auf der halb durchsichtigen Fläche, dahinter im schlimmsten Fall ein weißes Foto.
    func testGlassKeepsWhiteTextReadableOverAWhitePhoto() {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        UIColor(CaptureView.glass).getRed(&r, green: &g, blue: &b, alpha: &a)
        XCTAssertLessThan(a, 1)
        let mixed = Color(red: Double(r * a + 1 - a), green: Double(g * a + 1 - a), blue: Double(b * a + 1 - a))
        XCTAssertGreaterThanOrEqual(Theme.contrast(.white, mixed, style: .light), 7)
        XCTAssertGreaterThanOrEqual(Theme.contrast(.white, CaptureView.ground, style: .light), 15)
    }

    func testCircleStaysInsideTheFinder() {
        let finder = CGSize(width: 390, height: 520)
        let circle = CircleGuide.rect(in: finder, share: CaptureView.circleShare)
        XCTAssertEqual(circle.width, circle.height, accuracy: 0.001)
        XCTAssertEqual(circle.midX, finder.width / 2, accuracy: 0.001)
        XCTAssertTrue(CGRect(origin: .zero, size: finder).contains(circle))
        XCTAssertGreaterThan(finder.height - circle.maxY, 60, "unten Platz für den Hinweis")
    }

    /// Größeres Bild nur, wo es Platz gibt; die Vorgabe bleibt 171.
    func testLargerHeroIsOptIn() {
        let usual = PaywallView.briefFit(room: 900, head: 70, benefits: 40, offer: 220, notes: 0)
        let tiles = PaywallView.briefFit(room: 900, head: 70, benefits: 40, offer: 220, notes: 0, heroMax: PaywallView.tilesHeroMax)
        XCTAssertEqual(usual.hero, 171)
        XCTAssertEqual(tiles.hero, PaywallView.tilesHeroMax)
    }

    /// Der Weg nennt die Abbuchung mit Betrag am richtigen Tag und verspricht nur eine Erinnerung, die kommen kann.
    func testTrialPathNamesTheChargeAndOnlyPossibleReminders() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone.current
        let today = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 18, hour: 12)))
        func steps(_ promise: Reminders.Promise, days: Int = 14) -> [TrialPath.Step] {
            TrialPath.steps(price: "29,99 €", freePrice: "0 €", trialDays: days, promise: promise, today: today, calendar: calendar)
        }
        let sure = steps(.sure)
        XCTAssertEqual(sure.count, 3)
        XCTAssertEqual(sure[0], TrialPath.Step(title: L("trial.path.today"), detail: "0 €"))
        XCTAssertEqual(sure[1].title, CoreText.dayAndMonth(try XCTUnwrap(calendar.date(byAdding: .day, value: 12, to: today))))
        XCTAssertEqual(sure[1].detail, L("trial.path.reminder"))
        XCTAssertEqual(sure[2].title, CoreText.dayAndMonth(try XCTUnwrap(calendar.date(byAdding: .day, value: 14, to: today))))
        XCTAssertTrue(sure[2].detail.contains("29,99 €"))
        XCTAssertEqual(steps(.ifAllowed)[1].detail, L("trial.path.reminder.ask"))
        XCTAssertEqual(steps(.none).count, 2, "Mitteilungen abgelehnt: nichts zusagen")
        XCTAssertEqual(steps(.sure, days: 1).count, 2)
    }

    func testGuideKeepsItsContent() {
        let guide = ConsentGuide(points: [ConsentGuide.Point(symbol: "clock", title: "A", detail: "B")],
                                 sections: [ConsentGuide.Section(title: "C", items: ["D", "E"])], detailsTitle: "Ganz genau")
        XCTAssertNil(guide.picture)
        XCTAssertEqual(guide.sections.first?.items.count, 2)
        XCTAssertEqual(guide.points.first?.detail, "B")
    }
}

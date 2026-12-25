import XCTest
import SwiftUI
import UIKit
@testable import PhotoCore

/// Bedienhilfen-Audit (GainPlate-Lauf 48240171883): Nebentexte und Schrift auf dem Kamerabild haben rechnerisch
/// mindestens 4,5:1 Kontrast (WCAG AA), hell wie dunkel.
final class ReadabilityTests: XCTestCase {
    private let minimum = 4.5

    func testReadableSecondaryOnAllCoreBackgrounds() {
        let backgrounds: [(String, Color)] = [
            ("Bildschirm", Color.screenBackground),
            ("Karte", Color.cardBackground),
            ("System", Color(uiColor: .systemBackground)),
            ("System 2", Color(uiColor: .secondarySystemBackground)),
        ]
        for style in [UIUserInterfaceStyle.light, .dark] {
            for (name, background) in backgrounds {
                let ratio = Theme.contrast(Color.readableSecondary, background, style: style)
                XCTAssertGreaterThanOrEqual(ratio, minimum, "\(name), \(style == .dark ? "dunkel" : "hell"): \(ratio)")
            }
        }
    }

    func testSystemSecondaryWasTooWeak() {
        // Begründung der Änderung: das bisherige Grau (secondaryLabel auf hellem Gruppen-Hintergrund) liegt unter 4,5:1.
        let old = UIColor.secondaryLabel.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        old.getRed(&r, green: &g, blue: &b, alpha: &a)
        let background = UIColor.systemGroupedBackground.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
        var br: CGFloat = 0, bg: CGFloat = 0, bb: CGFloat = 0, ba: CGFloat = 0
        background.getRed(&br, green: &bg, blue: &bb, alpha: &ba)
        let mixed = Color(red: r * a + br * (1 - a), green: g * a + bg * (1 - a), blue: b * a + bb * (1 - a))
        XCTAssertLessThan(Theme.contrast(mixed, Color(uiColor: background)), minimum)
    }

    func testWhiteOnCameraScrimIndependentOfThePhoto() {
        // Die Fläche ist undurchsichtig: Was im Foto dahinter liegt, ändert den Kontrast nicht.
        for style in [UIUserInterfaceStyle.light, .dark] {
            let ratio = Theme.contrast(.white, CaptureView.scrim, style: style)
            XCTAssertGreaterThanOrEqual(ratio, 7, "\(ratio)")
        }
    }

    func testTabTitlesOnlyBelowAccessibilitySizes() {
        XCTAssertTrue(TabTitle.isShown(at: .xxxLarge))
        XCTAssertTrue(TabTitle.isShown(at: .large))
        XCTAssertFalse(TabTitle.isShown(at: .accessibility1))
        XCTAssertFalse(TabTitle.isShown(at: .accessibility5))
    }

    func testFixedBottomBarsAreOpaqueAndReadable() {
        // Kaufleiste der Bezahlseite (und Knopfleiste der Zustimmung, gleiche Farbe): undurchsichtig, Nebentext ≥ 4,5:1.
        for style in [UIUserInterfaceStyle.light, .dark] {
            XCTAssertGreaterThanOrEqual(Theme.contrast(Color.readableSecondary, PaywallView.barBackground, style: style), minimum)
            var alpha: CGFloat = 0
            UIColor(PaywallView.barBackground).resolvedColor(with: UITraitCollection(userInterfaceStyle: style))
                .getRed(nil, green: nil, blue: nil, alpha: &alpha)
            XCTAssertEqual(alpha, 1, accuracy: 0.001)
        }
    }

    /// Flache und hohe Zeichen nehmen gleich viel Platz ein, sonst stehen die Beschriftungen verschieden hoch.
    @MainActor
    func testTabIconsShareOneHeight() {
        let room = CGSize(width: 200, height: 200)
        for symbol in ["house", "calendar", "banknote", "person.crop.circle"] {
            for isSelected in [true, false] {
                let host = UIHostingController(rootView: ShellTabIcon(systemImage: symbol, isSelected: isSelected))
                XCTAssertEqual(host.sizeThatFits(in: room).height, ShellTabIcon.height, accuracy: 0.5, symbol)
            }
        }
    }

    /// Die Zahl am Zeichen hebt die Leiste nicht an; ohne Angabe gibt es keine.
    @MainActor
    func testTabBadgeKeepsBarHeight() {
        let room = CGSize(width: 200, height: 200)
        for badge in [0, 1, 12] {
            let host = UIHostingController(rootView: ShellTabIcon(systemImage: "calendar", isSelected: false, badge: badge))
            XCTAssertEqual(host.sizeThatFits(in: room).height, ShellTabIcon.height, accuracy: 0.5)
        }
        XCTAssertEqual(ShellTab(id: "a", title: "A", systemImage: "house") { EmptyView() }.badge, 0)
        XCTAssertEqual(ShellTab(id: "a", title: "A", systemImage: "house", badge: 2) { EmptyView() }.badge, 2)
    }

    func testTabBarBackgroundKeepsReadableSecondaryReadable() {
        for style in [UIUserInterfaceStyle.light, .dark] {
            XCTAssertGreaterThanOrEqual(Theme.contrast(Color.readableSecondary, TabShell.barBackground, style: style), minimum)
        }
    }
}

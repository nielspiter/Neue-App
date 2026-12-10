import XCTest
import SwiftUI
import UIKit
@testable import PhotoCore

/// Fehlerseite und Seite „Foto passt nicht“ im Analyse-Ablauf: bei normaler Schrift unverändert (keine Scroll-Fläche),
/// bei größter Schrift scrollbar, damit Text und Knöpfe erreichbar bleiben.
@MainActor
final class FailurePageScrollTests: XCTestCase {
    private let image = ImagePrep.placeholder(color: .gray, size: CGSize(width: 200, height: 200))

    private func failure() -> some View {
        FailureView(image: image, error: .offline, retry: {}, retake: {}, fallbackTitle: "Von Hand", close: {})
    }

    private func problem() -> some View {
        PhotoProblemView(
            image: image, title: PhotoIssue.tooDark.title, message: PhotoIssue.tooDark.tip,
            primaryTitle: L("failure.retake"), primary: {}, secondaryTitle: L("quality.anyway"), secondary: {}, close: {}
        )
    }

    /// Stellt die Ansicht in einem Fenster in iPhone-Größe (390 × 844 pt) dar und sucht eine Scroll-Fläche.
    private func hasScrollView<V: View>(_ view: V, size: DynamicTypeSize) -> Bool {
        let host = UIHostingController(rootView: view.environment(\.dynamicTypeSize, size))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = host
        window.makeKeyAndVisible()
        // Paket-Tests laufen ohne App und ohne Szene: Größe der Ansicht selbst setzen, damit ViewThatFits die echte Höhe kennt.
        host.view.frame = window.bounds
        window.layoutIfNeeded()
        host.view.layoutIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.2))
        host.view.layoutIfNeeded()
        XCTAssertEqual(host.view.bounds.height, 844, accuracy: 0.5, "Fenstergröße nicht gesetzt, Ergebnis wäre bedeutungslos")
        defer { window.isHidden = true }
        func search(_ v: UIView) -> Bool { v is UIScrollView || v.subviews.contains(where: search) }
        return search(host.view)
    }

    func testNormalTextKeepsTheFixedLayout() {
        XCTAssertFalse(hasScrollView(failure(), size: .large))
        XCTAssertFalse(hasScrollView(problem(), size: .large))
    }

    func testLargestTextScrolls() {
        XCTAssertTrue(hasScrollView(failure(), size: .accessibility5))
        XCTAssertTrue(hasScrollView(problem(), size: .accessibility5))
    }
}

import XCTest
import SwiftUI
import PhotoCore
@testable import Wiederwert

/// WW-0160 (Messlatte A19, Lücke 7 der Bewertung 16:03): Die Großschrift- und Tippflächen-Helfer werden über ihr
/// tatsächliches Layout geprüft (gemessen mit `UIHostingController.sizeThatFits`), nicht nur über Quelltext-Suche.
@MainActor
final class WW0160LayoutBehaviourTests: XCTestCase {
    private let phoneWidth: CGFloat = 390

    private func size<V: View>(_ view: V, type: DynamicTypeSize, width: CGFloat? = nil) -> CGSize {
        let host = UIHostingController(rootView: view.environment(\.dynamicTypeSize, type))
        return host.sizeThatFits(in: CGSize(width: width ?? phoneWidth, height: .greatestFiniteMagnitude))
    }

    private func row(surfaceOn: Bool) -> some View {
        LargeTypeRow(surfaceOn: surfaceOn) {
            Text("Einkaufspreis")
            Text("Übernehmen")
        }
    }

    /// Bei größter Schrift (neue Oberfläche) untereinander: höher als dieselbe Zeile nebeneinander, nie breiter als das Telefon.
    func testZeileStapeltBeiGroessterSchrift() {
        let stacked = size(row(surfaceOn: true), type: .accessibility5)
        let side = size(row(surfaceOn: false), type: .accessibility5)
        // Nebeneinander bricht iOS lange Wörter um, dann ist diese Zeile sogar höher. Gemessen wird deshalb an den beiden Texten selbst.
        let one = size(Text("Einkaufspreis"), type: .accessibility5), two = size(Text("Übernehmen"), type: .accessibility5)
        XCTAssertGreaterThanOrEqual(stacked.height, one.height + two.height)
        XCTAssertNotEqual(stacked.height, side.height)
        XCTAssertLessThanOrEqual(stacked.width, phoneWidth)
    }

    /// Bei normaler Schrift bleibt alles wie bisher (nebeneinander).
    func testZeileNormalNebeneinander() {
        let on = size(row(surfaceOn: true), type: .large)
        let off = size(row(surfaceOn: false), type: .large)
        XCTAssertEqual(on.height, off.height, accuracy: 0.5)
    }

    /// Knopf-Text: bei größter Schrift ohne Zeilengrenze (wird höher statt mit „…“ abgeschnitten).
    func testKnopfTextOhneGrenze() {
        let long = "Angaben stimmen, Inserat ohne Preis für Kleinanzeigen teilen"
        let free = size(Text(long).largeTypeLineLimit(1, surfaceOn: true), type: .accessibility3, width: 200)
        let limited = size(Text(long).largeTypeLineLimit(1, surfaceOn: false), type: .accessibility3, width: 200)
        XCTAssertGreaterThan(free.height, limited.height)
    }

    /// Tippfläche: auch ein kurzer Text ist mindestens 44 × 44 groß.
    func testTippflaecheMindestens44() {
        let tap = size(Text("OK").tapTarget(), type: .xSmall)
        XCTAssertGreaterThanOrEqual(tap.width, 44)
        XCTAssertGreaterThanOrEqual(tap.height, 44)
    }
}

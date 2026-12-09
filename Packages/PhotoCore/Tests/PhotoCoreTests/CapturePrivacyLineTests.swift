import XCTest
import SwiftUI
@testable import PhotoCore

/// Datenschutz-Satz an der Kamera bei sehr großer Schrift (Wiederwert-Bewertung 8.12. Nr. 5, GainPlate GP-0258):
/// normale Schrift unverändert; ab Bedienungshilfe-Größen begrenzte, scrollbare Fläche; der Text wird nie gekürzt.
final class CapturePrivacyLineTests: XCTestCase {
    func testNormalSizesKeepNaturalHeight() {
        for size in [DynamicTypeSize.xSmall, .medium, .large, .xLarge, .xxLarge, .xxxLarge] {
            XCTAssertEqual(CaptureView.privacyLineLayout(for: size), .natural, "\(size)")
        }
    }

    func testAccessibilitySizesAreBoundedSoTheShutterStaysVisible() {
        for size in [DynamicTypeSize.accessibility1, .accessibility2, .accessibility3, .accessibility4, .accessibility5] {
            guard case .bounded(let maxHeight) = CaptureView.privacyLineLayout(for: size) else {
                return XCTFail("\(size) nicht begrenzt")
            }
            XCTAssertGreaterThan(maxHeight, 0)
            XCTAssertLessThanOrEqual(maxHeight, 120)
        }
    }

    @MainActor
    func testTextIsNeverShortened() {
        let own = "Fotos gehen erst zur Auswertung und nur mit deiner Zustimmung über unseren Vermittler, der nichts speichert, an OpenAI. "
            + String(repeating: "Langer Pflichtsatz. ", count: 20)
        XCTAssertEqual(view(privacyText: own).privacyLineText, own)
        XCTAssertEqual(view(privacyText: nil).privacyLineText, L("capture.private"))
    }

    @MainActor
    private func view(privacyText: String?) -> CaptureView {
        CaptureView(
            title: "t", tips: [], descriptionPrompt: nil, extraShots: [], freeScansLeft: nil,
            privacyText: privacyText, userDescription: .constant(""), onImages: { _ in }, onClose: {}
        )
    }
}

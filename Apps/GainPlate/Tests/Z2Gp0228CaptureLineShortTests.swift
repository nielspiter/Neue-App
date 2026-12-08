import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0228 (Neubewertung 8.12. 14:00, Top 5): Der Kamera-Satz sagt „zur Auswertung“ nur noch einmal (im einheitlichen
/// Satz). Einheitlicher Satz und Zusatz zum KI-Dienst bleiben wortgleich (GP-0205), keine neue Aussage.
final class Z2Gp0228CaptureLineShortTests: XCTestCase {
    func testPhraseAppearsOnceAndPartsStay() {
        for fine in [false, true] {
            let line = Z2CapturePrivacy.line(fineDetail: fine, service: "Dienst X")
            let lower = line.lowercased()
            let de = lower.components(separatedBy: "zur auswertung").count - 1
            let en = lower.components(separatedBy: "for analysis").count - 1
            XCTAssertLessThanOrEqual(max(de, en), 1, "„zur Auswertung“ doppelt: \(line)")
            XCTAssertTrue(line.hasPrefix(GainPrivacy.sentence))
            XCTAssertTrue(line.hasSuffix(T(Z2CapturePrivacy.consentDetailKey, "Dienst X")))
            XCTAssertTrue(line.contains(fine ? "2048" : "1280"))
        }
    }
}

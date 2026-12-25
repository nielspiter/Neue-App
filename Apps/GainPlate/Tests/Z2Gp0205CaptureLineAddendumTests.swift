import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0205 (MESSLATTE A17, Neubewertung 8.12.): Der Kamera-Satz aus GP-0201 ist „überall gleich“ und sagt nie
/// „speichert nichts“ ohne den Zusatz zum KI-Dienst (kein Training, kann kurz vorhalten).
final class Z2Gp0205CaptureLineAddendumTests: XCTestCase {

    func testLineStartsWithTheUniformSentenceAndEndsWithTheConsentAddendum() {
        for fine in [false, true] {
            let line = Z2CapturePrivacy.line(fineDetail: fine, service: "Dienst X")
            XCTAssertTrue(line.hasPrefix(GainPrivacy.sentence), "einheitlicher Satz zuerst (fine: \(fine))")
            XCTAssertTrue(line.hasSuffix(T(Z2CapturePrivacy.consentDetailKey, "Dienst X")),
                          "Zusatz der Zustimmung wortgleich am Ende (fine: \(fine))")
            XCTAssertTrue(line.contains(T(fine ? Z2CapturePrivacy.fineKey : Z2CapturePrivacy.plateKey, "Dienst X")))
        }
    }

    func testConsentAddendumNamesTrainingAndShortRetentionInBothLanguages() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let expected = ["de": ["nicht zum Training", "kurz vorhalten"], "en": ["training", "briefly"]]
        for (lang, words) in expected {
            let text = try String(contentsOf: root.appendingPathComponent("Resources/\(lang).lproj/Localizable.strings"),
                                  encoding: .utf8)
            let line = try XCTUnwrap(text.split(separator: "\n").first { $0.hasPrefix("\"\(Z2CapturePrivacy.consentDetailKey)\"") },
                                     "\(Z2CapturePrivacy.consentDetailKey) fehlt in \(lang)")
            for word in words {
                XCTAssertTrue(line.contains(word), "\(lang): Zusatz ohne „\(word)“")
            }
        }
    }

    func testEveryCameraUsesTheComposedLine() {
        let plate = Recipe.scanConfig(remainingKcal: 500, remainingProtein: 40, measuresDepth: false).capturePrivacyLine ?? ""
        XCTAssertTrue(plate.hasPrefix(GainPrivacy.sentence))
        XCTAssertTrue(plate.contains("nicht zum Training") || plate.contains("training"))
        for mode in PhotoMode.allCases {
            XCTAssertEqual(Recipe.scanConfig(mode: mode).capturePrivacyLine, Z2CapturePrivacy.line(fineDetail: true))
        }
    }
}

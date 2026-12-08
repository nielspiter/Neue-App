import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0201: GainPlates eigener Datenschutz-Satz auf dem Kamera-Bildschirm (Belegfoto 2). Er nennt nur, was das Datenblatt
/// in `APP.md` sagt, und behauptet nicht, das Foto werde nirgends gespeichert (GainPlate legt es im Tagebuch ab).
final class Z2Gp0201CapturePrivacyTests: XCTestCase {
    private var appURL: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    }

    private func strings(_ lang: String) throws -> [String: String] {
        let text = try String(contentsOf: appURL.appendingPathComponent("Resources/\(lang).lproj/Localizable.strings"),
                              encoding: .utf8)
        var out: [String: String] = [:]
        for line in text.split(separator: "\n") where line.hasPrefix("\"gp201.") {
            let parts = line.components(separatedBy: "\" = \"")
            if parts.count == 2 { out[String(parts[0].dropFirst())] = String(parts[1].dropLast(2)) }
        }
        return out
    }

    func testEveryScanConfigCarriesTheOwnLine() {
        XCTAssertEqual(Recipe.scanConfig(remainingKcal: 500, remainingProtein: 40, measuresDepth: false).capturePrivacyLine,
                       Z2CapturePrivacy.line(fineDetail: false))
        for mode in PhotoMode.allCases {
            let config = Recipe.scanConfig(mode: mode)
            XCTAssertTrue(config.sendsFineDetail)
            XCTAssertEqual(config.capturePrivacyLine, Z2CapturePrivacy.line(fineDetail: true), "\(mode)")
        }
        XCTAssertEqual(OwnFoodPhoto.scanConfig().capturePrivacyLine, Z2CapturePrivacy.line(fineDetail: true))
    }

    func testLineNamesTheServiceAndTheRightPixelLimit() {
        let plate = Z2CapturePrivacy.line(fineDetail: false, service: "Dienst X")
        let fine = Z2CapturePrivacy.line(fineDetail: true, service: "Dienst X")
        XCTAssertTrue(plate.contains("Dienst X") && fine.contains("Dienst X"))
        XCTAssertTrue(plate.contains("\(Z2CapturePrivacy.platePixels)"))
        XCTAssertTrue(fine.contains("\(Z2CapturePrivacy.finePixels)"))
        XCTAssertNotEqual(plate, fine)
    }

    func testTextsMatchTheDataSheet() throws {
        let sheet = try String(contentsOf: appURL.appendingPathComponent("APP.md"), encoding: .utf8)
        XCTAssertTrue(sheet.contains("höchstens 1280 Pixel, ohne Ort und Kameradaten"))
        XCTAssertTrue(sheet.contains("höchstens 2048 Pixeln"))
        XCTAssertTrue(sheet.contains("Vermittler (Cloudflare Worker, speichert nichts)"))
        for lang in ["de", "en"] {
            let s = try strings(lang)
            for key in Z2CapturePrivacy.keys {
                let text = try XCTUnwrap(s[key], "\(key) fehlt in \(lang)")
                XCTAssertEqual(text.components(separatedBy: "%@").count, 2, "\(key) in \(lang): genau ein Platzhalter")
                let lower = text.lowercased()
                // Keine Pauschal-Versprechen: das Foto bleibt im Tagebuch, nur der Vermittler speichert nichts.
                for banned in ["nicht gespeichert", "not stored by us", "nur auf dem iphone", "stays on your", "training"] {
                    XCTAssertFalse(lower.contains(banned), "\(key) in \(lang) enthält „\(banned)“")
                }
            }
            XCTAssertTrue(s[Z2CapturePrivacy.plateKey]?.contains("1280") == true)
            XCTAssertTrue(s[Z2CapturePrivacy.fineKey]?.contains("2048") == true)
        }
    }
}

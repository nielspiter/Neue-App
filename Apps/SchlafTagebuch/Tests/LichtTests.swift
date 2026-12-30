import SwiftUI
import XCTest
@testable import SchlafTagebuch

/// Das Tal hinter der Weckersonne: Bilder vorhanden, deckungsgleich, nachts dunkel.
@MainActor
final class LichtTests: XCTestCase {
    func testPhotosFitTheHills() throws {
        for name in SkyPhoto.allCases.map(\.rawValue) + [Valley.hills] {
            let image = try XCTUnwrap(UIImage(named: name), name)
            XCTAssertEqual(image.size, Valley.photo, "Der Hügelkamm ist an dieser Größe gemessen")
        }
    }

    func testNightPhotoStaysDark() throws {
        let image = try XCTUnwrap(UIImage(named: SkyPhoto.night.rawValue)?.cgImage)
        var pixels = [UInt8](repeating: 255, count: 64 * 96)
        let context = try XCTUnwrap(CGContext(data: &pixels, width: 64, height: 96, bitsPerComponent: 8, bytesPerRow: 64,
                                              space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue))
        context.draw(image, in: CGRect(x: 0, y: 0, width: 64, height: 96))
        XCTAssertLessThan(pixels.max() ?? 255, 40, "Am Bett leuchtet kein Bild")
    }

    func testSkyCoversEveryScreen() {
        let screens: [(CGFloat, CGFloat)] = [(375, 505), (393, 656), (440, 760)]
        for (width, above) in screens {
            let scale = LightScene.scale(width: width, above: above)
            XCTAssertGreaterThanOrEqual(Valley.horizon * scale, above, "Himmel bis oben")
            XCTAssertGreaterThanOrEqual((Valley.photo.width - Valley.middle) * scale, width / 2, "Bild bis zum rechten Rand")
            XCTAssertGreaterThanOrEqual(Valley.middle * scale, width / 2, "Bild bis zum linken Rand")
        }
    }

    func testDawnFollowsTheTone() {
        XCTAssertEqual(NightScreen.dawn(share: 0), 0.1, accuracy: 0.001)
        XCTAssertEqual(NightScreen.dawn(share: 1), 1, accuracy: 0.001)
        XCTAssertLessThan(NightScreen.dawn(share: 0.3), NightScreen.dawn(share: 0.6))
    }

    func testFirstLightFollowsTheBlueHour() {
        XCTAssertEqual(NightScreen.wakingSky(share: 0.5).map(\.photo), [.night, .blue, .first])
        XCTAssertEqual(NightScreen.firstLight(share: 0), 0, "Beim ersten leisen Ton ist noch Nacht")
        XCTAssertEqual(NightScreen.firstLight(share: 1), 1, accuracy: 0.001)
        for step in 0...10 {
            let share = Double(step) / 10
            XCTAssertLessThanOrEqual(NightScreen.firstLight(share: share), NightScreen.dawn(share: share), "Erst blau, dann warm")
        }
    }

    func testSunKeepsItsPlaceBehindTheHills() {
        // Mitte über dem Horizont = 2r·v − r; mit tieferem Schnitt muss dieselbe Mitte herauskommen.
        let lifted = LightScene.lifted(0.61, drop: 8, radius: 74)
        XCTAssertEqual(2 * 74 * lifted - 74 - 8, 2 * 74 * 0.61 - 74, accuracy: 0.01)
        XCTAssertEqual(LightScene.lifted(0.88, drop: 0, radius: 100), 0.88)
        XCTAssertEqual(LightScene.lifted(0, drop: 8, radius: 74), 0, "Untergegangen: kein Splitter über dem Kamm")
    }
}

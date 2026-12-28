import UIKit
import XCTest
@testable import PhotoCore

/// Quer gehaltenes Gerät: Das Foto muss aufrecht ankommen. Hochformat bleibt, wie es war.
final class CaptureRotationTests: XCTestCase {
    func testPhoneTurnsOnlyWhenHeldSideways() {
        XCTAssertEqual(CaptureRotation.angle(horizon: 0, usual: 90, isPad: false, isFront: false), 0)
        XCTAssertEqual(CaptureRotation.angle(horizon: 180, usual: 90, isPad: false, isFront: false), 180)
        XCTAssertEqual(CaptureRotation.angle(horizon: 90, usual: 90, isPad: false, isFront: false), 90)
        XCTAssertEqual(CaptureRotation.angle(horizon: 270, usual: 90, isPad: false, isFront: false), 90, "Auf dem Kopf wie bisher")
    }

    /// Nach einem Querfoto muss das nächste Hochformat wieder den üblichen Winkel haben.
    func testPortraitAfterSidewaysIsUsualAgain() {
        for usual: CGFloat in [0, 90] {
            XCTAssertEqual(CaptureRotation.angle(horizon: 90, usual: usual, isPad: false, isFront: false), usual)
            XCTAssertEqual(CaptureRotation.angle(horizon: nil, usual: usual, isPad: false, isFront: false), usual)
        }
    }

    func testPadAlwaysFollowsTheDevice() {
        for angle: CGFloat in [0, 90, 180, 270] { XCTAssertEqual(CaptureRotation.angle(horizon: angle, usual: 90, isPad: true, isFront: false), angle) }
        XCTAssertEqual(CaptureRotation.angle(horizon: nil, usual: 90, isPad: true, isFront: false), 90)
    }

    func testMeasuringDistanceKeepsPortraitOnThePhone() {
        XCTAssertEqual(CaptureRotation.angle(horizon: 0, usual: 90, isPad: false, isFront: false, keepsPortrait: true), 90)
        XCTAssertEqual(CaptureRotation.angle(horizon: 0, usual: 90, isPad: true, isFront: false, keepsPortrait: true), 0)
    }

    /// Die Frontkamera mancher iPhones meldet schon im Hochformat 0 Grad: Auf dem iPhone bleibt sie genau, wie sie war.
    func testFrontCameraOfThePhoneIsNeverTurned() {
        for horizon: CGFloat? in [nil, 0, 90, 180, 270] {
            for usual: CGFloat in [0, 90] { XCTAssertEqual(CaptureRotation.angle(horizon: horizon, usual: usual, isPad: false, isFront: true), usual) }
        }
        XCTAssertEqual(CaptureRotation.angle(horizon: 0, usual: 90, isPad: true, isFront: true), 0, "Auf dem iPad wie bisher")
    }

    // MARK: Drehen von Hand

    func testRotationIsOffUnlessTheAppAsksForIt() {
        XCTAssertFalse(ScanFlowConfig(title: "t", tips: [], analyzingSteps: []).offersRotation)
        XCTAssertTrue(ScanFlowConfig(title: "t", tips: [], analyzingSteps: [], offersRotation: true).offersRotation)
        XCTAssertTrue(CaptureView.finishes(count: 1, max: 1, isSingle: false, offersRotation: false))
        XCTAssertTrue(CaptureView.finishes(count: 1, max: 4, isSingle: true, offersRotation: false))
        XCTAssertFalse(CaptureView.finishes(count: 1, max: 4, isSingle: false, offersRotation: false))
        XCTAssertFalse(CaptureView.finishes(count: 4, max: 4, isSingle: false, offersRotation: true), "Auch das letzte Foto lässt sich noch drehen")
        XCTAssertNotEqual(L("capture.rotate"), "capture.rotate")
    }

    /// Vier Felder in vier Helligkeiten: Jede Vierteldrehung schiebt sie im Uhrzeigersinn weiter, aus jeder Lage heraus.
    func testQuarterTurnMovesThePicture() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let base = UIGraphicsImageRenderer(size: CGSize(width: 40, height: 60), format: format).image { context in
            for (index, white) in [0.0, 0.35, 0.65, 1.0].enumerated() {
                UIColor(white: white, alpha: 1).setFill()
                context.fill(CGRect(x: index % 2 * 20, y: index / 2 * 30, width: 20, height: 30))
            }
        }
        let cg = try XCTUnwrap(base.cgImage)
        for orientation: UIImage.Orientation in [.up, .right, .down, .left, .upMirrored, .rightMirrored, .downMirrored, .leftMirrored] {
            let image = UIImage(cgImage: cg, scale: 1, orientation: orientation), turned = PhotoTurn.quarter(image)
            XCTAssertEqual(turned.size, CGSize(width: image.size.height, height: image.size.width))
            let old = try corners(image), new = try corners(turned)
            // Oben links, oben rechts, unten links, unten rechts.
            XCTAssertEqual(new, [old[2], old[0], old[3], old[1]], "\(orientation.rawValue)")
        }
        XCTAssertEqual((0..<4).reduce(base) { image, _ in PhotoTurn.quarter(image) }.imageOrientation, .up)
    }

    /// Helligkeit der vier Ecken, wie das Bild gesendet wird, in Stufen.
    private func corners(_ image: UIImage) throws -> [Int] {
        let cg = try XCTUnwrap(ImagePrep.resized(image, maxSide: 100).cgImage)
        var pixels = [UInt8](repeating: 0, count: cg.width * cg.height)
        let width = cg.width, height = cg.height
        let context = try XCTUnwrap(CGContext(data: &pixels, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width,
                                              space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue))
        context.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
        return [(8, 8), (width - 8, 8), (8, height - 8), (width - 8, height - 8)].map { point in
            Int((Double(pixels[point.1 * width + point.0]) / 255 * 3).rounded())
        }
    }
}

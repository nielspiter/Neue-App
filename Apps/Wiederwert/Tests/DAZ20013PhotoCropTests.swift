import XCTest
import UIKit
@testable import Wiederwert

/// Paket DA-Z2-0013: Zuschnitt-Rechnung (Begrenzung, Seitenverhältnis) und Original bleibt erhalten (W-A9).
final class DAZ20013PhotoCropTests: XCTestCase {
    private let size = CGSize(width: 400, height: 300)

    func testClampKeepsRectInsideImage() {
        let r = PhotoCrop.clamped(CGRect(x: 0.9, y: -0.2, width: 0.5, height: 2))
        XCTAssertEqual(r.width, 0.5, accuracy: 1e-9)
        XCTAssertEqual(r.height, 1, accuracy: 1e-9)
        XCTAssertEqual(r.minX, 0.5, accuracy: 1e-9)
        XCTAssertEqual(r.minY, 0, accuracy: 1e-9)
        XCTAssertGreaterThanOrEqual(r.minX, 0); XCTAssertLessThanOrEqual(r.maxX, 1 + 1e-9)
    }

    func testClampMinimumAndNonFinite() {
        let r = PhotoCrop.clamped(CGRect(x: 0.5, y: 0.5, width: 0.01, height: 0.01))
        XCTAssertEqual(r.width, PhotoCrop.minSide, accuracy: 1e-9)
        XCTAssertEqual(PhotoCrop.clamped(CGRect(x: CGFloat.nan, y: 0, width: 1, height: 1)), PhotoCrop.full)
    }

    func testMoveStopsAtEdge() {
        let r = PhotoCrop.moved(CGRect(x: 0.2, y: 0.2, width: 0.5, height: 0.5), by: CGSize(width: 5, height: -5))
        XCTAssertEqual(r.maxX, 1, accuracy: 1e-9)
        XCTAssertEqual(r.minY, 0, accuracy: 1e-9)
        XCTAssertEqual(r.width, 0.5, accuracy: 1e-9)
    }

    func testSquareFormatHasRatioOne() {
        let r = PhotoCrop.fitted(PhotoCrop.full, to: .square, imageSize: size)
        XCTAssertEqual(PhotoCrop.pixelRatio(r, imageSize: size), 1, accuracy: 0.01)
        XCTAssertLessThanOrEqual(r.maxX, 1 + 1e-9); XCTAssertLessThanOrEqual(r.maxY, 1 + 1e-9)
    }

    func testFourThreeFormatOnPortraitImage() {
        let portrait = CGSize(width: 300, height: 400)
        let r = PhotoCrop.fitted(PhotoCrop.full, to: .fourThree, imageSize: portrait)
        XCTAssertEqual(PhotoCrop.pixelRatio(r, imageSize: portrait), 4.0 / 3.0, accuracy: 0.01)
    }

    func testFreeFormatChangesNothing() {
        let start = CGRect(x: 0.1, y: 0.2, width: 0.5, height: 0.4)
        XCTAssertEqual(PhotoCrop.fitted(start, to: .free, imageSize: size), start)
    }

    func testResizeFreeKeepsOppositeCorner() {
        let start = CGRect(x: 0.2, y: 0.2, width: 0.5, height: 0.5)
        let r = PhotoCrop.resized(start, corner: .bottomRight, to: CGPoint(x: 0.9, y: 0.8), format: .free, imageSize: size)
        XCTAssertEqual(r.minX, 0.2, accuracy: 1e-9); XCTAssertEqual(r.minY, 0.2, accuracy: 1e-9)
        XCTAssertEqual(r.maxX, 0.9, accuracy: 1e-9); XCTAssertEqual(r.maxY, 0.8, accuracy: 1e-9)
    }

    func testResizeBeyondEdgeAndBelowMinimum() {
        let start = CGRect(x: 0.2, y: 0.2, width: 0.5, height: 0.5)
        let big = PhotoCrop.resized(start, corner: .bottomRight, to: CGPoint(x: 3, y: 3), format: .free, imageSize: size)
        XCTAssertEqual(big.maxX, 1, accuracy: 1e-9); XCTAssertEqual(big.maxY, 1, accuracy: 1e-9)
        let small = PhotoCrop.resized(start, corner: .topLeft, to: CGPoint(x: 0.69, y: 0.69), format: .free, imageSize: size)
        XCTAssertEqual(small.width, PhotoCrop.minSide, accuracy: 1e-9)
        XCTAssertEqual(small.maxX, 0.7, accuracy: 1e-9)
    }

    func testResizeWithFixedFormatKeepsRatioAndBounds() {
        let start = PhotoCrop.fitted(CGRect(x: 0.1, y: 0.1, width: 0.5, height: 0.5), to: .square, imageSize: size)
        for corner in PhotoCrop.Corner.allCases {
            let r = PhotoCrop.resized(start, corner: corner, to: CGPoint(x: 0.95, y: 0.05), format: .square, imageSize: size)
            XCTAssertEqual(PhotoCrop.pixelRatio(r, imageSize: size), 1, accuracy: 0.02, "\(corner)")
            XCTAssertGreaterThanOrEqual(r.minX, -1e-9); XCTAssertGreaterThanOrEqual(r.minY, -1e-9)
            XCTAssertLessThanOrEqual(r.maxX, 1 + 1e-9); XCTAssertLessThanOrEqual(r.maxY, 1 + 1e-9)
        }
    }

    func testPixelRectAndFull() {
        let p = PhotoCrop.pixelRect(CGRect(x: 0.25, y: 0.5, width: 0.5, height: 0.5), imageSize: size)
        XCTAssertEqual(p, CGRect(x: 100, y: 150, width: 200, height: 150))
        XCTAssertTrue(PhotoCrop.isFull(PhotoCrop.full))
        XCTAssertFalse(PhotoCrop.isFull(CGRect(x: 0, y: 0, width: 0.5, height: 1)))
    }

    func testCroppedImageSizeAndOriginalUntouched() throws {
        let format = UIGraphicsImageRendererFormat.default(); format.scale = 1
        let original = UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            UIColor.red.setFill(); ctx.fill(CGRect(origin: .zero, size: size))
        }
        let result = try XCTUnwrap(PhotoCrop.cropped(original, to: CGRect(x: 0, y: 0, width: 0.5, height: 0.5)))
        XCTAssertEqual(result.size.width, 200, accuracy: 1); XCTAssertEqual(result.size.height, 150, accuracy: 1)
        XCTAssertEqual(original.size, size)
    }

    func testHandoverUsesCropButOriginalStays() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: Data([1]), strategy: .fair)
        XCTAssertEqual(item.handoverPhoto, Data([1]))
        item.croppedPhoto = Data([2])
        XCTAssertEqual(item.handoverPhoto, Data([2]))
        XCTAssertEqual(item.photo, Data([1]), "Original bleibt (W-A9)")
        item.studioPhoto = Data([3]); item.useStudioPhoto = true
        XCTAssertEqual(item.handoverPhoto, Data([3]))
        item.useStudioPhoto = false; item.croppedPhoto = nil
        XCTAssertEqual(item.handoverPhoto, Data([1]), "Zurücksetzen")
    }
}

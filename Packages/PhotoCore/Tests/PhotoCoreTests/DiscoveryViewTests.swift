import SwiftUI
import XCTest
@testable import PhotoCore

/// Warten auf die Auswertung: Grund der App statt schwarzer Fläche, das eigene Foto ist sofort zu sehen.
@MainActor
final class DiscoveryViewTests: XCTestCase {
    private struct Pixel { let red, green, blue: CGFloat }

    private func render(_ scheme: ColorScheme) throws -> (Int, Int) -> Pixel {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let photo = UIGraphicsImageRenderer(size: CGSize(width: 300, height: 400), format: format).image { context in
            UIColor(red: 1, green: 0, blue: 0, alpha: 1).setFill()
            context.fill(CGRect(x: 0, y: 0, width: 300, height: 400))
        }
        var theme = Theme.default
        theme.layout.discovery = .calm
        theme.backdrop = .plain
        let view = DiscoveryView(image: photo, steps: ["A", "B"], onCancel: {})
            .frame(width: 390, height: 844)
            .environment(\.theme, theme)
            .environment(\.colorScheme, scheme)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 1
        let image = try XCTUnwrap(renderer.cgImage)
        let width = image.width, height = image.height
        let context = try XCTUnwrap(CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                              space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        let copy = Data(bytes: try XCTUnwrap(context.data), count: width * height * 4)
        return { x, y in
            let start = (y * width + x) * 4
            return Pixel(red: CGFloat(copy[start]) / 255, green: CGFloat(copy[start + 1]) / 255, blue: CGFloat(copy[start + 2]) / 255)
        }
    }

    func testBackgroundFollowsTheAppearance() throws {
        let light = try render(.light), dark = try render(.dark)
        // Rand links neben dem Foto: früher in beiden Fällen das verwischte rote Foto auf Schwarz.
        for y in [120, 420, 700] {
            let day = light(8, y), night = dark(8, y)
            XCTAssertGreaterThan(min(day.red, day.green, day.blue), 0.9, "hell bei \(y)")
            XCTAssertLessThan(max(night.red, night.green, night.blue), 0.15, "dunkel bei \(y)")
        }
    }

    /// Erstes Bild, bevor eine Bewegung beginnt.
    func testPhotoIsThereFromTheFirstFrame() throws {
        let pixel = try render(.light)
        let hit = stride(from: 150, to: 600, by: 10).contains { y in
            let p = pixel(195, y)
            return p.red > 0.9 && p.green < 0.15 && p.blue < 0.15
        }
        XCTAssertTrue(hit, "das Foto ist unsichtbar oder verwischt")
    }
}

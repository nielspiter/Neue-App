import SwiftUI
import XCTest
@testable import PhotoCore

/// Warten auf die Auswertung: Grund der App statt schwarzer Fläche, das eigene Foto ist sofort zu sehen.
@MainActor
final class DiscoveryViewTests: XCTestCase {
    private struct Pixel { let red, green, blue: CGFloat }

    private func render(_ scheme: ColorScheme, style: LayoutVariants.Discovery = .calm, steps: [String] = ["A", "B"],
                        type: DynamicTypeSize = .large, screen: CGFloat = 844) throws -> (Int, Int) -> Pixel {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let photo = UIGraphicsImageRenderer(size: CGSize(width: 300, height: 400), format: format).image { context in
            UIColor(red: 1, green: 0, blue: 0, alpha: 1).setFill()
            context.fill(CGRect(x: 0, y: 0, width: 300, height: 400))
        }
        var theme = Theme.default
        theme.layout.discovery = style
        theme.backdrop = .plain
        let view = DiscoveryView(image: photo, steps: steps, onCancel: {})
            .frame(width: 390, height: screen)
            .environment(\.theme, theme)
            .environment(\.colorScheme, scheme)
            .environment(\.dynamicTypeSize, type)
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

    /// Größte Schrift, kleines iPhone, lange Schritte: Abbrechen steht an derselben Stelle wie bei kurzem Inhalt.
    func testCancelStaysInPlaceWithTheLargestType() throws {
        let long = (1...6).map { "Schritt \($0): Das Foto wird sehr genau angesehen" }
        for style in [LayoutVariants.Discovery.beam, .rings, .checklist, .calm] {
            let short = try render(.light, style: style, steps: ["A"], type: .accessibility5, screen: 667)
            let full = try render(.light, style: style, steps: long, type: .accessibility5, screen: 667)
            var differing = 0, dark = 0
            for y in 625..<667 {
                for x in 0..<390 {
                    let a = short(x, y), b = full(x, y)
                    if abs(a.red - b.red) + abs(a.green - b.green) + abs(a.blue - b.blue) > 0.1 { differing += 1 }
                    if b.red < 0.4 { dark += 1 }
                }
            }
            XCTAssertEqual(differing, 0, "\(style)")
            XCTAssertGreaterThan(dark, 0, "\(style): die Schrift der Taste fehlt")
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

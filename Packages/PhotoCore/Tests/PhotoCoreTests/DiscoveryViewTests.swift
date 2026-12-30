import SwiftUI
import XCTest
@testable import PhotoCore

/// Warten auf die Auswertung: Grund der App statt schwarzer Fläche, das eigene Foto ist sofort zu sehen.
@MainActor
final class DiscoveryViewTests: XCTestCase {
    private struct Pixel {
        let red, green, blue, alpha: CGFloat
        var isRed: Bool { alpha > 0.99 && red > 0.9 && green < 0.2 && blue < 0.2 }
        var text: String { String(format: "r %.2f g %.2f b %.2f a %.2f", red, green, blue, alpha) }
    }

    private struct Picture {
        let width: Int, height: Int
        let bytes: [UInt8]

        init(_ image: CGImage) throws {
            let width = image.width, height = image.height
            var bytes = [UInt8](repeating: 0, count: width * height * 4)
            let drawn = bytes.withUnsafeMutableBytes { buffer -> Bool in
                guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                              space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
                else { return false }
                context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
                return true
            }
            guard drawn else { throw CocoaError(.coderInvalidValue) }
            self.width = width
            self.height = height
            self.bytes = bytes
        }

        func callAsFunction(_ x: Int, _ y: Int) -> Pixel {
            let start = (y * width + x) * 4
            return Pixel(red: CGFloat(bytes[start]) / 255, green: CGFloat(bytes[start + 1]) / 255,
                         blue: CGFloat(bytes[start + 2]) / 255, alpha: CGFloat(bytes[start + 3]) / 255)
        }

        /// Ist das rote Foto irgendwo zu sehen?
        var showsPhoto: Bool {
            stride(from: 0, to: height, by: 8).contains { y in stride(from: 0, to: width, by: 8).contains { self($0, y).isRed } }
        }
    }

    private func discovery(_ style: LayoutVariants.Discovery = .calm, steps: [String] = ["A", "B"], type: DynamicTypeSize = .large) -> some View {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let photo = UIGraphicsImageRenderer(size: CGSize(width: 300, height: 400), format: format).image { context in
            UIColor(red: 1, green: 0, blue: 0, alpha: 1).setFill()
            context.fill(CGRect(x: 0, y: 0, width: 300, height: 400))
        }
        var theme = Theme.default
        theme.layout.discovery = style
        theme.backdrop = .plain
        return DiscoveryView(image: photo, steps: steps, onCancel: {})
            .environment(\.theme, theme)
            .environment(\.dynamicTypeSize, type)
    }

    /// Zeichnet die Ansicht in einem echten Fenster, samt ScrollView. Das Fenster dahinter ist magenta:
    /// Malt die Ansicht keinen Grund, fällt es in Hell und in Dunkel auf.
    private func shoot(_ view: some View, dark: Bool = false, height: CGFloat = 844, waitsForPhoto: Bool = true) async throws -> Picture {
        let bounds = CGRect(x: 0, y: 0, width: 390, height: height)
        let window = UIWindow(frame: bounds)
        let host = UIHostingController(rootView: view)
        host.safeAreaRegions = []
        window.overrideUserInterfaceStyle = dark ? .dark : .light
        window.backgroundColor = UIColor(red: 1, green: 0, blue: 1, alpha: 1)
        window.rootViewController = host
        host.view.backgroundColor = .clear
        window.isHidden = false
        defer { window.isHidden = true }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        format.preferredRange = .standard
        let renderer = UIGraphicsImageRenderer(bounds: bounds, format: format)
        var last: Picture?
        for _ in 0..<30 {
            window.layoutIfNeeded()
            try await Task.sleep(nanoseconds: 100_000_000)
            // Ohne laufende App zeichnet `drawHierarchy` je nach System nichts; dann die Ebenen selbst.
            for usesLayers in [false, true] {
                let image = renderer.image { context in
                    if usesLayers {
                        window.layer.render(in: context.cgContext)
                    } else {
                        _ = window.drawHierarchy(in: bounds, afterScreenUpdates: true)
                    }
                }
                let picture = try Picture(try XCTUnwrap(image.cgImage))
                last = picture
                if picture(8, 120).alpha > 0.99, !waitsForPhoto || picture.showsPhoto { return picture }
            }
        }
        if waitsForPhoto { XCTFail("das Foto ist im Fenster nicht zu sehen, links bei 120: \(last.map { $0(8, 120).text } ?? "kein Bild")") }
        return try XCTUnwrap(last)
    }

    /// Rand links neben dem Foto: früher in beiden Fällen das verwischte rote Foto auf Schwarz. `nil` = alles gut.
    private func groundProblem(_ picture: Picture, dark: Bool) -> String? {
        for y in [120, 420, 700] {
            let p = picture(8, y)
            let fits = dark ? max(p.red, p.green, p.blue) < 0.15 : min(p.red, p.green, p.blue) > 0.9
            if p.alpha < 0.99 || !fits { return "bei \(y): \(p.text)" }
        }
        return nil
    }

    func testBackgroundFollowsTheAppearance() async throws {
        for dark in [false, true] {
            let picture = try await shoot(discovery(), dark: dark)
            XCTAssertNil(groundProblem(picture, dark: dark), dark ? "dunkel" : "hell")
        }
    }

    /// Gegenprobe: Falscher und fehlender Grund fallen auf.
    func testWrongBackgroundIsNoticed() async throws {
        let black = try await shoot(Color.black.ignoresSafeArea(), waitsForPhoto: false)
        XCTAssertNotNil(groundProblem(black, dark: false), "schwarz in Hell")
        let white = try await shoot(Color.white.ignoresSafeArea(), dark: true, waitsForPhoto: false)
        XCTAssertNotNil(groundProblem(white, dark: true), "weiß in Dunkel")
        for dark in [false, true] {
            let none = try await shoot(Color.clear, dark: dark, waitsForPhoto: false)
            XCTAssertNotNil(groundProblem(none, dark: dark), "ohne Grund")
        }
    }

    private static let long = (1...6).map { "Schritt \($0): Das Foto wird sehr genau angesehen" }

    /// Vergleicht den Streifen mit der Taste (heller Grund, 667 Punkte hoch). `nil` = Taste ganz da und an derselben Stelle.
    private func cancelProblem(_ short: Picture, _ full: Picture) -> String? {
        var differing = 0, dark = 0
        for y in 600..<667 {
            for x in 0..<390 {
                let a = short(x, y), b = full(x, y)
                if a.alpha < 0.99 || b.alpha < 0.99 { return "nichts gezeichnet bei \(x), \(y)" }
                if abs(a.red - b.red) + abs(a.green - b.green) + abs(a.blue - b.blue) > 0.1 { differing += 1 }
                if max(b.red, b.green, b.blue) < 0.4 { dark += 1 }
                // Unter der Taste ist nur der Grund zu sehen, sonst ragt sie aus dem Bild.
                if y >= 658, min(b.red, b.green, b.blue) < 0.97 { return "unter der Taste bei \(x), \(y): \(b.text)" }
            }
        }
        if dark == 0 { return "die Schrift der Taste fehlt" }
        return differing == 0 ? nil : "\(differing) Bildpunkte anders"
    }

    /// Größte Schrift, kleines iPhone, lange Schritte: Abbrechen steht an derselben Stelle wie bei kurzem Inhalt.
    func testCancelStaysInPlaceWithTheLargestType() async throws {
        for style in [LayoutVariants.Discovery.beam, .rings, .checklist, .calm] {
            let short = try await shoot(discovery(style, steps: ["A"], type: .accessibility5), height: 667)
            let full = try await shoot(discovery(style, steps: Self.long, type: .accessibility5), height: 667)
            XCTAssertNil(cancelProblem(short, full), "\(style)")
        }
    }

    /// Gegenprobe: Eine verschobene, verdrängte oder fehlende Taste fällt auf.
    func testMovedCancelIsNoticed() async throws {
        let short = try await shoot(discovery(steps: ["A"], type: .accessibility5), height: 667)
        for offset in [CGFloat(-12), 12, 200] {
            let moved = try await shoot(ZStack {
                Color.white
                discovery(steps: Self.long, type: .accessibility5).offset(y: offset)
            }, height: 667)
            XCTAssertNotNil(cancelProblem(short, moved), "um \(offset) verschoben")
        }
        let missing = try await shoot(Color.white, height: 667, waitsForPhoto: false)
        XCTAssertNotNil(cancelProblem(short, missing), "ohne Taste")
    }

    /// Erstes Bild, bevor eine Bewegung beginnt: Hier zeichnet `ImageRenderer`, der keine Bewegung abspielt.
    func testPhotoIsThereFromTheFirstFrame() throws {
        let renderer = ImageRenderer(content: discovery().frame(width: 390, height: 844).environment(\.colorScheme, .light))
        renderer.scale = 1
        let picture = try Picture(try XCTUnwrap(renderer.cgImage))
        let hit = stride(from: 150, to: 600, by: 10).contains { y in
            let p = picture(195, y)
            return p.red > 0.9 && p.green < 0.15 && p.blue < 0.15
        }
        XCTAssertTrue(hit, "das Foto ist unsichtbar oder verwischt")
    }
}

import XCTest
@testable import PhotoCore

/// Kamerarahmen `.plate`: Der Ausschnitt im Foto entspricht dem Kreis auf dem Bildschirm.
final class PlateFrameTests: XCTestCase {
    private let screen = CGRect(x: 0, y: 0, width: 393, height: 852)
    /// Freier Bereich zwischen der oberen und der unteren Fläche.
    private let overlay = CGRect(x: 0, y: 180, width: 393, height: 420)

    func testSquareMatchesTheCircleOnScreen() throws {
        let photo = CGSize(width: 3024, height: 4032)
        let square = try XCTUnwrap(PlateFrame.square(overlay: overlay, screen: screen, photo: photo))
        // Im Foto ist der Ausschnitt quadratisch und waagerecht mittig.
        XCTAssertEqual(square.width * photo.width, square.height * photo.height, accuracy: 1)
        XCTAssertEqual(square.midX, 0.5, accuracy: 0.001)
        // Kreis 393 − 36 Punkt breit, das Foto füllt 852 Punkt Höhe.
        XCTAssertEqual(square.height, 357.0 / 852, accuracy: 0.001)
        XCTAssertEqual(square.midY, (180 + 420 * 0.5) / 852, accuracy: 0.001)
    }

    func testCircleStaysInsideALowFreeArea() throws {
        // Offene Optionen oder große Schrift: Die Höhe begrenzt den Kreis, oben und unten bleiben je 12 Punkt.
        let low = CGRect(x: 0, y: 200, width: 393, height: 260)
        XCTAssertEqual(PlateFrame.side(in: low.size), 236, accuracy: 0.001)
        let square = try XCTUnwrap(PlateFrame.square(overlay: low, screen: screen, photo: CGSize(width: 3024, height: 4032)))
        XCTAssertEqual(square.minY * 852, 212, accuracy: 0.01)
        XCTAssertEqual(square.maxY * 852, 448, accuracy: 0.01)
        XCTAssertEqual(PlateFrame.side(in: CGSize(width: 20, height: 10)), 0)
    }

    func testNoSquareWithoutMeasuredScreen() {
        XCTAssertNil(PlateFrame.square(overlay: .zero, screen: .zero, photo: CGSize(width: 300, height: 400)))
        XCTAssertNil(PlateFrame.square(overlay: overlay, screen: screen, photo: .zero))
    }

    func testStandardFrameStaysCorners() {
        XCTAssertEqual(String(describing: LayoutVariants().captureFrame), "corners")
    }
}

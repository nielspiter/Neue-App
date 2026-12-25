import XCTest
@testable import PhotoCore

/// Kamerarahmen `.plate`: Der Ausschnitt im Foto entspricht dem Kreis auf dem Bildschirm.
final class PlateFrameTests: XCTestCase {
    private let screen = CGRect(x: 0, y: 0, width: 393, height: 852)
    private let overlay = CGRect(x: 0, y: 59, width: 393, height: 759)

    func testSquareMatchesTheCircleOnScreen() throws {
        let photo = CGSize(width: 3024, height: 4032)
        let square = try XCTUnwrap(PlateFrame.square(overlay: overlay, screen: screen, photo: photo))
        // Im Foto ist der Ausschnitt quadratisch und waagerecht mittig.
        XCTAssertEqual(square.width * photo.width, square.height * photo.height, accuracy: 1)
        XCTAssertEqual(square.midX, 0.5, accuracy: 0.001)
        // Kreis 759 · 0,46 Punkt breit, das Foto füllt 852 Punkt Höhe.
        XCTAssertEqual(square.height, 759 * 0.46 / 852, accuracy: 0.001)
        XCTAssertEqual(square.midY, (59 + 759 * 0.425) / 852, accuracy: 0.001)
    }

    func testNoSquareWithoutMeasuredScreen() {
        XCTAssertNil(PlateFrame.square(overlay: .zero, screen: .zero, photo: CGSize(width: 300, height: 400)))
        XCTAssertNil(PlateFrame.square(overlay: overlay, screen: screen, photo: .zero))
    }

    func testStandardFrameStaysCorners() {
        XCTAssertEqual(String(describing: LayoutVariants().captureFrame), "corners")
    }
}

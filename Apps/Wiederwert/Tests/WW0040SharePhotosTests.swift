import XCTest
import UIKit
import PhotoCore
@testable import Wiederwert

/// Paket WW-0040: Mit neuer Oberfläche gehen alle Fotos des Teils mit (Teil, Etikett, Mängel), Vorschau zeigt dieselben.
@MainActor
final class WW0040SharePhotosTests: XCTestCase {
    func testOnePhoto() {
        XCTAssertEqual(ResultForm.sharePhotos(main: "A", all: ["A"], surfaceOn: true), ["A"])
        XCTAssertEqual(ResultForm.sharePhotos(main: "A", all: [], surfaceOn: true), ["A"])
    }

    func testTwoPhotosInOrder() {
        XCTAssertEqual(ResultForm.sharePhotos(main: "A", all: ["A", "B"], surfaceOn: true), ["A", "B"])
    }

    func testThreePhotosInOrder() {
        XCTAssertEqual(ResultForm.sharePhotos(main: "A", all: ["A", "B", "C"], surfaceOn: true), ["A", "B", "C"])
    }

    func testMainReplacesFirstAndMoreThanThreeAreCut() {
        XCTAssertEqual(ResultForm.sharePhotos(main: "A*", all: ["A", "B", "C", "D"], surfaceOn: true), ["A*", "B", "C"])
    }

    func testOldSurfaceSharesOnlyOnePhoto() {
        XCTAssertEqual(ResultForm.sharePhotos(main: "A", all: ["A", "B", "C"], surfaceOn: false), ["A"])
    }

    func testPreviewPhotosFollowShare() {
        let main = Data([1]), b = Data([2]), c = Data([3]), d = Data([4])
        XCTAssertEqual(ListingPreview.allPhotos(main: main, more: []), [main])
        XCTAssertEqual(ListingPreview.allPhotos(main: main, more: [b]), [main, b])
        XCTAssertEqual(ListingPreview.allPhotos(main: main, more: [b, c]), [main, b, c])
        XCTAssertEqual(ListingPreview.allPhotos(main: main, more: [b, c, d]), [main, b, c])
        XCTAssertEqual(ListingPreview.allPhotos(main: nil, more: [b]), [])
    }

    private func image(_ gray: CGFloat) -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2)).image { ctx in
            UIColor(white: gray, alpha: 1).setFill(); ctx.fill(CGRect(x: 0, y: 0, width: 2, height: 2))
        }
    }

    func testHandoverItemsPutPhotosBeforeText() {
        let photos = [image(0.1), image(0.5), image(0.9)]
        for count in 1...3 {
            let items = ListingHandover.items(title: "T", text: "X", photos: Array(photos.prefix(count)), owner: "o")
            XCTAssertEqual(items.count, count + 1)
            for index in 0..<count { XCTAssertTrue((items[index] as? UIImage) === photos[index]) }
            XCTAssertEqual(items.last as? String, "T\n\nX")
        }
    }

    func testOldSingleFotoHandoverUnchanged() {
        let photo = image(0.3)
        let items = ListingHandover.items(title: "T", text: "X", photo: photo, owner: "o")
        XCTAssertEqual(items.count, 2)
        XCTAssertTrue((items[0] as? UIImage) === photo)
        XCTAssertEqual(ListingHandover.items(title: "T", text: "X", photo: nil, owner: "o").count, 1)
    }

    func testPreviewInitKeepsSinglePhotoByDefault() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: Data([1, 2, 3]), strategy: .fair)
        let payload = try XCTUnwrap(Selling.handoverPayload(for: item, platform: .vinted, shipping: .unset))
        XCTAssertEqual(ListingPreview(payload: payload).photos, [Data([1, 2, 3])])
        let more = ListingPreview(payload: payload, morePhotos: [Data([4]), Data([5])])
        XCTAssertEqual(more.photos, [Data([1, 2, 3]), Data([4]), Data([5])])
        XCTAssertEqual(more.photo, payload.photo)
        XCTAssertTrue(more.matches(payload))
    }
}

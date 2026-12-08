import XCTest
import PhotoCore
@testable import Wiederwert

/// WW-0155 (Messlatte A19): Die 44-pt-Tippfläche sitzt im Etikett des Knopfs, nicht nur außen herum;
/// reine Zieh-Elemente und Schmuck-Symbole sind für VoiceOver versteckt.
final class WW0155TapTargetsTests: XCTestCase {
    private func source(_ name: String) throws -> String {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/" + name)
        return try String(contentsOf: url, encoding: .utf8)
    }

    func testKeinRahmenNurAussen() throws {
        for name in ["PhotoStackSheet.swift", "AfterSharePage.swift", "EbayConnectCard.swift"] {
            let text = try source(name)
            XCTAssertFalse(text.contains(".buttonStyle(.borderless)\n                        .frame(minHeight: PremiumMetrics.tapTarget)"), name)
            XCTAssertTrue(text.contains(".tapTarget("), name)
        }
        XCTAssertFalse(try source("EbayConnectCard.swift").contains("Link(T(\"ebay.publish.done\"), destination: url)"))
    }

    func testNebenstellen() throws {
        XCTAssertTrue(try source("PhotoCropView.swift").contains("cornerHandle(corner, in: frame)\n                                // WW-0155"))
        XCTAssertEqual(try source("SellPlanView.swift").components(separatedBy: ".controlSize(.large)").count - 1, 2)
        XCTAssertTrue(try source("BoerseBoardSheet.swift").contains(".tapTarget(alignment: .leading)  // WW-0155"))
    }

    func testRegel() {
        XCTAssertGreaterThanOrEqual(PremiumMetrics.tapTarget, 44)
    }
}

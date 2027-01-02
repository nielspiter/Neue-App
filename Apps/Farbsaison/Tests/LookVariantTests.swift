import CoreGraphics
import SwiftData
import XCTest
@testable import Farbsaison

/// Neue Gestaltung (`LookVariant.bold`): der Schalter, die Höhen der Stofflagen, Antippen und Lesbarkeit.
@MainActor
final class LookVariantTests: XCTestCase {
    private var container: ModelContainer!
    private var context: ModelContext { container.mainContext }

    override func setUp() async throws {
        container = try ModelContainer(for: TypeReading.self, CheckedItem.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    func testDeleteAllResetsTheLook() {
        XCTAssertTrue(LocalData.keys.contains(LookVariant.storageKey))
    }

    /// iPhone SE, iPhone 17 Pro und iPhone Air: Die Lagen füllen den Platz und werden nie zu schmal.
    func testLayersFillTheRoom() {
        for room in [CGFloat(357), 467, 505] {
            let layout = StapelLayout(count: 12, open: [1, 9], available: room)
            XCTAssertEqual(layout.total, room, accuracy: 1, "\(room)")
            XCTAssertGreaterThanOrEqual(layout.heights.min() ?? 0, StapelLayout.smallest)
            XCTAssertGreaterThanOrEqual(layout.heights[1], StapelLayout.openSmallest)
            let bare = StapelLayout(count: 12, open: [], available: room)
            XCTAssertGreaterThan(bare.heights[0], layout.heights[0], "ohne Teile sind die Lagen höher")
            XCTAssertLessThanOrEqual(bare.total, room + 1)
        }
        XCTAssertEqual(StapelLayout(count: 0, open: [1], available: 300).total, 0)
        XCTAssertEqual(StapelLayout(count: 12, open: [40], available: 467), StapelLayout(count: 12, open: [], available: 467))
        XCTAssertEqual(StapelLayout(count: 12, open: [], available: 0).heights[0], StapelLayout.smallest)
    }

    func testTapFindsTheNearestLayer() {
        let layout = StapelLayout(count: 12, open: [1, 9], available: 467)
        var top: CGFloat = 0
        for (index, height) in layout.heights.enumerated() {
            XCTAssertEqual(layout.index(at: top + height / 2), index)
            top += height
        }
        XCTAssertEqual(layout.index(at: -20), 0)
        XCTAssertEqual(layout.index(at: 5_000), 11)
        XCTAssertNil(StapelLayout(count: 0, open: [], available: 100).index(at: 10))
    }

    /// Das Teil ist ganz zu sehen, nur sehr breite Bilder werden an den Seiten kürzer.
    func testItemPhotoIsNotCut() {
        XCTAssertEqual(StapelLayout.photoWidth(row: 402, height: 105, image: CGSize(width: 420, height: 300)), 147, accuracy: 0.5)
        XCTAssertEqual(StapelLayout.photoWidth(row: 402, height: 105, image: CGSize(width: 240, height: 240)), 105, accuracy: 0.5)
        XCTAssertLessThanOrEqual(StapelLayout.photoWidth(row: 402, height: 105, image: CGSize(width: 900, height: 100)), 402 * 0.56)
        XCTAssertEqual(StapelLayout.photoWidth(row: 402, height: 105, image: .zero), 105)
    }

    /// Mauve, Taubenblau und Graugrün waren im Entwurf schlecht lesbar.
    func testEveryLayerNameIsReadable() {
        for type in SeasonType.allCases {
            XCTAssertEqual(type.railOrder.count, 12, type.rawValue)
            for color in type.railOrder + type.avoid {
                let white: Bool = ColorMath.prefersWhite(color.hex), what = "\(type.rawValue) \(color.key)"
                let plain: Double = ColorMath.contrast(white: white, on: color.hex)
                XCTAssertGreaterThanOrEqual(plain, ColorMath.contrast(white: !white, on: color.hex), what)
                XCTAssertGreaterThanOrEqual(plain, 4.5, what)
                // Gezeichnet steht der Name auf dem glatten Grund. Der bleibt so nah an der Farbe, dass man ihn nur als leichten Schatten sieht.
                let ground: UInt32 = ColorMath.nameGround(color.hex)
                XCTAssertGreaterThanOrEqual(ColorMath.contrast(white: white, on: ground), ColorMath.nameContrast, what)
                if plain >= ColorMath.nameContrast { XCTAssertEqual(ground, color.hex, what) }
                let (r, g, b) = ColorMath.rgb(color.hex), (r2, g2, b2) = ColorMath.rgb(ground)
                XCTAssertLessThanOrEqual(max(abs(r - r2), abs(g - g2), abs(b - b2)), 0.13, what)
            }
        }
    }

    func testDayCountNamesBothTypes() throws {
        for (back, name) in [(9, "soft_autumn"), (6, "soft_summer"), (4, "soft_summer"), (2, "soft_summer")] {
            var analysis = ColorAnalysis.example
            analysis.subtype = name
            let reading = TypeReading(analysis: analysis, photoHash: "look-\(back)", imageHash: "look-\(back)")
            reading.date = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: -back, to: .now))
            reading.choose(.softAutumn)
            context.insert(reading)
        }
        let readings = try context.fetch(FetchDescriptor<TypeReading>(sortBy: [SortDescriptor(\.date, order: .reverse)]))
        XCTAssertEqual(ColorInsights.majority(readings)?.type, .softSummer)
        XCTAssertEqual(ColorInsights.dayCount(readings, of: .softAutumn), T("line.mixed", 1, 4))
        XCTAssertEqual(ColorInsights.dayCount(readings, of: .softSummer), T("line.mixed", 3, 4))
    }
}

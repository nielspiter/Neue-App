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
        for room in [CGFloat(424), 467, 505] {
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

    /// Der Name steht unter den Zacken mit Luft. Passt das nicht in den ersten Blick, endet er genau an einer Lage und die Seite rollt.
    func testFirstLookEndsWithAWholeLayer() {
        XCTAssertGreaterThanOrEqual(StapelLayout.smallest - StapelLayout.overlap, 24)
        for room in [CGFloat(260), 330, 357, 400] {
            let layout = StapelLayout(count: 12, open: [1, 9], available: room).aligned(to: room)
            var edges: [CGFloat] = []
            var sum: CGFloat = 0
            for height in layout.heights {
                XCTAssertGreaterThanOrEqual(height, StapelLayout.smallest)
                sum += height
                edges.append(sum)
            }
            XCTAssertTrue(edges.contains { abs($0 - room) < 0.01 }, "\(room)")
            XCTAssertGreaterThan(layout.total, room, "der Rest folgt beim Rollen")
        }
        let fitting = StapelLayout(count: 12, open: [1, 9], available: 467)
        XCTAssertEqual(fitting.aligned(to: 467), fitting)
        XCTAssertEqual(StapelLayout.even(count: 4, height: 50).total, 200 + StapelLayout.overlap)
    }

    // MARK: Vergleich zweier Typen

    func testContrastNamesTheRealDifference() {
        XCTAssertEqual(TypeContrast.words(.softSummer, than: .softAutumn), ["cooler", "softer"])
        XCTAssertEqual(TypeContrast.words(.softAutumn, than: .softSummer), ["warmer", "stronger"])
        let opposite: [String: String] = ["lighter": "darker", "darker": "lighter", "stronger": "softer", "softer": "stronger",
                                          "warmer": "cooler", "cooler": "warmer"]
        for type in SeasonType.allCases {
            for other in SeasonType.allCases where other != type {
                let what = "\(type.rawValue) \(other.rawValue)"
                let words: [String] = TypeContrast.words(type, than: other)
                XCTAssertTrue((1...2).contains(words.count), what)
                XCTAssertEqual(TypeContrast.words(other, than: type), words.compactMap { opposite[$0] }, what)
                let sentence: String = TypeContrast.sentence(type, than: other)
                XCTAssertTrue(sentence.contains(type.title) && sentence.contains(other.title), sentence)
                XCTAssertFalse(sentence.contains("tdiff") || sentence.contains("%"), sentence)
            }
        }
    }

    /// Vier Farben je Typ, und keine davon gibt es so auch beim anderen.
    func testComparedColorsReallyDiffer() {
        for type in SeasonType.allCases {
            for other in SeasonType.allCases where other != type {
                let what = "\(type.rawValue) \(other.rawValue)"
                let colors: [NamedColor] = TypeContrast.ownColors(type, notIn: other)
                XCTAssertEqual(colors.count, TypeContrast.shownColors, what)
                XCTAssertEqual(colors, type.railOrder.filter { colors.contains($0) }, what)
                for color in colors {
                    let gap: Double = ColorMath.nearest(to: color.hex, in: other.palette)?.distance ?? 0
                    XCTAssertGreaterThan(gap, 8, "\(what) \(color.key)")
                }
            }
        }
    }

    // MARK: Kleidungsfoto freistellen

    /// Kleines Bild: heller Grund, darauf von x 10 bis 29 und y 10 bis unten das Teil.
    private func photo(ground: [UInt8], piece: [UInt8]) -> [UInt8] {
        var data: [UInt8] = []
        for y in 0..<40 {
            for x in 0..<40 {
                let isPiece: Bool = x >= 10 && x < 30 && y >= 10
                data += (isPiece ? piece : ground) + [255]
            }
        }
        return data
    }

    func testPieceIsCutOutWithoutChangingIt() throws {
        let source: [UInt8] = photo(ground: [237, 238, 242], piece: [94, 105, 75])
        let cut = try XCTUnwrap(PieceCut.cut(source, width: 40, height: 40, item: 0x5E694B))
        XCTAssertEqual(cut.width, 20)
        XCTAssertEqual(cut.height, 30)
        XCTAssertTrue(cut.touchesBottom)
        XCTAssertFalse(cut.touchesRight)
        for place in 0..<(cut.width * cut.height) {
            XCTAssertEqual(Array(cut.pixels[(place * 4)..<(place * 4 + 4)]), [94, 105, 75, 255], "kein Bildpunkt des Teils ist verändert")
        }
    }

    func testUnclearPhotosStayWhole() {
        let white: [UInt8] = photo(ground: [250, 250, 250], piece: [240, 238, 235])
        XCTAssertNil(PieceCut.cut(white, width: 40, height: 40, item: 0xF0EEEB), "weißes Hemd auf weißem Grund")
        let dark: [UInt8] = photo(ground: [60, 40, 30], piece: [200, 180, 150])
        XCTAssertNil(PieceCut.cut(dark, width: 40, height: 40, item: 0xC8B496), "dunkler Grund ist kein heller Kasten")
        let full: [UInt8] = photo(ground: [237, 238, 242], piece: [237, 238, 242])
        XCTAssertNil(PieceCut.cut(full, width: 40, height: 40, item: 0x5E694B), "nichts übrig")
        XCTAssertNil(PieceCut.cut([], width: 40, height: 40, item: 0))
    }

    /// Die Beispielfotos der Seite „Typ“ geben einen Ausschnitt her, die Nahaufnahme der Maschen nicht.
    func testExamplePhotosAreCutOut() throws {
        let samples: [(String, UInt32, Bool)] = [
            ("beispiel-pullover", 0xDAC4A2, true), ("beispiel-mantel", 0x5E694B, true), ("beispiel-strick", 0xDAC4A2, false)
        ]
        for (name, color, isCut) in samples {
            let url = try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "jpg"), name)
            let picture = try XCTUnwrap(PieceCut.picture(try Data(contentsOf: url), item: color), name)
            XCTAssertEqual(picture.isCut, isCut, name)
            for height in [CGFloat(62), 84, 108] {
                let frame = PieceFrame(picture, row: 375, height: height)
                XCTAssertGreaterThan(frame.x, 375 * 0.38, "\(name): Platz für den Farbnamen")
                XCTAssertGreaterThanOrEqual(frame.y, 0, name)
                XCTAssertLessThanOrEqual(frame.y + frame.height, height + StapelLayout.overlap + 0.01, name)
                XCTAssertLessThanOrEqual(frame.x + frame.width, 375.01, name)
            }
        }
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

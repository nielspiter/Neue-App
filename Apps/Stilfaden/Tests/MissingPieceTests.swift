import PhotoCore
import SwiftData
import XCTest
@testable import Stilfaden

/// Neue Gestaltung: „Heute“ ohne Kombi nennt genau, was fehlt; das Foto ohne Kleidung sagt, wie es klappt.
@MainActor
final class MissingPieceTests: XCTestCase {
    private func piece(_ category: GarmentCategory, _ warmth: Warmth = .medium) -> PlannerPiece {
        PlannerPiece(id: UUID(), category: category, hex: "#2F4670", formality: 2, warmth: warmth, occasions: [.casual], wearCount: 0,
                     lastWorn: nil, addedAt: .now)
    }

    func testNamesWhatIsMissing() {
        XCTAssertNil(MissingPiece.find(in: [], weather: .mild), "leerer Schrank hat seine eigene Seite")
        XCTAssertEqual(MissingPiece.find(in: [piece(.top), piece(.shoes)], weather: .mild), .bottom)
        XCTAssertEqual(MissingPiece.find(in: [piece(.bottom)], weather: .mild), .top)
        XCTAssertEqual(MissingPiece.find(in: [piece(.shoes), piece(.bag)], weather: .mild), .both)
        XCTAssertNil(MissingPiece.find(in: [piece(.top), piece(.bottom)], weather: .mild))
        XCTAssertNil(MissingPiece.find(in: [piece(.dress)], weather: .mild))
    }

    /// Fehlt etwas, gibt es wirklich keinen Vorschlag, und umgekehrt.
    func testAgreesWithThePlanner() {
        let kinds: [GarmentCategory] = [.top, .bottom, .dress, .shoes, .outerwear]
        for mask in 1..<(1 << kinds.count) {
            for warmth in Warmth.allCases {
                let closet: [PlannerPiece] = kinds.indices.filter { mask & (1 << $0) != 0 }.map { piece(kinds[$0], warmth) }
                for weather in Weather.allCases {
                    let list = OutfitPlanner.suggest(from: closet, occasion: .casual, weather: weather, strict: true)
                    XCTAssertEqual(MissingPiece.find(in: closet, weather: weather) == nil, !list.isEmpty, "\(mask) \(warmth) \(weather)")
                }
            }
        }
    }

    /// Jedes angebotene Grundteil ergibt sofort eine Kombi, bei jedem Wetter.
    func testEveryOfferedPieceMakesAnOutfit() {
        for weather in Weather.allCases {
            for (missing, own) in [(MissingPiece.bottom, piece(.top)), (MissingPiece.top, piece(.bottom))] {
                let offers: [StarterPiece] = missing.starters(weather: weather)
                XCTAssertFalse(offers.isEmpty)
                for offer in offers {
                    let list = OutfitPlanner.suggest(from: [own, offer.piece], occasion: .casual, weather: weather, strict: true)
                    XCTAssertFalse(list.isEmpty, "\(offer.key) \(weather)")
                }
            }
        }
    }

    func testWeatherIsOnlyBlamedWhenItIsTheReason() {
        let closet: [PlannerPiece] = [piece(.top), piece(.bottom, .warm)]
        XCTAssertEqual(MissingPiece.find(in: closet, weather: .warm), .bottom)
        XCTAssertTrue(MissingPiece.bottom.isWeather(closet, weather: .warm))
        XCTAssertFalse(MissingPiece.bottom.isWeather([piece(.top)], weather: .warm))
    }

    func testClothesWaitFirstOnTheThread() {
        let shoes = piece(.shoes), top = piece(.top)
        XCTAssertEqual(MissingPiece.waiting([shoes, top], weather: .mild), [top.id, shoes.id])
        XCTAssertEqual(MissingPiece.waiting((0..<5).map { _ in piece(.top) }, weather: .mild).count, 3)
    }

    func testRetakeTipsFitThePhoto() {
        XCTAssertEqual(RetakeTips.keys(isPiece: false, several: true).first, "retake.person")
        XCTAssertFalse(RetakeTips.keys(isPiece: false, several: false).contains("retake.person"))
        XCTAssertEqual(RetakeTips.keys(isPiece: true, several: false).first, "retake.single")
        for isPiece in [false, true] {
            for several in [false, true] {
                let keys: [String] = RetakeTips.keys(isPiece: isPiece, several: several)
                XCTAssertEqual(keys.count, 3)
                for key in keys { XCTAssertNotEqual(T(key), key) }
            }
        }
    }

    #if DEBUG
    func testSeedLeavesOnlyTops() throws {
        let container = try ModelContainer(for: Garment.self, Look.self, WearEvent.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let suite: String = "stilfaden.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        for category in [GarmentCategory.top, .bottom, .dress] {
            context.insert(Garment(name: category.rawValue, category: category, colorName: "", colorHex: "#A4B9DA"))
        }
        try context.save()
        Wardrobe.seedExtras("tops", context: context, defaults: defaults)
        let all = try context.fetch(FetchDescriptor<Garment>())
        XCTAssertEqual(all.map(\.category), [.top])
        XCTAssertEqual(MissingPiece.find(in: all.map(\.piece), weather: .mild), .bottom)
    }
    #endif
}

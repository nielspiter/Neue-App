import XCTest
import SwiftUI
import SwiftData
import PhotoCore
@testable import Stilfaden

/// Zweite Nachprüfung vom 28.12.2026, der Teil mit Ansicht und Speicher (N1, R5, R6).
@MainActor
final class Nachpruefung2AppTests: XCTestCase {
    private func container() throws -> ModelContainer {
        try ModelContainer(for: Garment.self, Look.self, WearEvent.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func garment(_ name: String, _ category: GarmentCategory = .top, _ hex: String = "#F4F2EE") -> Garment {
        Garment(name: name, category: category, colorName: "Farbe", colorHex: hex)
    }

    private func analysis(strengths: [String], rated: Bool = true) throws -> OutfitAnalysis {
        let json: [String: Any] = [
            "is_clothing": true, "detected_occasion": "casual", "strengths": strengths, "improvements": [], "pairings": [], "care_tip": "", "note": "",
            "rated": rated, "items": [["name": "Hemd", "category": "top", "color_name": "Blau", "color_hex": "#2F4670", "confidence": "sure"]],
            "rating": ["verdict": "Hemd", "summary": "Passt.", "colors": "good", "coherence": "good", "occasion_match": "good"]
        ]
        return try JSONDecoder().decode(OutfitAnalysis.self, from: JSONSerialization.data(withJSONObject: json))
    }

    private func height(_ analysis: OutfitAnalysis) throws -> CGFloat {
        let view = LookReport(analysis: analysis, isPiece: false, garments: []).frame(width: 340)
        return try XCTUnwrap(ImageRenderer(content: view).uiImage).size.height
    }

    // MARK: R6 Stärken und Zusammenlegen in der Ansicht

    func testStrengthsAreShownInTheReport() throws {
        let without = try height(analysis(strengths: []))
        let with = try height(analysis(strengths: ["Die Farben sind ruhig.", "Der Schnitt passt zum Anlass."]))
        XCTAssertGreaterThan(with, without + 40, "Überschrift und zwei Sätze brauchen Platz")
        XCTAssertEqual(try height(analysis(strengths: ["Süß."], rated: false)), try height(analysis(strengths: [], rated: false)),
                       accuracy: 1, "ohne Bewertung (Kinder) steht nichts davon da")
    }

    func testMergingHappensOnlyAfterTheButton() throws {
        let box = try container()
        let context = box.mainContext
        let old = garment("Blaues Hemd"), target = garment("Hellblaues Hemd")
        old.wearCount = 2
        target.wearCount = 3
        context.insert(old)
        context.insert(target)
        try context.save()
        var pressed = 0
        let view = MergeView(old: old, target: target) {
            pressed += 1
            Wardrobe.merge(old, into: target, context: context)
        }
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = UIHostingController(rootView: view.modelContainer(box))
        window.isHidden = false
        window.layoutIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.3))
        window.rootViewController = nil
        XCTAssertEqual(pressed, 0, "Öffnen und Schließen legt nichts zusammen")
        XCTAssertEqual(try context.fetch(FetchDescriptor<Garment>()).count, 2)
        // Das tut allein der Knopf.
        view.onMerge()
        XCTAssertEqual(try context.fetch(FetchDescriptor<Garment>()).map(\.name), ["Hellblaues Hemd"])
        XCTAssertEqual(target.wearCount, 5)
    }

    // MARK: N1 Eigene Kombi tragen, auch wenn sie nicht passt

    func testOwnOutfitCanBeWornInAnyWeather() throws {
        let box = try container()
        let context = box.mainContext
        let shirt = garment("T-Shirt"), coat = garment("Mantel", .outerwear, "#3A3B3F")
        coat.warmth = .warm
        for item in [shirt, coat] { context.insert(item) }
        XCTAssertEqual(OwnFit.hint([shirt.piece, coat.piece], occasion: .casual, weather: .warm)?.text, T("own.fit.weather"))
        Wardrobe.wear([shirt, coat], occasion: .casual, context: context, badges: BadgeStore(badges: [], storageKey: "stilfaden.tests.badges"))
        let worn = try XCTUnwrap(context.fetch(FetchDescriptor<WearEvent>()).first)
        let list = TodayList.make(from: [shirt.piece, coat.piece], worn: worn.garmentIDs, planned: [], own: [], occasion: .casual, weather: .warm)
        XCTAssertEqual(list.first.map { Set($0.pieces.map(\.id)) }, [shirt.uid, coat.uid], "danach steht sie auf „Heute“ vorn")
    }

    // MARK: Texte

    func testNewSentencesExistInEveryLanguage() throws {
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            for key in ["weather.ask.first", "own.fit.weather", "today.idea", "today.idea.one", "result.several.title", "result.several.body"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: nil, table: nil), key, "\(key) (\(language))")
            }
        }
    }
}

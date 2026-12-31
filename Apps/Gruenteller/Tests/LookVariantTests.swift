import CoreGraphics
import XCTest
import PhotoCore
@testable import Gruenteller

/// Neue Gestaltung der Woche (`LookVariant.bold`): der Schalter und die Schrift im Teller.
@MainActor
final class LookVariantTests: XCTestCase {
    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    func testDeleteAllResetsTheLook() throws {
        let suite = "gruen.look"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set("bold", forKey: LookVariant.storageKey)
        LookVariant.reset(defaults)
        XCTAssertNil(defaults.object(forKey: LookVariant.storageKey))
    }

    // MARK: Schrift im Teller

    /// Feste Breite je Zeichen, damit das Ergebnis nicht an der Schrift des Geräts hängt.
    nonisolated private func rough(_ text: String, _ size: CGFloat, _ isBold: Bool) -> CGFloat {
        CGFloat(text.count) * size * (isBold ? 0.54 : 0.5)
    }

    private func need(_ nutrient: Nutrient, _ level: Int, _ content: PlateLabelNeed.Content, language: String = "de", note: String? = nil,
                      plus: Bool = false) throws -> PlateLabelNeed {
        let key: String = level == 2 ? "light.green" : level == 1 ? "light.yellow" : "light.red"
        let name: String = try LanguageTests.text("nut.\(nutrient.rawValue)", language)
        let word: String = try LanguageTests.text(key, language)
        return PlateLabelNeed(nutrient: nutrient, level: level, content: content, name: name, word: word, note: note, hasPlus: plus)
    }

    /// Wie im Entwurf: Jod leer, Calcium etwas, B12 als Fläschchen, der Rest mit Fotos.
    private func usual(_ language: String) throws -> [PlateLabelNeed] {
        [try need(.protein, 2, .food, language: language), try need(.b12, 2, .single, language: language),
         try need(.iodine, 0, .empty, language: language, plus: true), try need(.calcium, 1, .food, language: language),
         try need(.omega3, 2, .food, language: language), try need(.iron, 2, .food, language: language)]
    }

    /// Sonderzustand: vier Plätze frei.
    private func fourOpen(_ language: String) throws -> [PlateLabelNeed] {
        [try need(.protein, 0, .empty, language: language), try need(.b12, 2, .single, language: language),
         try need(.iodine, 0, .empty, language: language, plus: true), try need(.calcium, 0, .empty, language: language),
         try need(.omega3, 2, .food, language: language), try need(.iron, 0, .empty, language: language)]
    }

    private func check(_ labels: [Nutrient: PlateLabel], radius: CGFloat, hasBowl: Bool, _ name: String) {
        XCTAssertEqual(labels.count, 6, name)
        let well: CGFloat = radius * PlateLabels.wellShare
        let bowl = PlateLabels.bowl(radius: radius)
        for (index, nutrient) in Nutrient.plateOrder.enumerated() {
            guard let label = labels[nutrient] else { continue }
            XCTAssertGreaterThanOrEqual(label.wordSize, 12, name)
            for corner in PlateLabels.corners(label.box) where label.isBadge {
                XCTAssertLessThanOrEqual(hypot(corner.x, corner.y), radius, "\(name): Schild \(nutrient) ragt über den Teller")
            }
            for row in label.rows where !label.isBadge {
                XCTAssertTrue(PlateLabels.corners(row).allSatisfy { PlateLabels.isInField($0, index: index, well: well) }, "\(name): \(nutrient)")
                if hasBowl { XCTAssertGreaterThan(PlateLabels.distance(row, bowl.center), bowl.radius + 7, "\(name): \(nutrient) am Schälchen") }
            }
            for other in Nutrient.plateOrder where other != nutrient {
                for row in labels[other]?.rows ?? [] {
                    XCTAssertFalse(label.rows.contains { $0.intersects(row) }, "\(name): \(nutrient) und \(other)")
                }
            }
        }
    }

    /// Air (171 bis 178) und SE (134): Deutsch, Englisch und Niederländisch stehen im Teller.
    func testLabelsStandInsideThePlate() throws {
        for radius in [CGFloat(134), 150, 170, 178] {
            for language in ["de", "en", "nl"] {
                for needs in [try usual(language), try fourOpen(language)] {
                    let found = PlateLabels.plan(needs, radius: radius, hasBowl: true, measure: rough)
                    let labels = try XCTUnwrap(found, "\(language) \(radius)")
                    check(labels, radius: radius, hasBowl: true, "\(language) \(radius)")
                }
            }
        }
    }

    /// Schilder nur über Essen; leere und ruhige Felder tragen freie Schrift.
    func testBadgesOnlyOverFood() throws {
        let labels = try XCTUnwrap(PlateLabels.plan(try usual("de"), radius: 178, hasBowl: true, measure: rough))
        for nutrient in [Nutrient.protein, .iron, .omega3] { XCTAssertEqual(labels[nutrient]?.isBadge, true) }
        for nutrient in [Nutrient.b12, .iodine, .calcium] { XCTAssertEqual(labels[nutrient]?.isBadge, false) }
        XCTAssertEqual(labels[.iodine]?.plus, .above)
        // Das Schild liegt zum größeren Teil am Rand, nicht mitten auf dem Essen.
        let protein: CGRect = try XCTUnwrap(labels[.protein]?.box)
        XCTAssertGreaterThan(-protein.midY, 178 * PlateLabels.wellShare)
    }

    /// Ob es passt oder nicht: Was im Teller steht, stößt in keiner Sprache an.
    func testNoLanguageOverlaps() throws {
        for language in LanguageTests.all {
            for radius in stride(from: CGFloat(110), through: 180, by: 10) {
                for needs in [try usual(language), try fourOpen(language)] {
                    for hasBowl in [true, false] {
                        guard let labels = PlateLabels.plan(needs, radius: radius, hasBowl: hasBowl, measure: SetPlate.measure) else { continue }
                        check(labels, radius: radius, hasBowl: hasBowl, "\(language) \(radius)")
                    }
                }
            }
        }
        var long = try usual("de")
        long[2].word = "noch sehr viel freier Platz im Feld"
        XCTAssertNil(PlateLabels.plan(long, radius: 178, hasBowl: true, measure: rough), "zu lang: Namen nach außen")
    }

    /// Ist auch der größte leere Platz schon halb gefüllt, steht das kleine Pluszeichen am Namen.
    func testPlusOverFoodStaysSmall() throws {
        var needs = try usual("de")
        needs[2] = try need(.iodine, 2, .single)
        needs[3] = try need(.calcium, 1, .food, plus: true)
        let labels = try XCTUnwrap(PlateLabels.plan(needs, radius: 170, hasBowl: false, measure: rough))
        XCTAssertEqual(labels[.calcium]?.plus, .beside)
        check(labels, radius: 170, hasBowl: false, "Calcium etwas")
    }

    /// Der Teller ist ganz im Bild, das Schälchen ragt höchstens in den Seitenrand.
    func testPlateAndBowlStayOnThePage() {
        let pages: [(CGFloat, CGFloat)] = [(380, 671), (362, 644), (335, 508), (335, 589), (280, 508)]
        for (width, viewport) in pages {
            let radius = PlateLabels.radius(width: width, viewport: viewport)
            let left: CGFloat = max((width - radius * 2.207) / 2, 0)
            XCTAssertLessThanOrEqual(left + radius * 2, width)
            XCTAssertLessThanOrEqual(left + radius + PlateLabels.bowlImage(radius: radius).maxX, width + 15)
            XCTAssertLessThanOrEqual(radius * 2.14 + 232, viewport + 14, "Vorschlag und Ergänzung im ersten Bild")
        }
        XCTAssertGreaterThan(PlateLabels.radius(width: 380, viewport: 0), 100)
    }

    /// Das Schälchen bleibt samt Löffel in der Breite und Höhe des Tellers und ist deutlich kleiner als er.
    func testBowlStaysWithinThePlate() {
        for radius in [CGFloat(110), 130, 150, 178] {
            let image: CGRect = PlateLabels.bowlImage(radius: radius)
            XCTAssertLessThanOrEqual(image.maxX, radius)
            XCTAssertLessThanOrEqual(image.maxY, radius)
            XCTAssertLessThan(image.width, radius * 0.45)
        }
    }

    /// Größere Schrift als bisher: auf dem kleinen iPhone Namen mit 14 Punkten, sonst mit 15.
    func testNamesAreLargeEnough() throws {
        for language in ["de", "en", "nl"] {
            for needs in [try usual(language), try fourOpen(language)] {
                let small = try XCTUnwrap(PlateLabels.plan(needs, radius: 134, hasBowl: true, measure: rough), language)
                let large = try XCTUnwrap(PlateLabels.plan(needs, radius: 178, hasBowl: true, measure: rough), language)
                XCTAssertTrue(small.values.allSatisfy { $0.nameSize >= 14 }, language)
                XCTAssertTrue(large.values.allSatisfy { $0.nameSize >= 15 }, language)
                XCTAssertEqual(Set(small.values.map(\.nameSize)).count, 1, "alle Namen gleich groß")
            }
        }
    }

    // MARK: Leere Seiten

    /// Jeder Name sitzt in jeder Sprache ganz auf dem Beispielteller und berührt keinen anderen.
    func testExampleNamesSitOnTheirFields() throws {
        for language in LanguageTests.all {
            for radius in [CGFloat(104), 110, 118, 160, 170] {
                var boxes: [CGRect] = []
                for (index, nutrient) in Nutrient.plateOrder.enumerated() {
                    let name: String = try LanguageTests.text("nut.\(nutrient.rawValue)", language)
                    let box = try XCTUnwrap(ExamplePlate.tag(name, index: index, radius: radius), "\(language) \(name)")
                    XCTAssertTrue(PlateLabels.corners(box).allSatisfy { hypot($0.x, $0.y) <= radius }, "\(language) \(name)")
                    XCTAssertFalse(boxes.contains { $0.intersects(box) }, "\(language) \(name)")
                    // Das Schild steht in der Richtung seines Felds.
                    let angle: CGFloat = CGFloat(index) * .pi / 3
                    let along: CGFloat = box.midX * sin(angle) - box.midY * cos(angle)
                    XCTAssertEqual(along, hypot(box.midX, box.midY), accuracy: 0.01)
                    boxes.append(box)
                }
            }
        }
    }

    func testExamplePlateFitsAboveTheButton() {
        for page in [CGSize(width: 375, height: 493), CGSize(width: 420, height: 671), CGSize(width: 320, height: 644)] {
            let radius: CGFloat = WeekView.exampleRadius(page)
            XCTAssertLessThanOrEqual(radius * 2 + 252, page.height)
            XCTAssertLessThanOrEqual(radius * 2, page.width - 40)
            XCTAssertGreaterThanOrEqual(radius, 110)
        }
        XCTAssertGreaterThan(WeekView.exampleRadius(.zero), 100)
    }
}

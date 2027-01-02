import CoreGraphics
import UIKit
import XCTest
import PhotoCore
@testable import Gruenteller

/// Neue Gestaltung der Woche (`LookVariant.bold`): der Schalter und die Namen neben dem Teller.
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

    // MARK: Namen neben dem Teller

    /// Feste Breite je Zeichen, damit das Ergebnis nicht an der Schrift des Geräts hängt.
    nonisolated private func rough(_ text: String, _ size: CGFloat, _ isBold: Bool) -> CGFloat {
        CGFloat(text.count) * size * (isBold ? 0.54 : 0.5)
    }

    private func need(_ nutrient: Nutrient, _ level: Int, _ language: String, plus: Bool = false) throws -> PlateLabelNeed {
        let key: String = level == 2 ? "light.green" : level == 1 ? "light.yellow" : "light.red"
        let name: String = try LanguageTests.text("nut.\(nutrient.rawValue)", language)
        let word: String = try LanguageTests.text(key, language)
        return PlateLabelNeed(nutrient: nutrient, level: level, name: name, word: word, hasPlus: plus)
    }

    private func needs(_ levels: [Int], _ language: String, plus: Nutrient? = .iodine) throws -> [PlateLabelNeed] {
        try zip(Nutrient.plateOrder, levels).map { try need($0, $1, language, plus: $0 == plus) }
    }

    /// Reihenfolge Protein, B12, Jod, Calcium, Omega-3, Eisen. Wie im Entwurf: Jod leer, Calcium etwas.
    private func usual(_ language: String) throws -> [PlateLabelNeed] { try needs([2, 2, 0, 1, 2, 2], language) }
    /// Sonderzustand: vier Plätze frei.
    private func fourOpen(_ language: String) throws -> [PlateLabelNeed] { try needs([0, 2, 0, 0, 2, 0], language) }

    /// Freie halbe Breite wie in `WeekView`: am kleinen iPhone 167,5, sonst mindestens etwas mehr als der Teller.
    private func half(_ radius: CGFloat) -> CGFloat { radius < 140 ? 167.5 : max(181, radius + 8) }

    private func check(_ needs: [PlateLabelNeed], radius: CGFloat, _ name: String, measure: (String, CGFloat, Bool) -> CGFloat) throws {
        let half: CGFloat = self.half(radius)
        let labels = try XCTUnwrap(PlateLabels.plan(needs, radius: radius, half: half, measure: measure), name)
        XCTAssertEqual(labels.count, 6, name)
        XCTAssertEqual(Set(labels.values.map(\.nameSize)).count, 1, "\(name): alle Namen gleich groß")
        let well: CGFloat = radius * PlateLabels.wellShare
        var boxes: [CGRect] = []
        for (index, need) in needs.enumerated() {
            let label = try XCTUnwrap(labels[need.nutrient], name)
            let spot = "\(name): \(need.nutrient)"
            XCTAssertGreaterThanOrEqual(label.nameSize, 14, spot)
            XCTAssertGreaterThanOrEqual(label.wordSize, 13, spot)
            // „gut“ und „etwas“ stehen immer am Namen, „noch Platz“ am Namen oder im Feld.
            if need.level > 0 { XCTAssertTrue(label.hasWord, spot) }
            if need.level == 0 { XCTAssertTrue(label.hasWord || label.note?.lines.isEmpty == false, spot) }
            if label.hasWord { XCTAssertEqual(label.lines.joined(separator: " "), need.word, spot) }
            // Jeder Name steht neben dem Teller, auf der Seite seines Felds, im Bild und berührt keinen anderen.
            let box: CGRect = label.box
            let near = CGPoint(x: min(max(0, box.minX), box.maxX), y: min(max(0, box.minY), box.maxY))
            XCTAssertGreaterThan(hypot(near.x, near.y), radius, spot)
            XCTAssertTrue(box.minX >= -half - 0.1 && box.maxX <= half + 0.1, spot)
            XCTAssertTrue(box.minY >= -radius - PlateLabels.band - 0.1 && box.maxY <= radius + PlateLabels.band + 0.1, spot)
            let angle: CGFloat = CGFloat(index) * .pi / 3
            XCTAssertGreaterThan(box.midX * sin(angle) - box.midY * cos(angle), 0, spot)
            XCTAssertFalse(boxes.contains { $0.intersects(box) }, spot)
            boxes.append(box)
            guard let note = label.note else { continue }
            XCTAssertEqual(note.lines.joined(separator: " "), label.hasWord ? "" : need.word, spot)
            XCTAssertEqual(note.plus != nil, need.hasPlus, spot)
            for row in note.rows {
                XCTAssertTrue(PlateLabels.corners(row).allSatisfy { PlateLabels.isInField($0, index: index, well: well) }, spot)
                if let plus = note.plus { XCTAssertFalse(plus.intersects(row), "\(spot): Plus und Wort") }
            }
            if let plus = note.plus { XCTAssertGreaterThanOrEqual(plus.width, 18, spot) }
        }
    }

    /// Mit der echten Schrift: alle Sprachen, vom kleinsten bis zum größten Teller, auch wenn alles „etwas“ heißt.
    func testNamesFitBesideThePlateInEveryLanguage() throws {
        for language in LanguageTests.all {
            for radius in stride(from: PlateLabels.smallest, through: 200, by: 10) {
                let name = "\(language) \(radius)"
                try check(try usual(language), radius: radius, name, measure: SetPlate.advance)
                try check(try fourOpen(language), radius: radius, name + " vier frei", measure: SetPlate.advance)
                try check(try needs([1, 1, 1, 1, 1, 1], language, plus: .calcium), radius: radius, name + " etwas", measure: SetPlate.advance)
            }
        }
    }

    /// Auf dem großen iPhone stehen Namen und Stand groß da, auch „noch Platz“ in einer Zeile.
    func testGermanNamesAreLarge() throws {
        let labels = try XCTUnwrap(PlateLabels.plan(try usual("de"), radius: 175, half: 190, measure: SetPlate.advance))
        for label in labels.values {
            XCTAssertGreaterThanOrEqual(label.nameSize, 16)
            XCTAssertGreaterThanOrEqual(label.wordSize, 15)
            XCTAssertEqual(label.lines.count, 1)
        }
        let iron = try XCTUnwrap(labels[.iron]), b12 = try XCTUnwrap(labels[.b12])
        XCTAssertEqual(iron.name.minY, b12.name.minY, accuracy: 0.01, "links und rechts auf gleicher Höhe")
    }

    /// Zum Pluszeichen gehört immer das Wort: am Namen oder darunter im Feld.
    func testPlusAlwaysHasItsWord() throws {
        for language in LanguageTests.all {
            let labels = try XCTUnwrap(PlateLabels.plan(try usual(language), radius: 175, half: 190, measure: SetPlate.advance), language)
            let iodine = try XCTUnwrap(labels[.iodine], language)
            let plus: CGRect = try XCTUnwrap(iodine.note?.plus, language)
            XCTAssertTrue(iodine.hasWord || iodine.note?.rows.allSatisfy { $0.minY >= plus.maxY } == true, language)
            XCTAssertNil(labels[.calcium]?.note, "„etwas“ steht am Namen")
        }
    }

    /// Jede Stufe hat ein eigenes Zeichen, das auch ohne Farbe zu unterscheiden ist.
    func testEveryLevelHasItsOwnSign() {
        let fields: [PlateField] = [.empty, PlateField(level: 1), PlateField(level: 2), PlateField(level: 0, isUnclear: true)]
        let symbols: [String] = fields.map { LevelSign.symbol($0) }
        XCTAssertEqual(Set(symbols).count, 4)
        for symbol in symbols { XCTAssertNotNil(UIImage(systemName: symbol), symbol) }
    }

    /// Vor der ersten Mahlzeit trägt der Teller nur Namen; passt ein Wort gar nicht, gibt es keine Beschriftung, sondern die Liste.
    func testNewPlateHasOnlyNamesAndTooLongFallsBack() throws {
        var bare = try usual("de")
        for index in bare.indices {
            bare[index].level = 0
            bare[index].word = ""
            bare[index].hasPlus = false
        }
        let labels = try XCTUnwrap(PlateLabels.plan(bare, radius: 150, half: 181, measure: rough))
        XCTAssertTrue(labels.values.allSatisfy { $0.note == nil && !$0.hasWord })
        var long = try usual("de")
        long[3].word = "schon ein ganz kleines bisschen davon, aber noch lange nicht genug für die ganze Woche mit allen Tagen"
        XCTAssertNil(PlateLabels.plan(long, radius: 175, half: 190, measure: rough))
    }

    func testWordsAreSplitEvenly() {
        XCTAssertEqual(PlateLabels.splits("noch Platz"), [["noch Platz"], ["noch", "Platz"]])
        XCTAssertEqual(PlateLabels.splits("encore de la place")[1], ["encore de", "la place"])
        XCTAssertTrue(PlateLabels.splits("").isEmpty)
    }

    /// Vorschlag und Ergänzungen (auch mit laufender Wochendosis) enden 10 Punkte über dem Knopf, der Teller ist ganz im Bild.
    func testRowsEndAboveTheButton() {
        // Breite und Höhe der Seite, gemessene Überschrift, gemessene Zeilen.
        let pages: [(CGSize, CGFloat, CGFloat, Bool)] = [
            (CGSize(width: 420, height: 671), 63, 143, false), (CGSize(width: 402, height: 633), 63, 143, false),
            (CGSize(width: 420, height: 671), 90, 143, false), (CGSize(width: 375, height: 508), 34, 127, true),
            (CGSize(width: 375, height: 493), 34, 135, true)
        ]
        for (page, head, rows, isLow) in pages {
            let radius: CGFloat = PlateLabels.radius(page: page, head: head, rows: rows, isLow: isLow, margin: 20)
            let slack: CGFloat = PlateLabels.slack(page: page, head: head, rows: rows, radius: radius, isLow: isLow)
            XCTAssertLessThanOrEqual(radius * 2, page.width - 40)
            XCTAssertGreaterThanOrEqual(radius, PlateLabels.smallest)
            XCTAssertLessThanOrEqual(head + rows + PlateLabels.fixed(isLow: isLow) + radius * 2.06 + slack, page.height, "\(page)")
        }
        XCTAssertEqual(PlateLabels.radius(page: .zero, head: 0, rows: 0, isLow: false, margin: 20), 150, "noch nicht gemessen")
    }

    /// Die Menge Jod je Gramm steht nicht mehr in der Woche, aber im Blatt zu Jod; „sparsam“ steht an beiden Stellen.
    func testSaltAmountStaysInTheIodineSheet() throws {
        let salt = try XCTUnwrap(GapFoods.foods(for: .iodine).first { $0.id == "iodsalt" })
        XCTAssertTrue(salt.shortDetail.contains("20 µg"))
        for language in LanguageTests.all {
            XCTAssertTrue(try LanguageTests.text("food.iodsalt.d", language).contains("20 µg"), language)
            XCTAssertFalse(try LanguageTests.text("food.iodsalt.week", language).contains("µg"), language)
        }
        XCTAssertTrue(try LanguageTests.text("food.iodsalt.week", "de").contains("sparsam salzen"))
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

import CoreGraphics
import XCTest
import PhotoCore
@testable import Gruenteller

/// Neue Gestaltung der Woche (`LookVariant.bold`): der Schalter und die Namen auf dem Tellerrand.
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

    // MARK: Namen auf dem Tellerrand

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

    private func degrees(_ angle: CGFloat) -> CGFloat { angle * 180 / .pi }

    private func check(_ needs: [PlateLabelNeed], radius: CGFloat, _ name: String, measure: (String, CGFloat, Bool) -> CGFloat) throws {
        let labels = try XCTUnwrap(PlateLabels.plan(needs, radius: radius, measure: measure), name)
        XCTAssertEqual(labels.count, 6, name)
        XCTAssertEqual(Set(labels.values.map(\.nameSize)).count, 1, "\(name): alle Namen gleich groß")
        let well: CGFloat = radius * PlateLabels.wellShare
        for (index, need) in needs.enumerated() {
            let label = try XCTUnwrap(labels[need.nutrient], name)
            let spot = "\(name): \(need.nutrient)"
            XCTAssertGreaterThanOrEqual(label.wordSize, 12, spot)
            // „gut“ und „etwas“ stehen immer am Rand, bei „noch Platz“ steht das Wort am Rand oder im Feld.
            if need.level > 0 { XCTAssertTrue(label.hasWordOnRim, spot) }
            if need.level == 0 { XCTAssertTrue(label.hasWordOnRim || label.note != nil, spot) }
            let shown: String = label.glyphs.map(\.text).joined()
            let wanted: String = need.name + (label.hasWordOnRim ? need.word : "")
            XCTAssertEqual(shown, wanted.replacingOccurrences(of: " ", with: ""), spot)
            for glyph in label.glyphs {
                // Nichts steht auf dem Kopf oder senkrecht, und jedes Zeichen bleibt über seinem Feld.
                XCTAssertLessThan(abs(degrees(glyph.turn)), 86, spot)
                var away: CGFloat = abs(degrees(glyph.angle) - CGFloat(index) * 60)
                away = min(away, abs(away - 360))
                XCTAssertLessThan(away, 29, spot)
            }
            guard let note = label.note else { continue }
            XCTAssertEqual(note.lines.joined(separator: " "), need.word, spot)
            XCTAssertEqual(note.plus != nil, need.hasPlus, spot)
            for row in note.rows {
                XCTAssertTrue(PlateLabels.corners(row).allSatisfy { PlateLabels.isInField($0, index: index, well: well) }, spot)
                if let plus = note.plus { XCTAssertFalse(plus.intersects(row), "\(spot): Plus und Wort") }
            }
            if let plus = note.plus { XCTAssertGreaterThanOrEqual(plus.width, 18, spot) }
        }
    }

    /// Mit der echten Schrift: alle Sprachen, vom kleinsten bis zum größten Teller, auch wenn alles „etwas“ heißt.
    func testNamesFitOnTheRimInEveryLanguage() throws {
        for language in LanguageTests.all {
            for radius in stride(from: PlateLabels.smallest, through: 200, by: 10) {
                let name = "\(language) \(radius)"
                try check(try usual(language), radius: radius, name, measure: SetPlate.advance)
                try check(try fourOpen(language), radius: radius, name + " vier frei", measure: SetPlate.advance)
                try check(try needs([1, 1, 1, 1, 1, 1], language, plus: .calcium), radius: radius, name + " etwas", measure: SetPlate.advance)
            }
        }
    }

    /// Auf dem großen iPhone stehen die deutschen Namen groß und höchstens mäßig gedreht.
    func testGermanNamesAreLargeAndCalm() throws {
        let labels = try XCTUnwrap(PlateLabels.plan(try usual("de"), radius: 190, measure: SetPlate.advance))
        for label in labels.values {
            XCTAssertGreaterThanOrEqual(label.nameSize, 15)
            XCTAssertTrue(label.glyphs.allSatisfy { abs(degrees($0.turn)) < 72 })
        }
        for nutrient in [Nutrient.protein, .calcium] {
            XCTAssertTrue(labels[nutrient]?.glyphs.allSatisfy { abs(degrees($0.turn)) < 28 } ?? false)
        }
    }

    /// Unter dem Pluszeichen steht „noch Platz“, auch wenn es schon auf dem Rand steht.
    func testPlusAlwaysHasItsWord() throws {
        for language in LanguageTests.all {
            let labels = try XCTUnwrap(PlateLabels.plan(try usual(language), radius: 190, measure: SetPlate.advance), language)
            let note = try XCTUnwrap(labels[.iodine]?.note, language)
            let plus: CGRect = try XCTUnwrap(note.plus, language)
            XCTAssertTrue(note.rows.allSatisfy { $0.minY >= plus.maxY }, language)
            XCTAssertNil(labels[.calcium]?.note, "„etwas“ steht am Rand")
        }
    }

    /// Unten läuft die Schrift von links nach rechts und steht aufrecht.
    func testLowerNamesReadFromLeftToRight() throws {
        let labels = try XCTUnwrap(PlateLabels.plan(try usual("de"), radius: 170, measure: rough))
        for nutrient in Nutrient.plateOrder {
            let places: [CGFloat] = (labels[nutrient]?.glyphs ?? []).map { sin($0.angle) }
            XCTAssertFalse(places.isEmpty)
            XCTAssertEqual(places, places.sorted(), "\(nutrient)")
        }
    }

    /// Der Beispielteller trägt nur Namen; passt ein Wort gar nicht, gibt es keine Beschriftung, sondern die Liste.
    func testExampleHasOnlyNamesAndTooLongFallsBack() throws {
        var bare = try usual("de")
        for index in bare.indices {
            bare[index].word = ""
            bare[index].hasPlus = false
        }
        let labels = try XCTUnwrap(PlateLabels.plan(bare, radius: 150, measure: rough))
        XCTAssertTrue(labels.values.allSatisfy { $0.note == nil && $0.glyphs.allSatisfy(\.isName) })
        var long = try usual("de")
        long[3].word = "schon ein ganz kleines bisschen davon"
        XCTAssertNil(PlateLabels.plan(long, radius: 190, measure: rough))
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

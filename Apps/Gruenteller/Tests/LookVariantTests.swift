import CoreGraphics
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

    private func needs(_ levels: [Int], _ language: String) throws -> [PlateLabelNeed] {
        let keys: [String] = ["light.red", "light.yellow", "light.green", "light.unclear"]
        return try zip(Nutrient.plateOrder, levels).map { nutrient, level in
            let name: String = try LanguageTests.text("nut.\(nutrient.rawValue)", language)
            let word: String = try LanguageTests.text(keys[level], language)
            return PlateLabelNeed(nutrient: nutrient, name: name, word: word)
        }
    }

    /// Reihenfolge Protein, B12, Jod, Calcium, Omega-3, Eisen; 3 = unklar. Üblich, vier frei, alles etwas, alles frei, Jod unklar.
    private let states: [[Int]] = [[2, 2, 0, 1, 2, 2], [0, 2, 0, 0, 2, 0], [1, 1, 1, 1, 1, 1], [0, 0, 0, 0, 0, 0], [2, 2, 3, 2, 2, 2]]

    private func check(_ needs: [PlateLabelNeed], radius: CGFloat, half: CGFloat, _ name: String) throws {
        let labels = try XCTUnwrap(PlateLabels.plan(needs, radius: radius, half: half, measure: SetPlate.measure), name)
        XCTAssertEqual(labels.count, 6, name)
        XCTAssertEqual(Set(labels.values.map(\.nameSize)).count, 1, "\(name): alle Namen gleich groß")
        var boxes: [CGRect] = []
        for (index, need) in needs.enumerated() {
            let label = try XCTUnwrap(labels[need.nutrient], name)
            let spot = "\(name): \(need.nutrient)"
            XCTAssertEqual(label.name, need.name, spot)
            XCTAssertEqual(label.lines.joined(separator: " "), need.word, "\(spot): die Stufe steht immer dabei")
            XCTAssertGreaterThanOrEqual(label.wordSize, 12, spot)
            let box: CGRect = label.box
            XCTAssertLessThanOrEqual(max(abs(box.minX), abs(box.maxX)), half + 0.5, "\(spot): ganz auf der Seite")
            XCTAssertLessThanOrEqual(max(abs(box.minY), abs(box.maxY)), radius + PlateLabels.cap + 0.5, "\(spot): nicht in Überschrift oder Satz")
            // Der nächste Punkt der Schrift liegt außerhalb des Tellers.
            let nearX: CGFloat = box.minX > 0 ? box.minX : box.maxX < 0 ? -box.maxX : 0
            let nearY: CGFloat = box.minY > 0 ? box.minY : box.maxY < 0 ? -box.maxY : 0
            XCTAssertGreaterThanOrEqual(hypot(nearX, nearY), radius + PlateLabels.air - 0.5, "\(spot): nicht auf dem Teller")
            // Dieser Punkt liegt am eigenen Stück: Mitte alle 60 Grad, halbe Breite 30 Grad.
            let x: CGFloat = box.midX == 0 || label.side == .middle ? 0 : box.midX > 0 ? nearX : -nearX
            let y: CGFloat = box.midY > 0 ? nearY : -nearY
            let middle: CGFloat = CGFloat(index) * .pi / 3
            let along: CGFloat = (x * sin(middle) - y * cos(middle)) / max(hypot(x, y), 1)
            XCTAssertGreaterThanOrEqual(along, cos(30.5 * .pi / 180), "\(spot): neben dem eigenen Stück")
            XCTAssertFalse(boxes.contains { $0.intersects(box) }, "\(spot): überschneidet sich")
            boxes.append(box)
        }
    }

    /// Mit der echten Schrift: alle Sprachen und Stände, vom iPhone SE (halbe Breite 167) bis zum größten iPhone.
    func testNamesStandBesideTheirFieldInEveryLanguage() throws {
        for language in LanguageTests.all {
            for half in [CGFloat(167.5), 176.5, 181, 190, 200] {
                for radius in [PlateLabels.smallest, 106, 120, (half * 0.84).rounded(.down)] {
                    for state in states {
                        try check(try needs(state, language), radius: radius, half: half, "\(language) \(half) \(radius) \(state)")
                    }
                }
            }
        }
    }

    /// Auf üblichen iPhones stehen die deutschen Namen in voller Größe.
    func testGermanNamesAreLarge() throws {
        for (radius, half) in [(CGFloat(106), CGFloat(167.5)), (152, 181), (168, 200)] {
            let labels = try XCTUnwrap(PlateLabels.plan(try needs(states[0], "de"), radius: radius, half: half, measure: SetPlate.measure))
            XCTAssertTrue(labels.values.allSatisfy { $0.nameSize == 16 }, "\(radius)")
            XCTAssertEqual(labels[.iodine]?.side, .right)
            XCTAssertEqual(labels[.iron]?.side, .left)
            XCTAssertEqual(labels[.calcium]?.side, .middle)
        }
    }

    /// Der Beispielteller trägt nur Namen; passt ein Wort gar nicht, gibt es keine Beschriftung, sondern die Liste.
    func testExampleHasOnlyNamesAndTooLongFallsBack() throws {
        var bare = try needs(states[0], "de")
        for index in bare.indices { bare[index].word = "" }
        let labels = try XCTUnwrap(PlateLabels.plan(bare, radius: 150, half: 181, measure: SetPlate.measure))
        XCTAssertTrue(labels.values.allSatisfy { $0.lines.isEmpty })
        var long = try needs(states[0], "de")
        long[3].word = "schon ein ganz kleines bisschen davon, aber noch lange nicht genug"
        XCTAssertNil(PlateLabels.plan(long, radius: 150, half: 181, measure: SetPlate.measure))
    }

    /// „Etwas“ ist halb so hoch wie „gut“, und die Zielkante liegt am äußeren Rand des Felds.
    func testFillRuleIsTheSameForEveryField() {
        let side: CGFloat = 200
        let rect = CGRect(x: 0, y: 0, width: side, height: side)
        XCTAssertEqual(PlateLabels.partReach, 0.5)
        for index in 0..<6 {
            let edge: CGRect = PlateGoal(index: index).path(in: rect).boundingRect
            XCTAssertFalse(edge.isEmpty, "Feld \(index)")
            let out: CGSize = PlateWedge.place(PlateWedge.angle(index), side * 0.35)
            let point = CGPoint(x: side / 2 + out.width, y: side / 2 + out.height)
            XCTAssertTrue(PlateWedge(index: index).path(in: rect).contains(point), "voll, Feld \(index)")
            XCTAssertFalse(PlateWedge(index: index, reach: PlateLabels.partReach).path(in: rect).contains(point), "etwas, Feld \(index)")
        }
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
            (CGSize(width: 440, height: 720), 63, 129, false), (CGSize(width: 402, height: 633), 63, 129, false),
            (CGSize(width: 420, height: 671), 90, 143, false), (CGSize(width: 375, height: 508), 54, 113, true),
            // iPhone SE mit Wochendosis und mit zweizeiliger Überschrift.
            (CGSize(width: 375, height: 493), 54, 121, true), (CGSize(width: 375, height: 493), 76, 113, true)
        ]
        for (page, head, rows, isLow) in pages {
            let radius: CGFloat = PlateLabels.radius(page: page, head: head, rows: rows, isLow: isLow, margin: 20)
            let slack: CGFloat = PlateLabels.slack(page: page, head: head, rows: rows, radius: radius, isLow: isLow)
            XCTAssertLessThanOrEqual(radius * 2, page.width - 40)
            XCTAssertGreaterThanOrEqual(radius, PlateLabels.smallest)
            XCTAssertLessThanOrEqual(head + rows + PlateLabels.fixed(isLow: isLow) + radius * 2 + slack, page.height, "\(page)")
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
        XCTAssertGreaterThan(PlateLabels.top(isLow: true), PlateLabels.top(isLow: false), "kleines iPhone: Luft unter der Uhr")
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

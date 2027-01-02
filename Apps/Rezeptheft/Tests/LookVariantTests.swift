import SwiftUI
import UIKit
import XCTest
import PhotoCore
@testable import Rezeptheft

/// Neue Gestaltung der Startseite (`LookVariant.bold`): Schalter, fehlende Zutaten, wofür der Einkauf ist, Maße.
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
        let suite = "rezeptheft.look"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set("bold", forKey: LookVariant.storageKey)
        AppReset.clearDefaults(defaults, inbox: SharedInbox(defaults: defaults))
        XCTAssertNil(defaults.object(forKey: LookVariant.storageKey))
    }

    // MARK: Was fehlt

    private let risotto = ["320 g Risottoreis", "1 Zwiebel, fein gewürfelt", "2 Zitronen, Saft und Schale", "1 l Gemüsebrühe, heiß",
                           "120 ml Weißwein", "60 g Parmesan, gerieben", "40 g Butter"]
    private let shakshuka = ["4 Eier", "400 g Tomaten aus der Dose", "2 Zwiebeln", "etwas Feta nach Geschmack"]

    private func lines(_ texts: [String]) -> [IngredientLine] { texts.map(IngredientParser.parse) }

    /// Beide Gerichte auf der Liste; `bought`: Namen, die schon ganz besorgt sind, `half`: Name mit einer kleineren Menge.
    private func rows(bought: Set<String>, half: [String: Double] = [:]) -> [ShoppingProgress.Row] {
        var items: [ShoppingMerger.Item] = []
        for line in lines(risotto) { items.append(ShoppingMerger.Item(line: line, recipe: "Risotto")) }
        for line in lines(shakshuka) { items.append(ShoppingMerger.Item(line: line, recipe: "Shakshuka")) }
        let merged = ShoppingMerger.merge(items)
        var checks: [ShoppingProgress.Check] = []
        for line in merged {
            if let amount = half[line.name] {
                checks.append(ShoppingProgress.Check(key: line.id, quantity: amount, unit: line.unit))
            } else if bought.contains(line.name) {
                checks.append(ShoppingProgress.Check(key: line.id, quantity: line.quantity, unit: line.unit))
            }
        }
        return ShoppingProgress.rows(merged, checks: checks)
    }

    func testGapsPointToTheIngredientsOfTheRecipe() {
        let list = rows(bought: ["Risottoreis", "Weißwein", "Butter"], half: ["Zwiebeln": 1])
        let gaps = Luecken.finde(lines(risotto), rows: list, recipe: "Risotto")
        XCTAssertEqual(gaps.map(\.zutat), [2, 3, 5], "Zitronen, Brühe, Parmesan; die eine Zwiebel reicht heute")
        XCTAssertEqual(gaps.count, ShoppingProgress.missing(list, for: "Risotto"))
        XCTAssertEqual(gaps.map(\.teil), [false, false, false])
        let later = Luecken.finde(lines(shakshuka), rows: list, recipe: "Shakshuka", before: ["Risotto"])
        XCTAssertEqual(later.map(\.zutat), [0, 1, 2, 3])
        XCTAssertEqual(later.map(\.teil), [false, false, true, false], "eine von drei Zwiebeln ist da")
        XCTAssertTrue(Luecken.finde(lines(risotto), rows: [], recipe: "Risotto").isEmpty)
    }

    func testLabelsNameTheMostImportantGaps() {
        let zutaten = Zutaten.make(title: "Zitronen-Risotto", ingredients: lines(risotto), steps: [])
        let gaps = [1, 2, 3, 5].map { Luecke(zutat: $0, teil: false) }
        XCTAssertEqual(Luecken.schilder(gaps, zutaten: zutaten).map(\.zutat), [2, 3, 1])
        XCTAssertEqual(Luecken.schilder(gaps, zutaten: zutaten, hoechstens: 2).map(\.zutat), [2, 3])
        XCTAssertTrue(Luecken.schilder([Luecke(zutat: 99, teil: false)], zutaten: zutaten).isEmpty)
    }

    /// Umriss statt Farbe, aber dieselbe Anordnung.
    func testGapsBecomeOutlines() {
        let zutaten = Zutaten.make(title: "Zitronen-Risotto", ingredients: lines(risotto), steps: [])
        let open = MengenBild.mitLuecken(zutaten, fehlt: [2, 3])
        XCTAssertEqual(open.map { MengenBild.stand($0, step: 0) }, [.jetzt, .jetzt, .kommt, .kommt, .jetzt, .jetzt, .jetzt])
        XCTAssertEqual(MengenBild.plan(open), MengenBild.plan(zutaten))
    }

    private func pixels(_ order: BildAuftrag) throws -> Data {
        let made = try XCTUnwrap(MengenBildner.zeichne(order))
        let raw: CFData = try XCTUnwrap(made.image.dataProvider?.data)
        return raw as Data
    }

    func testTileDrawsGapsAndWhole() throws {
        let zutaten = Zutaten.make(title: "Shakshuka", ingredients: lines(shakshuka), steps: [])
        let whole = BildAuftrag(art: .fenster(step: nil), zutaten: zutaten, width: 46, height: 46, scale: 2)
        let open = BildAuftrag(art: .fenster(step: 0), zutaten: MengenBild.mitLuecken(zutaten, fehlt: [0, 1, 2, 3]), width: 46, height: 46, scale: 2)
        let a = try pixels(whole)
        let b = try pixels(open)
        XCTAssertNotEqual(a, b)
        // Auch wenn alles fehlt, bleibt das Gericht zu erkennen: mehr als nur der Grund.
        let empty = BildAuftrag(art: .fenster(step: nil), zutaten: [], width: 46, height: 46, scale: 2)
        let plain = try pixels(empty)
        XCTAssertGreaterThan(Set(b).count, Set(plain).count)
    }

    /// Auf der Startseite sind fehlende Zutaten weiße Stücke, nicht die dünnen Linien vom Kochen.
    func testMissingPiecesAreWhiteNotThinLines() throws {
        let zutaten = Zutaten.make(title: "Zitronen-Risotto", ingredients: lines(risotto), steps: [])
        let open = MengenBild.mitLuecken(zutaten, fehlt: Set(zutaten.indices))
        func white(_ art: BildAuftrag.Art) throws -> Int {
            let data = [UInt8](try pixels(BildAuftrag(art: art, zutaten: open, oben: 20, width: 200, height: 180, scale: 1)))
            return stride(from: 0, to: data.count - 3, by: 4).filter { data[$0] > 250 && data[$0 + 1] > 250 && data[$0 + 2] > 250 }.count
        }
        let missing = try white(.luecken), later = try white(.feld(step: 0))
        XCTAssertGreaterThan(missing, later + 1000)
        XCTAssertEqual(BildAuftrag(art: .luecken, width: 1, height: 1, scale: 1).feldStep, 0)
    }

    /// „Fehlt:“ steht auf dem Schild und passt ungekürzt. Auf dem SE stehen zwei Schilder, auf großen iPhones drei, mit Luft zueinander und zum Rand.
    @MainActor
    func testMissingLabelsSayMissingAndFit() {
        let plain = Schild(zutat: 2, menge: "1 Liter", name: "Gemüsebrühe", faktor: 0.88)
        var label = plain
        label.davor = "Ontbreekt:"
        XCTAssertGreaterThan(label.wunsch.width, plain.wunsch.width + 50)
        XCTAssertLessThan(label.wunsch.width, 300)
        let zutaten = Zutaten.make(title: "Zitronen-Risotto", ingredients: lines(risotto), steps: [])
        let open = MengenBild.mitLuecken(zutaten, fehlt: [1, 2, 3])
        XCTAssertEqual(StartMass.schilder(frei: 236 - 61), 2, "SE")
        XCTAssertEqual(StartMass.schilder(frei: 394 - 103), 3, "Air")
        for (breite, hoehe, oben) in [(375.0, 236.0, 61.0), (393.0, 394.0, 100.0), (440.0, 425.0, 103.0)] {
            let anzahl: Int = StartMass.schilder(frei: CGFloat(hoehe - oben))
            let wishes = [2, 3, 1].prefix(anzahl).map { SchildWunsch(zutat: $0, width: label.wunsch.width, height: label.wunsch.height) }
            let order = BildAuftrag(art: .luecken, zutaten: open, oben: oben, schilder: wishes, width: breite, height: hoehe, scale: 1)
            let orte: [CGPoint] = MengenBildner.schildOrte(order, plan: MengenBild.plan(open)).compactMap { $0 }
            XCTAssertEqual(orte.count, anzahl, "\(breite)")
            let w = CGFloat(label.wunsch.width), h = CGFloat(label.wunsch.height)
            let boxes: [CGRect] = orte.map { CGRect(x: $0.x - w / 2, y: $0.y - h / 2, width: w, height: h) }
            for (index, box) in boxes.enumerated() {
                XCTAssertGreaterThanOrEqual(box.minX, 19.9)
                XCTAssertLessThanOrEqual(box.maxX, CGFloat(breite) - 19.9)
                XCTAssertLessThanOrEqual(box.maxY, CGFloat(hoehe) - 17.9)
                for other in boxes.dropFirst(index + 1) {
                    XCTAssertFalse(box.insetBy(dx: -11, dy: -15).intersects(other), "\(breite)")
                }
            }
        }
    }

    // MARK: Brühe

    func testPaleBrothOnlyInPaleRiceDishes() {
        func hell(_ texts: [String]) -> Bool { MengenBild.helleBruehe(Zutaten.make(title: "", ingredients: lines(texts), steps: [])) }
        XCTAssertTrue(hell(risotto))
        XCTAssertFalse(hell(["300 g Reis", "1 l Gemüsebrühe", "400 g Tomaten"]), "Tomatenreis")
        XCTAssertFalse(hell(["200 g Linsen", "1 l Gemüsebrühe", "2 Karotten"]), "Suppe bleibt kräftig")
    }

    // MARK: Wofür

    private let friday = Luecken.Mahl(tag: "2027-01-15", recipe: "Risotto")
    private let saturday = Luecken.Mahl(tag: "2027-01-16", recipe: "Shakshuka")

    func testShoppingSaysWhatItIsFor() {
        let heute = "2027-01-15"
        let allRisotto: Set<String> = ["Risottoreis", "Zitronen", "Gemüsebrühe", "Weißwein", "Parmesan", "Butter"]
        let normal = rows(bought: allRisotto, half: ["Zwiebeln": 1])
        XCTAssertEqual(Luecken.wofuer(normal, mahle: [friday, saturday], heute: heute), .gericht("Shakshuka", tag: "2027-01-16"))
        let open = rows(bought: ["Risottoreis"], half: ["Zwiebeln": 1])
        XCTAssertEqual(Luecken.wofuer(open, mahle: [friday, saturday], heute: heute), .heuteUnd(tag: "2027-01-16"))
        let todayOnly = rows(bought: ["Eier", "Tomaten aus der Dose", "Zwiebeln", "Feta"])
        let sameDay = [friday, Luecken.Mahl(tag: heute, recipe: "Shakshuka")]
        XCTAssertEqual(Luecken.wofuer(todayOnly, mahle: sameDay, heute: heute), .heute)
        // Etwas auf der Liste gehört zu keinem kommenden Gericht: lieber nichts sagen.
        XCTAssertNil(Luecken.wofuer(open, mahle: [saturday], heute: heute))
        XCTAssertNil(Luecken.wofuer([], mahle: [friday], heute: heute))
    }

    // MARK: Nächstes Gericht unter der Woche

    @MainActor
    func testNextDishIsTheFirstPlannedDayAfterToday() {
        func day(_ n: Int, today: Bool = false, _ text: String?) -> WochenZeile.Day {
            WochenZeile.Day(id: Date(timeIntervalSince1970: Double(n) * 86_400), isToday: today,
                            entries: text.map { [WochenZeile.Entry(id: UUID(), text: $0)] } ?? [])
        }
        let week = [day(1, "Reste"), day(2, today: true, "Risotto"), day(3, nil), day(4, "Shakshuka"), day(5, "Suppe")]
        XCTAssertEqual(WochenZeile.naechstes(week)?.entries.first?.text, "Shakshuka")
        XCTAssertNil(WochenZeile.naechstes(Array(week.prefix(3))), "danach ist nichts geplant")
        XCTAssertNil(WochenZeile.naechstes([day(1, "Reste")]))
    }

    /// Der Name steht mittig unter seinem Tag und ragt nie über den Rand.
    func testNameHangsUnderItsDay() {
        for breite in [CGFloat(335), 362, 400] {
            XCTAssertEqual(StartMass.spalte(3, breite: breite), breite / 2, accuracy: 0.01)
            let links: CGFloat = StartMass.nameLinks(5, name: 70, breite: breite)
            XCTAssertEqual(links + 35, StartMass.spalte(5, breite: breite), accuracy: 0.01, "Samstag")
            for tag in 0..<7 {
                for name in [CGFloat(40), 120, 260, breite] {
                    let x: CGFloat = StartMass.nameLinks(tag, name: name, breite: breite)
                    XCTAssertGreaterThanOrEqual(x, 0)
                    XCTAssertLessThanOrEqual(x + name, breite + 0.01)
                }
            }
        }
    }

    // MARK: Schilder beim Kochen

    /// „kommt noch“ und „schon drin“: mindestens 4,5 : 1 auf dem weißen Schild, in Hell und Dunkel, und nicht kleiner als 16 Punkte.
    @MainActor
    func testStateLabelsAreEasyToRead() {
        for style in [UIUserInterfaceStyle.light, .dark] {
            let traits = UITraitCollection(userInterfaceStyle: style)
            let ink: CGFloat = luminance(UIColor(Palette.tinte).resolvedColor(with: traits))
            let ground: CGFloat = luminance(UIColor(Palette.schild).resolvedColor(with: traits))
            let contrast: CGFloat = (max(ink, ground) + 0.05) / (min(ink, ground) + 0.05)
            XCTAssertGreaterThanOrEqual(contrast, 4.5)
        }
        let label = Schild(zutat: 0, menge: "", name: "kommt noch", leise: true)
        XCTAssertGreaterThanOrEqual(label.wunsch.height, 28)
        let text = ("kommt noch" as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: 16, weight: .semibold)])
        XCTAssertGreaterThanOrEqual(label.wunsch.width, Double(text.width) + 20, "das Wort passt ungekürzt hinein")
    }

    private func luminance(_ color: UIColor) -> CGFloat {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        func linear(_ value: CGFloat) -> CGFloat { value <= 0.03928 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4) }
        let r: CGFloat = 0.2126 * linear(red)
        let g: CGFloat = 0.7152 * linear(green)
        let b: CGFloat = 0.0722 * linear(blue)
        return r + g + b
    }

    // MARK: Maße

    func testWeekFitsAndStaysTappable() {
        for breite in [CGFloat(320), 375, 393, 402, 420, 440] {
            let side = StartMass.kachel(seite: breite)
            XCTAssertLessThanOrEqual(side * 7 + StartMass.luecke * 6, breite - 40 + 0.001, "\(breite)")
            XCTAssertLessThanOrEqual(side, 48)
        }
        XCTAssertGreaterThanOrEqual(StartMass.kachel(seite: 375), 42)
        XCTAssertGreaterThanOrEqual(StartMass.kachel(seite: 402), 46)
    }

    /// SE und Air: Unter dem Bild bleibt Platz für Titel, Knöpfe, Woche und Einkauf.
    func testPictureLeavesRoomForThePage() {
        XCTAssertEqual(StartMass.bild(ganz: 352, sichtbar: 605), 236)
        XCTAssertEqual(StartMass.bild(ganz: 414, sichtbar: 778), 394)
        XCTAssertEqual(StartMass.bild(ganz: 425, sichtbar: 816), 425)
    }
}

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

    /// Leere Plätze, aber dieselbe Anordnung.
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

    /// Wochenkachel: nah an der Hauptzutat, ganz im Feld.
    func testTileShowsTheMainIngredientUpClose() throws {
        for (title, texts) in [("Zitronen-Risotto", risotto), ("Shakshuka", shakshuka), ("Reis", ["300 g Reis"])] {
            let zutaten = Zutaten.make(title: title, ingredients: lines(texts), steps: [])
            let ecke = MengenBild.fensterEcke(MengenBild.plan(zutaten), zutaten: zutaten)
            XCTAssertGreaterThanOrEqual(ecke.x, 0)
            XCTAssertGreaterThanOrEqual(ecke.y, 0)
            XCTAssertLessThanOrEqual(ecke.x + MengenBild.fenster, MengenBild.breite)
            XCTAssertLessThanOrEqual(ecke.y + MengenBild.fenster, MengenBild.hoehe)
        }
        let zutaten = Zutaten.make(title: "Zitronen-Risotto", ingredients: lines(risotto), steps: [])
        let near = try pixels(BildAuftrag(art: .fenster, zutaten: zutaten, width: 46, height: 46, scale: 2))
        let whole = try pixels(BildAuftrag(art: .kachel, zutaten: zutaten, width: 46, height: 46, scale: 2))
        XCTAssertNotEqual(near, whole)
    }

    /// Auf der Startseite ist eine fehlende Zutat ein heller Platz, vorhandene bleiben farbig.
    func testMissingPiecesArePaleAndTheRestKeepsItsColour() throws {
        let zutaten = Zutaten.make(title: "Zitronen-Risotto", ingredients: lines(risotto), steps: [])
        let open = MengenBild.mitLuecken(zutaten, fehlt: [2])
        let plan = MengenBild.plan(zutaten)
        func picture(_ art: BildAuftrag.Art, _ list: [RezeptZutat]) throws -> FertigesBild {
            try XCTUnwrap(MengenBildner.zeichne(BildAuftrag(art: art, zutaten: list, width: 400, height: 310, scale: 1)))
        }
        func cut(_ made: FertigesBild, _ piece: MengenPlan.Stueck) throws -> Data {
            let box = CGRect(x: piece.x - 8, y: piece.y - 8, width: 16, height: 16).integral
            let image = try XCTUnwrap(made.image.cropping(to: box))
            let data = try XCTUnwrap(UIImage(cgImage: image).pngData())
            return data
        }
        let full = try picture(.feld(step: nil), zutaten), missing = try picture(.luecken, open)
        let onion = try XCTUnwrap(plan.stuecke.first { $0.zutat == 1 }), lemon = try XCTUnwrap(plan.stuecke.first { $0.zutat == 2 })
        let onionFull = try cut(full, onion), onionNow = try cut(missing, onion)
        XCTAssertEqual(onionFull, onionNow)
        let lemonFull = try cut(full, lemon), lemonNow = try cut(missing, lemon)
        XCTAssertNotEqual(lemonFull, lemonNow)
        XCTAssertEqual(BildAuftrag(art: .luecken, width: 1, height: 1, scale: 1).feldStep, 0)
    }

    /// Ein fehlender Haufen steht als Kreis da, der kein Stück berührt; ein vorhandener braucht keinen Platz.
    func testLoosePlacesKeepClearOfPieces() throws {
        let zutaten = Zutaten.make(title: "Zitronen-Risotto", ingredients: lines(risotto), steps: [])
        let plan = MengenBild.plan(zutaten)
        XCTAssertEqual(plan.plaetze(fehlt: []).count, plan.stuecke.count)
        let all = plan.plaetze(fehlt: [5])
        let cheese = try XCTUnwrap(all.first { $0.zutat == 5 })
        XCTAssertGreaterThanOrEqual(cheese.r, 14)
        for piece in plan.stuecke {
            XCTAssertGreaterThan(hypot(cheese.x - piece.x, cheese.y - piece.y), cheese.r + piece.r)
        }
    }

    /// Jedes Schild zeigt mit einer kurzen Linie auf seine eigene Zutat, verdeckt weder ein anderes Schild noch dessen Linie und bleibt im Bild.
    @MainActor
    func testEveryLabelPointsToItsOwnIngredient() throws {
        XCTAssertEqual(StartMass.schilder(frei: 236 - 61), 2, "SE")
        XCTAssertEqual(StartMass.schilder(frei: 406 - 103), 3, "Air")
        let zutaten = Zutaten.make(title: "Zitronen-Risotto", ingredients: lines(risotto), steps: [])
        let open = MengenBild.mitLuecken(zutaten, fehlt: [2, 3, 5])
        let plan = MengenBild.plan(open)
        for (breite, hoehe, oben) in [(375.0, 236.0, 61.0), (393.0, 400.0, 100.0), (440.0, 425.0, 103.0)] {
            let anzahl: Int = StartMass.schilder(frei: CGFloat(hoehe - oben))
            let texte: [(Int, String, String)] = [(2, "2", "Zitronen"), (3, anzahl < 3 ? "" : "1 Liter", "Gemüsebrühe"), (5, "60 g", "Parmesan")]
            let wishes: [SchildWunsch] = texte.prefix(anzahl).map { text in
                Schild(zutat: text.0, menge: text.1, name: text.2, faktor: 0.88, davor: "Ontbreekt:").wunsch
            }
            let order = BildAuftrag(art: .luecken, zutaten: open, oben: oben, schilder: wishes, width: breite, height: hoehe, scale: 1)
            let lagen: [LueckenSchilder.Lage] = MengenBildner.luecken(order, plan: plan).compactMap { $0 }
            XCTAssertEqual(lagen.count, anzahl, "\(breite)")
            let b: Double = breite / MengenBild.breite
            for (index, lage) in lagen.enumerated() {
                XCTAssertGreaterThanOrEqual(lage.kasten.minX, 19.9)
                XCTAssertLessThanOrEqual(lage.kasten.maxX, CGFloat(breite) - 19.9)
                XCTAssertLessThanOrEqual(lage.kasten.maxY, CGFloat(hoehe) - 9.9)
                let own = plan.plaetze(fehlt: [2, 3, 5]).filter { $0.zutat == wishes[index].zutat }
                let hits = own.contains { platz in
                    let dx: Double = Double(lage.zu.x) - platz.x * b
                    let dy: Double = Double(lage.zu.y) - platz.y * b - oben
                    return hypot(dx, dy) <= platz.r * b + 0.5
                }
                XCTAssertTrue(hits, "\(breite): Schild \(index)")
                XCTAssertLessThan(hypot(lage.zu.x - lage.von.x, lage.zu.y - lage.von.y), 60, "kurze Linie")
                for (place, other) in lagen.enumerated() where place != index {
                    XCTAssertFalse(lage.kasten.insetBy(dx: -11, dy: -11).intersects(other.kasten), "\(breite)")
                    XCTAssertFalse(lage.kasten.contains(other.zu), "\(breite)")
                }
            }
        }
        XCTAssertTrue(LueckenSchilder.lagen([], plaetze: [], breite: 375, hoehe: 236, oben: 61).isEmpty)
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
        XCTAssertEqual(StartMass.bild(ganz: 414, sichtbar: 778), 406)
        XCTAssertEqual(StartMass.bild(ganz: 425, sichtbar: 816), 425)
    }
}

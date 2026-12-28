import PhotoCore
import XCTest
@testable import Wohnidee

private typealias AppLanguage = Wohnidee.AppLanguage

/// Nachbesserung zu Lauf 1 (R1, R2, R4, E2, E3): Hinweise bei hängenden Möbeln, Regler, Nachfrage zur Einkaufsliste.
@MainActor
final class WohnideeGestaltungTests: XCTestCase {
    private func item(_ title: String, _ low: Int = 0, _ high: Int = 0, kind: String = "decor", detail: String = "") -> InteriorProposal.Change {
        InteriorProposal.Change(title: title, kind: kind, detail: detail, diy: true, priceMin: low, priceMax: high, minutes: 0)
    }

    private func hints(_ title: String, _ kind: String = "furniture", detail: String = "") -> [Sicherheit] {
        Sicherheit.hints(for: item(title, 10, 20, kind: kind, detail: detail), isFacade: false)
    }

    func testTallCabinetWithLightShowsAllThreeHints() {
        for title in ["Hoher TV-Schrank mit Beleuchtung", "Tall TV cabinet with lighting", "Wysoka szafka RTV z oświetleniem"] {
            XCTAssertEqual(hints(title), [.power, .tip, .drill], title)
        }
        // Sonst bleibt es bei höchstens zwei.
        XCTAssertEqual(hints("Hängelampe über dem Couchtisch", "light"), [.power, .ladder])
        XCTAssertEqual(hints("Regal"), [.tip, .drill])
    }

    private func forEveryLanguage(_ check: (String) -> Void) {
        let before = UserDefaults.standard.string(forKey: AppLanguage.storageKey) ?? ""
        defer { AppLanguage.select(before) }
        for language in AppLanguage.all.map(\.code) {
            AppLanguage.select(language)
            check(language)
        }
    }

    // MARK: R1

    func testHangingFlatFurnitureKeepsTheDrillHint() {
        for title in ["Schwebendes Lowboard, an der Wand montieren", "Lowboard an die Wand hängen", "Hängendes Lowboard", "Floating TV unit", "Wall-mounted TV unit",
                      "Meuble TV suspendu", "Meuble TV mural", "Mueble TV flotante", "Mueble TV suspendido", "Mobile TV sospeso", "Móvel de TV suspenso", "Zwevend tv-meubel",
                      "Hangend tv-meubel", "Wisząca szafka RTV", "Powiesić szafkę RTV na ścianie", "Schwebender Nachttisch"] {
            for kind in ["furniture", "decor", "layout"] { XCTAssertTrue(hints(title, kind).contains(.drill), "\(title) \(kind)") }
        }
    }

    func testTheDescriptionCountsToo() {
        for (title, detail) in [("Lowboard", "Schwebend, 40 cm über dem Boden."), ("Lowboard", "An der Wand montieren."), ("TV unit", "Mount it on the wall."),
                                ("Meuble TV", "À fixer au mur."), ("Mueble TV", "Fijar a la pared."), ("Mobile TV", "Da fissare alla parete."),
                                ("Móvel de TV", "Fixar na parede."), ("Tv-meubel", "Aan de muur bevestigen."), ("Szafka RTV", "Zamontować na ścianie."),
                                ("Klapptisch", "Wird an der Wand festgeschraubt.")] {
            XCTAssertEqual(hints(title, detail: detail), [.drill], title + ": " + detail)
        }
        // „Ohne Bohren“ nimmt einem hängenden Möbel den Hinweis nicht.
        XCTAssertEqual(hints("Schwebendes Lowboard", detail: "Hält ohne Bohren."), [.drill])
    }

    func testStandingFurnitureStaysQuiet() {
        for title in ["Lowboard", "Flacher Couchtisch aus heller Eiche", "Sofa an die Wand", "TV unit", "Meuble TV", "Szafka RTV"] { XCTAssertEqual(hints(title), [], title) }
        XCTAssertEqual(hints("Sofa", detail: "Steht jetzt an der Wand."), [])
        // Eine Lampe bleibt eine Lampe, auch über einem Möbel.
        XCTAssertEqual(hints("Hängelampe über dem Couchtisch", "light"), [.power, .ladder])
        XCTAssertEqual(hints("Hängelampe über dem Sideboard", "decor"), [.power, .ladder])
    }

    // MARK: R2

    func testOnlyWholeWordsMakeFurnitureFlat() {
        for title in ["Yellow cabinet", "Tv-kast hoog", "Hoge tv-kast", "Hoher TV-Schrank", "Tall TV cabinet", "Meuble TV haut", "Mobile TV alto", "Wysoka szafka RTV",
                      "Portable closet", "Tablette murale"] {
            XCTAssertEqual(hints(title), [.tip, .drill], title)
        }
        for title in ["Low cabinet", "Low cabinets", "Tv-kast", "Lowboards", "Fernsehtische", "Side table", "High gloss TV unit", "Tables basses"] {
            XCTAssertEqual(hints(title), [], title)
        }
    }

    // MARK: R4

    /// Farbe gekauft, Farbprobe entfernt, Preis nachgetragen: Der Schritt darf nicht wieder auf der Einkaufsliste stehen.
    func testBoughtPaintStaysBoughtWithoutPreview() throws {
        let room = SavedRoom.manual(name: "Flur", kind: "living", budget: 500, photo: nil)
        var draft = PaintDraft(hex: "#9DAA8F", name: "Salbei")
        draft.need = PaintNeed(wallLength: 1400, height: 250)
        draft.litres = draft.need?.litres
        room.applyPaint(draft, preview: nil, adds: true)
        var bought = try XCTUnwrap(room.step(at: 0))
        bought.bought = true
        room.replaceStep(at: 0, with: bought)
        room.applyPaint(nil, preview: nil)
        let left = try XCTUnwrap(room.step(at: 0))
        XCTAssertFalse(left.isPurchase)
        var form = StepForm(left, isDone: false)
        XCTAssertTrue(form.bought)
        form.low = "40"
        form.high = "60"
        let changed = form.change(from: left)
        XCTAssertTrue(changed.isBought)
        XCTAssertEqual(changed.stand(isDone: false), .gekauft)
        // Nie gekauft bleibt offen.
        XCTAssertFalse(StepForm(item("Farbe", 10, 20), isDone: false).bought)
    }

    // MARK: E2

    func testKnobSitsExactlyOnTheNumber() {
        let range = WallPaint.toleranceRange
        XCTAssertEqual(Farbweite.position(range.lowerBound, on: 200), 0, accuracy: 0.001)
        XCTAssertEqual(Farbweite.position(range.upperBound, on: 200), 200, accuracy: 0.001)
        for percent in 0...100 {
            let tolerance = Farbweite.tolerance(Double(percent))
            XCTAssertTrue(range.contains(tolerance))
            XCTAssertEqual(Farbweite.percent(tolerance), percent)
            XCTAssertEqual(Farbweite.position(tolerance, on: 200), Double(percent) * 2, accuracy: 0.001)
        }
        // Außerhalb bleibt der Griff auf der Bahn.
        XCTAssertEqual(Farbweite.percent(-5), 0)
        XCTAssertEqual(Farbweite.percent(500), 100)
        XCTAssertEqual(Farbweite.tolerance(-20), range.lowerBound, accuracy: 0.001)
        XCTAssertEqual(Farbweite.tolerance(180), range.upperBound, accuracy: 0.001)
    }

    func testNoNumberWithoutAColouredWall() {
        XCTAssertEqual(Reglerstand(hasWall: false, isWorking: false, hasSearched: false), .noWall)
        XCTAssertEqual(Reglerstand(hasWall: true, isWorking: true, hasSearched: false), .searching)
        XCTAssertEqual(Reglerstand(hasWall: false, isWorking: true, hasSearched: false), .searching)
        XCTAssertEqual(Reglerstand(hasWall: true, isWorking: false, hasSearched: false), .searching)
        XCTAssertEqual(Reglerstand(hasWall: true, isWorking: false, hasSearched: true), .ready)
        // Beim Ziehen rechnet die App neu; der Regler bleibt stehen.
        XCTAssertEqual(Reglerstand(hasWall: true, isWorking: true, hasSearched: true), .ready)
    }

    // MARK: E3

    func testQuestionNamesColourAndAmountInEveryLanguage() {
        forEveryLanguage { language in
            let asked = Farbfrage.newStep(amount: "10 l")
            let text = asked.text(colour: "Salbei")
            XCTAssertTrue(text.contains("Salbei") && text.contains("10 l"), language)
            XCTAssertFalse(text.contains("%"), language)
            let note = Farbfrage.note(own: "Matt", result: "Matt, Salbei")
            XCTAssertTrue(note.text(colour: "Salbei").contains("Matt, Salbei"), language)
            for (first, second) in [(asked.title, note.title), (asked.yes, note.yes), (asked.no, note.no), (asked.yes, asked.no)] { XCTAssertNotEqual(first, second, language) }
            for key in ["paint.range", "paint.range.less", "paint.range.more", "paint.finding", "need.done"] { XCTAssertNotEqual(T(key), key, language) }
        }
    }
}

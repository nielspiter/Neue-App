import CoreGraphics
import PhotoCore
import XCTest
@testable import Wohnidee

/// Neue Gestaltung von „Start“: eine Stelle im Foto, davon getrennt die Schrittleiste und der Stand in Worten.
@MainActor
final class LotTests: XCTestCase {
    private let photo = CGSize(width: 1536, height: 1152)
    private let air = CGSize(width: 420, height: 540)
    private let small = CGSize(width: 375, height: 356)

    /// Beispielzimmer, Wand und Vorhänge bezahlt.
    private func changes() throws -> [InteriorProposal.Change] {
        var list = try XCTUnwrap(DemoProposal.proposal).changes
        list[0].paid = 85
        list[1].paid = 75
        return list
    }

    /// Die Marke sitzt genau auf ihrer Stelle und ist auch am Rand des Fotos ganz zu sehen.
    func testMarkSitsOnItsSpot() throws {
        let list = try changes()
        let edge = [PhotoSpot(x: 97, y: 60), PhotoSpot(x: 100, y: 100), PhotoSpot(x: 0, y: 0)]
        for frame in [air, small] {
            for spot in try (2..<5).map({ try XCTUnwrap(list[$0].spot) }) + edge {
                let anchor = SpotMap.anchor(showing: spot, image: photo, frame: frame, inset: 44)
                let exact = SpotMap.position(spot, image: photo, frame: frame, anchor: anchor)
                let point = LotRechnung.point(spot, image: photo, frame: frame, anchor: anchor)
                XCTAssertLessThanOrEqual(abs(point.x - exact.x), LotRechnung.inset + 0.001)
                XCTAssertLessThanOrEqual(abs(point.y - exact.y), LotRechnung.inset + 0.001)
                XCTAssertTrue(CGRect(origin: .zero, size: frame).insetBy(dx: 12, dy: 12).contains(point), "ganz im Foto")
            }
        }
    }

    /// Ein Schritt mit zwei Anschaffungen: die erste als Titel, die zweite darunter.
    func testOnlyTheFirstPurchaseIsTheTitle() {
        let two = LotRechnung.parts("Flacher Couchtisch aus heller Eiche, Große Papierleuchte statt der kleinen Lampe")
        XCTAssertEqual(two.first, "Flacher Couchtisch aus heller Eiche")
        XCTAssertEqual(two.rest, "Große Papierleuchte statt der kleinen Lampe")
        XCTAssertNil(LotRechnung.parts("Couchtisch aus Eiche, rund").rest, "kurz genug")
        let detail = "Flacher Couchtisch aus heller Eiche, rund und mit niedriger Ablage"
        XCTAssertEqual(LotRechnung.parts(detail).first, detail, "nähere Angabe, kein zweites Ding")
        let adjective = "Große, helle Papierleuchte statt der kleinen Lampe an der Decke"
        XCTAssertEqual(LotRechnung.parts(adjective).first, adjective)
        XCTAssertNil(LotRechnung.parts(adjective).rest)
        XCTAssertTrue(LotRechnung.fields(0, total: 300).isEmpty)
    }

    /// Ohne Aussparung steht der Name des Raums weiter unter der Uhrzeile.
    func testRoomNameKeepsClearOfTheClock() {
        XCTAssertEqual(UnterUhr.roomy(20), 10)
        XCTAssertEqual(UnterUhr.roomy(59), 3)
        XCTAssertEqual(UnterUhr.roomy(0), 3)
    }

    /// Alle Felder gleich breit, gleich was die Schritte kosten; zusammen genau so breit wie das Foto.
    func testStepsAreEquallyWide() {
        for count in [1, 5, 10] {
            let fields = LotRechnung.fields(count, total: 375)
            XCTAssertEqual(fields.count, count)
            let widths = fields.map { $0.upperBound - $0.lowerBound }
            for width in widths { XCTAssertEqual(width, widths[0], accuracy: 0.01) }
            XCTAssertEqual(fields[count - 1].upperBound, 375, accuracy: 0.01)
        }
    }

    func testNoWordBreaksInsideAWord() {
        XCTAssertEqual(LotRechnung.wordSafe("Flacher Couchtisch aus heller Eiche", wanted: 32, width: 352), 32)
        let long = "Arbeitsplattenunterbeleuchtung"
        let size = LotRechnung.wordSafe(long, wanted: 32, width: 307)
        XCTAssertLessThan(size, 32)
        XCTAssertLessThanOrEqual(LotRechnung.width(long, size: size), 307)
    }

    /// Die Fahne steht neben ihrer Stelle, ganz im Foto und frei von Raumknopf und „Vor dem Start“, wo immer die Stelle liegt.
    func testFlagStaysClearOfTheControls() throws {
        let se = CGSize(width: 375, height: 250)
        for (frame, clock) in [(air, CGFloat(59)), (se, CGFloat(20))] {
            let blocked = [CGRect(x: 0, y: 0, width: frame.width, height: clock),
                           CGRect(x: 20, y: clock + 3, width: 160, height: 44),
                           CGRect(x: 20, y: frame.height - 60, width: 141, height: 60)]
            for text in ["Couchtisch", "Nächster Schritt", "Mesa de centro", "Couchtisch ersetzen"] {
                let size = LotMarke.box(text, size: 15, isDone: false, width: frame.width * 0.56)
                for (x, y) in [(50, 75), (66, 23), (11, 42), (56, 43), (83, 56), (97, 60)] {
                    let spot = PhotoSpot(x: x, y: y)
                    let anchor = SpotMap.anchor(showing: spot, image: photo, frame: frame, inset: 44)
                    let point = LotRechnung.point(spot, image: photo, frame: frame, anchor: anchor)
                    let rect = try XCTUnwrap(LotRechnung.flag(point, size: size, frame: frame, blocked: blocked), "\(text) \(x) \(y)")
                    XCTAssertTrue(CGRect(origin: .zero, size: frame).contains(rect))
                    XCTAssertFalse(blocked.contains { $0.intersects(rect) })
                    XCTAssertFalse(rect.insetBy(dx: -8, dy: -4).contains(point), "verdeckt die Stelle nicht")
                }
            }
        }
    }

    /// Auf der Fahne steht der Gegenstand, nie einer, der nur zur Ortsangabe gehört; sonst, welcher Schritt es ist.
    func testFlagNamesTheThing() throws {
        let list = try changes()
        let words = list.map { LotWort.thing($0) }
        XCTAssertEqual(words, [T("mark.wall"), T("mark.curtain"), PlanKind.coffee.title, T("mark.lamp"), PlanKind.plant.title])
        var other = list[2]
        other.title = "Schmaler Hocker neben dem Couchtisch"
        XCTAssertNil(LotWort.thing(other))
        XCTAssertEqual(LotWort.text(other, index: 2, count: 5, isNext: true), T("mark.next"))
        XCTAssertEqual(LotWort.text(other, index: 3, count: 5, isNext: false), T("start.step", 4, 5))
        other.title = "Beistelltisch"
        XCTAssertEqual(LotWort.thing(other), "Beistelltisch")
    }

    /// Die Fahne zeigt auf den alten Tisch: Sie sagt, dass er ersetzt wird. Behauptet wird es nur, wenn es im Vorschlag steht.
    func testFlagSaysWhatHappens() throws {
        let list = try changes()
        XCTAssertEqual(LotWort.action(list[0], isDone: false), T("mark.wall.paint"))
        XCTAssertNil(LotWort.action(list[1], isDone: false), "nichts von alten Vorhängen gesagt")
        XCTAssertEqual(LotWort.action(list[2], isDone: false)?.lowercased(), T("mark.replace", PlanKind.coffee.title).lowercased())
        XCTAssertEqual(LotWort.action(list[3], isDone: false)?.lowercased(), T("mark.replace", T("mark.lamp")).lowercased())
        XCTAssertEqual(LotWort.action(list[4], isDone: false), T("mark.new", PlanKind.plant.title), "die Kommode geht, nicht die Pflanze")
        XCTAssertNil(LotWort.action(list[2], isDone: true), "erledigt: nur noch der Gegenstand")

        var other = list[2]
        other.detail = "Rund, höchstens 40 cm hoch."
        XCTAssertNil(LotWort.action(other, isDone: false), "vielleicht steht dort noch keiner")
        other.detail = "Ersetzt nicht den alten Tisch."
        XCTAssertNil(LotWort.action(other, isDone: false))
        other.detail = "Ersetzt die Kommode."
        XCTAssertNil(LotWort.action(other, isDone: false), "ein anderes Möbel")
    }

    /// Dasselbe in jeder Sprache des Beispiels.
    func testFlagUnderstandsEveryLanguage() throws {
        let saved = UserDefaults.standard.string(forKey: AppLanguage.storageKey)
        defer { UserDefaults.standard.set(saved, forKey: AppLanguage.storageKey) }
        for language in ["de", "en", "es", "fr", "it", "nl", "pl", "pt"] {
            UserDefaults.standard.set(language, forKey: AppLanguage.storageKey)
            let list = try XCTUnwrap(DemoProposal.proposal, language).changes
            XCTAssertEqual(LotWort.action(list[2], isDone: false)?.lowercased(), T("mark.replace", PlanKind.coffee.title).lowercased(), language)
            XCTAssertEqual(LotWort.action(list[3], isDone: false)?.lowercased(), T("mark.replace", T("mark.lamp")).lowercased(), language)
            XCTAssertEqual(LotWort.action(list[4], isDone: false), T("mark.new", PlanKind.plant.title), language)
        }
    }

    func testMoneyIsLabelled() throws {
        let list = try changes()
        let open = GeldAngabe(step: list[2])
        XCTAssertEqual(open.label, T("start.cost"))
        XCTAssertEqual(open.value, list[2].priceText)
        XCTAssertEqual(open.note, T("start.cost.estimated"))
        XCTAssertEqual(GeldAngabe(step: list[0]).value, 85.euro)
        XCTAssertEqual(GeldAngabe(step: list[0]).note, T("start.cost.paid"))

        let normal = BudgetStand(changes: list, done: [0, 1], budget: 800)
        let rest = try XCTUnwrap(GeldAngabe(rest: normal))
        XCTAssertEqual(rest.label, T("start.left"))
        XCTAssertEqual(rest.value, T("money.atLeast", 100.euro))
        XCTAssertEqual(rest.note, T("start.left.note", 800.euro))
        XCTAssertNil(GeldAngabe.overLine(normal))
        XCTAssertEqual(rest.words, T("start.left") + "\n" + T("start.left.note", 800.euro), "beides steht da, in einer Schrift")
        XCTAssertEqual(open.line, T("start.cost") + ", " + T("start.cost.estimated"))

        let over = BudgetStand(changes: list, done: [0, 1], budget: 400)
        XCTAssertNil(GeldAngabe(rest: over), "steht im Hinweis")
        let line = try XCTUnwrap(GeldAngabe.overLine(over))
        XCTAssertTrue(line.contains(try XCTUnwrap(over.overText)), "um wie viel")
        XCTAssertTrue(line.contains(400.euro), "von welchem Budget")

        let exact = try XCTUnwrap(GeldAngabe(rest: BudgetStand(changes: list, done: [0, 1], budget: 700)))
        XCTAssertEqual(exact.label, T("step.paid"))
        XCTAssertEqual(exact.value, 160.euro)
        XCTAssertFalse(GeldAngabe(step: list[0]).words.hasSuffix("\n"))
        let free = try XCTUnwrap(GeldAngabe(rest: BudgetStand(changes: list, done: [0, 1], budget: 0)))
        XCTAssertEqual(free.label, T("start.planned"))
        XCTAssertEqual(free.note, T("money.paid.sum", 160.euro))
        XCTAssertNil(GeldAngabe(rest: BudgetStand(changes: [], done: [], budget: 0)))
    }

    #if DEBUG
    /// Die Sonderfälle für die Bildschirmfotos zeigen wirklich, was ihr Name sagt.
    func testSpecialCasesForScreenshots() throws {
        XCTAssertEqual(try XCTUnwrap(Seed.start("wenig").first).stepCount, 0)
        XCTAssertEqual(try XCTUnwrap(Seed.start("voll").first).stepCount, 10)
        XCTAssertNil(try XCTUnwrap(Seed.start("ohnestelle").first).proposal?.changes[2].spot)
        XCTAssertNil(try XCTUnwrap(Seed.start("ohnefoto").first).stageImage)
        XCTAssertTrue(try XCTUnwrap(Seed.start("ueber").first).budgetStand.isOver)
        let ready = try XCTUnwrap(Seed.start("erledigt").first)
        XCTAssertNil(ready.nextIndex)
        XCTAssertFalse(ready.isFinished)
    }
    #endif
}

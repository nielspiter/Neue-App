import PhotoCore
import XCTest
@testable import Wohnidee

private typealias AppLanguage = Wohnidee.AppLanguage

/// Nachbesserung zu Lauf 1 (P1 bis P5): Die Farbmenge kommt auf die Einkaufsliste, und Hinweise stehen nur, wo sie zutreffen.
@MainActor
final class WohnideeFarblisteTests: XCTestCase {
    private func item(_ title: String, _ low: Int = 0, _ high: Int = 0, kind: String = "decor", detail: String = "") -> InteriorProposal.Change {
        InteriorProposal.Change(title: title, kind: kind, detail: detail, diy: true, priceMin: low, priceMax: high, minutes: 0)
    }

    private func ownRoom(_ steps: [InteriorProposal.Change] = [], budget: Int = 500) -> SavedRoom {
        let room = SavedRoom.manual(name: "Flur", kind: "living", budget: budget, photo: nil)
        for step in steps { room.addStep(step) }
        return room
    }

    private func wall(_ length: Int, hex: String = "#9DAA8F") -> PaintDraft {
        var draft = PaintDraft(hex: hex, name: "Salbei")
        draft.need = PaintNeed(wallLength: length, height: 250)
        draft.litres = draft.need?.litres
        return draft
    }

    private func asks(_ room: SavedRoom, _ draft: PaintDraft?) -> Farbfrage? {
        Farbziel.question(changes: room.proposal?.changes ?? [], done: room.done, before: room.paint, draft: draft)
    }

    private func forEveryLanguage(_ check: (String) -> Void) {
        let before = UserDefaults.standard.string(forKey: AppLanguage.storageKey) ?? ""
        defer { AppLanguage.select(before) }
        for language in AppLanguage.all.map(\.code) {
            AppLanguage.select(language)
            check(language)
        }
    }

    // MARK: P1

    /// Der Ablauf des Prüfers: Raum von Hand, 14 m Wand, sichern.
    func testAmountReachesTheListOfARoomWithoutPaintStep() {
        let room = ownRoom()
        let draft = wall(1400)
        XCTAssertEqual(asks(room, draft), .newStep(amount: T("unit.litres", 10.0.short)))
        room.applyPaint(draft, preview: nil, adds: true)
        let open = ShoppingList.open([room])
        XCTAssertEqual(open.count, 1)
        XCTAssertEqual(open.first?.size, draft.stepNote)
        XCTAssertEqual(open.first.map { ShoppingGroup(kind: $0.change.kind) }, .paint)
        XCTAssertTrue(ShoppingList.text(open).contains(T("unit.litres", 10.0.short)))
        // Erneutes Sichern fragt nicht mehr und legt nichts doppelt an.
        XCTAssertNil(asks(room, wall(2000)))
        room.applyPaint(wall(2000), preview: nil)
        XCTAssertEqual(room.stepCount, 1)
        XCTAssertEqual(ShoppingList.open([room]).first?.size, wall(2000).stepNote)
    }

    func testDecliningAddsNothingAndCanBeDoneLater() {
        let room = ownRoom([item("Lampe", 80, 100, kind: "light")])
        room.applyPaint(wall(1400), preview: nil)
        XCTAssertEqual(room.stepCount, 1)
        XCTAssertEqual(room.paint?.litres, 10)
        XCTAssertNotNil(asks(room, wall(1400)))
        // Wer den Schritt dann selbst anlegt, findet die Menge dort.
        room.saveStep(item("Wand streichen"), at: nil)
        XCTAssertEqual(ShoppingList.open([room]).map(\.size), ["", wall(1400).stepNote])
        XCTAssertNil(asks(room, wall(1400)))
    }

    func testOwnPaintStepIsUsedInEveryLanguage() {
        for title in ["Wand streichen", "Schlafzimmer streichen", "Wände streichen", "Akzentwand salbeigrün streichen", "Neuer Anstrich", "Decke und Wände streichen",
                      "Wand hinter dem Sofa streichen", "Paint the wall", "Paint the bedroom", "Peindre le mur", "Peindre la chambre", "Pintar la pared", "Dipingere la parete",
                      "Tinteggiare il soggiorno", "Pintar a parede", "Muur verven", "Woonkamer schilderen", "Malowanie ściany", "Pomalować ściany"] {
            let room = ownRoom([item("Kissen", 10, 20), item(title)])
            XCTAssertNil(asks(room, wall(1400)), title)
            room.applyPaint(wall(1400), preview: nil)
            XCTAssertEqual(room.stepCount, 2, title)
            XCTAssertEqual(ShoppingList.open([room]).map(\.change.title), ["Kissen", title])
            XCTAssertEqual(room.step(at: 1)?.note, wall(1400).stepNote, title)
        }
    }

    func testOtherPaintJobsDoNotGetTheWallAmount() {
        for title in ["Kommode streichen", "Decke streichen", "Tür streichen", "Regal an der Wand streichen", "Wandregal streichen", "Paint the dresser", "Hang a painting",
                      "Peindre la porte", "Pintar la silla", "Dipingere il soffitto", "Pintar a cadeira", "Deur verven", "Malowanie szafy", "Bild aufhängen", "Neue Farbkarten"] {
            let room = ownRoom([item(title, 10, 20)])
            XCTAssertEqual(asks(room, wall(1400)), .newStep(amount: T("unit.litres", 10.0.short)), title)
            room.applyPaint(wall(1400), preview: nil, adds: true)
            XCTAssertNil(room.step(at: 0)?.note, title)
            XCTAssertEqual(room.stepCount, 2, title)
        }
    }

    /// Der eigene Schritt der App wird in jeder Sprache wiedererkannt.
    func testAddedStepIsAWallStepInEveryLanguage() {
        forEveryLanguage { language in
            XCTAssertTrue(Farbziel.isWall(item(T("paint.step"))), language)
            for key in ["paint.add.q", "paint.add.d", "paint.add.yes", "paint.add.no", "paint.note.q", "paint.note.now", "paint.note.after", "paint.note.yes", "paint.note.no",
                        "price.open", "shop.unpriced", "need.confirm", "need.assumed.offer", "need.assumed.step"] {
                XCTAssertNotEqual(T(key), key, language)
            }
        }
    }

    func testThePageOnlyPromisesWhatHappens() {
        let need = PaintNeed(wallLength: 400, height: 250)
        func promise(_ room: SavedRoom) -> Farbziel.Versprechen {
            Farbziel.promise(changes: room.proposal?.changes ?? [], done: room.done, before: room.paint, draft: wall(400), need: need)
        }
        XCTAssertEqual(promise(ownRoom()), .offer)
        let room = ownRoom([item("Wand streichen", 40, 60, kind: "paint")])
        XCTAssertEqual(promise(room), .list)
        room.recordPrice(50, at: 0)
        XCTAssertEqual(promise(room), .step("Wand streichen"))
        var noted = item("Wand streichen", 40, 60, kind: "paint")
        noted.note = "Baumarkt"
        XCTAssertEqual(promise(ownRoom([noted])), .offer)
    }

    func testPaintWithoutPriceKeepsBudgetHonest() {
        let room = ownRoom([item("Lampe", 100, 100, kind: "light")])
        room.applyPaint(wall(1400), preview: nil, adds: true)
        let open = ShoppingList.open([room])
        XCTAssertEqual(ShoppingList.estimate(open), InteriorProposal.rangeText(100, 100))
        XCTAssertEqual(ShoppingList.unpricedLine(open), T("shop.unpriced", 1))
        XCTAssertEqual(ShoppingList.estimate(open.filter(\.change.isUnpriced)), T("price.open"))
        XCTAssertFalse(ShoppingList.text(open).contains(T("price.free")))
        XCTAssertEqual(room.budgetStand.leftText, T("money.upTo", 400.euro))
        // Gekauft, bezahlt, zurückgenommen: immer in genau einer Liste.
        XCTAssertTrue(room.asksForPrice(1))
        room.recordPrice(45, at: 1)
        XCTAssertEqual(room.budgetStand.paid, 45)
        XCTAssertEqual(room.budgetStand.leftText, 355.euro)
        XCTAssertEqual(ShoppingList.bought([room]).count, 1)
        room.takeBack(at: 1)
        XCTAssertEqual(ShoppingList.open([room]).count, 2)
        XCTAssertTrue(ShoppingList.bought([room]).isEmpty)
        room.removeStep(at: 1)
        XCTAssertEqual(ShoppingList.open([room]).count, 1)
        XCTAssertNotNil(asks(room, wall(1400)))
    }

    func testRemovingThePaintTestRemovesOnlyWhatTheAppAdded() {
        let added = ownRoom()
        added.applyPaint(wall(1400), preview: nil, adds: true)
        added.applyPaint(nil, preview: nil)
        XCTAssertEqual(added.stepCount, 0)

        let own = ownRoom([item("Wand streichen")])
        own.applyPaint(wall(1400), preview: nil)
        own.applyPaint(nil, preview: nil)
        XCTAssertEqual(own.stepCount, 1)
        XCTAssertNil(own.step(at: 0)?.note)
        XCTAssertTrue(ShoppingList.open([own]).isEmpty)

        // Schon bezahlt: Der Schritt bleibt.
        let paid = ownRoom()
        paid.applyPaint(wall(1400), preview: nil, adds: true)
        paid.recordPrice(45, at: 0)
        paid.applyPaint(nil, preview: nil)
        XCTAssertEqual(paid.paidTotal, 45)
    }

    func testAgreementInTheProposalReachesTheRoom() {
        // Auch nach dem Sichern und Laden bekannt, und die Antwort der KI ohne das Feld bleibt lesbar.
        let room = ownRoom()
        room.applyPaint(wall(1400), preview: nil, adds: true)
        XCTAssertEqual(room.proposal?.changes.first?.paint, Farbmenge(text: wall(1400).stepNote, hasLitres: true, isAdded: true))
        let old = #"{"title":"A","kind":"paint","detail":"","diy":true,"price_min":0,"price_max":0,"minutes":3}"#
        let change = try? JSONDecoder().decode(InteriorProposal.Change.self, from: Data(old.utf8))
        XCTAssertNotNil(change)
        XCTAssertNil(change?.paint)
        XCTAssertEqual(change?.isPurchase, false)
    }

    /// Zufällige Folgen aus allem, was man mit Schritten und Farbe tun kann, gegen eine eigene Rechnung.
    func testRandomSequencesKeepBudgetAndListsInStep() {
        var random = Zufall(state: 20_261_228)
        for _ in 0..<300 {
            let room = ownRoom()
            for _ in 0..<40 {
                let count = room.stepCount, index = count > 0 ? random.next(count) : 0
                let action = random.next(count > 0 ? 12 : 3), own = ownNotes(room)
                switch action {
                case 0: room.saveStep(item(["Lampe", "Regal", "Kissen"][random.next(3)], 10 * random.next(5), 60), at: nil)
                case 1: room.saveStep(item("Wand streichen", 0, random.next(2) * 40), at: nil)
                case 2, 3: room.applyPaint(wall(400 + 200 * random.next(8)), preview: nil, adds: random.next(2) == 0)
                case 4: room.applyPaint(nil, preview: nil)
                case 5: room.removeStep(at: index)
                case 6: room.toggleStep(index)
                case 7: room.recordPrice(random.next(2) == 0 ? nil : random.next(90), at: index)
                case 8: room.takeBack(at: index)
                case 9: if room.done.contains(index) { room.reopenKeepingPurchase(at: index) }
                case 10:
                    var form = StepForm(room.step(at: index), isDone: room.done.contains(index))
                    form.note += form.note.isEmpty ? "Baumarkt" : ", Baumarkt"
                    room.saveStep(form.change(from: room.step(at: index)), at: index)
                default:
                    var form = StepForm(room.step(at: index), isDone: room.done.contains(index))
                    form.high = random.next(2) == 0 ? "" : "70"
                    form.low = form.high
                    room.saveStep(form.change(from: room.step(at: index)), at: index)
                }
                check(room)
                // Die Farbprobe nimmt nie eigenen Text weg.
                if (2...4).contains(action) { XCTAssertEqual(ownNotes(room), own) }
            }
        }
    }

    private func ownNotes(_ room: SavedRoom) -> Int {
        (room.proposal?.changes ?? []).reduce(0) { $0 + ($1.note ?? "").components(separatedBy: "Baumarkt").count - 1 }
    }

    private func check(_ room: SavedRoom, line: Int = #line) {
        let changes = room.proposal?.changes ?? [], stand = room.budgetStand
        let open = ShoppingList.open([room]), bought = ShoppingList.bought([room])
        let isOpen = { (index: Int) in changes[index].paid == nil && !(changes[index].bought ?? false) && !room.done.contains(index) }
        XCTAssertEqual(stand.paid, changes.compactMap(\.paid).reduce(0, +))
        XCTAssertEqual(stand.openHigh, changes.indices.filter(isOpen).reduce(0) { $0 + changes[$1].high })
        XCTAssertEqual(stand.openHigh, open.reduce(0) { $0 + $1.change.high })
        XCTAssertEqual(stand.unpriced, changes.filter { $0.isUnpriced && $0.paid == nil }.count)
        XCTAssertTrue(Set(open.map(\.id)).isDisjoint(with: bought.map(\.id)))
        XCTAssertTrue(room.done.allSatisfy { changes.indices.contains($0) })
        // Die Farbe steht nie doppelt, und wo sie steht, ist sie auf der Liste, solange sie offen ist.
        let carriers = changes.indices.filter { changes[$0].paint != nil }
        XCTAssertLessThan(carriers.count, 2)
        for index in carriers where isOpen(index) { XCTAssertTrue(open.contains { $0.index == index }) }
    }

    // MARK: P4

    func testNewAmountIsOfferedNextToOwnText() {
        let room = ownRoom([item("Wand streichen", 40, 60, kind: "paint")])
        room.applyPaint(wall(1400), preview: nil)
        var step = room.step(at: 0)
        step?.note = wall(1400).stepNote + ", Baumarkt"
        if let step { room.saveStep(step, at: 0) }
        XCTAssertNil(asks(room, wall(1400)))
        let result = wall(2000).stepNote + ", Baumarkt"
        XCTAssertEqual(asks(room, wall(2000)), .note(own: wall(1400).stepNote + ", Baumarkt", result: result))
        // Nein: unverändert. Beim nächsten Mal wird wieder gefragt.
        room.applyPaint(wall(2000), preview: nil)
        XCTAssertEqual(room.step(at: 0)?.note, wall(1400).stepNote + ", Baumarkt")
        XCTAssertNotNil(asks(room, wall(2000)))
        room.applyPaint(wall(2000), preview: nil, adds: true)
        XCTAssertEqual(room.step(at: 0)?.note, result)
        XCTAssertNil(asks(room, wall(2000)))
    }

    func testPurelyOwnNoteIsKeptWordForWord() {
        var step = item("Wand streichen")
        step.note = "Rest steht im Keller"
        let room = ownRoom([step])
        XCTAssertNotNil(asks(room, wall(1400)))
        room.applyPaint(wall(1400), preview: nil)
        XCTAssertEqual(room.step(at: 0)?.note, "Rest steht im Keller")
        room.applyPaint(wall(1400), preview: nil, adds: true)
        XCTAssertEqual(room.step(at: 0)?.note, "Rest steht im Keller, " + wall(1400).stepNote)
        XCTAssertEqual(ShoppingList.open([room]).count, 1)
        // Farbprobe weg: Der eigene Text bleibt.
        room.applyPaint(nil, preview: nil)
        XCTAssertTrue(room.step(at: 0)?.note?.hasPrefix("Rest steht im Keller") ?? false)
    }

    // MARK: P5

    func testAssumedWallIsConfirmedWithOneTap() {
        var amount = Bedarf(draft: nil, layout: nil)
        let assumed = amount.need
        XCTAssertTrue(amount.canConfirm)
        amount.confirm()
        XCTAssertEqual(amount.need, assumed)
        XCTAssertFalse(amount.isAssumed)
        XCTAssertFalse(amount.canConfirm)
        XCTAssertEqual(amount.litresToSave, assumed.litres)
        let start = PaintDraft(hex: "#9DAA8F", name: "Salbei")
        XCTAssertEqual(PaintDraft.toSave(start, start: start, before: nil, bedarf: amount)?.litres, assumed.litres)
        // Eine früher gesicherte Menge ohne Maße wird nicht gegen eine angenommene getauscht.
        var old = start
        old.litres = 9
        XCTAssertFalse(Bedarf(draft: old, layout: nil).canConfirm)
    }

    // MARK: P2, P3

    private func hints(_ title: String, _ kind: String = "decor", detail: String = "") -> [Sicherheit] {
        Sicherheit.hints(for: item(title, 10, 20, kind: kind, detail: detail), isFacade: false)
    }

    func testNoDrillingMeansNoDrillHint() {
        for detail in ["Hält ohne Bohren.", "Holds without drilling.", "Tient sans percer.", "Se fija sin taladrar.", "Si fissa senza forare.", "Fixa sem furar.",
                       "Houdt zonder boren.", "Trzyma się bez wiercenia."] {
            XCTAssertEqual(hints("Klebehaken", detail: detail), [], detail)
            XCTAssertEqual(hints("Spiegel", detail: detail), [], detail)
            // Hohe Möbel brauchen trotzdem eine feste Verbindung zur Wand.
            XCTAssertEqual(hints("Regal", "furniture", detail: detail), [.tip, .drill], detail)
        }
        // Im Zweifel zeigen.
        for detail in ["Nicht ohne Bohren möglich.", "Kleben ohne Bohren oder zwei Löcher bohren.", "Drill two holes.", "Percer deux trous."] {
            XCTAssertEqual(hints("Haken", detail: detail), [.drill], detail)
        }
    }

    func testFlatFurnitureDoesNotTip() {
        for title in ["Teppich", "Rug", "Tapis", "Alfombra", "Tappeto", "Tapete", "Vloerkleed", "Dywan", "Pouf", "Puf", "Poef", "Puff", "Lowboard", "TV stand", "Meuble TV",
                      "Mueble bajo", "Mobile TV", "Móvel de TV", "Tv-meubel", "Szafka RTV", "Nouveau lit", "Lit", "New bed", "Neues Bett", "Cama nueva", "Letto nuovo",
                      "Cama nova", "Nieuw bed", "Nowe łóżko"] {
            XCTAssertEqual(hints(title, "furniture"), [], title)
        }
        for title in ["Regal über dem Lowboard", "Bedroom wardrobe", "Bücherschrank", "Kommode", "Szafa", "Bedroom unit"] {
            XCTAssertEqual(hints(title, "furniture"), [.tip, .drill], title)
        }
    }

    func testCurtainsAndScreensOnTheWallNeedTheDrillHint() {
        for title in ["Neue Vorhänge", "New curtains", "Nouveaux rideaux", "Cortinas nuevas", "Nuove tende", "Cortinas novas", "Nieuwe gordijnen", "Nowe zasłony"] {
            XCTAssertEqual(hints(title, "textile"), [.drill, .ladder], title)
        }
        for title in ["TV an die Wand", "Fernseher an die Wand", "TV on the wall", "Télé au mur", "TV en la pared", "TV alla parete", "TV na parede", "Tv aan de muur", "Telewizor na ścianie"] {
            XCTAssertEqual(hints(title), [.drill], title)
        }
        // Nur verschoben oder gestrichen: kein Bohren.
        XCTAssertEqual(hints("Sofa an die Wand", "layout"), [])
        XCTAssertEqual(hints("Sofa an die Wand", "furniture"), [])
        XCTAssertEqual(hints("Farbe an die Wand", "paint"), [.ladder])
        XCTAssertEqual(hints("Kissen", "textile", detail: "Nimmt die Farbe an der Wand auf."), [])
    }
}

/// Fester Zufall, damit ein Fehler jedes Mal an derselben Stelle auftritt.
private struct Zufall {
    var state: UInt64
    mutating func next(_ limit: Int) -> Int {
        state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        return Int((state >> 33) % UInt64(limit))
    }
}

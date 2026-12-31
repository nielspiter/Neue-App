import SwiftData
import UIKit
import PhotoCore

/// Beispielräume für Bildschirmfotos (Startargumente, siehe `RootView.prepareScreenshotRun`). Im normalen Betrieb nie aufgerufen.
@MainActor
enum Seed {
    /// Löscht alle vorhandenen Räume und legt die Beispiele an.
    static func replace(with rooms: [SavedRoom], in context: ModelContext) {
        for old in (try? context.fetch(FetchDescriptor<SavedRoom>())) ?? [] { context.delete(old) }
        for room in rooms { context.insert(room) }
        Speicher.sichern(context)
    }

    /// Wohnzimmer in Arbeit und ein von Hand angelegtes Schlafzimmer.
    static func demo(showsColourTest: Bool = false) -> [SavedRoom] {
        guard let living = livingRoom(done: showsColourTest ? [] : [0, 1]) else { return [] }
        let sage = living.proposal?.palette.first { $0.hex == "#9DAA8F" }
        var draft = PaintDraft(hex: "#9DAA8F", name: sage?.name ?? "")
        draft.litres = 3.5
        draft.need = PaintNeed(wallLength: 470, height: 250)
        if showsColourTest {
            // Drei Tipps auf die Wand; die Farbe rechnet die Seite selbst, wie beim Nutzer.
            draft.points = [PaintPoint(x: 0.30, y: 0.30), PaintPoint(x: 0.24, y: 0.62), PaintPoint(x: 0.735, y: 0.60)]
            living.applyPaint(draft, preview: nil)
        } else {
            // Wand und Vorhänge sind fertig: Das neue Foto vom Stand zeigt genau das.
            living.applyPaint(draft, preview: nil)
            living.currentPhoto = photo("DemoProgress")
        }
        living.layout = plan()
        living.editedAt = Date()

        let bedroom = SavedRoom.manual(name: T("demo.room.2"), kind: "bedroom", budget: 500, photo: photo("DemoBedroom"))
        let steps: [(String, String, String, Int, Int, PhotoSpot)] = [
            (T("demo.bed.1"), T("demo.bed.1.d"), "textile", 50, 120, PhotoSpot(x: 32, y: 30)),
            (T("demo.bed.2"), T("demo.bed.2.d"), "decor", 30, 60, PhotoSpot(x: 74, y: 23)),
            (T("demo.bed.3"), T("demo.bed.3.d"), "light", 40, 90, PhotoSpot(x: 92, y: 48))
        ]
        add(steps, to: bedroom)
        bedroom.createdAt = Date().addingTimeInterval(-86_400 * 3)
        bedroom.editedAt = Date().addingTimeInterval(-86_400 * 2)
        return [living, bedroom]
    }

    /// Von Hand angelegtes Wohnzimmer ohne Schritt zum Streichen: vor, während und nach dem Weg auf die Einkaufsliste.
    static func ownWall(shot: String) -> [SavedRoom] {
        let room = SavedRoom.manual(name: T("demo.room.1"), kind: "living", budget: 500, photo: photo("DemoBefore"))
        let sage = DemoProposal.proposal?.palette.first { $0.hex == "#9DAA8F" }
        var draft = PaintDraft(hex: "#9DAA8F", name: sage?.name ?? "")
        draft.points = [PaintPoint(x: 0.30, y: 0.30), PaintPoint(x: 0.24, y: 0.62), PaintPoint(x: 0.735, y: 0.60)]
        if shot != "bedarf" {
            draft.need = PaintNeed(wallLength: 1400, height: 250)
            draft.litres = draft.need?.litres
        }
        room.applyPaint(draft, preview: nil, adds: shot.isEmpty)
        return [room]
    }

    /// Fertiges Wohnzimmer: Vorher und Nachher zeigen dasselbe Zimmer im selben Ausschnitt, alle fünf Schritte sind erledigt und bezahlt.
    static func finished() -> [SavedRoom] {
        guard let room = livingRoom(done: []) else { return [] }
        for index in 0..<room.stepCount { room.recordPrice((room.proposal?.changes[index].high ?? 0) - 5, at: index) }
        room.done = Set(0..<room.stepCount)
        room.afterPhoto = photo("DemoRoom")
        room.finishedAt = Date()
        return [room]
    }

    #if DEBUG
    /// Sonderfälle der Startseite, nur für Bildschirmfotos: `-seedStart wenig|voll|knick|schmal|ohnestelle|erledigt|ohnefoto|ueber`.
    static func start(_ state: String) -> [SavedRoom] {
        if state == "wenig" { return [SavedRoom.manual(name: T("demo.room.1"), kind: "living", budget: 800, photo: photo("DemoBefore"))] }
        guard let room = livingRoom(done: [0, 1]), var proposal = room.proposal else { return [] }
        room.currentPhoto = photo("DemoProgress")
        switch state {
        case "voll":
            // Zehn Schritte, der nächste mit langem Namen, und noch das alte Foto.
            proposal.changes += DemoProposal.proposal?.changes ?? []
            proposal.changes[2].title += ", " + proposal.changes[3].title
            room.budget = 2000
            room.currentPhoto = nil
        case "knick": proposal.changes[2].spot = PhotoSpot(x: 97, y: 60)
        case "schmal": room.budget = 2000
        case "ohnestelle": proposal.changes[2].spot = nil
        case "ueber": room.budget = 400
        case "erledigt":
            room.done = Set(proposal.changes.indices)
            room.currentPhoto = photo("DemoRoom")
        case "ohnefoto":
            room.photo = nil
            room.currentPhoto = nil
        default: break
        }
        room.proposal = proposal
        return [room]
    }
    #endif

    private static func add(_ steps: [(String, String, String, Int, Int, PhotoSpot)], to room: SavedRoom) {
        for (title, detail, kind, low, high, spot) in steps {
            room.addStep(InteriorProposal.Change(title: title, kind: kind, detail: detail, diy: true, priceMin: low, priceMax: high, minutes: 60, spot: spot))
        }
    }

    /// Wohnzimmer aus dem Beispiel-Vorschlag; Erledigtes ist gekauft und bezahlt.
    private static func livingRoom(done: Set<Int>) -> SavedRoom? {
        guard var proposal = DemoProposal.proposal else { return nil }
        for index in proposal.changes.indices where done.contains(index) && proposal.changes[index].isPurchase {
            proposal.changes[index].bought = true
            proposal.changes[index].paid = proposal.changes[index].high - 5
        }
        let room = SavedRoom(name: T("demo.room.1"), tool: .room, style: .japandi, budget: BeispielZimmer.budget,
                             photo: photo("DemoBefore"), proposal: proposal)
        room.done = done
        room.createdAt = Date().addingTimeInterval(-86_400 * 12)
        return room
    }

    /// Derselbe Raum von oben: Fenster links, Sofa an der Rückwand, runder Couchtisch auf dem Teppich, Kommode rechts in der Ecke.
    static func plan() -> RoomPlan {
        var plan = RoomPlan()
        plan.width = 470
        plan.length = 500
        func put(_ kind: PlanKind, _ x: Int, _ y: Int, _ width: Int, _ depth: Int) {
            let id = plan.add(kind)
            if let index = plan.items.firstIndex(where: { $0.id == id }) {
                plan.items[index].width = width
                plan.items[index].depth = depth
            }
            plan.move(id, x: x, y: y)
        }
        put(.window, 0, 182, 172, 10)
        put(.door, 380, 500, 90, 10)
        put(.rug, 250, 185, 260, 175)
        put(.sofa, 250, 55, 212, 90)
        put(.coffee, 250, 180, 82, 82)
        put(.dresser, 430, 35, 66, 44)
        return plan
    }

    private static func photo(_ name: String) -> Data? { UIImage(named: name)?.jpegData(compressionQuality: 0.85) }
}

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
        try? context.save()
    }

    /// Wohnzimmer in Arbeit und ein von Hand angelegtes Schlafzimmer.
    static func demo(showsColourTest: Bool = false) -> [SavedRoom] {
        guard let living = livingRoom(done: showsColourTest ? [] : [0, 1]) else { return [] }
        let sage = living.proposal?.palette.first { $0.hex == "#9DAA8F" }
        var draft = PaintDraft(hex: "#9DAA8F", name: sage?.name ?? "")
        draft.litres = 3.5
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
            (T("demo.bed.1"), T("demo.bed.1.d"), "textile", 50, 120, PhotoSpot(x: 15, y: 42)),
            (T("demo.bed.2"), T("demo.bed.2.d"), "light", 40, 90, PhotoSpot(x: 47, y: 45)),
            (T("demo.bed.3"), T("demo.bed.3.d"), "furniture", 60, 140, PhotoSpot(x: 79, y: 60))
        ]
        for (title, detail, kind, low, high, spot) in steps {
            bedroom.addStep(InteriorProposal.Change(title: title, kind: kind, detail: detail, diy: true, priceMin: low, priceMax: high, minutes: 60, spot: spot))
        }
        bedroom.createdAt = Date().addingTimeInterval(-86_400 * 3)
        bedroom.editedAt = Date().addingTimeInterval(-86_400 * 2)
        return [living, bedroom]
    }

    /// Fertiger Raum mit Vorher und Nachher.
    static func finished() -> [SavedRoom] {
        guard let room = livingRoom(done: [0, 1, 2, 3, 4]) else { return [] }
        room.afterPhoto = photo("DemoRoom")
        room.finishedAt = Date()
        return [room]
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
        put(.sofa, 255, 55, 212, 90)
        put(.coffee, 250, 180, 82, 82)
        put(.dresser, 430, 35, 66, 44)
        return plan
    }

    private static func photo(_ name: String) -> Data? { UIImage(named: name)?.jpegData(compressionQuality: 0.85) }
}

import SwiftUI
import PhotoCore

/// Nur noch eine Zone offen: welcher Ausschnitt des Fotos sie ganz zeigt, wie hoch er wird und ob das Schild einer geschafften Zone
/// darunter (im Beispiel der Boden) im Foto selbst Platz hat. Reine Rechnung (getestet).
struct LastZone: Equatable {
    /// Schild im Foto, in den Maßen des Ausschnitts.
    struct Label: Equatable {
        let zone: String
        let rect: CGRect
    }

    let box: PhotoBox
    let height: CGFloat
    /// `nil` = die geschaffte Zone steht wie die anderen als Fach unter oder über dem Foto.
    let label: Label?

    /// Niedriger wird das Foto nicht; dann rollt die Seite.
    static let least: CGFloat = 220
    /// So viel vom Foto kommt unter der Zone dazu, damit dort das Schild Platz hat.
    static let strip = 0.08
    /// Breiten des Schilds, die breiteste zuerst.
    static let labelWidths: [CGFloat] = [240, 210, 180]
    static let labelHeight: CGFloat = 36
    private static let margin: CGFloat = 8

    /// - Parameters:
    ///   - room: Platz für Foto und Fächer zusammen.
    ///   - shelves: Höhe aller Fächer samt Abstand.
    ///   - shelf: Höhe eines Fachs samt Abstand.
    ///   - isTidy: Ringsum steht das aufgeräumte Foto. Sonst sind geschaffte Nachbarn graue Flächen, davon soll nicht viel zu sehen sein.
    init(photo: CGSize, near: PhotoBox, done: [Zone], shelves: CGFloat, shelf: CGFloat, room: CGSize, nearest: CGFloat, isTidy: Bool) {
        if isTidy, let floor = done.first(where: { Self.isFloor($0, near: near) }) {
            let wider = PhotoBox(left: near.left, top: near.top, width: near.width, height: min(near.height + Self.strip, 1 - near.top))
            let tall = Self.height(photo: photo, box: wider, free: room.height - shelves + shelf, width: room.width, nearest: nearest, isTidy: true)
            let frame = CGSize(width: room.width, height: tall)
            let crop = FocusCrop(photo: photo, box: wider, frame: frame, nearest: nearest, showsAll: true)
            if let rect = Self.spot(floor, near: near, others: done.filter { $0.name != floor.name }, crop: crop, frame: frame) {
                box = wider
                height = tall
                label = Label(zone: floor.name, rect: rect)
                return
            }
        }
        box = near
        height = Self.height(photo: photo, box: near, free: room.height - shelves, width: room.width, nearest: nearest, isTidy: isTidy)
        label = nil
    }

    /// Mit Umriss, bis zum unteren Fotorand und tiefer als die offene Zone.
    private static func isFloor(_ zone: Zone, near: PhotoBox) -> Bool {
        guard zone.outline != nil, let area = zone.box else { return false }
        return area.bottom > 0.95 && isBelow(area, near)
    }

    /// Liegt die Mitte tiefer? Dann steht auch ihr Fach unter dem Foto.
    static func isBelow(_ area: PhotoBox, _ near: PhotoBox) -> Bool {
        area.top + area.height / 2 > near.top + near.height / 2
    }

    /// So hoch wie der freie Platz, mindestens so hoch, dass die Zone ganz hineinpasst, höchstens so hoch wie das Foto selbst.
    private static func height(photo: CGSize, box: PhotoBox, free: CGFloat, width: CGFloat, nearest: CGFloat, isTidy: Bool) -> CGFloat {
        let crop = PhotoCrop(size: photo)
        let most = width * CGFloat(crop.ratio)
        let zone = CGFloat(box.height * crop.full) * width
        var wanted = max(free, least)
        if !isTidy { wanted = min(wanted, max(zone * nearest / 0.8, least)) }
        wanted = max(wanted, zone / 0.96)
        return min(wanted, most)
    }

    /// Unten im Ausschnitt, möglichst breit und möglichst in der Mitte: ganz in der Fläche der geschafften Zone und neben der offenen.
    /// Was auf dem Boden steht (das Regal), reicht im aufgeräumten Foto weiter hinunter als seine Zone: Seine ganze Breite bleibt frei.
    private static func spot(_ zone: Zone, near: PhotoBox, others: [Zone], crop: FocusCrop, frame: CGSize) -> CGRect? {
        let whole = CGRect(origin: crop.offset, size: crop.size)
        let area = ZoneShape(zone: zone, whole: whole).path(in: whole)
        let open = crop.rect(of: near)
        let floorTop: Double = zone.box?.top ?? 1
        let standing: [CGRect] = others.compactMap(\.box).filter { $0.bottom > floorTop }.map { box in
            crop.rect(of: box).insetBy(dx: -margin, dy: 0)
        }
        let y = frame.height - margin - labelHeight
        for width in labelWidths {
            let middle = (frame.width - width) / 2
            for shift in [0, 20, 40, -20, -40] as [CGFloat] {
                let rect = CGRect(x: middle + shift, y: y, width: width, height: labelHeight)
                guard rect.minX >= margin, rect.maxX <= frame.width - margin, !rect.intersects(open) else { continue }
                guard !standing.contains(where: { $0.minX < rect.maxX && $0.maxX > rect.minX }) else { continue }
                let corners = [CGPoint(x: rect.minX, y: rect.minY), CGPoint(x: rect.maxX, y: rect.minY),
                               CGPoint(x: rect.minX, y: rect.maxY), CGPoint(x: rect.maxX, y: rect.maxY)]
                if corners.allSatisfy({ area.contains($0) }) { return rect }
            }
        }
        return nil
    }
}

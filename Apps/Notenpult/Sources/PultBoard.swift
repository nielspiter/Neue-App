import CoreGraphics
import Foundation
import UIKit

// Neue Gestaltung des Pults (`LookVariant.bold`): welche Notenzeilen dort stehen und wo Zahl, Note und Treppe liegen. Ohne Ansicht,
// damit es prüfbar ist.

/// Woraus das Pult seine Notenzeilen nimmt.
enum BoardSource: Equatable {
    /// Aus dem eigenen Blatt.
    case photos
    /// Leere Notenzeilen mit Taktzahlen, solange kein Blatt mit Abschnitten da ist.
    case bars
    /// Der heutige Abschnitt ist auf dem Blatt nicht verortet, oder der Ausschnitt zeigt andere Takte: bisherige Seite.
    case none

    static func of(_ piece: Piece, _ section: PieceSection) -> BoardSource {
        guard !(piece.photoFiles ?? []).isEmpty, SheetMarks.canMark(piece.sections) else { return .bars }
        return section.area != nil && section.showsItsBars ? .photos : .none
    }
}

/// Die Zeilen eines Abschnitts, die für das Pult infrage kommen.
struct BoardPart: Equatable {
    let id: UUID
    /// Höhen der Zeilen `first`, `first + 1` …
    let heights: [CGFloat]
    /// Nummer der ersten dieser Zeilen im Abschnitt, ab 0.
    var first = 0
    /// So viele Zeilen hat der ganze Abschnitt.
    let count: Int
}

/// Gezeigte Zeilen eines Abschnitts. Fehlt oben oder unten etwas, ist die Klammer dort offen.
struct BoardGroup: Identifiable, Equatable {
    let id: UUID
    let rows: Range<Int>
    let count: Int
    var isOpenTop: Bool { rows.lowerBound > 0 }
    var isOpenBottom: Bool { rows.upperBound < count }
}

/// Der heutige Abschnitt ganz, darüber die letzte Zeile davor und darunter die ersten danach, soweit Platz ist.
enum PultBoard {
    static let rowGap: CGFloat = 2
    static let groupGap: CGFloat = 8
    /// Mehr Zeilen wären auf einen Blick zu viel.
    static let most = 5
    /// Hier beginnen die Notenlinien, vom Rand des Bildschirms aus; davor stehen Klammer und Taktzahl.
    static let gutter: CGFloat = 46
    static let barsPerRow = 4

    /// Leer = nicht einmal die erste heutige Zeile passt.
    static func groups(before: BoardPart?, today: BoardPart, after: BoardPart?, limit: CGFloat) -> [BoardGroup] {
        var used: CGFloat = 0
        var end = 0
        while end < today.heights.count, end < most {
            let more: CGFloat = today.heights[end] + (end > 0 ? rowGap : 0)
            if used + more > limit { break }
            used += more
            end += 1
        }
        guard end > 0 else { return [] }
        var out = [BoardGroup(id: today.id, rows: today.first..<(today.first + end), count: today.count)]
        // Der heutige Abschnitt geht vor: Erst wenn er ganz da ist, kommen Nachbarn dazu.
        guard end == today.heights.count else { return out }
        var left = most - end
        if left > 0, let before, let last = before.heights.last, used + groupGap + last <= limit {
            used += groupGap + last
            left -= 1
            let row = before.first + before.heights.count - 1
            out.insert(BoardGroup(id: before.id, rows: row..<(row + 1), count: before.count), at: 0)
        }
        if let after {
            var stop = 0
            while stop < after.heights.count, left > 0 {
                let more: CGFloat = after.heights[stop] + (stop > 0 ? rowGap : groupGap)
                if used + more > limit { break }
                used += more
                left -= 1
                stop += 1
            }
            if stop > 0 { out.append(BoardGroup(id: after.id, rows: after.first..<(after.first + stop), count: after.count)) }
        }
        return out
    }

    /// Leere Notenzeilen, je vier Takte.
    static func rows(ofBars bars: Int) -> Int { (max(1, bars) + barsPerRow - 1) / barsPerRow }

    static func part(ofBars section: PieceSection, row: CGFloat) -> BoardPart {
        let count = rows(ofBars: section.bars)
        // Mehr als `most` zeigt das Pult nie; von davor zählt nur die letzte.
        return BoardPart(id: section.id, heights: Array(repeating: row, count: count), count: count)
    }

    /// Größe des ganzen Bildes, wenn seine Notenlinien von `gutter` bis zur Textkante reichen, und seine linke Kante.
    static func image(_ size: CGSize, _ staves: SheetStaves, width: CGFloat, margin: CGFloat) -> CGRect {
        let room: CGFloat = max(1, width - gutter - margin)
        let share = CGFloat(max(0.1, staves.right - staves.left))
        let wide: CGFloat = room / share
        let high: CGFloat = wide * size.height / max(size.width, 1)
        return CGRect(x: gutter - CGFloat(staves.left) * wide, y: 0, width: wide, height: high)
    }

    static func part(of section: PieceSection, _ size: CGSize, _ staves: SheetStaves, hiding today: PhotoArea? = nil, width: CGFloat, margin: CGFloat) -> BoardPart? {
        guard staves.isSure, let area = section.area else { return nil }
        let own = ownRows(staves, area, hiding: today)
        guard !own.isEmpty else { return nil }
        let high: CGFloat = image(size, staves, width: width, margin: margin).height
        let heights: [CGFloat] = staves.systems[own].map { CGFloat($0.upperBound - $0.lowerBound) * high }
        return BoardPart(id: section.id, heights: heights, first: own.lowerBound, count: staves.systems.count)
    }

    /// Wechselt der Abschnitt mitten in einer Zeile, gehört sie zu beiden Ausschnitten. Sie steht dann nur beim heutigen.
    static func ownRows(_ staves: SheetStaves, _ area: PhotoArea, hiding today: PhotoArea?) -> Range<Int> {
        let all = staves.systems.indices
        guard let today, today.pageIndex == area.pageIndex else { return all }
        let top: Double = max(0, area.top - 0.006), bottom: Double = min(1, area.bottom + 0.006)
        let isFree = staves.systems.map { system -> Bool in
            let middle: Double = top + (system.lowerBound + system.upperBound) / 2 * (bottom - top)
            return middle < today.top || middle > today.bottom
        }
        guard let first = isFree.firstIndex(of: true) else { return 0..<0 }
        let end = isFree[first...].firstIndex(of: false) ?? all.upperBound
        return first..<end
    }

    /// So hoch dürfen die Notenzeilen werden, damit Zahl, Treppe, Knopf und die beiden Zeilen darunter ohne Rollen Platz haben.
    /// `head`: Höhe des Titels; `scale`: wie viel größer die Schrift als üblich ist.
    static func limit(height: CGFloat, head: CGFloat, isSmall: Bool, scale: CGFloat) -> CGFloat {
        let texts: CGFloat = head + 22 + 37 + 35
        let below: CGFloat = isSmall ? 95 : 119
        let button: CGFloat = isSmall ? 62 : 66
        let air: CGFloat = 12
        return height - (texts + below) * scale - button - air - stairs(isSmall)
    }

    /// Mindesthöhe von Zahl und Treppe.
    static func stairs(_ isSmall: Bool) -> CGFloat { isSmall ? 132 : 176 }
}

/// Wo Zahl, Note und Treppe liegen: Die Zahl steht oben links, die Treppe steigt darunter vorbei nach rechts oben. Sie wird so flach,
/// dass weder eine Stufe noch die Note an die Zahl oder ihr Wort stößt.
struct StairsPlan: Equatable {
    /// Rahmen der Treppe ohne Beschriftung, von oben.
    let top: CGFloat
    let height: CGFloat
    /// Gewünschte Höhe der Note.
    let note: CGFloat
    /// „Ziel 120“ steht über der letzten Stufe; ist dort die Note oder die Zahl, unten auf der Zeile von „Start“.
    let isTargetAbove: Bool
    /// Obere Kante von „Ziel 120“.
    let targetY: CGFloat
    /// Obere Kante von „Start 64“.
    let startY: CGFloat

    static let label: CGFloat = 18
    static let least: CGFloat = 60

    /// `number`: Breite und Höhe von Zahl und Wort zusammen, oben links.
    init(count: Int, current: Int, size: CGSize, number: CGSize, note wanted: CGFloat, targetWidth: CGFloat) {
        let room: CGFloat = max(Self.least, size.height - Self.label)
        var found: (height: CGFloat, note: CGFloat)?
        search: for note in [wanted, 34, 28] where note <= wanted {
            var height = room
            while height >= Self.least {
                let g = Self.geometry(count, CGSize(width: size.width, height: height), note)
                if Self.isClear(g, top: room - height, current: current, number: number) {
                    found = (height, note)
                    break search
                }
                height -= 4
            }
        }
        let best = found ?? (height: Self.least, note: min(wanted, 28))
        height = best.height
        note = best.note
        top = room - best.height
        startY = room
        let g = Self.geometry(count, CGSize(width: size.width, height: best.height), best.note)
        let above: CGFloat = room - best.height + g.center(g.count - 1).y - 5 - Self.label
        let label = CGRect(x: size.width - targetWidth, y: above, width: targetWidth, height: Self.label)
        let taken = Self.box(g, top: room - best.height, step: current).insetBy(dx: -4, dy: -2)
        let figure = CGRect(origin: .zero, size: number).insetBy(dx: -8, dy: 0)
        isTargetAbove = above >= 0 && !label.intersects(taken) && !label.intersects(figure)
        targetY = isTargetAbove ? above : room
    }

    static func geometry(_ count: Int, _ size: CGSize, _ note: CGFloat) -> LadderGeometry {
        LadderGeometry(count: max(1, count), size: size, noteHeight: note, thickness: 4, hasLabels: false)
    }

    /// Platz, den die Note auf einer Stufe braucht.
    static func box(_ g: LadderGeometry, top: CGFloat, step: Int) -> CGRect {
        let foot = g.foot(step), wide: CGFloat = 22 * g.note / 42
        return CGRect(x: foot.x - wide / 2, y: top + foot.y - g.note, width: wide, height: g.note)
    }

    /// Unter der Zahl bleiben 8 Punkte frei, daneben 10.
    static func isClear(_ g: LadderGeometry, top: CGFloat, current: Int, number: CGSize) -> Bool {
        let edge: CGFloat = number.width + 10, floor: CGFloat = number.height + 8
        for index in 0..<g.count {
            let center = g.center(index)
            if center.x - g.lineWidth / 2 < edge, top + center.y - 2 < floor { return false }
        }
        let note = box(g, top: top, step: current)
        return note.minX >= edge || note.minY >= floor
    }
}

extension PieceStore {
    /// Schon gerechnete Ausschnitte. Sie bleiben gemerkt, damit beim Wechsel zwischen den Seiten nichts neu aufgebaut wird.
    func knownCrops(_ piece: Piece, _ sections: [PieceSection]) -> [UUID: SheetPicture] {
        var out: [UUID: SheetPicture] = [:]
        for section in sections {
            if let key = cropKey(piece, section), let known = crops[key] { out[section.id] = known }
        }
        return out
    }

    /// Die Ausschnitte dieser Abschnitte. Fehlt ein Foto, fehlt auch der Ausschnitt. `atOnce`: Bildschirmfotos, damit keines dazwischenkommt.
    func boardCrops(_ piece: Piece, _ sections: [PieceSection], atOnce: Bool) async -> [UUID: SheetPicture] {
        var out = knownCrops(piece, sections)
        var waiting: [(id: UUID, key: String)] = []
        var images: [UIImage] = []
        for section in sections where out[section.id] == nil {
            guard let area = section.area, let key = cropKey(piece, section), let page = photo(of: piece, page: area.pageIndex),
                  let image = SectionCrop.crop(page, area) else { continue }
            waiting.append((id: section.id, key: key))
            images.append(image)
        }
        guard !images.isEmpty else { return out }
        let ready: [SheetPicture]
        if atOnce { ready = images.map { SheetPicture($0) } } else { ready = await SheetPicture.all(images) }
        if crops.count + ready.count > 8 { crops = [:] }
        for (item, picture) in zip(waiting, ready) {
            crops[item.key] = picture
            out[item.id] = picture
        }
        return out
    }
}

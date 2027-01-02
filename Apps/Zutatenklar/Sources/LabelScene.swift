import CoreGraphics
import Foundation

// „Ergebnis“ in der neuen Gestaltung: das eigene Foto groß oben, jede auffällige Zutat darin angestrichen. Schutzregel: Fehlt die Stelle auch nur
// einer auffälligen Zutat, gibt es dieses Foto nicht. Sonst sähe die fehlende aus, als wäre sie unbedenklich.

/// Alle Striche auf dem Foto und der Ausschnitt, der sie zeigt. Reine Rechnung, getestet.
struct LabelScene: Equatable {
    /// Ein Strich je Zeile einer Zutat, in Bildpunkten des Fotos.
    struct Mark: Equatable {
        /// `IngredientResult.index`
        let index: Int
        let center: CGPoint
        let size: CGSize
        /// Neigung im Foto, im Bogenmaß.
        let angle: CGFloat

        /// Kasten um den geneigten Strich.
        var box: CGRect {
            let wide: CGFloat = abs(cos(angle)) * size.width + abs(sin(angle)) * size.height
            let high: CGFloat = abs(sin(angle)) * size.width + abs(cos(angle)) * size.height
            return CGRect(x: center.x - wide / 2, y: center.y - high / 2, width: wide, height: high)
        }
    }

    /// Lage des Fotos in der Ansicht: Punkte je Bildpunkt und die linke obere Ecke.
    struct Spot: Equatable {
        let scale: CGFloat
        let origin: CGPoint
    }

    let image: CGSize
    let marks: [Mark]
    /// Die gefundene Zutatenliste im Foto.
    let list: CGRect
    /// Übliche Höhe eines Wortes im Foto.
    let word: CGFloat
    /// Der Produktname dicht über der Liste. Er soll nicht hinter den runden Knöpfen liegen.
    var title: CGRect?

    /// Höchste Wortgröße in Ruhe und beim Hervorheben einer Zutat.
    static let restWord: CGFloat = 24
    static let focusWord: CGFloat = 30
    /// Kleiner erkennt man die Liste nicht wieder: Dann stehen die Zutaten als Ausschnitte da.
    static let leastWord: CGFloat = 8

    /// Nur bei vollständiger Liste und einem Urteil, das an einzelnen Zutaten hängt. Passt nur die Mischung nicht (Fleisch und Milch), steht
    /// stattdessen der Satz dazu da. „Passt nicht“ gilt auch bei unvollständiger Liste, darum wird sie hier eigens geprüft.
    static func isAllowed(_ results: [IngredientResult], reading: LabelReading, status: CheckStatus) -> Bool {
        guard Rules.isComplete(reading) else { return false }
        switch status {
        case .unclear: return true
        case .conflicts: return results.contains { $0.worst == .conflicts }
        case .fits, .incomplete: return false
        }
    }

    /// `nil`, wenn auch nur eine auffällige Zutat nicht sicher gefunden ist.
    static func make(_ results: [IngredientResult], words: [LabelWord], image: CGSize, name: String = "") -> LabelScene? {
        let flagged: [IngredientResult] = results.filter { $0.worst != .fits }
        guard !flagged.isEmpty, !words.isEmpty, image.width > 0, image.height > 0 else { return nil }
        let found = LabelFinder.find(LabelStrip.items(results), in: words)
        var marks: [Mark] = []
        for item in flagged {
            guard let rows = found[item.index], !rows.isEmpty else { return nil }
            for row in rows {
                guard let place = Self.mark(item.index, from: words[row.lowerBound], to: words[row.upperBound], image: image) else { return nil }
                marks.append(place)
            }
        }
        var list: CGRect = marks.reduce(CGRect.null) { $0.union($1.box) }
        for row in found.values.flatMap({ $0 }) {
            if let place = Self.mark(0, from: words[row.lowerBound], to: words[row.upperBound], image: image) { list = list.union(place.box) }
        }
        let heights: [CGFloat] = marks.map(\.size.height).sorted()
        let word: CGFloat = heights[heights.count / 2]
        return LabelScene(image: image, marks: marks, list: list, word: word,
                          title: Self.title(name, words: words, list: list, word: word, image: image))
    }

    /// Zeilen mit dem Produktnamen, höchstens fünf Wortzeilen über der Liste. Steht er woanders (Vorderseite), zählt er nicht.
    private static func title(_ name: String, words: [LabelWord], list: CGRect, word: CGFloat, image: CGSize) -> CGRect? {
        let wanted: String = letters(name)
        guard wanted.count >= 3 else { return nil }
        var box = CGRect.null
        for line in Dictionary(grouping: words, by: \.line).values {
            let text: String = letters(line.map(\.text).joined())
            guard text.count >= 3, text.contains(wanted) || wanted.contains(text), let first = line.first, let last = line.last,
                  let place = mark(0, from: first, to: last, image: image)?.box else { continue }
            guard place.midY < list.minY, list.minY - place.minY <= word * 5 else { continue }
            box = box.union(place)
        }
        return box.isNull ? nil : box
    }

    private static func letters(_ text: String) -> String {
        String(Lexicon.fold(text).filter { $0.isLetter || $0.isNumber })
    }

    private static func mark(_ index: Int, from first: LabelWord, to last: LabelWord, image: CGSize) -> Mark? {
        func point(_ share: CGPoint) -> CGPoint { CGPoint(x: share.x * image.width, y: share.y * image.height) }
        func length(_ a: CGPoint, _ b: CGPoint) -> CGFloat { hypot(b.x - a.x, b.y - a.y) }
        let topLeft: CGPoint = point(first.corner(0))
        let topRight: CGPoint = point(last.corner(1))
        let bottomRight: CGPoint = point(last.corner(2))
        let bottomLeft: CGPoint = point(first.corner(3))
        let wide: CGFloat = (length(topLeft, topRight) + length(bottomLeft, bottomRight)) / 2
        let high: CGFloat = (length(topLeft, bottomLeft) + length(topRight, bottomRight)) / 2
        let angle: CGFloat = atan2(topRight.y - topLeft.y, topRight.x - topLeft.x)
        guard wide > 0, high > 0, abs(angle) * 180 / .pi <= LabelStrip.mostTilt else { return nil }
        let middleX: CGFloat = (topLeft.x + topRight.x + bottomRight.x + bottomLeft.x) / 4
        let middleY: CGFloat = (topLeft.y + topRight.y + bottomRight.y + bottomLeft.y) / 4
        return Mark(index: index, center: CGPoint(x: middleX, y: middleY), size: CGSize(width: wide, height: high), angle: angle)
    }

    /// Ist die Schrift in diesem Feld noch zu erkennen?
    func isReadable(in area: CGSize) -> Bool {
        guard area.width > 0, area.height > 0 else { return false }
        return restScale(area) * word >= Self.leastWord
    }

    /// Ausschnitt für die Ansicht. In `area` (unter den Knöpfen, über der Karte) steht die ganze Liste, mindestens aber alle Striche;
    /// mit `selected` rückt diese Zutat näher heran.
    func spot(selected: Int?, view: CGSize, area: CGRect) -> Spot {
        let size: CGSize = area.size
        guard size.width > 0, size.height > 0 else { return Spot(scale: view.width / max(image.width, 1), origin: .zero) }
        let rest: CGFloat = restScale(size)
        if let selected {
            let own: CGRect = marks.filter { $0.index == selected }.reduce(CGRect.null) { $0.union($1.box) }
            if !own.isNull {
                let near: CGRect = own.insetBy(dx: -word, dy: -word)
                let scale: CGFloat = fit(near, size, word: Self.focusWord)
                if scale > rest { return spot(near, scale: scale, view: view, area: area) }
            }
        }
        return spot(restRegion(size), scale: rest, view: view, area: area)
    }

    private var flagged: CGRect { marks.reduce(CGRect.null) { $0.union($1.box) } }

    /// Die ganze Liste, wenn möglich mit dem Produktnamen darüber; wird die Schrift dafür zu klein, nur der Teil mit allen Strichen.
    private func restRegion(_ size: CGSize) -> CGRect {
        guard fit(list, size, word: Self.restWord) * word >= Self.leastWord + 2 else { return flagged }
        guard let title else { return list }
        let whole: CGRect = list.union(title)
        return fit(whole, size, word: Self.restWord) * word >= Self.leastWord ? whole : list
    }

    private func restScale(_ size: CGSize) -> CGFloat { fit(restRegion(size), size, word: Self.restWord) }

    private func fit(_ region: CGRect, _ size: CGSize, word most: CGFloat) -> CGFloat {
        guard region.width > 0, region.height > 0, word > 0 else { return 0 }
        // Mehr als ein Punkt je Bildpunkt wäre unscharf.
        return min(size.width / region.width, size.height / region.height, most / word, 1)
    }

    private func spot(_ region: CGRect, scale: CGFloat, view: CGSize, area: CGRect) -> Spot {
        let x: CGFloat = Self.slide(area.midX - region.midX * scale, image: image.width * scale, view: view.width,
                                    least: area.minX - region.minX * scale, most: area.maxX - region.maxX * scale)
        let y: CGFloat = Self.slide(area.midY - region.midY * scale, image: image.height * scale, view: view.height,
                                    least: area.minY - region.minY * scale, most: area.maxY - region.maxY * scale)
        return Spot(scale: scale, origin: CGPoint(x: x, y: y))
    }

    /// Mittig, dann so verschoben, dass das Foto die Ansicht möglichst füllt, aber nie so weit, dass etwas aus dem Feld rutscht.
    private static func slide(_ middle: CGFloat, image: CGFloat, view: CGFloat, least: CGFloat, most: CGFloat) -> CGFloat {
        var place: CGFloat = middle
        if image >= view { place = min(max(place, view - image), 0) }
        return min(max(place, min(least, most)), max(least, most))
    }
}

/// Wie viel Höhe bekommt das Foto? Es gibt nach, bis Urteil, Zutaten und Schutzhinweis ganz im ersten Bild stehen. Reine Rechnung, getestet.
enum PhotoRoom {
    /// Anteil der Höhe über den festen Knöpfen, den das Foto höchstens nimmt.
    static let share: CGFloat = 0.545
    /// So viel bleibt unter den runden Knöpfen mindestens vom Foto.
    static let least: CGFloat = 120
    /// So viel muss bleiben, damit auch „kein religiöses Urteil“ ins erste Bild rückt.
    static let roomy: CGFloat = 150

    /// Obere Kante der Karte.
    /// - Parameter need: Höhe von Urteil, Zutaten und Allergie-Hinweis.
    /// - Parameter note: Höhe des Hinweises „kein religiöses Urteil“, wenn er dazugehört.
    static func cardTop(height: CGFloat, bar: CGFloat, need: CGFloat, note: CGFloat?) -> CGFloat {
        let most: CGFloat = max(height * share, bar + least)
        if let note, height - need - note >= bar + roomy { return min(most, height - need - note) }
        return min(most, max(bar + least, height - need))
    }

    /// „Kein religiöses Urteil“ steht im ersten Bild, wenn es dort auch in der Ansicht mit Ausschnitten steht: bei wenigen Zutaten.
    static func showsNoteFirst(causes: Int, hasTraces: Bool, isWaiting: Bool) -> Bool {
        causes <= 2 || (causes == 3 && !hasTraces && !isWaiting)
    }
}

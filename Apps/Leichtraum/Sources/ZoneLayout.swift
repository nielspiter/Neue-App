import CoreGraphics

/// Wie sich die Zonen im Foto zeigen lassen. Reine Rechnung, ohne Ansicht (getestet).
enum ZoneLayout: Equatable {
    struct Band: Equatable {
        let zone: String
        let top: Double
        let height: Double
    }

    struct Placed: Equatable {
        let zone: String
        let box: PhotoBox
    }

    /// Zonen liegen übereinander: Streifen über die ganze Breite, zusammen das ganze Foto.
    case bands([Band])
    /// Zonen liegen auch nebeneinander: Flächen im Foto, entlang der Gegenstände oder als Rechtecke.
    case boxes([Placed])
    /// Lage unbekannt oder überlappend: nur das ganze Foto.
    case whole

    static func of(_ zones: [Zone]) -> ZoneLayout {
        let placed = zones.compactMap { zone in zone.box.map { Placed(zone: zone.name, box: $0) } }
        guard !placed.isEmpty, placed.count == zones.count, Set(zones.map(\.name)).count == zones.count else { return .whole }
        // Gezeichnete Umrisse grenzen genau aneinander, auch wenn sich ihre Rechtecke überschneiden.
        if zones.allSatisfy({ $0.outline != nil }) { return .boxes(placed) }
        for (index, first) in placed.enumerated() {
            for second in placed.dropFirst(index + 1) where overlap(first.box, second.box) > 0.1 { return .whole }
        }
        let sorted = placed.sorted { $0.box.top < $1.box.top }
        let stacked = zip(sorted, sorted.dropFirst()).allSatisfy { upper, lower in
            upper.box.bottom - lower.box.top <= 0.1 * min(upper.box.height, lower.box.height)
        }
        guard stacked else { return .boxes(placed) }
        // Grenze in der Mitte zwischen zwei Zonen, damit kein Stück Foto fehlt.
        var edges: [Double] = [0]
        for (upper, lower) in zip(sorted, sorted.dropFirst()) { edges.append((upper.box.bottom + lower.box.top) / 2) }
        edges.append(1)
        return .bands(sorted.enumerated().map { index, item in
            Band(zone: item.zone, top: edges[index], height: max(0, edges[index + 1] - edges[index]))
        })
    }

    /// Gemeinsame Fläche als Anteil der kleineren Zone.
    static func overlap(_ a: PhotoBox, _ b: PhotoBox) -> Double {
        let width = min(a.right, b.right) - max(a.left, b.left)
        let height = min(a.bottom, b.bottom) - max(a.top, b.top)
        guard width > 0, height > 0 else { return 0 }
        return width * height / max(min(a.width * a.height, b.width * b.height), 0.0001)
    }

    /// Wo im Foto die Zone liegt, für „Fang unten an“.
    enum Place { case top, middle, bottom, left, right, unknown }

    func place(of zone: String?) -> Place {
        switch self {
        case .whole:
            return .unknown
        case .bands(let bands):
            guard bands.count > 1, let index = bands.firstIndex(where: { $0.zone == zone }) else { return .unknown }
            if index == 0 { return .top }
            return index == bands.count - 1 ? .bottom : .middle
        case .boxes(let placed):
            guard let box = placed.first(where: { $0.zone == zone })?.box else { return .unknown }
            let x = box.left + box.width / 2, y = box.top + box.height / 2
            if x < 0.36 { return .left }
            if x > 0.64 { return .right }
            if y < 0.36 { return .top }
            return y > 0.64 ? .bottom : .middle
        }
    }
}

/// Der sichtbare Teil eines Fotos: höchstens so hoch wie im Entwurf (393 zu 480), sonst mittig beschnitten.
struct PhotoCrop: Equatable {
    static let tallest: Double = 480.0 / 393.0

    /// Höhe durch Breite des ganzen Fotos.
    let full: Double
    /// Höhe durch Breite des sichtbaren Teils.
    var ratio: Double { min(full, Self.tallest) }
    /// Anteil des Fotos, der sichtbar ist, und wo er beginnt.
    var share: Double { ratio / full }
    var start: Double { (1 - share) / 2 }

    init(size: CGSize) { full = size.width > 0 && size.height > 0 ? Double(size.height / size.width) : 1 }

    /// Das ganze Foto in den Maßen einer Ansicht, die nur den sichtbaren Teil zeigt.
    func whole(width: CGFloat) -> CGRect {
        let height = width * CGFloat(full)
        return CGRect(x: 0, y: -CGFloat(start) * height, width: width, height: height)
    }

    /// Lage im ganzen Foto umgerechnet auf den sichtbaren Teil.
    func visible(top: Double, height: Double) -> (top: Double, height: Double) {
        let from = min(1, max(0, (top - start) / share))
        let to = min(1, max(0, (top + height - start) / share))
        return (from, max(0, to - from))
    }
}

/// Kacheln in „Räume“ sind alle gleich hoch: Ein breiteres Foto wird in der Mitte ausgeschnitten.
enum TileFill {
    /// Breite, in der das Foto gezeichnet wird, damit es die Kachel füllt. `ratio` ist Höhe durch Breite des sichtbaren Fotos.
    static func width(ratio: Double, tile: CGSize) -> CGFloat {
        max(tile.width, tile.height / CGFloat(max(ratio, 0.01)))
    }

    /// Höhe eines flachen Fachs in der Kachel: höchstens 44 Punkt, und alle Fächer zusammen höchstens zwei Fünftel, damit das Foto erkennbar bleibt.
    static func shelf(tile: CGFloat, done: Int) -> CGFloat {
        done > 0 ? min(44, tile * 0.4 / CGFloat(done)) : 0
    }
}

/// Wo in der Ansicht das Schild einer Zone steht. Immer ganz im Bild.
struct ZoneSpot: Equatable {
    let x: CGFloat
    let y: CGFloat
    let width: CGFloat
    /// Das Schild hängt am rechten Rand seiner Zone.
    let isTrailing: Bool

    /// So viel Platz bekommt ein Schild mindestens.
    static let room: CGFloat = 150
    private static let margin: CGFloat = 8

    static func sign(_ zone: Zone, whole: CGRect, size: CGSize, room: CGFloat = ZoneSpot.room) -> ZoneSpot {
        let box = zone.box ?? PhotoBox(left: 0, top: 0, width: 1, height: 1)
        var wantedX = whole.minX + whole.width * CGFloat(box.left) + margin
        var wantedY = whole.minY + whole.height * CGFloat(box.top) + margin
        if let label = zone.label {
            wantedX = whole.minX + whole.width * CGFloat(label[0] / 100)
            wantedY = whole.minY + whole.height * CGFloat(label[1] / 100)
        }
        let edge = size.width - margin
        let start = max(margin, min(wantedX, edge - room))
        let end = min(edge, max(start + room, whole.minX + whole.width * CGFloat(box.right) - margin))
        let y = max(margin, min(wantedY, size.height - 44))
        return ZoneSpot(x: start, y: y, width: max(0, end - start), isTrailing: start < wantedX)
    }

    /// Platz je Schild bei sehr großer Schrift: mehr, solange sich dadurch keine zwei Schilder in die Quere kommen.
    static func largeRoom(_ zones: [Zone], whole: CGRect, size: CGSize) -> CGFloat {
        let wide: CGFloat = 230
        let spots = zones.map { sign($0, whole: whole, size: size, room: wide) }
        for (index, a) in spots.enumerated() {
            for b in spots.dropFirst(index + 1) where abs(a.y - b.y) < 56 && a.x < b.x + b.width && b.x < a.x + a.width { return room }
        }
        return wide
    }

    /// Der sichtbare Teil des Rechtecks einer Zone, für den Haken in der Mitte.
    static func middle(_ zone: Zone, whole: CGRect, size: CGSize) -> CGRect {
        let box = zone.box ?? PhotoBox(left: 0, top: 0, width: 1, height: 1)
        let area = CGRect(x: whole.minX + whole.width * CGFloat(box.left), y: whole.minY + whole.height * CGFloat(box.top),
                          width: whole.width * CGFloat(box.width), height: whole.height * CGFloat(box.height))
        let seen = area.intersection(CGRect(origin: .zero, size: size))
        return seen.isNull ? .zero : seen
    }
}

/// Ausschnitt um ein Ding oder eine Zone: so nah wie sinnvoll, nie über den Fotorand hinaus.
struct FocusCrop: Equatable {
    /// Größe, in der das ganze Foto gezeichnet wird, und seine Verschiebung im Rahmen.
    let size: CGSize
    let offset: CGPoint

    /// So weit darf vergrößert werden, damit das Foto scharf bleibt: höchstens gut zwei Punkte des Bildschirms je Bildpunkt, nie über 2,5-fach.
    static func nearest(pixels: CGFloat, width: CGFloat, display: CGFloat) -> CGFloat {
        let screen = max(width * display, 1)
        return min(2.5, max(1, 2.1 * pixels / screen))
    }

    /// - Parameter showsAll: Auch ein langes, schmales Ding ist von oben bis unten zu sehen.
    init(photo: CGSize, box: PhotoBox, frame: CGSize, nearest: CGFloat = 2.5, showsAll: Bool = false) {
        let ratio = photo.width > 0 && photo.height > 0 ? photo.height / photo.width : 1
        let width = max(frame.width, 1), height = max(frame.height, 1)
        let tall = height * 0.96 / max(CGFloat(box.height) * width * ratio, 1)
        let wide = 0.96 / max(CGFloat(box.width), 0.01)
        // Mindestens so groß, dass das Foto den Rahmen füllt.
        let fill = max(1, height / (width * ratio))
        // Ein langes, schmales Ding soll mindestens ein Viertel der Breite füllen, auch wenn es unten hinausläuft.
        let narrow: CGFloat = showsAll ? 0 : 0.24 / max(CGFloat(box.width), 0.01)
        let scale = max(fill, min(max(tall, narrow), wide, nearest))
        let drawn = CGSize(width: width * scale, height: width * scale * ratio)
        let boxHeight = CGFloat(box.height) * drawn.height
        let middleX = CGFloat(box.left + box.width / 2) * drawn.width
        // Passt es nicht ganz hinein, zählt der obere Teil.
        let top = boxHeight > height ? CGFloat(box.top) * drawn.height + height * 0.04 : CGFloat(box.top + box.height / 2) * drawn.height - height / 2
        size = drawn
        offset = CGPoint(x: -min(max(0, middleX - width / 2), drawn.width - width), y: -min(max(0, top), drawn.height - height))
    }

    func rect(of box: PhotoBox) -> CGRect {
        CGRect(x: offset.x + CGFloat(box.left) * size.width, y: offset.y + CGFloat(box.top) * size.height,
               width: CGFloat(box.width) * size.width, height: CGFloat(box.height) * size.height)
    }
}

/// Quadratischer Ausschnitt um ein Ding, für kleine Bilder in Listen.
struct ThumbCrop: Equatable {
    /// Größe, in der das ganze Foto gezeichnet wird, und seine Verschiebung im Quadrat.
    let size: CGSize
    let offset: CGPoint

    /// Kleinster Ausschnitt in Fotobreiten, der in dieser Größe noch scharf ist: höchstens anderthalb Punkte des Bildschirms je Bildpunkt.
    static func closest(pixels: CGFloat, side: CGFloat, display: CGFloat) -> CGFloat {
        let share = side * display / max(1.5 * pixels, 1)
        return min(0.3, max(0.11, share))
    }

    init(photo: CGSize, box: PhotoBox?, side: CGFloat, closest: CGFloat = 0.11) {
        let ratio = photo.width > 0 && photo.height > 0 ? photo.height / photo.width : 1
        let area = box ?? PhotoBox(left: 0, top: 0, width: 1, height: 1)
        let width = CGFloat(area.width), height = CGFloat(area.height) * ratio
        // Alles in Fotobreiten. Das Ding füllt das Quadrat; bei sehr langen Dingen mindestens zur Hälfte, sonst wären sie nur ein Strich.
        // Sehr kleine Dinge bekommen Umgebung, sonst wird das Bild unscharf.
        let near = min(1.12 * max(width, height), 2 * min(width, height))
        let edge = min(max(near, closest), min(1, ratio))
        let left = min(max(0, CGFloat(area.left) + width / 2 - edge / 2), 1 - edge)
        let top = min(max(0, CGFloat(area.top) * ratio + height / 2 - edge / 2), ratio - edge)
        let scale = side / edge
        size = CGSize(width: scale, height: scale * ratio)
        offset = CGPoint(x: -left * scale, y: -top * scale)
    }

    func rect(of box: PhotoBox) -> CGRect {
        CGRect(x: offset.x + CGFloat(box.left) * size.width, y: offset.y + CGFloat(box.top) * size.height,
               width: CGFloat(box.width) * size.width, height: CGFloat(box.height) * size.height)
    }
}

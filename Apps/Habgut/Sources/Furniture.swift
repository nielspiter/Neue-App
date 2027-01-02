import SwiftUI

/// Die Möbel im Modell der Wohnung. Jede Form ist ein eigenes, selbst berechnetes Bild (`Moebel` im Bilder-Katalog,
/// erzeugt mit `tools/bilder`). Die Rohwerte sind die Werte von `shape` in der Antwort der KI (SHAPES im Proxy).
enum Furniture: String, CaseIterable {
    case sofa, armchair, table, diningTable = "dining_table", shelf, tv, lamp, rug, bed, wardrobe, desk, laptop
    case dresser, stove, washer, jewelry, books, other

    /// Fläche eines Bildes in Metern, gemessen ab der Mitte des Stücks auf dem Boden.
    struct Box: Equatable {
        let left: CGFloat
        let top: CGFloat
        let width: CGFloat
        let height: CGFloat

        init(_ left: CGFloat, _ top: CGFloat, _ width: CGFloat, _ height: CGFloat) {
            self.left = left
            self.top = top
            self.width = width
            self.height = height
        }
    }

    /// Name im Bilder-Katalog; zwei Regale nebeneinander sind nicht mit denselben Büchern gefüllt.
    func asset(copy: Int = 0) -> String {
        switch self {
        case .sofa: return "m-sofa"
        case .armchair: return "m-sessel"
        case .table: return "m-tisch"
        case .diningTable: return "m-esstisch"
        case .shelf: return copy % 2 == 0 ? "m-regal" : "m-regal2"
        case .tv: return "m-tv"
        case .lamp: return "m-lampe"
        case .rug: return "m-teppich"
        case .bed: return "m-bett"
        case .wardrobe: return "m-schrank"
        case .desk: return "m-schreibtisch"
        case .laptop: return "m-laptop"
        case .dresser: return "m-kommode"
        case .stove: return "m-herd"
        case .washer: return "m-waschmaschine"
        case .jewelry: return "m-ring"
        case .books: return "m-buecher"
        case .other: return "m-kiste"
        }
    }

    /// Bild mit Bodenschatten (`m-sofa`).
    var picture: Box {
        switch self {
        case .sofa: return Box(-1.18, -0.849, 2.45, 1.32)
        case .armchair: return Box(-0.56, -0.884, 1.22, 1.29)
        case .table: return Box(-0.675, -0.514, 1.405, 0.87)
        case .diningTable: return Box(-0.835, -1.244, 1.895, 2.065)
        case .shelf: return Box(-0.435, -1.299, 1.255, 1.755)
        case .tv: return Box(-0.655, -1.129, 1.31, 0.535)
        case .lamp: return Box(-0.25, -1.174, 0.585, 1.415)
        case .rug: return Box(-1.26, -0.629, 2.52, 1.26)
        case .bed: return Box(-1.09, -1.489, 2.32, 2.39)
        case .wardrobe: return Box(-0.925, -1.484, 2.365, 2.105)
        case .desk: return Box(-0.755, -0.789, 1.735, 1.22)
        case .laptop: return Box(-0.245, -0.354, 0.53, 0.53)
        case .dresser: return Box(-0.565, -0.749, 1.375, 1.09)
        case .stove: return Box(-0.925, -0.859, 2.105, 1.34)
        case .washer: return Box(-0.32, -0.804, 0.87, 1.215)
        case .jewelry: return Box(-0.28, -0.449, 0.6, 0.63)
        case .books: return Box(-0.52, -0.424, 1.515, 0.645)
        case .other: return Box(-0.575, -0.509, 1.26, 0.905)
        }
    }

    /// Nur das Stück, ohne Schatten (`m-sofa-frei`): für Listen und für die rote Lücke.
    var body: Box {
        switch self {
        case .sofa: return Box(-1.06, -0.849, 2.12, 1.135)
        case .armchair: return Box(-0.455, -0.879, 0.91, 1.135)
        case .table: return Box(-0.58, -0.514, 1.16, 0.725)
        case .diningTable: return Box(-0.805, -1.239, 1.61, 1.85)
        case .shelf: return Box(-0.405, -1.299, 0.81, 1.42)
        case .tv: return Box(-0.655, -1.124, 1.31, 0.53)
        case .lamp: return Box(-0.235, -1.174, 0.505, 1.385)
        case .rug: return Box(-1.255, -0.629, 2.51, 1.245)
        case .bed: return Box(-0.965, -1.484, 1.93, 2.155)
        case .wardrobe: return Box(-0.855, -1.479, 1.71, 1.685)
        case .desk: return Box(-0.755, -0.789, 1.51, 1.035)
        case .laptop: return Box(-0.235, -0.349, 0.47, 0.505)
        case .dresser: return Box(-0.555, -0.744, 1.11, 0.875)
        case .stove: return Box(-0.925, -0.854, 1.85, 1.065)
        case .washer: return Box(-0.315, -0.799, 0.63, 1.01)
        case .jewelry: return Box(-0.215, -0.449, 0.43, 0.565)
        case .books: return Box(-0.425, -0.424, 1.37, 0.55)
        case .other: return Box(-0.57, -0.504, 1.14, 0.7)
        }
    }

    /// Kleine Sachen stehen im Modell etwas größer da, sonst erkennt sie niemand.
    var enlarged: CGFloat {
        switch self {
        case .desk: return 1.25
        case .laptop: return 1.45
        case .jewelry: return 1.15
        default: return 1
        }
    }

    /// Seite des Ausschnitts aus dem Raumfoto, als Anteil der kürzeren Fotoseite: eng um die Sache, Regal und Lampe ganz.
    var photoShare: CGFloat {
        switch self {
        case .sofa, .bed, .wardrobe, .diningTable, .stove: return 0.46
        case .desk, .rug: return 0.4
        case .shelf, .table, .dresser: return 0.38
        case .lamp, .armchair, .washer, .other: return 0.35
        case .tv: return 0.28
        case .laptop, .books, .jewelry: return 0.2
        }
    }

    /// Anteil für das Bild zum Vergleichen (neue Gestaltung). Auf einem Querfoto ist die Sache kleiner als auf einem Hochfoto, darum wird eine
    /// breite, niedrige enger ausgeschnitten. Was hoch oder sehr breit ist, wäre dann abgeschnitten.
    func twinShare(photo: CGSize) -> CGFloat {
        guard photo.width > photo.height else { return photoShare }
        switch self {
        case .sofa, .tv, .table, .dresser, .desk, .books: return photoShare * 0.7
        default: return photoShare
        }
    }

    /// Anteil für das kleine Bild in der Liste nach dem Foto (neue Gestaltung): etwas weiter, damit die ganze Sache zu sehen ist.
    var rowShare: CGFloat {
        switch self {
        case .rug: return 0.52
        case .sofa: return photoShare
        default: return photoShare * 1.1
        }
    }

    /// Platz an der Rückwand, wenn die KI keinen Ort genannt hat (0 = ganz links, 1 = ganz rechts).
    var usualPlace: CGFloat {
        switch self {
        case .shelf: return 0.14
        case .wardrobe: return 0.2
        case .armchair, .books: return 0.22
        case .stove: return 0.31
        case .bed: return 0.34
        case .sofa, .desk, .table, .rug: return 0.5
        case .laptop: return 0.55
        case .diningTable: return 0.6
        case .dresser, .washer: return 0.78
        case .other, .jewelry: return 0.84
        case .tv: return 0.85
        case .lamp: return 0.9
        }
    }

    /// Abstand von der Rückwand in Metern, wenn das Stück hinten steht.
    var backDepth: CGFloat {
        switch self {
        case .shelf: return 0.18
        case .dresser: return 0.26
        case .stove, .washer: return 0.32
        case .wardrobe: return 0.35
        case .jewelry, .laptop, .books, .other: return 0.4
        case .sofa: return 0.58
        case .armchair, .table: return 0.6
        case .desk, .diningTable, .lamp: return 0.95
        case .bed: return 1.12
        case .tv, .rug: return 0
        }
    }

    /// Höhe der Fläche, auf der etwas stehen kann.
    var topHeight: CGFloat? {
        switch self {
        case .desk, .diningTable: return 0.765
        case .dresser: return 0.86
        case .table: return 0.43
        default: return nil
        }
    }

    /// Steht das Stück vorn im Raum statt an der Rückwand?
    var standsInFront: Bool {
        switch self {
        case .table, .diningTable, .armchair, .books, .other: return true
        default: return false
        }
    }

    /// Davon zeigt das Modell bei mehreren Stücken zwei.
    var showsPair: Bool {
        switch self {
        case .shelf, .armchair, .wardrobe, .dresser, .lamp: return true
        default: return false
        }
    }

    /// Form ohne Angabe der KI (von Hand eingetragen oder ältere Liste): nach Warengruppe und Raum.
    static func of(_ category: ItemCategory, in room: RoomKind) -> Furniture {
        switch category {
        case .furniture:
            switch room {
            case .living, .other: return .sofa
            case .bedroom, .kids: return .bed
            case .kitchen: return .diningTable
            case .office: return .desk
            case .bathroom, .hallway: return .dresser
            case .basement, .garage: return .shelf
            }
        case .electronics: return room == .office ? .laptop : .tv
        case .appliance:
            switch room {
            case .bathroom, .basement, .garage, .hallway: return .washer
            default: return .stove
            }
        case .kitchenware: return .stove
        case .booksMedia: return .books
        case .tools: return .shelf
        case .decor: return .lamp
        case .textiles: return .rug
        case .clothing: return .wardrobe
        case .jewelryWatches: return .jewelry
        case .artCollectibles, .sportsLeisure, .kidsToys, .instruments, .other: return .other
        }
    }

    /// Form eines Eintrags: Angabe der KI, sonst die übliche für Art und Raum.
    static func of(_ item: Item, in room: RoomKind? = nil) -> Furniture {
        item.shape ?? of(item.category, in: room ?? item.room?.kind ?? .other)
    }
}

/// Farbe eines Stücks, soweit seine Bezeichnung sie nennt („Sofa, Stoff grau“). Sonst neutral: Habgut rät keine Farbe.
enum PieceColor: String, CaseIterable {
    case neutral, white, grey, black, beige, brown, wood, red, green, blue, yellow, orange, pink, purple

    /// Farbe aus dem Namen, in jeder der acht Sprachen. Die erste genannte Farbe zählt; Holz nur, wenn keine Farbe dasteht.
    static func of(_ name: String, kind: Furniture) -> PieceColor {
        let words = plain(name).split { !$0.isLetter }.map(String.init)
        for word in words {
            if let found = match(word) { return found }
        }
        return kind.canBeWood && words.contains(where: isWood) ? .wood : .neutral
    }

    /// Klein, ohne Akzente: „Weiß“ wird „weiss“, „żółty“ wird „zolty“.
    private static func plain(_ text: String) -> String {
        text.lowercased()
            .replacingOccurrences(of: "ß", with: "ss")
            .replacingOccurrences(of: "ł", with: "l")
            .folding(options: .diacriticInsensitive, locale: nil)
    }

    private static func match(_ word: String) -> PieceColor? {
        if let found = exact(word) { return found }
        for prefix in ["dunkel", "hell", "licht", "donker", "jasno", "ciemno"] where word.hasPrefix(prefix) {
            return exact(String(word.dropFirst(prefix.count)))
        }
        return nil
    }

    private static func exact(_ word: String) -> PieceColor? {
        for entry in stems {
            // Stamm mit Endung („graues“, „blanca“), aber nicht „Blaupunkt“.
            if entry.1.contains(where: { word.hasPrefix($0) && word.count <= $0.count + 3 }) { return entry.0 }
        }
        return words.first { $0.1.contains(word) }?.0
    }

    private static let stems: [(PieceColor, [String])] = [
        (.white, ["weiss", "blanc", "bianc", "branc", "bial"]),
        (.grey, ["grau", "gris", "grij", "grigi", "cinza", "cinzent", "szar", "anthrazit", "anthracit", "antracit", "antracyt"]),
        (.black, ["schwarz", "noir", "negr", "zwart", "czarn"]),
        (.beige, ["beige", "bezow", "kremow"]),
        (.brown, ["braun", "marron", "castanh", "bruin", "brazow"]),
        (.red, ["vermelh", "czerwon"]),
        (.green, ["grun", "groen", "zielon"]),
        (.blue, ["blau", "bleu", "azul", "niebiesk"]),
        (.yellow, ["gelb", "jaune", "amarill", "amarel", "giall", "zolt"]),
        (.orange, ["orange", "oranj", "naranj", "arancion", "laranj", "pomaranczow"]),
        (.pink, ["rozow"]),
        (.purple, ["violett", "fiolet", "morad"])
    ]

    /// Kurze Wörter nur ganz, sonst träfe „wit“ auch „with“ und „rot“ auch „Rotor“.
    private static let words: [(PieceColor, Set<String>)] = [
        (.white, ["white", "wit", "witte"]),
        (.grey, ["grey", "gray", "silber", "silbern", "silver"]),
        (.black, ["black", "nero", "nera", "neri", "nere", "preto", "preta", "pretos", "pretas"]),
        (.beige, ["creme", "cream", "bege", "crema"]),
        (.brown, ["brown", "brun", "brune", "bruns", "brunes"]),
        (.red, ["rot", "rote", "roter", "rotes", "roten", "red", "rouge", "rouges", "rojo", "roja", "rojos", "rojas",
                "rosso", "rossa", "rossi", "rosse", "rood", "rode"]),
        (.green, ["green", "vert", "verte", "verts", "vertes", "verde", "verdes", "verdi"]),
        (.blue, ["blue", "navy", "blu"]),
        (.yellow, ["yellow", "geel", "gele"]),
        (.pink, ["rosa", "rose", "pink", "roze"]),
        (.purple, ["lila", "purple", "violet", "viola", "paars", "paarse", "roxo", "roxa"])
    ]

    private static func isWood(_ word: String) -> Bool {
        if word.hasSuffix("holz") || word.hasPrefix("drewn") { return true }
        return ["holztisch", "holzregal", "holzbett", "holzschrank", "holzkommode", "eiche", "buche", "kiefer", "nussbaum",
                "wood", "wooden", "oak", "pine", "walnut", "beech", "bois", "chene", "madera", "roble", "legno", "rovere",
                "madeira", "carvalho", "hout", "houten", "eiken", "dab", "debowy", "debowe"].contains(word)
    }
}

extension Furniture {
    /// Hat dieses Stück eine Fläche, die eine Farbe annimmt (`m-sofa-farbe`)? Bildschirm, Schmuck und Bücher bleiben, wie sie sind.
    var takesColor: Bool {
        switch self {
        case .tv, .jewelry, .books: return false
        default: return true
        }
    }

    /// Farbe des Stücks auf dem Beispielfoto, wenn es dazu eine eigene Ebene gibt (`m-sofa-beispiel`: Kissen, Bücher, Tischholz).
    var sampleColor: PieceColor? {
        switch self {
        case .sofa: return .grey
        case .shelf: return .white
        case .table: return .wood
        default: return nil
        }
    }

    /// Holzfüße machen aus einem Stoffsofa kein Holzsofa.
    fileprivate var canBeWood: Bool {
        switch self {
        case .table, .diningTable, .shelf, .bed, .wardrobe, .desk, .dresser: return true
        default: return false
        }
    }
}

/// Ein Stück, das im Raum stehen soll.
struct RoomPiece: Identifiable, Equatable {
    let id: String
    let kind: Furniture
    /// Lage im Foto von links, 0 bis 1000.
    var spotX: Int?
    /// Zweites Stück desselben Eintrags.
    var copy = 0
    var copies = 1
    /// Weg oder beschädigt: Das Stück lässt nur seine rote Form zurück.
    var isHit = false
    /// Farbe laut Bezeichnung; nil nur in Bildern ohne echte Sachen (Begrüßung, leere Liste), dort bleibt alles blau.
    var color: PieceColor?
    /// Stück aus dem mitgelieferten Beispiel: Kissen und Bücher wie auf dem Beispielfoto. Bei eigenen Sachen rät Habgut sie nicht.
    var isSample = false

    static let limit = 7

    /// Die wertvollsten Sachen eines Raums; im Schadensfall kommen betroffene zuerst, damit keine Lücke fehlt.
    static func list(_ items: [Item], in room: RoomKind, hit: Set<UUID> = []) -> [RoomPiece] {
        let ordered = items.sorted {
            let first = hit.contains($0.id)
            let second = hit.contains($1.id)
            return first == second ? $0.totalRange.high > $1.totalRange.high : first
        }
        let hasShelf = items.contains { Furniture.of($0, in: room) == .shelf }
        var out: [RoomPiece] = []
        var guessed: Set<String> = []
        let sampleReasons = DemoInventory.reasons
        for item in ordered {
            let kind = Furniture.of(item, in: room)
            let isHit = hit.contains(item.id)
            // Bücher stehen schon im Regal.
            if kind == .books, hasShelf, !isHit { continue }
            // Geratene Formen nur einmal: Aus zehn Möbeln ohne Angabe werden nicht zehn Sofas.
            if item.shape == nil, !guessed.insert("\(kind.rawValue)-\(isHit)").inserted { continue }
            let color = PieceColor.of(item.name, kind: kind)
            let isSample = color == kind.sampleColor && sampleReasons.contains(item.aiReason)
            let copies = kind.showsPair ? min(item.count, 2) : 1
            for copy in 0..<copies {
                guard out.count < limit else { return out }
                out.append(RoomPiece(id: "\(item.id.uuidString)-\(copy)", kind: kind, spotX: item.spotX, copy: copy, copies: copies, isHit: isHit,
                                     color: color, isSample: isSample))
            }
        }
        return out
    }

    /// Die Stücke eines Raums mit einem bestimmten Eintrag, der immer dabei ist, auch im vollen Raum.
    static func list(around item: Item, among items: [Item], in room: RoomKind) -> [RoomPiece] {
        list(items, in: room, hit: [item.id]).map { piece in
            var piece = piece
            piece.isHit = false
            return piece
        }
    }

    /// Gehört das Stück zu diesem Eintrag?
    func belongs(to item: Item) -> Bool { id.hasPrefix(item.id.uuidString) }
}

/// Ein Stück an seinem Platz. Alle Maße in Metern.
struct PlacedPiece: Identifiable, Equatable {
    let piece: RoomPiece
    /// Mitte, von links.
    var x: CGFloat
    /// Abstand von der Rückwand.
    var depth: CGFloat
    /// Höhe über dem Boden (steht auf einem anderen Stück).
    var height: CGFloat = 0
    var scale: CGFloat = 1

    var id: String { piece.id }
    var left: CGFloat { x + piece.kind.body.left * scale }
    var right: CGFloat { left + piece.kind.body.width * scale }
}

/// Stellt die Stücke eines Raums auf: Fernseher an die Wand, Möbel in einer Reihe davor, Tisch und Teppich nach vorn.
enum RoomPlacement {
    static let edge: CGFloat = 0.1
    static let gap: CGFloat = 0.04
    /// Kleiner werden Möbel nicht; vorher fällt das günstigste Stück weg.
    static let smallest: CGFloat = 0.62

    /// In der Reihenfolge, in der gezeichnet wird: hinten zuerst.
    static func place(_ pieces: [RoomPiece], width: CGFloat) -> [PlacedPiece] {
        let hasBed = pieces.contains { $0.kind == .bed }
        let hasSofa = pieces.contains { $0.kind == .sofa }
        let hasTable = pieces.contains { $0.kind == .table } && !hasBed
        var wall: [RoomPiece] = []
        var rugs: [RoomPiece] = []
        var back: [RoomPiece] = []
        var front: [RoomPiece] = []
        var carried: [RoomPiece] = []
        for piece in pieces {
            switch piece.kind {
            case .tv: wall.append(piece)
            case .rug: rugs.append(piece)
            case .laptop, .jewelry: carried.append(piece)
            // Vor einem Bett ist kein Platz: Dann steht alles in einer Reihe.
            default: if piece.kind.standsInFront, !hasBed { front.append(piece) } else { back.append(piece) }
            }
        }
        var backRow = row(back, width: width) { $0.backDepth }
        // Der Teppich braucht den Platz unter dem Tisch.
        let frontRow = row(front, width: width) { kind in
            switch kind {
            case .diningTable: return hasSofa ? 2.4 : 2
            case .table: return 2.15
            default: return 2.1
            }
        }
        // Nichts da, worauf Laptop oder Ring liegen könnten: Dann stehen sie selbst an der Wand.
        if !carried.isEmpty, !(backRow + frontRow).contains(where: { $0.piece.kind.topHeight != nil }) {
            let ids = Set((back + carried).map(\.id))
            backRow = row(pieces.filter { ids.contains($0.id) }, width: width) { $0.backDepth }
            carried = []
        }
        var out = hang(wall, behind: backRow, width: width)
        let table = hasTable ? frontRow.first { $0.piece.kind == .table } : nil
        if let rug = rugs.first {
            let half = Furniture.rug.body.width / 2
            let wanted = table?.x ?? target(rug, width: width)
            out.append(PlacedPiece(piece: rug, x: clamp(wanted, edge + half, width - edge - half), depth: 2.25))
        }
        var standing = (backRow + frontRow).sorted { $0.depth < $1.depth }
        for piece in carried { put(piece, on: &standing) }
        return out + standing
    }

    /// Das vorderste Stück an einem Punkt des Bildes (in Metern der Breite, von links oben); Kleines trifft man auch knapp daneben.
    static func piece(at point: CGPoint, in placed: [PlacedPiece], wallHeight: CGFloat) -> PlacedPiece? {
        placed.last { piece in
            let box = piece.piece.kind.body
            let top = (wallHeight - piece.height) * Projection.height + piece.depth * Projection.depth + box.top * piece.scale
            let area = CGRect(x: piece.left, y: top, width: box.width * piece.scale, height: box.height * piece.scale)
            return area.insetBy(dx: min(0, (area.width - 0.6) / 2), dy: min(0, (area.height - 0.6) / 2)).contains(point)
        }
    }

    private static func target(_ piece: RoomPiece, width: CGFloat) -> CGFloat {
        let share = piece.spotX.flatMap { (0...1000).contains($0) ? CGFloat($0) / 1000 : nil } ?? piece.kind.usualPlace
        let size = piece.kind.body.width * piece.kind.enlarged
        return width * share + (CGFloat(piece.copy) - CGFloat(piece.copies - 1) / 2) * size
    }

    private static func clamp(_ value: CGFloat, _ low: CGFloat, _ high: CGFloat) -> CGFloat {
        low > high ? (low + high) / 2 : min(max(value, low), high)
    }

    /// Eine Reihe von links nach rechts ohne Überschneidung.
    private static func row(_ pieces: [RoomPiece], width: CGFloat, depth: (Furniture) -> CGFloat) -> [PlacedPiece] {
        var kept = pieces
        let free = width - edge * 2
        func needed() -> CGFloat {
            kept.reduce(0) { $0 + $1.kind.body.width * $1.kind.enlarged } + gap * CGFloat(max(kept.count - 1, 0))
        }
        // Die Stücke kommen nach Wert (Betroffene zuerst): Das letzte ist am ehesten entbehrlich.
        while kept.count > 1, free / needed() < smallest { kept.removeLast() }
        guard !kept.isEmpty else { return [] }
        let shrink = min(free / needed(), 1)
        let ordered = kept.enumerated().sorted {
            let first = target($0.element, width: width)
            let second = target($1.element, width: width)
            return first == second ? $0.offset < $1.offset : first < second
        }.map(\.element)

        var out = ordered.map { piece in
            PlacedPiece(piece: piece, x: target(piece, width: width), depth: depth(piece.kind), scale: piece.kind.enlarged * shrink)
        }
        var limit = edge
        for index in out.indices {
            if out[index].left < limit { out[index].x += limit - out[index].left }
            limit = out[index].right + gap * shrink
        }
        limit = width - edge
        for index in out.indices.reversed() {
            if out[index].right > limit { out[index].x -= out[index].right - limit }
            limit = out[index].left - gap * shrink
        }
        return out
    }

    /// Fernseher an die Wand, nicht hinter Regal oder Schrank.
    private static func hang(_ pieces: [RoomPiece], behind row: [PlacedPiece], width: CGFloat) -> [PlacedPiece] {
        var taken = row.filter { $0.piece.kind == .shelf || $0.piece.kind == .wardrobe }.map { ($0.left, $0.right) }
        var out: [PlacedPiece] = []
        for piece in pieces.prefix(2) {
            let half = piece.kind.body.width / 2
            let low = edge + half
            let high = width - edge - half
            let wanted = clamp(target(piece, width: width), low, high)
            var candidates = [wanted, low, high]
            for (left, right) in taken { candidates += [left - gap - half, right + gap + half] }
            func overlap(_ x: CGFloat) -> CGFloat {
                taken.reduce(0) { $0 + max(0, min($1.1, x + half) - max($1.0, x - half)) }
            }
            let usable = candidates.filter { $0 >= min(low, high) - 0.001 && $0 <= max(low, high) + 0.001 }
            let best = usable.min {
                let first = overlap($0)
                let second = overlap($1)
                return abs(first - second) < 0.001 ? abs($0 - wanted) < abs($1 - wanted) : first < second
            } ?? wanted
            out.append(PlacedPiece(piece: piece, x: best, depth: 0))
            taken.append((best - half, best + half))
        }
        return out
    }

    /// Laptop auf den Schreibtisch, Schmuck auf die Kommode; direkt danach gezeichnet.
    private static func put(_ piece: RoomPiece, on standing: inout [PlacedPiece]) {
        let wish: [Furniture] = piece.kind == .laptop ? [.desk, .diningTable, .table, .dresser] : [.dresser, .desk, .table, .diningTable]
        for kind in wish {
            guard let carrier = standing.firstIndex(where: { $0.piece.kind == kind }), let top = kind.topHeight else { continue }
            let base = standing[carrier]
            let already = standing.filter { $0.height > 0 && abs($0.depth - base.depth) < 0.01 && $0.x > base.left && $0.x < base.right }.count
            guard already < 2 else { continue }
            let size = piece.kind.enlarged * base.scale / kind.enlarged
            var new = PlacedPiece(piece: piece, x: base.x, depth: base.depth, height: top * base.scale, scale: size)
            // Das zweite Stück rückt zur Seite, aber nicht über die Kante.
            if already > 0 { new.x = base.right - piece.kind.body.width * size / 2 }
            standing.insert(new, at: carrier + 1 + already)
            return
        }
    }
}

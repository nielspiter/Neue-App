import SwiftUI
import UIKit

/// Farben der App: weiße Seite, ein Blau. Rot heißt nur „weg oder beschädigt“ und kommt sonst nirgends vor.
enum Tone {
    static let page = pair(0xFFFFFF, 0x0B0F15)
    /// Ruhige Fläche hinter runden Knöpfen, Feldern und Bildern ohne Foto.
    static let soft = pair(0xF2F5F9, 0x161D27)
    static let line = pair(0x1F4E8C, 0x8FB6EA)
    static let onLine = pair(0xFFFFFF, 0x0B1420)
    static let ink = pair(0x0F1E2E, 0xEDF2F8)
    static let mute = pair(0x56657A, 0xA2B0C2)
    static let rule = pair(0xE3E9F1, 0x222C39)
    /// Rand eines leeren Hakenkreises.
    static let quiet = pair(0x8494A9, 0x6C7F98)
    static let wall = pair(0xDDE6F1, 0x263649)
    static let floor = pair(0xF0F4F9, 0x182230)
    static let emptyWall = pair(0xF7F9FB, 0x111821)
    static let emptyFloor = pair(0xF2F5F9, 0x141C26)
    /// Mauern im Grundriss: etwas leichter als das Blau der Knöpfe.
    static let mauer = pair(0x5479AC, 0x6F95C8)
    static let edge = pair(0xC6D3E4, 0x31445B)
    static let hit = pair(0xC22F25, 0xFF9A8F)
    static let hitSoft = pair(0xF9CFCA, 0x4A2422)

    /// Farbe eines Stücks bei vollem Licht; Schatten kommen aus dem Bild. In beiden Aussehen gleich, wie das Möbel selbst.
    static func piece(_ color: PieceColor) -> Color {
        let hex: UInt32
        switch color {
        case .neutral: hex = 0xC9D1DB
        case .white: hex = 0xF6F7F9
        case .grey: hex = 0xA6A9AE
        case .black: hex = 0x3C4046
        case .beige: hex = 0xDDCFB9
        case .brown: hex = 0x8C6449
        case .wood: hex = 0xC39A70
        // Dunkles Weinrot: Das helle Rot gehört allein den roten Lücken.
        case .red: hex = 0x7F4448
        case .green: hex = 0x86A088
        case .blue: hex = 0x5F86B4
        case .yellow: hex = 0xE2C36C
        case .orange: hex = 0xD5925C
        case .pink: hex = 0xDDB2B8
        case .purple: hex = 0x9385B5
        }
        return Color(uiColor: ui(hex))
    }

    private static func pair(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? ui(dark) : ui(light) })
    }

    private static func ui(_ hex: UInt32) -> UIColor {
        UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }
}

/// Blick schräg von oben: ein Meter Tiefe und ein Meter Höhe werden kürzer gezeichnet als ein Meter Breite.
enum Projection {
    static let depth: CGFloat = 0.743
    static let height: CGFloat = 0.669
    static let wallHeight: CGFloat = 2
    static let roomDepth: CGFloat = 3.4
    /// Einzelner Raum mit Mauer (`RoomFrame`): etwas flacher, damit darunter Platz bleibt.
    static let frameWall: CGFloat = 1.9
    static let frameDepth: CGFloat = 3.15

    /// Höhe eines Raums im Bild, in Metern der Breite.
    static func pictureHeight(wall: CGFloat = wallHeight, depth: CGFloat = roomDepth) -> CGFloat {
        wall * height + depth * self.depth
    }
}

/// Rechnet aus Räumen einen Grundriss: zwei bis drei Räume je Reihe, große Räume breiter.
enum PlanLayout {
    /// Mauerstärke in Punkt.
    static let wall: CGFloat = 3
    static let rowGap: CGFloat = 10
    /// Platz unter jedem Raum für Name und Wert.
    static let label: CGFloat = 44
    /// Dasselbe bei sehr großer Schrift.
    static let largeLabel: CGFloat = 66

    /// Breite eines Raums in Metern.
    static func width(_ kind: RoomKind) -> CGFloat {
        switch kind {
        case .living: return 5.2
        case .bedroom: return 4.8
        case .garage, .basement, .kids: return 4.4
        case .office, .other: return 4
        case .kitchen: return 3.6
        case .bathroom: return 2.8
        case .hallway: return 2.4
        }
    }

    static func weight(_ kind: RoomKind) -> Double {
        switch kind {
        case .living: return 1.4
        case .garage: return 1.3
        case .bedroom: return 1.2
        case .kitchen, .kids, .basement: return 1.1
        case .office, .other: return 1
        case .bathroom: return 0.8
        case .hallway: return 0.7
        }
    }

    /// Verteilt die Räume auf Reihen (Nummern der Räume je Reihe), höchstens `most` nebeneinander.
    static func rows(_ weights: [Double], most: Int = 3) -> [[Int]] {
        var out: [[Int]] = []
        var row: [Int] = []
        var sum = 0.0
        for (index, weight) in weights.enumerated() {
            if row.count >= most || (row.count == 2 && sum + weight > 2.7) {
                out.append(row)
                row = []
                sum = 0
            }
            row.append(index)
            sum += weight
        }
        if !row.isEmpty { out.append(row) }
        // Kein einzelner Raum am Ende, wenn darüber drei stehen.
        if out.count > 1, out[out.count - 1].count == 1, out[out.count - 2].count == 3 {
            let moved = out[out.count - 2].removeLast()
            out[out.count - 1].insert(moved, at: 0)
        }
        return out
    }

    /// Lage aller Räume, in der Reihenfolge von `kinds`.
    struct Drawing: Equatable {
        /// Raum ohne Mauer und ohne Beschriftung.
        var rooms: [CGRect] = []
        /// Fläche zum Antippen, mit Beschriftung.
        var cells: [CGRect] = []
        /// Reihen mit ihrer Mauer.
        var rows: [CGRect] = []
        /// Punkte je Meter für jeden Raum.
        var scales: [CGFloat] = []
        var height: CGFloat = 0
    }

    static func drawing(_ kinds: [RoomKind], width: CGFloat, labels: Bool = true, large: Bool = false,
                        picture: CGFloat = Projection.pictureHeight()) -> Drawing {
        var out = Drawing()
        guard !kinds.isEmpty, width > 60 else { return out }
        out.rooms = [CGRect](repeating: .zero, count: kinds.count)
        out.cells = out.rooms
        out.scales = [CGFloat](repeating: 1, count: kinds.count)
        let named = large ? largeLabel : label
        let foot = labels ? named : 0
        let gap = labels ? rowGap : 0
        var y: CGFloat = 0
        // Große Namen brauchen breite Räume.
        for row in rows(kinds.map(weight), most: large ? 2 : 3) {
            let metres = row.reduce(CGFloat(0)) { $0 + self.width(kinds[$1]) }
            let free = width - wall * CGFloat(row.count + 1)
            // Ein einzelner Raum wird breiter statt riesig.
            let scale = min(free / metres, max(44, width / 8))
            let height = picture * scale
            var x = wall
            for index in row {
                let share = free * self.width(kinds[index]) / metres
                out.rooms[index] = CGRect(x: x, y: y + wall, width: share, height: height)
                out.cells[index] = CGRect(x: x - wall, y: y, width: share + wall, height: wall + height + foot)
                out.scales[index] = scale
                x += share + wall
            }
            out.rows.append(CGRect(x: 0, y: y, width: width, height: wall + height))
            y += wall + height + foot + gap
        }
        out.height = y - gap
        return out
    }
}

/// Was der Grundriss über einen Raum wissen muss.
struct PlanRoom: Identifiable, Equatable {
    var id: UUID
    var kind: RoomKind
    var name: String
    /// Zweite Zeile, z. B. "2.500–4.300 €".
    var value: String
    var pieces: [RoomPiece]
    var isEmpty: Bool

    /// Im Schadensfall: etwas in diesem Raum ist weg oder beschädigt.
    var isHit: Bool { pieces.contains(where: \.isHit) }

    init(room: Room, value: String? = nil, hit: Set<UUID> = []) {
        id = room.id
        kind = room.kind
        name = room.name
        isEmpty = room.items.isEmpty
        self.value = value ?? Self.valueText(room)
        pieces = RoomPiece.list(room.items, in: room.kind, hit: hit)
    }

    /// - Parameter colors: Farben für ein Bild mit Beispielsachen; ohne Angabe bleibt die Zeichnung blau.
    init(kind: RoomKind, name: String = "", value: String = "", pieces: [Furniture] = [], colors: [Furniture: PieceColor]? = nil) {
        id = UUID()
        self.kind = kind
        self.name = name
        self.value = value
        self.pieces = pieces.enumerated().map { piece in
            let color = colors.map { $0[piece.element] ?? PieceColor.neutral }
            let isSample = color != nil && color == piece.element.sampleColor
            return RoomPiece(id: "\(kind.rawValue)-\(piece.offset)", kind: piece.element, color: color, isSample: isSample)
        }
        isEmpty = pieces.isEmpty
    }

    static func valueText(_ room: Room) -> String {
        let totals = room.totals
        if room.items.isEmpty { return T("room.empty") }
        return totals.all.isZero ? T("value.none") : totals.sumText
    }
}

/// Ein Möbelstück als Bild in seiner wahren Größe; `scale` = Punkte je Meter. Weg: nur noch die rote Form.
struct PieceView: View {
    let placed: PlacedPiece
    let scale: CGFloat
    /// Lage der Bodenlinie der Rückwand im Raum.
    let floorLine: CGFloat

    var body: some View {
        let kind = placed.piece.kind
        let hit = placed.piece.isHit
        let box = hit ? kind.body : kind.picture
        let size = placed.scale * scale
        let left = placed.x * scale + box.left * size
        let top = floorLine + placed.depth * Projection.depth * scale - placed.height * Projection.height * scale + box.top * size
        Group {
            if hit {
                MissingShape(asset: kind.asset(copy: placed.piece.copy))
            } else {
                Image(kind.asset(copy: placed.piece.copy)).resizable().interpolation(.high)
                    .overlay(alignment: .topLeading) { tint(kind, size) }
            }
        }
        .frame(width: box.width * size, height: box.height * size)
        .offset(x: left, y: top)
    }

    /// Bezug, Holz oder Lack in der erkannten Farbe, genau über dem Stück; der Bodenschatten bleibt.
    @ViewBuilder private func tint(_ kind: Furniture, _ size: CGFloat) -> some View {
        if let color = placed.piece.color, kind.takesColor {
            let asset = kind.asset(copy: placed.piece.copy)
            ColorLayer(asset: asset, color: color)
                .overlay { if placed.piece.isSample { Image("\(asset)-beispiel").resizable().interpolation(.high) } }
                .frame(width: kind.body.width * size, height: kind.body.height * size)
                .offset(x: (kind.body.left - kind.picture.left) * size, y: (kind.body.top - kind.picture.top) * size)
        }
    }
}

/// Farbfläche eines Stücks (`m-sofa-farbe`, Graustufen mit Licht und Schatten), eingefärbt.
struct ColorLayer: View {
    let asset: String
    let color: PieceColor

    var body: some View {
        Image("\(asset)-farbe").resizable().interpolation(.high).colorMultiply(Tone.piece(color))
    }
}

/// Umriss eines Stücks, das nicht mehr da ist.
struct MissingShape: View {
    let asset: String
    var line: CGFloat = 1.1

    var body: some View {
        ZStack {
            ForEach(0..<8, id: \.self) { step in
                let angle = Double(step) * .pi / 4
                form.foregroundStyle(Tone.hit).offset(x: CGFloat(cos(angle)) * line, y: CGFloat(sin(angle)) * line)
            }
            form.foregroundStyle(Tone.hitSoft)
        }
    }

    private var form: some View {
        Image("\(asset)-frei").renderingMode(.template).resizable().interpolation(.high)
    }
}

/// Ein Raum schräg von oben: Rückwand, Boden, Möbel. Füllt genau die Fläche, die er bekommt.
struct RoomModel: View {
    let pieces: [PlacedPiece]
    /// Punkte je Meter.
    let scale: CGFloat
    var isEmpty = false
    var wallHeight = Projection.wallHeight
    /// Wie viele Stücke schon da sind (für das Hereinkommen nach dem Foto); nil = alle.
    var arrived: Set<String>?
    /// Nur diese Stücke stehen kräftig da, alle anderen blass; nil = alle kräftig.
    var focus: Set<String>?

    var body: some View {
        let floorLine = wallHeight * Projection.height * scale
        ZStack(alignment: .topLeading) {
            VStack(spacing: 0) {
                Rectangle().fill(isEmpty ? Tone.emptyWall : Tone.wall).frame(height: floorLine)
                Rectangle().fill(isEmpty ? Tone.emptyFloor : Tone.floor)
            }
            if !isEmpty { Tone.edge.frame(height: 1).offset(y: floorLine) }
            ForEach(pieces) { placed in
                let isHere = arrived?.contains(placed.id) ?? true
                PieceView(placed: placed, scale: scale, floorLine: floorLine)
                    .offset(y: isHere ? 0 : -16)
                    .opacity(isHere ? strength(placed) : 0)
            }
        }
        .accessibilityHidden(true)
    }

    private func strength(_ placed: PlacedPiece) -> Double {
        guard let focus else { return 1 }
        return focus.contains(placed.id) ? 1 : 0.24
    }
}

/// Plus in einem leeren Raum: hier fehlt noch ein Foto.
struct PlusMark: View {
    var body: some View {
        Image(systemName: "plus")
            .font(.system(size: 18, weight: .medium))
            .foregroundStyle(Tone.line)
            .frame(width: 42, height: 42)
            .background(Tone.page, in: Circle())
            .overlay(Circle().stroke(Tone.line, lineWidth: 1.6))
    }
}

/// Ein einzelner Raum mit seiner Mauer, so breit wie die Seite: Raumseite, Gegenstand und leere Liste.
struct RoomFrame: View {
    let pieces: [RoomPiece]
    /// Breite des Raums in Metern; mehr Meter = kleinere Möbel und ein flacheres Bild.
    var metres: CGFloat = 5.2
    var focus: Set<String>?
    var isEmpty = false
    /// Antippen: das getroffene Stück oder nil.
    var onTap: ((RoomPiece?) -> Void)?

    var body: some View {
        if let onTap {
            picture.overlay { tapArea(onTap) }
        } else {
            picture
        }
    }

    private var placed: [PlacedPiece] { RoomPlacement.place(pieces, width: metres) }

    private var picture: some View {
        Color.clear
            .aspectRatio(metres / Projection.pictureHeight(wall: Projection.frameWall, depth: Projection.frameDepth), contentMode: .fit)
            .overlay {
                GeometryReader { proxy in
                    RoomModel(pieces: placed, scale: proxy.size.width / metres, isEmpty: isEmpty, wallHeight: Projection.frameWall, focus: focus)
                }
            }
            .overlay { if isEmpty { PlusMark() } }
            .clipped()
            .padding(.top, PlanLayout.wall)
            .padding(.horizontal, PlanLayout.wall)
            // Der Rand ist die Mauer: oben und seitlich, vorn offen wie im Grundriss.
            .background(Tone.mauer)
            .accessibilityHidden(true)
    }

    private func tapArea(_ action: @escaping (RoomPiece?) -> Void) -> some View {
        GeometryReader { proxy in
            Color.clear.contentShape(Rectangle())
                .onTapGesture { location in
                    let scale = max((proxy.size.width - PlanLayout.wall * 2) / metres, 1)
                    let point = CGPoint(x: (location.x - PlanLayout.wall) / scale, y: (location.y - PlanLayout.wall) / scale)
                    action(RoomPlacement.piece(at: point, in: placed, wallHeight: Projection.frameWall)?.piece)
                }
        }
        .accessibilityHidden(true)
    }
}

/// Die Wohnung als Modell. Erfasste Räume haben Möbel, leere ein Plus.
struct FloorPlanView: View {
    let rooms: [PlanRoom]
    /// Name und Wert unter jedem Raum.
    var labels = true
    /// Große Namen und Werte, dafür höchstens zwei Räume nebeneinander.
    var large = false
    /// Leere Räume laden zum Fotografieren ein (nicht in der Schadensakte und nicht in reinen Bildern).
    var showsPlus = true
    var isPicture = false
    var onTap: (UUID) -> Void = { _ in }

    var body: some View {
        PlanStack(kinds: rooms.map(\.kind), labels: labels, large: large) {
            ForEach(rooms) { room in
                if isPicture { cell(room) } else { button(room) }
            }
        }
        .overlay { Walls(kinds: rooms.map(\.kind), labels: labels, large: large).allowsHitTesting(false).accessibilityHidden(true) }
    }

    private func button(_ room: PlanRoom) -> some View {
        Button { onTap(room.id) } label: { cell(room).contentShape(Rectangle()) }
            .buttonStyle(PressDim())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(room.isEmpty && showsPlus ? T("plan.a11y.empty", room.name) : "\(room.name), \(room.value)")
            .accessibilityAddTraits(room.isHit ? [.isButton, .isSelected] : .isButton)
            .accessibilityIdentifier("plan.\(room.kind.rawValue)")
    }

    private func cell(_ room: PlanRoom) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            GeometryReader { proxy in picture(room, size: proxy.size) }
                .padding(.leading, PlanLayout.wall)
                .padding(.top, PlanLayout.wall)
                .clipped()
            if labels { label(room) }
        }
    }

    private func picture(_ room: PlanRoom, size: CGSize) -> some View {
        let scale = max(size.height / Projection.pictureHeight(), 1)
        return ZStack {
            RoomModel(pieces: RoomPlacement.place(room.pieces, width: size.width / scale), scale: scale, isEmpty: room.isEmpty)
            if room.isEmpty, showsPlus { PlusMark() }
        }
    }

    private func label(_ room: PlanRoom) -> some View {
        let height = large ? PlanLayout.largeLabel : PlanLayout.label
        let biggest: DynamicTypeSize = large ? .accessibility1 : .xLarge
        return VStack(alignment: .leading, spacing: 1) {
            Text(room.name).font(.subheadline.weight(.semibold)).foregroundStyle(Tone.ink)
            Text(room.value).font(.footnote).foregroundStyle(room.isHit ? Tone.hit : Tone.mute)
        }
        .lineLimit(1)
        .minimumScaleFactor(large ? 0.5 : 0.7)
        .dynamicTypeSize(...biggest)
        .padding(.trailing, 6)
        .frame(maxWidth: .infinity, minHeight: height, maxHeight: height, alignment: .leading)
    }
}

/// Ordnet die Räume wie im Grundriss an; die Höhe folgt aus der Breite.
struct PlanStack: Layout {
    let kinds: [RoomKind]
    let labels: Bool
    let large: Bool
    /// Höhe eines Raums in Metern der Breite.
    var picture: CGFloat = Projection.pictureHeight()

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = min(proposal.width ?? 353, 4_000)
        return CGSize(width: width, height: PlanLayout.drawing(kinds, width: width, labels: labels, large: large, picture: picture).height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let drawing = PlanLayout.drawing(kinds, width: bounds.width, labels: labels, large: large, picture: picture)
        for (index, view) in subviews.enumerated() where drawing.cells.indices.contains(index) {
            let cell = drawing.cells[index]
            view.place(at: CGPoint(x: bounds.minX + cell.minX, y: bounds.minY + cell.minY), anchor: .topLeading,
                       proposal: ProposedViewSize(cell.size))
        }
    }
}

/// Mauern: je Reihe oben und zwischen den Räumen, vorn offen. Liegen über den Möbeln, damit nichts darüber ragt.
private struct Walls: View {
    let kinds: [RoomKind]
    let labels: Bool
    let large: Bool

    var body: some View {
        Canvas { context, size in
            let drawing = PlanLayout.drawing(kinds, width: size.width, labels: labels, large: large)
            var path = Path()
            let wall = PlanLayout.wall
            for row in drawing.rows {
                path.addRect(CGRect(x: 0, y: row.minY, width: row.width, height: wall))
                path.addRect(CGRect(x: 0, y: row.minY, width: wall, height: row.height))
            }
            for room in drawing.rooms {
                path.addRect(CGRect(x: room.maxX, y: room.minY - wall, width: wall, height: room.height + wall))
            }
            context.fill(path, with: .color(Tone.mauer))
        }
    }
}

/// Ein Raum über die ganze Breite (Begrüßung und „Raum erfasst“). Die Höhe folgt aus der Breite.
struct RoomStage: View {
    let pieces: [PlacedPiece]
    /// Breite des Raums in Metern.
    let metres: CGFloat
    var wallHeight = Projection.wallHeight
    var depth = Projection.roomDepth
    var arrived: Set<String>?
    /// Wort in der Lücke des ersten betroffenen Stücks.
    var missingWord: String?

    var body: some View {
        let ratio = metres / Projection.pictureHeight(wall: wallHeight, depth: depth)
        Color.clear
            .aspectRatio(ratio, contentMode: .fit)
            .overlay {
                GeometryReader { proxy in
                    let scale = proxy.size.width / metres
                    ZStack(alignment: .topLeading) {
                        RoomModel(pieces: pieces, scale: scale, wallHeight: wallHeight, arrived: arrived)
                        if let missingWord, let gone = pieces.first(where: \.piece.isHit) {
                            word(missingWord, gone, scale)
                        }
                    }
                }
            }
            .accessibilityHidden(true)
    }

    private func word(_ text: String, _ gone: PlacedPiece, _ scale: CGFloat) -> some View {
        let box = gone.piece.kind.body
        let size = gone.scale * scale
        let top = wallHeight * Projection.height * scale + gone.depth * Projection.depth * scale + box.top * size
        return Text(text)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(Tone.hit)
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 6)
            .frame(width: box.width * size, height: box.height * size)
            .offset(x: gone.x * scale + box.left * size, y: top)
    }
}

/// Antippen wird sofort sichtbar, ohne Federn.
struct PressDim: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.55 : 1)
    }
}

/// Zwei eingerichtete Räume für die Bezahlseite, in den Farben des Beispiel-Fotos.
struct PlanPicture: View {
    private let rooms = [
        PlanRoom(kind: .living, pieces: [.sofa, .tv, .shelf, .shelf, .table, .lamp, .rug],
                 colors: [.sofa: .grey, .shelf: .white, .table: .wood, .lamp: .white, .rug: .blue]),
        PlanRoom(kind: .kitchen, pieces: [.stove, .diningTable], colors: [:])
    ]

    var body: some View {
        FloorPlanView(rooms: rooms, labels: false, showsPlus: false, isPicture: true).accessibilityHidden(true)
    }
}

/// Der Grundriss ganz klein neben einem Text. Groß gezeichnet und verkleinert, damit auch die Mauern fein werden.
struct SmallPlan: View {
    let rooms: [PlanRoom]
    private static let drawn: CGFloat = 208
    private static let width: CGFloat = 96
    private static let height: CGFloat = 84

    var body: some View {
        let full = PlanLayout.drawing(rooms.map(\.kind), width: Self.drawn, labels: false).height
        let factor = min(Self.width / Self.drawn, Self.height / max(full, 1))
        FloorPlanView(rooms: rooms, labels: false, showsPlus: false, isPicture: true)
            .frame(width: Self.drawn, height: full)
            .scaleEffect(factor, anchor: .topLeading)
            .frame(width: Self.drawn * factor, height: full * factor, alignment: .topLeading)
            .accessibilityHidden(true)
    }
}

/// Hauptknopf der App: volle Breite, 54 hoch, rund; gesperrt bleibt die Schrift lesbar.
struct MainButton: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.dynamicTypeSize) private var typeSize

    func makeBody(configuration: Configuration) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        configuration.label
            .font(.body.weight(.semibold))
            .multilineTextAlignment(.center)
            .foregroundStyle(isEnabled ? Tone.onLine : Tone.mute)
            .padding(.horizontal, 20)
            .padding(.vertical, isLarge ? 14 : 8)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(isEnabled ? Tone.line : Tone.rule, in: RoundedRectangle(cornerRadius: isLarge ? 32 : 27, style: .continuous))
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.82 : 1)
    }
}

/// Aussehen aller Knöpfe oben rechts, auch wenn dahinter ein Menü steckt.
struct RoundIcon: View {
    let symbol: String
    var fill: Color = Tone.soft

    var body: some View {
        Image(systemName: symbol).font(.system(size: 16, weight: .semibold)).foregroundStyle(Tone.ink)
            .frame(width: 44, height: 44)
            .background(fill, in: Circle())
            .contentShape(Circle())
    }
}

/// Runder Knopf im Kopf einer Seite: Schließen, Suchen.
struct RoundButton: View {
    let symbol: String
    let label: String
    var fill: Color = Tone.soft
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            RoundIcon(symbol: symbol, fill: fill)
        }
        .buttonStyle(PressDim())
        .accessibilityLabel(label)
    }
}

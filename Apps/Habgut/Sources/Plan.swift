import SwiftUI
import UIKit

/// Farben der App: Tinte auf hellem Papier, dunkel wie eine Blaupause.
enum Tone {
    static let page = pair(0xF5F8FC, 0x0D131B)
    static let room = pair(0xFFFFFF, 0x151E29)
    static let line = pair(0x1F4E8C, 0x8FB6EA)
    static let onLine = pair(0xFFFFFF, 0x0D131B)
    static let furniture = pair(0x5E83B3, 0x5E83B3)
    static let dash = pair(0x8CA1BA, 0x5B6E87)
    static let ink = pair(0x0F1E2E, 0xEDF2F8)
    static let mute = pair(0x54647A, 0xA2B0C2)
    static let warn = pair(0x8A5200, 0xF0B35A)
    static let rule = pair(0xDCE4EE, 0x253140)
    static let hit = pair(0xB3261E, 0xFF9A8F)
    static let hitRoom = pair(0xFDF1EF, 0x2A1A1B)

    private static func pair(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? ui(dark) : ui(light) })
    }

    private static func ui(_ hex: UInt32) -> UIColor {
        UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }
}

/// Rechnet aus Räumen einen Grundriss: zwei bis drei Räume je Reihe, große Räume breiter.
enum PlanLayout {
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

    /// Verteilt die Räume auf Reihen (Nummern der Räume je Reihe).
    static func rows(_ weights: [Double]) -> [[Int]] {
        var out: [[Int]] = []
        var row: [Int] = []
        var sum = 0.0
        for (index, weight) in weights.enumerated() {
            if row.count >= 3 || (row.count == 2 && sum + weight > 2.7) {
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

    static func rowHeight(_ row: [Int], _ weights: [Double]) -> CGFloat {
        guard row.count == 1, let only = row.first else { return 136 }
        return weights[only] < 0.9 ? 84 : 120
    }

    static func height(_ kinds: [RoomKind]) -> CGFloat {
        let weights = kinds.map(weight)
        return rows(weights).reduce(0) { $0 + rowHeight($1, weights) }
    }

    /// Lage jedes Raums, in der Reihenfolge von `kinds`.
    static func frames(_ kinds: [RoomKind], width: CGFloat) -> [CGRect] {
        let weights = kinds.map(weight)
        var frames = [CGRect](repeating: .zero, count: kinds.count)
        var y: CGFloat = 0
        for row in rows(weights) {
            let total = row.reduce(0.0) { $0 + weights[$1] }
            let height = rowHeight(row, weights)
            var x: CGFloat = 0
            for index in row {
                let share = width * CGFloat(weights[index] / total)
                frames[index] = CGRect(x: x, y: y, width: share, height: height)
                x += share
            }
            y += height
        }
        return frames
    }
}

/// Möbel im Grundriss, von oben gesehen und nur mit Linien gezeichnet.
enum Furniture: String, CaseIterable {
    case sofa, bed, table, shelf, screen, desk, stove, lamp, rug, chest

    static func of(_ category: ItemCategory, in room: RoomKind) -> Furniture {
        switch category {
        case .furniture:
            switch room {
            case .living, .other: return .sofa
            case .bedroom, .kids: return .bed
            case .kitchen: return .table
            case .office: return .desk
            case .bathroom, .hallway, .basement, .garage: return .shelf
            }
        case .electronics: return room == .office ? .desk : .screen
        case .appliance, .kitchenware: return .stove
        case .booksMedia, .tools: return .shelf
        case .decor: return .lamp
        case .textiles: return .rug
        case .clothing, .jewelryWatches, .artCollectibles, .sportsLeisure, .kidsToys, .instruments, .other: return .chest
        }
    }

    /// Bis zu drei verschiedene Stücke, die wertvollsten zuerst.
    static func pieces(_ items: [Item], in room: RoomKind) -> [Furniture] {
        var out: [Furniture] = []
        for item in items.sorted(by: { $0.totalRange.high > $1.totalRange.high }) {
            let piece = of(item.category, in: room)
            if !out.contains(piece) { out.append(piece) }
            if out.count == 3 { break }
        }
        return out
    }

    /// Plätze im Raum: links oben, rechte Wand, dazwischen. Unten bleibt Platz für den Namen.
    static func slot(_ index: Int, in size: CGSize) -> CGRect? {
        let zone = size.height - 54
        guard zone > 22 else { return nil }
        let left = min(size.width * 0.52, 92)
        let right = min(size.width * 0.2, 26)
        switch index {
        case 0: return CGRect(x: 9, y: 9, width: left, height: min(zone - 6, 46))
        case 1: return CGRect(x: size.width - 9 - right, y: 9, width: right, height: min(zone, 58))
        case 2:
            let free = size.width - 18 - left - right
            return free < 34 ? nil : CGRect(x: 9 + left + free / 2 - 12, y: 14, width: 24, height: 24)
        default: return nil
        }
    }
}

/// Ein Möbelstück als Linienzeichnung.
struct FurnitureShape: Shape {
    let kind: Furniture
    /// Steht an der rechten Wand: Regal und Bildschirm drehen sich dorthin.
    var atWall = false

    func path(in full: CGRect) -> Path {
        var rect = full
        if atWall, kind != .shelf, kind != .screen { rect.size.height = min(full.height, full.width * 1.15) }
        var path = Path()
        func line(_ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat) {
            path.move(to: CGPoint(x: rect.minX + x1, y: rect.minY + y1))
            path.addLine(to: CGPoint(x: rect.minX + x2, y: rect.minY + y2))
        }
        func box(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat, _ radius: CGFloat) {
            guard width > 1, height > 1 else { return }
            let frame = CGRect(x: rect.minX + x, y: rect.minY + y, width: width, height: height)
            path.addRoundedRect(in: frame, cornerSize: CGSize(width: min(radius, width / 2), height: min(radius, height / 2)))
        }
        func circle(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat) {
            path.addEllipse(in: CGRect(x: rect.minX + x - radius, y: rect.minY + y - radius, width: radius * 2, height: radius * 2))
        }
        let w = rect.width
        let h = rect.height
        switch kind {
        case .sofa:
            box(0, 0, w, h, 5)
            line(7, 9, w - 7, 9)
            line(7, 9, 7, h)
            line(w - 7, 9, w - 7, h)
            line(w / 2, 9, w / 2, h)
        case .bed:
            box(0, 0, w, h, 4)
            box(5, 5, w / 2 - 7, 10, 3)
            box(w / 2 + 2, 5, w / 2 - 7, 10, 3)
            line(0, 21, w, 21)
        case .table:
            box(5, 6, w - 10, h - 12, 3)
            if w > 50 {
                line(14, 2, 23, 2)
                line(w - 23, 2, w - 14, 2)
                line(14, h - 2, 23, h - 2)
                line(w - 23, h - 2, w - 14, h - 2)
            }
        case .shelf:
            box(0, 0, w, h, 1.5)
            for step in 1...3 {
                let part = CGFloat(step) / 4
                if atWall { line(0, h * part, w, h * part) } else { line(w * part, 0, w * part, h) }
            }
        case .screen:
            if atWall {
                box(w - 8, 0, 8, h, 1.5)
                line(w - 13, 6, w - 13, h - 6)
            } else {
                box(0, h - 7, w, 7, 1.5)
                line(4, h - 11, w - 4, h - 11)
            }
        case .desk:
            box(0, 0, w, h * 0.55, 2)
            let chair = min(8, w / 3)
            box(w / 2 - chair, 4, chair * 2, min(9, h * 0.3), 1.5)
            path.move(to: CGPoint(x: rect.minX + w / 2 + chair, y: rect.minY + h * 0.55 + 6))
            path.addArc(center: CGPoint(x: rect.minX + w / 2, y: rect.minY + h * 0.55 + 6), radius: chair,
                        startAngle: .degrees(0), endAngle: .degrees(180), clockwise: false)
        case .stove:
            let side = min(w, h)
            box(0, 0, side, side, 2)
            for x in [0.3, 0.7] {
                for y in [0.3, 0.7] { circle(side * x, side * y, max(side * 0.11, 2)) }
            }
        case .lamp:
            let radius = min(w, h, 18) / 2
            circle(w / 2, min(h / 2, radius + 4), radius)
            circle(w / 2, min(h / 2, radius + 4), 2.5)
        case .rug:
            box(0, 0, w, h, 2)
            box(4, 4, w - 8, h - 8, 2)
        case .chest:
            let side = min(w, h)
            box(0, 0, side, side, 3)
            circle(side / 2, side / 2, 3)
        }
        return path
    }
}

/// Was der Grundriss über einen Raum wissen muss.
struct PlanRoom: Identifiable, Equatable {
    enum Mark { case none, some, all }
    var id: UUID
    var kind: RoomKind
    var name: String
    /// Zweite Zeile, z. B. "2.500–4.300 €".
    var value: String
    var pieces: [Furniture]
    var isEmpty: Bool
    var mark: Mark = .none

    init(room: Room, value: String? = nil, mark: Mark = .none) {
        id = room.id
        kind = room.kind
        name = room.name
        let totals = room.totals
        isEmpty = room.items.isEmpty
        self.value = value ?? (totals.all.isZero ? T("value.none") : totals.all.compact(approximate: totals.isApproximate))
        pieces = Furniture.pieces(room.items, in: room.kind)
        self.mark = mark
    }

    init(kind: RoomKind, name: String = "", pieces: [Furniture]) {
        id = UUID()
        self.kind = kind
        self.name = name
        value = ""
        self.pieces = pieces
        isEmpty = pieces.isEmpty
    }
}

/// Die Wohnung als Grundriss. Erfasste Räume haben Möbel, leere sind gestrichelt.
struct FloorPlanView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let rooms: [PlanRoom]
    /// Raum, dessen Möbel gerade neu hereinkommen.
    var fresh: UUID?
    var isPicture = false
    var onTap: (UUID) -> Void = { _ in }

    @State private var shown = false

    var body: some View {
        let kinds = rooms.map(\.kind)
        GeometryReader { proxy in
            let frames = PlanLayout.frames(kinds, width: proxy.size.width)
            ZStack(alignment: .topLeading) {
                Canvas { context, size in PlanPainter.draw(rooms, frames: frames, size: size, in: &context) }
                    .accessibilityHidden(true)
                ForEach(Array(rooms.enumerated()), id: \.element.id) { index, room in
                    if frames.indices.contains(index) {
                        cell(room, frames[index].size).offset(x: frames[index].minX, y: frames[index].minY)
                    }
                }
            }
        }
        .frame(height: PlanLayout.height(kinds))
        .onAppear { reveal() }
        .onChange(of: fresh) { _, _ in reveal() }
    }

    private func reveal() {
        guard fresh != nil, !reduceMotion else {
            shown = true
            return
        }
        shown = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { shown = true }
    }

    @ViewBuilder private func cell(_ room: PlanRoom, _ size: CGSize) -> some View {
        if isPicture {
            furniture(room, size).frame(width: size.width, height: size.height)
        } else {
            Button { onTap(room.id) } label: {
                ZStack(alignment: room.isEmpty ? .center : .bottomLeading) {
                    furniture(room, size)
                    if room.isEmpty { emptyLabel(room) } else { label(room) }
                }
                .frame(width: size.width, height: size.height)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressDim())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(room.isEmpty ? T("plan.a11y.empty", room.name) : "\(room.name), \(room.value)")
            .accessibilityAddTraits(room.mark == .none ? .isButton : [.isButton, .isSelected])
            .accessibilityIdentifier("plan.\(room.kind.rawValue)")
        }
    }

    private func furniture(_ room: PlanRoom, _ size: CGSize) -> some View {
        ZStack(alignment: .topLeading) {
            Color.clear
            ForEach(Array(room.pieces.enumerated()), id: \.offset) { index, piece in
                if let slot = Furniture.slot(index, in: size) {
                    let visible = shown || fresh != room.id
                    FurnitureShape(kind: piece, atWall: index == 1)
                        .stroke(room.mark == .none ? Tone.furniture : Tone.hit, style: StrokeStyle(lineWidth: 1.4, lineCap: .round, lineJoin: .round))
                        .frame(width: slot.width, height: slot.height)
                        .offset(x: slot.minX, y: slot.minY - (visible ? 0 : 16))
                        .opacity(visible ? 1 : 0)
                        .animation(.easeOut(duration: 0.32).delay(Double(index) * 0.18), value: visible)
                }
            }
        }
        .accessibilityHidden(true)
    }

    private func label(_ room: PlanRoom) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(room.name).font(.subheadline.weight(.semibold)).foregroundStyle(Tone.ink)
            Text(room.value).font(.footnote).foregroundStyle(room.mark == .none ? Tone.mute : Tone.hit)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .padding(.leading, 13)
        .padding(.trailing, 8)
        .padding(.bottom, 11)
    }

    private func emptyLabel(_ room: PlanRoom) -> some View {
        VStack(spacing: 2) {
            Image(systemName: "plus").font(.body.weight(.medium)).foregroundStyle(Tone.line)
            Text(room.name).font(.subheadline.weight(.medium)).foregroundStyle(Tone.mute)
                .lineLimit(1).minimumScaleFactor(0.6)
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .padding(.horizontal, 16)
    }
}

/// Antippen wird sofort sichtbar, ohne Federn.
struct PressDim: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.55 : 1)
    }
}

/// Zeichnet Flächen, Wände, Türen und Fenster.
enum PlanPainter {
    static func draw(_ rooms: [PlanRoom], frames: [CGRect], size: CGSize, in context: inout GraphicsContext) {
        guard rooms.count == frames.count, !rooms.isEmpty else { return }
        for (room, frame) in zip(rooms, frames) { fill(room, frame, in: &context) }

        let line = GraphicsContext.Shading.color(Tone.line)
        let walls = innerWalls(frames, width: size.width)
        context.stroke(walls, with: line, style: StrokeStyle(lineWidth: 2))
        let outer = CGRect(origin: .zero, size: size).insetBy(dx: 1.5, dy: 1.5)
        context.stroke(Path(outer), with: line, style: StrokeStyle(lineWidth: 3))

        // Fenster in der oberen Wand.
        for frame in frames where frame.minY == 0 {
            let window = CGRect(x: frame.midX - 18, y: 0, width: 36, height: 4)
            context.fill(Path(window), with: .color(Tone.page))
            context.stroke(Path(window), with: line, lineWidth: 1)
        }
        door(frames, size: size, in: &context)
    }

    private static func fill(_ room: PlanRoom, _ frame: CGRect, in context: inout GraphicsContext) {
        if room.isEmpty {
            let dashed = Path(roundedRect: frame.insetBy(dx: 8, dy: 8), cornerRadius: 3)
            context.stroke(dashed, with: .color(Tone.dash), style: StrokeStyle(lineWidth: 1.3, dash: [5, 5]))
            return
        }
        context.fill(Path(frame), with: .color(room.mark == .none ? Tone.room : Tone.hitRoom))
        guard room.mark != .none else { return }
        // Schraffur wie auf einem Plan: eng, wenn alles betroffen ist, weit bei einzelnen Stücken.
        var hatch = Path()
        let gap: CGFloat = room.mark == .all ? 9 : 18
        var start = -frame.height
        while start < frame.width {
            let left = max(start, 0)
            let right = min(start + frame.height, frame.width)
            hatch.move(to: CGPoint(x: frame.minX + left, y: frame.maxY - (left - start)))
            hatch.addLine(to: CGPoint(x: frame.minX + right, y: frame.maxY - (right - start)))
            start += gap
        }
        context.stroke(hatch, with: .color(Tone.hit.opacity(0.3)), lineWidth: 1)
    }

    /// Wände zwischen den Räumen, jede mit einem Durchgang.
    private static func innerWalls(_ frames: [CGRect], width: CGFloat) -> Path {
        var path = Path()
        for frame in frames where frame.maxX < width - 1 {
            let gap = frame.maxY - 42
            path.move(to: CGPoint(x: frame.maxX, y: frame.minY))
            path.addLine(to: CGPoint(x: frame.maxX, y: gap))
            path.move(to: CGPoint(x: frame.maxX, y: gap + 28))
            path.addLine(to: CGPoint(x: frame.maxX, y: frame.maxY))
        }
        let levels = Set(frames.map(\.minY)).filter { $0 > 0 }
        for y in levels {
            let gap = width * 0.40
            path.move(to: CGPoint(x: 0, y: y))
            path.addLine(to: CGPoint(x: gap, y: y))
            path.move(to: CGPoint(x: gap + 28, y: y))
            path.addLine(to: CGPoint(x: width, y: y))
        }
        return path
    }

    /// Wohnungstür unten im breitesten Raum der letzten Reihe.
    private static func door(_ frames: [CGRect], size: CGSize, in context: inout GraphicsContext) {
        guard let bottom = frames.map(\.minY).max(),
              let room = frames.filter({ $0.minY == bottom }).max(by: { $0.width < $1.width }) else { return }
        let x = room.maxX - 46
        var gap = Path()
        gap.move(to: CGPoint(x: x, y: size.height - 1.5))
        gap.addLine(to: CGPoint(x: x + 28, y: size.height - 1.5))
        context.stroke(gap, with: .color(Tone.page), lineWidth: 5)
        var leaf = Path()
        let hinge = CGPoint(x: x + 28, y: size.height - 1.5)
        leaf.move(to: hinge)
        leaf.addLine(to: CGPoint(x: hinge.x, y: hinge.y - 28))
        leaf.addArc(center: hinge, radius: 28, startAngle: .degrees(-90), endAngle: .degrees(180), clockwise: true)
        context.stroke(leaf, with: .color(Tone.line.opacity(0.55)), lineWidth: 1)
    }
}

/// Fertiges Bild einer kleinen Wohnung (Begrüßung, Bezahlseite, Sperre).
struct PlanPicture: View {
    var empty = false
    var onlyTopRow = false

    private var rooms: [PlanRoom] {
        let all: [PlanRoom] = [
            PlanRoom(kind: .living, pieces: empty ? [] : [.sofa, .screen, .shelf]),
            PlanRoom(kind: .kitchen, pieces: empty || !onlyTopRow ? [] : [.table, .stove]),
            PlanRoom(kind: .bedroom, pieces: empty ? [] : [.bed, .chest]),
            PlanRoom(kind: .office, pieces: empty ? [] : [.desk, .shelf])
        ]
        return onlyTopRow ? Array(all.prefix(2)) : all
    }

    var body: some View {
        FloorPlanView(rooms: rooms, isPicture: true).accessibilityHidden(true)
    }
}

/// Hauptknopf der App: volle Breite, 56 hoch; gesperrt bleibt die Schrift lesbar.
struct MainButton: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .multilineTextAlignment(.center)
            .foregroundStyle(isEnabled ? Tone.onLine : Tone.mute)
            .frame(maxWidth: .infinity, minHeight: 56)
            .padding(.horizontal, 16)
            .background(isEnabled ? Tone.line : Tone.rule, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .opacity(configuration.isPressed ? 0.82 : 1)
    }
}

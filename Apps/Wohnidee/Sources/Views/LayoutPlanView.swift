import SwiftUI
import UIKit
import PhotoCore

/// Stellprobe: der Raum von oben im richtigen Maßstab. Möbel ziehen, drehen, Maße einstellen, Abstände ablesen.
struct LayoutPlanView: View {
    let onSave: (RoomPlan) -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var plan: RoomPlan
    @State private var selected: UUID?
    /// Mitte des Möbels beim Beginn des Ziehens.
    @State private var dragStart: CGPoint?
    @State private var confirmsDiscard = false
    /// Maß, das gerade genau eingegeben wird.
    @State private var entry: MassEingabe?
    @State private var entryText = ""
    @State private var removed: (item: PlanItem, index: Int)?
    private let original: RoomPlan

    init(plan: RoomPlan?, onSave: @escaping (RoomPlan) -> Void) {
        let start = plan ?? RoomPlan()
        self.original = start
        self.onSave = onSave
        _plan = State(initialValue: start)
        // Bildschirmfoto `-shotOpen stellprobe`: das Sofa ist gleich gewählt, damit die Maßlinien zu sehen sind.
        if UserDefaults.standard.string(forKey: "shotOpen") == "stellprobe" {
            _selected = State(initialValue: start.items.first { $0.kind == .sofa }?.id)
        }
    }

    private var item: PlanItem? { plan.items.first { $0.id == selected } }

    var body: some View {
        VStack(spacing: 0) {
            Kopfleiste(title: T("layout.title"),
                       leading: .init(title: T("common.cancel")) { if plan == original { dismiss() } else { confirmsDiscard = true } },
                       trailing: Kopfleiste.Knopf(title: T("common.save"), isStrong: true, identifier: "layout.save") {
                           onSave(plan)
                           dismiss()
                       })
            if typeSize.isAccessibilitySize {
                // Sehr große Schrift: Der Plan rollt mit, sonst bliebe für die Angaben kein Platz.
                ScrollView {
                    canvas.frame(height: 300).padding(.vertical, 8).padding(.horizontal, Grundriss.gutter)
                    details
                }
            } else {
                canvas
                    .frame(height: canvasHeight)
                    .padding(.vertical, 8)
                    .padding(.horizontal, Grundriss.gutter)
                ScrollView { details.rollEnde() }
            }
        }
        .festerFuss { addMenu }
        .confirmationDialog(T("layout.discard.q"), isPresented: $confirmsDiscard, titleVisibility: .visible) {
            Button(T("layout.discard"), role: .destructive) { dismiss() }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .alert(entry?.title ?? "", isPresented: Binding(get: { entry != nil }, set: { if !$0 { entry = nil } }), presenting: entry) { field in
            TextField(T("layout.enter"), text: $entryText).keyboardType(.decimalPad)
            Button(T("common.save")) { if let value = Eingabe.centimetres(entryText, in: field.range) { field.set(value) } }
            Button(T("common.cancel"), role: .cancel) {}
        } message: { field in
            Text(T("layout.enter.d", field.range.lowerBound, field.range.upperBound))
        }
        .grundrissScreen()
    }

    /// So hoch, dass ein üblicher Raum die ganze Breite nutzt, aber nie mehr als die Hälfte des Bildschirms.
    private var canvasHeight: CGFloat {
        min(max(345 * CGFloat(plan.length) / CGFloat(max(plan.width, 1)) + 8, 240), 384)
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 4) {
            status
            if let removed {
                Button {
                    plan.restore(removed.item, at: removed.index)
                    selected = removed.item.id
                    self.removed = nil
                } label: { Label(T("paint.undo") + ": " + removed.item.kind.title, systemImage: "arrow.uturn.backward") }
                    .buttonStyle(GrundrissLinkButtonStyle(alignment: .leading))
                    .accessibilityIdentifier("layout.undo")
            }
            if let item { itemControls(item) } else { roomControls }
        }
        .padding(.horizontal, Grundriss.gutter)
        .padding(.bottom, Grundriss.gutter)
    }

    // MARK: Zeichenfläche

    private var canvas: some View {
        GeometryReader { geo in
            let scale = min((geo.size.width - 8) / CGFloat(plan.width), (geo.size.height - 8) / CGFloat(plan.length))
            let size = CGSize(width: CGFloat(plan.width) * scale, height: CGFloat(plan.length) * scale)
            let bad = plan.conflicts
            ZStack(alignment: .topLeading) {
                Rectangle().fill(Grundriss.bg)
                    .contentShape(Rectangle())
                    .onTapGesture { selected = nil }
                    .accessibilityElement()
                    .accessibilityLabel(roomText)
                // Teppiche liegen unten, danach in der Reihenfolge des Hinstellens.
                ForEach(plan.items.filter { $0.kind == .rug }) { piece($0, scale: scale, isBad: bad.contains($0.id)) }
                dots(scale: scale)
                Rectangle().strokeBorder(Grundriss.ink, lineWidth: 1.6).padding(-1.6).allowsHitTesting(false)
                ForEach(plan.items.filter { $0.kind != .rug }) { piece($0, scale: scale, isBad: bad.contains($0.id)) }
                if let item { dimensions(item, scale: scale) }
            }
            .frame(width: size.width, height: size.height)
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }

    /// Von Punkt zu Punkt sind es 50 cm.
    private func dots(scale: CGFloat) -> some View {
        Path { path in
            for x in stride(from: 50, to: plan.width, by: 50) {
                for y in stride(from: 50, to: plan.length, by: 50) {
                    path.addEllipse(in: CGRect(x: CGFloat(x) * scale - 1, y: CGFloat(y) * scale - 1, width: 2, height: 2))
                }
            }
        }
        .fill(Grundriss.outline.opacity(0.45))
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func piece(_ item: PlanItem, scale: CGFloat, isBad: Bool) -> some View {
        let isSelected = item.id == selected
        let area = item.rect
        let width = max(area.width * scale, 5)
        let height = max(area.height * scale, 5)
        var spoken = item.kind.title + ", " + T("layout.size", item.width, item.depth)
        if let gaps = plan.gaps(of: item.id) { spoken += ", " + T("layout.gaps", gaps.left, gaps.right, gaps.top, gaps.bottom) }
        if isBad { spoken += ", " + T("layout.conflict") }
        let color = isBad ? Grundriss.warn : (isSelected ? Grundriss.ink : Grundriss.outline)
        return ZStack {
            if item.kind.isOpening {
                opening(item, width: width, height: height, scale: scale, color: isBad || isSelected ? color : Grundriss.ink)
            } else {
                furniture(item, width: width, height: height, color: color, isSelected: isSelected, isBad: isBad)
                    .overlay {
                        if !fitsName(item, width: width, height: height, isStrong: isSelected) {
                            nameBeside(item, width: width, height: height, scale: scale, isSelected: isSelected, isBad: isBad)
                        }
                    }
            }
        }
        // Auch schmale Teile lassen sich mit dem Finger greifen.
        .frame(width: max(width, 44), height: max(height, 44))
        .contentShape(Rectangle())
        .gesture(drag(item, scale: scale))
        .accessibilityElement()
        .accessibilityLabel(spoken)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { selected = item.id }
        // Verschieben ohne Ziehen: für VoiceOver und Schaltersteuerung.
        .accessibilityAction(named: Text(T("layout.move.left"))) { plan.move(item.id, x: item.x - 5, y: item.y) }
        .accessibilityAction(named: Text(T("layout.move.right"))) { plan.move(item.id, x: item.x + 5, y: item.y) }
        .accessibilityAction(named: Text(T("layout.move.up"))) { plan.move(item.id, x: item.x, y: item.y - 5) }
        .accessibilityAction(named: Text(T("layout.move.down"))) { plan.move(item.id, x: item.x, y: item.y + 5) }
        .position(x: CGFloat(item.x) * scale, y: CGFloat(item.y) * scale)
    }

    private func furniture(_ item: PlanItem, width: CGFloat, height: CGFloat, color: Color, isSelected: Bool, isBad: Bool) -> some View {
        let isRug = item.kind == .rug
        // Ein Couchtisch mit gleicher Breite und Tiefe ist rund.
        let isRound = (item.kind == .coffee || item.kind == .plant) && item.width == item.depth
        let shape = RoundedRectangle(cornerRadius: isRound ? min(width, height) / 2 : (isRug ? 2 : 6), style: .continuous)
        let line: CGFloat = isSelected || isBad ? 1.8 : (isRug ? 0 : 1.2)
        return ZStack {
            shape.fill(isSelected ? Grundriss.later : (isRug ? Grundriss.card : Grundriss.bg))
            PieceLines(kind: item.kind)
                .stroke(color.opacity(0.7), lineWidth: 1)
                .frame(width: item.turned ? height : width, height: item.turned ? width : height)
                .rotationEffect(.degrees(item.turned ? 90 : 0))
                .frame(width: width, height: height)
                .clipShape(shape)
            shape.strokeBorder(color, lineWidth: line)
            if !isRug || isSelected, fitsName(item, width: width, height: height, isStrong: isSelected) {
                Text(item.kind.title)
                    .font(.custom(isSelected ? Grundriss.strongFont : Grundriss.regularFont, fixedSize: 12))
                    .foregroundStyle(isSelected || isBad ? color : Grundriss.mute)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .rotationEffect(.degrees(height > width * 1.4 ? -90 : 0))
                    .frame(width: max(max(width, height) - 6, 1))
                    .frame(width: width, height: height)
            }
        }
        .frame(width: width, height: height)
    }

    private static let nameSize: CGFloat = 12

    private static func nameWidth(_ item: PlanItem, isStrong: Bool) -> CGFloat {
        let name = isStrong ? Grundriss.strongFont : Grundriss.regularFont
        let font = UIFont(name: name, size: nameSize) ?? .systemFont(ofSize: nameSize)
        return (item.kind.title as NSString).size(withAttributes: [.font: font]).width.rounded(.up)
    }

    /// Passt der Name in voller Größe mit Luft in das Möbel? In einen runden Tisch passt weniger, und schmale Möbel tragen ihn hochkant.
    private func fitsName(_ item: PlanItem, width: CGFloat, height: CGFloat, isStrong: Bool) -> Bool {
        if item.kind == .rug { return true }
        let isRound = (item.kind == .coffee || item.kind == .plant) && item.width == item.depth
        let room = isRound ? min(width, height) * 0.86 : (height > width * 1.4 ? height : width) - 8
        return Self.nameWidth(item, isStrong: isStrong) <= room
    }

    /// Sonst steht er in derselben Größe darunter, am unteren Rand darüber, und bleibt seitlich im Raum.
    private func nameBeside(_ item: PlanItem, width: CGFloat, height: CGFloat, scale: CGFloat, isSelected: Bool, isBad: Bool) -> some View {
        let half = Self.nameWidth(item, isStrong: isSelected) / 2 + 4
        let x = CGFloat(item.x) * scale
        let y = CGFloat(item.y) * scale
        let right = CGFloat(plan.width) * scale
        let isLow = y + height / 2 + 20 > CGFloat(plan.length) * scale
        let inside = min(max(x, half), max(right - half, half))
        return Text(item.kind.title)
            .font(.custom(isSelected ? Grundriss.strongFont : Grundriss.regularFont, fixedSize: Self.nameSize))
            .foregroundStyle(isBad ? Grundriss.warn : (isSelected ? Grundriss.ink : Grundriss.mute))
            .lineLimit(1)
            .fixedSize()
            .offset(x: inside - x, y: (height / 2 + 10) * (isLow ? -1 : 1))
            .allowsHitTesting(false)
    }

    /// Fenster als Doppellinie in der Wand, Tür als Lücke mit Viertelkreis.
    private func opening(_ item: PlanItem, width: CGFloat, height: CGFloat, scale: CGFloat, color: Color) -> some View {
        let isDoor = item.kind == .door
        let swing = plan.swing(of: item)
        return ZStack {
            Rectangle().fill(Grundriss.bg)
                .overlay { if !isDoor { Rectangle().strokeBorder(color, lineWidth: 1.4) } }
                .frame(width: item.turned ? 6 : width, height: item.turned ? height : 6)
            if isDoor {
                TuerBogen(isTurned: item.turned, isFar: item.turned ? item.x != 0 : item.y != 0)
                    .stroke(color, lineWidth: 1.4)
                    .frame(width: swing.width * scale, height: swing.height * scale)
                    .offset(x: (swing.midX - CGFloat(item.x)) * scale, y: (swing.midY - CGFloat(item.y)) * scale)
                    .allowsHitTesting(false)
            }
        }
    }

    /// Abstände des gewählten Möbels als Maßlinien bis zum Nachbarn oder zur Wand.
    @ViewBuilder
    private func dimensions(_ item: PlanItem, scale: CGFloat) -> some View {
        if let gaps = plan.gaps(of: item.id) {
            let area = item.rect
            let lines = [
                MassLinie(from: CGPoint(x: area.minX - CGFloat(gaps.left), y: area.midY), to: CGPoint(x: area.minX, y: area.midY), value: gaps.left),
                MassLinie(from: CGPoint(x: area.maxX, y: area.midY), to: CGPoint(x: area.maxX + CGFloat(gaps.right), y: area.midY), value: gaps.right),
                MassLinie(from: CGPoint(x: area.midX, y: area.minY - CGFloat(gaps.top)), to: CGPoint(x: area.midX, y: area.minY), value: gaps.top),
                MassLinie(from: CGPoint(x: area.midX, y: area.maxY), to: CGPoint(x: area.midX, y: area.maxY + CGFloat(gaps.bottom)), value: gaps.bottom)
            ]
            Canvas { context, _ in
                for line in lines { line.draw(in: &context, scale: scale) }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    private func drag(_ item: PlanItem, scale: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .global)
            .onChanged { value in
                selected = item.id
                let start = dragStart ?? CGPoint(x: item.x, y: item.y)
                dragStart = start
                guard abs(value.translation.width) + abs(value.translation.height) > 3 else { return }
                let x = start.x + value.translation.width / scale
                let y = start.y + value.translation.height / scale
                plan.move(item.id, x: Int(x.rounded()), y: Int(y.rounded()))
            }
            .onEnded { _ in dragStart = nil }
    }

    // MARK: Angaben

    private var roomText: String {
        T("layout.room", metres(plan.width), metres(plan.length), plan.floorArea.short)
    }

    private func metres(_ cm: Int) -> String {
        T("unit.m", (Double(cm) / 100).formatted(.number.precision(.fractionLength(2)).locale(AppLanguage.locale)))
    }

    private var status: some View {
        AdaptiveRow(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(item?.kind.title ?? roomText)
                    .font(Grundriss.heading)
                    .accessibilityAddTraits(.isHeader)
                if !plan.conflicts.isEmpty {
                    Label(T("layout.conflict.d"), systemImage: "exclamationmark.triangle")
                        .font(Grundriss.noteStrong).foregroundStyle(Grundriss.warn)
                } else {
                    Text(hint).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
            if let item {
                HStack(spacing: 10) {
                    if !item.kind.isOpening {
                        RundKnopf(symbol: "rotate.right", label: T("layout.turn")) { change(item.id) { $0.turned.toggle() } }
                    }
                    RundKnopf(symbol: "trash", label: T("layout.remove")) {
                        selected = nil
                        removed = plan.remove(item.id)
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }

    private var hint: String {
        if let item { return item.kind.isOpening ? T("layout.hint") : T("layout.gaps.unit") }
        return plan.items.isEmpty ? T("layout.hint.empty") : T("layout.hint")
    }

    private var roomControls: some View {
        VStack(spacing: 0) {
            sizeRow(T("layout.width"), plan.width, range: RoomPlan.sideRange) { plan.resize(width: $0, length: plan.length) }
            Hairline()
            sizeRow(T("layout.length"), plan.length, range: RoomPlan.sideRange) { plan.resize(width: plan.width, length: $0) }
            Hairline()
            sizeRow(T("need.height"), plan.height, range: RoomPlan.heightRange) { plan.height = $0 }
        }
    }

    private func itemControls(_ item: PlanItem) -> some View {
        VStack(spacing: 0) {
            sizeRow(T("layout.item.width"), item.width, range: RoomPlan.itemRange) { value in change(item.id) { $0.width = value } }
            if !item.kind.isOpening {
                Hairline()
                sizeRow(T("layout.item.depth"), item.depth, range: RoomPlan.itemRange) { value in change(item.id) { $0.depth = value } }
            }
        }
    }

    private func change(_ id: UUID, _ edit: (inout PlanItem) -> Void) {
        guard let index = plan.items.firstIndex(where: { $0.id == id }) else { return }
        edit(&plan.items[index])
        plan.settle(id)
    }

    private func sizeRow(_ title: String, _ value: Int, range: ClosedRange<Int>, set: @escaping (Int) -> Void) -> some View {
        StufenZeile(title: title, value: T("unit.cm", value), canLower: value > range.lowerBound, canRaise: value < range.upperBound,
                    onChange: { sign in set(min(max(value + sign * 5, range.lowerBound), range.upperBound)) },
                    onEnter: {
                        entryText = String(value)
                        entry = MassEingabe(title: title, range: range, set: set)
                    })
    }

    private var addMenu: some View {
        Menu {
            ForEach(PlanKind.allCases) { kind in
                Button(kind.title) { selected = plan.add(kind) }
            }
        } label: {
            Label(T("layout.add"), systemImage: "plus")
                .font(Grundriss.strong)
                .foregroundStyle(Grundriss.ink)
                .frame(maxWidth: .infinity, minHeight: 54)
                .background(Capsule().fill(Grundriss.card))
        }
        .accessibilityIdentifier("layout.add")
    }
}

/// Genaue Eingabe eines Maßes, etwa 392 cm statt in Schritten zu 5.
private struct MassEingabe {
    let title: String
    let range: ClosedRange<Int>
    let set: (Int) -> Void
}

/// Eine Maßlinie mit Endstrichen und Zahl. Maße in cm.
private struct MassLinie {
    let from: CGPoint
    let to: CGPoint
    let value: Int

    func draw(in context: inout GraphicsContext, scale: CGFloat) {
        // Unter 12 cm passt keine Linie; der Wert steht im Text für VoiceOver.
        guard value >= 12 else { return }
        let a = CGPoint(x: from.x * scale, y: from.y * scale)
        let b = CGPoint(x: to.x * scale, y: to.y * scale)
        let isFlat = abs(a.y - b.y) < 0.5
        let tick: CGFloat = 4
        var path = Path()
        path.move(to: a)
        path.addLine(to: b)
        for end in [a, b] {
            path.move(to: CGPoint(x: end.x - (isFlat ? 0 : tick), y: end.y - (isFlat ? tick : 0)))
            path.addLine(to: CGPoint(x: end.x + (isFlat ? 0 : tick), y: end.y + (isFlat ? tick : 0)))
        }
        context.stroke(path, with: .color(Grundriss.ink), lineWidth: 1.2)
        let text = context.resolve(Text("\(value)").font(.custom(Grundriss.strongFont, fixedSize: 15)).foregroundColor(Grundriss.ink))
        let size = text.measure(in: CGSize(width: 80, height: 30))
        var middle = CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
        let length = isFlat ? abs(b.x - a.x) : abs(b.y - a.y)
        let isInside = value >= 30 && length > (isFlat ? size.width : size.height) + 16
        // Kurze Strecke: Die Zahl steht neben der Linie.
        if !isInside {
            if isFlat { middle.y -= size.height / 2 + 5 } else { middle.x += size.width / 2 + 7 }
        }
        let box = CGRect(x: middle.x - size.width / 2 - 3, y: middle.y - size.height / 2, width: size.width + 6, height: size.height)
        context.fill(Path(roundedRect: box, cornerRadius: 4), with: .color(Grundriss.bg))
        context.draw(text, at: middle)
    }
}

/// Offenes Türblatt und der Viertelkreis, den es beim Öffnen braucht.
private struct TuerBogen: Shape {
    /// Tür in der linken oder rechten Wand.
    let isTurned: Bool
    /// Tür in der unteren bzw. rechten Wand.
    let isFar: Bool

    func path(in rect: CGRect) -> Path {
        let hinge: CGPoint, tip: CGPoint, closed: CGPoint
        if isTurned {
            let wall = isFar ? rect.maxX : rect.minX
            hinge = CGPoint(x: wall, y: rect.minY)
            tip = CGPoint(x: isFar ? rect.minX : rect.maxX, y: rect.minY)
            closed = CGPoint(x: wall, y: rect.maxY)
        } else {
            let wall = isFar ? rect.maxY : rect.minY
            hinge = CGPoint(x: rect.minX, y: wall)
            tip = CGPoint(x: rect.minX, y: isFar ? rect.minY : rect.maxY)
            closed = CGPoint(x: rect.maxX, y: wall)
        }
        // Übliche Näherung für einen Viertelkreis.
        let bend: CGFloat = 0.5523
        var path = Path()
        path.move(to: hinge)
        path.addLine(to: tip)
        path.addCurve(
            to: closed,
            control1: CGPoint(x: tip.x + (closed.x - hinge.x) * bend, y: tip.y + (closed.y - hinge.y) * bend),
            control2: CGPoint(x: closed.x + (tip.x - hinge.x) * bend, y: closed.y + (tip.y - hinge.y) * bend)
        )
        return path
    }
}

/// Wenige Linien, an denen man das Möbel erkennt: Lehne, Kissen, Türen, Fransen.
private struct PieceLines: Shape {
    let kind: PlanKind

    func path(in rect: CGRect) -> Path {
        var path = Path()
        func line(_ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat) {
            path.move(to: CGPoint(x: rect.minX + rect.width * x1, y: rect.minY + rect.height * y1))
            path.addLine(to: CGPoint(x: rect.minX + rect.width * x2, y: rect.minY + rect.height * y2))
        }
        func box(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) {
            path.addRoundedRect(in: CGRect(x: rect.minX + rect.width * x, y: rect.minY + rect.height * y,
                                           width: rect.width * width, height: rect.height * height), cornerSize: CGSize(width: 3, height: 3))
        }
        switch kind {
        case .sofa:
            line(0, 0.28, 1, 0.28)
        case .armchair, .chair:
            line(0, 0.28, 1, 0.28)
        case .bed:
            box(0.08, 0.05, 0.38, 0.18)
            box(0.54, 0.05, 0.38, 0.18)
            line(0, 0.32, 1, 0.32)
        case .wardrobe:
            line(0.5, 0, 0.5, 1)
        case .dresser:
            line(0, 0.8, 1, 0.8)
        case .plant:
            path.addEllipse(in: rect.insetBy(dx: rect.width * 0.2, dy: rect.height * 0.2))
        case .coffee, .table, .shelf, .desk, .rug, .other, .door, .window:
            break
        }
        return path
    }
}

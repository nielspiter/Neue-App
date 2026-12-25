import SwiftUI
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
    private let original: RoomPlan

    init(plan: RoomPlan?, onSave: @escaping (RoomPlan) -> Void) {
        let start = plan ?? RoomPlan()
        self.original = start
        self.onSave = onSave
        _plan = State(initialValue: start)
    }

    private var item: PlanItem? { plan.items.first { $0.id == selected } }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                canvas
                    .frame(height: typeSize.isAccessibilitySize ? 260 : 380)
                    .padding(Grundriss.gutter)
                Hairline()
                ScrollView {
                    VStack(alignment: .leading, spacing: PremiumMetrics.row) {
                        status
                        if let item { itemControls(item) } else { roomControls }
                    }
                    .padding(Grundriss.gutter)
                }
            }
            .safeAreaInset(edge: .bottom) { addMenu }
            .navigationTitle(T("layout.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { if plan == original { dismiss() } else { confirmsDiscard = true } }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        onSave(plan)
                        dismiss()
                    }
                    .accessibilityIdentifier("layout.save")
                }
            }
            .confirmationDialog(T("layout.discard.q"), isPresented: $confirmsDiscard, titleVisibility: .visible) {
                Button(T("layout.discard"), role: .destructive) { dismiss() }
                Button(T("common.cancel"), role: .cancel) {}
            }
            .grundrissScreen()
        }
    }

    // MARK: Zeichenfläche

    private var canvas: some View {
        GeometryReader { geo in
            let scale = min((geo.size.width - 8) / CGFloat(plan.width), (geo.size.height - 8) / CGFloat(plan.length))
            let size = CGSize(width: CGFloat(plan.width) * scale, height: CGFloat(plan.length) * scale)
            let bad = plan.conflicts
            ZStack(alignment: .topLeading) {
                Rectangle().fill(Grundriss.card)
                    .overlay { grid(scale: scale) }
                    .overlay(Rectangle().strokeBorder(Grundriss.ink, lineWidth: 3).padding(-3))
                    .contentShape(Rectangle())
                    .onTapGesture { selected = nil }
                    .accessibilityElement()
                    .accessibilityLabel(roomText)
                // Teppiche liegen unten, danach in der Reihenfolge des Hinstellens.
                ForEach(plan.items.filter { $0.kind == .rug }) { piece($0, scale: scale, isBad: bad.contains($0.id)) }
                ForEach(plan.items.filter { $0.kind != .rug }) { piece($0, scale: scale, isBad: bad.contains($0.id)) }
            }
            .frame(width: size.width, height: size.height)
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }

    /// Ein Kästchen ist 50 cm breit.
    private func grid(scale: CGFloat) -> some View {
        Path { path in
            for x in stride(from: 50, to: plan.width, by: 50) {
                path.move(to: CGPoint(x: CGFloat(x) * scale, y: 0))
                path.addLine(to: CGPoint(x: CGFloat(x) * scale, y: CGFloat(plan.length) * scale))
            }
            for y in stride(from: 50, to: plan.length, by: 50) {
                path.move(to: CGPoint(x: 0, y: CGFloat(y) * scale))
                path.addLine(to: CGPoint(x: CGFloat(plan.width) * scale, y: CGFloat(y) * scale))
            }
        }
        .stroke(Grundriss.line, lineWidth: 1)
        .accessibilityHidden(true)
    }

    private func piece(_ item: PlanItem, scale: CGFloat, isBad: Bool) -> some View {
        let isSelected = item.id == selected
        let area = item.rect
        let width = max(area.width * scale, 5)
        let height = max(area.height * scale, 5)
        var spoken = item.kind.title + ", " + T("layout.size", item.width, item.depth)
        if isBad { spoken += ", " + T("layout.conflict") }
        let color = isBad ? Grundriss.warn : (isSelected ? Grundriss.accent : Grundriss.ink)
        return ZStack {
            if item.kind == .door { doorSwing(item, scale: scale, color: color) }
            RoundedRectangle(cornerRadius: item.kind.isOpening ? 1 : 5, style: .continuous)
                .fill(item.kind.isOpening ? color : (isSelected ? Grundriss.tint : Grundriss.bg))
                .opacity(item.kind == .rug ? 0.7 : 1)
                .overlay(RoundedRectangle(cornerRadius: 5, style: .continuous).strokeBorder(color, lineWidth: isSelected || isBad ? 2.5 : 1.2))
                .frame(width: width, height: height)
            if !item.kind.isOpening {
                PieceLines(kind: item.kind)
                    .stroke(color.opacity(0.45), lineWidth: 1)
                    .frame(width: item.turned ? height : width, height: item.turned ? width : height)
                    .rotationEffect(.degrees(item.turned ? 90 : 0))
                    .frame(width: width, height: height)
                Text(item.kind.title)
                    .font(.custom(Grundriss.regularFont, fixedSize: 11))
                    .foregroundStyle(color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .rotationEffect(.degrees(height > width * 1.4 ? -90 : 0))
                    .frame(width: max(width, height) - 6)
                    .frame(width: width, height: height)
            }
        }
        // Auch schmale Teile lassen sich mit dem Finger greifen.
        .frame(width: max(width, 40), height: max(height, 40))
        .contentShape(Rectangle())
        .gesture(drag(item, scale: scale))
        .accessibilityElement()
        .accessibilityLabel(spoken)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { selected = item.id }
        .position(x: CGFloat(item.x) * scale, y: CGFloat(item.y) * scale)
    }

    /// Viertelkreis, den die Tür beim Öffnen braucht.
    private func doorSwing(_ item: PlanItem, scale: CGFloat, color: Color) -> some View {
        let swing = plan.swing(of: item)
        return RoundedRectangle(cornerRadius: 2)
            .strokeBorder(color, style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
            .frame(width: swing.width * scale, height: swing.height * scale)
            .offset(x: (swing.midX - CGFloat(item.x)) * scale, y: (swing.midY - CGFloat(item.y)) * scale)
            .allowsHitTesting(false)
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
        VStack(alignment: .leading, spacing: 4) {
            Text(item?.kind.title ?? roomText)
                .font(Grundriss.heading)
                .accessibilityAddTraits(.isHeader)
            if let item, let gaps = plan.gaps(of: item.id) {
                Text(T("layout.gaps", gaps.left, gaps.right, gaps.top, gaps.bottom))
                    .font(Grundriss.note).foregroundStyle(Grundriss.mute)
            } else if item == nil {
                Text(plan.items.isEmpty ? T("layout.hint.empty") : T("layout.hint"))
                    .font(Grundriss.note).foregroundStyle(Grundriss.mute)
            }
            if !plan.conflicts.isEmpty {
                Label(T("layout.conflict.d"), systemImage: "exclamationmark.triangle")
                    .font(Grundriss.noteStrong).foregroundStyle(Grundriss.warn)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var roomControls: some View {
        VStack(spacing: 0) {
            sizeRow(T("layout.width"), plan.width, range: RoomPlan.sideRange) { plan.resize(width: $0, length: plan.length) }
            Hairline()
            sizeRow(T("layout.length"), plan.length, range: RoomPlan.sideRange) { plan.resize(width: plan.width, length: $0) }
            Hairline()
            sizeRow(T("need.height"), plan.height, range: RoomPlan.heightRange) { plan.height = $0 }
        }
        .padding(.horizontal, 16)
        .grundrissBox()
    }

    private func itemControls(_ item: PlanItem) -> some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.row) {
            VStack(spacing: 0) {
                sizeRow(T("layout.item.width"), item.width, range: RoomPlan.itemRange) { value in change(item.id) { $0.width = value } }
                if !item.kind.isOpening {
                    Hairline()
                    sizeRow(T("layout.item.depth"), item.depth, range: RoomPlan.itemRange) { value in change(item.id) { $0.depth = value } }
                }
            }
            .padding(.horizontal, 16)
            .grundrissBox()
            HStack(spacing: 8) {
                tool("arrow.left", T("layout.move.left")) { plan.move(item.id, x: item.x - 5, y: item.y) }
                tool("arrow.right", T("layout.move.right")) { plan.move(item.id, x: item.x + 5, y: item.y) }
                tool("arrow.up", T("layout.move.up")) { plan.move(item.id, x: item.x, y: item.y - 5) }
                tool("arrow.down", T("layout.move.down")) { plan.move(item.id, x: item.x, y: item.y + 5) }
                if !item.kind.isOpening {
                    tool("rotate.right", T("layout.turn")) { change(item.id) { $0.turned.toggle() } }
                }
                tool("trash", T("layout.remove")) {
                    selected = nil
                    plan.items.removeAll { $0.id == item.id }
                }
            }
        }
    }

    private func change(_ id: UUID, _ edit: (inout PlanItem) -> Void) {
        guard let index = plan.items.firstIndex(where: { $0.id == id }) else { return }
        edit(&plan.items[index])
        plan.settle(id)
    }

    private func sizeRow(_ title: String, _ value: Int, range: ClosedRange<Int>, set: @escaping (Int) -> Void) -> some View {
        Stepper(value: Binding(get: { value }, set: set), in: range, step: 5) {
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                Text(T("unit.cm", value)).font(Grundriss.strong).monospacedDigit()
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 8)
    }

    private func tool(_ symbol: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .semibold))
                .frame(maxWidth: .infinity, minHeight: 48)
                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Grundriss.card))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private var addMenu: some View {
        Menu {
            ForEach(PlanKind.allCases) { kind in
                Button(kind.title) { selected = plan.add(kind) }
            }
        } label: {
            Label(T("layout.add"), systemImage: "plus")
                .font(Grundriss.strong)
                .foregroundStyle(Grundriss.onAccent)
                .frame(maxWidth: .infinity, minHeight: 54)
                .background(Capsule().fill(Grundriss.accentFill))
        }
        .padding(.horizontal, Grundriss.gutter)
        .padding(.vertical, 12)
        .background(Grundriss.bg)
        .accessibilityIdentifier("layout.add")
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
            line(0.1, 0.28, 0.1, 1)
            line(0.9, 0.28, 0.9, 1)
        case .armchair, .chair:
            line(0, 0.28, 1, 0.28)
        case .bed:
            box(0.08, 0.05, 0.38, 0.18)
            box(0.54, 0.05, 0.38, 0.18)
            line(0, 0.32, 1, 0.32)
        case .wardrobe:
            line(0.5, 0, 0.5, 1)
        case .rug:
            box(0.05, 0.05, 0.9, 0.9)
        case .plant:
            path.addEllipse(in: rect.insetBy(dx: rect.width * 0.15, dy: rect.height * 0.15))
        case .coffee, .table, .shelf, .desk, .other, .door, .window:
            break
        }
        return path
    }
}

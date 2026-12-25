import SwiftUI
import PhotoCore

/// Vor der Kamera: Vorhaben, Raumart und Budget kompakt in einer Karte, darunter die Stile als Bilder, ein Knopf.
/// Mit `room` für einen anderen Stil: dasselbe Foto, keine neue Aufnahme.
struct StylePickerView: View {
    let room: SavedRoom?
    let onStart: (ScanRequest) -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(CoreServices.self) private var core
    @State private var tool: Tool
    @State private var kind: String?
    @State private var style: Style?
    @State private var budget: Budget
    @State private var swapItem = ""
    @State private var wish = ""
    @State private var showsAllStyles: Bool
    @State private var fromPhoto = false

    /// So viele Stile stehen ohne „alle Stile“ da.
    private static let shortList = 5

    init(room: SavedRoom? = nil, onStart: @escaping (ScanRequest) -> Void) {
        self.room = room
        self.onStart = onStart
        let known = room?.proposal?.room.kind
        _tool = State(initialValue: room?.tool ?? .room)
        _kind = State(initialValue: known.flatMap { RoomKind.indoor.contains($0) ? $0 : nil })
        _style = State(initialValue: room == nil ? .japandi : nil)
        _budget = State(initialValue: room.flatMap { Budget(rawValue: $0.budget) } ?? .medium)
        _showsAllStyles = State(initialValue: room != nil)
    }

    private var photo: UIImage? { room?.photoImage }
    private var missesItem: Bool { tool == .swap && swapItem.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    GrundrissTitle(title: room == nil ? T("pick.title") : T("pick.title.again"), font: Grundriss.title2)
                    setup
                    if tool == .swap {
                        field(T("pick.swap"), placeholder: T("pick.swap.placeholder"), text: $swapItem, limit: 80)
                    }
                    styleSection
                    field(T("pick.wish"), placeholder: T("pick.wish.placeholder"), text: $wish, limit: 200)
                }
                .padding(Grundriss.gutter)
                .padding(.bottom, PremiumMetrics.section)
            }
            .softBottom()
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom) { footer }
            .navigationTitle(room?.name ?? "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
            .grundrissScreen()
        }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !core.purchases.hasAccess, core.gate.freeScans > 0, core.gate.freeScansLeft > 0 {
                Text(T("pick.free", core.gate.freeScans - core.gate.freeScansLeft + 1, core.gate.freeScans))
                    .font(Grundriss.note)
                    .foregroundStyle(Grundriss.mute)
            }
            Button(photo == nil ? T("pick.start") : T("pick.start.again")) { start() }
                .buttonStyle(.grundriss)
                .disabled(missesItem)
                .accessibilityIdentifier("pick.start")
        }
        .padding(Grundriss.gutter)
        .background(Grundriss.bg)
    }

    private func start() {
        // Für die Auswertung und den neuen Raum das Foto in voller gespeicherter Größe, nicht das kleine Vorschaubild.
        let full = room?.photo.flatMap { ImagePrep.downsampled(data: $0, maxSide: 2048) }
        onStart(ScanRequest(tool: tool, style: fromPhoto ? nil : style, budget: budget.rawValue, swapItem: swapItem,
                            styleFromPhoto: fromPhoto, kind: kind, wish: wish, photo: full, layoutData: room?.layoutData))
    }

    // MARK: Vorhaben, Raum, Budget

    private var setup: some View {
        VStack(spacing: 0) {
            AdaptiveRow(alignment: .center) {
                Text(T("pick.tool")).font(Grundriss.body)
                if !typeSize.isAccessibilitySize { Spacer(minLength: 8) }
                Menu {
                    Picker(T("pick.tool"), selection: $tool) {
                        ForEach(Tool.allCases) { Label($0.title, systemImage: $0.symbol).tag($0) }
                    }
                } label: { menuLabel(tool.title) }
                .accessibilityIdentifier("pick.tool")
            }
            .frame(minHeight: 52)
            Hairline()
            if tool.asksRoomKind {
                AdaptiveRow(alignment: .center) {
                    Text(T("pick.kind")).font(Grundriss.body)
                    if !typeSize.isAccessibilitySize { Spacer(minLength: 8) }
                    Menu {
                        Picker(T("pick.kind"), selection: $kind) {
                            Text(T("pick.kind.auto")).tag(String?.none)
                            ForEach(RoomKind.indoor, id: \.self) { Text(RoomKind.title($0)).tag(String?.some($0)) }
                        }
                    } label: { menuLabel(kind.map(RoomKind.title) ?? T("pick.kind.auto")) }
                    .accessibilityIdentifier("pick.kind")
                }
                .frame(minHeight: 52)
                Hairline()
            }
            budgetRow
        }
        .padding(.horizontal, 16)
        .grundrissBox()
    }

    private func menuLabel(_ text: String) -> some View {
        HStack(spacing: 6) {
            Text(text).font(Grundriss.strong).multilineTextAlignment(.trailing)
            Image(systemName: "chevron.up.chevron.down").font(.footnote.weight(.semibold))
        }
        .foregroundStyle(Grundriss.accent)
        .frame(minHeight: PremiumMetrics.tapTarget)
        .contentShape(Rectangle())
    }

    private var budgetRow: some View {
        let all = Budget.allCases
        let index = all.firstIndex(of: budget) ?? 0
        return AdaptiveRow(alignment: .center) {
            Text(T("pick.budget")).font(Grundriss.body)
            if !typeSize.isAccessibilitySize { Spacer(minLength: 8) }
            HStack(spacing: 4) {
                stepButton("minus", enabled: index > 0) { budget = all[index - 1] }
                Text(budget.title)
                    .font(Grundriss.strong)
                    .monospacedDigit()
                    .frame(minWidth: 72)
                stepButton("plus", enabled: index < all.count - 1) { budget = all[index + 1] }
            }
        }
        .frame(minHeight: 60)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("pick.budget"))
        .accessibilityValue(budget.title)
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: if index < all.count - 1 { budget = all[index + 1] }
            case .decrement: if index > 0 { budget = all[index - 1] }
            @unknown default: break
            }
        }
    }

    private func stepButton(_ symbol: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(enabled ? Grundriss.ink : Grundriss.mute.opacity(0.6))
                .frame(width: PremiumMetrics.tapTarget, height: PremiumMetrics.tapTarget)
                .background(Circle().fill(Grundriss.bg))
                .overlay(Circle().strokeBorder(Grundriss.line, lineWidth: Grundriss.hairline))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
    }

    private func field(_ title: String, placeholder: String, text: Binding<String>, limit: Int) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            SectionLabel(title)
            TextField(placeholder, text: text, axis: .vertical)
                .font(Grundriss.body)
                .textFieldStyle(.plain)
                .lineLimit(1...4)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(minHeight: 48)
                .grundrissBox()
                .accessibilityLabel(title)
                .onChange(of: text.wrappedValue) { _, value in
                    if value.count > limit { text.wrappedValue = String(value.prefix(limit)) }
                }
        }
    }

    // MARK: Stil

    private var visibleStyles: [Style] {
        if showsAllStyles { return Style.allCases }
        var list = Array(Style.allCases.prefix(Self.shortList))
        if let style, !list.contains(style) { list.append(style) }
        return list
    }

    private var columns: [GridItem] {
        let column = GridItem(.flexible(), spacing: 12, alignment: .top)
        return typeSize.isAccessibilitySize ? [column] : [column, column]
    }

    private var styleSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(T("pick.style"))
            LazyVGrid(columns: columns, alignment: .leading, spacing: 16) {
                tile(title: T("style.auto"), detail: T("style.auto.m"), selected: !fromPhoto && style == nil) {
                    mosaic
                } action: {
                    style = nil
                    fromPhoto = false
                }
                ForEach(visibleStyles) { item in
                    tile(title: item.title, detail: item.materials, selected: !fromPhoto && style == item) {
                        Image(item.imageName).resizable().scaledToFill()
                    } action: {
                        style = item
                        fromPhoto = false
                    }
                }
                // Das Vorbild kommt als zweites Foto dazu; mit einem schon gespeicherten Foto gibt es keine Aufnahme.
                if photo == nil {
                    tile(title: T("style.photo"), detail: T("style.photo.m"), selected: fromPhoto) {
                        symbolArea("photo.on.rectangle.angled")
                    } action: { fromPhoto = true }
                    .accessibilityIdentifier("pick.style.photo")
                }
            }
            if !showsAllStyles {
                Button { showsAllStyles = true } label: {
                    Text(T("pick.all", Style.allCases.count))
                        .font(Grundriss.rowTitle)
                        .foregroundStyle(Grundriss.accent)
                        .frame(minHeight: PremiumMetrics.tapTarget)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("pick.more")
            }
        }
    }

    /// „Passend“: vier Stile in einem Bild, weil noch keiner feststeht.
    private var mosaic: some View {
        let styles: [Style] = [.scandinavian, .midcentury, .natural, .loft]
        return HStack(spacing: 2) {
            ForEach(styles) { style in
                Color.clear.overlay { Image(style.imageName).resizable().scaledToFill() }.clipped()
            }
        }
    }

    private func symbolArea(_ symbol: String) -> some View {
        ZStack {
            Grundriss.tint
            Image(systemName: symbol).font(.system(size: 28)).foregroundStyle(Grundriss.accent)
        }
    }

    /// Stil-Kachel: Bild randlos in der Rundung, darunter Name und Materialien; die gewählte mit Akzentrand am Bild.
    private func tile<Art: View>(title: String, detail: String, selected: Bool, @ViewBuilder art: () -> Art,
                                 action: @escaping () -> Void) -> some View {
        let picture = art()
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        return Button(action: action) {
            VStack(alignment: .leading, spacing: 4) {
                Color.clear
                    .frame(maxWidth: .infinity).frame(height: 118)
                    .overlay { picture }
                    .clipShape(shape)
                    .overlay(shape.strokeBorder(selected ? Grundriss.accent : Color.clear, lineWidth: 3))
                    .overlay(alignment: .topTrailing) {
                        if selected {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.title3)
                                .symbolRenderingMode(.palette)
                                .foregroundStyle(Grundriss.onAccent, Grundriss.accentFill)
                                .padding(8)
                        }
                    }
                    .padding(.bottom, 4)
                Text(title).font(Grundriss.rowTitle).foregroundStyle(Grundriss.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(detail).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title + ", " + detail)
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
    }
}

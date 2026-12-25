import SwiftUI
import PhotoCore

/// Vor der Kamera: oben der gewählte Stil groß, darunter die anderen, dann Vorhaben, Raum, Budget und Wunsch, ein Knopf.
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

    @State private var wantsWish = false
    @FocusState private var wishFocus: Bool
    /// Stil, der beim Öffnen gewählt war; steht vorn in der Reihe.
    private let lead: Style

    init(room: SavedRoom? = nil, onStart: @escaping (ScanRequest) -> Void) {
        self.room = room
        self.onStart = onStart
        let known = room?.proposal?.room.kind
        _tool = State(initialValue: room?.tool ?? .room)
        _kind = State(initialValue: known.flatMap { RoomKind.indoor.contains($0) ? $0 : nil })
        lead = room?.style ?? .japandi
        _style = State(initialValue: room == nil ? .japandi : nil)
        _budget = State(initialValue: room.flatMap { Budget(rawValue: $0.budget) } ?? .b800)
        _showsAllStyles = State(initialValue: room != nil)
    }

    private var photo: UIImage? { room?.photoImage }
    private var missesItem: Bool { tool == .swap && swapItem.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        VStack(spacing: 0) {
            Kopfleiste(title: room?.name ?? "", leading: .init(title: T("common.cancel")) { dismiss() })
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    GrundrissTitle(title: room == nil ? T("pick.title") : T("pick.title.again"), font: Grundriss.page)
                    if showsAllStyles { grid } else { chosen }
                    setup
                    Rollfuss { footer }.padding(.horizontal, -Grundriss.gutter)
                }
                .padding(.horizontal, Grundriss.gutter)
                .padding(.top, 4)
                .rollEnde()
                .padding(.bottom, 20)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .festerFuss { footer }
        .grundrissScreen()
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !core.purchases.hasAccess, core.gate.freeScans > 0, core.gate.freeScansLeft > 0 {
                Text(T("pick.free", core.gate.freeScans - core.gate.freeScansLeft + 1, core.gate.freeScans))
                    .font(Grundriss.note)
                    .foregroundStyle(Grundriss.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button(action: start) {
                if photo == nil {
                    Label(T("pick.start"), systemImage: "camera")
                } else {
                    Text(T("pick.start.again"))
                }
            }
            .buttonStyle(.grundriss)
            .disabled(missesItem)
            .accessibilityIdentifier("pick.start")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func start() {
        // Für die Auswertung und den neuen Raum das Foto in voller gespeicherter Größe, nicht das kleine Vorschaubild.
        let full = room?.photo.flatMap { ImagePrep.downsampled(data: $0, maxSide: 2048) }
        onStart(ScanRequest(tool: tool, style: fromPhoto ? nil : style, budget: budget.rawValue, swapItem: swapItem,
                            styleFromPhoto: fromPhoto, kind: kind, wish: wish, photo: full, layoutData: room?.layoutData))
    }

    // MARK: Vorhaben, Raum, Budget, Wunsch

    private var setup: some View {
        VStack(alignment: .leading, spacing: 0) {
            Menu {
                Picker(T("pick.tool"), selection: $tool) {
                    ForEach(Tool.allCases) { Label($0.title, systemImage: $0.symbol).tag($0) }
                }
            } label: { AngabeZeile(title: T("pick.tool"), value: tool.title, arrow: "chevron.up.chevron.down") }
                .accessibilityIdentifier("pick.tool")
            Hairline()
            if tool == .swap {
                field(T("pick.swap"), placeholder: T("pick.swap.placeholder"), text: $swapItem, limit: 80)
                Hairline()
            }
            if tool.asksRoomKind {
                Menu {
                    Picker(T("pick.kind"), selection: $kind) {
                        Text(T("pick.kind.auto")).tag(String?.none)
                        ForEach(RoomKind.indoor, id: \.self) { Text(RoomKind.title($0)).tag(String?.some($0)) }
                    }
                } label: {
                    AngabeZeile(title: T("pick.kind"), value: kind.map(RoomKind.title) ?? T("pick.kind.auto"), arrow: "chevron.up.chevron.down")
                }
                .accessibilityIdentifier("pick.kind")
                Hairline()
            }
            budgetRow
            Hairline()
            wishRow
        }
        .tint(Grundriss.ink)
    }

    private var budgetRow: some View {
        let all = Budget.allCases
        let index = all.firstIndex(of: budget) ?? 0
        return StufenZeile(title: T("pick.budget"), value: budget.title, canLower: index > 0, canRaise: index < all.count - 1,
                           isCompact: true) { step in
            budget = all[min(all.count - 1, max(0, index + step))]
        }
    }

    /// Der Wunsch ist freiwillig: eine Zeile, die erst beim Antippen zum Textfeld wird.
    @ViewBuilder private var wishRow: some View {
        if wantsWish || !wish.isEmpty {
            field(T("pick.wish.short"), placeholder: T("pick.wish.placeholder"), text: $wish, limit: 200)
                .focused($wishFocus)
        } else {
            Button {
                wantsWish = true
                wishFocus = true
            } label: { AngabeZeile(title: T("pick.wish.short"), value: T("pick.wish.optional")) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("pick.wish")
        }
    }

    private func field(_ title: String, placeholder: String, text: Binding<String>, limit: Int) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(Grundriss.body)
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
        .padding(.vertical, 12)
    }

    // MARK: Stil

    /// Was als Stil gewählt sein kann.
    private enum Choice: Hashable {
        case auto, photo, style(Style)
    }

    private var choice: Choice { fromPhoto ? .photo : (style.map(Choice.style) ?? .auto) }

    private func choose(_ new: Choice) {
        switch new {
        case .auto: style = nil; fromPhoto = false
        case .photo: fromPhoto = true
        case .style(let item): style = item; fromPhoto = false
        }
    }

    private func title(_ item: Choice) -> String {
        switch item {
        case .auto: T("style.auto")
        case .photo: T("style.photo.short")
        case .style(let style): style.title
        }
    }

    private func detail(_ item: Choice) -> String {
        switch item {
        case .auto: T("style.auto.m")
        case .photo: T("style.photo.m")
        case .style(let style): style.materials
        }
    }

    /// Reihe unter dem großen Bild: zuerst der Stil, der beim Öffnen gewählt war. Die Reihenfolge springt beim Tippen nicht um.
    private var reel: [Choice] {
        var list: [Choice] = [.style(lead)]
        // Das Vorbild kommt als zweites Foto dazu; mit einem schon gespeicherten Foto gibt es keine Aufnahme.
        if photo == nil { list.append(.photo) }
        list.append(.auto)
        return list + Style.allCases.filter { $0 != lead }.map(Choice.style)
    }

    @ViewBuilder
    private func art(_ item: Choice, symbol: CGFloat) -> some View {
        switch item {
        case .auto: mosaic
        case .photo:
            ZStack {
                Grundriss.card
                Image(systemName: "photo").font(.system(size: symbol)).foregroundStyle(Grundriss.accent)
            }
        case .style(let style): Image(style.imageName).resizable().scaledToFill()
        }
    }

    /// Der gewählte Stil groß, die anderen als Reihe zum Antippen.
    private var chosen: some View {
        VStack(alignment: .leading, spacing: 12) {
            Color.clear
                .frame(maxWidth: .infinity)
                .frame(height: typeSize.isAccessibilitySize ? 150 : 196)
                .overlay { art(choice, symbol: 40) }
                .clipShape(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous))
                .accessibilityHidden(true)
            AdaptiveRow(alignment: .center) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(title(choice)).font(Grundriss.heading)
                    Text(detail(choice)).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                }
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .combine)
                if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                Button { showsAllStyles = true } label: {
                    Text(T("pick.all", Style.allCases.count))
                        .font(Grundriss.noteStrong)
                        .foregroundStyle(Grundriss.accent)
                        .multilineTextAlignment(.trailing)
                        .frame(minHeight: PremiumMetrics.tapTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("pick.more")
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 12) {
                    ForEach(reel, id: \.self) { item in
                        small(item)
                    }
                }
                .padding(.horizontal, Grundriss.gutter)
                .padding(.vertical, 3)
            }
            .padding(.horizontal, -Grundriss.gutter)
        }
    }

    private func small(_ item: Choice) -> some View {
        let isOn = item == choice
        let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)
        let width: CGFloat = typeSize.isAccessibilitySize ? 150 : 88
        return Button { choose(item) } label: {
            VStack(spacing: 5) {
                Color.clear
                    .frame(width: width, height: 64)
                    .overlay { art(item, symbol: 22) }
                    .clipShape(shape)
                    .overlay { if isOn { shape.inset(by: -2).stroke(Grundriss.accent, lineWidth: 3) } }
                Text(title(item))
                    .font(isOn ? Grundriss.smallStrong : Grundriss.small)
                    .foregroundStyle(isOn ? Grundriss.ink : Grundriss.mute)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .frame(width: width)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title(item) + ", " + detail(item))
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .accessibilityIdentifier(item == .photo ? "pick.style.photo" : "")
    }

    private var columns: [GridItem] {
        let column = GridItem(.flexible(), spacing: 12, alignment: .top)
        return typeSize.isAccessibilitySize ? [column] : [column, column]
    }

    /// Alle Stile als Raster.
    private var grid: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: 16) {
            ForEach(reel, id: \.self) { item in
                tile(title: title(item), detail: detail(item), selected: item == choice) {
                    art(item, symbol: 28)
                } action: { choose(item) }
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
                Text(title).font(Grundriss.strong).foregroundStyle(Grundriss.ink)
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

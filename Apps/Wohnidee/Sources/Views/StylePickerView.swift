import SwiftUI
import PhotoCore

/// Vor der Kamera: oben der gewählte Stil groß, darunter alle Stile als Reihe zum Wischen, dann Budget und Vorhaben, ein Knopf.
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
    @State private var fromPhoto = false
    @State private var showsTask = false
    @State private var keeps: Set<Keep> = []
    @State private var asksDiscard = false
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
    }

    /// Der heutige Stand, nicht das erste Foto: Der neue Vorschlag soll zu dem Zimmer passen, wie es jetzt ist.
    private var photo: UIImage? { room?.workImage }
    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Getipptes geht nicht still verloren: Beim Schließen wird dann gefragt.
    private var hasTyped: Bool { !(wish + swapItem).trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    private var missesItem: Bool { tool == .swap && swapItem.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        FotoSeite(height: isLarge ? .fixed(160) : .fills(least: 170, most: 420)) { height in
            picture(height)
        } content: {
            VStack(alignment: .leading, spacing: 0) {
                chosen.padding(.horizontal, Grundriss.gutter)
                reel.padding(.top, 14)
                // Beim eigenen Vorbild zeigt nur die Reihe Beispielräume; das Schild im großen Bild fehlt dann.
                if choice == .photo {
                    Text(T("style.sample")).font(Grundriss.small).foregroundStyle(Grundriss.mute)
                        .padding(.horizontal, Grundriss.gutter)
                }
                // In größter Schrift kommt das Budget vor den beiden Nebenwegen, sonst verdeckt es der Fuß.
                // Etwas kleiner als der übrige Text, damit „Zimmer umgestalten“ ganz über dem Fuß steht.
                if isLarge {
                    setup.dynamicTypeSize(...DynamicTypeSize.accessibility3)
                        .padding(.horizontal, Grundriss.gutter).padding(.top, 14)
                }
                shortcuts.padding(.horizontal, Grundriss.gutter).padding(.top, 6)
                if !isLarge { setup.padding(.horizontal, Grundriss.gutter) }
                if isLarge { materials.padding(.horizontal, Grundriss.gutter).padding(.top, 14) }
                if isLarge, let freeNote {
                    Text(freeNote).font(Grundriss.note).foregroundStyle(Grundriss.mute).padding(Grundriss.gutter)
                }
            }
            .padding(.top, 20)
        }
        .festerFuss { footer }
        .grundrissScreen()
        .ungesichert(hasTyped, asks: $asksDiscard) { dismiss() }
        // Ein anderes Vorhaben bietet andere Teile an; was dort nicht zur Wahl steht, gilt nicht mehr.
        .onChange(of: tool) { _, new in
            let left = keeps.intersection(Keep.options(for: new))
            keeps = new == .color && left.count > 1 ? [] : left
        }
        .sheet(isPresented: $showsTask) {
            VorhabenBlatt(tool: $tool, kind: $kind, swapItem: $swapItem, wish: $wish)
        }
    }

    /// „Das ist Ihr 2. von 3 Gratisvorschlägen.“
    private var freeNote: String? {
        guard !core.purchases.hasAccess, core.gate.freeScans > 0, core.gate.freeScansLeft > 0 else { return nil }
        return T("pick.free", core.gate.freeScans - core.gate.freeScansLeft + 1, core.gate.freeScans)
    }

    private var footer: some View {
        VStack(spacing: 10) {
            if !isLarge, let freeNote {
                Text(freeNote).font(Grundriss.small).foregroundStyle(Grundriss.mute)
                    .multilineTextAlignment(.center)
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
        .frame(maxWidth: .infinity)
    }

    private func start() {
        // Für die Auswertung und den neuen Raum das Foto in voller gespeicherter Größe, nicht das kleine Vorschaubild.
        let full = (room?.currentPhoto ?? room?.photo).flatMap { ImagePrep.downsampled(data: $0, maxSide: 2048) }
        onStart(ScanRequest(tool: tool, style: fromPhoto ? nil : style, budget: budget.rawValue, swapItem: swapItem,
                            styleFromPhoto: fromPhoto, kind: kind, wish: wish,
                            keeps: keeps.intersection(Keep.options(for: tool)), photo: full, layoutData: room?.layoutData))
    }

    // MARK: Stil

    /// Was als Stil gewählt sein kann.
    private enum Choice: Hashable {
        case auto, photo, style(Style)
    }

    private var choice: Choice { fromPhoto ? .photo : (style.map(Choice.style) ?? .auto) }

    private func choose(_ new: Choice) {
        Haptics.tick()
        switch new {
        case .auto: style = nil; fromPhoto = false
        case .photo: fromPhoto = true
        case .style(let item): style = item; fromPhoto = false
        }
    }

    private var title: String {
        switch choice {
        case .auto: T("style.auto")
        case .photo: T("style.photo")
        case .style(let style): style.title
        }
    }

    private var detail: String {
        switch choice {
        case .auto: T("style.auto.m")
        case .photo: T("style.photo.m")
        case .style(let style): style.materials
        }
    }

    private func picture(_ height: CGFloat) -> some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .overlay { art }
            .clipped()
            .accessibilityHidden(true)
            .overlay(alignment: .top) { UhrSchleier() }
            // In größter Schrift ist das Bild so niedrig, dass das Schild links an den Schließen-Knopf stieße.
            .overlay(alignment: isLarge ? .bottomTrailing : .bottomLeading) {
                if choice != .photo { FotoSchild(text: T("style.sample")).padding(.horizontal, Grundriss.gutter).padding(.bottom, 14) }
            }
            .overlay(alignment: .topLeading) {
                RundKnopf(symbol: "xmark", label: coreText("common.close"), isOnPhoto: true) {
                    if hasTyped { asksDiscard = true } else { dismiss() }
                }
                    .padding(.horizontal, Grundriss.gutter)
                    .modifier(UnterUhr())
            }
    }

    @ViewBuilder private var art: some View {
        switch choice {
        case .auto: mosaic
        case .photo:
            ZStack {
                Grundriss.card
                Image(systemName: "photo").font(.system(size: 44)).foregroundStyle(Grundriss.mute)
            }
        case .style(let style): Image(style.imageName).resizable().scaledToFill()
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

    private var chosen: some View {
        VStack(alignment: .leading, spacing: 2) {
            if room != nil {
                Text(T("pick.title.again")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            GrundrissTitle(title: title)
            // In größter Schrift stehen Budget und Vorhaben vor den Materialien.
            if !isLarge { materials }
        }
        .accessibilityElement(children: .combine)
    }

    private var materials: some View {
        Text(detail).font(Grundriss.note).foregroundStyle(Grundriss.mute).fixedSize(horizontal: false, vertical: true)
    }

    /// Alle Stile zum Wischen, zuerst der, der beim Öffnen gewählt war. Die Reihenfolge springt beim Tippen nicht um.
    private var reel: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 12) {
                ForEach([lead] + Style.allCases.filter { $0 != lead }) { tile($0) }
            }
            .padding(.horizontal, Grundriss.gutter)
            .padding(.vertical, 6)
        }
    }

    private func tile(_ item: Style) -> some View {
        let isOn = choice == .style(item)
        let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)
        let width: CGFloat = isLarge ? 124 : 76
        return Button { choose(.style(item)) } label: {
            VStack(spacing: 9) {
                Color.clear
                    .frame(width: width, height: isLarge ? 76 : 88)
                    .overlay { Image(item.tileName).resizable().scaledToFill() }
                    .clipShape(shape)
                    .overlay { if isOn { shape.inset(by: -3.5).stroke(Grundriss.ink, lineWidth: 3) } }
                Text(item.title)
                    .font(isOn ? Grundriss.smallStrong : Grundriss.small)
                    .foregroundStyle(isOn ? Grundriss.ink : Grundriss.mute)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(width: width + 6)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.title + ", " + item.materials)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    /// Zwei Wege ohne festen Stil: ein Vorbild als zweites Foto oder die Wahl der Auswertung überlassen.
    private var shortcuts: some View {
        AdaptiveRow(alignment: .center, spacing: 12) {
            // Das Vorbild kommt als zweites Foto dazu; mit einem schon gespeicherten Foto gibt es keine Aufnahme.
            if photo == nil {
                shortcut(T("style.photo"), symbol: "photo", isOn: choice == .photo) { choose(.photo) }
                    .accessibilityIdentifier("pick.style.photo")
                if !isLarge { Spacer(minLength: 0) }
            }
            shortcut(T("style.auto.long"), symbol: nil, isOn: choice == .auto) { choose(.auto) }
                .accessibilityIdentifier("pick.style.auto")
        }
    }

    private func shortcut(_ title: String, symbol: String?, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isOn {
                    Image(systemName: "checkmark")
                } else if let symbol {
                    Image(systemName: symbol)
                }
                Text(title).lineLimit(isLarge ? 2 : 1).minimumScaleFactor(0.7)
            }
            .font(Grundriss.noteStrong)
            .foregroundStyle(Grundriss.ink)
            .frame(minHeight: PremiumMetrics.tapTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    // MARK: Budget und Vorhaben

    private var setup: some View {
        let all = Budget.allCases
        let index = all.firstIndex(of: budget) ?? 0
        return VStack(alignment: .leading, spacing: 0) {
            Hairline()
            StufenZeile(title: T("pick.budget"), value: budget.title, canLower: index > 0, canRaise: index < all.count - 1,
                        isCompact: true) { step in
                budget = all[min(all.count - 1, max(0, index + step))]
            }
            Hairline()
            Button { showsTask = true } label: { AngabeZeile(title: T("pick.tool"), value: task) }
                .accessibilityIdentifier("pick.tool")
            if tool == .swap {
                Hairline()
                // Ohne diese Angabe kann es nicht losgehen, darum steht sie hier.
                Button { showsTask = true } label: { AngabeZeile(title: T("pick.swap"), value: missesItem ? "" : swapItem) }
            }
            if !Keep.options(for: tool).isEmpty {
                Hairline()
                keepRow
            }
        }
        .buttonStyle(.plain)
    }

    /// „Das bleibt so“: antippen, was der Vorschlag nicht ersetzen soll.
    private var keepRow: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("keep.title")).font(Grundriss.body).foregroundStyle(Grundriss.ink)
                .accessibilityAddTraits(.isHeader)
            AdaptiveRow(alignment: .center, spacing: 18) {
                ForEach(Keep.options(for: tool)) { item in
                    let isOn = keeps.contains(item)
                    shortcut(item.title, symbol: "circle", isOn: isOn) {
                        Haptics.tick()
                        keeps = Keep.toggle(item, in: keeps, tool: tool)
                    }
                    .accessibilityIdentifier("pick.keep." + item.rawValue)
                }
            }
        }
        .padding(.top, 10)
        .padding(.bottom, 2)
    }

    /// „Zimmer umgestalten“, mit Raum, wenn einer vorgegeben ist.
    private var task: String {
        let place = tool.asksRoomKind ? kind.map(RoomKind.title) : nil
        return [tool.title, place ?? ""].filter { !$0.isEmpty }.joined(separator: ", ")
    }
}

/// Vorhaben, Raum, Teil und Wunsch. Alles gilt sofort.
private struct VorhabenBlatt: View {
    @Binding var tool: Tool
    @Binding var kind: String?
    @Binding var swapItem: String
    @Binding var wish: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            RundKnopf(symbol: "xmark", label: coreText("common.close")) { dismiss() }
                .padding(.horizontal, Grundriss.gutter)
                .padding(.top, 16)
                .padding(.bottom, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    GrundrissTitle(title: T("pick.title"), font: Grundriss.page)
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(Tool.allCases) { item in
                            option(item)
                            Hairline()
                        }
                    }
                    if tool == .swap {
                        field(T("pick.swap"), placeholder: T("pick.swap.placeholder"), text: $swapItem, limit: 80)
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
                        .tint(Grundriss.ink)
                        .accessibilityIdentifier("pick.kind")
                    }
                    field(T("pick.wish.short") + ", " + T("pick.wish.optional"), placeholder: T("pick.wish.placeholder"), text: $wish, limit: 200)
                        .accessibilityIdentifier("pick.wish")
                }
                .padding(.horizontal, Grundriss.gutter)
                .padding(.bottom, PremiumMetrics.section)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .grundrissScreen()
    }

    private func option(_ item: Tool) -> some View {
        let isOn = item == tool
        return Button {
            Haptics.tick()
            tool = item
        } label: {
            HStack(spacing: 14) {
                Image(systemName: item.symbol).font(.system(size: 18, weight: .regular)).frame(width: 30).accessibilityHidden(true)
                Text(item.title).font(isOn ? Grundriss.strong : Grundriss.body)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                WahlPunkt(isOn: isOn)
            }
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private func field(_ title: String, placeholder: String, text: Binding<String>, limit: Int) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(Grundriss.body).accessibilityHidden(true)
            TextField(placeholder, text: text, axis: .vertical)
                .font(Grundriss.body)
                .textFieldStyle(.plain)
                .lineLimit(1...4)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(minHeight: 50)
                .grundrissBox()
                .accessibilityLabel(title)
                .onChange(of: text.wrappedValue) { _, value in
                    if value.count > limit { text.wrappedValue = String(value.prefix(limit)) }
                }
        }
    }
}

/// Runde Wahl: gewählt als schwarzer Ring, sonst ein leerer Kreis.
struct WahlPunkt: View {
    let isOn: Bool

    var body: some View {
        Circle()
            .strokeBorder(isOn ? Grundriss.ink : Grundriss.outline, lineWidth: isOn ? 7 : 1.6)
            .frame(width: 26, height: 26)
            .accessibilityHidden(true)
    }
}

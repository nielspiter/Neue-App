import SwiftUI
import PhotoCore

/// Farbprobe: Wand im eigenen Foto antippen, sofort in der neuen Farbe sehen, darunter den Farbbedarf rechnen.
/// Läuft ganz auf dem iPhone, ohne KI, ohne Netz und ohne Gratis-Zähler.
struct PaintView: View {
    let photo: UIImage
    let palette: [InteriorProposal.Swatch]
    let layout: RoomPlan?
    /// Fertige Probe; beides `nil`, wenn der Nutzer sie entfernt hat.
    let onSave: (PaintDraft?, UIImage?) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var draft: PaintDraft
    @State private var pixels: PixelImage?
    @State private var rendered: UIImage?
    @State private var showsBefore = false
    @State private var keeps = false
    @State private var isWorking = false
    @State private var field: WallField?
    @State private var showsNeed = false
    @State private var need: PaintNeed
    /// Erst nach einer eigenen Eingabe (oder mit gestelltem Raum) stimmt der Bedarf für dieses Zimmer.
    private let startNeed: PaintNeed

    init(photo: UIImage, palette: [InteriorProposal.Swatch], layout: RoomPlan?, draft: PaintDraft?,
         onSave: @escaping (PaintDraft?, UIImage?) -> Void) {
        self.photo = photo
        self.palette = palette
        self.layout = layout
        self.onSave = onSave
        let colors = PaintColor.choices(palette)
        let first = colors.first { WallPaint.rgb($0.hex) != nil } ?? PaintColor(hex: "#9DAA8F", name: "")
        _draft = State(initialValue: draft ?? PaintDraft(hex: first.hex, name: first.name))
        // Im Foto wird meist eine Wand gefärbt: Los geht es mit einer Wand in Raumbreite.
        let start = PaintNeed(wallLength: layout?.width ?? 400, height: layout?.height ?? 250)
        startNeed = start
        _need = State(initialValue: start)
    }

    var body: some View {
        VStack(spacing: 0) {
            Kopfleiste(title: T("paint.title"), leading: .init(title: T("common.cancel")) { dismiss() },
                       trailing: Kopfleiste.Knopf(title: T("common.save"), isStrong: true, isEnabled: !isWorking, identifier: "paint.save") { save() })
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 12) {
                        picture
                        VStack(alignment: .leading, spacing: 12) {
                            tools
                            Text(hint).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.horizontal, Grundriss.gutter)
                        colours
                    }
                    fineTuning.padding(.horizontal, Grundriss.gutter)
                    calculator.padding(.horizontal, Grundriss.gutter)
                }
                .padding(.bottom, PremiumMetrics.section)
            }
        }
        .grundrissScreen()
        .task(id: draft) { await render() }
    }

    // MARK: Foto

    private var picture: some View {
        Image(uiImage: showsBefore ? photo : (rendered ?? photo))
            .resizable()
            .scaledToFit()
            .frame(maxWidth: .infinity)
            .overlay {
                GeometryReader { geo in
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture { location in
                            add(x: location.x / max(geo.size.width, 1), y: location.y / max(geo.size.height, 1))
                        }
                }
            }
            .overlay(alignment: .bottomLeading) {
                if rendered != nil { FotoSchild(text: showsBefore ? T("room.before.label") : T("paint.tag")).padding(12) }
            }
            .overlay(alignment: .topTrailing) {
                if isWorking { ProgressView().padding(10).background(.regularMaterial, in: Circle()).padding(10) }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("paint.photo.a11y"))
            // Ohne Zielen: färbt die Wand oben in der Mitte des Fotos.
            .accessibilityAction(named: Text(T("paint.a11y.top"))) { add(x: 0.5, y: 0.25) }
    }

    /// Drei gleiche Werkzeuge unter dem Bild; auf dem Foto liegt nichts als das Schild.
    private var tools: some View {
        let isEmpty = draft.points.isEmpty
        return HStack(spacing: 10) {
            tool("arrow.uturn.backward", T("paint.undo"), isEnabled: !isEmpty) { draft.points.removeLast() }
            tool("lasso", T("paint.keep"), isOn: keeps, isEnabled: !isEmpty) {
                keeps.toggle()
                showsBefore = false
            }
            tool("square.lefthalf.filled", T("room.before.label"), isOn: showsBefore, isEnabled: rendered != nil) { showsBefore.toggle() }
        }
    }

    private func tool(_ symbol: String, _ title: String, isOn: Bool = false, isEnabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: symbol).font(.system(size: 17, weight: .semibold))
                Text(title).font(Grundriss.smallStrong).lineLimit(1).minimumScaleFactor(0.6)
            }
            .foregroundStyle(isOn ? Grundriss.accent : (isEnabled ? Grundriss.ink : Grundriss.mute))
            .padding(.horizontal, 6)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(isOn ? Grundriss.tint : Grundriss.card))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private var hint: String {
        if draft.points.isEmpty { return T("paint.hint") }
        return keeps ? T("paint.hint.keep") : T("paint.hint.more")
    }

    // MARK: Farbe

    private var colours: some View {
        let choices = PaintColor.choices(palette)
        let isOwn = !choices.contains { $0.hex == draft.hex }
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 14) {
                ForEach(choices) { color in
                    Button {
                        draft.hex = color.hex
                        draft.name = color.name
                    } label: { chip(color.name, Color(hexString: color.hex), isOn: draft.hex == color.hex) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(color.name)
                    .accessibilityAddTraits(draft.hex == color.hex ? .isSelected : [])
                }
                chip(T("paint.own"), isOwn ? Color(hexString: draft.hex) : Grundriss.card, isOn: isOwn)
                    .overlay(alignment: .top) {
                        ColorPicker(T("paint.own"), selection: ownColor, supportsOpacity: false)
                            .labelsHidden()
                            .frame(width: 60, height: 60)
                    }
                    .accessibilityElement(children: .contain)
            }
            .padding(.horizontal, Grundriss.gutter)
        }
    }

    private func chip(_ name: String, _ color: Color, isOn: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)
        return VStack(spacing: 5) {
            shape.fill(color)
                .frame(width: 52, height: 52)
                .overlay(shape.strokeBorder(Color.black.opacity(0.08), lineWidth: Grundriss.hairline))
                .padding(4)
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(isOn ? Grundriss.accent : Color.clear, lineWidth: 2.5))
            Text(name)
                .font(isOn ? Grundriss.smallStrong : Grundriss.small)
                .foregroundStyle(isOn ? Grundriss.ink : Grundriss.mute)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .frame(width: 66)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        }
    }

    private var ownColor: Binding<Color> {
        Binding(get: { Color(hexString: draft.hex) }, set: { color in
            draft.hex = PaintColor.hex(of: color)
            draft.name = T("paint.own")
        })
    }

    /// Läuft die Farbe auf Möbel oder Decke, nach links; bleiben Lücken, nach rechts.
    private var fineTuning: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("paint.range")).font(Grundriss.strong)
            Slider(value: $draft.tolerance, in: WallPaint.toleranceRange, step: 2) { Text(T("paint.range")) }
                .tint(Grundriss.accentFill)
            HStack {
                Text(T("paint.range.less"))
                Spacer(minLength: 12)
                Text(T("paint.range.more"))
            }
            .font(Grundriss.small)
            .foregroundStyle(Grundriss.mute)
            .accessibilityHidden(true)
        }
    }

    // MARK: Farbbedarf

    private var calculator: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 0) {
                Text(need.coats == 1 ? T("need.for.one", need.area.short) : T("need.for", need.area.short, need.coats))
                    .font(Grundriss.note).foregroundStyle(Grundriss.mute)
                Text(need.litres == 1 ? T("need.litres.one") : T("need.litres", need.litres.short))
                    .font(Grundriss.bigFigure).tracking(-1.6).minimumScaleFactor(0.6)
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
            VStack(alignment: .leading, spacing: 0) {
                Hairline()
                Button { showsNeed.toggle() } label: {
                    AngabeZeile(title: showsNeed ? T("need.title") : T("need.walls"), value: showsNeed ? "" : metres(need.wallLength),
                                arrow: showsNeed ? "chevron.up" : "chevron.down")
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("need.toggle")
                if showsNeed {
                    row(T("need.walls"), metres(need.wallLength), $need.wallLength, in: 50...6000, step: 25)
                    row(T("need.height"), metres(need.height), $need.height, in: 150...500, step: 5)
                    row(T("need.openings"), T("unit.sqm", (Double(need.halfOpenings) / 2).short), $need.halfOpenings, in: 0...80, step: 1)
                    row(T("need.coats"), "\(need.coats)", $need.coats, in: 1...4, step: 1)
                    row(T("need.coverage"), T("unit.sqm", "\(need.coverage)"), $need.coverage, in: 3...14, step: 1)
                }
                Hairline()
            }
            Text(T("need.note")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
        }
    }

    private func metres(_ cm: Int) -> String {
        T("unit.m", (Double(cm) / 100).formatted(.number.precision(.fractionLength(2)).locale(AppLanguage.locale)))
    }

    private func row(_ title: String, _ text: String, _ value: Binding<Int>, in range: ClosedRange<Int>, step: Int) -> some View {
        VStack(spacing: 0) {
            Hairline()
            StufenZeile(title: title, value: text, canLower: value.wrappedValue > range.lowerBound, canRaise: value.wrappedValue < range.upperBound) { sign in
                value.wrappedValue = min(max(value.wrappedValue + sign * step, range.lowerBound), range.upperBound)
            }
        }
    }

    // MARK: Rechnen

    private func add(x: Double, y: Double) {
        guard (0...1).contains(x), (0...1).contains(y) else { return }
        showsBefore = false
        // „Ausnehmen“ gilt für einen Tipp, danach wird wieder gefärbt.
        draft.points.append(PaintPoint(x: x, y: y, keeps: keeps))
        keeps = false
    }

    private func render() async {
        if pixels == nil {
            let source = photo
            isWorking = true
            let ready = await Task.detached(priority: .userInitiated) { () -> (PixelImage, WallField)? in
                guard let image = PixelImage(source) else { return nil }
                return (image, WallField(image))
            }.value
            // Auch behalten, wenn inzwischen weitergetippt wurde: Das Foto wird nur einmal untersucht.
            pixels = ready?.0
            field = ready?.1
            guard !Task.isCancelled else { return }
        }
        guard let pixels, let field else {
            isWorking = false
            return
        }
        guard !draft.points.isEmpty else {
            rendered = nil
            isWorking = false
            return
        }
        isWorking = true
        // Beim Ziehen am Regler nicht jeden Zwischenwert rechnen.
        try? await Task.sleep(for: .milliseconds(120))
        guard !Task.isCancelled else { return }
        let current = draft
        let image = await Task.detached(priority: .userInitiated) { WallPaint.preview(of: pixels, draft: current, field: field)?.uiImage }.value
        guard !Task.isCancelled else { return }
        rendered = image
        isWorking = false
    }

    private func save() {
        if draft.points.contains(where: { !$0.keeps }), let rendered {
            var result = draft
            result.litres = layout != nil || need != startNeed ? need.litres : draft.litres
            onSave(result, rendered)
        } else {
            onSave(nil, nil)
        }
        dismiss()
    }
}

/// Wandfarbe zur Auswahl: erst die des Vorschlags, dann übliche Töne. Keine Marken und keine Herstellernummern.
struct PaintColor: Identifiable, Equatable {
    let hex: String
    let name: String
    var id: String { hex + name }

    static func choices(_ palette: [InteriorProposal.Swatch]) -> [PaintColor] {
        let own = palette.filter { !$0.code.isEmpty }.map { PaintColor(hex: $0.code, name: $0.name) }
        let common = [("#F2EEE6", "white"), ("#A9B7A0", "sage"), ("#C9B79C", "sand"), ("#9FB1BD", "blue"),
                      ("#C77F5F", "terracotta"), ("#3F5B4C", "green"), ("#D9B8B0", "rose"), ("#5B6470", "slate")]
        let standard = common.map { PaintColor(hex: $0.0, name: T("colour.\($0.1)")) }
        var seen = Set<String>()
        return (own + standard).filter { seen.insert($0.hex).inserted }
    }

    static func hex(of color: Color) -> String {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        UIColor(color).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        func part(_ value: CGFloat) -> Int { Int((min(max(value, 0), 1) * 255).rounded()) }
        return String(format: "#%02X%02X%02X", part(red), part(green), part(blue))
    }
}

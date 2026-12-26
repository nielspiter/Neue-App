import SwiftUI
import PhotoCore

/// Farbprobe: Wand im eigenen Foto antippen, sofort in der neuen Farbe sehen, darunter wie viel Farbe sie braucht.
/// Läuft ganz auf dem iPhone, ohne KI, ohne Netz und ohne Gratis-Zähler.
struct PaintView: View {
    let photo: UIImage
    let palette: [InteriorProposal.Swatch]
    let layout: RoomPlan?
    /// Fertige Probe; beides `nil`, wenn der Nutzer sie entfernt hat.
    let onSave: (PaintDraft?, UIImage?) -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var draft: PaintDraft
    /// Gefärbter Anteil des Fotos, 0 bis 1.
    @State private var share = 0.0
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

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        FotoSeite(height: isLarge ? .fixed(300) : .fills(least: 230, most: 470)) { height in
            picture(height)
                .overlay(alignment: .top) { controls }
        } content: {
            VStack(alignment: .leading, spacing: 0) {
                colours
                VStack(alignment: .leading, spacing: 0) {
                    paintNeed
                    Hairline()
                    range
                    tools.padding(.top, 14)
                }
                .padding(.horizontal, Grundriss.gutter)
                .padding(.top, 18)
            }
            .padding(.bottom, 14)
        }
        .festerFuss {
            Button(T("common.save")) { save() }
                .buttonStyle(.grundriss)
                .disabled(isWorking)
                .accessibilityIdentifier("paint.save")
        }
        .grundrissScreen()
        .task(id: draft) { await render() }
        .sheet(isPresented: $showsNeed) { BedarfBlatt(need: $need) }
    }

    // MARK: Foto

    /// Das ganze Foto in voller Höhe; was breiter oder höher ist als der Bildschirm, lässt sich herschieben.
    private func picture(_ height: CGFloat) -> some View {
        GeometryReader { geo in
            let size = SpotMap.fill(photo.size, geo.size, SpotMap.center).size
            ScrollView(axes(size, in: geo.size), showsIndicators: false) {
                Image(uiImage: showsBefore ? photo : (rendered ?? photo))
                    .resizable()
                    .frame(width: size.width, height: size.height)
                    .contentShape(Rectangle())
                    .onTapGesture { location in add(x: location.x / max(size.width, 1), y: location.y / max(size.height, 1)) }
            }
            .defaultScrollAnchor(.center)
        }
        .frame(height: height)
        .clipped()
        .overlay(alignment: .top) { UhrSchleier() }
        .overlay(alignment: .bottomLeading) { caption.padding(.horizontal, Grundriss.gutter).padding(.bottom, 14) }
        .overlay { if isWorking { ProgressView().padding(12).background(.regularMaterial, in: Circle()).allowsHitTesting(false) } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("paint.photo.a11y"))
        // Ohne Zielen: färbt die Wand oben in der Mitte des Fotos.
        .accessibilityAction(named: Text(T("paint.a11y.top"))) { add(x: 0.5, y: 0.25) }
    }

    private func axes(_ size: CGSize, in frame: CGSize) -> Axis.Set {
        var result: Axis.Set = []
        if size.width > frame.width + 1 { result.insert(.horizontal) }
        if size.height > frame.height + 1 { result.insert(.vertical) }
        return result
    }

    /// Solange etwas anzutippen ist, steht das im Bild; danach nur noch, was es zeigt.
    @ViewBuilder private var caption: some View {
        if draft.points.isEmpty || keeps {
            Text(keeps ? T("paint.hint.keep") : T("paint.hint"))
                .font(Grundriss.noteStrong)
                .foregroundStyle(Color(hex: Grundriss.inkHex))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color.white))
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .allowsHitTesting(false)
        } else if rendered != nil {
            FotoSchild(text: showsBefore ? T("room.before.label") : T("paint.tag"))
        }
    }

    private var controls: some View {
        HStack {
            RundKnopf(symbol: "xmark", label: T("common.cancel"), isOnPhoto: true) { dismiss() }
            Spacer(minLength: 0)
            RundKnopf(symbol: "arrow.uturn.backward", label: T("paint.undo"), isEnabled: !draft.points.isEmpty, isOnPhoto: true) {
                draft.points.removeLast()
            }
        }
        .padding(.horizontal, Grundriss.gutter)
        .modifier(UnterUhr())
    }

    // MARK: Farbe

    /// Farben als Felder von Rand zu Rand; das angeschnittene letzte zeigt, dass es weitergeht. Am Ende die eigene Farbe.
    private var colours: some View {
        let choices = PaintColor.choices(palette)
        let isOwn = !choices.contains { $0.hex == draft.hex }
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 2) {
                ForEach(choices) { color in
                    Button {
                        draft.hex = color.hex
                        draft.name = color.name
                    } label: { colourField(color.name, Color(hexString: color.hex), isOn: draft.hex == color.hex) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(color.name)
                    .accessibilityAddTraits(draft.hex == color.hex ? .isSelected : [])
                }
                colourField(T("paint.own"), isOwn ? Color(hexString: draft.hex) : Grundriss.card, isOn: isOwn)
                    .overlay(alignment: .top) {
                        ColorPicker(T("paint.own"), selection: ownColor, supportsOpacity: false)
                            .labelsHidden()
                            .frame(width: 60, height: 64)
                    }
                    .accessibilityElement(children: .contain)
            }
        }
        .padding(.top, 2)
    }

    private func colourField(_ name: String, _ color: Color, isOn: Bool) -> some View {
        VStack(spacing: 8) {
            Rectangle().fill(color)
                .frame(height: 64)
                .overlay {
                    if isOn {
                        // Schwarzer Rahmen mit weißer Fuge, auf jeder Farbe zu sehen.
                        Rectangle().strokeBorder(Grundriss.bg, lineWidth: 5)
                        Rectangle().strokeBorder(Grundriss.ink, lineWidth: 3)
                    }
                }
            Text(name)
                .font(isOn ? Grundriss.smallStrong : Grundriss.small)
                .foregroundStyle(isOn ? Grundriss.ink : Grundriss.mute)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, 3)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        }
        .containerRelativeFrame(.horizontal) { length, _ in length / (isLarge ? 3.4 : 5.35) }
        .contentShape(Rectangle())
    }

    private var ownColor: Binding<Color> {
        Binding(get: { Color(hexString: draft.hex) }, set: { color in
            draft.hex = PaintColor.hex(of: color)
            draft.name = T("paint.own")
        })
    }

    // MARK: Bedarf

    /// Große Literzahl; Antippen öffnet die Rechnung mit Wandlänge, Höhe und Anstrichen.
    private var paintNeed: some View {
        Button { showsNeed = true } label: {
            AdaptiveRow(alignment: .firstTextBaseline, spacing: 12) {
                LiterZahl(litres: need.litres)
                if !isLarge { Spacer(minLength: 0) }
                HStack(spacing: 10) {
                    Text(need.coats == 1 ? T("need.for.one", need.area.short) : T("need.for", need.area.short, need.coats))
                        .font(Grundriss.note).foregroundStyle(Grundriss.mute)
                        .multilineTextAlignment(isLarge ? .leading : .trailing)
                        .fixedSize(horizontal: false, vertical: true)
                    Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).accessibilityHidden(true)
                }
            }
            .foregroundStyle(Grundriss.ink)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("need.title"))
        .accessibilityIdentifier("need.toggle")
        .padding(.bottom, 8)
    }

    // MARK: Fläche

    /// Läuft die Farbe auf Möbel oder Decke, nach links; bleiben Lücken, nach rechts. Der Wert ist der gefärbte Anteil am Foto.
    private var range: some View {
        AdaptiveRow(alignment: .center, spacing: 16) {
            Text(T("paint.range")).font(Grundriss.body).accessibilityHidden(true)
            Slider(value: $draft.tolerance, in: WallPaint.toleranceRange, step: 2) { Text(T("paint.range")) }
                .tint(Grundriss.control)
                .accessibilityValue(shareText)
            Text(shareText).font(Grundriss.strong).monospacedDigit()
                .frame(minWidth: 44, alignment: .trailing)
                .accessibilityHidden(true)
        }
        .frame(minHeight: 60)
        .disabled(draft.points.isEmpty)
    }

    private var shareText: String {
        (draft.points.isEmpty ? 0 : share).formatted(.percent.precision(.fractionLength(0)).locale(AppLanguage.locale))
    }

    private var tools: some View {
        AdaptiveRow(alignment: .center, spacing: 12) {
            tool("lasso", T("paint.keep"), isOn: keeps, isEnabled: !draft.points.isEmpty) {
                keeps.toggle()
                showsBefore = false
            }
            tool("square.lefthalf.filled", T("room.before.label"), isOn: showsBefore, isEnabled: rendered != nil) { showsBefore.toggle() }
        }
    }

    private func tool(_ symbol: String, _ title: String, isOn: Bool, isEnabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: symbol).font(.system(size: 16, weight: .semibold))
                Text(title).font(Grundriss.noteStrong).lineLimit(1).minimumScaleFactor(0.6)
            }
            .foregroundStyle((isOn ? Grundriss.onInk : Grundriss.ink).opacity(isEnabled ? 1 : 0.4))
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 48)
            .background(Capsule().fill(isOn ? Grundriss.ink : Grundriss.card))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .accessibilityAddTraits(isOn ? .isSelected : [])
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
        let source = photo
        let result = await Task.detached(priority: .userInitiated) { () -> (UIImage?, Double)? in
            guard let found = WallPaint.result(of: pixels, draft: current, field: field) else { return nil }
            return (WallPaint.sharp(source, small: pixels, painted: found.image), found.share)
        }.value
        guard !Task.isCancelled else { return }
        rendered = result?.0
        share = result?.1 ?? 0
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

/// „3,5 Liter“, die Zahl groß.
private struct LiterZahl: View {
    let litres: Double

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 5) {
            Text(litres.short).font(.custom(Grundriss.regularFont, size: 52, relativeTo: .largeTitle)).tracking(-2)
            Text(litres == 1 ? T("need.unit.one") : T("need.unit")).font(.custom(Grundriss.regularFont, size: 20, relativeTo: .title3))
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .accessibilityElement(children: .combine)
    }
}

/// Rechnung zum Farbbedarf.
private struct BedarfBlatt: View {
    @Binding var need: PaintNeed
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            RundKnopf(symbol: "xmark", label: coreText("common.close")) { dismiss() }
                .padding(.horizontal, Grundriss.gutter)
                .padding(.top, 16)
                .padding(.bottom, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    GrundrissTitle(title: T("need.title"), font: Grundriss.page)
                    LiterZahl(litres: need.litres)
                    VStack(spacing: 0) {
                        row(T("need.walls"), metres(need.wallLength), $need.wallLength, in: 50...6000, step: 25)
                        row(T("need.height"), metres(need.height), $need.height, in: 150...500, step: 5)
                        row(T("need.openings"), T("unit.sqm", (Double(need.halfOpenings) / 2).short), $need.halfOpenings, in: 0...80, step: 1)
                        row(T("need.coats"), "\(need.coats)", $need.coats, in: 1...4, step: 1)
                        row(T("need.coverage"), T("unit.sqm", "\(need.coverage)"), $need.coverage, in: 3...14, step: 1)
                        Hairline()
                    }
                    Text(T("need.note")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, Grundriss.gutter)
                .padding(.bottom, PremiumMetrics.section)
            }
        }
        .grundrissScreen()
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

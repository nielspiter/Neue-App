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
        let start = PaintNeed(wallLength: layout?.wallLength ?? 1000, height: layout?.height ?? 250, halfOpenings: 6)
        startNeed = start
        _need = State(initialValue: start)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    VStack(alignment: .leading, spacing: 12) {
                        picture
                        hint.padding(.horizontal, Grundriss.gutter)
                    }
                    colours
                    fineTuning.padding(.horizontal, Grundriss.gutter)
                    calculator.padding(.horizontal, Grundriss.gutter)
                }
                .padding(.bottom, PremiumMetrics.section)
            }
            .softBottom()
            .navigationTitle(T("paint.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) { save() }
                        .disabled(isWorking)
                        .accessibilityIdentifier("paint.save")
                }
            }
            .grundrissScreen()
        }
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
            .overlay(alignment: .topLeading) {
                if rendered != nil, !showsBefore { FotoSchild(text: T("paint.tag")).padding(12) }
            }
            .overlay(alignment: .topTrailing) {
                if isWorking { ProgressView().padding(10).background(.regularMaterial, in: Circle()).padding(10) }
            }
            .overlay(alignment: .bottomTrailing) {
                if rendered != nil {
                    Button { showsBefore.toggle() } label: {
                        Text(showsBefore ? T("paint.show.colour") : T("paint.show.before"))
                            .font(Grundriss.noteStrong)
                            .foregroundStyle(Color.black)
                            .padding(.horizontal, 14)
                            .frame(minHeight: PremiumMetrics.tapTarget)
                            .background(Capsule().fill(Color.white))
                    }
                    .buttonStyle(.plain)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .padding(12)
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel(T("paint.photo.a11y"))
            // Ohne Zielen: färbt die Wand oben in der Mitte des Fotos.
            .accessibilityAction(named: Text(T("paint.a11y.top"))) { add(x: 0.5, y: 0.15) }
    }

    private var hint: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(draft.points.isEmpty ? T("paint.hint") : (keeps ? T("paint.hint.keep") : T("paint.hint.more")))
                .font(Grundriss.body)
                .fixedSize(horizontal: false, vertical: true)
            if !draft.points.isEmpty {
                AdaptiveRow(alignment: .center, spacing: 10) {
                    Button { draft.points.removeLast() } label: { Label(T("paint.undo"), systemImage: "arrow.uturn.backward") }
                        .buttonStyle(.grundrissOutline)
                    Button { keeps.toggle() } label: {
                        Label(T("paint.keep"), systemImage: keeps ? "checkmark" : "lasso")
                    }
                    .buttonStyle(.grundrissOutline)
                    .accessibilityAddTraits(keeps ? .isSelected : [])
                }
            }
        }
    }

    // MARK: Farbe

    private var colours: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(T("paint.colour")).padding(.horizontal, Grundriss.gutter)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 14) {
                    ForEach(PaintColor.choices(palette)) { color in
                        Button {
                            draft.hex = color.hex
                            draft.name = color.name
                        } label: { chip(color) }
                        .buttonStyle(.plain)
                        .accessibilityLabel(color.name)
                        .accessibilityAddTraits(draft.hex == color.hex ? .isSelected : [])
                    }
                }
                .padding(.horizontal, Grundriss.gutter)
            }
            ColorPicker(T("paint.own"), selection: ownColor, supportsOpacity: false)
                .font(Grundriss.body)
                .padding(.horizontal, Grundriss.gutter)
        }
    }

    private func chip(_ color: PaintColor) -> some View {
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        return VStack(spacing: 6) {
            shape.fill(Color(hexString: color.hex))
                .frame(width: 60, height: 60)
                .overlay(shape.strokeBorder(Grundriss.line, lineWidth: Grundriss.hairline))
                .padding(4)
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(draft.hex == color.hex ? Grundriss.accent : Color.clear, lineWidth: 2.5))
            Text(color.name)
                .font(Grundriss.note)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .frame(width: 84)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        }
    }

    private var ownColor: Binding<Color> {
        Binding(get: { Color(hexString: draft.hex) }, set: { color in
            draft.hex = PaintColor.hex(of: color)
            draft.name = T("paint.own")
        })
    }

    private var fineTuning: some View {
        VStack(alignment: .leading, spacing: 6) {
            SectionLabel(T("paint.range"))
            Slider(value: $draft.tolerance, in: WallPaint.toleranceRange, step: 2) { Text(T("paint.range")) }
            Text(T("paint.range.d")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Farbbedarf

    private var calculator: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("need.title")).font(Grundriss.heading).accessibilityAddTraits(.isHeader)
            Text(T("need.result", need.litres.short, need.area.short))
                .font(Grundriss.title2)
                .foregroundStyle(Grundriss.accent)
                .fixedSize(horizontal: false, vertical: true)
            VStack(spacing: 0) {
                row(T("need.walls"), metres(need.wallLength), value: $need.wallLength, in: 50...6000, step: 25)
                Hairline()
                row(T("need.height"), metres(need.height), value: $need.height, in: 150...500, step: 5)
                Hairline()
                row(T("need.openings"), T("unit.sqm", (Double(need.halfOpenings) / 2).short), value: $need.halfOpenings, in: 0...80, step: 1)
                Hairline()
                row(T("need.coats"), "\(need.coats)", value: $need.coats, in: 1...4, step: 1)
                Hairline()
                row(T("need.coverage"), T("unit.sqm", "\(need.coverage)"), value: $need.coverage, in: 3...14, step: 1)
            }
            .padding(.horizontal, 16)
            .grundrissBox()
            Text(T("need.note")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func metres(_ cm: Int) -> String {
        T("unit.m", (Double(cm) / 100).formatted(.number.precision(.fractionLength(2)).locale(AppLanguage.locale)))
    }

    private func row(_ title: String, _ text: String, value: Binding<Int>, in range: ClosedRange<Int>, step: Int) -> some View {
        Stepper(value: value, in: range, step: step) {
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                Text(text).font(Grundriss.strong).monospacedDigit()
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 8)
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
            pixels = await Task.detached(priority: .userInitiated) { PixelImage(source) }.value
        }
        guard let pixels else { return }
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
        let image = await Task.detached(priority: .userInitiated) { WallPaint.preview(of: pixels, draft: current)?.uiImage }.value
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

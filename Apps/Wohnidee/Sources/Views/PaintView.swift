import SwiftUI
import PhotoCore

/// Farbprobe: Wand im eigenen Foto antippen, sofort in der neuen Farbe sehen, darunter wie viel Farbe sie braucht.
/// Läuft ganz auf dem iPhone, ohne KI, ohne Netz und ohne Gratis-Zähler.
struct PaintView: View {
    let photo: UIImage
    let palette: [InteriorProposal.Swatch]
    let layout: RoomPlan?
    /// Fertige Probe; beides `nil`, wenn der Nutzer sie entfernt hat. Ohne Bild: Farbton und Menge ohne angetippte Wand.
    /// Als Drittes: ob die Menge als Schritt oder in eine eigene Notiz übernommen werden soll.
    let onSave: (PaintDraft?, UIImage?, Bool) -> Void
    /// Schritte des Raums und was davon erledigt ist: Daran hängt, wo die Menge landet.
    private let changes: [InteriorProposal.Change]
    private let done: Set<Int>
    /// Im offenen Vorschlag schon bejaht, dann nicht noch einmal fragen.
    private let isAgreed: Bool
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var draft: PaintDraft
    @State private var pixels: PixelImage?
    @State private var rendered: UIImage?
    @State private var showsBefore = false
    @State private var keeps = false
    @State private var isWorking = false
    /// Für die angetippte Wand gibt es ein erstes Ergebnis; danach verschwindet der Regler beim Ziehen nicht mehr.
    @State private var hasSearched = false
    @State private var field: WallField?
    @State private var showsNeed = false
    @State private var bedarf: Bedarf
    @State private var asksDiscard = false
    @State private var question: Farbfrage?
    /// Stand beim Öffnen; `before` fehlt, wenn es noch keine Farbprobe gab.
    private let start: PaintDraft
    private let before: PaintDraft?
    private let startBedarf: Bedarf

    init(photo: UIImage, palette: [InteriorProposal.Swatch], layout: RoomPlan?, draft: PaintDraft?,
         changes: [InteriorProposal.Change], done: Set<Int> = [], isAgreed: Bool = false,
         onSave: @escaping (PaintDraft?, UIImage?, Bool) -> Void) {
        self.photo = photo
        self.palette = palette
        self.layout = layout
        self.onSave = onSave
        self.changes = changes
        self.done = done
        self.isAgreed = isAgreed
        let colors = PaintColor.choices(palette)
        let first = colors.first { WallPaint.rgb($0.hex) != nil } ?? PaintColor(hex: "#9DAA8F", name: "")
        before = draft
        start = draft ?? PaintDraft(hex: first.hex, name: first.name)
        startBedarf = Bedarf(draft: draft, layout: layout)
        _draft = State(initialValue: start)
        _bedarf = State(initialValue: startBedarf)
    }

    private var hasChanges: Bool { draft != start || bedarf != startBedarf }
    private var need: PaintNeed { bedarf.need }

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        FotoSeite(height: isLarge ? .fixed(210) : .fills(least: 230, most: 470)) { height in
            picture(height)
                .overlay(alignment: .top) { controls }
        } content: {
            VStack(alignment: .leading, spacing: 0) {
                colours
                VStack(alignment: .leading, spacing: 0) {
                    paintNeed
                    if bedarf.canConfirm {
                        Button(T("need.confirm")) { bedarf.confirm() }
                            .buttonStyle(GrundrissLinkButtonStyle(alignment: .leading))
                            .accessibilityIdentifier("need.confirm")
                    }
                    Hairline()
                    if regler == .ready { range }
                    tools.padding(.top, 14)
                }
                .padding(.horizontal, Grundriss.gutter)
                .padding(.top, 18)
            }
            .padding(.bottom, 14)
        }
        .festerFuss {
            // Solange der Knopf gesperrt ist, steht darauf der Grund.
            Button(regler == .searching ? T("paint.finding") : T("common.save")) { save() }
                .buttonStyle(.grundriss)
                .disabled(isWorking || regler == .searching)
                .accessibilityIdentifier("paint.save")
        }
        .grundrissScreen()
        .task(id: draft) { await render() }
        .sheet(isPresented: $showsNeed) { BedarfBlatt(bedarf: $bedarf, promise: Farbziel.promise(changes: changes, done: done, before: before, draft: draft, need: need)) }
        .modifier(FarbNachfrage(question: $question, colour: draft.name.isEmpty ? draft.hex : draft.name) { finish(adds: $0) })
        .onAppear(perform: openForShot)
        .ungesichert(hasChanges, asks: $asksDiscard) { dismiss() }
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
            RundKnopf(symbol: "xmark", label: T("common.cancel"), isOnPhoto: true) { if hasChanges { asksDiscard = true } else { dismiss() } }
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
                // Lange Namen brechen auf eine zweite Zeile um, statt abgeschnitten zu werden.
                .lineLimit(2, reservesSpace: true)
                .multilineTextAlignment(.center)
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
                LiterZahl(litres: bedarf.shownLitres)
                if !isLarge { Spacer(minLength: 0) }
                HStack(spacing: 10) {
                    Text(needText)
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

    /// Wofür die Zahl gilt; solange nichts eingestellt ist, steht „Angenommen“ davor.
    private var needText: String {
        if bedarf.keepsOldAmount { return T("need.kept") }
        if bedarf.isAssumed { return T("need.assumed", metres(need.wallLength), metres(need.height)) }
        return need.coats == 1 ? T("need.for.one", need.area.short) : T("need.for", need.area.short, need.coats)
    }

    // MARK: Fläche

    private var regler: Reglerstand { Reglerstand(hasWall: !draft.points.isEmpty, isWorking: isWorking, hasSearched: hasSearched) }

    /// Läuft die Farbe auf Möbel oder Decke, nach links; bleiben Lücken, nach rechts.
    private var range: some View {
        VStack(alignment: .leading, spacing: 0) {
            AdaptiveRow(alignment: .firstTextBaseline, spacing: 12) {
                Text(T("paint.range")).font(Grundriss.body).fixedSize(horizontal: false, vertical: true)
                if !isLarge { Spacer(minLength: 0) }
                Text(Farbweite.text(draft.tolerance)).font(Grundriss.strong).monospacedDigit().lineLimit(1).fixedSize()
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .accessibilityHidden(true)
            HStack(spacing: 12) {
                if !isLarge { end("paint.range.less") }
                WeitenRegler(tolerance: $draft.tolerance)
                if !isLarge { end("paint.range.more") }
            }
        }
        .padding(.top, 12)
    }

    private func end(_ key: String) -> some View {
        Text(T(key)).font(Grundriss.small).foregroundStyle(Grundriss.mute).lineLimit(1).fixedSize().accessibilityHidden(true)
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
            hasSearched = true
            return
        }
        guard !draft.points.isEmpty else {
            rendered = nil
            isWorking = false
            hasSearched = false
            return
        }
        isWorking = true
        // Beim Ziehen am Regler nicht jeden Zwischenwert rechnen.
        try? await Task.sleep(for: .milliseconds(120))
        guard !Task.isCancelled else { return }
        let current = draft
        let source = photo
        let result = await Task.detached(priority: .userInitiated) { () -> UIImage? in
            guard let found = WallPaint.result(of: pixels, draft: current, field: field) else { return nil }
            return WallPaint.sharp(source, small: pixels, painted: found.image)
        }.value
        guard !Task.isCancelled else { return }
        rendered = result
        hasSearched = true
        isWorking = false
    }

    private var result: PaintDraft? { PaintDraft.toSave(draft, start: start, before: before, bedarf: bedarf) }

    private func save() {
        let asked = Farbziel.question(changes: changes, done: done, before: before, draft: result)
        if let asked, !isAgreed { question = asked } else { finish(adds: asked != nil) }
    }

    private func finish(adds: Bool) {
        let result = result
        onSave(result, result?.points.contains { !$0.keeps } ?? false ? rendered : nil, adds)
        dismiss()
    }

    /// Nur für Bildschirmfotos (`-shotOpen farbliste|bedarf`).
    private func openForShot() {
        switch UserDefaults.standard.string(forKey: "shotOpen") {
        case "farbliste":
            Task { @MainActor in
                // Erst die Farbe im Foto zeigen, dann fragen; auf einem langsamen Mac dauert das länger.
                for _ in 0..<60 where !hasSearched { try? await Task.sleep(for: .milliseconds(250)) }
                var quiet = Transaction()
                quiet.disablesAnimations = true
                withTransaction(quiet) { save() }
            }
        case "bedarf": showsNeed = true
        default: break
        }
    }
}

/// Eigener Regler: Der von iOS setzt Raster und Griff nicht genau auf den Wert, der daneben steht.
private struct WeitenRegler: View {
    @Binding var tolerance: Double
    /// Prozent beim Anfassen.
    @State private var grabbed: Double?
    private static let knob: CGFloat = 28

    var body: some View {
        GeometryReader { geo in
            let way = max(geo.size.width - Self.knob, 1)
            let place = CGFloat(Farbweite.position(tolerance, on: Double(way)))
            ZStack(alignment: .leading) {
                Capsule().fill(Grundriss.later).frame(width: way, height: 4).offset(x: Self.knob / 2)
                Capsule().fill(Grundriss.ink).frame(width: place, height: 4).offset(x: Self.knob / 2)
                Circle().fill(Color.white)
                    .overlay(Circle().strokeBorder(Color(hex: Grundriss.inkHex), lineWidth: 2))
                    .frame(width: Self.knob, height: Self.knob)
                    .offset(x: place)
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .leading)
            .contentShape(Rectangle())
            .onTapGesture { location in tolerance = Farbweite.tolerance(Double((location.x - Self.knob / 2) / way) * 100) }
            .gesture(
                DragGesture(minimumDistance: 6)
                    .onChanged { drag in
                        // Senkrecht heißt rollen.
                        if grabbed == nil, abs(drag.translation.width) < abs(drag.translation.height) { return }
                        let start = grabbed ?? Double(Farbweite.percent(tolerance))
                        grabbed = start
                        tolerance = Farbweite.tolerance(start + Double(drag.translation.width / way) * 100)
                    }
                    .onEnded { _ in grabbed = nil }
            )
        }
        .frame(height: PremiumMetrics.tapTarget)
        .accessibilityRepresentation {
            Slider(value: Binding(get: { Double(Farbweite.percent(tolerance)) }, set: { tolerance = Farbweite.tolerance($0) }), in: 0...100, step: 5) {
                Text(T("paint.range"))
            }
            .accessibilityValue(Farbweite.text(tolerance))
        }
    }
}

/// Fragt vor dem Sichern, wenn die Menge sonst nicht auf der Einkaufsliste landen würde.
private struct FarbNachfrage: ViewModifier {
    @Binding var question: Farbfrage?
    let colour: String
    let onAnswer: (Bool) -> Void
    @State private var answer: Bool?

    func body(content: Content) -> some View {
        // Erst wenn das Blatt zu ist, schließt sich auch die Farbprobe.
        content.sheet(item: $question, onDismiss: {
            guard let chosen = answer else { return }
            answer = nil
            onAnswer(chosen)
        }) { asked in
            FarbNachfrageBlatt(question: asked, colour: colour) { chosen in
                answer = chosen
                question = nil
            }
        }
    }
}

/// Deckendes Blatt mit einer Frage und genau einem Hauptknopf.
private struct FarbNachfrageBlatt: View {
    let question: Farbfrage
    let colour: String
    let onAnswer: (Bool) -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            RundKnopf(symbol: "xmark", label: T("common.cancel")) { dismiss() }
                .padding(.horizontal, Grundriss.gutter)
                .padding(.top, 16)
                .padding(.bottom, 12)
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    GrundrissTitle(title: question.title, font: Grundriss.name)
                    Text(question.text(colour: colour)).font(Grundriss.body).fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Grundriss.gutter)
                .rollEnde()
                .padding(.bottom, 12)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .festerFuss {
            VStack(spacing: 4) {
                Button(question.yes) { onAnswer(true) }
                    .buttonStyle(.grundriss)
                    .accessibilityIdentifier("paint.add.yes")
                Button(question.no) { onAnswer(false) }
                    .buttonStyle(.grundrissLink)
                    .accessibilityIdentifier("paint.add.no")
            }
        }
        .grundrissScreen()
        .presentationDetents(typeSize.isAccessibilitySize ? [.large] : [.medium])
        .presentationBackground(Grundriss.bg)
    }
}

/// „3,92 m“ in der Schreibweise der gewählten Sprache.
private func metres(_ cm: Int) -> String {
    T("unit.m", (Double(cm) / 100).formatted(.number.precision(.fractionLength(2)).locale(AppLanguage.locale)))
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
    @Binding var bedarf: Bedarf
    let promise: Farbziel.Versprechen
    @Environment(\.dismiss) private var dismiss

    private var need: PaintNeed { bedarf.need }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            RundKnopf(symbol: "xmark", label: coreText("common.close")) { dismiss() }
                .padding(.horizontal, Grundriss.gutter)
                .padding(.top, 16)
                .padding(.bottom, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    GrundrissTitle(title: T("need.title"), font: Grundriss.page)
                    LiterZahl(litres: bedarf.shownLitres)
                    if let state {
                        Text(state).font(Grundriss.note).foregroundStyle(Grundriss.ink).fixedSize(horizontal: false, vertical: true)
                    }
                    VStack(spacing: 0) {
                        row(T("need.walls"), metres(need.wallLength), $bedarf.need.wallLength, in: 50...6000, step: 25)
                        row(T("need.height"), metres(need.height), $bedarf.need.height, in: 150...500, step: 5)
                        row(T("need.openings"), T("unit.sqm", (Double(need.halfOpenings) / 2).short), $bedarf.need.halfOpenings, in: 0...80, step: 1)
                        row(T("need.coats"), "\(need.coats)", $bedarf.need.coats, in: 1...4, step: 1)
                        row(T("need.coverage"), T("unit.sqm", "\(need.coverage)"), $bedarf.need.coverage, in: 3...14, step: 1)
                        Hairline()
                    }
                    Text(T("need.note")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, Grundriss.gutter)
                .rollEnde()
                .padding(.bottom, 20)
            }
        }
        .festerFuss {
            Button(bedarf.canConfirm ? T("need.confirm") : T("need.done")) {
                if bedarf.canConfirm { bedarf.confirm() }
                dismiss()
            }
            .buttonStyle(.grundriss)
            .accessibilityIdentifier("need.confirm")
        }
        .grundrissScreen()
        .presentationBackground(Grundriss.bg)
    }

    /// Nur angenommen, von früher behalten oder kleiner als gesichert: Das steht dabei.
    private var state: String? {
        if bedarf.keepsOldAmount { return T("need.kept") }
        if bedarf.isAssumed {
            switch promise {
            case .list: return T("need.assumed.d")
            case .offer: return T("need.assumed.offer")
            case .step(let title): return T("need.assumed.step", title)
            }
        }
        guard bedarf.isSmaller, let saved = bedarf.saved else { return nil }
        return T("need.kept.v", T("unit.litres", saved.short))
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

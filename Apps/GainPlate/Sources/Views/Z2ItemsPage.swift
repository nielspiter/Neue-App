import SwiftUI
import PhotoCore

/// GP-0376: „Stimmen die Mengen?“ als eigene Seite über dem Ergebnis. Eine Zutat ist offen und wird am Lineal eingestellt,
/// die übrigen stehen als Zeilen darunter; Summe und „Übernehmen“ bleiben unten stehen. Die Seite rechnet auf eigenen
/// Kopien, erst „Übernehmen“ gibt sie an das Ergebnis zurück. Rechnung in `Z2ItemAmounts` und `ItemGrams`.
struct Z2ItemsPage: View {
    let image: UIImage
    let items: [MealItem]
    /// Portion mal gegessener Anteil: gezeigt wird die gegessene Menge.
    let amount: Double
    let showsNumbers: Bool
    /// Ergänzen und neu schätzen; `nil`, wenn das gerade nicht geht.
    let onAdd: (() -> Void)?
    let onApply: ([Int: Double], Set<Int>) -> Void

    @State private var edits: [Int: Double]
    @State private var excluded: Set<Int>
    @State private var openIndex: Int?
    @State private var typedText: String = ""
    @State private var showsTyping = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .largeTitle) private var figureSize: CGFloat = 56
    private var style: SurfaceStyle { SurfaceStyle.current }

    static let photoHeight: CGFloat = 212
    /// So viel vom Foto bleibt unter der Uhrzeit über dem Blatt sichtbar.
    static let sheetTop: CGFloat = 109
    static let topRadius: CGFloat = 28

    init(image: UIImage, items: [MealItem], amount: Double, showsNumbers: Bool, edits: [Int: Double], excluded: Set<Int>,
         onAdd: (() -> Void)?, onApply: @escaping ([Int: Double], Set<Int>) -> Void) {
        self.image = image
        self.items = items
        self.amount = amount
        self.showsNumbers = showsNumbers
        self.onAdd = onAdd
        self.onApply = onApply
        _edits = State(initialValue: edits)
        _excluded = State(initialValue: excluded)
        _openIndex = State(initialValue: Z2ItemAmounts.order(items).first { !excluded.contains($0) })
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            sheet
        }
        .background(alignment: .top) { photo }
        .background { style.background.color.ignoresSafeArea() }
        .alert(T("p1.grams.title"), isPresented: $showsTyping) {
            TextField(T("p1.grams.placeholder"), text: $typedText)
                .keyboardType(.decimalPad)
            Button(T("p1.grams.save")) { applyTyped() }
            if let index = openIndex, edits[index] != nil {
                Button(T("p1.grams.reset"), role: .destructive) { edits[index] = nil }
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("p1.grams.message"))
        }
    }

    // MARK: Kopf

    /// In den Bedienungshilfen-Größen gehört der Platz den Zutaten; dort steht kein Foto.
    @ViewBuilder private var photo: some View {
        if !typeSize.isAccessibilitySize {
            Color.clear
                .frame(height: Self.photoHeight)
                .overlay { Image(uiImage: image).resizable().scaledToFill() }
                .clipped()
                // Die Uhrzeit bleibt auf jedem Foto lesbar.
                .overlay(alignment: .top) {
                    LinearGradient(stops: [.init(color: style.background.color.opacity(0.92), location: 0),
                                           .init(color: style.background.color.opacity(0.8), location: 0.6),
                                           .init(color: style.background.color.opacity(0), location: 1)],
                                   startPoint: .top, endPoint: .bottom)
                        .frame(height: 76)
                }
                .frame(maxHeight: .infinity, alignment: .top)
                .ignoresSafeArea(edges: .top)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    private var topBar: some View {
        HStack(spacing: style.spacing.s) {
            Button { dismiss() } label: { Z2RoundIcon(symbol: "chevron.left") }
                .accessibilityLabel(T("gp376.items.back"))
            Spacer(minLength: 0)
            if let onAdd {
                Button { onAdd() } label: {
                    Text(T("gp376.items.add"))
                        .font(.callout.weight(.semibold))
                        .foregroundColor(style.primaryText.color)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.horizontal, style.spacing.m)
                        .frame(minHeight: 44)
                        .background(style.card.color, in: Capsule())
                        .shadow(color: Z2PlateTone.shade.color.opacity(0.1), radius: 4, x: 0, y: 2)
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
        }
        .padding(.top, style.spacing.s)
        .padding(.horizontal, style.pageMargin)
        .frame(height: typeSize.isAccessibilitySize ? 68 : Self.sheetTop, alignment: .top)
    }

    // MARK: Blatt

    private var sheet: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    heading
                    ForEach(Z2ItemAmounts.order(items), id: \.self) { index in
                        if index == openIndex {
                            openItem(index)
                        } else {
                            row(index)
                        }
                    }
                }
                .padding(.horizontal, style.pageMargin)
                .padding(.top, style.spacing.l)
                // Die letzte Zeile bleibt über dem Verlauf lesbar.
                .padding(.bottom, style.spacing.xl)
                .gpReadableWidth()
                .frame(maxWidth: .infinity)
            }
            .overlay(alignment: .bottom) {
                LinearGradient(colors: [style.background.color.opacity(0), style.background.color],
                               startPoint: .top, endPoint: .bottom)
                    .frame(height: 36)
                    .allowsHitTesting(false)
            }
            footer
        }
        .background(style.background.color)
        .clipShape(UnevenRoundedRectangle(topLeadingRadius: Self.topRadius, topTrailingRadius: Self.topRadius,
                                          style: .continuous))
    }

    private var heading: some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Text(T("gp376.items.title"))
                .font(.title.weight(.semibold))
                .foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            Text(Self.countText(items.count))
                .font(.subheadline)
                .foregroundColor(style.secondaryText.color)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.bottom, style.spacing.m)
    }

    static func countText(_ count: Int) -> String {
        count == 1 ? T("gp376.items.count.one") : T("gp376.items.count", count)
    }

    // MARK: Offene Zutat

    private func grams(_ index: Int) -> Double { (edits[index] ?? items[index].grams) * amount }

    private func kcal(_ index: Int) -> Double {
        ItemGrams.scaled(items[index], toGrams: edits[index] ?? items[index].grams).kcal * amount
    }

    private func openItem(_ index: Int) -> some View {
        let item: MealItem = items[index]
        return VStack(spacing: style.spacing.m) {
            Z2TwoPart(alignment: .firstTextBaseline, minGap: style.spacing.s) {
                Text(item.name)
                    .font(.body.weight(.semibold))
                    .fixedSize(horizontal: false, vertical: true)
            } trailing: {
                if showsNumbers {
                    Text(ApproxDisplay.itemKcalText(kcal(index)))
                        .font(.body)
                        .monospacedDigit()
                }
            }
            .foregroundColor(style.primaryText.color)
            .accessibilityElement(children: .combine)
            if item.grams > 0 {
                VStack(spacing: style.spacing.s) {
                    figure(index)
                    if typeSize.isAccessibilitySize {
                        steps(index)
                    } else {
                        ruler(index)
                    }
                }
            }
            Button {
                Haptics.tick()
                Z2Motion.change {
                    excluded.insert(index)
                    openIndex = nil
                }
            } label: {
                Text(T("gp376.items.exclude"))
                    .font(.callout.weight(.semibold))
                    .foregroundColor(style.accentTint.color)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, style.spacing.l)
                    .padding(.vertical, style.spacing.xs)
                    .frame(minHeight: 44)
                    .background(Z2PlateTone.accentSoft.color,
                                in: RoundedRectangle(cornerRadius: style.cardRadius, style: .continuous))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, style.spacing.s)
        .padding(.bottom, style.spacing.m)
    }

    /// Die Grammzahl; ein Tipp öffnet die Zifferneingabe.
    private func figure(_ index: Int) -> some View {
        Button {
            typedText = String(Int(grams(index).rounded()))
            showsTyping = true
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: style.spacing.xs) {
                Text(grams(index).whole)
                    .font(.system(size: min(figureSize, 96), weight: .light))
                    .monospacedDigit()
                    .foregroundColor(style.primaryText.color)
                Text(verbatim: "g")
                    .font(.body)
                    .foregroundColor(style.secondaryText.color)
            }
            .frame(minWidth: 120, minHeight: 60)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("p1.grams.a11y", items[index].name, grams(index).whole))
    }

    private func ruler(_ index: Int) -> some View {
        Z2GramRuler(grams: grams(index)) { setShown($0, at: index) }
            .accessibilityElement()
            .accessibilityLabel(items[index].name)
            .accessibilityValue(spokenValue(index))
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: step(index, up: true)
                case .decrement: step(index, up: false)
                @unknown default: break
                }
            }
    }

    private func spokenValue(_ index: Int) -> String {
        let weight: String = "\(grams(index).whole) g"
        return showsNumbers ? weight + ", " + ApproxDisplay.itemKcalText(kcal(index)) : weight
    }

    /// Größte Schrift: Minus und Plus statt des Lineals.
    private func steps(_ index: Int) -> some View {
        HStack(spacing: style.spacing.m) {
            stepButton("minus", spoken: T("s2.items.less")) { step(index, up: false) }
            stepButton("plus", spoken: T("s2.items.more")) { step(index, up: true) }
        }
    }

    private func stepButton(_ symbol: String, spoken: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.title2.weight(.semibold))
                .foregroundColor(style.accentTint.color)
                .frame(maxWidth: .infinity, minHeight: 64)
                .background(Z2PlateTone.accentSoft.color, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .buttonRepeatBehavior(.enabled)
        .accessibilityLabel(spoken)
    }

    // MARK: Übrige Zutaten

    private func row(_ index: Int) -> some View {
        let isOut: Bool = excluded.contains(index)
        return Button {
            Haptics.tick()
            Z2Motion.change {
                excluded.remove(index)
                openIndex = index
            }
        } label: {
            Z2XxlStack(alignment: .firstTextBaseline, spacing: style.spacing.s) {
                Text(items[index].name)
                    .strikethrough(isOut)
                    .foregroundColor(isOut ? style.secondaryText.color : style.primaryText.color)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if isOut {
                    Text(T("gp376.items.include"))
                        .fontWeight(.medium)
                        .foregroundColor(style.accentTint.color)
                } else {
                    if items[index].grams > 0 {
                        Text(verbatim: "\(grams(index).whole) g")
                            .fontWeight(.medium)
                            .foregroundColor(style.accentTint.color)
                    }
                    if showsNumbers {
                        Text(ApproxDisplay.itemKcalText(kcal(index)))
                            .foregroundColor(style.primaryText.color)
                            .frame(minWidth: typeSize.isAccessibilitySize ? nil : 80, alignment: .trailing)
                    }
                }
            }
            .font(.body)
            .monospacedDigit()
            .padding(.vertical, style.spacing.s)
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .overlay(alignment: .top) { Rectangle().fill(style.cardBorder.color).frame(height: 1) }
    }

    // MARK: Fuß

    private var footer: some View {
        let sum: Z2ItemAmounts.Sum = Z2ItemAmounts.total(items: items, edits: edits, excluded: excluded, amount: amount)
        return VStack(spacing: style.footerPadding) {
            HStack(alignment: .firstTextBaseline, spacing: style.spacing.s) {
                Text(T("gp376.items.total"))
                Spacer(minLength: 0)
                Text(showsNumbers ? ApproxDisplay.kcalText(sum.kcal) : "\(sum.grams.whole) g")
                    .monospacedDigit()
                    .contentTransition(.numericText())
            }
            .font(.body.weight(.semibold))
            .foregroundColor(style.primaryText.color)
            .accessibilityElement(children: .combine)
            Button {
                onApply(edits, excluded)
                dismiss()
            } label: {
                Text(T("gp376.items.apply"))
            }
            .surfacePrimaryButton()
        }
        .padding(.horizontal, style.pageMargin)
        .padding(.vertical, style.footerPadding)
        // Der feste Fuß wächst nur begrenzt mit, damit die Zutaten darüber Platz behalten.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .gpReadableWidth()
        .frame(maxWidth: .infinity)
        .background(style.background.color)
    }

    // MARK: Ändern

    private func setShown(_ shown: Double, at index: Int) {
        guard abs(shown - grams(index)) >= 0.5 else { return }
        Haptics.tick()
        edits[index] = Z2ItemAmounts.edit(shown: shown, original: items[index].grams, amount: amount)
    }

    private func step(_ index: Int, up: Bool) { setShown(Z2ItemAmounts.stepped(grams(index), up: up), at: index) }

    private func applyTyped() {
        guard let index = openIndex, let shown = ItemGrams.parse(typedText) else { return }
        if shown <= 0 {
            Z2Motion.change {
                excluded.insert(index)
                openIndex = nil
            }
        } else {
            setShown(shown, at: index)
        }
    }
}

/// Lineal für Gramm: ziehen verschiebt die Teilung unter dem blauen Zeiger, alle 5 g rastet es ein.
struct Z2GramRuler: View {
    let grams: Double
    let onChange: (Double) -> Void
    /// Wert beim Aufsetzen des Fingers und wie weit er gezogen hat.
    @State private var start: Double?
    @State private var shift: CGFloat = 0
    /// Fällt auch dann zurück, wenn das Rollen der Seite die Geste abbricht.
    @GestureState private var isPulling = false
    private var style: SurfaceStyle { SurfaceStyle.current }

    /// Breite eines Schritts von 5 g.
    static let stepWidth: CGFloat = 17

    /// Stelle unter dem Zeiger; folgt dem Finger stufenlos, eingetragen wird der gerastete Wert.
    private var position: Double {
        guard let start else { return grams }
        let raw: Double = start - Double(shift / Self.stepWidth) * Z2ItemAmounts.roundingStep
        return min(max(raw, Z2ItemAmounts.minGrams), Z2ItemAmounts.maxGrams)
    }

    var body: some View {
        Canvas { context, size in
            draw(in: context, size: size)
        }
        .frame(height: 62)
        .overlay(alignment: .top) {
            Capsule().fill(style.accentTint.color).frame(width: 3.4, height: 34)
        }
        .mask {
            LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: Z2PlateTone.shade.color, location: 0.12),
                                   .init(color: Z2PlateTone.shade.color, location: 0.88), .init(color: .clear, location: 1)],
                           startPoint: .leading, endPoint: .trailing)
        }
        .contentShape(Rectangle())
        .gesture(drag)
        .onChange(of: isPulling) { _, isNow in
            guard !isNow else { return }
            start = nil
            shift = 0
        }
    }

    private var drag: some Gesture {
        DragGesture(minimumDistance: 6)
            .updating($isPulling) { _, state, _ in state = true }
            .onChanged { value in
                // Senkrecht gezogen rollt die Seite, das Lineal bleibt stehen.
                guard start != nil || abs(value.translation.width) > abs(value.translation.height) else { return }
                let base: Double = start ?? grams
                start = base
                shift = value.translation.width
                onChange(Z2ItemAmounts.ruled(from: base, shift: Double(shift), stepWidth: Double(Self.stepWidth)))
            }
    }

    private func draw(in context: GraphicsContext, size: CGSize) {
        let step: Double = Z2ItemAmounts.roundingStep
        let reach: Double = Double(size.width / 2 / Self.stepWidth) + 1
        let middle: Double = position / step
        let first: Int = max(Int((middle - reach).rounded(.down)), 0)
        let last: Int = max(Int((middle + reach).rounded(.up)), first)
        for tick in first...last {
            let x: CGFloat = size.width / 2 + CGFloat(Double(tick) - middle) * Self.stepWidth
            let isLabelled: Bool = tick % 10 == 0
            let height: CGFloat = isLabelled ? 24 : (tick % 5 == 0 ? 18 : 12)
            let color: Color = isLabelled ? style.secondaryText.color : Z2PlateTone.dash.color.opacity(0.6)
            let mark = Path(CGRect(x: x - 0.75, y: (34 - height) / 2, width: 1.5, height: height))
            context.fill(mark, with: .color(color))
            if isLabelled {
                let label: Text = Text(verbatim: String(tick * Int(step))).font(.footnote).foregroundColor(style.secondaryText.color)
                context.draw(label, at: CGPoint(x: x, y: 50))
            }
        }
    }
}

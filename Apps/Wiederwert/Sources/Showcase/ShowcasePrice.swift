import SwiftUI
import PhotoCore

// Design „Schaufenster“, Preisseite: dieselbe Ecke, groß; darunter ein Lineal mit dem geschätzten Bereich, Festpreis oder
// verhandelbar, was übrig bleibt, ein Knopf. Übernommen wird nur mit dem Knopf; die Schätzung bleibt als solche benannt.

/// Rechnung des Lineals (testbar ohne Ansicht).
struct PriceScale: Equatable {
    let low: Double
    let high: Double
    /// Anfang und Ende des Lineals: etwas Luft um die Schätzung, immer mit dem gewählten Preis darin.
    let start: Double
    let end: Double
    let step: Double

    init?(low: Double, high: Double, value: Double) {
        guard low > 0, high > low else { return nil }
        let room = (high - low) * 0.3
        let first = max(min(low - room, value), 1), last = max(high + room, value)
        let steps: [Double] = [1, 2, 5, 10, 20, 50, 100, 200, 500, 1000, 5000]
        self.low = low
        self.high = high
        step = steps.first { (last - first) / $0 <= 34 } ?? 10000
        start = (first / step).rounded(.down) * step
        end = (last / step).rounded(.up) * step
    }

    var ticks: [Double] { Array(stride(from: start, through: end + step / 2, by: step)) }

    /// Striche mit Zahl: jeder fünfte, bei langen Beträgen nur jeder zehnte, nie ganz am Rand.
    var labels: [Double] {
        let gap = step * (end >= 1000 ? 10 : 5)
        return ticks.filter { $0.truncatingRemainder(dividingBy: gap) == 0 && position($0) > 0.03 && position($0) < 0.97 }
    }

    /// Lage eines Betrags, 0 bis 1.
    func position(_ value: Double) -> Double { min(max((value - start) / (end - start), 0), 1) }

    /// Betrag an einer Lage, auf ganze Euro (bzw. den Schritt) gerundet und nie unter 1.
    func value(at position: Double) -> Double {
        let raw = start + min(max(position, 0), 1) * (end - start)
        return max((raw / step).rounded() * step, 1)
    }
}

extension PriceScale {
    /// Rand des Lineals und wie weit das Band der Schätzung über seine Enden hinausreicht.
    static let inset: CGFloat = 16
    static let band: CGFloat = 4

    /// Stelle eines Betrags auf einem Lineal dieser Breite.
    func x(_ value: Double, width: CGFloat) -> CGFloat { Self.inset + CGFloat(position(value)) * (width - 2 * Self.inset) }

    /// Linke und rechte Kante des Bandes.
    func span(width: CGFloat) -> ClosedRange<CGFloat> {
        let left = x(low, width: width) - Self.band
        return left...max(x(high, width: width) + Self.band, left)
    }
}

/// Wörter zu einem Abschnitt des Lineals: eines steht mittig darüber, zwei schließen mit seinen Enden ab. Ist er dafür zu kurz, rücken sie
/// gleich weit nach außen, nie aus dem Bild und nie ineinander.
struct SpanWords: Layout {
    let span: (CGFloat) -> ClosedRange<CGFloat>
    static let gap: CGFloat = 12

    /// Linke Kanten der Wörter (reine Rechnung, testbar).
    static func starts(_ widths: [CGFloat], span: ClosedRange<CGFloat>, total: CGFloat) -> [CGFloat] {
        guard let first = widths.first else { return [] }
        guard widths.count > 1, let last = widths.last else {
            let middle = (span.lowerBound + span.upperBound) / 2
            return [min(max(middle - first / 2, 0), max(total - first, 0))]
        }
        let missing = max(first + gap + last - (span.upperBound - span.lowerBound), 0) / 2
        var left = max(span.lowerBound - missing, 0)
        let right = min(max(span.upperBound + missing - last, left + first + gap), total - last)
        left = max(min(left, right - gap - first), 0)
        return [left, right]
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        CGSize(width: proposal.width ?? 0, height: subviews.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let widths = subviews.map { $0.sizeThatFits(.unspecified).width }
        for (view, x) in zip(subviews, Self.starts(widths, span: span(bounds.width), total: bounds.width)) {
            view.place(at: CGPoint(x: bounds.minX + x, y: bounds.minY), proposal: .unspecified)
        }
    }
}

/// Lineal mit Griff: ziehen, antippen oder mit VoiceOver nach oben und unten wischen.
struct PriceRuler: View {
    @Binding var value: Double
    let scale: PriceScale
    let currency: String
    /// Nur zeigen, nicht verstellen („Angebot prüfen“).
    var fixed = false
    /// Vergleichspreis: eigene Marke mit Namen, und die Strecke bis zum Betrag („Angebot prüfen“).
    var reference: Double? = nil
    @Environment(\.dynamicTypeSize) private var typeSize

    private var large: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let style = SurfaceStyle.current
        VStack(spacing: 0) {
            if let reference, !large {
                SpanWords(span: { width in let x = scale.x(reference, width: width); return x...x }) {
                    Text(T("bargain.scale.compare", Money.exact(reference, currency: currency)))
                        .font(.footnote.weight(.medium)).foregroundStyle(style.accentText.color).lineLimit(1)
                }
                .padding(.bottom, 2)
            }
            GeometryReader { proxy in
                let width = proxy.size.width
                let x = { (amount: Double) -> CGFloat in scale.x(amount, width: width) }
                ZStack(alignment: .topLeading) {
                    let span = scale.span(width: width)
                    RoundedRectangle(cornerRadius: 10, style: .continuous).fill(style.accentTint.color)
                        .frame(width: max(span.upperBound - span.lowerBound, 8), height: 34)
                        .offset(x: span.lowerBound, y: 17)
                    ForEach(scale.ticks, id: \.self) { tick in
                        let long = (tick / scale.step).truncatingRemainder(dividingBy: 5) == 0
                        let inside = tick >= scale.low && tick <= scale.high
                        Capsule().fill(inside ? style.accent.color : style.secondaryText.color.opacity(0.55))
                            .frame(width: 1.5, height: long ? 22 : 13)
                            .position(x: x(tick), y: 34)
                    }
                    if let reference { gapMark(from: x(reference), to: x(value)) }
                    Capsule().fill(style.primaryText.color).frame(width: 3, height: 60).position(x: x(value), y: 34)
                    Circle().fill(Color.white)
                        .overlay(Circle().strokeBorder(style.primaryText.color, lineWidth: 2))
                        .frame(width: 32, height: 32)
                        .position(x: x(value), y: 34)
                }
                .frame(width: width, height: 68)
                .contentShape(Rectangle())
                .allowsHitTesting(!fixed)
                .gesture(DragGesture(minimumDistance: 0).onChanged { drag in
                    let new = scale.value(at: Double((drag.location.x - 16) / max(width - 32, 1)))
                    if new != value { Haptics.tick(); value = new }
                })
                marks(x: x)
                // Der Betrag steht auch unter der Marke; bei sehr großer Schrift nur einmal, groß am Foto.
                if !large {
                    Text(verbatim: value.formatted(.number.precision(.fractionLength(0...2)).locale(AppLanguage.locale)))
                        .font(.subheadline.weight(.semibold)).foregroundStyle(style.primaryText.color)
                        .fixedSize()
                        .position(x: min(max(x(value), 20), width - 20), y: 80)
                }
            }
            .frame(height: large ? 68 : 92)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("result.ownPrice.title"))
        .accessibilityValue(Money.exact(value, currency: currency))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: value += scale.step
            case .decrement: value = max(value - scale.step, 1)
            @unknown default: break
            }
        }
        .accessibilityIdentifier("priceRuler")
    }

    /// Marke beim Vergleichspreis und die Strecke bis zum Betrag.
    private func gapMark(from start: CGFloat, to end: CGFloat) -> some View {
        let accent = SurfaceStyle.current.accent.color
        return ZStack(alignment: .topLeading) {
            Rectangle().fill(accent).frame(width: abs(end - start), height: 3).position(x: (start + end) / 2, y: 34)
            Capsule().fill(accent).frame(width: 3, height: 34).position(x: start, y: 34)
        }
    }

    /// Zahlen an den langen Strichen; die neben der Marke weichen dem gewählten Betrag. Sehr große Schrift: keine.
    @ViewBuilder
    private func marks(x: @escaping (Double) -> CGFloat) -> some View {
        if !large {
            let near: CGFloat = scale.end >= 1000 ? 52 : 36
            ForEach(scale.labels.filter { abs(x($0) - x(value)) >= near }, id: \.self) { mark in
                Text(verbatim: mark.formatted(.number.precision(.fractionLength(0)).locale(AppLanguage.locale)))
                    .font(.subheadline).foregroundStyle(SurfaceStyle.current.secondaryText.color)
                    .fixedSize()
                    .position(x: x(mark), y: 80)
            }
        }
    }
}

/// Alles, was die Preisseite zeigt; dieselbe Seite nach dem Foto und später am Teil.
struct PricePageInput {
    var photo: Data?
    var shape: ItemShape
    var currency: String
    var low: Double
    var high: Double
    /// Betrag beim Öffnen (gewählt, sonst Vorschlag, sonst 0 = noch keiner).
    var value: Double
    var kind: PriceKind?
    var suggestion: Double?
    var lastSale: Double?
    var soldSearch: String
    /// Spanne, Sicherheit und Quelle in Worten (unter „Einzelheiten“).
    var details: [String]
    /// „Dir bleiben 30 €“ zu einem Betrag, mit Name der Börse.
    var keep: (Double) -> String?
    /// Auswertung mit der gewählten Zustandsstufe: Gilt die Schätzung für eine andere, steht das über dem Lineal (`Revaluation`).
    var graded: ResaleAnalysis? = nil
}

struct PricePage: View {
    let input: PricePageInput
    let onTake: (Double, PriceOrigin, PriceKind) -> Void
    let onNoPrice: () -> Void
    let onGiveaway: () -> Void
    /// Für den gewählten Zustand neu schätzen lassen; `nil` = hier nicht möglich, dann nur der Hinweis.
    let onRevalue: (() -> Void)?

    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var value: Double
    @State private var kind: PriceKind
    @State private var typing = false
    @State private var typed = ""
    @State private var showsSold = false
    @State private var showsDetails = false

    init(input: PricePageInput, onTake: @escaping (Double, PriceOrigin, PriceKind) -> Void, onNoPrice: @escaping () -> Void,
         onGiveaway: @escaping () -> Void, onRevalue: (() -> Void)? = nil) {
        self.input = input
        self.onTake = onTake
        self.onNoPrice = onNoPrice
        self.onGiveaway = onGiveaway
        self.onRevalue = onRevalue
        _value = State(initialValue: input.value)
        _kind = State(initialValue: input.kind == .fixed ? .fixed : .negotiable)
    }

    /// Woher der übernommene Betrag stammt: unverändert vorgeschlagen, wie ein eigener Verkauf oder eigener Betrag.
    static func origin(of value: Double, suggestion: Double?, lastSale: Double?) -> PriceOrigin {
        if let suggestion, value == suggestion { return .chosen }
        if let lastSale, value == lastSale { return .lastSale }
        return .own
    }

    private var amount: String {
        Money.exact(value, currency: input.currency)
    }

    /// Was für ein Betrag in der Ecke steht: der Vorschlag, der eigene oder noch keiner.
    static func note(_ value: Double, suggestion: Double?) -> String {
        if value <= 0 { return T("price.step.title") }
        return T(value == suggestion ? "result.tag.suggested" : "result.ownPrice.title")
    }

    var body: some View {
        let style = SurfaceStyle.current
        let large = typeSize.isAccessibilitySize
        let label = value > 0 ? amount : DraftPrice.open(currency: input.currency).amount
        let note = Self.note(value, suggestion: input.suggestion)
        FoldPage(range: 130...440, ownHeight: large) {
            PhotoCorner(data: input.photo, label: label, kind: .price, height: large ? LargePhoto.list : nil, shape: input.shape, note: note,
                        editable: true, quiet: value <= 0, onLabel: { startTyping() },
                        spokenLabel: T("boerse.field.price") + (value > 0 ? " " + amount : "") + ", " + note)
                .padding(.horizontal, 12)
        } fold: {
            VStack(spacing: 0) {
                if let graded = input.graded, Revaluation.hint(graded) != nil {
                    RevalueNote(analysis: graded, onRevalue: onRevalue).padding(.bottom, 14)
                }
                ruler.padding(.bottom, 22)
                SegmentSwitch(options: [(value: PriceKind.fixed, label: PriceKind.fixed.label),
                                        (value: PriceKind.negotiable, label: T("show.price.negotiable"))],
                              selection: kind) { kind = $0 }
                if let keep = input.keep(value) {
                    Text(keep).font(.subheadline).foregroundStyle(style.secondaryText.color)
                        .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 16)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 20)
            .padding(.top, 18)
            .padding(.bottom, 16)
        } rest: {
            EmptyView()
        }
        .overlay(alignment: .top) { floating }
        .pageGround()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomArea {
                Button { onTake(value, Self.origin(of: value, suggestion: input.suggestion, lastSale: input.lastSale), kind); dismiss() } label: {
                    ButtonText(T("show.price.take"), short: T("result.ownPrice.take"))
                }
                .buttonStyle(SurfacePrimaryButtonStyle())
                .disabled(value <= 0)
                .accessibilityIdentifier("takePrice")
            }
        }
        .background { SwipeBack().accessibilityHidden(true) }
        .toolbar(.hidden, for: .navigationBar)
        .alert(T("stackitem.price.own"), isPresented: $typing) {
            TextField(T("result.ownPrice.placeholder"), text: $typed).keyboardType(.decimalPad)
            Button(T("result.ownPrice.take")) { if let own = Selling.parsePrice(typed) { value = own } }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .sheet(isPresented: $showsSold) {
            if let url = Marketplaces.ebay.searchURL(for: input.soldSearch) {
                SafariView(url: url).ignoresSafeArea()
            }
        }
        .sheet(isPresented: $showsDetails) {
            DetailLines(title: T("result.reliable.title"), lines: input.details).solidSheet()
        }
    }

    @ViewBuilder
    private var ruler: some View {
        let style = SurfaceStyle.current
        if value > 0, let scale = PriceScale(low: input.low, high: input.high, value: value) {
            // „Geschätzt“ steht mittig über dem Band, „schnell“ und „in Ruhe“ an seinen Enden; sehr große Schrift: alles an einer linken Linie.
            let large = typeSize.isAccessibilitySize
            let words = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(SpanWords(span: { scale.span(width: $0) }))
            VStack(alignment: .leading, spacing: 0) {
                words { Text(T("show.price.estimated")) }
                PriceRuler(value: $value, scale: scale, currency: input.currency).padding(.top, 1)
                words {
                    Text(T("show.price.fast", Money.format(input.low, currency: input.currency)))
                    Text(T("show.price.slow", Money.format(input.high, currency: input.currency)))
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, large ? 8 : 4)
            }
            .font(.subheadline).foregroundStyle(style.secondaryText.color)
            .accessibilityElement(children: .contain)
        }
    }

    private var floating: some View {
        HStack {
            Button { dismiss() } label: { RoundIcon(systemImage: "chevron.left") }.accessibilityLabel(T("show.back"))
            Spacer()
            SwiftUI.Menu {
                Button(action: startTyping) { Label(T("show.price.type"), systemImage: "keyboard") }
                if let suggestion = input.suggestion {
                    Button { value = suggestion } label: {
                        Label(T("result.ownPrice.useOrientation", Money.exact(suggestion, currency: input.currency)), systemImage: "tag")
                    }
                }
                if let last = input.lastSale {
                    Button { value = last } label: {
                        Label(T("result.ownPrice.useLastSale", Money.exact(last, currency: input.currency)), systemImage: "clock.arrow.circlepath")
                    }
                }
                Button { showsSold = true } label: { Label(T("price.step.sold"), systemImage: "magnifyingglass") }
                if !input.details.isEmpty {
                    Button { showsDetails = true } label: { Label(T("result.reliable.title"), systemImage: "info.circle") }
                }
                Divider()
                Button { onGiveaway(); dismiss() } label: { Label(T("price.kind.giveaway.choose"), systemImage: "gift") }
                Button { onNoPrice(); dismiss() } label: { Label(T("show.price.none"), systemImage: "minus.circle") }
            } label: { RoundIcon(systemImage: "ellipsis") }
                .accessibilityLabel(T("result.more"))
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(.horizontal, 24)
        .padding(.top, 12)
    }

    private func startTyping() {
        typed = value > 0 ? value.formatted(.number.precision(.fractionLength(0...2)).grouping(.never)) : ""
        typing = true
    }
}

/// Ruhiges Blatt mit ein paar Sätzen.
struct DetailLines: View {
    let title: String
    let lines: [String]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let style = SurfaceStyle.current
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    Text(title).font(.title2.weight(.semibold)).foregroundStyle(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 12)
                    Button { dismiss() } label: { RoundIcon(systemImage: "xmark", onPage: true) }.buttonStyle(.plain)
                        .accessibilityLabel(T("common.close"))
                }
                ForEach(lines, id: \.self) { line in
                    Text(line).font(.body).foregroundStyle(style.primaryText.color).fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .pageGround()
    }
}

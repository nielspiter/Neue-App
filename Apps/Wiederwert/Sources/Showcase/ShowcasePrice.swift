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

/// Lineal mit Griff: ziehen, antippen oder mit VoiceOver nach oben und unten wischen.
struct PriceRuler: View {
    @Binding var value: Double
    let scale: PriceScale
    let currency: String
    /// Nur zeigen, nicht verstellen („Angebot prüfen“).
    var fixed = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let style = SurfaceStyle.current
        VStack(spacing: 6) {
            GeometryReader { proxy in
                let width = proxy.size.width
                let x = { (amount: Double) -> CGFloat in 16 + CGFloat(scale.position(amount)) * (width - 32) }
                ZStack(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: 10, style: .continuous).fill(style.accentTint.color)
                        .frame(width: max(x(scale.high) - x(scale.low) + 8, 8), height: 34)
                        .offset(x: x(scale.low) - 4, y: 17)
                    ForEach(scale.ticks, id: \.self) { tick in
                        let long = (tick / scale.step).truncatingRemainder(dividingBy: 5) == 0
                        let inside = tick >= scale.low && tick <= scale.high
                        Capsule().fill(inside ? style.accent.color : style.secondaryText.color.opacity(0.55))
                            .frame(width: 1.5, height: long ? 22 : 13)
                            .position(x: x(tick), y: 34)
                    }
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
                // Der Betrag steht auch unter der Marke, im Bild wie am Lineal abzulesen.
                Text(verbatim: value.formatted(.number.precision(.fractionLength(0...2)).locale(AppLanguage.locale)))
                    .font(.subheadline.weight(.semibold)).foregroundStyle(style.primaryText.color)
                    .fixedSize()
                    .position(x: min(max(x(value), 20), width - 20), y: typeSize.isAccessibilitySize ? 98 : 80)
            }
            .frame(height: typeSize.isAccessibilitySize ? 128 : 92)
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

    /// Zahlen an den langen Strichen; die neben der Marke weichen dem gewählten Betrag. Sehr große Schrift: nur der Betrag.
    @ViewBuilder
    private func marks(x: @escaping (Double) -> CGFloat) -> some View {
        if !typeSize.isAccessibilitySize {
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
}

struct PricePage: View {
    let input: PricePageInput
    let onTake: (Double, PriceOrigin, PriceKind) -> Void
    let onNoPrice: () -> Void
    let onGiveaway: () -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var value: Double
    @State private var kind: PriceKind
    @State private var typing = false
    @State private var typed = ""
    @State private var showsSold = false
    @State private var showsDetails = false

    init(input: PricePageInput, onTake: @escaping (Double, PriceOrigin, PriceKind) -> Void, onNoPrice: @escaping () -> Void,
         onGiveaway: @escaping () -> Void) {
        self.input = input
        self.onTake = onTake
        self.onNoPrice = onNoPrice
        self.onGiveaway = onGiveaway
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
            PhotoCorner(data: input.photo, label: label, kind: .price, height: large ? LargePhoto.limit : nil, shape: input.shape, note: note,
                        editable: true, quiet: value <= 0, onLabel: { startTyping() },
                        spokenLabel: T("boerse.field.price") + (value > 0 ? " " + amount : "") + ", " + note)
                .padding(.horizontal, 12)
        } fold: {
            VStack(spacing: 0) {
                ruler.padding(.bottom, 22)
                SegmentSwitch(options: [(value: PriceKind.fixed, label: PriceKind.fixed.label),
                                        (value: PriceKind.negotiable, label: T("show.price.negotiable"))],
                              selection: kind) { kind = $0 }
                if let keep = input.keep(value) {
                    Text(keep).font(.subheadline).foregroundStyle(style.secondaryText.color)
                        .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 12)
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
            VStack(spacing: 0) {
                Text(T("show.price.estimated")).font(.subheadline).foregroundStyle(style.secondaryText.color)
                PriceRuler(value: $value, scale: scale, currency: input.currency).padding(.top, 1)
                let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout())
                layout {
                    Text(T("show.price.fast", Money.format(input.low, currency: input.currency)))
                    if !typeSize.isAccessibilitySize { Spacer(minLength: 12) }
                    Text(T("show.price.slow", Money.format(input.high, currency: input.currency)))
                }
                .font(.subheadline).foregroundStyle(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            }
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

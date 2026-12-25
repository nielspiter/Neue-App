import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Der Preis eines Stücks: große Zahl, darunter was sie bedeutet und die Quelle mit Stand (antippbar als Beleg). Ohne
/// belegten Preis steht dort „Preis unbekannt“, nie eine geschätzte Zahl.
struct PriceBlock: View {
    let basis: Valuation.PriceBasis
    let currency: String
    var isLoading = false
    /// Die Karte hat sichtbare Spuren; dann gilt der Marktpreis nur eingeschränkt.
    var isWorn = false
    /// Satz statt eines Preises.
    var unknownText = T("price.unknown.detail")

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if isLoading {
                HStack(spacing: 10) {
                    ProgressView()
                    Text(T("live.loading")).font(KWStyle.body(17)).foregroundStyle(KWStyle.mute)
                }
                .frame(minHeight: 64)
            } else if let unit = basis.unit {
                BigNumber(text: PriceWords.short(basis, currency: currency))
                    .padding(.bottom, 6)
                if case .market(_, let quote) = basis {
                    line(meaning(unit, hasRange: quote.range != nil))
                }
                stamp
            } else {
                Text(T(basis == .open ? "price.open.title" : "price.unknown.title"))
                    .font(KWStyle.head(30))
                    .tracking(-0.6)
                    .padding(.bottom, 6)
                line(basis == .open ? T("price.open.detail") : unknownText, isQuiet: true)
            }
        }
        .foregroundStyle(KWStyle.fg)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func meaning(_ unit: Double, hasRange: Bool) -> String {
        let price = valueText(unit, currency: currency)
        if isWorn { return (hasRange ? T("price.market.short", price) + " " : "") + T("live.caveat.condition") }
        return hasRange ? T("price.market", price) : T("price.market.single")
    }

    private func line(_ text: String, isQuiet: Bool = false) -> some View {
        Text(text)
            .font(KWStyle.body(15, relativeTo: .subheadline))
            .foregroundStyle(isQuiet ? KWStyle.mute : KWStyle.fg)
    }

    @ViewBuilder
    private var stamp: some View {
        if case .market(_, let quote) = basis {
            if let link = quote.link {
                Link(destination: link) {
                    line(quote.stamp, isQuiet: true)
                        .multilineTextAlignment(.leading)
                        .padding(.vertical, 12)
                        .contentShape(Rectangle())
                }
                // Tippfläche 44, ohne die Zeilen auseinanderzuziehen.
                .padding(.vertical, -12)
                .accessibilityHint(T("live.proof", quote.source))
            } else {
                line(quote.stamp, isQuiet: true)
            }
        } else {
            line(basis.stamp)
        }
    }
}

/// Große, sehr leichte Zahl: Summe, Preis oder Spanne.
struct BigNumber: View {
    let text: String

    var body: some View {
        Text(text)
            .font(KWStyle.number(52))
            .tracking(-1.4)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
    }
}

/// Was man zum Preis noch wissen sollte: woher die Spanne kommt, was nicht genau passt, die Summe mehrerer Stücke.
struct PriceNotes: View {
    let basis: Valuation.PriceBasis
    let currency: String
    var quantity = 1
    /// Die Datenbank trennt nicht nach Sprache, die Karte ist aber keine englische.
    var languageCaveat: String?
    /// Marktpreis neben einem eigenen Preis.
    var alsoMarket: LiveQuote?
    var tip: String?

    var body: some View {
        let lines = Self.lines(basis: basis, currency: currency, quantity: quantity, languageCaveat: languageCaveat, alsoMarket: alsoMarket, tip: tip)
        if !lines.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(lines, id: \.self) { Text($0) }
            }
            .font(KWStyle.body(15, relativeTo: .subheadline))
            .foregroundStyle(KWStyle.mute)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    static func lines(basis: Valuation.PriceBasis, currency: String, quantity: Int, languageCaveat: String?, alsoMarket: LiveQuote?, tip: String?) -> [String] {
        guard let unit = basis.unit else { return [] }
        var lines: [String] = []
        if quantity > 1 { lines.append(TN("detail.total", quantity, quantity, valueText(unit * Double(quantity), currency: currency))) }
        if case .market(_, let quote) = basis {
            if quote.range != nil { lines.append(T("price.range.note")) }
            if let languageCaveat { lines.append(languageCaveat) }
        } else if let alsoMarket {
            lines.append(T("price.alsoMarket", valueText(alsoMarket.trend, currency: alsoMarket.currency), alsoMarket.stamp))
        }
        if let tip { lines.append(tip) }
        return lines
    }
}

/// Textlink mit Pfeil: öffnet die Suche nach verkauften Stücken bei eBay im Browser.
struct SoldItemsLink: View {
    let title: String
    let url: URL

    var body: some View {
        Link(destination: url) {
            HStack(spacing: 5) {
                Text(title).multilineTextAlignment(.leading)
                Image(systemName: "arrow.up.right").font(.system(size: 12, weight: .bold)).accessibilityHidden(true)
            }
            .font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline))
            .foregroundStyle(KWStyle.ac)
            .frame(minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .accessibilityHint(T("sold.footnote"))
    }
}

/// Hinweis, wenn etwas an der Echtheit auffällt.
struct AuthenticityNote: View {
    let authenticity: Authenticity

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(T("result.authenticity"), systemImage: "exclamationmark.circle")
                .font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
            Text(authenticity.note.isEmpty ? T("result.authenticity.body") : authenticity.note)
                .font(KWStyle.body(15, relativeTo: .subheadline))
        }
        .foregroundStyle(KWStyle.fg)
        .fixedSize(horizontal: false, vertical: true)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .kwSurface()
    }
}

/// Lohnt sich Grading? Gerechnet wird nur mit dem Preis der Karte und dem Preis, den der Nutzer selbst bei verkauften
/// Karten mit Note gefunden hat.
struct GradingSection: View {
    @Bindable var card: CollectedCard
    let analysis: CardAnalysis
    let onChange: () -> Void
    @AppStorage("kartenwert.gradingCost") private var gradingCost: Double = Valuation.gradingCost

    var body: some View {
        let raw = card.priceBasis.unit
        VStack(alignment: .leading, spacing: 12) {
            if raw == nil {
                text(T("grading.needsPrice"))
            } else {
                text(T("grading.how"))
                if !analysis.grading.expectedGrade.isEmpty {
                    text(T("grading.expected", analysis.grading.expectedGrade))
                }
                if let url = Valuation.gradedItemsURL(analysis) { SoldItemsLink(title: T("grading.sold"), url: url) }
                AmountField(label: T("grading.price"), currency: card.currencyCode, value: card.gradedPrice) { value in
                    card.setGradedPrice(value)
                    onChange()
                }
                if let raw, let advice = Valuation.gradingAdvice(raw: raw, graded: card.gradedPrice, cost: gradingCost) {
                    KWHairline()
                    Text(title(advice.verdict))
                        .font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
                        .foregroundStyle(advice.verdict == .worthIt ? KWStyle.gain : KWStyle.fg)
                    let sum = T("grading.sum", money(card.gradedPrice, currency: card.currencyCode), valueText(raw, currency: card.currencyCode),
                                money(gradingCost, currency: card.currencyCode), signedMoney(advice.netGain, currency: card.currencyCode))
                    text(sum)
                    if let date = card.gradedPriceAt { text(T("price.own.detail", dateText(date))) }
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .foregroundStyle(KWStyle.fg)
    }

    private func text(_ value: String) -> some View {
        Text(value).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
    }

    private func title(_ verdict: Valuation.GradingVerdict) -> String {
        switch verdict {
        case .worthIt: return T("grading.worth")
        case .maybe: return T("grading.maybe")
        case .notWorth: return T("grading.not")
        }
    }
}

/// „+45 €“ oder „−12 €“.
func signedMoney(_ value: Double, currency: String) -> String {
    (value < 0 ? "−" : "+") + valueText(abs(value), currency: currency)
}

/// Verlauf der Marktpreise je Monat: eine Linie mit erstem und letztem Betrag, immer für dieselben Karten.
struct ValueHistoryChart: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let cards: [CollectedCard]

    var body: some View {
        let steady = Valuation.steadyCards(cards)
        let points = Valuation.history(steady)
        VStack(alignment: .leading, spacing: 8) {
            if points.count >= 2, let first = points.first, let last = points.last {
                let change = shownAmount(last.value) - shownAmount(first.value)
                Text(TN("history.change", steady.reduce(0) { $0 + $1.pieces }, signedMoney(change, currency: "EUR"),
                        Self.monthLabel(first.date), steady.reduce(0) { $0 + $1.pieces }))
                    .font(KWStyle.body(15, relativeTo: .subheadline))
                    .foregroundStyle(KWStyle.mute)
                    .fixedSize(horizontal: false, vertical: true)
                chart(points, first: first, last: last)
            } else {
                Text(T("history.notYet"))
                    .font(KWStyle.body(15, relativeTo: .subheadline))
                    .foregroundStyle(KWStyle.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func chart(_ points: [Valuation.MonthValue], first: Valuation.MonthValue, last: Valuation.MonthValue) -> some View {
        Chart {
            ForEach(points) { point in
                LineMark(x: .value(T("history.month"), point.date), y: .value(T("history.value"), point.value))
                    .foregroundStyle(KWStyle.ac)
                    .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
            }
            PointMark(x: .value(T("history.month"), first.date), y: .value(T("history.value"), first.value))
                .symbol { Circle().fill(KWStyle.bg).overlay { Circle().strokeBorder(KWStyle.ac, lineWidth: 2) }.frame(width: 10, height: 10) }
                .annotation(position: .top, alignment: .leading, spacing: 6) { label(first.value, isLast: false) }
            PointMark(x: .value(T("history.month"), last.date), y: .value(T("history.value"), last.value))
                .symbol { Circle().fill(KWStyle.ac).frame(width: 10, height: 10) }
                .annotation(position: .trailing, spacing: 6) { label(last.value, isLast: true) }
        }
        .chartYScale(domain: Self.yDomain(points.map(\.value)))
        .chartXScale(range: .plotDimension(startPadding: 8, endPadding: 56))
        .chartXAxis {
            AxisMarks(values: Self.axisDates(points.map(\.date), isLarge: typeSize.isAccessibilitySize)) { value in
                AxisValueLabel(centered: false, anchor: .top) {
                    if let date = value.as(Date.self) {
                        Text(Self.monthShort(date)).font(.system(size: 13)).foregroundStyle(KWStyle.mute)
                    }
                }
            }
        }
        .chartYAxis(.hidden)
        .frame(height: 124)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(TN("history.a11y", points.count))
        .accessibilityValue(valueText(shownAmount(first.value)) + " → " + valueText(shownAmount(last.value)))
    }

    private func label(_ value: Double, isLast: Bool) -> some View {
        Text(valueText(shownAmount(value)))
            .font(.system(size: 13, weight: isLast ? .semibold : .regular)).monospacedDigit()
            .foregroundStyle(isLast ? KWStyle.fg : KWStyle.mute)
            .fixedSize()
    }

    /// Bis sechs Monate einzeln beschriftet; bei mehr oder in großer Schrift nur Anfang und Ende, damit nichts zusammenstößt.
    static func axisDates(_ dates: [Date], isLarge: Bool = false) -> [Date] {
        guard dates.count > 6 || isLarge, let first = dates.first, let last = dates.last, first != last else { return dates }
        return [first, last]
    }

    static func monthShort(_ date: Date) -> String {
        date.formatted(Date.FormatStyle().month(.abbreviated).locale(AppLang.locale)).replacingOccurrences(of: ".", with: "")
    }

    /// Kleine Schwankungen sollen nicht groß aussehen: Die Achse umfasst mindestens ein Fünftel des höchsten Werts. Anfang und
    /// Ende stehen als Betrag dabei.
    static func yDomain(_ values: [Double]) -> ClosedRange<Double> {
        let high = values.max() ?? 0, low = values.min() ?? 0
        let span = max(high - low, high * 0.2, 1)
        let middle = (high + low) / 2
        return max(middle - span * 0.62, 0)...(max(middle - span * 0.62, 0) + span * 1.3)
    }

    /// „Juli“; liegt der Anfang in einem anderen Jahr, mit Jahreszahl.
    static func monthLabel(_ date: Date, now: Date = .now) -> String {
        let isThisYear = Calendar.current.component(.year, from: date) == Calendar.current.component(.year, from: now)
        let format = Date.FormatStyle().month(.wide)
        return date.formatted((isThisYear ? format : format.year()).locale(AppLang.locale))
    }
}

/// Einzel-Inserat: Text aus bestätigten Angaben, Preis nur vom Nutzer oder aus einem belegten Preis, dann übergeben.
struct SingleListingSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    let card: CollectedCard
    @State private var price: Double

    init(card: CollectedCard) {
        self.card = card
        _price = State(initialValue: Valuation.suggestedAskingPrice(card) ?? 0)
    }

    private static let platforms = ["cardmarket", "ebay", "kleinanzeigen"]

    var body: some View {
        let listing = Valuation.singleListing(card, askingPrice: price > 0 ? price : nil)
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(alignment: .top, spacing: 16) {
                        CardThumb(data: card.photo, name: card.name, width: 84)
                        Text(listing.title)
                            .font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        AmountField(label: T("listing.price.label"), currency: card.currencyCode, value: price) { price = $0 }
                        Text(priceNote).font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
                            .fixedSize(horizontal: false, vertical: true)
                        if card.priceBasis.unit == nil, let analysis = card.analysis, let url = Valuation.soldItemsURL(analysis) {
                            SoldItemsLink(title: T("sold.cards"), url: url)
                        }
                    }
                    Text(listing.text)
                        .font(KWStyle.body(15, relativeTo: .subheadline))
                        .textSelection(.enabled)
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .kwSurface()
                    HandoverBar(text: listing.text, images: images, shareTitle: T("listing.share"))
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(Self.platforms, id: \.self) { id in
                            if let market = Marketplaces.find(id), let url = market.sellURL ?? market.searchURL(for: card.analysis?.bestSearchQuery ?? card.name) {
                                Button {
                                    Handover.copy(listing.text)
                                    openURL(url)
                                } label: {
                                    HStack {
                                        Text(T("listing.open", market.name)).multilineTextAlignment(.leading)
                                        Spacer(minLength: 8)
                                        Image(systemName: "arrow.up.right").accessibilityHidden(true)
                                    }
                                    .font(KWStyle.body(16, relativeTo: .body))
                                    .frame(minHeight: 48)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                KWHairline()
                            }
                        }
                    }
                }
                .foregroundStyle(KWStyle.fg)
                .padding(20)
            }
            .scrollDismissesKeyboard(.interactively)
            .kwScreen()
            .navigationTitle(T("listing.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { KWIconButton(symbol: "xmark", label: T("common.close")) { dismiss() } } }
        }
    }

    private var images: [UIImage] { card.photo.flatMap { UIImage(data: $0) }.map { [$0] } ?? [] }

    private var priceNote: String {
        switch card.priceBasis {
        case .market(_, let quote): return T("listing.price.fromMarket", quote.stamp)
        case .own: return T("listing.price.fromOwn")
        case .unknown, .open: return T("listing.price.none")
        }
    }
}

/// Paket-Inserat: Text und die Fotos der Karten (höchstens zehn), zum Teilen oder Kopieren.
struct BundleListingSheet: View {
    @Environment(\.dismiss) private var dismiss
    let cards: [CollectedCard]

    var body: some View {
        let chosen = Valuation.bundleCards(cards)
        let text = Valuation.bundleListing(chosen)
        let photos = Array(chosen.compactMap(\.photo).prefix(10))
        let unknown = chosen.filter { !$0.priceBasis.isProven }.count
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if chosen.isEmpty {
                        Text(T("bundle.empty"))
                            .font(KWStyle.body(16, relativeTo: .body))
                            .foregroundStyle(KWStyle.mute)
                    } else {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(chosen.prefix(10)) { CardThumb(data: $0.photo, name: $0.name, width: 84) }
                            }
                        }
                        if unknown > 0 {
                            Text(TN("bundle.unknown", unknown))
                                .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.fg)
                        }
                        Text(text)
                            .font(KWStyle.body(15, relativeTo: .subheadline))
                            .textSelection(.enabled)
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .kwSurface()
                        HandoverBar(text: text, images: photos.compactMap { UIImage(data: $0) }, shareTitle: T("listing.share"))
                    }
                }
                .foregroundStyle(KWStyle.fg)
                .padding(20)
            }
            .kwScreen()
            .navigationTitle(T("bundle.share"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { KWIconButton(symbol: "xmark", label: T("common.close")) { dismiss() } } }
        }
    }
}

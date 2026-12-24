import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Der Preis eines Stücks: große Zahl, darunter Quelle und Datum (antippbar als Beleg). Ohne belegten Preis steht dort
/// „Preis unbekannt“, nie eine geschätzte Zahl.
struct PriceBlock: View {
    let basis: Valuation.PriceBasis
    let currency: String
    var quantity = 1
    var isLoading = false
    /// Verkaufte Stücke im Browser.
    let soldURL: URL?
    /// Was am Marktpreis nicht genau zu diesem Stück passt.
    var caveat: String?
    /// Satz statt eines Preises.
    var unknownText = T("price.unknown.detail")
    /// Marktpreis neben einem eigenen Preis.
    var alsoMarket: LiveQuote?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if isLoading {
                HStack(spacing: 10) {
                    ProgressView()
                    Text(T("live.loading")).font(KWStyle.body(16, relativeTo: .body)).foregroundStyle(KWStyle.mute)
                }
                .frame(minHeight: 58)
            } else if let unit = basis.unit {
                number(valueText(unit, currency: currency))
                stamp
                if quantity > 1 {
                    note(TN("detail.total", quantity, quantity, valueText(unit * Double(quantity), currency: currency)))
                }
                if let alsoMarket, case .own = basis {
                    note(T("price.alsoMarket", valueText(alsoMarket.trend, currency: alsoMarket.currency), alsoMarket.stamp))
                }
                if case .market = basis, let caveat { note(caveat) }
            } else {
                Text(basis == .open ? T("price.open.title") : T("price.unknown.title"))
                    .font(KWStyle.head(30, relativeTo: .title))
                    .foregroundStyle(KWStyle.fg)
                    .fixedSize(horizontal: false, vertical: true)
                note(basis == .open ? T("price.open.detail") : unknownText)
            }
            if basis != .open, let soldURL { SoldItemsLink(url: soldURL) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func number(_ text: String) -> some View {
        Text(text)
            .font(KWStyle.number(48))
            .foregroundStyle(KWStyle.fg)
            .minimumScaleFactor(0.5)
            .lineLimit(1)
    }

    private func note(_ text: String) -> some View {
        Text(text)
            .font(KWStyle.body(14, relativeTo: .subheadline))
            .foregroundStyle(KWStyle.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private var stamp: some View {
        if case .market(_, let quote) = basis, let link = quote.link {
            Link(destination: link) {
                Text(quote.stamp)
                    .underline()
                    .font(KWStyle.body(14, relativeTo: .subheadline))
                    .foregroundStyle(KWStyle.mute)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(minHeight: 32, alignment: .leading)
            }
            .accessibilityHint(T("live.proof", quote.source))
        } else {
            note(basis.stamp)
        }
    }
}

/// „Echte Verkäufe ansehen“: öffnet die Suche nach verkauften Stücken bei eBay im Browser.
struct SoldItemsLink: View {
    var title = T("sold.button")
    let url: URL

    var body: some View {
        Link(destination: url) {
            HStack(spacing: 4) {
                Text(title).multilineTextAlignment(.leading)
                Image(systemName: "arrow.up.right").font(.footnote.weight(.semibold)).accessibilityHidden(true)
            }
            .font(KWStyle.body(16, weight: .semibold, relativeTo: .headline))
            .foregroundStyle(KWStyle.ac)
            .frame(minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .accessibilityHint(T("sold.footnote"))
    }
}

/// Zustand: Stufe, was sie heißt, Teilnoten, sichtbare Mängel.
struct ConditionSection: View {
    let condition: CardCondition

    var body: some View {
        KWPanel {
            VStack(alignment: .leading, spacing: 10) {
                Text(condition.title).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
                Text(T("grade.\(condition.safeGrade).help"))
                    .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                ForEach(condition.parts) { part in
                    HStack(alignment: .firstTextBaseline) {
                        Text(T("cond.\(part.key)"))
                        Spacer(minLength: 8)
                        Text(T("cond.score", part.value)).monospacedDigit().foregroundStyle(KWStyle.mute)
                    }
                    .font(KWStyle.body(15, relativeTo: .subheadline))
                    .accessibilityElement(children: .combine)
                }
                ForEach(Array(condition.flaws.enumerated()), id: \.offset) { _, flaw in
                    Text(flaw).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.warn)
                }
                Text(T("cond.photoNote")).font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(KWStyle.fg)
    }
}

/// Hinweis, wenn etwas an der Echtheit auffällt.
struct AuthenticityNote: View {
    let authenticity: Authenticity

    var body: some View {
        KWPanel {
            VStack(alignment: .leading, spacing: 6) {
                Label(T("result.authenticity"), systemImage: "exclamationmark.shield")
                    .font(KWStyle.body(16, weight: .semibold, relativeTo: .headline))
                    .foregroundStyle(KWStyle.warn)
                Text(authenticity.note.isEmpty ? T("result.authenticity.body") : authenticity.note)
                    .font(KWStyle.body(15, relativeTo: .subheadline))
                    .foregroundStyle(KWStyle.fg)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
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
        KWPanel {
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
                            .foregroundStyle(advice.verdict == .worthIt ? KWStyle.gold : KWStyle.fg)
                        let sum = T("grading.sum", money(card.gradedPrice, currency: card.currencyCode), valueText(raw, currency: card.currencyCode),
                                    money(gradingCost, currency: card.currencyCode), signedMoney(advice.netGain, currency: card.currencyCode))
                        text(sum)
                        if let date = card.gradedPriceAt { text(T("price.own.detail", dateText(date))) }
                    }
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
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

/// Verlauf der Marktpreise je Monat: eine Linie, sonst nichts.
struct ValueHistoryChart: View {
    let cards: [CollectedCard]

    var body: some View {
        let points = Valuation.history(cards)
        VStack(alignment: .leading, spacing: 12) {
            if points.count >= 2 {
                if let change = Valuation.sameCardsChange(cards) {
                    Text(T("history.change", signedMoney(change.change, currency: "EUR"), Self.monthLabel(change.since)))
                        .font(KWStyle.body(15, relativeTo: .subheadline))
                        .foregroundStyle(KWStyle.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Chart(points) { point in
                    LineMark(x: .value(T("history.month"), point.date), y: .value(T("history.value"), point.value))
                        .foregroundStyle(KWStyle.ac)
                        .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                }
                .chartYScale(domain: Self.yDomain(points.map(\.value)))
                .chartXAxis {
                    AxisMarks(values: Self.axisDates(points.map(\.date))) { value in
                        AxisValueLabel(anchor: value.index == 0 ? .topLeading : .topTrailing) {
                            if let date = value.as(Date.self) {
                                Text(Self.monthShort(date)).font(KWStyle.body(12, relativeTo: .caption2)).foregroundStyle(KWStyle.axis)
                            }
                        }
                    }
                }
                .chartYAxis(.hidden)
                .frame(height: 120)
                .accessibilityLabel(TN("history.a11y", points.count))
            } else {
                Text(T("history.notYet"))
                    .font(KWStyle.body(15, relativeTo: .subheadline))
                    .foregroundStyle(KWStyle.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Nur Anfang und Ende beschriftet: So stoßen auch in großer Schrift keine Monate zusammen.
    static func axisDates(_ dates: [Date]) -> [Date] {
        guard let first = dates.first, let last = dates.last, first != last else { return dates }
        return [first, last]
    }

    static func monthShort(_ date: Date) -> String {
        date.formatted(Date.FormatStyle().month(.abbreviated).year(.twoDigits).locale(AppLang.locale))
    }

    /// Die Achse beginnt bei 0, damit kleine Schwankungen nicht groß aussehen.
    static func yDomain(_ values: [Double]) -> ClosedRange<Double> {
        let high = max(values.max() ?? 0, 0)
        return 0...max(high * 1.1, high + 1)
    }

    private static func monthLabel(_ month: String) -> String {
        Valuation.MonthValue(month: month, value: 0).date.formatted(Date.FormatStyle().month(.wide).year().locale(AppLang.locale))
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
                            SoldItemsLink(url: url)
                        }
                    }
                    Text(listing.text)
                        .font(KWStyle.body(15, relativeTo: .subheadline))
                        .textSelection(.enabled)
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .kwCard()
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
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } } }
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
                                .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.warn)
                        }
                        Text(text)
                            .font(KWStyle.body(15, relativeTo: .subheadline))
                            .textSelection(.enabled)
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .kwCard()
                        HandoverBar(text: text, images: photos.compactMap { UIImage(data: $0) }, shareTitle: T("listing.share"))
                    }
                }
                .foregroundStyle(KWStyle.fg)
                .padding(20)
            }
            .kwScreen()
            .navigationTitle(T("bundle.share"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } } }
        }
    }
}

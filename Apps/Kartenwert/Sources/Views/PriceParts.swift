import SwiftUI
import SwiftData
import PhotoCore

/// Der Preis eines Stücks: große Zahl, daneben die Skala der letzten 30 Tage, darunter was er bedeutet, Quelle und Stand. Antippen erklärt,
/// wie der Preis entsteht, und führt zum Beleg. Ohne belegten Preis steht dort „Preis unbekannt“, nie eine geschätzte Zahl.
struct PriceBlock: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let basis: Valuation.PriceBasis
    let currency: String
    var isLoading = false
    /// Die Karte hat sichtbare Spuren; dann gilt der Marktpreis nur eingeschränkt (steht in der Erklärung, auf der Seite in `ConditionRow`).
    var isWorn = false
    /// Satz statt eines Preises.
    var unknownText = T("price.unknown.detail")
    /// Schriftgröße des Betrags.
    var size: CGFloat = 84
    /// Zustand der eigenen Karte: steht gleich unter dem Betrag, zusammen damit, dass die Quelle dafür keinen eigenen Preis nennt.
    var condition: CardCondition?
    /// Verkaufte Karten zum Vergleichen; steht unter dem Satz zum Zustand.
    var soldURL: URL?
    /// Der Weg zur Nahansicht, wenn `condition` gesetzt ist.
    var onCondition: () -> Void = {}
    @State private var showsSource = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if isLoading {
                HStack(spacing: 10) {
                    ProgressView()
                    Text(T("live.loading")).font(KWStyle.body(17)).foregroundStyle(KWStyle.mute)
                }
                .frame(minHeight: 64)
            } else if let unit = basis.unit {
                amount(unit)
                if case .market(_, let quote) = basis {
                    if let condition {
                        // In sehr großer Schrift eigene Blöcke: Skala und Text kleben sonst aneinander.
                        meaning(condition).padding(.top, typeSize.isAccessibilitySize ? 16 : 6)
                        if let soldURL { SoldItemsLink(title: T("sold.cards"), url: soldURL).padding(.top, typeSize.isAccessibilitySize ? 12 : 2) }
                        source(quote).padding(.top, typeSize.isAccessibilitySize ? 12 : -4)
                    } else {
                        sourceLine(quote)
                    }
                } else {
                    line(basis.stamp).padding(.top, 2)
                }
            } else {
                Text(T(basis == .open ? "price.open.title" : "price.unknown.title"))
                    .font(KWStyle.head(30))
                    .tracking(-0.6)
                    .padding(.bottom, 6)
                line(basis == .open ? T("price.open.detail") : unknownText, isQuiet: true)
            }
        }
        .foregroundStyle(KWStyle.fg)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .sheet(isPresented: $showsSource) {
            if case .market(_, let quote) = basis { PriceSourceSheet(quote: quote, note: Self.note(basis, isWorn: isWorn) ?? "") }
        }
    }

    /// Zahl und Skala nebeneinander; passt das nicht, steht die Skala darunter.
    @ViewBuilder
    private func amount(_ unit: Double) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        let number = BigNumber(text: PriceWords.short(basis, currency: currency), size: isLarge ? 56 : size)
        if case .market(_, let quote) = basis, let range = quote.range {
            let scale = PriceScale(value: unit, range: range, currency: currency)
            if isLarge {
                number
                scale.padding(.top, 6)
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 16) {
                        number.fixedSize()
                        Spacer(minLength: 0)
                        scale.frame(width: 142)
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        number
                        scale.frame(maxWidth: 260)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        } else {
            number
        }
    }

    /// Woraus die Spanne besteht und dass die Quelle nicht nach Zustand trennt. Keine der drei Datenbanken nennt einen Zustand zu ihrem Preis.
    static func note(_ basis: Valuation.PriceBasis, isWorn: Bool) -> String? {
        guard case .market(_, let quote) = basis else { return nil }
        guard quote.range != nil else { return T(isWorn ? "live.caveat.condition" : "price.market.single") }
        let range = T("price.range.note") + " "
        return range + (isWorn ? T("live.caveat.condition") : T("price.market.single") + ". " + T("price.range.condition"))
    }

    private func line(_ text: String, isQuiet: Bool = false) -> some View {
        Text(text)
            .font(KWStyle.body(15, relativeTo: .subheadline, fitting: text))
            .foregroundStyle(isQuiet ? KWStyle.mute : KWStyle.fg)
    }

    /// „Deine Karte: fast neu“ und „Dafür nennt die Quelle keinen eigenen Preis.“; antippen zeigt die Karte von Nahem. Wie viel der
    /// Zustand ausmacht, nennt keine Quelle, darum steht hier kein Abzug und keine Behauptung, für welche Karten der Preis gilt.
    private func meaning(_ condition: CardCondition) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        let own = T("cond.yours", condition.word), market = T("price.noCondition")
        return Button(action: onCondition) {
            VStack(alignment: .leading, spacing: isLarge ? 6 : 1) {
                // Der Pfeil gehört zum letzten Wort und bricht mit ihm um.
                (Text(own) + Text(verbatim: "\u{00A0}") + Text(Image(systemName: "chevron.right")))
                    .font(isLarge ? .system(size: large(own), weight: .semibold) : KWStyle.body(17, weight: .semibold, relativeTo: .headline))
                Text(market)
                    .font(isLarge ? .system(size: large(market)) : KWStyle.body(17, relativeTo: .body))
            }
            .foregroundStyle(KWStyle.fg)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(own + ". " + market)
        .accessibilityHint(T("cond.look"))
    }

    /// Sehr große Schrift: höchstens 30, damit der ganze Satz zum Zustand noch über dem festen Knopf steht.
    private func large(_ text: String) -> CGFloat {
        KWStyle.fitted(text, size: min(KWStyle.scaled(17, .body), 30), width: KWStyle.narrowest - 40)
    }

    /// Klein darunter „Marktpreis“, Quelle und Stand, in einer Zeile; antippen erklärt den Preis.
    private func source(_ quote: LiveQuote) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        let text = T("price.source", quote.stamp)
        return Button { showsSource = true } label: {
            (Text(text) + Text(verbatim: "\u{00A0}") + Text(Image(systemName: "chevron.right")).fontWeight(.semibold))
                .font(KWStyle.body(13, relativeTo: .footnote, fitting: text, width: KWStyle.narrowest - 40))
                .foregroundStyle(KWStyle.mute)
                .lineLimit(isLarge ? nil : 1)
                .minimumScaleFactor(isLarge ? 1 : 0.8)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(text)
        .accessibilityHint(T("price.how"))
    }

    /// Zwei Zeilen: was der Marktpreis bedeutet, darunter Quelle und Stand.
    private func sourceLine(_ quote: LiveQuote) -> some View {
        let meaning = T("price.market.single")
        return Button { showsSource = true } label: {
            VStack(alignment: .leading, spacing: 0) {
                Text(meaning)
                    .font(KWStyle.body(15, weight: .medium, relativeTo: .subheadline, fitting: meaning))
                    .foregroundStyle(KWStyle.fg)
                // Der Pfeil gehört zum letzten Wort und bricht mit ihm um.
                (Text(quote.stamp) + Text(verbatim: "\u{00A0}") + Text(Image(systemName: "chevron.right")).fontWeight(.semibold))
                    .font(KWStyle.body(15, relativeTo: .subheadline, fitting: quote.stamp, width: KWStyle.narrowest - 40))
                    .foregroundStyle(KWStyle.mute)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.top, 2)
        .accessibilityLabel(meaning + ", " + quote.stamp)
        .accessibilityHint(T("price.how"))
    }
}

/// Wie der Preis entsteht: woraus die Spanne besteht, was nicht eingerechnet ist, die Quelle und der Weg zum Beleg.
struct PriceSourceSheet: View {
    @Environment(\.dismiss) private var dismiss
    let quote: LiveQuote
    let note: String

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(note).font(KWStyle.body(17))
                    KWHairline()
                    Text(quote.stamp).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                    if let link = quote.link {
                        Link(destination: link) {
                            (Text(T("live.proof", quote.source)) + Text(verbatim: "\u{00A0}") + Text(Image(systemName: "arrow.up.right")).fontWeight(.bold))
                                .font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline))
                                .multilineTextAlignment(.leading)
                                .foregroundStyle(KWStyle.fg)
                                .frame(minHeight: 44, alignment: .leading)
                                .contentShape(Rectangle())
                        }
                        .accessibilityLabel(T("live.proof", quote.source))
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .foregroundStyle(KWStyle.fg)
                .padding(KWStyle.side)
            }
            .kwScreen()
            .navigationTitle(T("price.how"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { KWBarButton(symbol: "xmark", label: T("common.close")) { dismiss() } } }
        }
        .presentationDetents([.medium, .large])
    }
}

/// Spanne der letzten 30 Tage: die Linie mit dem Marktpreis als blauem Strich, darunter der niedrigste und der höchste Betrag.
struct PriceScale: View {
    let value: Double
    let range: ClosedRange<Double>
    let currency: String

    var body: some View {
        let ends = rangeEnds(range, currency: currency)
        VStack(alignment: .leading, spacing: 1) {
            Text(T("price.range.title")).foregroundStyle(KWStyle.mute).minimumScaleFactor(0.7)
            scale
            HStack(spacing: 6) {
                Text(ends.low)
                Spacer(minLength: 0)
                Text(ends.high)
            }
            .foregroundStyle(KWStyle.fg)
            .monospacedDigit()
            .minimumScaleFactor(0.6)
        }
        .lineLimit(1)
        .font(KWStyle.body(13, relativeTo: .footnote, fitting: T("price.range.title")))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("price.range.title") + ", " + rangeText(range, currency: currency))
    }

    /// Lage des Marktpreises auf der Linie, 0 bis 1.
    static func share(_ value: Double, in range: ClosedRange<Double>) -> Double {
        let span = range.upperBound - range.lowerBound
        guard span > 0 else { return 0.5 }
        return min(max((value - range.lowerBound) / span, 0), 1)
    }

    private var scale: some View {
        GeometryReader { proxy in
            let width = proxy.size.width, middle = proxy.size.height / 2
            Capsule().fill(KWStyle.scale).frame(width: width, height: 2).position(x: width / 2, y: middle)
            // Endstriche: Hier hört die Spanne auf.
            Capsule().fill(KWStyle.scale).frame(width: 2, height: 10).position(x: 1, y: middle)
            Capsule().fill(KWStyle.scale).frame(width: 2, height: 10).position(x: width - 1, y: middle)
            Capsule().fill(KWStyle.ac).frame(width: 3, height: 20)
                .position(x: 1.5 + (width - 3) * CGFloat(Self.share(value, in: range)), y: middle)
        }
        .frame(height: 20)
    }
}

/// Zustand als Einschätzung: links der Weg zur Nahansicht, rechts „Ändern“. Zeigt die Karte Spuren, steht hier auch, was das für den
/// Marktpreis heißt.
struct ConditionRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let condition: CardCondition
    let hasMarketPrice: Bool
    /// Die vier Noten folgen: normal als eigene Zeile darunter (`InspectionScores`), in großer Schrift hier als Satz.
    var showsScores = false
    let onInspect: () -> Void
    let onEdit: () -> Void

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(spacing: 12))
        VStack(alignment: .leading, spacing: 8) {
            layout {
                Button(action: onInspect) { texts.contentShape(Rectangle()) }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("cond.look"))
                Button(T("fix.short"), action: onEdit)
                    .buttonStyle(.kwPill)
                    .fixedSize()
                    .accessibilityLabel(T("fix.title"))
            }
            if hasMarketPrice, !condition.isLikeNew {
                let caveat = T("live.caveat.condition")
                Text(caveat)
                    .font(KWStyle.body(15, relativeTo: .subheadline, fitting: caveat))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .foregroundStyle(KWStyle.fg)
    }

    private var texts: some View {
        let line = T("result.conditionLine", condition.word), room = KWStyle.narrowest - 30
        let detail = Self.detail(condition, showsScores: showsScores, isLarge: typeSize.isAccessibilitySize)
        return VStack(alignment: .leading, spacing: 0) {
            Text(line).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline, fitting: line, width: room))
            // Der Pfeil gehört zum letzten Wort und bricht mit ihm um.
            (Text(detail) + Text(verbatim: "\u{00A0}") + Text(Image(systemName: "chevron.right")).fontWeight(.semibold))
                .font(KWStyle.body(15, relativeTo: .subheadline, fitting: detail, width: room)).foregroundStyle(KWStyle.mute)
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(line + ", " + detail)
    }

    /// Die leise Zeile unter dem Zustand: wer ihn bestimmt hat und, wenn Noten folgen, bis wohin sie reichen.
    static func detail(_ condition: CardCondition, showsScores: Bool, isLarge: Bool) -> String {
        guard showsScores else { return origin(condition) }
        let isOwn = condition.isOwn == true
        if !isLarge { return T(isOwn ? "cond.byYou.scores" : "cond.byPhoto.scores") }
        // Hat der Nutzer den Zustand selbst eingestellt, gehören die Noten vom Foto nicht darunter.
        return isOwn ? origin(condition) : origin(condition) + ". " + InspectionPart.sentence(condition)
    }

    /// Wer den Zustand bestimmt hat.
    static func origin(_ condition: CardCondition) -> String { T(condition.isOwn == true ? "cond.byYou" : "cond.byPhoto") }
}

/// Große, sehr leichte Zahl: Summe oder Preis.
struct BigNumber: View {
    let text: String
    var size: CGFloat = 52

    var body: some View {
        Text(text)
            .font(KWStyle.number(size))
            .tracking(size * -0.03)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
    }
}

/// Was man zum Preis noch wissen sollte: was nicht genau passt, die Summe mehrerer Stücke.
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
        if case .market = basis {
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
            // Der Pfeil gehört zum letzten Wort und bricht mit ihm um.
            (Text(title) + Text(verbatim: "\u{00A0}") + Text(Image(systemName: "arrow.up.right")).fontWeight(.bold))
            .font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline))
            .multilineTextAlignment(.leading)
            .foregroundStyle(KWStyle.fg)
            .frame(minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .accessibilityLabel(title)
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

/// Kopf der Wertseite: groß, was seit dem Anfang der Linie dazukam, die Linie, die Summe der ganzen Sammlung und die Karten, deren
/// Preis sich bewegt hat, jede mit ihrem Zuwachs. Die Summe allein steht schon auf dem Start.
struct ValueHistoryChart: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let summary: Valuation.Summary
    /// Karten der Linie und ihre Monatswerte (mindestens zwei).
    let steady: [CollectedCard]
    let points: [Valuation.MonthValue]
    /// So breit darf die wertvollste Karte höchstens werden.
    var cardWidth: CGFloat = 150
    /// Breite der Seite ohne Ränder.
    @State private var width: CGFloat = 353

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 0) {
            headline
            HistoryLine(points: points, isLarge: isLarge, least: isLarge ? 180 : Self.lineHeight(cardWidth: cardWidth))
                .padding(.top, 12)
                .accessibilityHint(Self.names(steady))
            restRow
            movers.fixedSize(horizontal: false, vertical: true).padding(.top, isLarge ? 28 : 16)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            GeometryReader { proxy in
                Color.clear.onChange(of: proxy.size.width, initial: true) { _, new in width = new }
            }
        }
    }

    /// „Marktpreise seit Juli“, groß „+17 €“, darunter für wie viele Stücke das gilt.
    private var headline: some View {
        let title = T("history.title", Self.monthLabel(points.first?.date ?? .now))
        return VStack(alignment: .leading, spacing: 0) {
            Text(title).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline, fitting: title))
            BigNumber(text: rise, size: 64)
            if !scope.isEmpty { quiet(scope) }
            // Stücke ohne Preis stehen weder in der Linie noch in der Summe.
            if summary.pricedCount < summary.pieceCount {
                quiet(TN("start.priced", summary.pieceCount, summary.pricedCount, summary.pieceCount))
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private func quiet(_ text: String) -> some View {
        Text(text).font(KWStyle.body(15, relativeTo: .subheadline, fitting: text)).foregroundStyle(KWStyle.mute)
    }

    /// Die Linie ist die Hauptsache der Seite. Erst wenn auch die kleinsten Karten nicht mehr passen (niedriges iPhone), wird sie flacher.
    static func lineHeight(cardWidth: CGFloat) -> CGFloat { cardWidth > 72 ? 196 : 138 }

    /// „+17 €“
    private var rise: String {
        signedMoney(shownAmount(points.last?.value ?? 0) - shownAmount(points.first?.value ?? 0), currency: "EUR")
    }

    /// Stücke, aus denen die Linie besteht.
    private var included: Int { steady.reduce(0) { $0 + $1.pieces } }

    /// Für wie viele Stücke der Zuwachs gilt; leer, wenn alle in der Linie stecken.
    private var scope: String {
        included < summary.pieceCount ? T("history.pieces", included, summary.pieceCount) : ""
    }

    /// Was in der Summe steht, aber nicht in der Linie. Gerechnet aus den gezeigten Beträgen: Linie und Rest ergeben die Summe.
    static func rest(summary: Valuation.Summary, included: Int, last: Double) -> (count: Int, value: Double)? {
        let count = summary.pricedCount - included, value = shownAmount(summary.value) - shownAmount(last)
        return count > 0 && value > 0 ? (count, value) : nil
    }

    /// „Mit 2 Stück ohne Verlauf  229 €“: die Summe vom Start, rechts unter dem letzten Wert der Linie.
    @ViewBuilder
    private var restRow: some View {
        if summary.currency == "EUR", let rest = Self.rest(summary: summary, included: included, last: points.last?.value ?? 0) {
            // In sehr großer Schrift höchstens 26, damit beides nebeneinander passt.
            let size = min(KWStyle.scaled(15, .subheadline), 26)
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(TN("history.with", rest.count)).font(.system(size: size)).foregroundStyle(KWStyle.mute)
                Spacer(minLength: 0)
                Text(valueText(shownAmount(summary.value))).font(.system(size: size, weight: .semibold)).monospacedDigit().fixedSize()
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 8)
            .accessibilityElement(children: .combine)
        }
    }

    // MARK: Karten, die sich bewegt haben

    static func moversTitle(_ changes: [Double]) -> String {
        if changes.allSatisfy({ $0 > 0 }) { return "history.up" }
        return changes.allSatisfy { $0 < 0 } ? "history.down" : "history.moved"
    }

    @ViewBuilder
    private var movers: some View {
        let moves = Valuation.moves(steady)
        if !moves.isEmpty {
            let isLarge = typeSize.isAccessibilitySize
            let title = T(Self.moversTitle(moves.map(\.change)))
            let shown = Array(moves.prefix(3))
            let highest = shown.map(\.now).max() ?? 0
            let largest = isLarge ? Self.largeWidth : Self.largest(shown.map(\.now), available: width, wanted: cardWidth)
            let gap = Self.gap(shown.map(\.now), largest: largest, available: width)
            let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 20)) : AnyLayout(HStackLayout(alignment: .bottom, spacing: gap))
            VStack(alignment: .leading, spacing: 12) {
                Text(title).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline, fitting: title))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                layout {
                    ForEach(shown) { move in
                        NavigationLink { CardDetailView(card: move.card) } label: { mover(move, highest: highest, largest: largest) }
                            .buttonStyle(.plain)
                            .accessibilityElement(children: .ignore)
                            .accessibilityLabel(Self.names([move.card]) + ", " + signedMoney(move.change, currency: "EUR"))
                            .accessibilityAddTraits(.isButton)
                    }
                }
                if moves.count > shown.count {
                    let more = TN("start.more", moves.count - shown.count)
                    Text(more).font(KWStyle.body(15, relativeTo: .subheadline, fitting: more)).foregroundStyle(KWStyle.mute)
                }
            }
        }
    }

    /// Größtes Bild in sehr großer Schrift; der Name steht daneben.
    private static let largeWidth: CGFloat = 122

    /// Breite der wertvollsten Karte, bei der alle nebeneinander passen. Gerechnet wie auf dem Start.
    static func largest(_ values: [Double], available: CGFloat, wanted: CGFloat = 150) -> CGFloat {
        ValueSize.largest(rows: [values.map { (value: $0, isCoin: false) }], available: available, wanted: wanted)
    }

    /// Lücke zwischen den Karten: Drei reichen bis zum rechten Rand, eine oder zwei beginnen links.
    static func gap(_ values: [Double], largest: CGFloat, available: CGFloat) -> CGFloat {
        guard values.count > 2, let highest = values.max() else { return ValueSize.topGap }
        let widths = values.map { max(ValueSize.width($0, isCoin: false, highest: highest, largest: largest), ValueSize.column) }
        return ValueSize.spread(widths, available: available)
    }

    /// Die Bildfläche entspricht wie auf dem Start dem Betrag; Mehrfache liegen als Stapel. Darunter Name und Veränderung.
    private func mover(_ move: Valuation.Move, highest: Double, largest: CGFloat) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        let size = ValueSize.width(move.now, isCoin: false, highest: highest, largest: largest)
        let layout = isLarge ? AnyLayout(HStackLayout(alignment: .center, spacing: 18)) : AnyLayout(VStackLayout(alignment: .leading, spacing: 9))
        // Trägt das kleine Bild kein Schild mit der Anzahl, steht sie vor dem Namen.
        let hasMark = ValueSize.behind(move.card.pieces, isCoin: false, width: size) > 0
        let name = isLarge || !hasMark ? Self.names([move.card]) : move.card.name, room = KWStyle.narrowest - Self.largeWidth - 18
        return layout {
            CardStack(photo: move.card.photo, name: move.card.name, count: move.card.pieces, width: size)
                .padding(.top, ValueSize.step * CGFloat(ValueSize.behind(move.card.pieces, isCoin: false, width: size)))
                .frame(width: isLarge ? Self.largeWidth : nil, alignment: .leading)
            VStack(alignment: .leading, spacing: 0) {
                Text(name)
                    .font(isLarge ? KWStyle.body(15, relativeTo: .subheadline, fitting: name, width: room) : KWStyle.body(13, relativeTo: .footnote))
                    .foregroundStyle(KWStyle.mute)
                    .lineLimit(isLarge ? nil : 1)
                    .minimumScaleFactor(0.8)
                    .multilineTextAlignment(.leading)
                Text(signedMoney(move.change, currency: "EUR"))
                    .font(KWStyle.price(17, relativeTo: .headline))
                    .foregroundStyle(KWStyle.fg)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .frame(width: isLarge ? nil : max(size, ValueSize.column), alignment: .leading)
        .contentShape(Rectangle())
    }

    /// Dieselben Karten zum Vorlesen, die ersten vier mit Namen: „Mons Albus, 4 × Vulcanus, +3“.
    static func names(_ cards: [CollectedCard]) -> String {
        let shown = cards.prefix(4).map { $0.pieces > 1 ? "\($0.pieces)\u{00A0}×\u{00A0}\($0.name)" : $0.name }
        return (shown + (cards.count > 4 ? ["+\(cards.count - 4)"] : [])).joined(separator: ", ")
    }

    /// Bis sechs Monate einzeln beschriftet; bei mehr oder in großer Schrift nur Anfang und Ende, damit nichts zusammenstößt.
    static func axisDates(_ dates: [Date], isLarge: Bool = false) -> [Date] {
        guard dates.count > 6 || isLarge, let first = dates.first, let last = dates.last, first != last else { return dates }
        return [first, last]
    }

    static func monthShort(_ date: Date) -> String {
        date.formatted(Date.FormatStyle().month(.abbreviated).locale(AppLang.locale)).replacingOccurrences(of: ".", with: "")
    }

    /// Kleine Schwankungen sollen nicht groß aussehen: Die Achse umfasst mindestens ein Fünftel des höchsten Werts.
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

/// Die Verlaufslinie über die volle Breite: jeder Monat steht mittig unter seinem Punkt, die gepunktete Linie hält die Höhe des
/// Anfangs. An Anfang und Ende steht der Betrag. Sie füllt die Höhe, die auf der Seite übrig ist.
struct HistoryLine: View {
    let points: [Valuation.MonthValue]
    let isLarge: Bool
    /// Mindesthöhe; was auf der Seite übrig ist, kommt dazu.
    let least: CGFloat

    /// Platz links und rechts, damit auch der erste und letzte Monatsname mittig unter seinem Punkt passt.
    static let inset: CGFloat = 16
    private static let plotTop: CGFloat = 18
    /// Unter der Linie ist Platz für den Monat und für einen Betrag, der unter seinem Punkt steht.
    private var foot: CGFloat { isLarge ? 52 : 40 }

    var body: some View {
        GeometryReader { proxy in
            let plot = max(proxy.size.height - Self.plotTop - foot, 1)
            let spots = Self.spots(points, width: proxy.size.width, height: plot)
            ZStack(alignment: .topLeading) {
                if let first = spots.first, let last = spots.last, spots.count > 1 {
                    area(spots, from: first, to: last, floor: Self.plotTop + plot)
                    Path { path in
                        path.move(to: first)
                        path.addLine(to: CGPoint(x: last.x, y: first.y))
                    }
                    .stroke(KWStyle.scale, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [0.5, 5]))
                    Path { path in path.addLines(spots) }
                        .stroke(KWStyle.ac, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                    Circle().fill(KWStyle.bg).overlay { Circle().strokeBorder(KWStyle.ac, lineWidth: 2.5) }
                        .frame(width: 13, height: 13).position(first)
                    Circle().fill(KWStyle.ac).frame(width: 13, height: 13).position(last)
                    ends(spots, width: proxy.size.width)
                }
                months(spots, y: proxy.size.height - 11)
            }
        }
        .frame(minHeight: least, idealHeight: least, maxHeight: isLarge ? least : least + 70)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(TN("history.a11y", points.count))
        .accessibilityValue(amount(points.first) + " → " + amount(points.last))
    }

    /// Betrag am Anfang (leise, linksbündig) und am Ende (kräftig, rechtsbündig).
    @ViewBuilder
    private func ends(_ spots: [CGPoint], width: CGFloat) -> some View {
        let below = Self.labelsBelow(spots)
        let gap: CGFloat = isLarge ? 22 : 19
        let size: CGFloat = isLarge ? 20 : 15
        if let first = spots.first, let last = spots.last {
            Text(amount(points.first))
                .font(.system(size: size)).monospacedDigit().foregroundStyle(KWStyle.mute)
                .frame(width: width, alignment: .leading)
                .position(x: width / 2, y: first.y + (below.first ? gap : -gap))
            Text(amount(points.last))
                .font(.system(size: size, weight: .semibold)).monospacedDigit().foregroundStyle(KWStyle.fg)
                .frame(width: width, alignment: .trailing)
                .position(x: width / 2, y: last.y + (below.last ? gap : -gap))
        }
    }

    /// Ob der Betrag unter seinem Punkt steht: immer auf der Seite, auf der die Linie nicht verläuft.
    static func labelsBelow(_ spots: [CGPoint]) -> (first: Bool, last: Bool) {
        guard spots.count > 1 else { return (false, false) }
        return (spots[1].y <= spots[0].y, spots[spots.count - 2].y < spots[spots.count - 1].y)
    }

    private func amount(_ point: Valuation.MonthValue?) -> String { valueText(shownAmount(point?.value ?? 0)) }

    private func area(_ spots: [CGPoint], from first: CGPoint, to last: CGPoint, floor: CGFloat) -> some View {
        Path { path in
            path.addLines(spots)
            path.addLine(to: CGPoint(x: last.x, y: floor))
            path.addLine(to: CGPoint(x: first.x, y: floor))
            path.closeSubpath()
        }
        .fill(LinearGradient(colors: [KWStyle.ac.opacity(0.13), KWStyle.ac.opacity(0)], startPoint: .top, endPoint: .bottom))
    }

    private func months(_ spots: [CGPoint], y: CGFloat) -> some View {
        let named = Set(ValueHistoryChart.axisDates(points.map(\.date), isLarge: isLarge))
        return ForEach(Array(points.enumerated()), id: \.element.id) { index, point in
            if named.contains(point.date), spots.indices.contains(index) {
                let isLast = index == points.count - 1
                Text(ValueHistoryChart.monthShort(point.date))
                    .font(.system(size: isLarge ? 17 : 13, weight: isLast ? .semibold : .regular))
                    .foregroundStyle(isLast ? KWStyle.fg : KWStyle.mute)
                    .fixedSize()
                    .position(x: spots[index].x, y: y)
            }
        }
    }

    /// Lage der Punkte: nach Datum verteilt, vom linken bis zum rechten Rand.
    static func spots(_ points: [Valuation.MonthValue], width: CGFloat, height: CGFloat = 80) -> [CGPoint] {
        guard let first = points.first?.date, let last = points.last?.date else { return [] }
        let domain = ValueHistoryChart.yDomain(points.map(\.value))
        let span = max(domain.upperBound - domain.lowerBound, 0.01), time = max(last.timeIntervalSince(first), 1)
        let room = max(width - 2 * inset, 1)
        return points.map { point in
            CGPoint(x: inset + room * CGFloat(point.date.timeIntervalSince(first) / time),
                    y: plotTop + height * CGFloat(1 - (point.value - domain.lowerBound) / span))
        }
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
            .toolbar { ToolbarItem(placement: .cancellationAction) { KWBarButton(symbol: "xmark", label: T("common.close")) { dismiss() } } }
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
            .toolbar { ToolbarItem(placement: .cancellationAction) { KWBarButton(symbol: "xmark", label: T("common.close")) { dismiss() } } }
        }
    }
}

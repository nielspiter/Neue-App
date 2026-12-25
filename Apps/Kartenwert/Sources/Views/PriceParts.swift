import SwiftUI
import SwiftData
import PhotoCore

/// Der Preis eines Stücks: große Zahl, darunter die Skala der letzten 30 Tage, dann was er bedeutet, Quelle und Stand. Antippen erklärt,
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
    /// Im Ergebnis steht alles auf der Mittelachse der Karte; in großer Schrift immer links.
    var isCentered = false
    @State private var showsSource = false

    private var isMiddle: Bool { isCentered && !typeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: isMiddle ? .center : .leading, spacing: 0) {
            if isLoading {
                HStack(spacing: 10) {
                    ProgressView()
                    Text(T("live.loading")).font(KWStyle.body(17)).foregroundStyle(KWStyle.mute)
                }
                .frame(minHeight: 64)
            } else if let unit = basis.unit {
                amount(unit)
                if case .market(_, let quote) = basis {
                    sourceLine(quote)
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
        .multilineTextAlignment(isMiddle ? .center : .leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: isMiddle ? .center : .leading)
        .sheet(isPresented: $showsSource) {
            if case .market(_, let quote) = basis { PriceSourceSheet(quote: quote, note: Self.note(basis, isWorn: isWorn) ?? "") }
        }
    }

    @ViewBuilder
    private func amount(_ unit: Double) -> some View {
        BigNumber(text: PriceWords.short(basis, currency: currency), size: typeSize.isAccessibilitySize ? 56 : 84)
        if case .market(_, let quote) = basis, let range = quote.range {
            PriceScale(value: unit, range: range, currency: currency)
                .frame(maxWidth: typeSize.isAccessibilitySize ? .infinity : 216)
                .padding(.top, 6)
        }
    }

    /// Woraus die Spanne besteht und dass der Zustand der eigenen Karte nicht eingerechnet ist.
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

    /// Zwei Zeilen: was der Marktpreis bedeutet, darunter Quelle und Stand.
    private func sourceLine(_ quote: LiveQuote) -> some View {
        let meaning = T("price.market.noCondition")
        return Button { showsSource = true } label: {
            VStack(alignment: isMiddle ? .center : .leading, spacing: 0) {
                Text(meaning)
                    .font(KWStyle.body(15, weight: .medium, relativeTo: .subheadline, fitting: meaning))
                    .foregroundStyle(KWStyle.fg)
                // Der Pfeil gehört zum letzten Wort und bricht mit ihm um.
                (Text(quote.stamp) + Text(verbatim: "\u{00A0}") + Text(Image(systemName: "chevron.right")).fontWeight(.semibold))
                    .font(KWStyle.body(15, relativeTo: .subheadline, fitting: quote.stamp, width: KWStyle.narrowest - 40))
                    .foregroundStyle(KWStyle.mute)
            }
            .multilineTextAlignment(isMiddle ? .center : .leading)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: isMiddle ? .center : .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.top, 10)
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

/// Spanne der letzten 30 Tage: oben der niedrigste und der höchste Betrag, darunter die Linie, der Marktpreis als blauer Strich darauf.
struct PriceScale: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let value: Double
    let range: ClosedRange<Double>
    let currency: String

    var body: some View {
        let ends = rangeEnds(range, currency: currency)
        let title = Text(T("price.range.title")).foregroundStyle(KWStyle.mute)
        VStack(alignment: .leading, spacing: 2) {
            if typeSize.isAccessibilitySize { title.fixedSize(horizontal: false, vertical: true) }
            HStack(spacing: 6) {
                Text(ends.low).foregroundStyle(KWStyle.fg).layoutPriority(1)
                Spacer(minLength: 0)
                if !typeSize.isAccessibilitySize {
                    title
                    Spacer(minLength: 0)
                }
                Text(ends.high).foregroundStyle(KWStyle.fg).layoutPriority(1)
            }
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            scale
        }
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
            Capsule().fill(KWStyle.ac).frame(width: 3, height: 20)
                .position(x: 1.5 + (width - 3) * CGFloat(Self.share(value, in: range)), y: middle)
        }
        .frame(height: 20)
    }
}

/// Zustand als Einschätzung. Im Ergebnis führt die ganze Zeile zur Nahansicht (dort lässt er sich ändern), im Kartendetail steht
/// „Ändern“ daneben. Zeigt die Karte Spuren, steht hier auch, was das für den Marktpreis heißt.
struct ConditionRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let condition: CardCondition
    let hasMarketPrice: Bool
    var onInspect: (() -> Void)?
    var onEdit: (() -> Void)?

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(spacing: 12))
        VStack(alignment: .leading, spacing: 8) {
            if let onInspect {
                Button(action: onInspect) {
                    HStack(spacing: 12) {
                        texts(link: T("cond.look"))
                        Image(systemName: "chevron.right").font(.system(size: 14, weight: .semibold)).foregroundStyle(KWStyle.mute)
                            .accessibilityHidden(true)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            } else {
                layout {
                    texts(link: nil)
                    if let onEdit {
                        Button(T("fix.short"), action: onEdit)
                            .buttonStyle(.kwPill)
                            .fixedSize()
                            .accessibilityLabel(T("fix.title"))
                    }
                }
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

    private func texts(link: String?) -> some View {
        let line = T("result.conditionLine", condition.word), origin = Self.origin(condition), room = KWStyle.narrowest - 30
        return VStack(alignment: .leading, spacing: 0) {
            Text(line).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline, fitting: line, width: room))
            Text(origin).font(KWStyle.body(15, relativeTo: .subheadline, fitting: origin, width: room)).foregroundStyle(KWStyle.mute)
            if let link { Text(link).font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline, fitting: link, width: room)) }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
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

/// Kopf der Wertseite: wie viel die Marktpreise derselben Karten seit dem Anfang der Linie gestiegen sind, die Linie selbst und
/// was von der Sammlung nicht darin steckt.
struct ValueHistoryChart: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let cards: [CollectedCard]
    let coins: [CollectedCoin]
    let summary: Valuation.Summary
    /// Karten der Linie und ihre Monatswerte (mindestens zwei).
    let steady: [CollectedCard]
    let points: [Valuation.MonthValue]

    var body: some View {
        let first = points.first, last = points.last
        let start = shownAmount(first?.value ?? 0), now = shownAmount(last?.value ?? 0)
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                let title = T("history.title.since", Self.monthLabel(first?.date ?? .now))
                Text(title).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline, fitting: title))
                BigNumber(text: signedMoney(now - start, currency: "EUR"), size: 64)
                if included < summary.pieceCount { quiet(T("history.pieces", included, summary.pieceCount)) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
            HistoryLine(points: points, isLarge: typeSize.isAccessibilitySize).accessibilityHint(Self.names(steady))
            missing(now: now)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var included: Int { steady.reduce(0) { $0 + $1.pieces } }

    /// Betrag der Sammlung, der nicht in der Linie steckt. Nur wenn alle Karten der Linie mit genau diesem Marktpreis in der Summe
    /// stehen; sonst ergäben beide Beträge zusammen nicht die Summe.
    static func outside(steady: [CollectedCard], summary: Valuation.Summary, last: Double) -> Double? {
        guard summary.currency == "EUR", !steady.isEmpty else { return nil }
        let isWhole = steady.allSatisfy { card in
            guard card.currencyCode == "EUR", case .market = card.priceBasis else { return false }
            return true
        }
        let rest = shownAmount(summary.value) - shownAmount(last)
        return isWhole && rest >= 0.005 ? rest : nil
    }

    @ViewBuilder
    private func missing(now: Double) -> some View {
        if let amount = Self.outside(steady: steady, summary: summary, last: now) {
            let title = T("history.without", valueText(amount, currency: summary.currency))
            let isLarge = typeSize.isAccessibilitySize
            let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(spacing: 14))
            layout {
                pictures.accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 0) {
                    Text(title).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline, fitting: title))
                    quiet(T("history.without.sub"))
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 20)
            .padding(.bottom, 4)
            .accessibilityElement(children: .combine)
        } else if included < summary.pieceCount {
            quiet(T("history.others")).fixedSize(horizontal: false, vertical: true).padding(.top, 12)
        }
    }

    private func quiet(_ text: String) -> some View {
        Text(text).font(KWStyle.body(15, relativeTo: .subheadline, fitting: text)).foregroundStyle(KWStyle.mute)
    }

    /// Die Stücke ohne Verlauf in Wertgröße, höchstens drei.
    private var pictures: some View {
        let inside = Set(steady.map(\.id))
        let others = ValuePiece.all(cards: cards, coins: coins, currency: summary.currency).filter { !inside.contains($0.id) }
        let highest = others.first?.value ?? 0
        return HStack(alignment: .bottom, spacing: 7) {
            ForEach(others.prefix(3)) { piece in
                let share = CGFloat((piece.value / max(highest, 0.01)).squareRoot())
                // Darunter wäre ein billiges Stück nur noch ein grauer Fleck.
                let width = max(30 * share, 16)
                if piece.isCoin {
                    CoinPicture(data: piece.photo, size: width * ValueSize.coinFactor)
                } else {
                    CardThumb(data: piece.photo, name: piece.name, width: width)
                }
            }
            if others.count > 3 {
                Text(verbatim: "+\(others.count - 3)").font(.system(size: 13, weight: .medium)).monospacedDigit()
                    .foregroundStyle(KWStyle.mute).fixedSize()
            }
        }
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

    /// Kleine Schwankungen sollen nicht groß aussehen: Die Achse umfasst mindestens ein Fünftel des höchsten Werts. Anfang und
    /// Ende stehen als Betrag dabei (Punkt und Titel).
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

/// Die Verlaufslinie über die volle Breite: jeder Monat steht mittig unter seinem Punkt, am Anfang und am Ende der Betrag. Die
/// gepunktete Linie hält die Höhe des Anfangs.
struct HistoryLine: View {
    let points: [Valuation.MonthValue]
    let isLarge: Bool

    /// Platz links und rechts, damit auch der erste und letzte Monatsname mittig unter seinem Punkt passt.
    static let inset: CGFloat = 16
    private static let plotTop: CGFloat = 24, plotHeight: CGFloat = 176, height: CGFloat = 236
    private static let labelWidth: CGFloat = 130

    var body: some View {
        GeometryReader { proxy in
            let spots = Self.spots(points, width: proxy.size.width)
            ZStack(alignment: .topLeading) {
                if let first = spots.first, let last = spots.last, spots.count > 1 {
                    area(spots, from: first, to: last)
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
                    amounts(spots, width: proxy.size.width)
                }
                months(spots)
            }
        }
        .frame(height: Self.height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(TN("history.a11y", points.count))
        .accessibilityValue(amount(points.first) + " → " + amount(points.last))
    }

    private func amount(_ point: Valuation.MonthValue?) -> String { valueText(shownAmount(point?.value ?? 0)) }

    private func area(_ spots: [CGPoint], from first: CGPoint, to last: CGPoint) -> some View {
        let floor = Self.plotTop + Self.plotHeight
        return Path { path in
            path.addLines(spots)
            path.addLine(to: CGPoint(x: last.x, y: floor))
            path.addLine(to: CGPoint(x: first.x, y: floor))
            path.closeSubpath()
        }
        .fill(LinearGradient(colors: [KWStyle.ac.opacity(0.13), KWStyle.ac.opacity(0)], startPoint: .top, endPoint: .bottom))
    }

    /// Anfang leise, heute kräftig. Steigt die Linie neben dem Punkt steil in den Betrag hinein, steht er darunter.
    @ViewBuilder
    private func amounts(_ spots: [CGPoint], width: CGFloat) -> some View {
        let first = spots[0], last = spots[spots.count - 1]
        let half = Self.labelWidth / 2
        Text(amount(points.first))
            .font(.system(size: min(KWStyle.scaled(15, .subheadline), 26))).foregroundStyle(KWStyle.mute)
            .lineLimit(1).minimumScaleFactor(0.6)
            .frame(width: Self.labelWidth, alignment: .leading)
            .position(x: half, y: first.y + Self.side(from: first, to: spots[1]) * (isLarge ? 27 : 21))
        Text(amount(points.last))
            .font(.system(size: min(KWStyle.scaled(17, .headline), 28), weight: .semibold)).foregroundStyle(KWStyle.fg)
            .lineLimit(1).minimumScaleFactor(0.6)
            .frame(width: Self.labelWidth, alignment: .trailing)
            .position(x: width - half, y: last.y + Self.side(from: last, to: spots[spots.count - 2]) * (isLarge ? 28 : 22))
    }

    /// −1 = über dem Punkt, 1 = darunter: wenn die Linie auf der Breite des Betrags mehr als 12 ansteigt.
    static func side(from spot: CGPoint, to next: CGPoint) -> CGFloat {
        let way = max(abs(next.x - spot.x), 1)
        return (spot.y - next.y) * min(26 / way, 1) > 12 ? 1 : -1
    }

    private func months(_ spots: [CGPoint]) -> some View {
        let named = Set(ValueHistoryChart.axisDates(points.map(\.date), isLarge: isLarge))
        return ForEach(Array(points.enumerated()), id: \.element.id) { index, point in
            if named.contains(point.date), spots.indices.contains(index) {
                let isLast = index == points.count - 1
                Text(ValueHistoryChart.monthShort(point.date))
                    .font(.system(size: isLarge ? 17 : 13, weight: isLast ? .semibold : .regular))
                    .foregroundStyle(isLast ? KWStyle.fg : KWStyle.mute)
                    .fixedSize()
                    .position(x: spots[index].x, y: Self.height - 15)
            }
        }
    }

    /// Lage der Punkte: nach Datum verteilt, vom linken bis zum rechten Rand.
    static func spots(_ points: [Valuation.MonthValue], width: CGFloat) -> [CGPoint] {
        guard let first = points.first?.date, let last = points.last?.date else { return [] }
        let domain = ValueHistoryChart.yDomain(points.map(\.value))
        let span = max(domain.upperBound - domain.lowerBound, 0.01), time = max(last.timeIntervalSince(first), 1)
        let room = max(width - 2 * inset, 1)
        return points.map { point in
            CGPoint(x: inset + room * CGFloat(point.date.timeIntervalSince(first) / time),
                    y: plotTop + plotHeight * CGFloat(1 - (point.value - domain.lowerBound) / span))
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

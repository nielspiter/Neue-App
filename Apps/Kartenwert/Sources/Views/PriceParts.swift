import SwiftUI
import SwiftData
import PhotoCore

/// Der Preis eines Stücks: große Zahl, daneben die Skala der letzten 30 Tage, darunter in einer Zeile Quelle und Stand. Antippen erklärt,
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

    /// „Marktpreis, Quelle, Stand …“ in einer Zeile. Dass der Zustand nicht eingerechnet ist, steht einmal: beim Zustand.
    private func sourceLine(_ quote: LiveQuote) -> some View {
        // Hier beginnt das Wort die Zeile, darum groß („Prix du marché“).
        let small = T("price.market.word"), word = small.prefix(1).uppercased() + small.dropFirst()
        // Der Pfeil gehört zum letzten Wort und bricht mit ihm um.
        let line = Text(word).foregroundColor(KWStyle.fg)
            + (Text(verbatim: ", " + quote.stamp + "\u{00A0}") + Text(Image(systemName: "chevron.right")).fontWeight(.semibold)).foregroundColor(KWStyle.mute)
        return Button { showsSource = true } label: {
            line
                .font(KWStyle.body(15, relativeTo: .subheadline, fitting: word + " " + quote.stamp, width: KWStyle.narrowest - 40))
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(word + ", " + quote.stamp)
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

/// Zustand als Einschätzung und was er für den Marktpreis heißt. Je Zeile ein Ziel: Im Ergebnis führt sie ganz zur Nahansicht (ändern
/// lässt sich dort und über den Stift), auf der Kartenseite steht „Ändern“ daneben, und die Noten darunter führen zur Nahansicht.
struct ConditionRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let condition: CardCondition
    let hasMarketPrice: Bool
    /// In großer Schrift die vier Noten in einem Satz.
    var showsScores = false
    var onInspect: (() -> Void)?
    var onEdit: (() -> Void)?

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(spacing: 12))
        VStack(alignment: .leading, spacing: 8) {
            layout {
                if let onInspect {
                    Button(action: onInspect) {
                        HStack(spacing: 12) {
                            texts
                            Image(systemName: "chevron.right").font(.system(size: 14, weight: .semibold)).foregroundStyle(KWStyle.mute)
                                .accessibilityHidden(true)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("cond.look"))
                } else {
                    texts
                }
                if let onEdit {
                    Button(T("fix.short"), action: onEdit)
                        .buttonStyle(.kwPill)
                        .fixedSize()
                        .accessibilityLabel(T("fix.title"))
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

    private var texts: some View {
        let line = T("result.conditionLine", condition.word), room = KWStyle.narrowest - 30
        // Hat der Nutzer den Zustand selbst eingestellt, gehören die Noten vom Foto nicht darunter.
        let scores = showsScores && condition.isOwn != true ? InspectionPart.sentence(condition) : ""
        let details = [Self.effect(condition, hasMarketPrice: hasMarketPrice), scores].filter { !$0.isEmpty }
        return VStack(alignment: .leading, spacing: 0) {
            Text(line).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline, fitting: line, width: room))
            ForEach(details, id: \.self) { detail in
                Text(detail).font(KWStyle.body(15, relativeTo: .subheadline, fitting: detail, width: room)).foregroundStyle(KWStyle.mute)
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(([line] + details).joined(separator: ", "))
    }

    /// Wer den Zustand bestimmt hat und, solange die Karte wie neu ist, dass der Marktpreis ihn nicht einrechnet. Bei sichtbaren Spuren
    /// steht das ausführlicher darunter.
    static func effect(_ condition: CardCondition, hasMarketPrice: Bool) -> String {
        guard hasMarketPrice, condition.isLikeNew else { return origin(condition) }
        return T(condition.isOwn == true ? "cond.byYou.price" : "cond.byPhoto.price")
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

/// Kopf der Wertseite: was die Sammlung wert ist und wie viel davon seit dem Anfang der Linie dazukam. Darunter tragen die Karten selbst die
/// Antwort: Wie auf dem Start ist die Fläche der Betrag, der blaue Rand ist das, was dazukam. Die Linie zeigt klein, wann.
struct ValueHistoryChart: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var width: CGFloat = 353
    let summary: Valuation.Summary
    /// Karten der Linie und ihre Monatswerte (mindestens zwei).
    let steady: [CollectedCard]
    let points: [Valuation.MonthValue]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ValueHeadline(summary: summary, rise: rise, scope: scope, showsKey: moves.prefix(Self.shownMoves).contains { $0.change > 0 })
            movers.padding(.top, 18)
            HistoryLine(points: points, isLarge: typeSize.isAccessibilitySize)
                .padding(.top, 20)
                .accessibilityHint(Self.names(steady))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            GeometryReader { proxy in
                Color.clear.onChange(of: proxy.size.width, initial: true) { _, new in width = new }
            }
        }
    }

    /// „+17 € seit Juli“
    private var rise: String {
        let change = shownAmount(points.last?.value ?? 0) - shownAmount(points.first?.value ?? 0)
        return T("history.since", signedMoney(change, currency: "EUR"), Self.monthLabel(points.first?.date ?? .now))
    }

    /// Für wie viele Stücke das gilt; leer, wenn alle in der Linie stecken.
    private var scope: String {
        let included = steady.reduce(0) { $0 + $1.pieces }
        return included < summary.pieceCount ? T("history.pieces", included, summary.pieceCount) : ""
    }

    // MARK: Karten, die sich bewegt haben

    static func moversTitle(_ changes: [Double]) -> String {
        if changes.allSatisfy({ $0 > 0 }) { return "history.up" }
        return changes.allSatisfy { $0 < 0 } ? "history.down" : "history.moved"
    }

    /// So viele Karten stehen einzeln.
    private static let shownMoves = 3
    private var moves: [Valuation.Move] { Valuation.moves(steady) }

    @ViewBuilder
    private var movers: some View {
        let moves = self.moves
        if !moves.isEmpty {
            let title = T(Self.moversTitle(moves.map(\.change)))
            VStack(alignment: .leading, spacing: 10) {
                Text(title).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline, fitting: title))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                pictures(Array(moves.prefix(Self.shownMoves)))
                if moves.count > Self.shownMoves {
                    let more = TN("start.more", moves.count - Self.shownMoves)
                    Text(more).font(KWStyle.body(15, relativeTo: .subheadline, fitting: more)).foregroundStyle(KWStyle.mute)
                }
            }
        }
    }

    private func pictures(_ shown: [Valuation.Move]) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        let row = shown.map { (value: max($0.now, $0.before), isCoin: false) }
        let highest = row.map(\.value).max() ?? 0
        let largest = isLarge ? 96 : ValueSize.largest(rows: [row], available: width, wanted: 130)
        let sizes = row.map { ValueSize.width($0.value, isCoin: false, highest: highest, largest: largest) }
        let columns = sizes.map { max($0, ValueSize.column) }
        let gap = shown.count > 2 ? ValueSize.spread(columns, available: width) : ValueSize.topGap
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 20)) : AnyLayout(HStackLayout(alignment: .top, spacing: gap))
        let height = (sizes.max() ?? 0) / cardAspect
        return layout {
            ForEach(Array(shown.enumerated()), id: \.element.id) { index, move in
                NavigationLink { CardDetailView(card: move.card) } label: {
                    mover(move, size: sizes[index], height: isLarge ? nil : height, column: isLarge ? nil : columns[index])
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Self.names([move.card]) + ", " + signedMoney(move.change, currency: "EUR"))
                .accessibilityAddTraits(.isButton)
            }
        }
    }

    private func mover(_ move: Valuation.Move, size: CGFloat, height: CGFloat?, column: CGFloat?) -> some View {
        let isLarge = height == nil
        let layout = isLarge ? AnyLayout(HStackLayout(alignment: .center, spacing: 18)) : AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
        // Unter dem Bild steht der Name allein, damit alle gleich groß sind; die Anzahl steht leise neben dem Betrag.
        let name = isLarge ? Self.names([move.card]) : move.card.name, room = KWStyle.narrowest - 114
        let count = isLarge || move.card.pieces < 2 ? "" : "  \(move.card.pieces)×"
        return layout {
            GrowthCard(photo: move.card.photo, name: move.card.name, now: move.now, before: move.before, width: size)
                .frame(width: isLarge ? 96 : size, height: height, alignment: .bottomLeading)
            VStack(alignment: .leading, spacing: 0) {
                Text(name)
                    .font(isLarge ? KWStyle.body(15, relativeTo: .subheadline, fitting: name, width: room) : KWStyle.body(13, relativeTo: .footnote))
                    .foregroundStyle(KWStyle.mute)
                    .lineLimit(isLarge ? nil : 1)
                    .minimumScaleFactor(0.7)
                    .multilineTextAlignment(.leading)
                (Text(signedMoney(move.change, currency: "EUR")).font(KWStyle.price(17, relativeTo: .headline)).foregroundColor(KWStyle.fg)
                    + Text(verbatim: count).font(KWStyle.body(13, relativeTo: .footnote)).foregroundColor(KWStyle.mute))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .frame(width: column, alignment: .leading)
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

/// Eine Karte mit ihrer Preisänderung: Die Fläche entspricht dem Betrag. Gestiegen: das Bild in der Größe von damals, der blaue Rand ist
/// dazugekommen. Gefallen: das Bild in der Größe von heute, die gepunktete Linie zeigt, wie groß es war.
struct GrowthCard: View {
    let photo: Data?
    let name: String
    let now: Double
    let before: Double
    /// Breite des größeren der beiden Beträge.
    let width: CGFloat

    /// Breite des kleineren Betrags im Verhältnis zum größeren. Nie unter 0,4, sonst wäre die Karte nicht mehr zu erkennen.
    static func share(now: Double, before: Double) -> CGFloat {
        let high = max(now, before), low = max(min(now, before), 0)
        guard high > 0 else { return 1 }
        return max(CGFloat((low / high).squareRoot()), 0.4)
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: max(width * 0.05, 2), style: .continuous)
        ZStack(alignment: .bottomLeading) {
            if now >= before {
                shape.fill(KWStyle.ac)
            } else {
                shape.strokeBorder(KWStyle.mute, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [0.5, 4]))
            }
            CardThumb(data: photo, name: name, width: width * Self.share(now: now, before: before))
        }
        .frame(width: width, height: width / cardAspect)
        .accessibilityHidden(true)
    }
}

/// Die Verlaufslinie über die volle Breite: jeder Monat steht mittig unter seinem Punkt. Beträge stehen nicht daran: Die Linie zählt weniger Stücke als die Summe darüber.
struct HistoryLine: View {
    let points: [Valuation.MonthValue]
    let isLarge: Bool

    /// Platz links und rechts, damit auch der erste und letzte Monatsname mittig unter seinem Punkt passt.
    static let inset: CGFloat = 16
    private static let plotTop: CGFloat = 7, plotHeight: CGFloat = 44, height: CGFloat = 80

    var body: some View {
        GeometryReader { proxy in
            let spots = Self.spots(points, width: proxy.size.width)
            ZStack(alignment: .topLeading) {
                if let last = spots.last, spots.count > 1 {
                    Path { path in path.addLines(spots) }
                        .stroke(KWStyle.ac, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                    Circle().fill(KWStyle.ac).frame(width: 10, height: 10).position(last)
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

    private func months(_ spots: [CGPoint]) -> some View {
        let named = Set(ValueHistoryChart.axisDates(points.map(\.date), isLarge: isLarge))
        return ForEach(Array(points.enumerated()), id: \.element.id) { index, point in
            if named.contains(point.date), spots.indices.contains(index) {
                let isLast = index == points.count - 1
                Text(ValueHistoryChart.monthShort(point.date))
                    .font(.system(size: isLarge ? 17 : 13, weight: isLast ? .semibold : .regular))
                    .foregroundStyle(isLast ? KWStyle.fg : KWStyle.mute)
                    .fixedSize()
                    .position(x: spots[index].x, y: Self.height - 11)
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

import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Preis einer Karte mit sichtbarer Herkunft (Gutachten Kartenwert 1, Nr. 1, 2 und 6; Messlatte Nr. 37 und 38):
/// Marktpreis mit Quelle, Stand und Beleg; eigene Angabe mit Datum; Schätzung nur als Spanne mit „etwa“;
/// wertvolle Karte ohne Beleg ohne Zahl, dafür verkaufte Artikel; unsichere Erkennung bleibt offen.
/// Blindtest Claude Runde 3: Zahl 44 pt leicht gleich oben, darunter ein Urteil-Satz, bei Schätzungen genau ein grauer
/// Hinweis mit (i) für die Einzelheiten, kein Wertband mehr, „Echte Verkäufe ansehen“ als Textlink.
struct PriceBlock: View {
    let basis: Valuation.PriceBasis
    let analysis: CardAnalysis
    var quantity = 1
    var isLoading = false
    var supportsLive = false
    var onRefresh: (() -> Void)?
    /// Zustand in drei Zellen (Ecken, Kanten, Fläche) unten im Etikett.
    var showsConditionCells = false
    /// Urteil für Laien als ein Satz unter der Zahl; `nil` = keiner.
    var tier: Valuation.Tier?

    private var currency: String { analysis.price.normalized.currency }

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    BasisLabel(basis: basis)
                    if isLoading {
                        ProgressView()
                    } else if supportsLive, basis != .open, let onRefresh {
                        Button(action: onRefresh) {
                            Image(systemName: "arrow.clockwise").font(.subheadline.weight(.bold)).foregroundStyle(KWStyle.fg)
                        }
                        .accessibilityLabel(T("live.refresh"))
                    }
                }
                content
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            if showsConditionCells {
                ConditionCells(condition: analysis.condition)
            }
        }
        .kwCard()
    }

    @ViewBuilder
    private var content: some View {
        switch basis {
        case .market(let unit, let quote):
            bigValue(valueText(unit, currency: currency))
            verdictLine
            if quantity > 1 { totalLine(unit) }
            Text(T("price.market.detail", Money.format(quote.trend, currency: quote.currency, cents: quote.trend < 10), analysis.condition.short))
                .font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
            // Quelle und Abrufzeit antippbar (abstimmung.md Nr. 6): öffnet den Beleg.
            if let link = quote.link {
                Link(destination: link) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        SourceNote(.verified, source: quote.source, asOf: quote.fetchedAt)
                        Image(systemName: "arrow.up.right.square").font(.caption).foregroundStyle(KWStyle.mute)
                    }
                }
                .accessibilityLabel(T("live.proof", quote.source))
            } else {
                SourceNote(.verified, source: quote.source, asOf: quote.fetchedAt)
            }
            if let caveat = Valuation.liveCaveat(for: analysis.card) {
                Label(caveat, systemImage: "info.circle")
                    .font(KWStyle.body(12, relativeTo: .caption)).foregroundStyle(KWStyle.warn)
                    .fixedSize(horizontal: false, vertical: true)
            }
            soldLink
        case .own(let unit, let date):
            bigValue(valueText(unit, currency: currency))
            verdictLine
            if quantity > 1 { totalLine(unit) }
            Text(T("price.own.detail", date.formatted(date: .abbreviated, time: .omitted)))
                .font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
            soldLink
        case .estimate(let low, let high):
            // Nur die Spanne, ohne „etwa“ davor (Blindtest Claude Runde 4 Nr. 4); „geschätzt“ sagt der Hinweis darunter.
            bigValue(Valuation.rangeText(low, high, currency: currency))
            verdictLine
            // Genau ein Hinweis (Blindtest Claude Runde 3 Nr. 1): „KI-Schätzung aus dem Foto (i)“; aufgeklappt stehen
            // Herkunft der Spanne, „ohne Gewähr“ und was der Link zu echten Verkäufen tut.
            KWCaveat(text: T("caveat.estimate"), details: [
                supportsLive ? T("price.estimate.noMarket") : T("price.estimate.detail"),
                T("price.source.estimateInfo"),
                T("result.disclaimer"),
                T("sold.footnote")
            ])
            soldLink
        case .unverified:
            Text(T("price.unverified.title"))
                .font(KWStyle.head(22, relativeTo: .title2))
                .fixedSize(horizontal: false, vertical: true)
            verdictLine
            Text(unverifiedText)
                .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
            soldLink
        case .open:
            // „Noch offen“ klein (17 pt halbfett, Text 15 pt): die Karte bleibt flach (Blindtest 2 Nr. 4 und 6).
            Text(T("price.open.title"))
                .font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
                .fixedSize(horizontal: false, vertical: true)
            Text(T("price.open.detail"))
                .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private var verdictLine: some View {
        if let tier {
            VerdictLine(tier: tier, sentence: tier.tip, presumed: !basis.isProven)
        }
    }

    /// „Echte Verkäufe ansehen“ als Textlink in der Preiskarte (nicht bei offener Erkennung).
    @ViewBuilder
    private var soldLink: some View {
        if let url = Valuation.soldItemsURL(analysis) {
            SoldItemsButton(url: url)
        }
    }

    private var unverifiedText: String {
        let estimate = analysis.price.normalized
        guard estimate.high > 0 else { return T("price.unverified.noHint") }
        return T("price.unverified.detail", Valuation.rangeText(estimate.low, estimate.high, currency: currency))
    }

    private func bigValue(_ text: String) -> some View {
        Text(text)
            .font(KWStyle.head(44, relativeTo: .largeTitle))
            .foregroundStyle(KWStyle.fg)
            .monospacedDigit()
            .minimumScaleFactor(0.5)
            .lineLimit(1)
    }

    private func totalLine(_ unit: Double) -> some View {
        Text(T("detail.total.line", quantity, valueText(unit * Double(quantity), currency: currency)))
            .font(KWStyle.body(14, weight: .bold, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
    }
}

/// Zustand als drei luftige Kacheln unter dem Wert (Blindtest Claude Runde 5 Nr. 8 statt Haarlinien-Raster): je Kachel
/// klein „Ecken“, darunter das Wort („sehr gut“), auf neutraler Fläche mit Abstand (nach Foto).
struct ConditionCells: View {
    let condition: CardCondition

    var body: some View {
        let cells: [(String, Int)] = [(T("cond.corners"), condition.corners), (T("cond.edges"), condition.edges), (T("cond.surface.short"), condition.surface)]
        HStack(alignment: .top, spacing: 8) {
            ForEach(cells.indices, id: \.self) { index in
                VStack(alignment: .leading, spacing: 3) {
                    Text(cells[index].0)
                        .font(KWStyle.body(12, relativeTo: .caption))
                        .foregroundStyle(KWStyle.mute)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Text(Self.word(cells[index].1))
                        .font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline))
                        .foregroundStyle(KWStyle.fg)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background(KWStyle.soft, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("cond.cell", cells[index].0, Self.word(cells[index].1)))
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 20)
        .padding(.bottom, 20)
    }

    /// Teilnote 1…10 als Wort.
    static func word(_ value: Int) -> String {
        switch value {
        case 9...: return T("cond.word.1")
        case 7...8: return T("cond.word.2")
        case 5...6: return T("cond.word.3")
        default: return T("cond.word.4")
        }
    }
}

/// Herkunft des Preises als Etikett-Kleinschrift.
struct BasisLabel: View {
    let basis: Valuation.PriceBasis

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Image(systemName: symbol).font(.caption.weight(.bold)).foregroundStyle(tint)
            // Nur die Herkunft („Geschätzt“); „nach Foto · ohne Gewähr“ steht im einen Hinweis (Blindtest Claude Runde 3 Nr. 1).
            KWLabelHead(text: basis.kindTitle)
        }
        .accessibilityElement(children: .combine)
    }

    private var symbol: String {
        switch basis {
        case .market: return "checkmark.seal"
        case .own: return "person.crop.circle.badge.checkmark"
        case .estimate: return "camera.viewfinder"
        case .unverified: return "exclamationmark.magnifyingglass"
        case .open: return "questionmark.circle"
        }
    }

    private var tint: Color {
        switch basis {
        case .market, .own: return KWStyle.fg
        case .estimate, .unverified, .open: return KWStyle.mute
        }
    }
}

/// Kurzer Preis in Listen und Ordner-Fächern: belegt fett, geschätzt mit „etwa“, sonst ein Hinweis statt Zahl.
struct PriceTag: View {
    let basis: Valuation.PriceBasis
    let currency: String
    var quantity = 1
    var font: Font.TextStyle = .caption
    /// Wie weit der Preis schrumpfen darf, bevor er gekürzt wird; immer einzeilig (Blindtest Claude Runde 3 Nr. 6).
    var minimumScale: CGFloat = 0.7

    private var size: CGFloat {
        switch font {
        case .largeTitle, .title, .title2, .title3: return 20
        case .headline, .body, .callout, .subheadline: return 15
        default: return 12
        }
    }

    var body: some View {
        Text(text)
            // Einheitlich halbfett in einer Größe; Preise immer dunkel, Schätzungen mit „ca.“ davor (Blindtest Claude Runde 5 Nr. 5).
            .font(KWStyle.body(size, weight: .semibold, relativeTo: font))
            .monospacedDigit()
            .foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(minimumScale)
    }

    private var text: String {
        switch basis {
        case .unverified: return T("tag.unverified")
        case .open: return T("tag.open")
        // Schätzung mit kurzem „ca.“ statt grauer Farbe (Blindtest Claude Runde 5 Nr. 5).
        default: return Valuation.listPriceText(basis, currency: currency, quantity: quantity)
        }
    }

    private var color: Color {
        switch basis {
        case .market, .own, .estimate: return KWStyle.fg
        // „noch ohne Preis“ und „offen“ sind keine Preise: grau.
        case .unverified, .open: return KWStyle.mute
        }
    }
}

/// Unsichere Erkennung: erst bestätigen oder eine andere Ausgabe wählen, dann gibt es einen Wert (Gutachten Nr. 6).
struct IdentityConfirmCard: View {
    let analysis: CardAnalysis
    let onConfirm: () -> Void
    /// `nil`: Alternativen werden nicht angeboten.
    var onChoose: ((CardCandidate) -> Void)?
    var onFix: (() -> Void)?
    /// Dein Foto (Ergebnis direkt nach der Aufnahme); `nil` zeigt kein Bild (z. B. in der Karten-Ansicht mit eigenem Bild).
    var photo: UIImage? = nil

    /// Kernablauf B3, neu nach Blindtest Claude Runde 4 (Ausgabe Nr. 1–7): dein Foto mit
    /// dem Erkannten in Grau, dann Frage für Frage (`EditionPicker`). Kein Warnsatz, keine Schrittleiste, kein Preis je
    /// Zeile, solange die Ausgabe offen ist (Messlatte Nr. 37).
    var body: some View {
        // Ohne zweite Überschrift (Blindtest Claude Runde 5, Ausgabe Nr. 1): „Ausgabe prüfen“ steht in der Leiste, die Frage
        // selbst ist die große Überschrift; die Antworten stehen unten (Spacer im `EditionPicker`).
        VStack(alignment: .leading, spacing: 20) {
            if let photo {
                EditionPhoto(image: photo, caption: recognisedLine)
            }
            EditionPicker(options: options, onFix: onFix)
                .frame(maxHeight: .infinity, alignment: .top)
        }
        .foregroundStyle(KWStyle.fg)
        .frame(maxHeight: .infinity, alignment: .top)
    }

    private var recognisedLine: String {
        [analysis.card.name, [analysis.card.setName, analysis.card.number].filter { !$0.isEmpty }.joined(separator: " ")]
            .filter { !$0.isEmpty }.joined(separator: " · ")
    }

    /// Ausgaben: Titel = Name, darunter Set · Nummer · Jahr, „Erkennst du an:“ = Varianten-Text (z. B. „1st Edition, Holo“).
    private var options: [EditionOption] {
        let card = analysis.card
        var list = [EditionOption(
            id: 0,
            code: KWStyle.languageCode(card.language),
            title: card.name,
            detail: detail(set: card.setName, number: card.number, year: card.year),
            hint: [card.variant, card.rarity].filter { !$0.isEmpty }.joined(separator: " · "),
            action: onConfirm
        )]
        if let onChoose {
            let candidates = (analysis.alternatives ?? []).filter { !$0.label.isEmpty }.prefix(3)
            for (offset, candidate) in candidates.enumerated() {
                list.append(EditionOption(
                    id: offset + 1,
                    code: "",
                    title: candidate.name.isEmpty ? card.name : candidate.name,
                    detail: detail(set: candidate.setName, number: candidate.number, year: ""),
                    hint: candidate.variant,
                    action: { onChoose(candidate) }
                ))
            }
        }
        return list
    }

    private func detail(set: String, number: String, year: String) -> String {
        [set, number, year].filter { !$0.isEmpty }.joined(separator: " · ")
    }
}

/// Wertverlauf der Sammlung je Monat, nur aus Marktpreisen gleicher Herkunft (Gutachten Nr. 7).
/// Ohne zweiten Monat kein Diagramm, sondern ein ehrlicher Hinweis. Blindtest Claude Runde 5 Nr. 4: Das Diagramm sagt
/// ausdrücklich, welche Karten es zeigt („150 Karten mit Marktpreis · heute 1.120 €“), weil die große Summe darüber auch
/// geschätzte Karten enthält; Säulen ab 0; die Veränderung steht nur hier, wenn oben keine „Seit Kauf“-Zahl steht.
struct ValueHistoryCard: View {
    @Environment(\.theme) private var theme
    let cards: [CollectedCard]
    /// Veränderung der gleichen Karten als Kernzahl zeigen; aus, wenn oben schon „Seit Kauf“ steht (nur eine Veränderungszahl).
    var showsChange = true

    var body: some View {
        let points = Valuation.history(cards)
        let lastID = points.last?.id
        let domain = Self.yDomain(points.map(\.value))
        KWLabel {
            VStack(alignment: .leading, spacing: 12) {
                KWLabelHead(text: T("history.title"))
                if points.count >= 2 {
                    keyNumber(latest: points.last?.value ?? 0)
                    // Wert je Monat als Säule ab 0: vergangene Monate neutral grau, nur der aktuelle in Akzent, Breite 28 pt.
                    Chart(points) { point in
                        BarMark(
                            x: .value(T("history.month"), point.date, unit: .month),
                            y: .value(T("history.value"), point.value),
                            width: .fixed(28)
                        )
                        .foregroundStyle(point.id == lastID ? KWStyle.ac : KWStyle.barPast)
                        .cornerRadius(6)
                    }
                    .chartYScale(domain: domain)
                    .chartXAxis {
                        AxisMarks(values: .stride(by: .month)) { _ in
                            AxisValueLabel(format: .dateTime.month(.abbreviated))
                                .font(KWStyle.body(11, relativeTo: .caption2))
                                .foregroundStyle(KWStyle.axis)
                        }
                    }
                    .chartYAxis {
                        AxisMarks(values: .automatic(desiredCount: 3)) { value in
                            AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                                .foregroundStyle(KWStyle.grid)
                            AxisValueLabel {
                                Text(value.as(Double.self).map { Money.format($0) } ?? "")
                                    .font(KWStyle.body(11, relativeTo: .caption2))
                                    .foregroundStyle(KWStyle.axis)
                            }
                        }
                    }
                    .frame(height: 160)
                    .accessibilityLabel(T("history.a11y", points.count))
                    KWCaveat(text: T("binder.hero.how"), details: [T("history.note")])
                } else {
                    Label(T("history.notYet"), systemImage: "calendar.badge.clock")
                        .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    /// Über dem Diagramm: welche Karten es zeigt und ihr heutiger Wert („150 Karten mit Marktpreis · heute 1.120 €“), damit
    /// die Achse nicht der großen Summe zu widersprechen scheint; darüber, wenn gewünscht, die Veränderung der gleichen
    /// Karten (Zuwachs grün, Verlust grau) mit „seit …“.
    @ViewBuilder
    private func keyNumber(latest: Double) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            if showsChange, let change = Valuation.sameCardsChange(cards) {
                let amount = (change.change >= 0 ? "+" : "−") + Money.format(abs(change.change))
                Text(amount)
                    .font(KWStyle.headBold(22, relativeTo: .title2))
                    .foregroundStyle(change.change > 0 ? KWStyle.gain : KWStyle.mute)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text(T("history.sameSince", Self.monthLabel(change.since)))
                    .font(KWStyle.body(13, relativeTo: .footnote))
                    .foregroundStyle(KWStyle.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(T("history.basis", Valuation.historyCardCount(cards), Money.format(latest)))
                .font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline))
                .foregroundStyle(KWStyle.fg)
                .monospacedDigit()
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    /// Wertachse aus den Daten (Blindtest Claude Runde 5 Nr. 4): beginnt bei 0 (ehrlich, übertreibt nichts) und reicht 10 %
    /// über den größten Wert, damit jede Säule ganz hineinpasst.
    static func yDomain(_ values: [Double]) -> ClosedRange<Double> {
        let high = max(values.max() ?? 0, 0)
        let upper = max(high * 1.1, high + 1)
        return 0...upper
    }

    private static func monthLabel(_ month: String) -> String {
        Valuation.MonthValue(month: month, value: 0).date.formatted(.dateTime.month(.wide).year())
    }
}

/// Einzel-Inserat nach dem Muster von Wiederwert: Plattform wählen, Text aus bestätigten Angaben,
/// Preis nur aus einem belegten Preis, dann Foto und Text übergeben (Gutachten Nr. 8).
struct SingleListingSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    let card: CollectedCard

    @State private var platform = "cardmarket"
    @State private var priceText = ""

    private static let platforms = ["cardmarket", "ebay", "kleinanzeigen"]

    private var askingPrice: Double? {
        Double(priceText.replacingOccurrences(of: ",", with: ".")).flatMap { $0 > 0 ? $0 : nil }
    }

    private var listing: (title: String, text: String) { Valuation.singleListing(card, askingPrice: askingPrice) }

    private var images: [UIImage] {
        card.photo.flatMap { UIImage(data: $0) }.map { [$0] } ?? []
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 14) {
                        CardThumb(data: card.photo, game: card.gameKind, name: card.name, width: 64)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(listing.title).font(theme.font(.headline, weight: .bold)).fixedSize(horizontal: false, vertical: true)
                            if let analysis = card.analysis { GradeBadge(condition: analysis.condition) }
                        }
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text(T("listing.platform")).font(theme.font(.caption, weight: .bold)).foregroundStyle(.secondary)
                        Picker(T("listing.platform"), selection: $platform) {
                            ForEach(Self.platforms, id: \.self) { id in
                                Text(Marketplaces.find(id)?.name ?? id).tag(id)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    priceSection
                    VStack(alignment: .leading, spacing: 8) {
                        Text(T("listing.text")).font(theme.font(.caption, weight: .bold)).foregroundStyle(.secondary)
                        Text(listing.text)
                            .font(theme.font(.subheadline))
                            .textSelection(.enabled)
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .kwCard()
                    }
                    HandoverBar(text: listing.text, images: images, shareTitle: T("listing.share"))
                    if let sell = Marketplaces.find(platform)?.sellURL {
                        Button {
                            Handover.copy(listing.text)
                            openURL(sell)
                        } label: {
                            Label(T("listing.open", Marketplaces.find(platform)?.name ?? ""), systemImage: "arrow.up.right.square")
                        }
                        .buttonStyle(.secondary)
                    }
                }
                .padding(20)
            }
            .kwScreen()
            .navigationTitle(T("listing.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
            }
            .onAppear {
                if priceText.isEmpty, let suggested = Valuation.suggestedAskingPrice(card) {
                    priceText = suggested.formatted(.number.precision(.fractionLength(0...2)))
                }
            }
        }
    }

    @ViewBuilder
    private var priceSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(T("listing.price.label")).font(theme.font(.subheadline, weight: .semibold))
                Spacer()
                TextField(T("listing.price.placeholder"), text: $priceText)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 110)
                Text(Valuation.currency(of: card) == "EUR" ? "€" : Valuation.currency(of: card)).foregroundStyle(.secondary)
            }
            switch Valuation.basis(of: card) {
            case .market(_, let quote):
                Text(T("listing.price.fromMarket", quote.source)).font(theme.font(.caption)).foregroundStyle(.secondary)
            case .own:
                Text(T("listing.price.fromOwn")).font(theme.font(.caption)).foregroundStyle(.secondary)
            default:
                Text(T("listing.price.none")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                if let analysis = card.analysis, let url = Valuation.soldItemsURL(analysis) {
                    Link(destination: url) { Label(T("price.sold"), systemImage: "checkmark.seal") }
                        .font(theme.font(.subheadline, weight: .semibold))
                }
            }
        }
        .padding(14)
        .kwCard()
    }
}

/// Verkaufsorte ohne geschätzte Zahlen: für belegte Preise (die Schätzung würde ihnen widersprechen)
/// und für Karten ohne Beleg (dort zeigen wir keine Zahl). Je Ort ein Link zur Suche.
struct MarketLinks: View {
    @Environment(\.theme) private var theme
    let analysis: CardAnalysis

    private static let order = ["cardmarket", "ebay", "kleinanzeigen"]

    var body: some View {
        VStack(spacing: 8) {
            ForEach(Self.order, id: \.self) { id in
                if let market = Marketplaces.find(id), let url = market.searchURL(for: analysis.bestSearchQuery) {
                    Link(destination: url) {
                        HStack(spacing: 12) {
                            Image(systemName: market.systemImage)
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(KWStyle.fg)
                                .frame(width: 30, height: 30)
                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 6) {
                                    Text(market.name).font(theme.font(.subheadline, weight: .semibold))
                                    if id == analysis.bestMarket {
                                        Text(T("market.recommended"))
                                            .font(theme.font(.caption2, weight: .bold))
                                            .foregroundStyle(KWStyle.onAc)
                                            .padding(.horizontal, 6).padding(.vertical, 2)
                                            .background(KWStyle.ac, in: RoundedRectangle(cornerRadius: KWStyle.radius, style: .continuous))
                                    }
                                }
                                Text(T(id == "ebay" ? "market.link.sold" : "market.link.search"))
                                    .font(theme.font(.caption)).foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 0)
                            Image(systemName: "arrow.up.right.square").foregroundStyle(.secondary)
                        }
                        .padding(12)
                        .kwCard()
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

/// Sammel-Inserat für den Kleinkram: Text plus die eigenen Fotos der Karten (höchstens zehn), zum Teilen oder Sichern.
struct BundleListingSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let cards: [CollectedCard]

    private var chosen: [CollectedCard] { Valuation.bundleCards(cards) }
    private var text: String { Valuation.bundleListing(cards) }
    private var images: [UIImage] { chosen.compactMap { $0.photo.flatMap(UIImage.init(data:)) }.prefix(10).map { $0 } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if !images.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(Array(chosen.filter { $0.photo != nil }.prefix(10))) { card in
                                    CardThumb(data: card.photo, game: card.gameKind, name: card.name, width: 64)
                                }
                            }
                        }
                        Text(T("bundle.photos", images.count)).font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                    Text(text)
                        .font(theme.font(.subheadline))
                        .textSelection(.enabled)
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .kwCard()
                    HandoverBar(text: text, images: images, shareTitle: T("listing.share"))
                }
                .padding(20)
            }
            .kwScreen()
            .navigationTitle(T("bundle.share"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
            }
        }
    }
}

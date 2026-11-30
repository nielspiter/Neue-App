import SwiftUI
import PhotoCore

/// Bereich „Angebot prüfen“: Foto oder Bildschirmfoto eines fremden Angebots, verlangten Preis eintippen,
/// Urteil mit Gegenangebot und Spielraum beim Weiterverkauf (Vorlagen: Flippr, Kaufradar-Konzept).
struct BargainView: View {
    @Environment(\.theme) private var theme
    @State private var history: [BargainCheck] = Selling.loadBargains()
    let onCheck: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 14) {
                        Image(systemName: "magnifyingglass.circle.fill")
                            .font(.system(size: 40)).foregroundStyle(theme.accent)
                        Text(T("bargain.hero.body")).font(theme.font(.body))
                            .fixedSize(horizontal: false, vertical: true)
                        Button(action: onCheck) {
                            Label(T("bargain.scan"), systemImage: "photo.on.rectangle.angled")
                        }
                        .buttonStyle(.primary)
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardSurface()

                    if history.isEmpty {
                        Card {
                            VStack(alignment: .leading, spacing: 12) {
                                Text(T("bargain.how")).font(theme.font(.subheadline, weight: .bold)).foregroundStyle(.secondary)
                                ForEach(1...3, id: \.self) { step in
                                    HStack(alignment: .top, spacing: 12) {
                                        Text("\(step)")
                                            .font(theme.font(.subheadline, weight: .bold)).foregroundStyle(theme.onAccent)
                                            .frame(width: 26, height: 26)
                                            .background(theme.accent, in: Circle())
                                        Text(T("bargain.how.\(step)")).font(theme.font(.subheadline))
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                }
                            }
                        }
                    }
                    if !history.isEmpty {
                        Text(T("bargain.history")).font(theme.font(.subheadline, weight: .bold)).foregroundStyle(.secondary)
                        ForEach(history) { check in
                            Card(padding: 12) {
                                HStack(spacing: 12) {
                                    // Urteil nur, wenn ein Vergleichspreis aus verkauften Artikeln eingetragen war.
                                    // Ruhig und einfarbig (Design-Prüfung Punkt 7): das Urteil steht als Wort in der Zeile.
                                    Image(systemName: historyVerdict(check) == nil ? "tag" : "scalemass")
                                        .font(.body).foregroundStyle(theme.accent).frame(width: 26)
                                        .accessibilityHidden(true)
                                    VStack(alignment: .leading, spacing: 3) {
                                        // Nichts mit „…“ abschneiden (Punkt 8): kurze Zeile, notfalls zweizeilig.
                                        Text(check.title).font(theme.font(.headline, weight: .semibold)).lineLimit(2)
                                        Text(historyLine(check))
                                            .font(theme.font(.caption)).foregroundStyle(.secondary)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                    Spacer(minLength: 0)
                                    if check.offer > 0 {
                                        // Ohne Vergleichspreis ist es nur eine Faustregel (Punkt 10): grau statt schwarz.
                                        let hasVerdict = historyVerdict(check) != nil
                                        VStack(alignment: .trailing, spacing: 2) {
                                            Text(Money.format(check.offer, currency: check.estimate.currency))
                                                .font(theme.font(.subheadline, weight: .semibold)).monospacedDigit()
                                                .foregroundStyle(hasVerdict ? AnyShapeStyle(.primary) : AnyShapeStyle(.secondary))
                                            Text(T(hasVerdict ? "bargain.offer.short" : "bargain.rule.short"))
                                                .font(theme.font(.caption2)).foregroundStyle(.secondary)
                                        }
                                        .fixedSize(horizontal: true, vertical: false)
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.bargain"))
            .onAppear { history = Selling.loadBargains() }
        }
    }

    /// Ältere Prüfungen ohne Vergleichspreis zeigen kein Urteil mehr (auch wenn damals eins gespeichert wurde).
    private func historyVerdict(_ check: BargainCheck) -> BargainVerdict? {
        check.comparison == nil ? nil : check.verdict
    }

    private func historyLine(_ check: BargainCheck) -> String {
        // Kurz: Urteil als Wort, verlangter Preis, Tag (ohne Jahr). Der Vergleichspreis steckt schon im Urteil.
        let date = check.date.formatted(.dateTime.day().month(.abbreviated))
        let asking = Money.format(check.asking, currency: check.estimate.currency)
        if let verdict = historyVerdict(check) {
            return "\(verdict.title) · \(asking) · \(date)"
        }
        return "\(asking) · \(T("bargain.history.noCompare")) · \(date)"
    }
}

/// Ergebnis einer Angebots-Prüfung.
struct BargainResultView: View {
    @Environment(\.theme) private var theme
    let image: UIImage
    let analysis: ResaleAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    let onDone: () -> Void

    @State private var askingText = ""
    @State private var comparisonText = ""
    @State private var saved = false
    @State private var copiedQuestion: String?
    @FocusState private var focused: Bool

    private var estimate: PriceEstimate { analysis.price.normalized }
    private var asking: Double? { Selling.parsePrice(askingText) }
    private var comparison: Double? { Selling.parsePrice(comparisonText) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(alignment: .top, spacing: 16) {
                        Image(uiImage: image).resizable().scaledToFill()
                            .frame(width: 88, height: 112)
                            .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                        VStack(alignment: .leading, spacing: 6) {
                            Text(analysis.item.title).font(theme.heading(.title3)).fixedSize(horizontal: false, vertical: true)
                            Text(analysis.condition.title).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                            Text(T("bargain.value", EstimateRange.text(low: estimate.low, high: estimate.high, format: { Money.format($0, currency: estimate.currency) })))
                                .font(theme.font(.subheadline, weight: .semibold))
                        }
                    }
                    if analysis.needsAuthenticityCheck || Selling.isOftenFaked(brand: analysis.item.brand, title: analysis.item.title) {
                        FakeChecklist()
                    }
                    Card {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(T("bargain.asking")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                            HStack {
                                TextField(T("bargain.asking.placeholder"), text: $askingText)
                                    .keyboardType(.decimalPad)
                                    .font(.system(size: 28, weight: .semibold, design: theme.fontDesign))
                                    .focused($focused)
                                Text(Locale.current.currencySymbol ?? "€").font(.title2).foregroundStyle(.secondary)
                            }
                        }
                    }
                    // Vergleichspreis: verkaufte Artikel ansehen und eintragen. Erst damit gibt es ein Urteil.
                    Card {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(T("bargain.compare")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                            if let url = Marketplaces.ebay.searchURL(for: Selling.soldSearchQuery(analysis)) {
                                Link(destination: url) {
                                    Label(T("result.soldProof"), systemImage: "checkmark.seal")
                                        .font(theme.font(.subheadline, weight: .semibold))
                                }
                                .tint(theme.accent)
                            }
                            HStack {
                                TextField(T("bargain.compare.placeholder"), text: $comparisonText)
                                    .keyboardType(.decimalPad)
                                    .font(.system(size: 22, weight: .semibold, design: theme.fontDesign))
                                    .focused($focused)
                                Text(Locale.current.currencySymbol ?? "€").font(.title3).foregroundStyle(.secondary)
                            }
                            Text(T("bargain.compare.hint")).font(theme.font(.caption)).foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    if let asking {
                        BargainCard(asking: asking, comparison: comparison, currency: estimate.currency)
                    }
                    if !analysis.condition.flaws.isEmpty {
                        Card {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(T("bargain.ask.seller")).font(theme.font(.subheadline, weight: .semibold))
                                ForEach(analysis.condition.flaws, id: \.self) { flaw in
                                    // Kopierbare Frage an den Verkäufer, zum Einfügen in den Chat der Plattform.
                                    Button {
                                        UIPasteboard.general.string = T("bargain.ask.prefix", flaw)
                                        Haptics.tick()
                                        copiedQuestion = flaw
                                    } label: {
                                        HStack(alignment: .top) {
                                            Label(T("bargain.ask.prefix", flaw), systemImage: "questionmark.bubble").font(theme.font(.footnote))
                                                .multilineTextAlignment(.leading)
                                                .fixedSize(horizontal: false, vertical: true)
                                            Spacer(minLength: 4)
                                            Image(systemName: copiedQuestion == flaw ? "checkmark" : "doc.on.doc").font(.footnote)
                                                .foregroundStyle(theme.accent)
                                        }
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityHint(T("bargain.ask.copy"))
                                }
                            }
                        }
                    }
                    if isDemo { DemoPill() }
                    Text(T("bargain.disclaimer")).font(theme.font(.caption)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("bargain.result.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Titel mittig, nicht eng neben „Schließen“ (Design-Prüfung Punkt 10).
                ToolbarItem(placement: .principal) {
                    Text(T("bargain.result.title")).font(theme.font(.headline, weight: .semibold))
                }
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close"), action: onDone) }
                ToolbarItem(placement: .keyboard) { Button(T("common.done")) { focused = false } }
            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 8) {
                    Button {
                        save()
                        onDone()
                    } label: {
                        Label(T("bargain.save"), systemImage: "checkmark").lineLimit(1).minimumScaleFactor(0.8)
                    }
                    .buttonStyle(.primary)
                    .disabled(asking == nil)
                    Button(T("bargain.next"), action: { save(); onRetake() })
                        .lineLimit(1).minimumScaleFactor(0.8)
                        .font(theme.font(.subheadline, weight: .semibold))
                        .tint(theme.accent)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                // Deckend mit feiner Trennlinie, wie im Ergebnis (Design-Prüfung Punkt 2).
                .background(Color(uiColor: .systemBackground).ignoresSafeArea(edges: .bottom))
                .overlay(alignment: .top) { Divider() }
            }
            .onAppear {
                let shotAsking = UserDefaults.standard.double(forKey: "shotAsking")
                if shotAsking > 0, askingText.isEmpty { askingText = shotAsking.formatted(.number.precision(.fractionLength(0))) }
                let shotCompare = UserDefaults.standard.double(forKey: "shotCompare")
                if shotCompare > 0, comparisonText.isEmpty { comparisonText = shotCompare.formatted(.number.precision(.fractionLength(0))) }
                if let seen = analysis.askingPriceSeen, seen > 0, askingText.isEmpty {
                    askingText = seen.formatted(.number.precision(.fractionLength(0...2)))
                }
            }
        }
    }

    private func save() {
        guard !saved, let asking else { return }
        saved = true
        Selling.saveBargain(BargainCheck(
            title: analysis.item.title, asking: asking, estimate: estimate,
            verdict: Selling.bargainVerdict(asking: asking, comparison: comparison),
            offer: Selling.counterOffer(asking: asking, comparison: comparison), date: .now, comparison: comparison
        ))
    }
}

struct BargainCard: View {
    @Environment(\.theme) private var theme
    let asking: Double
    /// Vergleichspreis aus verkauften Artikeln; ohne ihn nur Rechnung, kein Urteil.
    let comparison: Double?
    let currency: String

    static func tint(_ verdict: BargainVerdict, accent: Color) -> Color {
        switch verdict {
        case .great: return .green
        case .fair: return accent
        case .pricey: return .openText
        case .tooHigh: return .red
        }
    }

    var body: some View {
        let offer = Selling.counterOffer(asking: asking, comparison: comparison)
        Card {
            VStack(alignment: .leading, spacing: 12) {
                if let comparison, let verdict = Selling.bargainVerdict(asking: asking, comparison: comparison) {
                    Label(Selling.bargainDelta(asking: asking, comparison: comparison, currency: currency), systemImage: verdict.systemImage)
                        .font(theme.heading(.title3))
                        .foregroundStyle(Self.tint(verdict, accent: theme.accent))
                        .fixedSize(horizontal: false, vertical: true)
                    Divider()
                    row(T("bargain.offer"), Money.format(offer, currency: currency))
                    if let margin = Selling.resaleMargin(asking: asking, comparison: comparison) {
                        row(T("bargain.margin"), (margin >= 0 ? "+" : "−") + Money.format(abs(margin), currency: currency))
                        Text(T("bargain.margin.explain", Money.format(comparison, currency: currency), Money.format(asking, currency: currency)))
                            .font(theme.font(.footnote)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } else {
                    Label(T("bargain.noVerdict"), systemImage: "scalemass")
                        .font(theme.font(.subheadline, weight: .semibold))
                        .fixedSize(horizontal: false, vertical: true)
                    Divider()
                    // Ohne Vergleichspreis kein Urteil, also auch keine Zahl in Schwarz: nur eine graue Faustregel (Punkt 10).
                    HStack(alignment: .firstTextBaseline) {
                        Text(T("bargain.rule")).font(theme.font(.subheadline))
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 8)
                        Text(T("result.orientation.range", Money.format(offer, currency: currency)))
                            .font(theme.font(.subheadline, weight: .semibold)).monospacedDigit()
                    }
                    .foregroundStyle(.secondary)
                    Text(T("bargain.offer.calc", Money.format(asking, currency: currency)))
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(theme.font(.subheadline))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            Text(value).font(theme.font(.headline, weight: .semibold)).monospacedDigit()
        }
    }
}

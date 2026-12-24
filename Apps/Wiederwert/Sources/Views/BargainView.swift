import SwiftUI
import PhotoCore

/// Bereich „Angebot prüfen“: Foto oder Bildschirmfoto eines fremden Angebots, verlangten Preis eintippen,
/// Urteil mit Gegenangebot und Spielraum beim Weiterverkauf (Vorlagen: Flippr, Kaufradar-Konzept).
struct BargainView: View {
    @Environment(\.theme) private var theme
    @State private var history: [BargainCheck] = Selling.loadBargains()
    let onCheck: () -> Void
    private var look: BargainLook { BargainLook.make(newSurface: NewSurface.isOn) }

    var body: some View {
        NavigationStack {
            Group {
                if NewSurface.isOn { ShowcaseBargains(history: history, onCheck: onCheck) } else { oldPage }
            }
            .navigationTitle(T("tab.bargain"))
            .backHome()
            .onAppear { history = Selling.loadBargains() }
        }
    }

    private var oldPage: some View {
            ScrollView {
                VStack(alignment: .leading, spacing: look.spacing) {
                    BargainBox(padding: 16) {
                    VStack(alignment: .leading, spacing: 12) {
                        Image(systemName: "magnifyingglass.circle.fill")
                            .font(NewSurface.isOn ? .largeTitle : .system(size: 40)).foregroundStyle(Color.quietText)
                            // WW-0104: Schmuck, VoiceOver liest nicht „Lupe“ vor; wächst mit der Schrift.
                            .accessibilityHidden(true)
                        Text(T("bargain.hero.body")).font(theme.font(.body))
                            .fixedSize(horizontal: false, vertical: true)
                        // Leitfaden Fragen 2 und 14: Die eine Akzent-Taste dieser Ansicht ist die Kamera in der Menüleiste.
                        // Dieser Weg ist deshalb eine ruhige Zeile.
                        Button(action: onCheck) {
                            QuietRowLabel(title: T("bargain.scan"), systemImage: "photo.on.rectangle.angled")
                        }
                        .buttonStyle(.plain)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    if history.isEmpty {
                        BargainBox(padding: 16) {
                            VStack(alignment: .leading, spacing: 12) {
                                Text(T("bargain.how")).font(theme.font(.body, weight: .semibold)).foregroundStyle(Color.quietText)
                                ForEach(1...3, id: \.self) { step in
                                    HStack(alignment: .top, spacing: 12) {
                                        Text("\(step)")
                                            .font(theme.font(.body, weight: .semibold)).foregroundStyle(.primary)
                                            .frame(width: 28, height: 28)
                                            .background(Color(uiColor: .tertiarySystemFill), in: Circle())
                                        Text(T("bargain.how.\(step)")).font(theme.font(.body))
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                }
                            }
                        }
                    }
                    if !history.isEmpty {
                        Text(T("bargain.history")).font(theme.font(.body, weight: .semibold)).foregroundStyle(Color.quietText)
                        ForEach(history) { check in
                            // Zwei feste Zeilen je Eintrag (Astra 4, Nr. 7): oben Teil und verlangter Preis, darunter der Abstand
                            // zum eigenen Vergleich oder „Kein Vergleich hinterlegt“. Ein Verhandlungsvorschlag steht nur im Detail.
                            NavigationLink {
                                BargainCheckDetail(check: check)
                            } label: {
                                BargainBox(padding: 12) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                                            Text(check.title).font(theme.font(.body, weight: .semibold)).lineLimit(2)
                                                .multilineTextAlignment(.leading)
                                            Spacer(minLength: 8)
                                            Text(Money.format(check.asking, currency: check.estimate.currency))
                                                .bargainFigure(theme)
                                                .fixedSize(horizontal: true, vertical: false)
                                        }
                                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                                            Text(BargainHistory.line(check))
                                                .font(theme.font(.body))
                                                .foregroundStyle(check.comparison == nil ? AnyShapeStyle(.secondary) : AnyShapeStyle(.primary))
                                                .fixedSize(horizontal: false, vertical: true)
                                            Spacer(minLength: 8)
                                            Text(check.date.formatted(.dateTime.day().month(.abbreviated)))
                                                .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                                                .fixedSize(horizontal: true, vertical: false)
                                        }
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                .accessibilityElement(children: .combine)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, look.sideMargin)
                .padding(.bottom, 24)
            }
            .bargainScreen()
    }
}

/// Verlaufstexte für „Angebot prüfen“ (außerhalb der Ansicht, damit Tests sie ohne Hauptthread prüfen können).
enum BargainHistory {
    /// Zweite Zeile im Verlauf: Abstand zum eigenen Vergleich („7 € über deinem Vergleich“) oder „Kein Vergleich hinterlegt“.
    /// Ältere Prüfungen ohne Vergleichspreis zeigen kein Urteil, auch wenn damals eins gespeichert wurde.
    static func line(_ check: BargainCheck) -> String {
        guard let comparison = check.comparison, comparison > 0 else { return T("bargain.history.noCompare") }
        let diff = check.asking - comparison
        if abs(diff) < 0.5 { return T("bargain.history.same") }
        return T(diff > 0 ? "bargain.history.above" : "bargain.history.below",
                 Money.format(abs(diff), currency: check.estimate.currency))
    }
}

/// Detail einer gemerkten Prüfung: verlangter Preis, eigener Vergleich und erst hier die Rechnung fürs Gegenangebot.
struct BargainCheckDetail: View {
    @Environment(\.theme) private var theme
    private var look: BargainLook { BargainLook.make(newSurface: NewSurface.isOn) }
    let check: BargainCheck

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: look.spacing) {
                Text(check.title).font(theme.font(.body, weight: .semibold)).fixedSize(horizontal: false, vertical: true)
                BargainBox(padding: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        row(T("bargain.asking"), Money.format(check.asking, currency: check.estimate.currency))
                        Divider()
                        if let comparison = check.comparison, comparison > 0 {
                            row(T("bargain.compare.own"), Money.format(comparison, currency: check.estimate.currency))
                        } else {
                            Text(T("bargain.history.noCompare")).font(theme.font(.body)).foregroundStyle(Color.quietText)
                        }
                    }
                }
                BargainCard(asking: check.asking, comparison: check.comparison, currency: check.estimate.currency)
                Text(check.date.formatted(date: .long, time: .omitted))
                    .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
            }
            .padding(.horizontal, look.sideMargin)
            .padding(.bottom, 24)
        }
        .bargainScreen()
        .navigationTitle(T("bargain.result.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(theme.font(.body)).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            Text(value).bargainFigure(theme)
        }
    }
}

/// Ergebnis einer Angebots-Prüfung.
struct BargainResultView: View {
    @Environment(\.theme) private var theme
    private var look: BargainLook { BargainLook.make(newSurface: NewSurface.isOn) }
    let image: UIImage
    let analysis: ResaleAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    let onDone: () -> Void

    @State private var askingText = ""
    @State private var comparisonText = ""
    @State private var saved = false
    @State private var copiedQuestion: String?
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @FocusState private var focused: Bool

    private var estimate: PriceEstimate { analysis.price.normalized }
    private var asking: Double? { Selling.parsePrice(askingText) }
    private var comparison: Double? { Selling.parsePrice(comparisonText) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: look.spacing) {
                    HStack(alignment: .top, spacing: 16) {
                        Image(uiImage: image).resizable().scaledToFill()
                            .frame(width: 88, height: 88 * ItemPhoto.aspect)
                            .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 8) {
                            Text(Selling.safeTitle(analysis)).font(theme.font(.body, weight: .semibold)).fixedSize(horizontal: false, vertical: true)
                            Text(analysis.condition.title).font(theme.font(.body)).foregroundStyle(Color.quietText)
                            // Grobe Orientierung nur klein und nur mit eingeschaltetem Schalter (Astra 4, Nr. 7): sie ist kein Vergleich.
                            if showPrice {
                                Text(T("bargain.value", EstimateRange.text(low: estimate.low, high: estimate.high, format: { Money.format($0, currency: estimate.currency) })))
                                    .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    if analysis.needsAuthenticityCheck || Selling.isOftenFaked(brand: analysis.item.brand, title: analysis.item.title) {
                        FakeChecklist()
                    }
                    // Zwei Zahlen nebeneinander, darunter die Skala. Ohne Vergleichspreis bleibt sie grau: kein Urteil ohne Beleg.
                    BargainBox(padding: 16) {
                        VStack(alignment: .leading, spacing: 16) {
                            HStack(alignment: .top, spacing: 16) {
                                priceField(T("bargain.asking"), text: $askingText, hint: T("bargain.asking.placeholder"))
                                priceField(T("bargain.compare"), text: $comparisonText, hint: T("bargain.compare.placeholder"))
                            }
                            BargainScale(position: BargainScale.position(asking: asking, comparison: comparison))
                            // Vergleichspreis: verkaufte Artikel ansehen und eintragen. Erst damit gibt es ein Urteil.
                            if let url = Marketplaces.ebay.searchURL(for: Selling.soldSearchQuery(analysis)) {
                                Link(destination: url) {
                                    Label(T("result.soldProof"), systemImage: "checkmark.seal")
                                        .font(theme.font(.body, weight: .semibold))
                                        .tapTarget(alignment: .leading)
                                }
                                .tint(theme.link)
                            }
                            if comparison == nil {
                                Text(T("bargain.compare.hint")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    if let asking {
                        BargainCard(asking: asking, comparison: comparison, currency: estimate.currency)
                    }
                    if !analysis.condition.flaws.isEmpty {
                        BargainBox(padding: 16) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(T("bargain.ask.seller")).font(theme.font(.body, weight: .semibold))
                                ForEach(analysis.condition.flaws, id: \.self) { flaw in
                                    // Kopierbare Frage an den Verkäufer, zum Einfügen in den Chat der Plattform.
                                    Button {
                                        // W-12: Als eigener Text vermerkt, damit er nicht im nächsten Inseratsentwurf landet.
                                        HandoverClipboard.copy(T("bargain.ask.prefix", flaw), owner: "bargain")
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
                                                .accessibilityHidden(true)
                                        }
                                        .frame(minHeight: PremiumMetrics.tapTarget)
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityHint(T("bargain.ask.copy"))
                                }
                            }
                        }
                    }
                    if isDemo { DemoPill() }
                    Text((NewSurface.isOn ? T("bargain.disclaimer.new") : T("bargain.disclaimer"))).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, look.sideMargin)
                .padding(.bottom, 24)
            }
            .bargainScreen()
            .navigationTitle(T("bargain.result.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Titel mittig, nicht eng neben „Schließen“ (Design-Prüfung Punkt 10).
                ToolbarItem(placement: .principal) {
                    Text(T("bargain.result.title")).font(theme.font(.body, weight: .semibold))
                }
                ToolbarItem(placement: .cancellationAction) { Group { Button(T("common.close"), action: onDone) }.barInk() }
                ToolbarItem(placement: .keyboard) { Button(T("common.done")) { focused = false } }
            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 8) {
                    if NewSurface.isOn {
                        // Neue Oberfläche: gemeinsamer Hauptknopf (mindestens 44 pt hoch), wie bei Ergebnis und Stapel.
                        SurfacePrimaryButton {
                            save()
                            onDone()
                        } label: {
                            Label(T("bargain.save"), systemImage: "checkmark").lineLimit(2).minimumScaleFactor(0.8)
                        }
                        .disabled(asking == nil)
                        .opacity(asking == nil ? 0.5 : 1)
                    } else {
                        Button {
                            save()
                            onDone()
                        } label: {
                            Label(T("bargain.save"), systemImage: "checkmark").lineLimit(2).minimumScaleFactor(0.8)
                        }
                        .planPrimaryButton()
                        .disabled(asking == nil)
                    }
                    TextButton(T("bargain.next")) { save(); onRetake() }
                }
                .padding(.horizontal, look.sideMargin)
                .padding(.vertical, 12)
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

    /// Eine große Zahl mit Währung; der Platzhalter ist eine kurze „0“, damit nichts abgeschnitten wird.
    private func priceField(_ label: String, text: Binding<String>, hint: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(theme.font(.footnote, weight: .semibold)).foregroundStyle(Color.quietText)
                .fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                TextField(text: text, prompt: Text(verbatim: "0")) { Text(label) }
                    .keyboardType(.decimalPad)
                    .font(NewSurface.isOn ? .largeTitle.weight(.light) : .system(.largeTitle, design: .rounded, weight: .medium).monospacedDigit())
                    .minimumScaleFactor(0.5)
                    .focused($focused)
                    .accessibilityHint(hint)
                Text(Locale.current.currencySymbol ?? "€").font(.body).foregroundStyle(Color.quietText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func save() {
        guard !saved, let asking else { return }
        saved = true
        Selling.saveBargain(BargainCheck(
            title: Selling.safeTitle(analysis), asking: asking, estimate: estimate,
            verdict: Selling.bargainVerdict(asking: asking, comparison: comparison),
            offer: Selling.counterOffer(asking: asking, comparison: comparison), date: .now, comparison: comparison
        ))
    }
}

/// Skala von günstig bis teuer mit Zeiger; grau und ohne Zeiger, solange der Vergleichspreis fehlt.
struct BargainScale: View {
    @Environment(\.theme) private var theme
    /// 0 = halb so teuer wie der Vergleich oder günstiger, 0,5 = genau gleich, 1 = anderthalbmal so teuer oder mehr.
    let position: Double?

    static func position(asking: Double?, comparison: Double?) -> Double? {
        guard let asking, let comparison, asking > 0, comparison > 0 else { return nil }
        return min(1, max(0, asking / comparison - 0.5))
    }

    var body: some View {
        VStack(spacing: 6) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    HStack(spacing: 3) {
                        segment(.goodText)
                        segment(.cautionText)
                        segment(.badText)
                    }
                    .frame(height: 8)
                    .clipShape(Capsule())
                    if let position {
                        Capsule()
                            .fill(Color.primary)
                            .frame(width: 5, height: 24)
                            .offset(x: (geo.size.width - 5) * position)
                    }
                }
                .frame(maxHeight: .infinity)
            }
            .frame(height: 24)
            HStack {
                Text(T("bargain.scale.low"))
                Spacer(minLength: 8)
                Text(T("bargain.scale.high"))
            }
            .font(theme.font(.footnote))
            .foregroundStyle(Color.quietText)
        }
        // Das Urteil steht darunter in Worten; VoiceOver liest dieses.
        .accessibilityHidden(true)
    }

    private func segment(_ color: Color) -> some View {
        Rectangle().fill(position == nil ? BargainScale.empty : color.opacity(0.75))
    }

    /// Bis zur Eingabe neutral (#D9DEE6).
    private static let empty = SurfaceColor(light: 0xD9DEE6, dark: 0x3A3F4B).color
}

struct BargainCard: View {
    @Environment(\.theme) private var theme
    let asking: Double
    /// Vergleichspreis aus verkauften Artikeln; ohne ihn nur Rechnung, kein Urteil.
    let comparison: Double?
    let currency: String

    static func tint(_ verdict: BargainVerdict, accent: Color) -> Color {
        switch verdict {
        case .great: return .goodText
        case .fair: return NewSurface.isOn ? SurfaceStyle.current.primaryText.color : accent
        case .pricey: return .cautionText
        case .tooHigh: return .badText
        }
    }

    /// Ohne Vergleichspreis gibt es keinen Vorschlag, nur auf Wunsch ein Verhandlungsbeispiel (Astra 4, Nr. 7).
    @State private var showExample = false

    var body: some View {
        let offer = Selling.counterOffer(asking: asking, comparison: comparison)
        BargainBox(padding: 16) {
            if let comparison, let verdict = Selling.bargainVerdict(asking: asking, comparison: comparison) {
                VStack(alignment: .leading, spacing: 12) {
                    Label(Selling.bargainDelta(asking: asking, comparison: comparison, currency: currency), systemImage: verdict.systemImage)
                        .font(theme.font(.body, weight: .semibold))
                        .foregroundStyle(Self.tint(verdict, accent: theme.accent))
                        .fixedSize(horizontal: false, vertical: true)
                    Divider()
                    row(T("bargain.offer"), Money.format(offer, currency: currency))
                    if let margin = Selling.resaleMargin(asking: asking, comparison: comparison) {
                        row(T("bargain.margin"), (margin >= 0 ? "+" : "−") + Money.format(abs(margin), currency: currency))
                        Text(T("bargain.margin.explain", Money.format(comparison, currency: currency), Money.format(asking, currency: currency)))
                            .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .accessibilityElement(children: .combine)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    Label(T("bargain.noVerdict"), systemImage: "scalemass")
                        .font(theme.font(.body, weight: .semibold))
                        .fixedSize(horizontal: false, vertical: true)
                    Divider()
                    // Kein „Vorschlag“ und keine Zahl, die wie ein Urteil wirkt: die Rechnung steht nur aufgeklappt da.
                    DisclosureGroup(isExpanded: $showExample) {
                        Text(T("bargain.example.calc", Money.format(asking, currency: currency), Money.format(offer, currency: currency)))
                            .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.top, 8)
                    } label: {
                        Text(T("bargain.example")).font(theme.font(.body))
                            .foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(minHeight: PremiumMetrics.tapTarget, alignment: .leading)
                    }
                    .tint(NewSurface.isOn ? SurfaceStyle.current.secondaryText.color : theme.link)
                }
            }
        }
        .onAppear {
            // Nur für Belegbilder (`-shotBargainExample YES`): Verhandlungsbeispiel aufgeklappt zeigen.
            if UserDefaults.standard.bool(forKey: "shotBargainExample") { showExample = true }
        }
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(theme.font(.body))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            Text(value).bargainFigure(theme)
        }
    }
}

/// WW-0034: Maße der Ansicht „Angebot prüfen“. Alte Oberfläche: die bisherigen Werte (Abstand 16, Rand 16, keine eigenen
/// Radien); neue Oberfläche: Werte aus `SurfaceStyle` (wie Ergebnis und Stapel). Rein rechnend, damit Tests beide Zustände prüfen.
struct BargainLook: Equatable {
    var spacing: CGFloat
    var sideMargin: CGFloat
    /// nil = bisherige Karte aus dem Kern.
    var cardRadius: CGFloat?
    /// nil = bisheriger Hauptknopf aus dem Kern.
    var buttonHeight: CGFloat?
    /// Zahlen (Angebot, Gegenangebot, Spielraum) in der großen Zahlenschrift.
    var largeFigures: Bool

    static func make(newSurface: Bool, style: SurfaceStyle = .current) -> BargainLook {
        guard newSurface else {
            return BargainLook(spacing: 16, sideMargin: 16, cardRadius: nil, buttonHeight: nil, largeFigures: false)
        }
        return BargainLook(spacing: style.spacing.m, sideMargin: style.spacing.m, cardRadius: style.cardRadius,
                           buttonHeight: style.effectiveButtonHeight, largeFigures: true)
    }
}

/// Karte der Ansicht: alt der Kern-`Card`, neu `surfaceCard()` (Radius, Rand, Abstand aus `SurfaceStyle`).
private struct BargainBox<Content: View>: View {
    let padding: CGFloat
    @ViewBuilder let content: () -> Content

    var body: some View {
        if NewSurface.isOn {
            // „Schaufenster“: kein grauer Kasten, eine feine Linie trennt die Abschnitte.
            VStack(alignment: .leading, spacing: 16) {
                content().frame(maxWidth: .infinity, alignment: .leading)
                RowLine()
            }
        } else {
            Card(padding: padding, content: content)
        }
    }
}

private extension View {
    /// Alt: Hintergrund des Kerns. Neu: Grund der neuen Oberfläche.
    @ViewBuilder func bargainScreen() -> some View {
        if NewSurface.isOn {
            background(SurfaceStyle.current.background.color.ignoresSafeArea())
        } else {
            screenBackground()
        }
    }

    /// Wichtige Zahl: alt Fließtext fett, neu große Zahlenschrift.
    @ViewBuilder func bargainFigure(_ theme: Theme) -> some View {
        if NewSurface.isOn {
            font(.title2).monospacedDigit()
        } else {
            font(theme.font(.body, weight: .semibold)).monospacedDigit()
        }
    }
}

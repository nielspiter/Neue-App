import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: Urteil zum Preis, Verhandlungs-Satz, Wiederverkaufs-Spielraum, Prüfliste.
struct CheckResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges

    let image: UIImage
    let analysis: BargainAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    /// Schließen; `true`, wenn der Fund gespeichert wurde.
    let onDone: (Bool) -> Void

    @State private var askingText: String
    @State private var tone: Tone = .friendly
    @State private var grade: String
    @State private var savedFind: Find?
    @State private var showDetail = false
    @State private var toast: String?
    @FocusState private var priceFocused: Bool
    @Environment(\.openURL) private var openURL

    private let purpose = AppRecipe.purpose(OnboardingStore.load())

    init(image: UIImage, analysis: BargainAnalysis, isDemo: Bool, onRetake: @escaping () -> Void, onDone: @escaping (Bool) -> Void) {
        self.image = image
        self.analysis = analysis
        self.isDemo = isDemo
        self.onRetake = onRetake
        self.onDone = onDone
        _grade = State(initialValue: OfferCondition.grades.contains(analysis.condition.grade) ? analysis.condition.grade : "good")
        _askingText = State(initialValue: analysis.seenPrice.isKnown ? Deal.fieldText(analysis.seenPrice.amount) : "")
    }

    private var asking: Double { Deal.parsePrice(askingText) ?? 0 }
    /// Auswertung mit dem vom Nutzer gewählten Zustand (Spanne umgerechnet).
    private var current: BargainAnalysis {
        var value = analysis
        value.market = Deal.adjusted(analysis.market, from: analysis.condition.grade, to: grade)
        value.resale = analysis.resale.map { quote in
            let range = Deal.adjusted(quote.estimate(currency: analysis.currency), from: analysis.condition.grade, to: grade)
            return MarketQuote(marketplace: quote.marketplace, low: range.low, typical: range.typical, high: range.high,
                               sellDays: quote.sellDays, note: quote.note)
        }
        value.condition.grade = grade
        return value
    }
    private var market: PriceEstimate { current.market }
    private var verdict: Verdict { Deal.verdict(asking: asking, market: market, confidence: analysis.identificationConfidence) }
    private var offer: Double { Deal.openingOffer(asking: asking, market: market) }

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsable { content } else { notRecognised }
            }
            .screenBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(savedFind != nil) }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button(T("common.done")) { priceFocused = false }
                }
            }
            .navigationDestination(isPresented: $showDetail) {
                if let savedFind { FindDetailView(find: savedFind) }
            }
            .overlay(alignment: .top) { ToastView(text: toast) }
        }
    }

    private var notRecognised: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(uiImage: image).resizable().scaledToFill()
                .frame(width: 170, height: 170)
                .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
            Text(T("result.none.title")).font(theme.heading(.title2)).multilineTextAlignment(.center)
            Text(analysis.note.isEmpty ? T("result.none.body") : analysis.note)
                .font(theme.font(.body)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Text(T("result.none.free")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            Spacer()
            Button(T("result.none.retake"), action: onRetake).buttonStyle(.primary)
        }
        .padding(28)
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                photoHeader
                askingCard
                verdictCard
                negotiationCard
                checksCard
                laterCard
                if !analysis.note.isEmpty {
                    Label(analysis.note, systemImage: "info.circle")
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                if isDemo { DemoPill() }
                Text(T("result.disclaimer")).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            Button(action: save) {
                Label(savedFind == nil ? T("result.save") : T("result.open"),
                      systemImage: savedFind == nil ? "bookmark.fill" : "arrow.right")
            }
            .buttonStyle(.primary)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(.bar)
        }
    }

    // MARK: Teile

    private var photoHeader: some View {
        VStack(alignment: .center, spacing: 12) {
            ZStack(alignment: .bottomTrailing) {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 210)
                    .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                if verdict != .unknown {
                    VerdictStamp(verdict: verdict)
                        .padding(14)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .animation(.spring(response: 0.45, dampingFraction: 0.7), value: verdict)
            VStack(spacing: 6) {
                Text(analysis.item.title)
                    .font(theme.heading(.title2))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                FlowLayout(spacing: 6) {
                    ForEach(facts, id: \.self) { Chip($0) }
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.top, 4)
    }

    private var facts: [String] {
        var list: [String] = []
        if !analysis.item.category.isEmpty { list.append(analysis.item.category) }
        list.append(T("result.confidence", analysis.confidenceTitle))
        return list
    }

    private var askingCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("result.asking")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    TextField(T("result.asking.placeholder"), text: $askingText)
                        .keyboardType(.decimalPad)
                        .focused($priceFocused)
                        .font(.system(size: 40, weight: .heavy, design: theme.fontDesign))
                        .monospacedDigit()
                        .accessibilityLabel(T("result.asking"))
                    Text(currencySymbol).font(.system(size: 26, weight: .bold, design: theme.fontDesign)).foregroundStyle(.secondary)
                    Spacer()
                    Image(systemName: "pencil").foregroundStyle(theme.accent).accessibilityHidden(true)
                }
                Text(askingHint).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var askingHint: String {
        if asking <= 0 { return T("result.asking.missing") }
        switch analysis.seenPrice.source {
        case "price_tag" where analysis.seenPrice.isKnown: return T("result.asking.tag")
        case "listing" where analysis.seenPrice.isKnown: return T("result.asking.listing")
        default: return T("result.asking.edit")
        }
    }

    private var currencySymbol: String {
        switch analysis.currency {
        case "EUR": return "€"
        case "USD", "CAD", "AUD": return "$"
        case "GBP": return "£"
        default: return analysis.currency
        }
    }

    private var verdictCard: some View {
        Card(padding: 20) {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("result.verdict")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                    Label(verdict.title, systemImage: verdict.systemImage)
                        .font(theme.heading(.largeTitle)).foregroundStyle(verdict.color)
                }
                Text(Deal.nextStep(verdict: verdict, offer: offer, currency: analysis.currency))
                    .font(theme.font(.title3, weight: .bold))
                    .fixedSize(horizontal: false, vertical: true)
                Text(verdict.advice).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("result.range.title")).font(theme.font(.caption, weight: .bold)).foregroundStyle(.secondary)
                DealMeter(market: market, asking: asking)
                if !analysis.priceReason.isEmpty {
                    Label(T("result.reason", analysis.priceReason), systemImage: "text.magnifyingglass")
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if asking > 0 && verdict != .uncertain {
                    let diff = Deal.savings(price: asking, market: market)
                    Label(diff >= 0
                          ? T("result.below", Money.format(diff, currency: analysis.currency))
                          : T("result.above", Money.format(-diff, currency: analysis.currency)),
                          systemImage: diff >= 0 ? "arrow.down.circle.fill" : "arrow.up.circle.fill")
                        .font(theme.font(.subheadline, weight: .semibold))
                        .foregroundStyle(diff >= 0 ? Verdict.cheaper : Verdict.dearer)
                }
                HStack {
                    Label(T("result.condition"), systemImage: "wrench.and.screwdriver")
                        .font(theme.font(.subheadline))
                    Spacer()
                    Picker(T("result.condition"), selection: $grade) {
                        ForEach(OfferCondition.grades, id: \.self) { Text(T("condition.\($0)")).tag($0) }
                    }
                    .pickerStyle(.menu)
                    .tint(theme.accent)
                }
                if grade != analysis.condition.grade {
                    Text(T("result.condition.changed")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
                if analysis.newPrice > 0 {
                    KeyValueRow(T("result.new"), value: "≈ " + Money.format(analysis.newPrice, currency: analysis.currency), systemImage: "bag")
                }
                Text(T("result.estimate", Date.now.formatted(date: .abbreviated, time: .omitted)))
                    .font(theme.font(.caption)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var negotiationCard: some View {
        let message = Deal.message(tone: tone, verdict: verdict, title: analysis.item.title, offer: offer,
                                   currency: analysis.currency, points: analysis.hagglePoints)
        return Card {
            VStack(alignment: .leading, spacing: 12) {
                Label(T("nego.title"), systemImage: "bubble.left.and.text.bubble.right.fill")
                    .font(theme.font(.headline, weight: .bold))
                    .foregroundStyle(theme.accent)
                if asking > 0 && verdict != .good {
                    HStack(spacing: 10) {
                        StatTile(value: Money.format(offer, currency: analysis.currency), label: T("nego.offer"), systemImage: "hand.point.right.fill")
                        StatTile(value: Money.format(Deal.walkAway(asking: asking, analysis: current, purpose: purpose), currency: analysis.currency),
                                 label: T("nego.max"), systemImage: "hand.raised.fill")
                    }
                    Picker(T("nego.tone"), selection: $tone) {
                        ForEach(Tone.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }
                Text(message)
                    .font(theme.font(.body))
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(theme.accent.opacity(0.1), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .textSelection(.enabled)
                HStack(spacing: 10) {
                    Button {
                        UIPasteboard.general.string = message
                        Haptics.success()
                        showToast(T("nego.copied"))
                    } label: {
                        Label(T("nego.copy"), systemImage: "doc.on.doc")
                    }
                    .buttonStyle(.secondary)
                    ShareLink(item: message) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.headline)
                            .frame(width: 50, height: 50)
                            .background(theme.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .tint(theme.accent)
                    .accessibilityLabel(T("nego.share"))
                }
                if !analysis.hagglePoints.isEmpty && verdict != .good {
                    Text(T("nego.points")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                    FlowLayout(spacing: 6) {
                        ForEach(analysis.hagglePoints, id: \.self) { Chip($0, systemImage: "checkmark") }
                    }
                }
            }
        }
    }

    /// Klein und am Ende: was es später gebraucht noch bringt, und Links zum Selbst-Nachsehen.
    private var laterCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("later.title"), systemImage: "magnifyingglass")
                    .font(theme.font(.headline, weight: .bold))
                    .foregroundStyle(theme.accent)
                Text(T("later.body")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 8) {
                    ForEach(["kleinanzeigen", "ebay", "vinted"], id: \.self) { id in
                        if let place = Marketplaces.find(id), let url = place.searchURL(for: analysis.query) {
                            Button { openURL(url) } label: {
                                Label(place.name, systemImage: place.systemImage)
                                    .font(theme.font(.caption, weight: .semibold))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 9)
                                    .background(place.tint.opacity(0.14), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(T("later.look", place.name))
                        }
                    }
                }
                if let range = current.resaleRange {
                    KeyValueRow(T("later.resale"), value: Money.range(range), systemImage: "arrow.uturn.forward")
                    Text(T("later.resale.note")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
            }
        }
    }

    private var checksCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Label(T("checks.title"), systemImage: "checklist")
                    .font(theme.font(.headline, weight: .bold))
                    .foregroundStyle(theme.accent)
                ForEach(signals, id: \.self) { signal in
                    Label(signal.text, systemImage: "exclamationmark.octagon.fill")
                        .font(theme.font(.subheadline, weight: .semibold))
                        .foregroundStyle(Verdict.dearer)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if !analysis.item.brand.isEmpty {
                    Label(T("checks.brand"), systemImage: "checkmark.seal")
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if analysis.seenPrice.source == "listing" || !analysis.listingText.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Label(signals.isEmpty ? T("checks.online.none") : T("checks.online.title"), systemImage: "lock.shield.fill")
                            .font(theme.font(.subheadline, weight: .bold))
                            .fixedSize(horizontal: false, vertical: true)
                        ForEach(["checks.online.1", "checks.online.2", "checks.online.3"], id: \.self) { key in
                            Text("• " + T(key)).font(theme.font(.footnote)).fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                ForEach(analysis.redFlags, id: \.self) { flag in
                    Label(flag, systemImage: "exclamationmark.octagon.fill")
                        .font(theme.font(.subheadline, weight: .semibold))
                        .foregroundStyle(Verdict.dearer)
                        .fixedSize(horizontal: false, vertical: true)
                }
                ForEach(analysis.condition.visibleIssues, id: \.self) { issue in
                    Label(issue, systemImage: "exclamationmark.triangle.fill")
                        .font(theme.font(.subheadline))
                        .foregroundStyle(.orange)
                        .fixedSize(horizontal: false, vertical: true)
                }
                CheckList(items: analysis.checks)
            }
        }
    }

    private var signals: [FraudSignal] {
        Deal.fraudSignals(listingText: analysis.listingText, asking: asking, market: market)
    }

    // MARK: Aktionen

    private func save() {
        Haptics.tap()
        priceFocused = false
        if savedFind == nil {
            let find = Find(analysis: current, photo: ImagePrep.thumbnailJPEG(image), askingPrice: asking, offerPrice: offer)
            context.insert(find)
            try? context.save()
            savedFind = find
            let all = (try? context.fetch(FetchDescriptor<Find>())) ?? []
            Achievements.evaluate(finds: all, badges: badges)
        } else if let savedFind {
            savedFind.askingPrice = asking
            savedFind.offerPrice = offer
            savedFind.analysisData = try? JSONEncoder().encode(current)
            try? context.save()
        }
        showDetail = true
    }

    private func showToast(_ text: String) {
        withAnimation { toast = text }
        Task {
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            withAnimation { toast = nil }
        }
    }
}

/// Prüfliste zum Abhaken vor dem Bezahlen.
struct CheckList: View {
    @Environment(\.theme) private var theme
    let items: [String]
    @State private var done: Set<String> = []

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(items, id: \.self) { item in
                Button {
                    Haptics.tick()
                    if done.contains(item) { done.remove(item) } else { done.insert(item) }
                } label: {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: done.contains(item) ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(done.contains(item) ? Verdict.cheaper : .secondary)
                            .font(.title3)
                        Text(item)
                            .font(theme.font(.subheadline))
                            .foregroundStyle(done.contains(item) ? .secondary : .primary)
                            .strikethrough(done.contains(item))
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(done.contains(item) ? .isSelected : [])
            }
        }
    }
}

/// Kurzer Hinweis oben, z. B. "Kopiert".
struct ToastView: View {
    @Environment(\.theme) private var theme
    let text: String?

    var body: some View {
        if let text {
            Text(text)
                .font(theme.font(.subheadline, weight: .semibold))
                .padding(.horizontal, 16).padding(.vertical, 10)
                .background(.regularMaterial, in: Capsule())
                .padding(.top, 8)
                .transition(.move(edge: .top).combined(with: .opacity))
        }
    }
}

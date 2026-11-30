import SwiftUI
import SwiftData
import SafariServices
import PhotoCore

/// Ergebnis nach dem Foto: Was ist es, was ist es wert, wo verkauft es sich am besten.
struct ItemResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges

    let image: UIImage
    /// Freigestelltes Foto aus dem Fotostudio (Vorlage Vendly); ersetzt das Originalfoto in Inserat, Stapel und Karte.
    @State private var studioImage: UIImage?
    @State private var showStudio = false
    private var listingImage: UIImage { studioImage ?? image }
    let analysis: ResaleAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    /// Noch erlaubte Neubewertungen mit geänderten Angaben (Kern: `ScanResult.reanalyze`).
    var canReanalyze: Bool = false
    var onCorrect: ([String: String]) -> Void = { _ in }
    /// Schließen; `true`, wenn das Teil gespeichert wurde.
    let onDone: (Bool) -> Void

    @State private var strategy = AppRecipe.defaultStrategy(answers: OnboardingStore.load())
    @State private var savedItem: ClosetItem?
    @State private var showPlan = false
    @State private var showCorrection = false
    /// Preis-Schätzung zeigen (abschaltbar für den Pilot „geprüftes Inserat ohne Euro-Schätzung“).
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @AppStorage(Selling.lastPlatformKey) private var lastPlatform = ""
    @State private var confirmed: Set<String> = []
    @State private var platform: ListingPlatform = .vinted
    @State private var handedOver = false
    /// Nach der Übergabe die App verlassen (z. B. zu Vinted): bei der Rückkehr fragen, ob das Inserat online ist.
    @State private var leftAfterHandover = false
    @State private var askOnline = false
    @Environment(\.scenePhase) private var scenePhase
    @State private var edits: [String: String] = [:]
    @State private var shareItems: [Any]?
    /// Preis, den der Verkäufer nach dem Blick auf verkaufte Artikel selbst festlegt. Nur dieser Preis kommt ins Inserat.
    @State private var ownPrice: Double?
    @State private var ownPriceOrigin: PriceOrigin = .own
    @State private var ownPriceText = ""
    /// eBay-Seite „verkaufte Artikel“ in der App (SFSafariViewController); beim Schließen Preisfeld öffnen.
    @State private var soldURL: URL?
    @State private var lastSearch: String?
    /// Übergabe mit unbestätigtem Orientierungspreis: erst fragen (Nr. 37).
    @State private var askPrice = false
    /// Antwort im Blatt „Preis offen“; ausgeführt wird sie erst, wenn das Blatt zu ist (sonst stoßen zwei Blätter zusammen).
    @State private var priceAnswer: PriceOpenAnswer?
    @FocusState private var priceFocused: Bool
    /// Paketgröße und „Versand inklusive“ für dieses Teil (wird mit dem Teil gespeichert).
    @State private var shipping = ShippingSelection()
    @Query private var allItems: [ClosetItem]

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsable {
                    content
                } else {
                    notRecognised
                }
            }
            .screenBackground()
            // Unter „Schließen“ darf kein Inhalt durchschimmern (Gegenprüfung Runde 7).
            .toolbarBackground(.visible, for: .navigationBar)
            .solidTopEdge()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(savedItem != nil) }
                }
                ToolbarItem(placement: .keyboard) { Button(T("common.done")) { priceFocused = false } }
                if analysis.isUsable {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            if let card = ShareCard.render(image: listingImage, analysis: analysis, showPrice: showPrice, theme: theme) {
                                shareItems = [card]
                            }
                        } label: {
                            Label(T("sharecard.button"), systemImage: "rectangle.portrait.on.rectangle.portrait")
                        }
                    }
                }
            }
            .navigationDestination(isPresented: $showPlan) {
                if let savedItem { SellPlanView(item: savedItem) }
            }
            .sheet(isPresented: $showCorrection) {
                CorrectionSheet(title: T("correct.title"), fields: correctionFields) { changes in
                    onCorrect(changes)
                }
            }
        }
    }

    private var notRecognised: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(uiImage: image).resizable().scaledToFill()
                .frame(width: 150, height: 190)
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
        ScrollViewReader { reader in
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                if handedOver { openPlatformCard }
                if analysis.needsAuthenticityCheck || Selling.isOftenFaked(brand: analysis.item.brand, title: analysis.item.title) {
                    FakeChecklist()
                }
                // Mangel- oder Stoff-Nahaufnahme ohne Gesamtbild: Übersichtsfoto statt Ablehnung (Astra-Urteil 2, Nr. 4).
                if analysis.closeUp == true {
                    Button(action: onRetake) {
                        HStack(spacing: 12) {
                            Image(systemName: "viewfinder").font(.title3).foregroundStyle(.orange)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(T("result.closeUp.title")).font(theme.font(.subheadline, weight: .semibold))
                                Text(T("result.closeUp.body")).font(theme.font(.caption)).foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: 0)
                            Image(systemName: "camera.fill").font(.footnote.weight(.bold)).foregroundStyle(theme.accent)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.orange.opacity(0.08), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
                // Urteil 3, Punkt 2: Preis direkt unter dem Kopf, dann Angaben, dann Inserat.
                if showPrice { priceCard }
                ListingCheckCard(
                    analysis: analysis,
                    price: listingPrice,
                    priceHint: showPrice,
                    canCorrect: canReanalyze,
                    confirmed: $confirmed,
                    platform: $platform,
                    edits: $edits,
                    onChange: { showCorrection = true },
                    missingTitle: missingTitle,
                    priceIsOrientation: ownPrice != nil && ownPriceOrigin == .orientation,
                    onConfirmPrice: confirmOrientationPrice,
                    shipping: $shipping,
                    parcelSuggestion: Selling.suggestedParcel(for: analysis, profile: Selling.shipping),
                    onCopied: markCopied
                )
                .id("listing")
                if showPrice { priceSourceSection }
                if !analysis.tips.isEmpty { TipsCard(tips: analysis.tips) }
                if !analysis.note.isEmpty {
                    Label(analysis.note, systemImage: "info.circle")
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                if isDemo { DemoPill() }
                Text(T("result.disclaimer")).font(theme.font(.caption)).foregroundStyle(.secondary)
                // Urteil 3, Punkt 7: nur ein fester Knopf unten; „Ablegen und nächstes Teil“ steht am Ende der Seite.
                if !handedOver {
                    Button {
                        saveOnly()
                        onRetake()
                    } label: {
                        Label(T("result.next"), systemImage: "camera")
                            .font(theme.font(.subheadline, weight: .semibold))
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(theme.accent)
                }
            }
            .padding(.horizontal, 20)
            // Genug Luft, damit die letzte Karte ganz über der festen Leiste stehen kann (Design-Prüfung Punkt 2).
            .padding(.bottom, 32)
        }
        .onAppear {
            // Nur für Belegbilder (`-shotOwnPrice 30`): eigener Preis gesetzt, damit „Dir bleiben“ zu sehen ist.
            let shotPrice = UserDefaults.standard.double(forKey: "shotOwnPrice")
            if shotPrice > 0, ownPrice == nil { setPrice(shotPrice, origin: .own) }
            // Nur für Belegbilder (`-shotOrientation YES`): Orientierung übernommen, noch nicht bestätigt (Nr. 37).
            if UserDefaults.standard.bool(forKey: "shotOrientation"), ownPrice == nil, let mid = Selling.orientationPrice(analysis) {
                setPrice(mid, origin: .orientation)
            }
            // Nur für Belegbilder (`-shotHandoverAsk YES`): Frage vor der Übergabe mit unbestätigtem Orientierungspreis.
            if UserDefaults.standard.bool(forKey: "shotHandoverAsk") {
                if ownPrice == nil, let mid = Selling.orientationPrice(analysis) { setPrice(mid, origin: .orientation) }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { askPrice = true }
            }
            // Nur für Belegbilder (`-shotSoldReturn YES`): Zustand nach der Rückkehr von eBay (letzte Suche, Preisfeld offen).
            if UserDefaults.standard.bool(forKey: "shotSoldReturn") {
                lastSearch = Selling.soldSearchQuery(analysis)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { priceFocused = true }
            }
            // Nur für Belegbilder (`-shotParcel medium`, `-shotShipIncluded YES`): Paketgröße gewählt, Porto in der Rechnung.
            if let shotParcel = UserDefaults.standard.string(forKey: "shotParcel").flatMap(ParcelSize.init(rawValue:)), shipping.size == .unset {
                shipping = ShippingSelection(size: shotParcel, included: UserDefaults.standard.bool(forKey: "shotShipIncluded"))
            }
            // Nur für Belegbilder (`-shotScrollTo listing`): direkt zur Inseratskarte mit „Dir bleiben“-Rechnung.
            // `listingEnd` stellt das Ende der Karte genau über die feste Leiste: Preis, Titel und Text, unten nichts angeschnitten.
            switch UserDefaults.standard.string(forKey: "shotScrollTo") {
            case "listing":
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { reader.scrollTo("listing", anchor: .top) }
            case "listingEnd":
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { reader.scrollTo("listing", anchor: .bottom) }
            default:
                break
            }
        }
        }
        .safeAreaInset(edge: .bottom) {
            // Beim Tippen des Preises verdeckt der feste Knopf nichts (Urteil 3, Punkt 7).
            if !priceFocused {
            VStack(spacing: 6) {
                if handedOver {
                    // Übergeben: sofort das nächste Teil (Stapel).
                    Button {
                        onRetake()
                    } label: {
                        Label(T("result.next.only"), systemImage: "camera.fill")
                    }
                    .buttonStyle(.primary)
                } else {
                    // Ein Knopf (Urteil 3, Punkt 1): bestätigt alle sicheren Angaben, die darüber genannt sind; unsichere nur einzeln.
                    if !requiredConfirmed {
                        Text(T("result.handover.summary", Selling.bulkSummary(analysis)))
                            .font(theme.font(.caption)).foregroundStyle(.secondary)
                            .lineLimit(2).multilineTextAlignment(.center)
                    }
                    Button {
                        if ownPrice != nil && ownPriceOrigin == .orientation { askPrice = true } else { handOver() }
                    } label: {
                        Label(T(requiredConfirmed ? "result.handover" : "result.handover.confirm", platform.name), systemImage: "square.and.arrow.up")
                            .lineLimit(1).minimumScaleFactor(0.8)
                    }
                    .buttonStyle(.primary)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            // Deckend mit feiner Trennlinie: kein Text scheint durch die Leiste (Design-Prüfung Punkt 2).
            .background(Color(uiColor: .systemBackground).ignoresSafeArea(edges: .bottom))
            .overlay(alignment: .top) { Divider() }
            }
        }
        .onAppear {
            platform = Selling.preselectedPlatform(lastUsed: lastPlatform, recommended: analysis.bestMarket)
            // Nur für Belegbilder (`-shotPlatform kleinanzeigen`): Plattform zeigen, ohne die zuletzt genutzte zu überschreiben.
            if let shot = UserDefaults.standard.string(forKey: "shotPlatform").flatMap(ListingPlatform.init(rawValue:)) { platform = shot }
        }
        .onChange(of: platform) { _, new in
            if UserDefaults.standard.string(forKey: "shotPlatform") == nil { lastPlatform = new.rawValue }
        }
        .onChange(of: shipping) { _, _ in applyShipping() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background, handedOver { leftAfterHandover = true }
            if phase == .active, leftAfterHandover, let savedItem, savedItem.stage < .listed {
                leftAfterHandover = false
                askOnline = true
            }
        }
        .sheet(isPresented: Binding(get: { soldURL != nil }, set: { if !$0 { soldURL = nil } }), onDismiss: {
            // Zurück von eBay: Preisfeld mit Tastatur öffnen (Urteil 3, Punkt 5).
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { priceFocused = true }
        }) {
            if let soldURL { SafariView(url: soldURL).ignoresSafeArea() }
        }
        // Rückfrage als Blatt von unten mit violettem Hauptknopf (Design-Prüfung Punkt 17), statt System-Dialog.
        .sheet(isPresented: $askPrice, onDismiss: {
            let answer = priceAnswer
            priceAnswer = nil
            switch answer {
            case .some(.confirm):
                confirmOrientationPrice()
                handOver()
            case .some(.change):
                ownPriceText = ownPrice.map { $0.formatted(.number.precision(.fractionLength(0...2))) } ?? ""
                ownPrice = nil
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { priceFocused = true }
            case .none:
                break
            }
        }) {
            PriceOpenSheet(
                range: Selling.orientationRangeText(analysis) ?? "",
                confirmTitle: T("handover.price.confirm", ownPrice.map { Money.format($0, currency: analysis.price.normalized.currency) } ?? ""),
                onAnswer: { answer in
                    priceAnswer = answer
                    askPrice = false
                }
            )
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
        .confirmationDialog(T("online.title"), isPresented: $askOnline, titleVisibility: .visible) {
            Button(T("online.yes")) { if let savedItem { markOnline(savedItem, context: context) } }
            Button(T("online.no"), role: .cancel) {}
        }
        .sheet(isPresented: Binding(get: { shareItems != nil }, set: { if !$0 { shareItems = nil } })) {
            if let shareItems {
                ShareSheet(items: shareItems) { _ in }
                    .presentationDetents([.medium, .large])
            }
        }
    }

    private var requiredConfirmed: Bool {
        Selling.requiredFacts(analysis).allSatisfy { confirmed.contains($0.id) }
    }

    /// „Größe fehlt“ und Co. als Zeile in der Angaben-Karte (Urteil 3, Punkt 2).
    private var missingTitle: String? {
        guard canReanalyze, analysis.item.brand.isEmpty || analysis.item.size.isEmpty else { return nil }
        return T(analysis.item.brand.isEmpty && analysis.item.size.isEmpty ? "result.labelHint.title"
                 : analysis.item.brand.isEmpty ? "result.labelHint.brand" : "result.labelHint.size")
    }

    /// Nach der Übergabe: Plattform direkt öffnen, falls das Teilen-Menü das Foto nicht übernimmt.
    private var openPlatformCard: some View {
        Card(padding: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Button {
                    Task {
                        _ = await Handover.saveToPhotos([listingImage])
                        await UIApplication.shared.open(platform.sellURL)
                    }
                } label: {
                    Label(T("result.open.platform", platform.name), systemImage: "arrow.up.forward.app")
                        .font(theme.font(.subheadline, weight: .semibold))
                }
                .tint(theme.accent)
                Text(T("result.open.hint")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Ins Inserat kommt nur ein Preis, den der Verkäufer selbst festgelegt hat (die Tabelle ist nur grobe Orientierung).
    private var listingPrice: Double? {
        showPrice ? ownPrice : nil
    }

    /// Orientierungspreis bewusst als eigenen Preis bestätigen (danach ohne „ca.“).
    private func confirmOrientationPrice() {
        guard let ownPrice else { return }
        setPrice(ownPrice, origin: .own)
    }

    private func setPrice(_ value: Double, origin: PriceOrigin) {
        Haptics.tick()
        ownPrice = value
        ownPriceOrigin = origin
        priceFocused = false
        applyOwnPrice()
    }

    /// Eigenen Preis am gespeicherten Teil merken: zählt dann als „von dir festgelegt“ (Stapel, Einnahmen, „Dir bleiben“).
    private func applyOwnPrice() {
        guard let savedItem, let ownPrice, ownPrice > 0 else { return }
        savedItem.askingPrice = ownPrice
        savedItem.priceOrigin = ownPriceOrigin.rawValue
        if savedItem.stage < .priced { savedItem.stage = .priced }
        try? context.save()
    }

    /// Versand-Angaben am gespeicherten Teil merken.
    private func applyShipping() {
        guard let savedItem, savedItem.shippingSelection != shipping else { return }
        savedItem.shippingSelection = shipping
        try? context.save()
    }

    /// „Stimmt, an … übergeben“: zählt als Bestätigung aller Angaben durch den Verkäufer (Tipp auf den Knopf, der sie nennt).
    private func handOver() {
        Haptics.success()
        confirmed = Selling.bulkConfirm(analysis, alreadyConfirmed: confirmed)
        lastPlatform = platform.rawValue
        markCopied()
        if let savedItem {
            savedItem.marketplace = platform.rawValue
            try? context.save()
            applyOwnPrice()
        }
        let text = Selling.applying(edits, to: Selling.listing(analysis, for: platform, price: listingPrice, shipping: Selling.shipping, confirmed: confirmed,
            parcelLine: Selling.parcelListingLine(Selling.shippingPlan(shipping, platform: platform), choice: Selling.shipping)), platform: platform)
        shareItems = ListingHandover.items(title: text.title, text: text.text, photo: listingImage)
        handedOver = true
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(spacing: 8) {
                Image(uiImage: listingImage)
                    .resizable().scaledToFill()
                    .frame(width: 104, height: 138)
                    .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                // Als Knopf erkennbar und mit einem Wort, das sagt, was passiert (Design-Prüfung Punkt 15).
                Button {
                    showStudio = true
                } label: {
                    Label(T("result.studio"), systemImage: "wand.and.stars")
                        .font(theme.font(.caption, weight: .semibold))
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .tint(theme.accent)
                .accessibilityLabel(T("result.studio.a11y"))
            }
            .sheet(isPresented: $showStudio) {
                PhotoStudioView(image: image) { cleaned in
                    studioImage = cleaned
                    if let savedItem {
                        savedItem.photo = ImagePrep.thumbnailJPEG(cleaned)
                        try? context.save()
                    }
                }
            }
            VStack(alignment: .leading, spacing: 8) {
                if !analysis.item.brand.isEmpty {
                    HStack(spacing: 6) {
                        Text(analysis.item.brand.uppercased())
                            .font(theme.font(.caption, weight: .bold))
                            .tracking(1.2)
                            .foregroundStyle(theme.accent)
                        if analysis.brandConfidence == "low" {
                            Image(systemName: "questionmark.circle").font(.caption).foregroundStyle(.secondary)
                                .accessibilityLabel(T("result.brandUnsure"))
                        }
                    }
                }
                Text(analysis.item.title)
                    .font(theme.heading(.title2))
                    .fixedSize(horizontal: false, vertical: true)
                FlowLayout(spacing: 6) {
                    ForEach(facts, id: \.self) { Chip($0) }
                }
            }
        }
        .padding(.top, 4)
    }

    private var facts: [String] {
        [analysis.item.size.isEmpty ? "" : T("result.size", analysis.item.size), analysis.item.color, analysis.item.material]
            .filter { !$0.isEmpty }
    }

    /// Preis-Karte (Urteil 3, Punkte 2 bis 5): Orientierung und die beiden schnellen Wege ohne Wischen sichtbar, direkt unter dem Kopf.
    /// „Verkaufte Artikel ansehen“ öffnet eBay in der App; beim Zurückkommen ist das Preisfeld mit Tastatur offen.
    private var priceCard: some View {
        let estimate = analysis.price.normalized
        let currency = estimate.currency
        let own = Selling.ownComparables(for: analysis, in: allItems)
        return Card(padding: 18) {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(T("result.orientation")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                        Spacer()
                        Text(T("result.orientation.range", EstimateRange.text(low: estimate.low, high: estimate.high) { Money.format($0, currency: currency) }))
                            .font(theme.font(.title3, weight: .semibold))
                    }
                    // Graue Zeilen eine Stufe größer, das Urteil ohne zweites „grob“ (Design-Prüfung Punkt 6).
                    Text(T("result.orientation.honest")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(SellVerdict.judge(analysis).line).font(theme.font(.footnote, weight: .semibold))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
                if let ownPrice {
                    // Preis und „Ändern“ in einer Zeile, „bestätigen“ darunter über die volle Breite: passt auch mit großer Schrift.
                    VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .firstTextBaseline) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(ownPriceOrigin.label).font(theme.font(.footnote)).foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                            // Nr. 38: unbestätigt nur die Spanne; die Zahl steht allein auf dem Knopf, mit dem der Nutzer sie bestätigt.
                            Text(ownPriceOrigin.isConfirmed ? Money.format(ownPrice, currency: currency) : (Selling.orientationRangeText(analysis) ?? ""))
                                .font(.system(size: ownPriceOrigin.isConfirmed ? 26 : 20, weight: .bold, design: theme.fontDesign))
                                .foregroundStyle(theme.accent).monospacedDigit()
                                .lineLimit(1).minimumScaleFactor(0.7)
                        }
                        Spacer(minLength: 8)
                        Button(T("result.ownPrice.change")) {
                            ownPriceText = ownPrice.formatted(.number.precision(.fractionLength(0...2)))
                            self.ownPrice = nil
                            priceFocused = true
                        }
                        .font(theme.font(.subheadline, weight: .semibold))
                        .tint(theme.accent)
                    }
                    if ownPriceOrigin == .orientation {
                        Button(action: confirmOrientationPrice) {
                            Text(T("check.price.confirmAmount", Money.format(ownPrice, currency: currency)))
                                .font(theme.font(.subheadline, weight: .semibold))
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .tint(theme.accent)
                    }
                    }
                } else {
                    // Die zwei schnellen Wege nebeneinander (bei großer Schrift untereinander).
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 10) { quickPriceButtons(currency: currency) }
                        VStack(alignment: .leading, spacing: 10) { quickPriceButtons(currency: currency) }
                    }
                    HStack(spacing: 10) {
                        TextField(T("result.ownPrice.placeholder"), text: $ownPriceText)
                            .keyboardType(.decimalPad)
                            .font(theme.font(.body, weight: .semibold))
                            .focused($priceFocused)
                            .padding(.horizontal, 12).padding(.vertical, 9)
                            .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        Button(T("result.ownPrice.take")) {
                            guard let value = Selling.parsePrice(ownPriceText) else { return }
                            setPrice(value, origin: .own)
                        }
                        .buttonStyle(.bordered)
                        .tint(theme.accent)
                        .disabled(Selling.parsePrice(ownPriceText) == nil)
                    }
                    if let last = own.first {
                        Button {
                            setPrice(last, origin: .lastSale)
                        } label: {
                            Label(T("result.ownPrice.useLastSale", Money.format(last, currency: currency)), systemImage: "clock.arrow.circlepath")
                                .font(theme.font(.footnote, weight: .semibold))
                        }
                        .tint(theme.accent)
                    }
                    if let lastSearch {
                        Text(T("result.soldProof.query", lastSearch)).font(theme.font(.footnote)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if !own.isEmpty {
                    Label(T("result.own", own.map { Money.format($0, currency: currency) }.joined(separator: ", ")), systemImage: "person.crop.circle.badge.checkmark")
                        .font(theme.font(.caption, weight: .medium))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    /// „Orientierung nehmen: x €“ und „Verkaufte Artikel ansehen“.
    @ViewBuilder
    private func quickPriceButtons(currency: String) -> some View {
        if let mid = Selling.orientationPrice(analysis) {
            Button {
                setPrice(mid, origin: .orientation)
            } label: {
                Text(T("result.ownPrice.useOrientation", Money.format(mid, currency: currency)))
                    .font(theme.font(.subheadline, weight: .semibold))
                    .lineLimit(1).minimumScaleFactor(0.8)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .tint(theme.accent)
        }
        if let url = Marketplaces.ebay.searchURL(for: Selling.soldSearchQuery(analysis)) {
            Button {
                lastSearch = Selling.soldSearchQuery(analysis)
                soldURL = url
            } label: {
                Label(T("result.soldProof"), systemImage: "checkmark.seal")
                    .font(theme.font(.subheadline, weight: .semibold))
                    .lineLimit(1).minimumScaleFactor(0.8)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(theme.accent)
        }
    }

    /// Woher die Zahl kommt: unten auf der Seite, damit die Preis-Karte kurz bleibt.
    private var priceSourceSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            ReasonRow(T("reason.price"), because: Selling.priceReason(of: analysis), systemImage: "text.magnifyingglass")
            Text(Selling.priceSourceNote(of: analysis)).font(theme.font(.caption2)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Was der Nutzer am Ergebnis ändern kann (Soll P3, P6).
    private var correctionFields: [CorrectionField] {
        [
            CorrectionField(label: T("check.kind"), placeholder: T("correct.kind.ph"), value: analysis.item.category),
            CorrectionField(label: T("correct.brand"), placeholder: T("correct.brand.ph"), value: analysis.item.brand),
            CorrectionField(label: T("correct.size"), placeholder: "M, 38, W32/L34", value: analysis.item.size),
            CorrectionField(label: T("correct.material"), placeholder: T("correct.material.ph"), value: analysis.item.material),
            CorrectionField(label: T("correct.condition"), placeholder: T("correct.condition.ph"), value: analysis.condition.title)
        ]
    }

    /// Inserat kopiert: Teil ablegen und festhalten, wann das geprüfte Inserat fertig war (nur auf dem iPhone).
    private func markCopied() {
        saveOnly()
        if let savedItem, savedItem.listingReadyAt == nil {
            savedItem.listingReadyAt = .now
            try? context.save()
        }
    }

    /// Speichert das Teil, ohne den Fahrplan zu öffnen.
    private func saveOnly() {
        Haptics.tap()
        guard savedItem == nil else { return }
        let item = ClosetItem(analysis: analysis, photo: ImagePrep.thumbnailJPEG(listingImage), strategy: strategy)
        context.insert(item)
        try? context.save()
        savedItem = item
        applyOwnPrice()
        applyShipping()
        let all = (try? context.fetch(FetchDescriptor<ClosetItem>())) ?? []
        Achievements.evaluate(items: all, badges: badges)
    }

    /// Speichert das Teil und öffnet den Verkaufs-Fahrplan.
    private func startSelling() {
        Haptics.tap()
        if savedItem == nil {
            let item = ClosetItem(analysis: analysis, photo: ImagePrep.thumbnailJPEG(listingImage), strategy: strategy)
            context.insert(item)
            try? context.save()
            savedItem = item
            applyOwnPrice()
            applyShipping()
            let all = (try? context.fetch(FetchDescriptor<ClosetItem>())) ?? []
            Achievements.evaluate(items: all, badges: badges)
        }
        savedItem?.strategy = strategy
        showPlan = true
    }
}

/// Antwort auf die Rückfrage „Preis offen“ vor der Übergabe.
enum PriceOpenAnswer {
    case confirm, change
}

/// Rückfrage vor der Übergabe mit unbestätigtem Orientierungspreis (Nr. 37): Blatt von unten, ein violetter Hauptknopf.
struct PriceOpenSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    /// Spanne der groben Orientierung, z. B. „etwa 22–40 €“.
    let range: String
    /// Beschriftung des Hauptknopfs, z. B. „30 € bestätigen und übergeben“.
    let confirmTitle: String
    let onAnswer: (PriceOpenAnswer) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Label(T("handover.price.title", range), systemImage: "exclamationmark.circle")
                    .font(theme.heading(.title3))
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("handover.price.body"))
                    .font(theme.font(.body)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button {
                    onAnswer(.confirm)
                } label: {
                    Text(confirmTitle).lineLimit(2).multilineTextAlignment(.center)
                }
                .buttonStyle(.primary)
                .padding(.top, 6)
                Button {
                    onAnswer(.change)
                } label: {
                    Text(T("handover.price.change"))
                }
                .buttonStyle(.secondary)
                Button {
                    dismiss()
                } label: {
                    Text(T("common.cancel"))
                        .font(theme.font(.subheadline, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .tint(theme.accent)
            }
            .padding(.horizontal, 24)
            .padding(.top, 28)
            .padding(.bottom, 16)
        }
    }
}

/// Teilen-Karte: Foto, Name und (wenn eingeschaltet) die geschätzte Spanne, im Stil der App (Vorlage Bidstitch, eigenes Aussehen).
struct ShareCard: View {
    let image: UIImage
    let analysis: ResaleAnalysis
    let showPrice: Bool
    let theme: Theme

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Image(uiImage: image).resizable().scaledToFill()
                .frame(width: 320, height: 380).clipped()
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            if !analysis.item.brand.isEmpty {
                Text(analysis.item.brand.uppercased()).font(.caption.weight(.bold)).tracking(1.4).foregroundStyle(theme.accent)
            }
            Text(analysis.item.title).font(.title2.weight(.bold)).foregroundStyle(.black).lineLimit(2)
            if showPrice {
                let price = analysis.price.normalized
                Text(T("sharecard.price", EstimateRange.text(low: price.low, high: price.high) { Money.format($0, currency: price.currency) }))
                    .font(.headline).foregroundStyle(.black.opacity(0.75))
            }
            Text("Wiederwert").font(.footnote.weight(.semibold)).foregroundStyle(theme.accent)
        }
        .padding(24)
        .frame(width: 368)
        .background(Color.white)
    }

    @MainActor
    static func render(image: UIImage, analysis: ResaleAnalysis, showPrice: Bool, theme: Theme) -> UIImage? {
        let renderer = ImageRenderer(content: ShareCard(image: image, analysis: analysis, showPrice: showPrice, theme: theme))
        renderer.scale = 3
        return renderer.uiImage
    }
}

/// Prüfliste statt Echtheits-Urteil bei oft gefälschten Marken (Vorlage Underpriced/Vendly, ohne Zertifikat).
struct FakeChecklist: View {
    @Environment(\.theme) private var theme
    @State private var open = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(T("result.fakes"), systemImage: "exclamationmark.shield.fill")
                .font(theme.font(.footnote, weight: .medium))
                .foregroundStyle(Color.openText)
                .fixedSize(horizontal: false, vertical: true)
            DisclosureGroup(isExpanded: $open) {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(1...5, id: \.self) { index in
                        Label(T("fakes.check.\(index)"), systemImage: "checkmark.circle")
                            .font(theme.font(.footnote))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Text(T("fakes.check.note")).font(theme.font(.caption)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 6)
            } label: {
                Text(T("fakes.check.title")).font(theme.font(.footnote, weight: .semibold))
            }
            .tint(theme.accent)
        }
        .padding(12)
        .background(Color.orange.opacity(0.08), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
    }
}

/// Zustand mit fünf Punkten und den sichtbaren Mängeln.
struct ConditionCard: View {
    @Environment(\.theme) private var theme
    let condition: Condition

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(T("result.condition")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                    Spacer()
                    HStack(spacing: 4) {
                        ForEach(1...5, id: \.self) { index in
                            Circle()
                                .fill(index <= condition.stars ? theme.accent : Color.secondary.opacity(0.2))
                                .frame(width: 9, height: 9)
                        }
                    }
                    .accessibilityHidden(true)
                }
                Text(condition.title).font(theme.heading(.title3))
                if !condition.summary.isEmpty {
                    Text(condition.summary).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                ForEach(condition.flaws, id: \.self) { flaw in
                    Label(flaw, systemImage: "exclamationmark.triangle.fill")
                        .font(theme.font(.subheadline))
                        .foregroundStyle(Color.openText)
                }
            }
        }
    }
}

struct TipsCard: View {
    @Environment(\.theme) private var theme
    let tips: [String]

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("result.tips"), systemImage: "lightbulb.fill")
                    .font(theme.font(.subheadline, weight: .bold))
                    .foregroundStyle(theme.accent)
                ForEach(tips, id: \.self) { tip in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "plus.circle.fill").foregroundStyle(theme.accent).font(.subheadline)
                        Text(tip).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }
}

/// Urteil "Lohnt sich das Einstellen?" ganz oben (Soll V3).
struct VerdictCard: View {
    @Environment(\.theme) private var theme
    let verdict: SellVerdict

    private var tint: Color {
        switch verdict {
        // Grobe Einschätzung (Nr. 37): keine grüne „sicher“-Farbe über einer unsicheren Zahl.
        case .worthIt: return theme.accent
        case .bundle: return .orange
        case .donate: return .pink
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: verdict.systemImage)
                .font(.title3.weight(.bold))
                .foregroundStyle(tint)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 4) {
                Text(T("verdict.question")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                Text(verdict.title).font(theme.heading(.headline))
                Text(verdict.detail).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tint.opacity(0.1), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// eBay-Seite in der App (Urteil 3, Punkt 5): der Nutzer verlässt Wiederwert nicht und landet danach im Preisfeld.
struct SafariView: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> SFSafariViewController { SFSafariViewController(url: url) }
    func updateUIViewController(_ controller: SFSafariViewController, context: Context) {}
}

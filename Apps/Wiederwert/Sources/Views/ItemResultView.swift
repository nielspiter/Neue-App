import SwiftUI
import SwiftData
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
    @FocusState private var priceFocused: Bool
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
                // Sofort ausgewertet, ohne Etikettfoto: fehlende Marke oder Größe gleich hier ergänzen (genauerer Preis).
                if canReanalyze && (analysis.item.brand.isEmpty || analysis.item.size.isEmpty) {
                    Button {
                        showCorrection = true
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "tag").font(.title3).foregroundStyle(theme.accent)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(T(analysis.item.brand.isEmpty && analysis.item.size.isEmpty ? "result.labelHint.title" : analysis.item.brand.isEmpty ? "result.labelHint.brand" : "result.labelHint.size")).font(theme.font(.subheadline, weight: .semibold))
                                Text(T("result.labelHint.body")).font(theme.font(.caption)).foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: 0)
                            Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundStyle(.secondary)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .cardSurface()
                    }
                    .buttonStyle(.plain)
                }
                // Reihenfolge (Astra-Urteil 2): Foto und Teil, Verkaufsurteil, Spanne mit Herkunft, Einstellpreis als Wahl, Inserat.
                if showPrice {
                    VerdictCard(verdict: SellVerdict.judge(analysis))
                    priceCard
                }
                ListingCheckCard(
                    analysis: analysis,
                    price: listingPrice,
                    priceHint: showPrice,
                    canCorrect: canReanalyze,
                    confirmed: $confirmed,
                    platform: $platform,
                    edits: $edits,
                    onChange: { showCorrection = true },
                    onCopied: markCopied
                )
                .id("listing")
                if !analysis.tips.isEmpty { TipsCard(tips: analysis.tips) }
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
        .onAppear {
            // Nur für Belegbilder (`-shotOwnPrice 30`): eigener Preis gesetzt, damit „Dir bleiben“ zu sehen ist.
            let shotPrice = UserDefaults.standard.double(forKey: "shotOwnPrice")
            if shotPrice > 0, ownPrice == nil { setPrice(shotPrice, origin: .own) }
            // Nur für Belegbilder (`-shotScrollTo listing`): direkt zur Inseratskarte mit „Dir bleiben“-Rechnung.
            if UserDefaults.standard.string(forKey: "shotScrollTo") == "listing" {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { reader.scrollTo("listing", anchor: .top) }
            }
        }
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                if handedOver {
                    // Übergeben: sofort das nächste Teil (Stapel).
                    Button {
                        onRetake()
                    } label: {
                        Label(T("result.next.only"), systemImage: "camera.fill")
                    }
                    .buttonStyle(.primary)
                    // Falls die Plattform im Teilen-Menü fehlt oder das Foto nicht übernimmt: Foto in die Mediathek (obenauf),
                    // Text liegt in der Zwischenablage, dann direkt die Seite „Artikel einstellen“ öffnen.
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
                        .multilineTextAlignment(.center)
                } else {
                    // Ein Knopf: Angaben bestätigen, ablegen, Text kopieren, Teilen-Menü mit Foto und Text öffnen.
                    Button {
                        handOver()
                    } label: {
                        Label(T("result.handover", platform.name), systemImage: "square.and.arrow.up")
                            .lineLimit(1).minimumScaleFactor(0.85)
                    }
                    .buttonStyle(.primary)
                    Button {
                        saveOnly()
                        onRetake()
                    } label: {
                        Label(T("result.next"), systemImage: "camera")
                            .font(theme.font(.subheadline, weight: .semibold))
                    }
                    .tint(theme.accent)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(.bar)
        }
        .onAppear {
            platform = Selling.preselectedPlatform(lastUsed: lastPlatform, recommended: analysis.bestMarket)
        }
        .onChange(of: platform) { _, new in lastPlatform = new.rawValue }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background, handedOver { leftAfterHandover = true }
            if phase == .active, leftAfterHandover, let savedItem, savedItem.stage < .listed {
                leftAfterHandover = false
                askOnline = true
            }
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

    /// Ins Inserat kommt nur ein Preis, den der Verkäufer selbst festgelegt hat (die Tabelle ist nur grobe Orientierung).
    private var listingPrice: Double? {
        showPrice ? ownPrice : nil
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

    /// „Stimmt, an … übergeben“: zählt als Bestätigung aller Angaben durch den Verkäufer (Tipp auf den Knopf, der sie nennt).
    private func handOver() {
        Haptics.success()
        confirmed = Set(Selling.factsToConfirm(analysis).map(\.id))
        lastPlatform = platform.rawValue
        markCopied()
        if let savedItem {
            savedItem.marketplace = platform.rawValue
            try? context.save()
            applyOwnPrice()
        }
        let text = Selling.applying(edits, to: Selling.listing(analysis, for: platform, price: listingPrice, shipping: Selling.shipping), platform: platform)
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
                Button {
                    showStudio = true
                } label: {
                    Label(T("result.studio"), systemImage: "wand.and.stars")
                        .font(theme.font(.caption, weight: .semibold))
                }
                .tint(theme.accent)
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

    /// Preis-Karte (Runde 3 der Eichung): Die Tabelle traf einzelne Teile selten, darum ist die Zahl nur Orientierung.
    /// Hauptaktion ist der Beleg (verkaufte Artikel ansehen), danach legt der Verkäufer seinen Preis selbst fest.
    private var priceCard: some View {
        let estimate = analysis.price.normalized
        let currency = estimate.currency
        let own = Selling.ownComparables(for: analysis, in: allItems)
        return Card(padding: 20) {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("result.orientation")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                    Text(T("result.orientation.range", EstimateRange.text(low: estimate.low, high: estimate.high) { Money.format($0, currency: currency) }))
                        .font(theme.font(.title3, weight: .semibold))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(T("result.orientation.honest")).font(theme.font(.caption)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
                if !own.isEmpty {
                    Label(T("result.own", own.map { Money.format($0, currency: currency) }.joined(separator: ", ")), systemImage: "person.crop.circle.badge.checkmark")
                        .font(theme.font(.footnote, weight: .medium))
                        .fixedSize(horizontal: false, vertical: true)
                }
                // Beleg führt: verkaufte (nicht angebotene) Artikel mit fertig gefüllter Suche aus belegten Angaben.
                if let url = Marketplaces.ebay.searchURL(for: Selling.soldSearchQuery(analysis)) {
                    Link(destination: url) {
                        Label(T("result.soldProof"), systemImage: "checkmark.seal")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.primary)
                    Text(T("result.soldProof.query", Selling.soldSearchQuery(analysis)))
                        .font(theme.font(.caption)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Divider()
                if let ownPrice {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(ownPriceOrigin.label).font(theme.font(.caption)).foregroundStyle(.secondary)
                            Text(ownPriceOrigin.isConfirmed ? Money.format(ownPrice, currency: currency) : T("price.approx", Money.format(ownPrice, currency: currency)))
                                .font(.system(size: 28, weight: .bold, design: theme.fontDesign))
                                .foregroundStyle(theme.accent).monospacedDigit()
                        }
                        Spacer()
                        Button(T("result.ownPrice.change")) {
                            ownPriceText = ownPrice.formatted(.number.precision(.fractionLength(0...2)))
                            self.ownPrice = nil
                            priceFocused = true
                        }
                        .font(theme.font(.subheadline, weight: .semibold))
                        .tint(theme.accent)
                    }
                    .accessibilityElement(children: .combine)
                } else {
                    Text(T("result.ownPrice.title")).font(theme.font(.subheadline, weight: .semibold))
                    HStack(spacing: 10) {
                        TextField(T("result.ownPrice.placeholder"), text: $ownPriceText)
                            .keyboardType(.decimalPad)
                            .font(.system(size: 22, weight: .semibold, design: theme.fontDesign))
                            .focused($priceFocused)
                        Text(Locale.current.currencySymbol ?? "€").font(.title3).foregroundStyle(.secondary)
                        Button(T("result.ownPrice.take")) {
                            guard let value = Selling.parsePrice(ownPriceText) else { return }
                            setPrice(value, origin: .own)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(theme.accent)
                        .disabled(Selling.parsePrice(ownPriceText) == nil)
                    }
                    // Ein-Tipp-Wege, damit der schnelle Ablauf (Foto, Preis, Plattform, übergeben) ohne Tastatur geht.
                    FlowLayout(spacing: 8) {
                        if let mid = Selling.orientationPrice(analysis) {
                            Button {
                                setPrice(mid, origin: .orientation)
                            } label: {
                                Label(T("result.ownPrice.useOrientation", Money.format(mid, currency: currency)), systemImage: "arrow.down.circle")
                                    .font(theme.font(.subheadline, weight: .semibold))
                            }
                            .buttonStyle(.bordered)
                            .tint(theme.accent)
                        }
                        if let last = own.first {
                            Button {
                                setPrice(last, origin: .lastSale)
                            } label: {
                                Label(T("result.ownPrice.useLastSale", Money.format(last, currency: currency)), systemImage: "clock.arrow.circlepath")
                                    .font(theme.font(.subheadline, weight: .semibold))
                            }
                            .buttonStyle(.bordered)
                            .tint(theme.accent)
                        }
                    }
                    Text(T("result.ownPrice.hint")).font(theme.font(.caption)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                ReasonRow(T("reason.price"), because: Selling.priceReason(of: analysis), systemImage: "text.magnifyingglass")
                Text(Selling.priceSourceNote(of: analysis)).font(theme.font(.caption2)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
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
            let all = (try? context.fetch(FetchDescriptor<ClosetItem>())) ?? []
            Achievements.evaluate(items: all, badges: badges)
        }
        savedItem?.strategy = strategy
        showPlan = true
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
                .foregroundStyle(.orange)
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
                        .foregroundStyle(.orange)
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

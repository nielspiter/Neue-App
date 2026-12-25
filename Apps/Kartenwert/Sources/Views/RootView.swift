import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Binding var tab: String
    @State private var showScan = false
    /// Karte oder Münze; gemerkt, damit die Kamera so wieder aufgeht wie zuletzt.
    @AppStorage(ItemKind.storageKey) private var kindRaw = ItemKind.card.rawValue
    /// Nur für Bildschirmfotos (`-shotSheet listing | bundle | detail | coin | lookup`).
    @State private var shotSheet: String?
    @State private var shotCards: [CollectedCard] = []
    @State private var shotCoins: [CollectedCoin] = []

    @Query private var allCards: [CollectedCard]
    @Query private var allCoins: [CollectedCoin]

    private var kind: ItemKind { ItemKind(rawValue: kindRaw) ?? .card }

    var body: some View {
        KWShell(
            tabs: [
                ShellTab(id: "start", title: T("tab.start"), systemImage: "house") {
                    StartView(onScan: openScan)
                },
                ShellTab(id: "binder", title: T("tab.binder"), systemImage: "book.closed") {
                    BinderView(onScan: openScan)
                },
                ShellTab(id: "value", title: T("tab.value"), systemImage: "chart.bar") {
                    ValueView(onScan: openScan)
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanTitle: T("shell.identify"),
            // Leere Seiten haben selbst einen kräftigen Knopf; dann tritt der in der Leiste zurück.
            isQuiet: allCards.isEmpty && allCoins.isEmpty && tab != "profile",
            onScan: openScan
        )
        .badgeCelebration(store: badges)
        .onAppear(perform: prepareShots)
        .sheet(isPresented: Binding(get: { shotSheet != nil }, set: { if !$0 { shotSheet = nil } })) { shotContent }
        .fullScreenCover(isPresented: $showScan) {
            Group {
                switch kind {
                case .coin: coinScan
                case .card: cardScan
                }
            }
            .environment(\.theme, AppRecipe.scanTheme)
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            openScan()
        }
    }

    private func openScan() { showScan = true }

    private func finish(_ saved: Bool, _ close: () -> Void) {
        if saved { tab = "binder" }
        close()
    }

    private var cardScan: some View {
        ScanFlowView<CardAnalysis, CardResultView>(
            config: AppRecipe.scanConfig(
                answers: OnboardingStore.load(),
                alternateEntry: AlternateEntry(title: T("scan.toCoin")) { kindRaw = ItemKind.coin.rawValue }
            ),
            countsAsScan: { $0.isUsable },
            rejection: { output in
                output.isUsable ? nil : ScanRejection(title: T("result.none.title"), tip: output.note.isEmpty ? T("result.none.body") : output.note)
            },
            onClose: { showScan = false }
        ) { scan in
            CardResultView(image: scan.image, analysis: scan.output, isDemo: scan.isDemo, onRetake: scan.retake,
                           onDone: { saved in finish(saved, scan.close) })
        }
    }

    private var coinScan: some View {
        ScanFlowView<CoinAnalysis, CoinResultView>(
            config: AppRecipe.coinScanConfig(
                answers: OnboardingStore.load(),
                alternateEntry: AlternateEntry(title: T("scan.toCard")) { kindRaw = ItemKind.card.rawValue }
            ),
            countsAsScan: { $0.isUsable },
            rejection: { output in
                output.isUsable ? nil : ScanRejection(title: T("coin.none.title"), tip: output.note.isEmpty ? T("coin.none.body") : output.note)
            },
            onClose: { showScan = false }
        ) { scan in
            CoinResultView(image: scan.image, analysis: scan.output, isDemo: scan.isDemo, onRetake: scan.retake,
                           onDone: { saved in finish(saved, scan.close) })
        }
    }

    // MARK: Bildschirmfotos

    private func prepareShots() {
        if let start = ScreenshotSupport.startTab { tab = start }
        ScreenshotSupport.seedIfRequested(context: context, badges: badges)
        guard let sheet = ScreenshotSupport.sheet else { return }
        shotCards = (try? context.fetch(FetchDescriptor<CollectedCard>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)]))) ?? []
        shotCoins = (try? context.fetch(FetchDescriptor<CollectedCoin>())) ?? []
        shotSheet = sheet
    }

    @ViewBuilder
    private var shotContent: some View {
        switch shotSheet {
        case "bundle": BundleListingSheet(cards: shotCards)
        case "lookup": PriceLookupView()
        case "listing": if let card = shotCards.first { SingleListingSheet(card: card) }
        case "detail": if let card = shotCards.first { NavigationStack { CardDetailView(card: card) } }
        case "coin": if let coin = shotCoins.first { NavigationStack { CoinDetailView(coin: coin) } }
        default: EmptyView()
        }
    }
}

/// Menüleiste der App: vier gleich breite Reiter, in der Mitte der Kamera-Knopf in Kartenform mit den vier Winkeln. Undurchsichtig mit feiner Linie, damit
/// nie Inhalt durchscheint. Bei sehr großer Schrift nur Symbole; langes Drücken zeigt den Namen groß.
struct KWShell: View {
    let tabs: [ShellTab]
    @Binding var selection: String
    let scanTitle: String
    /// Kamera-Knopf nur als Umriss.
    var isQuiet = false
    let onScan: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var barHeight: CGFloat = 76

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selection) {
                ForEach(tabs) { tab in
                    tab.content
                        .safeAreaInset(edge: .bottom, spacing: 0) {
                            Color.clear.frame(height: barHeight).allowsHitTesting(false)
                        }
                        // Eigene Schriftgrößen werden beim Zeichnen berechnet; nach einem Wechsel im System neu zeichnen.
                        .id(typeSize)
                        .tag(tab.id)
                        .toolbar(.hidden, for: .tabBar)
                }
            }
            bar
                .background {
                    GeometryReader { proxy in
                        Color.clear.preference(key: KWBarHeightKey.self, value: proxy.size.height)
                    }
                }
        }
        .onPreferenceChange(KWBarHeightKey.self) { barHeight = $0 }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }

    private var bar: some View {
        let half = tabs.count / 2
        return HStack(alignment: .center, spacing: 0) {
            ForEach(Array(tabs.prefix(half))) { tabButton($0) }
            scanButton
            ForEach(Array(tabs.dropFirst(half))) { tabButton($0) }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(KWStyle.bg.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { KWHairline() }
    }

    private var scanButton: some View {
        Button {
            Haptics.tap()
            onScan()
        } label: {
            let shape = RoundedRectangle(cornerRadius: 9, style: .continuous)
            CaptureMark()
                .stroke(isQuiet ? KWStyle.fg : KWStyle.onFg, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                .frame(width: 24, height: 30)
                .frame(width: 42, height: 56)
                .background(isQuiet ? KWStyle.bg : KWStyle.fg, in: shape)
                .overlay { shape.strokeBorder(KWStyle.fg, lineWidth: isQuiet ? 1.5 : 0) }
                .frame(width: 72, height: 58)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(scanTitle)
        .accessibilityShowsLargeContentViewer { Label(scanTitle, systemImage: "camera.fill") }
    }

    private func tabButton(_ tab: ShellTab) -> some View {
        let isOn = selection == tab.id
        return Button {
            if !isOn { Haptics.tick() }
            selection = tab.id
        } label: {
            VStack(spacing: 3) {
                Image(systemName: tab.systemImage)
                    .symbolVariant(isOn ? .fill : .none)
                    .font(.system(size: 18, weight: isOn ? .semibold : .regular))
                if !typeSize.isAccessibilitySize {
                    Text(tab.title)
                        .font(KWStyle.body(11, weight: isOn ? .semibold : .medium, relativeTo: .caption2))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            .foregroundStyle(isOn ? KWStyle.fg : KWStyle.mute)
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
        .accessibilityShowsLargeContentViewer { Label(tab.title, systemImage: tab.systemImage) }
    }
}

/// Vier Winkel und eine Linse: das Zeichen auf dem Kamera-Knopf.
struct CaptureMark: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let arm = rect.width * 0.26, bend = rect.width * 0.12
        let corners: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [
            (rect.minX, rect.minY, 1, 1), (rect.maxX, rect.minY, -1, 1), (rect.minX, rect.maxY, 1, -1), (rect.maxX, rect.maxY, -1, -1)
        ]
        for (x, y, dx, dy) in corners {
            path.move(to: CGPoint(x: x, y: y + dy * arm))
            path.addLine(to: CGPoint(x: x, y: y + dy * bend))
            path.addQuadCurve(to: CGPoint(x: x + dx * bend, y: y), control: CGPoint(x: x, y: y))
            path.addLine(to: CGPoint(x: x + dx * arm, y: y))
        }
        let lens = rect.width * 0.36
        path.addEllipse(in: CGRect(x: rect.midX - lens / 2, y: rect.midY - lens / 2, width: lens, height: lens))
        return path
    }
}

private struct KWBarHeightKey: PreferenceKey {
    static let defaultValue: CGFloat = 76
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
}

/// Nur für automatische Bildschirmfotos (`-seedDemo YES -startTab value`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
    static var sheet: String? { UserDefaults.standard.string(forKey: "shotSheet") }
    /// Ergebnis mit unsicherer Erkennung bzw. mit offenem Blatt „Angaben ändern“.
    static var showsChoice: Bool { UserDefaults.standard.bool(forKey: "shotUnsure") }
    static var showsCorrection: Bool { UserDefaults.standard.bool(forKey: "shotEdit") }

    /// Bildschirmfotos mit offener Nahansicht (`-shotInspect corners`) oder offener Messung (`-shotMeasure YES`).
    static var inspectionPart: InspectionPart? { UserDefaults.standard.string(forKey: "shotInspect").flatMap { InspectionPart(rawValue: $0) } }
    static var showsMeasure: Bool { UserDefaults.standard.bool(forKey: "shotMeasure") }
    static var isShotScan: Bool { UserDefaults.standard.bool(forKey: "shotScan") }
    /// Gemessener Rand der Beispielkarte sample-1.jpg (54 und 42 von 945 Pixeln, 46 und 50 von 1.320).
    static let demoGuides = CenteringGuides(left: 54.0 / 945, right: 42.0 / 945, top: 46.0 / 1_320, bottom: 50.0 / 1_320)

    /// Freie Sätze der Beispiele in der Sprache der App.
    static func localized(_ analysis: CardAnalysis) -> CardAnalysis {
        var copy = analysis
        copy.condition.flaws = [T("demo.flaw")]
        return copy
    }

    static func localized(_ analysis: CoinAnalysis) -> CoinAnalysis {
        var copy = analysis
        copy.coin.country = T("demo.coin.country")
        copy.condition.wear = T("demo.coin.wear")
        copy.condition.scratches = ""
        copy.condition.toning = ""
        return copy
    }

    /// Beispiel-Marktpreis im Vorführmodus; die Quelle heißt sichtbar „Beispiel-Datenbank“.
    static var demoQuote: LiveQuote {
        LiveQuote(trend: 96, currency: "EUR", source: T("demo.source"), fetchedAt: .now, asOf: .now, low: 91, high: 102)
    }

    static var demoAnalysis: CardAnalysis? { decode("DemoCard") }
    static var demoCoin: CoinAnalysis? { decode("DemoCoin") }

    private static func decode<Value: Decodable>(_ name: String) -> Value? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json"), let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(Value.self, from: data)
    }

    /// Selbst erstelltes Beispielbild (Resources/DemoPhotos).
    static func photo(_ name: String) -> Data? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "jpg") else { return nil }
        return try? Data(contentsOf: url)
    }

    struct Sample {
        var image: Int
        var name: String
        var set = "Solara"
        var number: String
        var game = "other"
        var holo = false
        var grade = "near_mint"
        var quantity = 1
        var paid: Double = 0
        var storage = "sleeve"
        var market: Double = 0
        var own: Double = 0
        var isOpen = false
    }

    /// Erfundene Karten mit selbst erstellten Bildern: keine echten Karten, keine Marken.
    static let samples: [Sample] = [
        Sample(image: 1, name: "Pharos Ignis", number: "112/180", holo: true, paid: 60, storage: "toploader", market: 96),
        Sample(image: 6, name: "Mons Albus", number: "116/180", holo: true, market: 34),
        Sample(image: 3, name: "N° 9 Rookie", set: "Liga 96/97", number: "45", game: "sports", paid: 35, own: 43),
        Sample(image: 5, name: "Crystallum", number: "113/180", grade: "excellent", paid: 4, storage: "binder", market: 6.5),
        Sample(image: 7, name: "Vulcanus", number: "110/180", quantity: 4, storage: "binder", market: 2.2),
        Sample(image: 4, name: "Ventus Viridis", number: "117/180", quantity: 3, storage: "binder", market: 1.4),
        Sample(image: 2, name: "Lacus Stella", number: "114/180", storage: "binder"),
        Sample(image: 8, name: "Flammula", number: "109/180", quantity: 2, storage: "binder"),
        Sample(image: 9, name: "N° 1", set: "Liga 98/99", number: "12", game: "sports", grade: "good", storage: "binder", isOpen: true)
    ]

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        guard UserDefaults.standard.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<CollectedCard>())) ?? 0) == 0,
              let demo = demoAnalysis else { return }
        for (index, sample) in samples.enumerated() {
            insert(sample, index: index, demo: demo, context: context)
        }
        if let analysis = demoCoin {
            let coin = CollectedCoin(analysis: localized(analysis), photo: photo("demo-coin"))
            coin.createdAt = Date(timeIntervalSinceNow: -5 * 86_400)
            coin.ownPrice = 9
            coin.ownPriceAt = coin.createdAt
            context.insert(coin)
        }
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<CollectedCard>())) ?? []
        Achievements.evaluate(cards: all, badges: badges)
        badges.justUnlocked = nil
    }

    private static func insert(_ sample: Sample, index: Int, demo: CardAnalysis, context: ModelContext) {
        var analysis = demo
        analysis.card.name = sample.name
        analysis.card.nameEn = ""
        analysis.card.game = sample.game
        analysis.card.setName = sample.set
        analysis.card.number = sample.number
        analysis.card.variant = sample.holo ? "Holo" : ""
        analysis.condition.grade = sample.grade
        analysis.condition.flaws = index == 0 ? [T("demo.flaw")] : []
        analysis.searchQuery = ""
        // Ohne Schätzung: Die App zeigt keine.
        analysis.price = PriceEstimate(low: 0, typical: 0, high: 0, currency: "EUR")
        let card = CollectedCard(analysis: analysis, photo: photo("sample-\(sample.image)"))
        card.largePhoto = card.photo
        if index == 0 { card.centering = demoGuides }
        card.createdAt = Date(timeIntervalSinceNow: -Double(index * 3) * 86_400)
        card.quantity = sample.quantity
        card.purchasePrice = sample.paid
        card.storage = sample.storage
        card.isFavorite = index == 0
        card.forTrade = ["Vulcanus", "Ventus Viridis"].contains(sample.name)
        card.identityConfirmed = !sample.isOpen
        if sample.market > 0 {
            // Verlauf aus derselben Beispiel-Quelle, damit die Linie etwas zeigt.
            for monthsAgo in stride(from: 5, through: 0, by: -1) {
                let date = monthsAgo == 0 ? Date(timeIntervalSinceNow: -3_600)
                    : Calendar.current.date(byAdding: .month, value: -monthsAgo, to: .now) ?? .now
                let wave = [0, 0.03, 0.02, 0.07, 0.06, 0.11][monthsAgo]
                card.apply(LiveQuote(trend: sample.market * (1 - wave), currency: "EUR", source: T("demo.source"), fetchedAt: date, asOf: date,
                                     low: sample.market * (1 - wave) * 0.95, high: sample.market * (1 - wave) * 1.0625))
            }
        }
        if sample.own > 0 {
            card.ownPrice = sample.own
            card.ownPriceAt = Date(timeIntervalSinceNow: -2 * 86_400)
        }
        context.insert(card)
    }
}

import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "start"
    @State private var showScan = false
    /// Was die Kamera gerade bestimmt (Umschalter Karte · Münze auf der Startseite) und ob „Zustand schätzen“ gewählt ist.
    @State private var scanKind: ItemKind = .card
    @State private var scanForCondition = false
    @AppStorage(ItemKind.storageKey) private var kindRaw = ItemKind.card.rawValue
    /// Nur für Bildschirmfotos: Inserat-Blätter direkt zeigen (`-shotSheet listing` oder `bundle`).
    @State private var shotSheet: String?
    @State private var shotCards: [CollectedCard] = []

    var body: some View {
        // Eigene Menüleiste (`KWShell`, Kern-`TabShell` unverändert): Start · Sammlung · [runder Kamera-Knopf] · Wert · Profil
        // (Blindtest Claude Runde 3 Nr. 4: eine Hauptaktion, kein breiter Balken mehr).
        KWShell(
            tabs: [
                ShellTab(id: "start", title: T("tab.start"), systemImage: "list.bullet.rectangle") {
                    StartView(onScan: openScan, onOpenCollection: { tab = "binder" })
                },
                ShellTab(id: "binder", title: T("tab.binder"), systemImage: "book.closed") {
                    BinderView(onScan: { openScan(.card, false) })
                },
                ShellTab(id: "value", title: T("tab.value"), systemImage: "chart.bar") {
                    ValueView(onScan: { openScan(.card, false) })
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanTitle: T("shell.identify"),
            onScan: { openScan(ItemKind(rawValue: kindRaw) ?? .card, false) },
            // Im Profil kein Kamera-Knopf: dort wird nichts bestimmt.
            hidesScanOn: ["profile"]
        )
        .badgeCelebration(store: badges)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            if let sheet = ScreenshotSupport.sheet {
                shotCards = (try? context.fetch(FetchDescriptor<CollectedCard>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)]))) ?? []
                if !shotCards.isEmpty { shotSheet = sheet }
            }
        }
        .sheet(isPresented: Binding(get: { shotSheet != nil }, set: { if !$0 { shotSheet = nil } })) {
            if shotSheet == "bundle" {
                BundleListingSheet(cards: shotCards)
            } else if let first = shotCards.first {
                SingleListingSheet(card: first)
            }
        }
        .fullScreenCover(isPresented: $showScan) {
            if scanKind == .coin {
                ScanFlowView<CoinAnalysis, CoinResultView>(
                    config: AppRecipe.coinScanConfig(answers: OnboardingStore.load(), focusCondition: scanForCondition),
                    countsAsScan: { $0.isUsable },
                    rejection: { output in
                        output.isUsable ? nil : ScanRejection(title: T("coin.none.title"), tip: output.note.isEmpty ? T("coin.none.body") : output.note)
                    },
                    onClose: { showScan = false }
                ) { scan in
                    CoinResultView(
                        image: scan.image, analysis: scan.output, isDemo: scan.isDemo,
                        onRetake: scan.retake,
                        canReanalyze: scan.canReanalyze,
                        onCorrect: scan.reanalyze,
                        onDone: { saved in
                            if saved { tab = "binder" }
                            scan.close()
                        }
                    )
                }
            } else {
                ScanFlowView<CardAnalysis, CardResultView>(
                    config: AppRecipe.scanConfig(answers: OnboardingStore.load(), focusCondition: scanForCondition),
                    countsAsScan: { $0.isUsable },
                    rejection: { output in
                        output.isUsable ? nil : ScanRejection(title: T("result.none.title"), tip: output.note.isEmpty ? T("result.none.body") : output.note)
                    },
                    onClose: { showScan = false }
                ) { scan in
                    CardResultView(
                        image: scan.image, analysis: scan.output, isDemo: scan.isDemo,
                        onRetake: scan.retake,
                        canReanalyze: scan.canReanalyze,
                        onCorrect: scan.reanalyze,
                        onDone: { saved in
                            if saved { tab = "binder" }
                            scan.close()
                        }
                    )
                }
            }
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            // Erstes Foto nach der Begrüßung und Bildschirmfotos: die auf der Startseite gewählte Art (Karte oder Münze).
            openScan(ItemKind(rawValue: kindRaw) ?? .card, false)
        }
    }

    private func openScan(_ kind: ItemKind, _ forCondition: Bool) {
        scanKind = kind
        scanForCondition = forCondition
        showScan = true
    }
}

/// Menüleiste der App: vier gleich breite Reiter (Symbol + Wort), in der Mitte ein runder Kamera-Knopf zum Bestimmen.
/// Undurchsichtig, damit nie Inhalt unter der Schrift liegt; bei Bedienungshilfe-Größen nur Symbole (VoiceOver liest den Namen).
struct KWShell: View {
    let tabs: [ShellTab]
    @Binding var selection: String
    let scanTitle: String
    let onScan: () -> Void
    /// Reiter, auf denen der Kamera-Knopf fehlt (z. B. Profil).
    var hidesScanOn: Set<String> = []
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var barHeight: CGFloat = 120

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selection) {
                ForEach(tabs) { tab in
                    tab.content
                        .safeAreaInset(edge: .bottom, spacing: 0) {
                            Color.clear.frame(height: barHeight).allowsHitTesting(false)
                        }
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
        // Runder Kamera-Knopf 56 pt mitten in der Menüleiste statt des breiten Balkens darüber (Blindtest Claude Runde 3 Nr. 4).
        let half = tabs.count / 2
        return HStack(alignment: .center, spacing: 0) {
            ForEach(Array(tabs.prefix(half))) { tab in
                tabButton(tab)
            }
            scanButton
            ForEach(Array(tabs.dropFirst(half))) { tab in
                tabButton(tab)
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 6)
        .background {
            // Statt harter Kante ein weicher Übergang: 24 pt Verlauf vom Bildschirmgrund 0 % auf 100 % über der Leiste.
            VStack(spacing: 0) {
                LinearGradient(colors: [KWStyle.bg.opacity(0), KWStyle.bg], startPoint: .top, endPoint: .bottom)
                    .frame(height: 24)
                KWStyle.bg
            }
            .padding(.top, -24)
            .ignoresSafeArea(edges: .bottom)
            .allowsHitTesting(false)
        }
    }

    /// Kamera-Knopf: Kreis 56 pt in Fast-Schwarz (dunkel hell), weißes Kamera-Symbol; im Profil nur ein gleich breiter
    /// Leerraum, damit die Reiter nicht springen. VoiceOver liest „Karte oder Münze bestimmen“.
    @ViewBuilder
    private var scanButton: some View {
        if hidesScanOn.contains(selection) {
            Color.clear
                .frame(width: 72, height: 56)
                .accessibilityHidden(true)
        } else {
            Button {
                Haptics.tap()
                onScan()
            } label: {
                Image(systemName: "camera.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(KWStyle.onFg)
                    .frame(width: 56, height: 56)
                    .background(KWStyle.fg, in: Circle())
                    .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 3)
                    .frame(width: 72, height: 56)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(scanTitle)
        }
    }

    private func tabButton(_ tab: ShellTab) -> some View {
        let isOn = selection == tab.id
        return Button {
            if !isOn { Haptics.tick() }
            selection = tab.id
        } label: {
            VStack(spacing: 3) {
                Image(systemName: tab.systemImage)
                    .font(.system(size: 18, weight: isOn ? .bold : .regular))
                if !typeSize.isAccessibilitySize {
                    Text(tab.title)
                        .font(KWStyle.body(11, weight: isOn ? .bold : .medium, relativeTo: .caption2))
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                        .minimumScaleFactor(0.85)
                }
                Capsule()
                    .fill(isOn ? KWStyle.ac : Color.clear)
                    .frame(width: 22, height: 3)
            }
            .foregroundStyle(isOn ? KWStyle.fg : KWStyle.mute)
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }
}

private struct KWBarHeightKey: PreferenceKey {
    static let defaultValue: CGFloat = 120
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab value`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
    static var sheet: String? { UserDefaults.standard.string(forKey: "shotSheet") }

    static var demoAnalysis: CardAnalysis? {
        guard let url = Bundle.main.url(forResource: "DemoCard", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(CardAnalysis.self, from: data)
    }

    /// Selbst erstelltes Beispielbild (Resources/DemoPhotos/sample-N.jpg).
    static func samplePhoto(_ number: Int) -> Data? {
        guard let url = Bundle.main.url(forResource: "sample-\(number)", withExtension: "jpg") else { return nil }
        return try? Data(contentsOf: url)
    }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<CollectedCard>())) ?? 0) == 0,
              let demo = demoAnalysis else { return }
        // Erfundene Beispielkarten mit selbst erstellten Bildern (Resources/DemoPhotos, keine echten Karten, keine Marken).
        // Name, Art, Set, Nummer, Schätzung, Zustand, Anzahl, Kaufpreis, Aufbewahrung, Marktpreis (0 = keiner)
        let samples: [(String, String, String, String, Double, String, Int, Double, String, Double)] = [
            ("Funkendrache", "other", "Glutküste", "112/180", 92, "near_mint", 1, 60, "toploader", 0),
            ("Sternenhüterin", "other", "Nachtschimmer", "NS-007", 38, "excellent", 1, 0, "sleeve", 0),
            ("Torjäger 1996, Rookie", "sports", "Saison 96/97", "45", 41, "near_mint", 1, 35, "sleeve", 43),
            ("Wiesenmaus", "other", "Grundset", "025/165", 1.5, "near_mint", 3, 0, "binder", 1.4),
            ("Kristallgolem", "other", "Grundset", "150/165", 6, "excellent", 1, 4, "binder", 6.5),
            ("Weißer Himmelsdrache", "other", "Legenden", "LG-001", 24, "good", 1, 0, "binder", 0),
            ("Feuerstoß", "other", "Meisterwerke", "117", 2.5, "near_mint", 4, 0, "binder", 2.2),
            ("Flämmchen", "other", "Grundset", "004/165", 0.6, "near_mint", 2, 0, "binder", 0),
            ("Torwart-Legende", "sports", "Saison 98/99", "12", 4, "good", 1, 0, "binder", 0)
        ]
        let calendar = Calendar(identifier: .gregorian)
        for (index, sample) in samples.enumerated() {
            var analysis = demo
            analysis.card.name = sample.0
            analysis.card.nameEn = sample.0
            analysis.card.game = sample.1
            analysis.card.setName = sample.2
            analysis.card.number = sample.3
            analysis.condition.grade = sample.5
            let factor = sample.4 / max(demo.price.typical, 0.01)
            analysis.price = PriceEstimate(low: demo.price.low * factor, typical: sample.4, high: demo.price.high * factor, currency: demo.price.currency)
            analysis.markets = demo.markets.map {
                MarketQuote(marketplace: $0.marketplace, low: $0.low * factor, typical: $0.typical * factor, high: $0.high * factor, sellDays: $0.sellDays, note: $0.note)
            }
            analysis.grading.gradedValue = demo.grading.gradedValue * factor
            let card = CollectedCard(analysis: analysis, photo: samplePhoto(index + 1))
            card.createdAt = Calendar.current.date(byAdding: .day, value: -index * 3, to: .now) ?? .now
            card.quantity = sample.6
            card.purchasePrice = sample.7
            card.storage = sample.8
            card.isFavorite = index == 0
            if sample.9 > 0 {
                // Verlauf der letzten Monate aus derselben (Beispiel-)Quelle, damit der Wertverlauf etwas zeigt.
                for monthsAgo in stride(from: 4, through: 1, by: -1) {
                    let date = calendar.date(byAdding: .month, value: -monthsAgo, to: .now) ?? .now
                    let drift = 1 - Double(monthsAgo) * (index % 2 == 0 ? 0.05 : 0.02)
                    card.apply(LiveQuote(trend: sample.9 * drift, currency: "EUR", source: T("demo.source"), fetchedAt: date))
                }
                card.apply(LiveQuote(trend: sample.9, currency: "EUR", source: T("demo.source"), fetchedAt: Date(timeIntervalSinceNow: -3_600)))
            }
            if index == 0 {
                // Dieselbe Karte wie im Beispiel-Ergebnis („Kein belegter Preis“): danach verkaufte Artikel angesehen
                // und den Preis selbst eingetragen. Nur damit ist sie belegt und das Inserat schlägt einen Preis vor.
                card.ownPrice = 95
                card.ownPriceAt = Date(timeIntervalSinceNow: -86_400)
            }
            if index == 1 {
                // Eigene Angabe aus verkauften Artikeln.
                card.ownPrice = 35
                card.ownPriceAt = Date(timeIntervalSinceNow: -2 * 86_400)
            }
            if index == samples.count - 1 {
                // Unsicher erkannt und noch nicht bestätigt: bleibt offen.
                card.identityConfirmed = false
            }
            context.insert(card)
        }
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<CollectedCard>())) ?? []
        Achievements.evaluate(cards: all, badges: badges)
        badges.justUnlocked = nil
    }
}

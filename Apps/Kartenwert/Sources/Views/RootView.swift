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
    /// Nur für Bildschirmfotos (`-shotSheet listing | bundle | detail | edition | coin | lookup`).
    @State private var shotSheet: String?
    @State private var shotCards: [CollectedCard] = []
    @State private var shotCoins: [CollectedCoin] = []

    private var kind: ItemKind { ItemKind(rawValue: kindRaw) ?? .card }

    var body: some View {
        Group {
            // Fotos einer Unterseite zeigen sie direkt: Ein Blatt über dem Start erschien nicht verlässlich.
            if shotSheet == nil { shell } else { shotContent }
        }
        .badgeCelebration(store: badges)
        .onAppear(perform: prepareShots)
        .fullScreenCover(isPresented: $showScan) {
            Group {
                switch kind {
                case .coin: coinScan
                case .card: if ScreenshotSupport.showsReading { heldScan } else { cardScan }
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

    private var shell: some View {
        KWShell(
            tabs: [
                ShellTab(id: "start", title: T("tab.start"), systemImage: "house") {
                    StartView(onScan: openScan)
                },
                ShellTab(id: "binder", title: T("tab.binder"), systemImage: "square.grid.2x2") {
                    BinderView(onScan: openScan)
                },
                ShellTab(id: "value", title: T("tab.value"), systemImage: "chart.xyaxis.line") {
                    ValueView(onScan: openScan)
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanTitle: T("shell.identify"),
            onScan: openScan
        )
    }

    private func openScan() { showScan = true }

    private func finish(_ saved: Bool, _ close: () -> Void) {
        if saved { tab = "binder" }
        close()
    }

    /// Umriss der Kamera mit dem Umschalter Karte oder Münze.
    private func captureFace(_ outline: CaptureFace.Outline) -> CaptureFace {
        CaptureFace(outline: outline, modes: [
            CaptureFace.Mode(title: T("kind.card"), isOn: outline == .card) { kindRaw = ItemKind.card.rawValue },
            CaptureFace.Mode(title: T("kind.coin"), isOn: outline == .circle) { kindRaw = ItemKind.coin.rawValue }
        ], freeWord: T("scan.freeWord"), freeCount: { T("scan.freeLeft", $0) }, dimsOutside: true)
    }

    private var cardScan: some View {
        ScanFlowView<CardAnalysis, CardResultView>(
            config: AppRecipe.scanConfig(
                answers: OnboardingStore.load(),
                face: captureFace(.card)
            ),
            countsAsScan: { $0.isUsable },
            rejection: { output in
                output.isUsable ? nil : ScanRejection(title: T("result.none.title"), tip: Valuation.remark(output.note).isEmpty ? T("result.none.body") : output.note)
            },
            onClose: { showScan = false }
        ) { scan in
            CardResultView(image: scan.image, analysis: scan.output, isDemo: scan.isDemo, onRetake: scan.retake,
                           onDone: { saved in finish(saved, scan.close) })
        }
    }

    /// Nur für Bildschirmfotos: Die Auswertung bleibt beim Lesen stehen.
    private var heldScan: some View {
        ScanFlowView<ScreenshotSupport.HeldAnswer, EmptyView>(
            config: AppRecipe.scanConfig(answers: OnboardingStore.load(), face: captureFace(.card)),
            countsAsScan: { _ in false },
            rejection: { _ in nil },
            onClose: { showScan = false }
        ) { _ in EmptyView() }
    }

    private var coinScan: some View {
        ScanFlowView<CoinAnalysis, CoinResultView>(
            config: AppRecipe.coinScanConfig(
                answers: OnboardingStore.load(),
                face: captureFace(.circle)
            ),
            countsAsScan: { $0.isUsable },
            rejection: { output in
                output.isUsable ? nil : ScanRejection(title: T("coin.none.title"), tip: Valuation.remark(output.note).isEmpty ? T("coin.none.body") : output.note)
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
        // Einmalig für Karten aus älteren Fassungen: Danach findet der Ordner auch Sets mit anderem Sprachnamen zusammen.
        for card in (try? context.fetch(FetchDescriptor<CollectedCard>())) ?? [] { card.fillBinderKeys() }
        for coin in (try? context.fetch(FetchDescriptor<CollectedCoin>())) ?? [] { coin.adoptOldConfirmation() }
        try? context.save()
        if ScreenshotSupport.showsRemoved,
           let card = (try? context.fetch(FetchDescriptor<CollectedCard>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])))?.first {
            RemovedPiece.shared.remove(card, from: context)
        }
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
        case "detail": if let card = shotCards.first(where: { $0.centering != nil }) ?? shotCards.first { ShotPage(.card(card)) }
        case "edition": if let card = shotCards.first(where: { !$0.identityConfirmed }) { ShotPage(.card(card)) }
        case "coin": if let coin = shotCoins.first { ShotPage(.coin(coin)) }
        case "history": ShotPage(.value(.history))
        default: EmptyView()
        }
    }
}

/// Eine Unterseite für Bildschirmfotos, mit demselben Zurück-Pfeil wie in der App.
private struct ShotPage: View {
    /// Die Unterseite liegt von Anfang an oben; die leere Seite darunter ist nie zu sehen.
    @State private var steps: CardSteps

    @MainActor
    init(_ step: CardStep) {
        let steps = CardSteps()
        steps.path = [step]
        _steps = State(initialValue: steps)
    }

    var body: some View {
        NavigationStack(path: $steps.path) {
            KWStyle.bg.ignoresSafeArea().cardSteps()
        }
        .environment(steps)
        .tint(KWStyle.fg)
    }
}

/// Menüleiste der App: vier Reiter mit Wort, in der Mitte die Kamera als dunkle Pille mit Wort. Undurchsichtig,
/// damit nie Inhalt durchscheint. Die Wörter wachsen nicht mit; langes Drücken zeigt sie groß.
struct KWShell: View {
    let tabs: [ShellTab]
    @Binding var selection: String
    let scanTitle: String
    let onScan: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // Untereinander statt übereinander: So endet jede Seite von selbst an der Leiste, nichts kann dahinter verschwinden.
        VStack(spacing: 0) {
            TabView(selection: $selection) {
                ForEach(tabs) { tab in
                    tab.content
                        // Eigene Schriftgrößen werden beim Zeichnen berechnet; nach einem Wechsel im System neu zeichnen.
                        .id(typeSize)
                        .tag(tab.id)
                        .toolbar(.hidden, for: .tabBar)
                }
            }
            .kwRemovedBar()
            bar
        }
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
        // Ohne Linie: Der Inhalt darüber blendet aus (`kwFade`).
        .background(KWStyle.bg.ignoresSafeArea(edges: .bottom))
    }

    private var scanButton: some View {
        Button {
            Haptics.tap()
            onScan()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "camera").font(.system(size: 17, weight: .medium))
                Text(T("shell.photo")).font(.system(size: 15, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.7)
            }
            .foregroundStyle(KWStyle.onFg)
            .padding(.horizontal, 8)
            .frame(width: 90, height: 50)
            .background(KWStyle.fg, in: Capsule())
            .frame(width: 98)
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
                    .symbolVariant(.none)
                    .font(.system(size: 19, weight: isOn ? .semibold : .regular))
                    .frame(height: 24)
                Text(tab.title)
                    .font(.system(size: 11, weight: isOn ? .semibold : .regular))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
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

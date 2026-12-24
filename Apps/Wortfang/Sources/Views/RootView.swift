import SwiftUI
import Combine
import PhotoCore

/// Hauptbereich mit eigener Fünfer-Leiste (SOLL P1): Heute · Szenen · [Fangen] · Wörter · Ich.
/// Eigene Leiste statt `TabShell`, weil die Kamera als fünfter Platz in der Mitte steht (TabShell nimmt höchstens vier Reiter
/// und setzt die Kamera bei `.floating` rechts daneben).
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(WortSpeicher.self) private var store
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard
    @Environment(\.scenePhase) private var scenePhase
    @Binding var tab: String
    @State private var showScan = false
    @State private var showRound = false
    @State private var openScene: SceneEntry?
    @MainActor private static var didPrepare = false

    private struct Platz: Identifiable {
        let id: String
        let titleKey: String
        let symbol: String
    }

    private var plaetze: [Platz] {
        [
            Platz(id: "today", titleKey: "tab.today", symbol: "list.bullet.rectangle"),
            Platz(id: "scenes", titleKey: "tab.scenes", symbol: "photo"),
            Platz(id: "catch", titleKey: "tab.catch", symbol: "viewfinder"),
            Platz(id: "words", titleKey: "tab.words", symbol: "archivebox"),
            Platz(id: "me", titleKey: "tab.me", symbol: "person.text.rectangle")
        ]
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                switch tab {
                case "scenes": ScenesView(onCatch: { showScan = true })
                case "words": WordsView()
                case "me": ProfileView()
                default: TodayView(onRound: { showRound = true }, onCatch: { showScan = true },
                                   onOpenScene: { openScene = $0 })
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            leiste
        }
        .wortGrund()
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<CaptureResult, CatchResultView>(
                config: AppRecipe.scanConfig(),
                countsAsScan: { $0.hasWords },
                rejection: { result in
                    result.hasWords ? nil : ScanRejection(tip: result.tip.isEmpty ? T("fang.reject.tip") : result.tip)
                },
                onClose: { showScan = false }
            ) { scan in
                CatchResultView(image: scan.image, result: scan.output, isDemo: scan.isDemo, onRetake: scan.retake) { saved in
                    scan.close()
                    if saved != nil { tab = "scenes" }
                }
            }
        }
        .fullScreenCover(isPresented: $showRound) {
            RoundView(onClose: { showRound = false })
        }
        .sheet(item: $openScene) { scene in
            NavigationStack { SceneDetailView(sceneID: scene.id, onFertig: { openScene = nil }) }
        }
        .reviewPrompt(core: core, isBusy: showScan || showRound)
        // Pflicht: öffnet die Kamera, wenn der Kern es verlangt (Bildschirmfotos `-shotScan YES`).
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
        .onAppear(perform: prepare)
        .onChange(of: target) { _, code in startpaket(code) }
        // Neuer Tag oder andere Zeitzone: beim Öffnen, um Mitternacht und nach dem Umstellen der Uhr.
        .onChange(of: scenePhase) { _, phase in if phase == .active { neuerStand() } }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: DispatchQueue.main)) { _ in
            neuerStand()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)
            .receive(on: DispatchQueue.main)) { _ in
            neuerStand()
        }
        .alert(store.speicherfehler ? T("store.failed.title") : T("store.damaged.title"), isPresented: Binding(
            get: { store.speicherfehler || store.beschaedigt },
            set: { if !$0 { store.hinweisGelesen() } }
        )) {
            Button(T("common.close"), role: .cancel) {}
        } message: {
            Text(store.speicherfehler ? T("store.failed.body") : T("store.damaged.body"))
        }
    }

    private func neuerStand() {
        store.aktualisiere()
        startpaket(target)
        Erinnerung.planen(geuebtHeute: store.roundsToday() > 0)
    }

    /// Startpaket anlegen und Übersetzungen an die Erklärsprache angleichen.
    private func startpaket(_ code: String) {
        store.ensureStarterPack(language: code, native: Erklaersprache.code(fuer: code))
        store.uebersetzeStartpaket(native: { Erklaersprache.code(fuer: $0) })
    }

    /// Fünf Plätze; der mittlere öffnet die Kamera und ist als einziger gefüllt (Mohnrot-Kapsel).
    /// Oben eine feine Linie, Grund weiß.
    private var leiste: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(plaetze) { platz in
                if platz.id == "catch" {
                    Button { showScan = true } label: {
                        VStack(spacing: 5) {
                            Image(systemName: platz.symbol)
                                .font(.system(size: 22, weight: .semibold))
                                .foregroundStyle(Stil.aufAkzent)
                                .frame(width: 58, height: 42)
                                .background(Capsule(style: .continuous).fill(Stil.akzent))
                            Text(T(platz.titleKey))
                                .font(.caption2.weight(.medium))
                                .foregroundStyle(Stil.tinte)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        .frame(minWidth: 72, maxWidth: .infinity)
                        .padding(.top, -2)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("tab.catch.a11y"))
                } else {
                    let aktiv = tab == platz.id
                    Button {
                        if !aktiv { Haptics.tick() }
                        tab = platz.id
                    } label: {
                        VStack(spacing: 5) {
                            Image(systemName: platz.symbol)
                                .font(.system(size: 20, weight: aktiv ? .bold : .regular))
                                .frame(height: 26)
                                .overlay(alignment: .topTrailing) {
                                    if platz.id == "words" && zuPruefen > 0 { zahlAmReiter(zuPruefen) }
                                }
                            Text(T(platz.titleKey))
                                .font(.caption2.weight(.medium))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        .foregroundStyle(aktiv ? Stil.tinte : Stil.leise)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(platz.id == "words" && zuPruefen > 0
                        ? T(platz.titleKey) + ", " + T("words.tab.review", zuPruefen) : T(platz.titleKey))
                    .accessibilityAddTraits(aktiv ? .isSelected : [])
                }
            }
        }
        .padding(.top, 8)
        .padding(.horizontal, 4)
        .background(Stil.karte.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Stil.linie).frame(height: Stil.haar) }
        // Wie die Leiste von iOS: Die Beschriftung wächst nur begrenzt mit, sonst brechen die Namen mitten im Wort.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    /// Vorschläge, die auf das OK warten.
    private var zuPruefen: Int { store.words(language: target).filter(\.needsReview).count }

    private func zahlAmReiter(_ zahl: Int) -> some View {
        Text("\(min(zahl, 99))")
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(Stil.aufAkzent)
            .padding(.horizontal, 5)
            .frame(minWidth: 17, minHeight: 17)
            .background(Capsule().fill(Stil.akzent))
            .offset(x: 11, y: -4)
            .accessibilityHidden(true)
    }

    /// Startpaket anlegen; für Bildschirmfotos (`-seedDemo YES`, `-startTab words`, `-shotOpen round|scene|starter`) Beispieldaten.
    private func prepare() {
        store.hauptbereichOffen()
        startpaket(Lernsprache.code)
        guard !Self.didPrepare else { return }
        Self.didPrepare = true
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab") { tab = start }
        if defaults.bool(forKey: "seedDemo") { DemoDaten.seed(store) }
        switch defaults.string(forKey: "shotOpen") {
        case "round": showRound = true
        case "scene": openScene = store.sceneList(language: Lernsprache.code).first
        case "starter": openScene = store.sceneList(language: Lernsprache.code).first { $0.isStarter }
        default: break
        }
    }
}

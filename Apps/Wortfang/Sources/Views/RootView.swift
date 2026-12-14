import SwiftUI
import PhotoCore

/// Hauptbereich mit eigener Fünfer-Leiste (SOLL P1): Heute · Szenen · [Fangen] · Wörter · Ich.
/// Eigene Leiste statt `TabShell`, weil die Kamera als fünfter Platz in der Mitte steht (TabShell nimmt höchstens vier Reiter
/// und setzt die Kamera bei `.floating` rechts daneben).
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(WortSpeicher.self) private var store
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard
    @State private var tab = "today"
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
            Platz(id: "today", titleKey: "tab.today", symbol: "sun.min"),
            Platz(id: "scenes", titleKey: "tab.scenes", symbol: "photo.on.rectangle"),
            Platz(id: "catch", titleKey: "tab.catch", symbol: "camera.viewfinder"),
            Platz(id: "words", titleKey: "tab.words", symbol: "character.book.closed"),
            Platz(id: "me", titleKey: "tab.me", symbol: "person")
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
            NavigationStack { SceneDetailView(sceneID: scene.id) }
        }
        .reviewPrompt(core: core, isBusy: showScan || showRound)
        // Pflicht: öffnet die Kamera, wenn der Kern es verlangt (Bildschirmfotos `-shotScan YES`).
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
        .onAppear(perform: prepare)
        .onChange(of: target) { _, code in
            store.ensureStarterPack(language: code, native: AppSprache.code)
        }
    }

    /// Fünf gleich breite Plätze; der mittlere öffnet die Kamera und ist als einziger gefüllt.
    private var leiste: some View {
        HStack(alignment: .bottom, spacing: 0) {
            ForEach(plaetze) { platz in
                if platz.id == "catch" {
                    Button { showScan = true } label: {
                        VStack(spacing: 4) {
                            Image(systemName: platz.symbol)
                                .font(.system(size: 22, weight: .semibold))
                                .foregroundStyle(Stil.aufAkzent)
                                .frame(width: 56, height: 40)
                                .background(RoundedRectangle(cornerRadius: Stil.radius, style: .continuous).fill(Stil.akzent))
                            Text(T(platz.titleKey))
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(Stil.akzent)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .frame(maxWidth: .infinity, minHeight: 60)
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
                        VStack(spacing: 4) {
                            Image(systemName: platz.symbol)
                                .font(.system(size: 20, weight: aktiv ? .semibold : .regular))
                                .frame(height: 26)
                            Text(T(platz.titleKey))
                                .font(.caption2.weight(aktiv ? .bold : .medium))
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                            // Aktiver Platz: kurzer Strich wie ein Karteireiter.
                            Rectangle()
                                .fill(aktiv ? Stil.akzent : Color.clear)
                                .frame(width: 18, height: 3)
                        }
                        .foregroundStyle(aktiv ? Stil.tinte : Stil.leise)
                        .frame(maxWidth: .infinity, minHeight: 60)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T(platz.titleKey))
                    .accessibilityAddTraits(aktiv ? .isSelected : [])
                }
            }
        }
        .padding(.top, 6)
        .padding(.horizontal, 4)
        .background(Stil.karte.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Stil.linie).frame(height: 1) }
    }

    /// Startpaket anlegen; für Bildschirmfotos (`-seedDemo YES`, `-startTab words`, `-shotOpen round|scene`) Beispieldaten.
    private func prepare() {
        store.ensureStarterPack(language: Lernsprache.code, native: AppSprache.code)
        guard !Self.didPrepare else { return }
        Self.didPrepare = true
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab") { tab = start }
        if defaults.bool(forKey: "seedDemo") { DemoDaten.seed(store) }
        switch defaults.string(forKey: "shotOpen") {
        case "round": showRound = true
        case "scene": openScene = store.sceneList(language: Lernsprache.code).first
        default: break
        }
    }
}

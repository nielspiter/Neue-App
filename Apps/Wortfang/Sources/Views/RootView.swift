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
            store.ensureStarterPack(language: code, native: Erklaersprache.code)
        }
    }

    /// Fünf Plätze mit Versalien-Beschriftung; der mittlere öffnet die Kamera und ist als einziger gefüllt
    /// (Prägeband-Blau mit Tinte-Rand). Oben eine 2-pt-Linie statt Schatten.
    private var leiste: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(plaetze) { platz in
                if platz.id == "catch" {
                    Button { showScan = true } label: {
                        VStack(spacing: 5) {
                            Image(systemName: platz.symbol)
                                .font(.system(size: 22, weight: .semibold))
                                .foregroundStyle(Stil.aufAkzent)
                                .frame(width: 62, height: 46)
                                .background(Rectangle().fill(Stil.akzent))
                                .overlay(Rectangle().stroke(Stil.linie, lineWidth: Stil.strich))
                            Text(T(platz.titleKey))
                                .schrift(.etikett)
                                .foregroundStyle(Stil.tinte)
                                .lineLimit(2)
                                .multilineTextAlignment(.center)
                                .minimumScaleFactor(0.8)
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
                            Text(T(platz.titleKey))
                                .schrift(.etikett)
                                .lineLimit(2)
                                .multilineTextAlignment(.center)
                                .minimumScaleFactor(0.8)
                        }
                        .foregroundStyle(aktiv ? Stil.tinte : Stil.leise)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T(platz.titleKey))
                    .accessibilityAddTraits(aktiv ? .isSelected : [])
                }
            }
        }
        .padding(.top, 8)
        .padding(.horizontal, 4)
        .background(Stil.papier.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Stil.linie).frame(height: Stil.strich) }
    }

    /// Startpaket anlegen; für Bildschirmfotos (`-seedDemo YES`, `-startTab words`, `-shotOpen round|scene`) Beispieldaten.
    private func prepare() {
        store.ensureStarterPack(language: Lernsprache.code, native: Erklaersprache.code)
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

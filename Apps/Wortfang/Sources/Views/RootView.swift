import SwiftUI
import Combine
import PhotoCore

/// Hauptbereich mit eigener Fünfer-Leiste (SOLL P1): Heute · Fotos · [Kamera] · Wörter · Ich.
/// Eigene Leiste statt `TabShell`, weil die Kamera als fünfter Platz in der Mitte steht (TabShell nimmt höchstens vier Reiter
/// und setzt die Kamera bei `.floating` rechts daneben).
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(WortSpeicher.self) private var store
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard
    @AppStorage(AppRecipe.levelKey) private var niveau = "beginner"
    @AppStorage(Reise.datumKey) private var reiseDatum: Double = 0
    @Environment(\.scenePhase) private var scenePhase
    @Binding var tab: String
    @State private var showScan = false
    @State private var runde: RundenStart?
    @State private var openScene: SceneEntry?
    /// Eben gesicherte Wörter, die man gleich üben kann.
    @State private var frisch: [UUID] = []
    @MainActor private static var didPrepare = false

    private struct Platz: Identifiable {
        let id: String
        let titleKey: String
        let symbol: String
    }

    /// Offene Runde: die des Tages oder eine freiwillige.
    private struct RundenStart: Identifiable {
        let id = UUID()
        let freiwillig: Bool
        var neueWoerter: [UUID] = []
        /// Nur die Wörter eines Orts von „Heute“; leer = die ganze Runde.
        var nur: [UUID] = []
    }

    private var plaetze: [Platz] {
        [
            Platz(id: "today", titleKey: "tab.today", symbol: "calendar"),
            Platz(id: "scenes", titleKey: "tab.scenes", symbol: "photo"),
            Platz(id: "catch", titleKey: "tab.catch.a11y", symbol: "camera"),
            Platz(id: "words", titleKey: "tab.words", symbol: "text.alignleft"),
            Platz(id: "me", titleKey: "tab.me", symbol: "person")
        ]
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                switch tab {
                case "scenes": ScenesView(onCatch: { showScan = true })
                case "words": WordsView(onRound: { runde = RundenStart(freiwillig: false) }, onCatch: { showScan = true })
                case "me": ProfileView()
                default: TodayView(onRound: { runde = RundenStart(freiwillig: $0, nur: $1) }, onCatch: { showScan = true },
                                   onOpenScene: { openScene = $0 })
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            if !frisch.isEmpty { jetztUeben }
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
                    if let saved {
                        tab = "scenes"
                        frisch = saved.words.filter(\.wiederholbar).map(\.id)
                    }
                }
            }
        }
        .fullScreenCover(item: $runde) { start in
            RoundView(neueWoerter: start.neueWoerter, freiwillig: start.freiwillig, nur: start.nur, onClose: { runde = nil })
        }
        .sheet(item: $openScene) { scene in
            NavigationStack { SceneDetailView(sceneID: scene.id, onFertig: { openScene = nil }) }
        }
        .reviewPrompt(core: core, isBusy: showScan || runde != nil)
        // Pflicht: öffnet die Kamera, wenn der Kern es verlangt (Bildschirmfotos `-shotScan YES`).
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
        .onAppear(perform: prepare)
        .onChange(of: target) { _, code in
            frisch = []
            startpaket(code)
        }
        // Anderes Niveau oder eine Reise: Dazu gehören andere Szenen des Startpakets.
        .onChange(of: niveau) { _, _ in startpaket(target) }
        .onChange(of: reiseDatum) { _, _ in startpaket(target) }
        // Nach einer Runde: Sind die meisten Wörter geübt, kommen die nächsten Szenen dazu.
        .onChange(of: store.rundenTage.count) { _, _ in startpaket(target) }
        // Neuer Tag oder andere Zeitzone: beim Öffnen, um Mitternacht und nach dem Umstellen der Uhr.
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            neuerStand()
            store.nachholen()
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: DispatchQueue.main)) { _ in
            neuerStand()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)
            .receive(on: DispatchQueue.main)) { _ in
            neuerStand()
        }
        .onChange(of: brauchtHinweis, initial: true) { _, braucht in if braucht { Speicherhinweis.zeigen(store) } }
    }

    /// Nicht mitten in der Runde: Dort käme er nach jeder Antwort wieder. Danach sofort.
    private var brauchtHinweis: Bool { runde == nil && (store.speicherfehler || store.beschaedigt) }

    /// Nach dem Sichern: ein Knopf für eine kurze Übung mit genau diesen Wörtern, wegtippbar.
    private var jetztUeben: some View {
        HStack(spacing: 10) {
            Button(TN("new.practice", min(frisch.count, RundenPlan.neuHoechstens))) {
                Haptics.tap()
                runde = RundenStart(freiwillig: false, neueWoerter: frisch)
                frisch = []
            }
            .buttonStyle(WortTaste())
            RundKnopf(symbol: "xmark", ansage: T("common.close")) { frisch = [] }
        }
        .padding(.horizontal, Stil.rand)
        .padding(.vertical, 8)
    }

    private func neuerStand() {
        store.aktualisiere()
        startpaket(target)
        Erinnerung.planen(geuebtHeute: store.roundsToday() > 0)
    }

    /// Startpaket anlegen und Übersetzungen an die Erklärsprache angleichen.
    private func startpaket(_ code: String) {
        let reise = Reise.datum().map { Reise.stehtAn($0, now: store.jetzt) } ?? false
        store.ensureStarterPack(language: code, native: Erklaersprache.code(fuer: code), niveau: niveau, reise: reise)
        store.uebersetzeStartpaket(native: { Erklaersprache.code(fuer: $0) })
    }

    /// Fünf Plätze; der mittlere öffnet die Kamera. Er ist grau hinterlegt, denn Rot heißt nur „fehlt heute“.
    private var leiste: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(plaetze) { platz in
                if platz.id == "catch" { kamera(platz) } else { reiter(platz) }
            }
        }
        .padding(.top, 7)
        .padding(.horizontal, 6)
        .background(Stil.papier.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Haarlinie() }
        // Wie die Leiste von iOS: Die Beschriftung wächst nur begrenzt mit, sonst brechen die Namen mitten im Wort.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    private func kamera(_ platz: Platz) -> some View {
        Button { showScan = true } label: {
            Image(systemName: platz.symbol)
                .font(.system(size: 21, weight: .medium))
                .foregroundStyle(Stil.tinte)
                .frame(width: 60, height: 44)
                .background(Capsule(style: .continuous).fill(Stil.flaeche))
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("tab.catch.a11y"))
    }

    private func reiter(_ platz: Platz) -> some View {
        let aktiv = tab == platz.id
        let offen = platz.id == "words" ? zuPruefen : 0
        return Button {
            if !aktiv { Haptics.tick() }
            tab = platz.id
        } label: {
            VStack(spacing: 3) {
                Image(systemName: platz.symbol)
                    .font(.system(size: 20, weight: aktiv ? .semibold : .regular))
                    .frame(height: 26)
                    .overlay(alignment: .topTrailing) { if offen > 0 { zahlAmReiter(offen) } }
                Text(T(platz.titleKey))
                    .font(.caption2.weight(aktiv ? .semibold : .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundStyle(aktiv ? Stil.tinte : Stil.leise)
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(offen > 0 ? T(platz.titleKey) + ", " + T("words.tab.review", offen) : T(platz.titleKey))
        .accessibilityAddTraits(aktiv ? .isSelected : [])
    }

    /// Vorschläge, die auf das OK warten.
    private var zuPruefen: Int { store.words(language: target).filter(\.needsReview).count }

    private func zahlAmReiter(_ zahl: Int) -> some View {
        Text("\(min(zahl, 99))")
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(Stil.aufTinte)
            .padding(.horizontal, 5)
            .frame(minWidth: 17, minHeight: 17)
            .background(Capsule().fill(Stil.tinte))
            .offset(x: 11, y: -4)
            .accessibilityHidden(true)
    }

    /// Startpaket anlegen; für Bildschirmfotos (`-seedDemo YES`, `-startTab words`, `-shotOpen round|teil|scene|starter|sub`) Beispieldaten.
    private func prepare() {
        store.hauptbereichOffen()
        startpaket(Lernsprache.code)
        guard !Self.didPrepare else { return }
        Self.didPrepare = true
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab") { tab = start }
        #if DEBUG
        // Ersetzt eigene Fotos durch Beispiele: nur in der Entwicklerfassung (Fotoläufe).
        if defaults.bool(forKey: "seedDemo") {
            DemoDaten.seed(store)
            if defaults.string(forKey: "shotHeute") == "fertig" { DemoDaten.uebeHeute(store) }
        }
        #endif
        switch defaults.string(forKey: "shotOpen") {
        case "round": runde = RundenStart(freiwillig: false)
        #if DEBUG
        case "teil":
            let stand: Tagesstand = store.stand(language: Lernsprache.code, minuten: DemoDaten.minuten)
            let orte: [HeuteOrt] = HeuteAuswahl.orte(stand.runde, in: store.sceneList(language: Lernsprache.code))
            runde = RundenStart(freiwillig: false, nur: orte.first?.woerter.map(\.id) ?? [])
        #endif
        case "scene": openScene = store.sceneList(language: Lernsprache.code).first
        case "starter": openScene = store.sceneList(language: Lernsprache.code).first { $0.isStarter }
        case "sub": core.isPaywallPresented = true
        default: break
        }
    }
}

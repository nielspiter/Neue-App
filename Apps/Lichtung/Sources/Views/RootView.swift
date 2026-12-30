import Combine
import SwiftUI
import PhotoCore

/// Einstieg: Begrüßung, Fotozugriff, dann die App. Die Bezahlseite ist eine eigene (`SaldoPaywall`), darum nicht über `CoreRoot`.
struct AppRoot: View {
    @Environment(CoreServices.self) private var core
    @AppStorage(IntroStage.key) private var stage = IntroStage.questions

    var body: some View {
        @Bindable var core = core
        Group {
            if stage == IntroStage.questions {
                IntroView { withAnimation(.easeInOut) { stage = IntroStage.access } }
            } else if stage == IntroStage.access {
                AccessView(onContinue: { withAnimation(.easeInOut) { stage = IntroStage.done } })
            } else {
                RootView()
            }
        }
        .tint(LStyle.link)
        .shotCurtain()
        .task { await ShotCurtain.shared.giveUp() }
        .fullScreenCover(isPresented: $core.isPaywallPresented) {
            SaldoPaywall { core.isPaywallPresented = false }
        }
        // Text wächst bis 194 %. Darüber stünde auf einem iPhone nur noch ein Wort je Zeile.
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
}

/// Menü: FotoSaldo, Serien, Durchgang, Ich. Unterseiten zeigen es nicht.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(LibraryStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    @State private var startPath: [StartRoute] = []
    @State private var seriesPath: [StartRoute] = []
    @State private var mePath: [MeRoute] = []
    /// Schon geöffnete Seiten bleiben im Hintergrund stehen, damit sie ihre Stelle behalten.
    @State private var opened: Set<String> = []

    private var isOnMainPage: Bool {
        switch store.tab {
        case "series": return seriesPath.isEmpty
        case "me": return mePath.isEmpty
        default: return startPath.isEmpty
        }
    }

    var body: some View {
        @Bindable var store = store
        VStack(spacing: 0) {
            // Kein `TabView`: Dessen Leiste stand beim Start kurz als leere helle Kapsel über dem eigenen Menü, bevor sie sich ausblenden
            // ließ (Prüfung 28.12.2026, G1).
            ZStack {
                main("start") { StartView(path: $startPath, onPass: { store.showsPass = true }) }
                main("series") { SeriesTab(path: $seriesPath) }
                main("me") { MeView(path: $mePath) }
            }
            .onChange(of: store.tab, initial: true) { _, tab in opened.insert(tab) }
            if isOnMainPage { MenuRow(selection: $store.tab, onPass: { store.showsPass = true }) }
        }
        .background(LStyle.bg.ignoresSafeArea())
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .fullScreenCover(isPresented: $store.showsPass) {
            PassView(onClose: { store.showsPass = false })
                .environment(store)
                .environment(core)
        }
        .lichtSheets(active: !store.showsPass)
        .reviewPrompt(core: core, isBusy: store.showsPass)
        .task { await store.refresh() }
        .task(id: offerDue) { await offerOnce() }
        // Zurück aus der Fotos-App oder den Einstellungen: abgleichen, bei neuen Bildern neu durchsehen.
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await store.refresh() } }
        }
        // Die App ist um Mitternacht offen.
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in store.dayChanged() }
        #if DEBUG
        .task { await UITestSupport.scrollDownIfAsked() }
        .overlay(alignment: .top) { if UITestSupport.isOn { UITestPanel() } }
        #endif
        .onAppear(perform: openForPhoto)
    }

    /// Erstes Ergebnis steht auf dem Start und nichts anderes ist offen. In Prüf-Läufen kommt das Angebot nicht von selbst.
    private var offerDue: Bool {
        #if DEBUG
        if UITestSupport.isOn || UserDefaults.standard.object(forKey: "shotStage") != nil { return false }
        #endif
        // Erst der billige Blick auf den Merker: Die Funde zu zählen lohnt nur vor dem ersten Angebot.
        if store.isDemo || UserDefaults.standard.bool(forKey: FirstOffer.key) { return false }
        let isElsewhere = store.showsPass || store.tab != "start" || !startPath.isEmpty
        let hasSheet = store.limitReached || store.lastDeletion != nil || store.wipe != nil
        return FirstOffer.isDue(hasAccess: core.purchases.hasAccess, proposed: store.report?.proposedCount ?? 0,
                                isScanning: store.isScanning, isBusy: isElsewhere || hasSheet)
    }

    private func offerOnce() async {
        guard offerDue else { return }
        // Abo-Stand und Preis von Apple abwarten: kein Angebot an Abonnenten und keines ohne Preis.
        await core.purchases.refreshEntitlements()
        await core.purchases.loadProducts()
        guard !Task.isCancelled, offerDue, core.purchases.yearly != nil else { return }
        FirstOffer.markShown()
        core.isPaywallPresented = true
    }

    /// Eine Hauptseite: entsteht beim ersten Öffnen, danach nur noch aus- und eingeblendet.
    @ViewBuilder private func main<Page: View>(_ id: String, @ViewBuilder page: () -> Page) -> some View {
        let isOn = store.tab == id
        if isOn || opened.contains(id) {
            page()
                .opacity(isOn ? 1 : 0)
                .allowsHitTesting(isOn)
                .accessibilityHidden(!isOn)
                .environment(\.isPageShown, isOn)
        }
    }

    /// Startargument für Bildschirmfotos: gleich die richtige Seite öffnen (den Reiter wählt schon `LibraryStore`).
    private func openForPhoto() {
        switch ScreenshotSupport.startTab {
        case "expired": startPath = [.area(.expired)]
        case "videos": startPath = [.area(.videos)]
        case "duplicates": startPath = [.area(.duplicates)]
        case "old": startPath = [.area(.oldScreenshots)]
        case "blurry": startPath = [.area(.blurry)]
        case "marked": startPath = [.marked]
        case "serie":
            if let first = store.report?.series.first { seriesPath = [.series(first.id)] }
        case "about": mePath = [.about]
        case "pass": store.showsPass = true
        default: break
        }
    }
}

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
            TabView(selection: $store.tab) {
                StartView(path: $startPath, onPass: { store.showsPass = true })
                    .toolbar(.hidden, for: .tabBar).tag("start")
                SeriesTab(path: $seriesPath)
                    .toolbar(.hidden, for: .tabBar).tag("series")
                MeView(path: $mePath)
                    .toolbar(.hidden, for: .tabBar).tag("me")
            }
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

    /// Startargument für Bildschirmfotos: gleich die richtige Seite öffnen.
    private func openForPhoto() {
        switch ScreenshotSupport.startTab {
        case "expired": startPath = [.area(.expired)]
        case "videos": startPath = [.area(.videos)]
        case "duplicates": startPath = [.area(.duplicates)]
        case "old": startPath = [.area(.oldScreenshots)]
        case "marked": startPath = [.marked]
        case "series": store.tab = "series"
        case "serie":
            store.tab = "series"
            if let first = store.report?.series.first { seriesPath = [.series(first.id)] }
        case "me": store.tab = "me"
        case "about":
            store.tab = "me"
            mePath = [.about]
        case "pass": store.showsPass = true
        default: break
        }
    }
}

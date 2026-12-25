import Combine
import SwiftUI
import PhotoCore

/// Einstieg: Begrüßung, Fotozugriff, dann die App. Die Bezahlseite ist eine eigene (`StatementPaywall`), darum nicht über `CoreRoot`.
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
        .tint(LStyle.ac)
        .fullScreenCover(isPresented: $core.isPaywallPresented) {
            StatementPaywall { core.isPaywallPresented = false }
        }
    }
}

/// Menü: FotoSaldo · Abgelaufen · Durchgang · Serien · Ich.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(LibraryStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        @Bindable var store = store
        VStack(spacing: 0) {
            TabView(selection: $store.tab) {
                StartView(onPass: { store.showsPass = true })
                    .toolbar(.hidden, for: .tabBar).tag("start")
                NavigationStack {
                    if store.hasAccess { ExpiredView() } else { AccessView() }
                }
                .toolbar(.hidden, for: .tabBar).tag("expired")
                SeriesTab()
                    .toolbar(.hidden, for: .tabBar).tag("series")
                MeView()
                    .toolbar(.hidden, for: .tabBar).tag("me")
            }
            MenuRow(selection: $store.tab, onPass: { store.showsPass = true })
        }
        .background(LStyle.bg.ignoresSafeArea())
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .tint(LStyle.ac)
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
        .onAppear {
            switch ScreenshotSupport.startTab {
            case "expired": store.tab = "expired"
            case "series", "serie": store.tab = "series"
            case "me": store.tab = "me"
            case "pass": store.showsPass = true
            default: break
            }
        }
    }
}

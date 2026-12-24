import Combine
import SwiftUI
import PhotoCore

/// Menü: Lichtung · Abgelaufen · [Durchgang] · Serien · Ich.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(LibraryStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        @Bindable var store = store
        TabShell(
            tabs: [
                ShellTab(id: "start", title: T("tab.start"), systemImage: "chart.bar") {
                    StartView(onPass: { store.showsPass = true })
                },
                ShellTab(id: "expired", title: T("tab.expired"), systemImage: "doc.text") {
                    NavigationStack {
                        Group { if store.hasAccess { ExpiredView() } else { AccessView() } }.dockPadded()
                    }
                },
                ShellTab(id: "series", title: T("tab.series"), systemImage: "square.stack") {
                    SeriesTab()
                },
                ShellTab(id: "me", title: T("tab.me"), systemImage: "person.crop.circle") {
                    MeView()
                }
            ],
            selection: $store.tab,
            scanLabel: T("tab.pass.label"),
            scanTitle: T("tab.pass"),
            onScan: { store.showsPass = true }
        )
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

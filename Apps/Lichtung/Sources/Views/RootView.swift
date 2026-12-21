import SwiftUI
import PhotoCore

/// Menü: Lichtung · Abgelaufen · [Durchgang] · Serien · Ich.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(LibraryStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    @State private var tab = "start"
    @State private var showPass = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "start", title: T("tab.start"), systemImage: "chart.bar") {
                    StartView(onPass: { showPass = true })
                },
                ShellTab(id: "expired", title: T("tab.expired"), systemImage: "doc.text") {
                    NavigationStack { gated { ExpiredView() }.dockPadded() }
                },
                ShellTab(id: "series", title: T("tab.series"), systemImage: "square.stack") {
                    SeriesTab()
                },
                ShellTab(id: "me", title: T("tab.me"), systemImage: "person.crop.circle") {
                    MeView()
                }
            ],
            selection: $tab,
            scanLabel: T("tab.pass.label"),
            scanTitle: T("tab.pass"),
            onScan: { showPass = true }
        )
        .tint(LStyle.ac)
        .fullScreenCover(isPresented: $showPass) {
            PassView(onClose: { showPass = false })
                .environment(store)
                .environment(core)
        }
        .lichtSheets(active: !showPass)
        .reviewPrompt(core: core, isBusy: showPass)
        .task { await store.refresh() }
        // Zurück aus der Fotos-App oder den Einstellungen: abgleichen, bei neuen Bildern neu durchsehen.
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await store.refresh() } }
        }
        #if DEBUG
        .overlay(alignment: .top) { if UITestSupport.isOn { UITestPanel() } }
        #endif
        .onAppear {
            switch ScreenshotSupport.startTab {
            case "expired": tab = "expired"
            case "series", "serie": tab = "series"
            case "me": tab = "me"
            case "pass": showPass = true
            default: break
            }
        }
    }

    @ViewBuilder
    private func gated<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        if store.hasAccess { content() } else { AccessView() }
    }
}

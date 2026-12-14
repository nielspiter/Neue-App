import SwiftUI

/// Apps auf dem Fernseher starten. Roku: Liste kommt vom Gerät selbst; Google TV: feste Liste bekannter Apps per Start-Link;
/// bei anderen Marken sagen wir das ehrlich und bieten Home + Tastatur an.
struct AppsView: View {
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @State private var apps: [TVApp] = []
    @State private var loading = false
    @State private var failed = false

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                PageTitle(text: T("tab.apps"))
                if let d = store.current, d.brand == .roku {
                    if loading { ProgressView().tint(Palette.accent).padding() }
                    if failed { ErrorBar(error: .notReachable) { nav.showCheck = true } }
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                        ForEach(apps) { app in
                            PultKey(app.name, height: 64) { launch(app.id) }
                        }
                    }
                } else if let d = store.current, d.brand == .androidTV {
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                        ForEach(ATVMessage.commonApps, id: \.link) { app in
                            PultKey(app.name, height: 64) { launchAndroid(app.link) }
                        }
                    }
                    Text(T("apps.android.note")).font(StyleFont.text(13)).foregroundStyle(Palette.sub)
                } else {
                    Panel {
                        Text(T("apps.notYet.title")).font(StyleFont.label(18)).foregroundStyle(Palette.ink)
                        Text(T("apps.notYet.body")).font(StyleFont.text(15)).foregroundStyle(Palette.sub)
                    }
                    HStack(spacing: 8) {
                        PultKey(T("key.home"), symbol: "house") { store.press(.home) }
                        PultKey(T("key.keyboard"), symbol: "keyboard") { nav.showKeyboard = true }
                    }
                }
            }
            .padding(16)
        }
        .task(id: store.currentID) { await load() }
    }

    private func load() async {
        apps = []; failed = false
        guard let d = store.current, d.brand == .roku, let roku = store.client(for: d) as? RokuClient else { return }
        loading = true
        defer { loading = false }
        do { apps = try await roku.apps().map { TVApp(id: $0.id, name: $0.name) } } catch { failed = true }
    }

    private func launchAndroid(_ link: String) {
        guard let d = store.current, let atv = store.client(for: d) as? AndroidTVClient else { return }
        Task { try? await atv.launch(link: link) }
    }

    private func launch(_ id: String) {
        guard let d = store.current, let roku = store.client(for: d) as? RokuClient else { return }
        Task { try? await roku.launch(id) }
    }
}

/// Eine App auf dem Fernseher (Roku liefert Kennung und Namen).
struct TVApp: Identifiable, Hashable {
    let id: String
    let name: String
}

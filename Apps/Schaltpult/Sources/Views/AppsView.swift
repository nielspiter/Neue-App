import SwiftUI

/// Apps auf dem Fernseher starten. Roku, LG und Samsung liefern ihre Liste selbst; Google TV: feste Liste bekannter Apps per Start-Link.
/// Bei Marken ohne App-Start gibt es diesen Bereich nicht (`TVBrand.hasApps`).
struct AppsView: View {
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @State private var apps: [TVApp] = []
    @State private var loading = false
    @State private var failed: TVError?

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                PageTitle(text: T("tab.apps"))
                if loading { ProgressView().tint(Palette.accent).padding() }
                if let e = failed ?? store.lastError { ErrorBar(error: e) { nav.showCheck = true } }
                if !loading && failed == nil && apps.isEmpty {
                    Text(T("apps.empty")).font(StyleFont.text(15)).foregroundStyle(Palette.sub)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                    ForEach(apps) { app in
                        PultKey(app.name, height: 64) { Task { await store.launch(app) } }
                    }
                }
                if store.current?.brand == .androidTV {
                    Text(T("apps.android.note")).font(StyleFont.text(15)).foregroundStyle(Palette.sub)
                }
            }
            .padding(16)
        }
        .task(id: store.currentID) { await load() }
    }

    private func load() async {
        apps = []; failed = nil
        guard let d = store.current else { return }
        loading = true
        defer { loading = false }
        do { apps = try await store.client(for: d).apps() } catch let e as TVError { failed = e } catch { failed = .notReachable }
    }
}

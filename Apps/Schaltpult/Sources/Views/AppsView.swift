import SwiftUI

/// Apps auf dem Fernseher starten: gleich große Kacheln, die zuletzt geöffnete zuerst.
/// Roku, LG und Samsung liefern ihre Liste selbst; Google TV: feste Liste bekannter Apps per Start-Link.
/// Bei Marken ohne App-Start gibt es diesen Bereich nicht (`TVBrand.hasApps`).
struct AppsView: View {
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @State private var apps: [TVApp] = []
    @State private var lastID: String?
    @State private var loading = false
    @State private var failed: TVError?
    @State private var ordering = false

    @Environment(\.dynamicTypeSize) private var size

    private var tiles: [TVApp] { TVApp.lastFirst(apps, last: lastID) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                PageTitle(text: T("tab.apps")).frame(minHeight: 48)
                if let d = store.current { TVFrame(device: d) { nav.showCheck = true } }
                PageError(also: failed)
                if loading { ProgressView().tint(Palette.accent).frame(maxWidth: .infinity).padding() }
                if !loading && failed == nil && apps.isEmpty {
                    Text(T("apps.empty")).font(StyleFont.text(15)).foregroundStyle(Palette.sub)
                }
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: size.isAccessibilitySize ? 1 : 2), spacing: 12) {
                    ForEach(tiles) { tile($0) }
                }
                .opacity(store.reachable == false ? 0.35 : 1)
                if apps.count > 2 {
                    Button { ordering = true } label: {
                        Text(T("apps.order")).font(StyleFont.label(16)).foregroundStyle(Palette.accent)
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                if store.current?.brand == .androidTV {
                    Text(T("apps.android.note")).font(StyleFont.text(15)).foregroundStyle(Palette.sub)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
        .task(id: store.currentID) { await load() }
        .sheet(isPresented: $ordering) {
            AppOrderView(apps: apps) { list in
                apps = list
                if let d = store.current { store.setAppOrder(list.map(\.id), for: d) }
            }
        }
    }

    private func tile(_ app: TVApp) -> some View {
        Button { open(app) } label: {
            Text(app.name).font(StyleFont.label(20)).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading).lineLimit(2).minimumScaleFactor(0.7)
                .padding(.horizontal, 16).padding(.vertical, 10)
                .frame(maxWidth: .infinity, minHeight: 80, alignment: .leading)
                .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.hair, lineWidth: 1))
                .contentShape(Rectangle())
        }
        .buttonStyle(PressDim())
    }

    private func open(_ app: TVApp) {
        Task {
            await store.launch(app)
            if let d = store.current { lastID = store.lastApp(for: d) }
        }
    }

    private func load() async {
        apps = []; failed = nil
        guard let d = store.current else { return }
        lastID = store.lastApp(for: d)
        loading = true
        defer { loading = false }
        do { apps = TVApp.sorted(try await store.client(for: d).apps(), by: store.appOrder(for: d)) }
        catch let e as TVError { failed = e } catch { failed = .notReachable }
    }
}

extension TVApp {
    /// Eigene Reihenfolge zuerst; neue Apps hinten in der Reihenfolge des Fernsehers.
    static func sorted(_ apps: [TVApp], by order: [String]) -> [TVApp] {
        order.compactMap { id in apps.first { $0.id == id } } + apps.filter { !order.contains($0.id) }
    }

    /// Die zuletzt geöffnete App ist meistens die, die man wieder will; der Rest bleibt in seiner Reihenfolge.
    static func lastFirst(_ apps: [TVApp], last: String?) -> [TVApp] {
        apps.filter { $0.id == last } + apps.filter { $0.id != last }
    }
}

private struct AppOrderView: View {
    @Environment(\.dismiss) private var dismiss
    @State var apps: [TVApp]
    let onChange: ([TVApp]) -> Void

    var body: some View {
        NavigationStack {
            List {
                ForEach(apps) { Text($0.name).font(StyleFont.text(17)) }
                    .onMove { apps.move(fromOffsets: $0, toOffset: $1); onChange(apps) }
            }
            .environment(\.editMode, .constant(.active))
            .navigationTitle(T("apps.order"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button(T("common.done")) { dismiss() }.foregroundStyle(Palette.accent) } }
        }
        .tint(Palette.accent)
    }
}

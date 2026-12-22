import SwiftUI

/// Apps auf dem Fernseher starten: oben groß die zuletzt geöffnete, darunter alle als ruhige Zeilen.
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

    private var last: TVApp? { apps.first { $0.id == lastID } ?? apps.first }
    private var rest: [TVApp] { apps.filter { $0.id != last?.id } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(text: T("tab.apps")).padding(.bottom, 16)
                if loading { ProgressView().tint(Palette.accent).frame(maxWidth: .infinity).padding() }
                if let e = failed ?? store.lastError { ErrorBar(error: e) { nav.showCheck = true }.padding(.bottom, 16) }
                if !loading && failed == nil && apps.isEmpty {
                    Text(T("apps.empty")).font(StyleFont.text(15)).foregroundStyle(Palette.sub)
                }
                if let last { hero(last) }
                ForEach(rest) { row($0) }
                if apps.count > 2 {
                    Button { ordering = true } label: {
                        Text(T("apps.order")).font(StyleFont.label(16)).foregroundStyle(Palette.accent)
                            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                if store.current?.brand == .androidTV {
                    Text(T("apps.android.note")).font(StyleFont.text(15)).foregroundStyle(Palette.sub).padding(.top, 8)
                }
            }
            .padding(16)
        }
        .task(id: store.currentID) { await load() }
        .sheet(isPresented: $ordering) {
            AppOrderView(apps: apps) { list in
                apps = list
                if let d = store.current { store.setAppOrder(list.map(\.id), for: d) }
            }
        }
    }

    /// Die zuletzt geöffnete App ist meistens die, die man wieder will.
    private func hero(_ app: TVApp) -> some View {
        Button { open(app) } label: {
            VStack(alignment: .leading, spacing: 6) {
                if app.id == lastID { Text(T("apps.last")).font(StyleFont.text(13)).foregroundStyle(Palette.sub) }
                Text(app.name).font(StyleFont.label(28)).foregroundStyle(Palette.ink).lineLimit(2).minimumScaleFactor(0.6)
            }
            .multilineTextAlignment(.leading)
            .padding(20)
            .frame(maxWidth: .infinity, minHeight: 120, alignment: .leading)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
            .shadow(color: Palette.shadow, radius: 8, y: 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressDim())
        .padding(.bottom, 8)
    }

    private func row(_ app: TVApp) -> some View {
        Button { open(app) } label: {
            Text(app.name).font(StyleFont.label(20)).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
                .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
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

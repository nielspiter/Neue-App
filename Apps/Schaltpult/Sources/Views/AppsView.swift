import SwiftUI

/// Apps auf dem Fernseher starten. Jede App hat ihren festen Platz, damit der Daumen sie blind findet;
/// die zuletzt geöffnete ist dort nur ruhig markiert.
/// Roku, LG und Samsung liefern ihre Liste selbst; Google TV: feste Liste bekannter Apps per Start-Link.
struct AppsView: View {
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var size
    @State private var apps: [TVApp] = []
    @State private var lastID: String?
    @State private var loading = true
    @State private var failed: TVError?
    @State private var ordering = false

    var body: some View {
        VStack(spacing: 0) {
            PageHead(title: T("tab.apps")) { nav.close(.apps) }
            HStack(spacing: 20) {
                TVFace(size: CGSize(width: 112, height: 72), echo: 30, mark: 28, busy: loading)
                StageSide().frame(width: min(Screen.size.width, 500) - 48 - 132, height: 72, alignment: .leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 20)
            GeometryReader { geo in
                ScrollView {
                    VStack(spacing: 0) {
                        message
                        if store.current?.brand == .androidTV {
                            Text(T("apps.android.note")).font(StyleFont.text(15)).foregroundStyle(Palette.sub)
                                .fixedSize(horizontal: false, vertical: true).padding(.horizontal, 8).padding(.bottom, 16)
                        }
                        // Wenige Apps liegen unten beim Daumen; ab neun rollt die Liste von oben.
                        if apps.count < 9 { Spacer(minLength: 0) }
                        grid
                        if apps.count > 2 { TextButton(title: T("apps.order")) { ordering = true }.padding(.top, 24) }
                    }
                    .padding(.horizontal, 16).padding(.top, 4).padding(.bottom, 24)
                    .frame(minHeight: geo.size.height, alignment: .top)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .pageBackground()
        .task(id: store.currentID) { await load() }
        .sheet(isPresented: $ordering) {
            AppOrderView(apps: apps) { list in
                apps = list
                if let d = store.current { store.setAppOrder(list.map(\.id), for: d) }
            }
        }
    }

    /// Leer oder gescheitert: ein Satz. Keine Verbindung und fehlende Kopplung sagt schon der Fernseher.
    @ViewBuilder private var message: some View {
        if let failed, store.link == .ready {
            FaultLine(text: T(failed.messageKey)).padding(.horizontal, 8)
        } else if !loading && failed == nil && apps.isEmpty {
            Text(T("apps.empty")).font(StyleFont.text(17)).foregroundStyle(Palette.ink)
                .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 8)
        }
    }

    private var grid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: size.isAccessibilitySize ? 1 : 2), spacing: 12) {
            ForEach(apps) { AppPill(app: $0, isLast: $0.id == lastID, action: open) }
        }
    }

    private func open(_ app: TVApp) {
        Task {
            await store.launch(app)
            if let d = store.current { lastID = store.lastApp(for: d) }
        }
    }

    private func load() async {
        apps = []; failed = nil; loading = true
        lastID = store.current.flatMap { store.lastApp(for: $0) }
        switch await store.apps() {
        case .success(let list): apps = list
        case .failure(let e): failed = e
        }
        loading = false
    }
}

/// Eine App: Umriss-Pille. Zuletzt geöffnet: blaue Fläche und die Worte darunter, am selben Platz.
private struct AppPill: View {
    @Environment(TVStore.self) private var store
    let app: TVApp
    let isLast: Bool
    let action: (TVApp) -> Void

    var body: some View {
        Button { action(app) } label: {
            VStack(spacing: 1) {
                Text(app.name).font(StyleFont.text(20, .semibold)).foregroundStyle(store.isLit ? Palette.ink : Palette.sub)
                    .lineLimit(isLast ? 1 : 2).minimumScaleFactor(0.8)
                if isLast { Text(T("apps.last")).font(StyleFont.text(13)).foregroundStyle(Palette.sub).lineLimit(1).minimumScaleFactor(0.8) }
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 14).padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 80)
            .background { if isLast { shape.fill(store.isLit ? Palette.steer : Palette.idle) } else { shape.strokeBorder(Palette.pill, lineWidth: 1) } }
            .contentShape(Rectangle())
        }
        .buttonStyle(PressShrink())
        .accessibilityLabel(app.name)
        .accessibilityValue(isLast ? T("apps.last") : "")
    }

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: 40, style: .circular) }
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
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button(T("common.done")) { dismiss() } } }
        }
        .tint(Palette.blue)
    }
}

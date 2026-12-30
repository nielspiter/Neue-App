import SwiftUI

/// Apps auf dem Fernseher starten. Jede App hat ihren festen Platz, damit der Daumen sie blind findet;
/// die zuletzt geöffnete ist dort nur ruhig markiert. Darüber steht der Fernseher groß als Bühne: Hat er eine App angenommen,
/// gleitet ihr Name aus der Taste hinein.
/// Roku, LG und Samsung liefern ihre Liste selbst; Google TV: feste Liste bekannter Apps per Start-Link.
struct AppsView: View {
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var size
    @Environment(\.accessibilityReduceMotion) private var still
    @State private var apps: [TVApp] = []
    @State private var lastID: String?
    @State private var loading = true
    @State private var failed: TVError?
    @State private var ordering = false
    @State private var flight: Flight?

    /// Ein Name auf dem Weg in den Fernseher.
    private struct Flight: Equatable {
        let id: Int
        let app: TVApp
    }

    private var isGoogle: Bool { store.current?.brand == .androidTV }
    /// Viele Apps, oder wenig Höhe: Die Liste rollt unter dem Fernseher durch. Sonst liegt sie unten beim Daumen.
    private var rolls: Bool { apps.count > 8 || (Screen.isLow && (apps.count > 6 || isGoogle)) }
    private var pill: CGFloat { Screen.isLow || apps.count > 6 ? 80 : 96 }

    var body: some View {
        VStack(spacing: 0) {
            PageHead(title: T("tab.apps")) { nav.close(.apps) }
            if size.isAccessibilitySize { compact } else { staged }
        }
        .overlayPreferenceValue(AppSpots.self) { spots in
            GeometryReader { geo in flying(spots, geo) }.allowsHitTesting(false).accessibilityHidden(true)
        }
        .pageBackground()
        .task(id: store.currentID) { await load() }
        // Wieder verbunden: Der alte Fehler gilt nicht mehr.
        .onChange(of: store.link) { _, now in if now == .ready && failed != nil && !loading { Task { await load() } } }
        .sheet(isPresented: $ordering) {
            AppOrderView(apps: apps) { list in
                apps = list
                if let d = store.current { store.setAppOrder(list.map(\.id), for: d) }
            }
        }
    }

    @ViewBuilder private var staged: some View {
        let stage = AppStage(busy: loading, incoming: flight != nil, grows: loading || !apps.isEmpty)
        if rolls {
            stage.frame(height: Screen.isLow ? 148 : 236)
            ScrollView { list.padding(.bottom, 8) }.scrollBounceBehavior(.basedOnSize).softBottom()
        } else {
            stage
            list.fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Größte Schriften: kleiner Fernseher mit dem Namen daneben, der Platz gehört den Tasten.
    @ViewBuilder private var compact: some View {
        HStack(spacing: 20) {
            TVFace(size: CGSize(width: 112, height: 72), echo: 30, mark: 28, busy: loading)
            StageSide().frame(width: min(Screen.size.width, 500) - 48 - 132, height: 72, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 20)
        ScrollView { list.padding(.bottom, 8) }.scrollBounceBehavior(.basedOnSize).softBottom()
    }

    private var list: some View {
        VStack(spacing: 0) {
            message
            if isGoogle {
                Text(T("apps.android.note")).font(StyleFont.text(15)).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true).padding(.horizontal, 8).padding(.bottom, 16)
            }
            // Solange er seine Liste nennt, bleibt ihr Platz frei: Sonst spränge der Fernseher.
            if loading && apps.isEmpty { Color.clear.frame(height: 3 * pill + 2 * 12 + 72) }
            grid
            if apps.count > 2 { TextButton(title: T("apps.order")) { ordering = true }.padding(.top, 24) }
        }
        .padding(.horizontal, 16).padding(.top, 4).padding(.bottom, 24)
    }

    /// Leer oder gescheitert: ein Satz. Keine Verbindung und fehlende Kopplung sagt schon der Fernseher.
    @ViewBuilder private var message: some View {
        if let failed, store.link == .ready {
            FaultLine(text: store.sentence(failed)).padding(.horizontal, 8)
            again
        } else if !loading && failed == nil && apps.isEmpty {
            Text(T("apps.empty")).font(StyleFont.text(17)).foregroundStyle(Palette.ink)
                .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 8)
            again
        }
    }

    private var again: some View { TextButton(title: T("plus.retry")) { Task { await load() } }.padding(.top, 12) }

    private var grid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: size.isAccessibilitySize ? 1 : 2), spacing: 12) {
            ForEach(apps) { AppPill(app: $0, isLast: $0.id == lastID, height: pill, action: open) }
        }
    }

    @ViewBuilder private func flying(_ spots: [String: Anchor<CGRect>], _ geo: GeometryProxy) -> some View {
        if let flight, let from = spots[flight.app.id], let to = spots[AppSpots.tv] {
            FlyingName(name: flight.app.name, from: geo[from], to: geo[to]).id(flight.id)
        }
    }

    private func open(_ app: TVApp) {
        Task {
            let taken = await store.launch(app)
            if let d = store.current { lastID = store.lastApp(for: d) }
            // Der Name erscheint erst, wenn der Fernseher die App angenommen hat.
            guard taken, !still, !size.isAccessibilitySize else { return }
            let mine = Flight(id: store.echoes, app: app)
            flight = mine
            try? await Task.sleep(for: .seconds(FlyingName.seconds))
            if flight == mine { flight = nil }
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

/// Wo die Namen der Apps und der Fernseher stehen.
private struct AppSpots: PreferenceKey {
    static let tv = "zapuno.tv"
    static let defaultValue: [String: Anchor<CGRect>] = [:]
    static func reduce(value: inout [String: Anchor<CGRect>], nextValue: () -> [String: Anchor<CGRect>]) {
        value.merge(nextValue()) { $1 }
    }
}

/// Der Fernseher in der Mitte der freien Fläche, darunter sein Name oder der nächste Schritt.
private struct AppStage: View {
    let busy: Bool
    let incoming: Bool
    let grows: Bool

    /// Höhe des Fernsehers: 138 pt wie in der Suche. Auf hohen iPhones etwas mehr, auf niedrigen weniger.
    static func height(in area: CGSize, grows: Bool) -> CGFloat {
        // Unter dem Fernseher: seine Beine (ein Zehntel), 12 pt Luft und 44 pt für Name, Satz oder Knopf.
        let free = area.height - 56
        let wanted = grows ? max(138, (free - 150) / 1.1) : 138
        return max(56, min(wanted, (free - 12) / 1.1, (area.width - 80) / ratio))
    }
    static let ratio: CGFloat = 224.0 / 138
    static func echo(_ height: CGFloat) -> CGFloat { height < 100 ? 30 : 40 }

    var body: some View {
        GeometryReader { geo in
            let h = Self.height(in: geo.size, grows: grows)
            // Der Name füllt nur die halbe Zeile unter dem Fernseher: etwas tiefer, dann ist oben und unten gleich viel Luft.
            let down = min(10, max(0, (geo.size.height - 56 - 1.1 * h) / 2 - 6))
            VStack(spacing: 0) {
                TVFace(size: CGSize(width: h * Self.ratio, height: h), echo: Self.echo(h), mark: h * 0.455, busy: busy, incoming: incoming)
                    .anchorPreference(key: AppSpots.self, value: .bounds) { [AppSpots.tv: $0] }
                StageSide(centered: true)
                    .frame(width: min(geo.size.width - 48, 260), height: 44, alignment: .top)
                    .padding(.top, h * 0.1 + 12)
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .offset(y: down)
        }
    }
}

/// Der Name gleitet in 0,35 s aus der Taste in den Bildschirm und steht dort genau so, wie `TVFace` ihn dann zeigt.
private struct FlyingName: View {
    static let seconds = 0.35
    let name: String
    let from: CGRect
    let to: CGRect
    @State private var arrived = false

    var body: some View {
        let e = EchoText.fitting(name, in: to.size, echo: AppStage.echo(to.height)), mid = arrived ? to : from
        Text(e.lines.joined(separator: "\n")).font(.system(size: e.size, weight: .semibold)).multilineTextAlignment(.center)
            .foregroundStyle(arrived ? Palette.onEchoSteer : Palette.ink)
            .fixedSize()
            .scaleEffect(arrived ? 1 : 20 / e.size)
            .position(x: mid.midX, y: mid.midY)
            .onAppear { withAnimation(.easeInOut(duration: Self.seconds)) { arrived = true } }
    }
}

/// Eine App: Umriss-Pille. Zuletzt geöffnet: blaue Fläche und die Worte darunter, am selben Platz.
private struct AppPill: View {
    @Environment(TVStore.self) private var store
    let app: TVApp
    let isLast: Bool
    let height: CGFloat
    let action: (TVApp) -> Void

    var body: some View {
        Button { action(app) } label: {
            VStack(spacing: 1) {
                Text(app.name).font(StyleFont.text(20, .semibold)).foregroundStyle(store.isLit ? Palette.ink : Palette.sub)
                    .lineLimit(isLast ? 1 : 2).minimumScaleFactor(0.8)
                    .anchorPreference(key: AppSpots.self, value: .bounds) { [app.id: $0] }
                if isLast { Text(T("apps.last")).font(StyleFont.text(13)).foregroundStyle(Palette.sub).lineLimit(1).minimumScaleFactor(0.8) }
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 14).padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: height)
            .background { if isLast { shape.fill(store.isLit ? Palette.steer : Palette.idle) } else { shape.strokeBorder(Palette.pill, lineWidth: 1) } }
            .contentShape(Rectangle())
        }
        .buttonStyle(PressShrink())
        .accessibilityLabel(app.name)
        .accessibilityValue(isLast ? T("apps.last") : "")
    }

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: height / 2, style: .circular) }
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

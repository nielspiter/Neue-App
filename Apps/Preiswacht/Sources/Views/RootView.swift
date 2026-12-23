import SwiftUI
import SwiftData
import PhotoCore

/// Hauptbereich: eigene Leiste Wache · [＋ Preis] · Gekauft · Ich (SOLL.md 3). Eigene Leiste, weil das Plus
/// hier das Hinzufügen (Foto, Link, Hand) öffnet und nicht den Foto-Ablauf des Kerns.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var phase
    @Query private var watches: [Watch]
    @State private var nav = AppNav()
    @AppStorage(Prefs.appearanceKey) private var appearance = 0

    private var activeCount: Int { watches.filter { !$0.archived && !$0.isPurchased }.count }
    private var reachedCount: Int {
        watches.filter { !$0.archived && !$0.isPurchased && PriceRules.gap(current: $0.currentTotal, target: $0.targetPrice) == 0 }.count
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch nav.tab {
                case .watch: WatchListView()
                case .bought: BoughtView()
                case .me: ProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 66) }
            bar
        }
        .background(Palette.paper)
        .preferredColorScheme(appearance == 1 ? .light : appearance == 2 ? .dark : nil)
        .sheet(isPresented: $nav.showAdd) { AddWatchView() }
        .environment(nav)
        .reviewPrompt(core: core, isBusy: nav.showAdd)
        .onAppear {
            ShotDemo.seedIfNeeded(context)
            if let t = ShotDemo.tab { nav.tab = t }
            if ShotDemo.openAdd { nav.showAdd = true }
            refresh()
        }
        .onChange(of: phase) { _, now in if now == .active { refresh() } }
        .onChange(of: core.purchases.hasAccess) { _, on in
            UserDefaults.standard.set(on, forKey: Prefs.backgroundKey)
            if on { Task { await takeShared() } }
        }
    }

    /// Flache Leiste: Haarlinie oben, Beschriftung immer sichtbar, Plus 48 × 48 pt mit Radius 14.
    private var bar: some View {
        HStack(spacing: 0) {
            tab(.watch, "tab.watch", badge: reachedCount)
            Button(action: openAdd) {
                Image(systemName: "plus")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(Palette.onAccent)
                    .frame(width: 48, height: 48)
                    .background(Palette.accent, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
            }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity)
            .accessibilityLabel(T("add.title"))
            .accessibilityIdentifier("addButton")
            tab(.bought, "tab.bought", badge: 0)
            tab(.me, "tab.me", badge: 0)
        }
        .padding(.horizontal, 6)
        .padding(.top, 8)
        .background(Palette.paper.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Palette.hair).frame(height: 1) }
    }

    private func tab(_ t: AppNav.Tab, _ key: String, badge: Int) -> some View {
        let on = nav.tab == t
        return Button {
            if !on { Haptics.tick() }
            nav.tab = t
        } label: {
            VStack(spacing: 3) {
                TabGlyph(tab: t)
                    .stroke(style: StrokeStyle(lineWidth: on ? 2.4 : 1.6, lineCap: .square, lineJoin: .miter))
                    .frame(width: 22, height: 22)
                    .frame(height: 24)
                    .overlay(alignment: .topTrailing) {
                        if badge > 0 {
                            // Feste Größe: Wächst der Zähler mit, verdeckt er Symbol und Wort.
                            Text(badge > 9 ? "9+" : "\(badge)").font(.custom("Onest-SemiBold", fixedSize: 11)).foregroundStyle(Palette.onAccent)
                                .padding(.horizontal, badge > 9 ? 4 : 0).frame(minWidth: 16).frame(height: 16)
                                .background(Palette.accent, in: Capsule()).offset(x: 9, y: -7)
                        }
                    }
                // Feste Größe wie in Apples Leisten; langes Drücken zeigt den Reiter groß.
                Text(T(key)).font(.custom("Onest-Medium", fixedSize: 11)).lineLimit(1)
                Capsule().fill(on ? Palette.accent : Color.clear).frame(width: 18, height: 3)
            }
            .foregroundStyle(on ? Palette.ink : Palette.muted)
            .frame(maxWidth: .infinity, minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T(key))
        .accessibilityValue(badge > 0 ? "\(badge)" : "")
        .accessibilityShowsLargeContentViewer { Text(T(key)) }
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func openAdd() {
        guard PriceRules.canAdd(activeCount: activeCount, hasAccess: core.purchases.hasAccess) else {
            Kasse.shared.offen = true
            return
        }
        nav.addByLink = false
        nav.showAdd = true
    }

    private func refresh() {
        UserDefaults.standard.set(core.purchases.hasAccess, forKey: Prefs.backgroundKey)
        let list = watches
        Task {
            await takeShared()
            await WatchService.refreshAll(list) { try? context.save() }
            try? context.save()
            await WatchService.replanDeadlines(context)
        }
    }

    /// Links, die aus Safari oder einer Shop-App geteilt wurden, als Wachen anlegen. Ohne freien Gratis-Platz warten sie,
    /// und die Bezahlseite erscheint einmal.
    private func takeShared() async {
        let new = ShareInbox.shared.drain()
        let waiting = UserDefaults.standard.stringArray(forKey: Prefs.waitingLinksKey) ?? []
        guard !new.isEmpty || !waiting.isEmpty else { return }
        UserDefaults.standard.set([String](), forKey: Prefs.waitingLinksKey)
        if !new.isEmpty { nav.tab = .watch }
        let left = await WatchService.adoptShared(waiting + new, context: context, hasAccess: core.purchases.hasAccess)
        UserDefaults.standard.set(left, forKey: Prefs.waitingLinksKey)
        if left.contains(where: { new.contains($0) }) { Kasse.shared.offen = true }
        if !new.isEmpty { _ = await Reminders.requestPermission() }
    }
}

/// Eigene Symbole der Menüleiste (Entwurfsbewertung Runde 1: keine Standard-Symbole):
/// Wache = Pegellatte mit Marke, Gekauft = Kassenbon mit Abrisskante, Ich = Datenblatt mit Kopfzeile.
struct TabGlyph: Shape {
    let tab: AppNav.Tab

    func path(in r: CGRect) -> Path {
        var p = Path()
        let w = r.width, h = r.height
        switch tab {
        case .watch:
            p.addRect(CGRect(x: w * 0.30, y: 0, width: w * 0.28, height: h))
            for i in 1..<4 { let y = h * CGFloat(i) / 4; p.move(to: CGPoint(x: w * 0.30, y: y)); p.addLine(to: CGPoint(x: w * 0.58, y: y)) }
            p.move(to: CGPoint(x: w * 0.10, y: h * 0.30)); p.addLine(to: CGPoint(x: w * 0.90, y: h * 0.30))
        case .bought:
            p.move(to: CGPoint(x: w * 0.18, y: 0)); p.addLine(to: CGPoint(x: w * 0.82, y: 0)); p.addLine(to: CGPoint(x: w * 0.82, y: h * 0.86))
            let n = 4
            for i in 0..<n {
                let x0 = w * 0.82 - CGFloat(i) * w * 0.64 / CGFloat(n)
                p.addLine(to: CGPoint(x: x0 - w * 0.08, y: h)); p.addLine(to: CGPoint(x: x0 - w * 0.16, y: h * 0.86))
            }
            p.closeSubpath()
            p.move(to: CGPoint(x: w * 0.32, y: h * 0.30)); p.addLine(to: CGPoint(x: w * 0.68, y: h * 0.30))
            p.move(to: CGPoint(x: w * 0.32, y: h * 0.52)); p.addLine(to: CGPoint(x: w * 0.68, y: h * 0.52))
        case .me:
            p.addRect(CGRect(x: w * 0.14, y: h * 0.04, width: w * 0.72, height: h * 0.92))
            p.addRect(CGRect(x: w * 0.30, y: h * 0.18, width: w * 0.40, height: h * 0.26))
            p.move(to: CGPoint(x: w * 0.30, y: h * 0.60)); p.addLine(to: CGPoint(x: w * 0.70, y: h * 0.60))
            p.move(to: CGPoint(x: w * 0.30, y: h * 0.76)); p.addLine(to: CGPoint(x: w * 0.58, y: h * 0.76))
        }
        return p
    }
}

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
        watches.filter { !$0.archived && !$0.isPurchased && PriceRules.gap(current: $0.current, target: $0.targetPrice) == 0 }.count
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
        .onAppear(perform: refresh)
        .onChange(of: phase) { _, now in if now == .active { refresh() } }
        .onChange(of: core.purchases.hasAccess) { _, on in
            UserDefaults.standard.set(on, forKey: Prefs.backgroundKey)
        }
    }

    /// Flache Leiste: Tusche-Linie oben, Beschriftung immer sichtbar, Plus als eckiger Block in Pegel-Petrol.
    private var bar: some View {
        HStack(spacing: 0) {
            tab(.watch, "tab.watch", "binoculars", badge: reachedCount)
            Button(action: openAdd) {
                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(Palette.onAccent)
                    .frame(width: 64, height: 46)
                    .background(Palette.accent)
            }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity)
            .accessibilityLabel(T("add.title"))
            .accessibilityIdentifier("addButton")
            tab(.bought, "tab.bought", "bag", badge: 0)
            tab(.me, "tab.me", "person", badge: 0)
        }
        .padding(.horizontal, 6)
        .padding(.top, 8)
        .background(Palette.paper.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Palette.ink).frame(height: Palette.rule) }
    }

    private func tab(_ t: AppNav.Tab, _ key: String, _ symbol: String, badge: Int) -> some View {
        let on = nav.tab == t
        return Button {
            if !on { Haptics.tick() }
            nav.tab = t
        } label: {
            VStack(spacing: 3) {
                Image(systemName: symbol)
                    .font(.system(size: 19, weight: on ? .bold : .regular))
                    .frame(height: 24)
                    .overlay(alignment: .topTrailing) {
                        if badge > 0 {
                            Text("\(badge)").font(Typo.price(11, .bold, .caption2)).foregroundStyle(Palette.onMark)
                                .padding(.horizontal, 4).background(Palette.mark).offset(x: 10, y: -6)
                        }
                    }
                Text(T(key).upper).font(Typo.label).lineLimit(1).minimumScaleFactor(0.7)
                Rectangle().fill(on ? Palette.ink : Color.clear).frame(width: 26, height: 2)
            }
            .foregroundStyle(on ? Palette.ink : Palette.muted)
            .frame(maxWidth: .infinity, minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T(key))
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func openAdd() {
        guard PriceRules.canAdd(activeCount: activeCount, hasAccess: core.purchases.hasAccess) else {
            core.isPaywallPresented = true
            return
        }
        nav.showAdd = true
    }

    private func refresh() {
        UserDefaults.standard.set(core.purchases.hasAccess, forKey: Prefs.backgroundKey)
        let list = watches
        Task {
            await WatchService.checkAll(list)
            try? context.save()
            await WatchService.planDeadlines(list)
        }
    }
}

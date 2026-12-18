import SwiftUI
import PhotoCore

/// Hauptbereich (SOLL.md P1): flache Leiste Pläne · Meine Pläne · [Vorschlagen] · Treffen · Ich, Vorschlagen als eckiger
/// grüner Block in der Mitte. Eigene Leiste, weil `TabShell` des Kerns mit dem Mittelknopf die Kamera öffnet.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(ActiveDatingService.self) private var dating
    @State private var nav = AppNav()
    @AppStorage(Prefs.appearanceKey) private var appearance = 0
    @MainActor private static var didStart = false

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch nav.tab {
                case .plans: WeekView()
                case .mine: MyPlansView()
                case .meetings: MeetingsView()
                case .me: ProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 66) }

            bar
        }
        .paperBackground()
        .preferredColorScheme(appearance == 1 ? .light : appearance == 2 ? .dark : nil)
        .sheet(isPresented: $nav.showPropose) {
            ProposeView()
                .environment(core)
                .environment(dating)
                .environment(nav)
        }
        .environment(nav)
        .reviewPrompt(core: core, isBusy: nav.showPropose)
        .onAppear(perform: start)
    }

    private var bar: some View {
        HStack(spacing: 0) {
            tabButton(.plans, "tab.plans", "doc.text")
            tabButton(.mine, "tab.mine", "checklist", badge: pendingIncoming)
            Button {
                Haptics.tap()
                nav.showPropose = true
            } label: {
                VStack(spacing: 2) {
                    Image(systemName: "pencil").font(.system(size: 19, weight: .semibold))
                    Text(T("tab.propose")).font(Typo.text(11, .bold, .caption2)).lineLimit(1).minimumScaleFactor(0.6)
                }
                .foregroundStyle(Palette.onAccent)
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(Palette.accent, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 2)
            .accessibilityLabel(T("tab.propose"))
            .accessibilityIdentifier("proposeButton")
            tabButton(.meetings, "tab.meetings", "cup.and.saucer")
            tabButton(.me, "tab.me", "person")
        }
        .padding(.horizontal, 6)
        .padding(.top, 6)
        .frame(maxWidth: .infinity)
        .background(Palette.paper.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Palette.hair).frame(height: Palette.hairline) }
    }

    private var pendingIncoming: Int {
        dating.myPlans.filter { $0.status == .open }.reduce(0) { sum, plan in
            sum + dating.incoming(for: plan.id).filter { $0.status == .pending }.count
        }
    }

    private func tabButton(_ tab: AppNav.Tab, _ key: String, _ symbol: String, badge: Int = 0) -> some View {
        let on = nav.tab == tab
        return Button {
            if !on { Haptics.tick() }
            nav.tab = tab
        } label: {
            VStack(spacing: 3) {
                Image(systemName: symbol)
                    .font(.system(size: 19, weight: on ? .bold : .regular))
                    .frame(height: 24)
                    .overlay(alignment: .topTrailing) {
                        if badge > 0 {
                            Text("\(badge)").font(Typo.mono(11, .caption2)).foregroundStyle(Palette.onMarker)
                                .padding(.horizontal, 4).padding(.vertical, 1)
                                .background(Palette.marker, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .offset(x: 10, y: -6)
                        }
                    }
                Text(T(key)).font(Typo.text(11, on ? .bold : .regular, .caption2)).lineLimit(1).minimumScaleFactor(0.6)
            }
            .foregroundStyle(on ? Palette.ink : Palette.sub)
            .frame(maxWidth: .infinity, minHeight: 50)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(badge > 0 ? T("tab.badge.a11y", T(key), badge) : T(key))
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func start() {
        let defaults = UserDefaults.standard
        if let raw = defaults.string(forKey: "startTab"), let tab = AppNav.Tab(rawValue: raw) { nav.tab = tab }
        if defaults.bool(forKey: "seedDemo"), !Self.didStart {
            Self.didStart = true
            dating.seedDemoProfile(now: .now)
            defaults.set(true, forKey: Prefs.rulesKey)
        }
        // Bildschirmfotos (`-shotFreeSlot YES`): eigenen Beispiel-Plan zurückziehen, damit „Vorschlagen“ das Formular zeigt.
        if defaults.bool(forKey: "shotFreeSlot") {
            for plan in dating.myPlans where plan.status == .open { dating.withdraw(planID: plan.id) }
        }
        if defaults.bool(forKey: "showPropose") { nav.showPropose = true }
        // Bildschirmfotos (`-shotScan YES`): Prüf-Protokoll der Echtheits-Prüfung zeigen.
        if core.wantsImmediateScan { nav.tab = .me }
    }
}

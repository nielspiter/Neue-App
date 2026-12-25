import SwiftUI
import UIKit
import PhotoCore

/// Hauptbereich (SOLL.md P1): flache Leiste Pläne · Meine Pläne · [Vorschlagen] · Treffen · Ich, Vorschlagen als grüner
/// Block in der Mitte. Eigene Leiste, weil `TabShell` des Kerns mit dem Mittelknopf die Kamera öffnet. Die Leiste steht
/// unter dem Inhalt (nicht darüber), damit nie eine Zeile halb verdeckt ist; bei offener Tastatur ist sie ausgeblendet.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @AppStorage(Prefs.appearanceKey) private var appearance = 0
    @State private var keyboard = false
    @MainActor private static var didStart = false

    var body: some View {
        @Bindable var nav = nav
        VStack(spacing: 0) {
            Group {
                switch nav.tab {
                case .plans: WeekView()
                case .mine: MyPlansView()
                case .meetings: MeetingsView()
                case .me: ProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if !keyboard, !showsPlan {
                if nav.tab == .plans || nav.tab == .mine { PreviewStrip { nav.showPreviewInfo = true } }
                bar
            }
        }
        .paperBackground()
        .preferredColorScheme(appearance == 1 ? .light : appearance == 2 ? .dark : nil)
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in keyboard = true }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in keyboard = false }
        .sheet(isPresented: $nav.showPropose) {
            ProposeView()
                .environment(core)
                .environment(dating)
                .environment(nav)
        }
        .sheet(isPresented: $nav.showPreviewInfo) { PreviewInfoView() }
        .paywallCover($nav.showPlus)
        .reviewPrompt(core: core, isBusy: nav.showPropose)
        .onAppear(perform: start)
        // „Begrüßung neu starten“ zeigt die heutigen Werte (`OnboardingSync`).
        .onChange(of: OnboardingSync.values(me: dating.me, filter: dating.filter), initial: true) { _, values in
            OnboardingSync.save(values)
        }
    }

    /// Ein geöffneter Plan nimmt die ganze Seite ein: Sein Knopf steht ganz unten, nicht über einer zweiten Leiste.
    private var showsPlan: Bool { nav.tab == .plans && !nav.weekPath.isEmpty }

    private var bar: some View {
        HStack(spacing: 0) {
            tabButton(.plans, "tab.plans", "calendar")
            tabButton(.mine, "tab.mine", "checklist", badge: dating.waitingApplicationCount(now: nav.now))
            Button {
                Haptics.tap()
                nav.showPropose = true
            } label: {
                VStack(spacing: 2) {
                    Image(systemName: "pencil").font(.system(size: 19, weight: .semibold))
                    Text(T("tab.propose")).font(Typo.text(11, .bold, .caption2)).lineLimit(1).minimumScaleFactor(0.6)
                }
                .padding(.horizontal, 4)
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
        // Wie bei Apples eigener Leiste wächst die Schrift hier nur begrenzt mit; der Inhalt wächst ganz mit.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .padding(.horizontal, 6)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity)
        .background(Palette.paper.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Palette.hair).frame(height: Palette.hairline) }
    }

    private func tabButton(_ tab: AppNav.Tab, _ key: String, _ symbol: String, badge: Int = 0) -> some View {
        let on = nav.tab == tab
        return Button {
            // Noch ein Tipp auf den offenen Reiter führt an den Anfang (wie bei Apples Leiste).
            if on { nav.weekPath = []; nav.showSettings = false } else { Haptics.tick() }
            nav.tab = tab
        } label: {
            VStack(spacing: 3) {
                Image(systemName: symbol)
                    .font(.system(size: 19, weight: on ? .bold : .regular))
                    .frame(height: 24)
                    .overlay(alignment: .topTrailing) {
                        if badge > 0 {
                            Text("\(badge)").font(.custom("Inter", fixedSize: 11).weight(.bold)).foregroundStyle(Palette.onAccent)
                                .padding(.horizontal, 5).padding(.vertical, 1)
                                .background(Palette.accent, in: Capsule())
                                .offset(x: 12, y: -6)
                        }
                    }
                Text(T(key)).font(Typo.text(11, on ? .bold : .regular, .caption2)).lineLimit(1).minimumScaleFactor(0.6)
            }
            .foregroundStyle(on ? Palette.accent : Palette.sub)
            .frame(maxWidth: .infinity, minHeight: 50)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(badge > 0 ? T("tab.badge.a11y", T(key), badge) : T(key))
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    /// Nur einmal je Start: Ein Sprachwechsel zeichnet die App neu und darf nichts zurücksetzen.
    private func start() {
        guard !Self.didStart else { return }
        Self.didStart = true
        #if DEBUG
        startForScreenshots()
        #endif
        if core.wantsImmediateScan { nav.tab = .me }
    }

    #if DEBUG
    /// Startargumente der Bildschirmfotos (`screenshots.txt`), nur in der Entwickler-Fassung.
    private func startForScreenshots() {
        let defaults = UserDefaults.standard
        if defaults.bool(forKey: "seedDemo") {
            dating.seedForScreenshots(now: .now)
            defaults.set(true, forKey: Prefs.rulesKey)
        } else if defaults.bool(forKey: "shotEmpty") {
            dating.deleteAll(now: .now)
        }
        if defaults.bool(forKey: "shotFreeSlot") {
            for plan in dating.myPlans where plan.status == .open { dating.withdraw(planID: plan.id) }
        }
        if defaults.bool(forKey: "shotNoMatch") { dating.setFilter(PlanFilter(seeking: .everyone, minAge: 70, maxAge: 80)) }
        if let raw = defaults.string(forKey: "startTab"), let tab = AppNav.Tab(rawValue: raw) { nav.tab = tab }
        switch defaults.string(forKey: "openPlan") {
        case "free":
            if let plan = dating.weekPlans(now: .now, cityID: dating.me.cityID).first(where: { dating.state(of: $0) == .free }) {
                nav.open(planID: plan.id)
            }
        case "applied":
            if let plan = dating.weekPlans(now: .now, cityID: dating.me.cityID).first(where: { dating.state(of: $0) == .applied }) {
                nav.open(planID: plan.id)
            }
        default: break
        }
        if defaults.bool(forKey: "showPaywall") { nav.showPlus = true }
        if defaults.bool(forKey: "shotPreviewInfo") { nav.showPreviewInfo = true }
        if defaults.bool(forKey: "showPropose") { nav.showPropose = true }
        if defaults.bool(forKey: "shotFilter") { nav.showFilter = true }
        if defaults.bool(forKey: "shotSettings") { nav.showSettings = true }
    }
    #endif
}

/// Fester Hinweis über der Menüleiste: alles hier ist Vorschau. Ein Tipp erklärt es einmal ausführlich, dafür steht es nicht
/// an jeder Person und jeder Zeile.
struct PreviewStrip: View {
    let onMore: () -> Void

    var body: some View {
        Button(action: onMore) {
            HStack(spacing: 10) {
                Text(T("preview.strip")).font(Typo.text(13, .medium, .footnote)).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(T("mine.more")).font(Typo.text(13, .semibold, .footnote)).foregroundStyle(Palette.accent)
                    .lineLimit(1).fixedSize()
            }
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .padding(.horizontal, 20)
            .frame(minHeight: 44)
            .background(Palette.soft)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("previewStrip")
    }
}

/// Was in dieser Fassung echt ist und was nicht.
struct PreviewInfoView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    MoodPicture(motif: .water, light: .night).padding(.bottom, 6)
                    Text(T("preview.title")).font(Typo.head(28, .title)).foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(T("sample.settings")).font(Typo.body).foregroundStyle(Palette.ink)
                    Text(T("sheet.server.1")).font(Typo.body).foregroundStyle(Palette.sub)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(20)
            }
            Button(T("common.understood")) { dismiss() }.buttonStyle(.block)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
        }
        .paperBackground()
    }
}

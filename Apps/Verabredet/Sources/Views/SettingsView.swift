import SwiftUI
import StoreKit
import UserNotifications
import PhotoCore

/// Einstellungen: jede Zeile gleich gebaut (`SettingRow`), wie in „Ich“. Allgemein, Abo, Datenschutz, Hilfe.
struct SettingsView: View {
    @Environment(CoreServices.self) private var core
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.openURL) private var openURL
    @AppStorage(Prefs.appearanceKey) private var appearance = 0
    @AppStorage(AppLang.key) private var language = ""
    @State private var showPlus = false
    @State private var showManage = false
    @State private var confirmDelete = false
    @State private var isRestoring = false
    @State private var notice: Notice?
    @State private var versionTaps = 0

    private struct Notice: Identifiable {
        let id = UUID()
        let title: String
        let message: String
    }

    private static let appearanceKeys = ["settings.appearance.system", "settings.appearance.light", "settings.appearance.dark"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                general
                subscription
                privacy
                help
                version
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .atBottomForScreenshots()
        .paperBackground()
        .navigationTitle(T("me.settings"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Palette.paper, for: .navigationBar)
        .paywallCover($showPlus)
        .manageSubscriptionsSheet(isPresented: $showManage)
        .confirmationDialog(C("settings.delete.confirmTitle"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(C("settings.delete.confirm"), role: .destructive) {
                deleteAll()
                core.resetOnboarding()
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(C("settings.delete.message"))
        }
        .alert(item: $notice) { info in
            Alert(title: Text(info.title), message: Text(info.message), dismissButton: .cancel(Text(C("common.ok"))))
        }
    }

    private func title(_ text: String) -> some View {
        Text(text).font(Typo.head(20, .title3)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
            .padding(.top, 28)
            .padding(.bottom, 4)
    }

    private func row(_ title: String, detail: String? = nil, symbol: String? = "chevron.right", color: Color = Palette.ink,
                     action: @escaping () -> Void) -> some View {
        Button(action: action) { SettingRow(title: title, detail: detail, symbol: symbol, color: color) }
            .buttonStyle(.plain)
    }

    private var general: some View {
        VStack(alignment: .leading, spacing: 0) {
            title(T("settings.general"))
            Menu {
                Picker(T("settings.appearance"), selection: $appearance) {
                    ForEach(0..<Self.appearanceKeys.count, id: \.self) { Text(T(Self.appearanceKeys[$0])).tag($0) }
                }
            } label: {
                SettingRow(title: T("settings.appearance"), value: T(Self.appearanceKeys[min(max(appearance, 0), 2)]),
                           symbol: "chevron.up.chevron.down")
            }
            .buttonStyle(.plain)
            Menu {
                Picker(T("settings.language"), selection: $language) {
                    Text(T("settings.language.system")).tag("")
                    ForEach(AppLang.codes, id: \.self) { Text(AppLang.nativeName($0)).tag($0) }
                }
            } label: {
                SettingRow(title: T("settings.language"),
                           value: language.isEmpty ? T("settings.language.system") : AppLang.nativeName(language),
                           symbol: "chevron.up.chevron.down")
            }
            .buttonStyle(.plain)
            Toggle(isOn: Binding(get: { dating.paused }, set: { dating.setPaused($0) })) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(T("pause.toggle")).font(Typo.text(17, .regular, .body)).foregroundStyle(Palette.ink)
                    Text(T("pause.detail")).font(Typo.small).foregroundStyle(Palette.sub)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .tint(Palette.accent)
            .padding(.vertical, 8)
            .frame(minHeight: 54)
            Hair()
            NavigationLink { BlockedView() } label: { SettingRow(title: T("me.blocked")) }
                .buttonStyle(.plain)
        }
    }

    private var subscription: some View {
        let purchases = core.purchases
        return VStack(alignment: .leading, spacing: 0) {
            title(C("settings.subscription"))
            if purchases.isPremium {
                SettingRow(title: T("plus.active"), symbol: "checkmark")
            } else if purchases.developerUnlock {
                row(C("settings.devOff"), detail: C("settings.devActive"), symbol: nil) { purchases.setDeveloperUnlock(false) }
            } else {
                row(T("paywall.headline", T("app.name"))) { showPlus = true }
            }
            row(C("paywall.restore"), symbol: nil, action: restore).disabled(isRestoring)
            row(C("settings.cancel"), detail: purchases.isPremium ? C("settings.cancel.help") : C("settings.cancel.helpFree")) { showManage = true }
        }
    }

    private var privacy: some View {
        let ai = core.config.aiService
        return VStack(alignment: .leading, spacing: 0) {
            title(C("settings.privacy"))
            NavigationLink { DataSheetView() } label: {
                SettingRow(title: T("me.datasheet"), detail: C("settings.privacy.body", ai.name))
            }
            .buttonStyle(.plain)
            if core.hasAIConsent {
                row(C("settings.consent.withdraw", ai.name), symbol: nil) { core.withdrawAIConsent() }
            } else {
                SettingRow(title: C("settings.consent.none", ai.name), symbol: nil, color: Palette.sub)
            }
            row(C("consent.privacyOf", ai.name), symbol: "arrow.up.right") { openURL(ai.privacy) }
            row(C("consent.privacyOf", T("app.name")), symbol: "arrow.up.right") { openURL(core.config.legal.privacy) }
            row(C("settings.delete"), symbol: nil, color: Palette.warn) { confirmDelete = true }
        }
    }

    private var help: some View {
        VStack(alignment: .leading, spacing: 0) {
            title(C("settings.help"))
            if let support = core.config.legal.support {
                row(C("settings.support"), symbol: "arrow.up.right") { openURL(support) }
            }
            row(C("settings.restartIntro"), symbol: nil, action: restartIntro)
            row(C("paywall.terms"), symbol: "arrow.up.right") { openURL(core.config.legal.terms) }
        }
    }

    private var version: some View {
        let info = Bundle.main.infoDictionary
        let number = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return VStack(alignment: .leading, spacing: 10) {
            NoteLine(text: T("sample.settings"))
            NoteLine(text: T("app.name") + " · " + C("settings.version", "\(number) (\(build))"))
        }
        .padding(.top, 20)
        .contentShape(Rectangle())
        // Testzugang für TestFlight: siebenmal auf die Version tippen (im App Store nie möglich).
        .onTapGesture {
            versionTaps += 1
            guard versionTaps >= 7, core.purchases.canUseDeveloperUnlock else { return }
            versionTaps = 0
            core.purchases.setDeveloperUnlock(!core.purchases.developerUnlock)
            Haptics.success()
        }
    }

    private func restore() {
        guard !isRestoring else { return }
        isRestoring = true
        Task { @MainActor in
            let outcome = await core.purchases.restorePurchases()
            isRestoring = false
            if outcome == .restored { Haptics.success() }
            notice = RestoreText.of(outcome).map { Notice(title: $0.title, message: $0.message) }
        }
    }

    /// Die Begrüßung beginnt vorn; die Antworten und alles Gespeicherte bleiben.
    private func restartIntro() {
        let answers = OnboardingStore.load()
        OnboardingStore.reset()
        OnboardingStore.save(answers)
    }

    private func deleteAll() {
        Companion.forget(dating.meetings)
        PhotoStore.deleteAll()
        dating.deleteAll(now: .now)
        nav.reset()
        UserDefaults.standard.removeObject(forKey: Prefs.checkInKey)
        UserDefaults.standard.removeObject(forKey: Prefs.checkInLanguageKey)
        UserDefaults.standard.removeObject(forKey: Prefs.rulesKey)
        Task {
            let center = UNUserNotificationCenter.current()
            let ids = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(CheckIn.prefix) }
            center.removePendingNotificationRequests(withIdentifiers: ids)
        }
    }
}

/// Blockierte Personen: Aufheben mit einem Tipp.
struct BlockedView: View {
    @Environment(ActiveDatingService.self) private var dating

    var body: some View {
        let people = dating.people.filter { dating.blocked.contains($0.id) }
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if people.isEmpty {
                    Text(T("blocked.empty")).font(Typo.body).foregroundStyle(Palette.sub).padding(.top, 20)
                }
                ForEach(people) { person in
                    HStack(spacing: 12) {
                        InitialCircle(person: person, size: 40)
                        Text(person.nameAge).font(Typo.text(17, .medium, .body)).foregroundStyle(Palette.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Button(T("blocked.undo")) { dating.unblock(personID: person.id) }
                            .buttonStyle(.plain)
                            .font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.accent)
                            .frame(minHeight: 44)
                    }
                    .padding(.vertical, 8)
                    Hair()
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
        }
        .paperBackground()
        .navigationTitle(T("me.blocked"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Palette.paper, for: .navigationBar)
    }
}

/// Datenblatt (SOLL.md 10): was heute auf dem iPhone liegt, was zur Foto-KI geht, was später auf den Server geht.
struct DataSheetView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                block(T("sheet.local.title"), [T("sheet.local.1"), T("sheet.local.2"), T("sheet.local.3"), T("sheet.local.4")])
                block(T("sheet.ai.title"), [T("sheet.ai.1"), T("sheet.ai.2"), T("sheet.ai.4"), T("sheet.ai.3")])
                block(T("sheet.server.title"), [T("sheet.server.1"), T("sheet.server.2")])
                block(T("sheet.never.title"), [T("sheet.never.1"), T("sheet.never.2"), T("sheet.never.3")])
            }
            .padding(20)
        }
        .paperBackground()
        .navigationTitle(T("me.datasheet"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Palette.paper, for: .navigationBar)
    }

    private func block(_ title: String, _ lines: [String]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title).font(Typo.head(20, .title3)).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, 4)
            ForEach(lines, id: \.self) { line in
                Text(line).font(Typo.body).foregroundStyle(Palette.ink)
                    .padding(.vertical, 11)
                Hair()
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

extension View {
    /// Bildschirmfotos (`-shotScrollEnd YES`, nur Entwickler-Fassung): die Seite ganz unten zeigen.
    @ViewBuilder
    func atBottomForScreenshots() -> some View {
        #if DEBUG
        if UserDefaults.standard.bool(forKey: "shotScrollEnd") { defaultScrollAnchor(.bottom) } else { self }
        #else
        self
        #endif
    }
}

import StoreKit
import SwiftUI
import PhotoCore

/// Text des Kerns in der Sprache der App.
func coreText(_ key: String) -> String { CoreText.current(key) }

func coreText(_ key: String, _ args: CVarArg...) -> String {
    String(format: CoreText.current(key), locale: AppLanguage.locale, arguments: args)
}

/// Profil: oben die Gratisvorschläge als Felder wie in der Strecke, darunter Angaben zur Wohnung und App, dann Daten und Abo.
struct ProfileScreen: View {
    let rooms: [SavedRoom]
    let onDeleteAll: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(AppLanguage.storageKey) private var language = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var showsManage = false
    @State private var confirmsDelete = false
    @State private var isRestoring = false
    @State private var notice: Notice?

    struct Notice: Identifiable {
        let title: String
        let message: String
        var id: String { title }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    GrundrissTitle(title: T("tab.profile"))
                    planCard
                    app
                    account
                    if LookVariant.isTestBuild { lookMenu }
                }
                .padding(.horizontal, Grundriss.gutter)
                .padding(.top, 4)
                .padding(.bottom, PremiumMetrics.section)
            }
            .toolbar(.hidden, for: .navigationBar)
            .statusBarShield()
            .grundrissScreen()
        }
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .confirmationDialog(coreText("settings.delete.confirmTitle"), isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button(coreText("settings.delete.confirm"), role: .destructive) {
                onDeleteAll()
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: { Text(coreText("settings.delete.message")) }
        .alert(notice?.title ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } }), presenting: notice) { _ in
            Button(coreText("common.ok"), role: .cancel) {}
        } message: { Text($0.message) }
    }

    // MARK: Vorschläge

    private var planCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            if core.purchases.isPremium {
                Text(coreText("settings.premiumActive")).font(Grundriss.heading)
                Text(T("paywall.sub")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
            } else if core.purchases.developerUnlock {
                Text(coreText("settings.devActive")).font(Grundriss.heading)
                Button(coreText("settings.devOff")) { core.purchases.setDeveloperUnlock(false) }
                    .buttonStyle(GrundrissLinkButtonStyle(alignment: .leading))
            } else {
                Text(freeText(core.gate.freeScansLeft)).font(Grundriss.heading)
                freeFields
                Button { core.isPaywallPresented = true } label: {
                    AdaptiveRow(alignment: .center, spacing: 8) {
                        Text(T("profile.after")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                        if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                        HStack(spacing: 5) {
                            Text(T("profile.look")).font(Grundriss.noteStrong)
                            Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).accessibilityHidden(true)
                        }
                        .foregroundStyle(Grundriss.ink)
                    }
                    .multilineTextAlignment(.leading)
                    .frame(minHeight: PremiumMetrics.tapTarget)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("profile.plus")
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .grundrissBox()
    }

    /// Ein Feld je Gratisvorschlag, genutzte mit Haken: dieselben Zeichen wie in der Strecke.
    private var freeFields: some View {
        let total = max(core.gate.freeScans, 1)
        let used = total - core.gate.freeScansLeft
        return HStack(spacing: 2) {
            ForEach(0..<total, id: \.self) { index in
                Rectangle()
                    .fill(index < used ? Grundriss.done : Grundriss.later)
                    .overlay {
                        if index < used {
                            Image(systemName: "checkmark").font(.system(size: 13, weight: .bold)).foregroundStyle(Grundriss.onDone)
                        } else {
                            Text("\(index + 1)").font(.custom(Grundriss.strongFont, fixedSize: 15)).foregroundStyle(Grundriss.ink)
                        }
                    }
            }
        }
        .frame(height: 34)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .accessibilityHidden(true)
    }

    private func freeText(_ left: Int) -> String {
        switch left {
        case 0: return T("profile.free.none")
        case 1: return T("profile.free.one")
        default: return T("profile.free", left)
        }
    }

    // MARK: Wohnung und App

    private var app: some View {
        VStack(spacing: 0) {
            NavigationLink { housingPage } label: { AngabeZeile(title: T("profile.housing"), value: housing) }
                .buttonStyle(.plain)
            Hairline()
            Menu {
                Picker(T("profile.language"), selection: Binding(get: { language }, set: { AppLanguage.select($0) })) {
                    Text(T("profile.language.device")).tag("")
                    ForEach(AppLanguage.all, id: \.code) { Text($0.name).tag($0.code) }
                }
            } label: { AngabeZeile(title: T("profile.language"), value: languageName, arrow: "chevron.up.chevron.down") }
                .tint(Grundriss.ink)
                .accessibilityIdentifier("profile.language")
            Hairline()
            NavigationLink { badgePage } label: {
                AngabeZeile(title: T("profile.badges"), value: T("profile.badges.v", badges.unlocked.count, badges.all.count))
            }
            .buttonStyle(.plain)
            Hairline()
        }
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung.
    private var lookMenu: some View {
        Menu {
            Picker(T("look.title"), selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            }
        } label: {
            AngabeZeile(title: T("look.title"), value: (LookVariant(rawValue: lookRaw) ?? .classic).title, arrow: "chevron.up.chevron.down")
        }
        .tint(Grundriss.ink)
        .accessibilityIdentifier("profile.lookVariant")
    }

    private var languageName: String {
        AppLanguage.all.first { $0.code == language }?.name ?? T("profile.language.device")
    }

    private var housing: String {
        switch OnboardingStore.load()["housing"] {
        case "rent": return T("q.housing.rent")
        case "own": return T("q.housing.own")
        default: return T("profile.housing.none")
        }
    }

    // MARK: Daten und Abo

    private var account: some View {
        VStack(alignment: .leading, spacing: 0) {
            Abschnitt(T("profile.account")).padding(.bottom, 2)
            NavigationLink { sentPage } label: { AngabeZeile(title: T("profile.leaves")) }
            Hairline()
            Button { showsManage = true } label: { AngabeZeile(title: coreText("settings.cancel")) }
            Hairline()
            Button { restore() } label: {
                HStack(spacing: 8) {
                    AngabeZeile(title: coreText("paywall.restore"), showsArrow: !isRestoring)
                    if isRestoring { ProgressView() }
                }
            }
            .disabled(isRestoring)
            Hairline()
            NavigationLink { HelpPage() } label: { AngabeZeile(title: coreText("settings.support")) }
            Hairline()
            Button { confirmsDelete = true } label: {
                AngabeZeile(title: coreText("settings.delete"), color: Grundriss.warn, showsArrow: false)
            }
            .accessibilityIdentifier("profile.delete")
            // Kündigen ist immer erklärt, auch ohne Abo.
            Text(core.purchases.isPremium ? coreText("settings.cancel.help") : coreText("settings.cancel.helpFree"))
                .font(Grundriss.small)
                .foregroundStyle(Grundriss.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
        }
        .buttonStyle(.plain)
    }

    private func restore() {
        guard !isRestoring else { return }
        isRestoring = true
        Task { @MainActor in
            let outcome = await core.purchases.restorePurchases()
            isRestoring = false
            if outcome == .restored { Haptics.success() }
            notice = RestoreAnswer.of(outcome).map { Notice(title: $0.title, message: $0.message) }
        }
    }

    // MARK: Unterseiten

    private var housingPage: some View {
        UnterSeite(title: T("profile.housing")) {
            Text(housing).font(Grundriss.name)
            Text(T("q.housing.sub")).font(Grundriss.body).foregroundStyle(Grundriss.mute)
            Button(T("profile.redo")) { OnboardingStore.reset() }
                .buttonStyle(.grundrissQuiet)
                .padding(.top, 8)
        }
    }

    private var sentPage: some View {
        UnterSeite(title: T("profile.leaves")) {
            VStack(alignment: .leading, spacing: 16) {
                fact(T("profile.leaves.photo"), T("profile.leaves.photo.v"))
                fact(T("profile.leaves.input"), T("profile.leaves.input.v"))
                fact(T("profile.leaves.tech"), T("profile.leaves.tech.v"))
                fact(T("profile.leaves.rooms"), T("profile.leaves.rooms.v"))
            }
            Text(T("profile.ai.body")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
            ConsentRows()
        }
    }

    /// Abzeichen: was es gibt und was schon geschafft ist.
    private var badgePage: some View {
        UnterSeite(title: T("profile.badges")) {
            VStack(spacing: 0) {
                ForEach(badges.all) { badge in
                    let isDone = badges.isUnlocked(badge.id)
                    HStack(alignment: .center, spacing: 12) {
                        ZStack {
                            Circle().fill(isDone ? Grundriss.done : Grundriss.later)
                            Image(systemName: isDone ? "checkmark" : badge.systemImage)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(isDone ? Grundriss.onDone : Grundriss.ink)
                        }
                        .frame(width: 36, height: 36)
                        .accessibilityHidden(true)
                        fact(badge.title, badge.detail)
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 12)
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(isDone ? .isSelected : [])
                    Hairline()
                }
            }
        }
    }

    private func fact(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(Grundriss.strong)
            Text(detail).font(Grundriss.note).foregroundStyle(Grundriss.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}

/// Rahmen einer Unterseite im Profil.
private struct UnterSeite<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) { content() }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Grundriss.gutter)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .grundrissScreen()
    }
}

/// Zustimmung zur Auswertung zurücknehmen und Datenschutz des KI-Dienstes.
private struct ConsentRows: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL

    var body: some View {
        let service = core.config.aiService
        VStack(alignment: .leading, spacing: 0) {
            Hairline()
            if core.hasAIConsent {
                Button { core.withdrawAIConsent() } label: {
                    AngabeZeile(title: coreText("settings.consent.withdraw", service.name), color: Grundriss.warn, showsArrow: false)
                }
            } else {
                Text(coreText("settings.consent.none", service.name)).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 12)
            }
            Hairline()
            Button { openURL(service.privacy) } label: {
                AngabeZeile(title: coreText("consent.privacyOf", service.name), arrow: "arrow.up.right")
            }
            Hairline()
        }
        .buttonStyle(.plain)
    }
}

/// Hilfe und Kontakt, Bedingungen, Datenschutz, Begrüßung noch einmal, Version.
private struct HelpPage: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @State private var versionTaps = 0

    private static var version: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }

    var body: some View {
        UnterSeite(title: coreText("settings.support")) {
            VStack(alignment: .leading, spacing: 0) {
                if let support = core.config.legal.support {
                    row(T("profile.contact"), "arrow.up.right") { openURL(support) }
                }
                row(coreText("paywall.terms"), "arrow.up.right") { openURL(core.config.legal.terms) }
                row(coreText("paywall.privacy"), "arrow.up.right") { openURL(core.config.legal.privacy) }
                row(T("photo.settings"), "arrow.up.right") {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
                row(coreText("settings.restartIntro"), "chevron.right") { Self.restartIntro() }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(core.config.displayName + ", " + coreText("settings.version", Self.version))
                if core.analysis.isDemo { Text(coreText("settings.demoMode")) }
            }
            .font(Grundriss.note)
            .foregroundStyle(Grundriss.mute)
            .contentShape(Rectangle())
            .onTapGesture {
                // Siebenmal tippen: Testzugang, nur in Testfassungen möglich.
                versionTaps += 1
                if versionTaps >= 7, core.purchases.canUseDeveloperUnlock {
                    versionTaps = 0
                    core.purchases.setDeveloperUnlock(!core.purchases.developerUnlock)
                    Haptics.success()
                }
            }
        }
    }

    private func row(_ title: String, _ arrow: String, action: @escaping () -> Void) -> some View {
        VStack(spacing: 0) {
            Button(action: action) { AngabeZeile(title: title, arrow: arrow) }.buttonStyle(.plain)
            Hairline()
        }
    }

    /// Zeigt die Begrüßung noch einmal, wie `CoreSettingsView` des Kerns. Antworten und Räume bleiben erhalten.
    private static func restartIntro() {
        UserDefaults.standard.set(0, forKey: "core.onboarding.index")
        UserDefaults.standard.set(false, forKey: EinstiegView.storageKey)
        UserDefaults.standard.set(0, forKey: "core.stage")
    }
}

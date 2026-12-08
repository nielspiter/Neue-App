import SwiftUI
import StoreKit

/// Profil-Bereich, den jede App bekommt: Abo, eigene Einstellungen der App, Datenschutz, Hilfe, Rechtliches.
public struct CoreSettingsView<AppSection: View>: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.theme) private var theme
    @Environment(\.openURL) private var openURL

    let appSection: AppSection
    let onDeleteAllData: () -> Void

    @State private var showManage = false
    @State private var confirmDelete = false
    @State private var versionTaps = 0

    let appSectionFirst: Bool?

    /// - Parameter appSectionFirst: `true` = die eigenen Einstellungen der App stehen vor dem Abo-Block,
    ///   `false` = danach, `nil` = wie es der Aufbau der App vorgibt (`theme.resolvedProfile`).
    public init(appSectionFirst: Bool? = nil, onDeleteAllData: @escaping () -> Void, @ViewBuilder appSection: () -> AppSection) {
        self.appSectionFirst = appSectionFirst
        self.onDeleteAllData = onDeleteAllData
        self.appSection = appSection()
    }

    public var body: some View {
        ScrollViewReader { proxy in
            settingsList
                .task {
                    // Nur für Bildschirmfotos (`-shotScrollTo subscription`): direkt zum Abo-Block mit „Abo kündigen“.
                    guard UserDefaults.standard.string(forKey: "shotScrollTo") == "subscription" else { return }
                    try? await Task.sleep(nanoseconds: 400_000_000)
                    proxy.scrollTo(Self.subscriptionID, anchor: .center)
                }
        }
    }

    static var subscriptionID: String { "core.settings.subscription" }

    private var settingsList: some View {
        List {
            // Reihenfolge und Aufbau des Abo-Blocks unterscheiden sich je App (`theme.resolvedProfile`).
            let appFirst = appSectionFirst ?? (theme.resolvedProfile == .banner)
            if !appFirst { subscriptionSection }
            appSection
            if appFirst { subscriptionSection }
            privacySection
            if core.config.showsEatingDisorderHelp || core.config.showsMedicalDisclaimer {
                healthSection
            }
            helpSection
            legalSection
            footer
        }
        .manageSubscriptionsSheet(isPresented: $showManage)
        .confirmationDialog(L("settings.delete.confirmTitle"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(L("settings.delete.confirm"), role: .destructive) {
                onDeleteAllData()
                core.resetOnboarding()
            }
        } message: {
            Text(L("settings.delete.message"))
        }
    }

    private var subscriptionSection: some View {
        Section {
            if core.purchases.isPremium {
                Label(L("settings.premiumActive"), systemImage: "checkmark.seal.fill")
                    .foregroundStyle(theme.accent)
            } else if core.purchases.developerUnlock {
                Label(L("settings.devActive"), systemImage: "hammer.fill")
                Button(L("settings.devOff")) { core.purchases.setDeveloperUnlock(false) }
            } else {
                switch theme.resolvedProfile {
                case .list:
                    // Ohne Gratis-Auswertungen (freeScans 0) gibt es keinen Zähler.
                    if core.gate.freeScans > 0 {
                        HStack {
                            Text(L("settings.freeLeft"))
                            Spacer()
                            Text("\(core.gate.freeScansLeft)").foregroundStyle(.secondary).monospacedDigit()
                        }
                    }
                    Button {
                        core.isPaywallPresented = true
                    } label: {
                        Label(L("settings.getPremium"), systemImage: "sparkles")
                            .font(theme.font(.body, weight: .semibold))
                    }
                case .card:
                    freeCard
                case .banner:
                    freeBanner
                }
            }
            if core.purchases.packCredits > 0 {
                HStack {
                    Text(L("settings.paidLeft"))
                    Spacer()
                    Text("\(core.purchases.packCredits)").foregroundStyle(.secondary).monospacedDigit()
                }
            }
            if let until = core.purchases.passExpires {
                Label(L("settings.passUntil", until.formatted(date: .long, time: .omitted)), systemImage: "calendar")
                    .font(theme.font(.footnote))
                    .foregroundStyle(.secondary)
            }
            Button(L("paywall.restore")) { Task { await core.purchases.restore() } }
                .id(Self.subscriptionID)
            // Kündigen ist immer erklärt und einen Fingertipp entfernt (Messlatte A6).
            Button {
                showManage = true
            } label: {
                Label(L("settings.cancel"), systemImage: "xmark.circle")
            }
        } header: {
            Text(L("settings.subscription"))
        } footer: {
            Text(core.purchases.isPremium ? L("settings.cancel.help") : L("settings.cancel.helpFree"))
        }
    }

    /// Karte: große Zahl der freien Auswertungen, Balken, Knopf.
    private var freeCard: some View {
        let left = core.gate.freeScansLeft
        let total = max(core.gate.freeScans, 1)
        return VStack(alignment: .leading, spacing: 12) {
            if core.gate.freeScans == 0 {
                Text(L("settings.noFree"))
                    .font(theme.font(.subheadline))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("\(left)")
                    .font(theme.heading(.largeTitle))
                    .monospacedDigit()
                    .foregroundStyle(theme.accent)
                Text(L("settings.freeLeft.card", total))
                    .font(theme.font(.subheadline))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ProgressView(value: Double(min(left, total)), total: Double(total))
                .tint(theme.accent)
            }
            Button(L("settings.getPremium.card")) { core.isPaywallPresented = true }
                .buttonStyle(.primary)
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .contain)
    }

    /// Farbiges Band: ein Fingertipp öffnet die Bezahlseite.
    private var freeBanner: some View {
        Button {
            core.isPaywallPresented = true
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "sparkles")
                    .font(.title3.weight(.bold))
                VStack(alignment: .leading, spacing: 2) {
                    Text(L("settings.getPremium.banner"))
                        .font(theme.font(.headline, weight: .semibold))
                    Text(core.gate.freeScans == 0 ? L("settings.noFree") : L("settings.freeLeft.banner", core.gate.freeScansLeft))
                        .font(theme.font(.footnote))
                        .opacity(0.9)
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote.weight(.bold))
            }
            .foregroundStyle(theme.onAccent)
            .padding(.vertical, 8)
        }
        .listRowBackground(Rectangle().fill(theme.actionFill))
    }

    private var privacySection: some View {
        Section {
            Label {
                VStack(alignment: .leading, spacing: 4) {
                    Text(L("settings.privacy.title")).font(theme.font(.body, weight: .semibold))
                    Text(L("settings.privacy.body", core.config.aiService.name)).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
            } icon: {
                Image(systemName: "lock.iphone").foregroundStyle(theme.accent)
            }
            if core.hasAIConsent {
                Button {
                    core.withdrawAIConsent()
                } label: {
                    Label(L("settings.consent.withdraw", core.config.aiService.name), systemImage: "hand.raised")
                }
            } else {
                Label(L("settings.consent.none", core.config.aiService.name), systemImage: "hand.raised")
                    .font(theme.font(.footnote))
                    .foregroundStyle(.secondary)
            }
            Button {
                openURL(core.config.aiService.privacy)
            } label: {
                Label(L("consent.privacyOf", core.config.aiService.name), systemImage: "arrow.up.right.square")
            }
            Button(role: .destructive) {
                confirmDelete = true
            } label: {
                Label(L("settings.delete"), systemImage: "trash")
            }
        } header: {
            Text(L("settings.privacy"))
        }
    }

    private var healthSection: some View {
        Section(L("settings.health")) {
            if core.config.showsEatingDisorderHelp {
                NavigationLink {
                    HelpResourcesView()
                } label: {
                    Label(L("help.title"), systemImage: "heart.text.square")
                }
            }
            if core.config.showsMedicalDisclaimer {
                MedicalDisclaimer()
            }
        }
    }

    private var helpSection: some View {
        Section(L("settings.help")) {
            if let support = core.config.legal.support {
                Button(L("settings.support")) { openURL(support) }
            }
            Button(L("settings.language")) {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            // Zeigt die Begrüßung noch einmal. Antworten und gespeicherte Ergebnisse bleiben erhalten.
            Button(L("settings.restartIntro")) {
                OnboardingStore.savedIndex = 0
                UserDefaults.standard.set(CoreRootStage.questions.rawValue, forKey: CoreRootStage.storageKey)
            }
        }
    }

    private var legalSection: some View {
        Section(L("settings.legal")) {
            Button(L("paywall.privacy")) { openURL(core.config.legal.privacy) }
            Button(L("paywall.terms")) { openURL(core.config.legal.terms) }
        }
    }

    private var footer: some View {
        Section {
            VStack(spacing: 6) {
                Text(core.config.displayName).font(theme.font(.footnote, weight: .semibold))
                Text(L("settings.version", Bundle.main.appVersion)).font(.caption2)
                if core.analysis.isDemo {
                    Text(L("settings.demoMode")).font(.caption2).foregroundStyle(.orange)
                }
            }
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
            .onTapGesture {
                versionTaps += 1
                if versionTaps >= 7, core.purchases.canUseDeveloperUnlock {
                    versionTaps = 0
                    core.purchases.setDeveloperUnlock(!core.purchases.developerUnlock)
                    Haptics.success()
                }
            }
            .listRowBackground(Color.clear)
        }
    }
}

extension Bundle {
    var appVersion: String {
        let version = object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        let build = object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
        return "\(version) (\(build))"
    }
}

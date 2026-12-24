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
    @State private var isRestoring = false
    @State private var restoreFeedback: RestoreFeedback?

    let appSectionFirst: Bool?
    let layout: CoreSettingsLayout?

    /// - Parameters:
    ///   - appSectionFirst: `true` = die eigenen Einstellungen der App stehen vor dem Abo-Block,
    ///     `false` = danach, `nil` = wie es der Aufbau der App vorgibt (`theme.resolvedProfile`).
    ///   - layout: eigene Reihenfolge der Blöcke und eigene Überschriften der Kern-Blöcke. `nil` (Standard) = wie bisher;
    ///     ist es gesetzt, gilt seine Reihenfolge statt `appSectionFirst`.
    public init(
        appSectionFirst: Bool? = nil,
        layout: CoreSettingsLayout? = nil,
        onDeleteAllData: @escaping () -> Void,
        @ViewBuilder appSection: () -> AppSection
    ) {
        self.appSectionFirst = appSectionFirst
        self.layout = layout
        self.onDeleteAllData = onDeleteAllData
        self.appSection = appSection()
    }

    public var body: some View {
        ScrollViewReader { proxy in
            settingsList
                .task {
                    // Nur für Bildschirmfotos: `-shotScrollTo subscription` direkt zum Abo-Block mit „Abo kündigen“,
                    // `-shotScrollEnd YES` ans Ende der Liste.
                    let toEnd = UserDefaults.standard.bool(forKey: "shotScrollEnd")
                    guard toEnd || UserDefaults.standard.string(forKey: "shotScrollTo") == "subscription" else { return }
                    try? await Task.sleep(nanoseconds: 400_000_000)
                    if toEnd { proxy.scrollTo(Self.footerID, anchor: .bottom); return }
                    proxy.scrollTo(Self.subscriptionID, anchor: .center)
                }
        }
    }

    static var subscriptionID: String { "core.settings.subscription" }
    static var footerID: String { "core.settings.footer" }

    private var settingsList: some View {
        List {
            if let layout {
                // Eigene Reihenfolge der App; fehlende Blöcke hängt `resolvedOrder` hinten an (nichts Pflichtiges fällt weg).
                ForEach(layout.resolvedOrder, id: \.self) { block in
                    blockView(block)
                }
            } else {
                // Reihenfolge und Aufbau des Abo-Blocks unterscheiden sich je App (`theme.resolvedProfile`).
                let appFirst = appSectionFirst ?? (theme.resolvedProfile == .banner)
                if !appFirst { subscriptionSection }
                appSection
                if appFirst { subscriptionSection }
                privacySection
                if showsHealth { healthSection }
                helpSection
                legalSection
            }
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

    private var showsHealth: Bool { core.config.showsEatingDisorderHelp || core.config.showsMedicalDisclaimer }

    @ViewBuilder
    private func blockView(_ block: CoreSettingsLayout.Block) -> some View {
        switch block {
        case .app: appSection
        case .subscription: subscriptionSection
        case .privacy: privacySection
        case .health: if showsHealth { healthSection }
        case .help: helpSection
        case .legal: legalSection
        }
    }

    /// Überschrift eines Kern-Blocks: eigene der App (über `layout`), sonst die bisherige; leer = keine Überschrift.
    @ViewBuilder
    private func sectionTitle(_ block: CoreSettingsLayout.Block, _ standard: String) -> some View {
        if let title = (layout ?? CoreSettingsLayout()).title(for: block, standard: standard) {
            Text(title)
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
            Button {
                Task { @MainActor in await restore() }
            } label: {
                HStack {
                    Text(L("paywall.restore"))
                    if isRestoring {
                        Spacer(minLength: 8)
                        ProgressView()
                    }
                }
            }
            .disabled(isRestoring)
            .id(Self.subscriptionID)
            .alert(item: $restoreFeedback) { info in
                Alert(title: Text(info.title), message: Text(info.message), dismissButton: .cancel(Text(L("common.ok"))))
            }
            // Kündigen ist immer erklärt und einen Fingertipp entfernt (Messlatte A6).
            Button {
                showManage = true
            } label: {
                Label(L("settings.cancel"), systemImage: "xmark.circle")
            }
        } header: {
            sectionTitle(.subscription, L("settings.subscription"))
        } footer: {
            Text(core.purchases.isPremium ? L("settings.cancel.help") : L("settings.cancel.helpFree"))
        }
    }

    /// „Käufe laden“ mit Rückmeldung wie auf der Bezahlseite.
    private func restore() async {
        guard !isRestoring else { return }
        isRestoring = true
        let outcome = await core.purchases.restorePurchases()
        isRestoring = false
        if outcome == .restored { Haptics.success() }
        restoreFeedback = RestoreFeedback.keys(for: outcome).map { RestoreFeedback(title: L($0.title), message: L($0.message)) }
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
            sectionTitle(.privacy, L("settings.privacy"))
        }
    }

    private var healthSection: some View {
        Section {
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
        } header: {
            sectionTitle(.health, L("settings.health"))
        }
    }

    private var helpSection: some View {
        Section {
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
        } header: {
            sectionTitle(.help, L("settings.help"))
        }
    }

    private var legalSection: some View {
        Section {
            Button(L("paywall.privacy")) { openURL(core.config.legal.privacy) }
            Button(L("paywall.terms")) { openURL(core.config.legal.terms) }
        } header: {
            sectionTitle(.legal, L("settings.legal"))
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
            .id(Self.footerID)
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

/// Hinweis nach „Käufe laden“ in den Einstellungen.
struct RestoreFeedback: Identifiable {
    let id = UUID()
    let title: String
    let message: String

    /// Text-Schlüssel je Ausgang. `nil` = kein Hinweis: Gefundene Käufe zeigt die Zeile „aktiv“, Abbrechen war Absicht.
    static func keys(for outcome: Purchases.RestoreOutcome) -> (title: String, message: String)? {
        switch outcome {
        case .restored, .cancelled: return nil
        case .notFound: return ("paywall.restore.none.title", "paywall.restore.none.message")
        case .unreachable: return ("paywall.error.title", "paywall.restore.unreachable")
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

/// Aufbau des Profil-Bereichs einer App: Reihenfolge der Blöcke und eigene Überschriften der Kern-Blöcke.
/// Inhalte der Kern-Blöcke (Abo verwalten, Zustimmung zurücknehmen, Datenschutz, Nutzungsbedingungen, Hilfe, Sprache)
/// sind nicht abwählbar: Fehlt ein Block in `order`, hängt `resolvedOrder` ihn hinten an.
public struct CoreSettingsLayout: Equatable, Sendable {
    public enum Block: String, CaseIterable, Hashable, Sendable {
        /// Was die App selbst hineinreicht (`appSection`).
        case app
        case subscription, privacy
        /// Nur sichtbar, wenn die App Hilfe bei Essstörungen oder einen medizinischen Hinweis zeigt (wie bisher).
        case health
        case help, legal
    }

    /// Gewünschte Reihenfolge. Doppelte zählen einmal, fehlende Blöcke kommen hinten dazu.
    public var order: [Block]
    /// Eigene Überschriften je Kern-Block (Text der App, z. B. über `T()`). Leerer Text = keine Überschrift, so lassen
    /// sich zwei Blöcke optisch zu einer Gruppe zusammenlegen. Für `.app` ohne Wirkung (die App setzt ihre eigenen).
    public var titles: [Block: String]

    /// Heutige Reihenfolge des Kerns (Abo vor den Einstellungen der App).
    public static let standardOrder: [Block] = [.subscription, .app, .privacy, .health, .help, .legal]

    public init(order: [Block] = CoreSettingsLayout.standardOrder, titles: [Block: String] = [:]) {
        self.order = order
        self.titles = titles
    }

    /// Reihenfolge, die gezeigt wird: wie gewünscht, ohne Doppelte, fehlende Blöcke in der heutigen Folge hinten an.
    public var resolvedOrder: [Block] {
        var seen = Set<Block>()
        let wanted = order.filter { seen.insert($0).inserted }
        return wanted + CoreSettingsLayout.standardOrder.filter { !seen.contains($0) }
    }

    /// Überschrift für einen Kern-Block: eigene, sonst `standard`; `nil` = keine Überschrift (leerer eigener Text).
    func title(for block: Block, standard: String) -> String? {
        guard block != .app, let own = titles[block] else { return standard }
        let trimmed = own.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}

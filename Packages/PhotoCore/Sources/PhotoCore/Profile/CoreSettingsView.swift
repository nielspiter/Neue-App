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

    public init(onDeleteAllData: @escaping () -> Void, @ViewBuilder appSection: () -> AppSection) {
        self.onDeleteAllData = onDeleteAllData
        self.appSection = appSection()
    }

    public var body: some View {
        List {
            subscriptionSection
            appSection
            privacySection
            if core.config.showsEatingDisorderHelp || core.config.showsMedicalDisclaimer {
                healthSection
            }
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
        Section(L("settings.subscription")) {
            if core.purchases.isPremium {
                Label(L("settings.premiumActive"), systemImage: "checkmark.seal.fill")
                    .foregroundStyle(theme.accent)
                Button(L("settings.manage")) { showManage = true }
            } else if core.purchases.developerUnlock {
                Label(L("settings.devActive"), systemImage: "hammer.fill")
                Button(L("settings.devOff")) { core.purchases.setDeveloperUnlock(false) }
            } else {
                HStack {
                    Text(L("settings.freeLeft"))
                    Spacer()
                    Text("\(core.gate.freeScansLeft)").foregroundStyle(.secondary).monospacedDigit()
                }
                Button {
                    core.isPaywallPresented = true
                } label: {
                    Label(L("settings.getPremium"), systemImage: "sparkles")
                        .font(theme.font(.body, weight: .semibold))
                }
            }
            Button(L("paywall.restore")) { Task { await core.purchases.restore() } }
        }
    }

    private var privacySection: some View {
        Section {
            Label {
                VStack(alignment: .leading, spacing: 4) {
                    Text(L("settings.privacy.title")).font(theme.font(.body, weight: .semibold))
                    Text(L("settings.privacy.body")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
            } icon: {
                Image(systemName: "lock.iphone").foregroundStyle(theme.accent)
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

    private var legalSection: some View {
        Section(L("settings.legal")) {
            Button(L("paywall.privacy")) { openURL(core.config.legal.privacy) }
            Button(L("paywall.terms")) { openURL(core.config.legal.terms) }
            if let support = core.config.legal.support {
                Button(L("settings.support")) { openURL(support) }
            }
            Button(L("settings.language")) {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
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

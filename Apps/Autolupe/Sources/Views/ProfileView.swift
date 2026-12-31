import StoreKit
import SwiftUI
import UIKit
import PhotoCore

/// Profil: Wo die Funde liegen, die eigenen Autos in ihrer Lackfarbe, darunter jede Einstellung als eine Zeile.
struct ProfileView: View {
    @Environment(CoreServices.self) private var core
    @Environment(GarageStore.self) private var store
    @AppStorage(LupeLanguage.key) private var language = ""
    @AppStorage(Units.key) private var units = Units.km.rawValue
    @AppStorage(AppRecipe.redactKey) private var redacts = true
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var path: [ProfilePage] = []
    @State private var asksDelete = false

    var body: some View {
        NavigationStack(path: $path) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        head
                        if !store.activeCars.isEmpty { cars.padding(.top, 20) }
                        rows.padding(.top, 20)
                        deleteRow.padding(.top, Lupe.groupGap)
                        Color.clear.frame(height: 1).id("end")
                    }
                    .padding(.horizontal, Lupe.margin)
                    .padding(.top, 12)
                    .padding(.bottom, Lupe.groupGap)
                }
                .task {
                    // Nur Bildschirmfoto: der untere Teil mit „Alle Daten löschen“.
                    guard UserDefaults.standard.bool(forKey: "shotProfileEnd") else { return }
                    try? await Task.sleep(nanoseconds: 500_000_000)
                    proxy.scrollTo("end", anchor: .bottom)
                }
            }
            .lupeTopBar()
            .lupeScreen()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: ProfilePage.self) { page in
                switch page {
                case .subscription: SubscriptionPage()
                case .privacy: PrivacyPage()
                case .help: HelpPage()
                case .legal: LegalPage()
                }
            }
        }
        .onAppear {
            // Nur Bildschirmfotos: Rückfrage oder eine Unterseite gleich zeigen.
            asksDelete = UserDefaults.standard.bool(forKey: "shotDeleteAsk")
            if path.isEmpty, let page = UserDefaults.standard.string(forKey: "shotProfilePage").flatMap(ProfilePage.init(rawValue:)) { path = [page] }
        }
    }

    // MARK: Kopf

    private var head: some View {
        VStack(alignment: .leading, spacing: 0) {
            TitleText(text: T("tab.profile"))
            TitleText(text: T("profile.local"), size: 24).padding(.top, 14)
            Text(T("profile.data", Fmt.cars(store.cars.count), Fmt.reports(store.reports.count), Fmt.photos(store.photoCount)))
                .font(.body).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            if store.isLocked {
                warning(T("profile.data.locked"))
            } else if let error = store.lastError {
                warning(T("save.failed") + "\n" + error)
            }
        }
    }

    private func warning(_ text: String) -> some View {
        Text(text).lupe(.body).foregroundStyle(Lupe.warn)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 6)
    }

    /// Bis zu drei Autos in ihrer Lackfarbe, die neuesten zuerst.
    private var cars: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(store.activeCars.prefix(3)) { car in
                VStack(spacing: 4) {
                    CarPicture(paint: car.paint, form: car.form, height: 150)
                    Text(car.shortName).font(.subheadline).foregroundStyle(Lupe.fg)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .combine)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    // MARK: Zeilen

    private var rows: some View {
        VStack(spacing: 0) {
            LinkRow(title: T("profile.sub"), value: subscriptionState) { path.append(.subscription) }
            LupeRule()
            LupeStack(spacing: 8) {
                Text(T("profile.units")).font(.body).foregroundStyle(Lupe.fg)
                LupeSpacer()
                LupeSwitch(items: [.init(id: Units.km.rawValue, title: T("profile.units.km")),
                                   .init(id: Units.miles.rawValue, title: T("profile.units.miles"))], selection: $units)
                    .fixedSize(horizontal: !typeSize.isAccessibilitySize, vertical: false)
            }
            .padding(.vertical, 4)
            LupeRule()
            languageRow
            LupeRule()
            Toggle(isOn: $redacts) {
                Text(T("profile.redact")).font(.body).foregroundStyle(Lupe.fg).fixedSize(horizontal: false, vertical: true)
            }
            .tint(Lupe.btn)
            .frame(minHeight: 52)
            LupeRule()
            LinkRow(title: T("profile.ai")) { path.append(.privacy) }
            LupeRule()
            LinkRow(title: CoreText.current("settings.support")) { path.append(.help) }
            LupeRule()
            LinkRow(title: CoreText.current("settings.legal")) { path.append(.legal) }
            if LookVariant.isTestBuild {
                LupeRule()
                lookRow
            }
        }
    }

    /// Nur in Testversionen: bisherige oder neue Garage.
    private var lookRow: some View {
        Menu {
            Picker(T("look.title"), selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            }
        } label: {
            HStack(spacing: 10) {
                LupeStack(spacing: 4) {
                    Text(T("look.title")).font(.body).foregroundStyle(Lupe.fg)
                        .multilineTextAlignment(.leading)
                    LupeSpacer()
                    Text((LookVariant(rawValue: lookRaw) ?? .classic).title).font(.body).foregroundStyle(Lupe.mute)
                }
                Glyph(kind: .chevron, size: 12).foregroundStyle(Lupe.mute)
            }
            .frame(minHeight: 52)
            .contentShape(Rectangle())
        }
        .accessibilityIdentifier("profile.lookVariant")
    }

    /// „aktiv“, sonst ob die Gratis-Besichtigung noch frei ist.
    private var subscriptionState: String {
        if core.purchases.hasAccess { return T("profile.sub.active") }
        return T(store.freeInspectionUsed ? "profile.free.used" : "profile.free.open")
    }

    private var languageRow: some View {
        Menu {
            Picker(T("profile.language"), selection: $language) {
                ForEach(LupeLanguage.codes, id: \.self) { Text(LupeLanguage.name($0)).tag($0) }
            }
        } label: {
            HStack(spacing: 10) {
                LupeStack(spacing: 4) {
                    Text(T("profile.language")).font(.body).foregroundStyle(Lupe.fg)
                    LupeSpacer()
                    Text(LupeLanguage.name(language)).font(.body).foregroundStyle(Lupe.mute)
                }
                Glyph(kind: .chevron, size: 12).foregroundStyle(Lupe.mute)
            }
            .frame(minHeight: 52)
            .contentShape(Rectangle())
        }
        .accessibilityIdentifier("profile.language")
    }

    private var deleteRow: some View {
        Button { asksDelete = true } label: {
            Text(CoreText.current("settings.delete")).font(.body).foregroundStyle(Lupe.warn)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("profile.delete")
        .confirmationDialog(CoreText.current("settings.delete.confirmTitle"), isPresented: $asksDelete, titleVisibility: .visible) {
            Button(CoreText.current("settings.delete.confirm"), role: .destructive) {
                store.deleteAll()
                redacts = true
                core.resetOnboarding()
            }
        } message: {
            Text(CoreText.current("settings.delete.message"))
        }
    }
}

/// Unterseiten des Profils.
enum ProfilePage: String, Hashable {
    case subscription, privacy, help, legal
}

/// Rahmen einer Unterseite: Titel und Inhalt untereinander.
private struct SubPage<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                TitleText(text: title).padding(.bottom, 12)
                content()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Lupe.margin)
            .padding(.bottom, Lupe.groupGap)
        }
        .lupeScreen()
        .toolbar(.visible, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Ruhiger Absatz einer Unterseite.
private struct Note: View {
    let text: String

    var body: some View {
        Text(text).lupe(.body).foregroundStyle(Lupe.mute)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Abo: Stand, ansehen, verwalten oder kündigen, wiederherstellen.
private struct SubscriptionPage: View {
    @Environment(CoreServices.self) private var core
    @Environment(GarageStore.self) private var store
    @State private var showsManage = false
    @State private var isRestoring = false
    @State private var notice: PurchaseNotice?

    private var status: String {
        if core.purchases.isPremium { return T("profile.free.premium") }
        if core.purchases.developerUnlock { return CoreText.current("settings.devActive") }
        return T(store.freeInspectionUsed ? "profile.free.used" : "profile.free.open")
    }

    var body: some View {
        SubPage(title: T("profile.sub")) {
            Text(status).lupe(.head).foregroundStyle(Lupe.fg)
                .fixedSize(horizontal: false, vertical: true)
            Note(text: T("profile.free.text")).padding(.top, 4)
            if !core.purchases.hasAccess {
                Button { core.isPaywallPresented = true } label: { Text(T("profile.sub.show")) }
                    .buttonStyle(LupeButtonStyle())
                    .padding(.top, 18)
            }
            VStack(spacing: 0) {
                if core.purchases.developerUnlock, !core.purchases.isPremium {
                    LinkRow(title: CoreText.current("settings.devOff")) { core.purchases.setDeveloperUnlock(false) }
                    LupeRule()
                }
                LinkRow(title: CoreText.current("settings.cancel")) { showsManage = true }
                LupeRule()
                LinkRow(title: CoreText.current("paywall.restore"), value: isRestoring ? "…" : nil) { restore() }
                    .disabled(isRestoring)
            }
            .padding(.vertical, 14)
            // Kündigen ist immer erklärt, auch ohne Abo.
            Note(text: CoreText.current(core.purchases.isPremium ? "settings.cancel.help" : "settings.cancel.helpFree"))
        }
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .purchaseNotice($notice)
    }

    private func restore() {
        guard !isRestoring else { return }
        isRestoring = true
        Task { @MainActor in
            let outcome = await core.purchases.restorePurchases()
            isRestoring = false
            if outcome == .restored { Haptics.success() }
            notice = PurchaseNotice.restored(outcome)
        }
    }
}

/// Was zur Auswertung geht, und die Zustimmung zurücknehmen.
private struct PrivacyPage: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL

    var body: some View {
        let service = core.config.aiService
        SubPage(title: T("profile.ai")) {
            Text(CoreText.current("settings.privacy.title")).lupe(.rowTitle).foregroundStyle(Lupe.fg)
                .fixedSize(horizontal: false, vertical: true)
            Note(text: String(format: CoreText.current("settings.privacy.body"), service.name)).padding(.top, 4)
            Note(text: T("scan.consent")).padding(.top, 8)
            VStack(alignment: .leading, spacing: 0) {
                if core.hasAIConsent {
                    LinkRow(title: String(format: CoreText.current("settings.consent.withdraw"), service.name)) { core.withdrawAIConsent() }
                } else {
                    Note(text: String(format: CoreText.current("settings.consent.none"), service.name)).padding(.vertical, 14)
                }
                LupeRule()
                LinkRow(title: String(format: CoreText.current("consent.privacyOf"), service.name)) { openURL(service.privacy) }
                LupeRule()
                LinkRow(title: String(format: CoreText.current("consent.privacyOf"), core.config.displayName)) { openURL(core.config.legal.privacy) }
            }
            .padding(.top, 14)
        }
    }
}

/// Hilfe, Kontakt, iPhone-Sprache, Begrüßung, Version.
private struct HelpPage: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @State private var versionTaps = 0

    private static var version: String {
        let info = Bundle.main.infoDictionary
        return "\(info?["CFBundleShortVersionString"] as? String ?? "1.0") (\(info?["CFBundleVersion"] as? String ?? "1"))"
    }

    var body: some View {
        SubPage(title: CoreText.current("settings.support")) {
            if let support = core.config.legal.support {
                LinkRow(title: T("profile.contact")) { openURL(support) }
                LupeRule()
            }
            LinkRow(title: CoreText.current("settings.language")) {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            LupeRule()
            LinkRow(title: CoreText.current("settings.restartIntro")) {
                // Antworten und Autos bleiben erhalten.
                UserDefaults.standard.set(0, forKey: AppRoot.stageKey)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(core.config.displayName + ", " + String(format: CoreText.current("settings.version"), Self.version))
                if core.analysis.isDemo { Text(CoreText.current("settings.demoMode")) }
            }
            .lupe(.body)
            .foregroundStyle(Lupe.mute)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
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
            .padding(.top, 14)
        }
    }
}

/// Datenschutz, Bedingungen, was ein Bericht ist und was nicht.
private struct LegalPage: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL

    var body: some View {
        SubPage(title: CoreText.current("settings.legal")) {
            LinkRow(title: CoreText.current("paywall.privacy")) { openURL(core.config.legal.privacy) }
            LupeRule()
            LinkRow(title: CoreText.current("paywall.terms")) { openURL(core.config.legal.terms) }
            Note(text: T("report.noExpertise")).padding(.top, 14)
        }
    }
}

import SwiftUI
import StoreKit
import SwiftData
import PhotoCore

/// Profil: ein Beispielbrett mit Erklärung, darunter wenige Zeilen. Was selten gebraucht wird, liegt auf zwei eigenen Seiten.
struct ProfileScreen: View {
    private enum Ziel: Hashable { case auszeichnungen, daten, hilfe }

    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @State private var pfad: [Ziel] = []
    @State private var zeigtAbos = false
    @State private var stelltWiederHer = false
    @State private var meldung: Kaufmeldung?
    @State private var versionTaps = 0

    private var kauf: Purchases { core.purchases }

    var body: some View {
        NavigationStack(path: $pfad) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        Seitentitel(text: T("tab.profile"))
                        beispiel
                        zeilen.padding(.top, 14)
                        abo
                        if LookVariant.isTestBuild { GestaltungZeile() }
                        fuss.id("unten")
                    }
                    .padding(.horizontal, Inv.edge)
                    .padding(.top, 3)
                    .padding(.bottom, 24)
                }
                .onAppear {
                    // Nur für automatische Bildschirmfotos: `-shotBottom YES` zeigt den unteren Teil.
                    if UserDefaults.standard.bool(forKey: "shotBottom") {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { proxy.scrollTo("unten", anchor: .bottom) }
                    }
                }
            }
            .hauptseite()
            .navigationDestination(for: Ziel.self) { ziel in
                switch ziel {
                case .auszeichnungen: BadgesScreen()
                case .daten: DatenSeite()
                case .hilfe: HilfeSeite()
                }
            }
            .manageSubscriptionsSheet(isPresented: $zeigtAbos)
            .kaufmeldung($meldung)
        }
    }

    /// Wie ein Brett zu lesen ist, an einem Beispiel.
    private var beispiel: some View {
        VStack(alignment: .leading, spacing: 0) {
            Beispielbrett(stueck: .uhr, hoehe: 158)
            Text(T("profile.shelf.title")).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 16)
            Text(T("profile.shelf.body")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 2)
        }
    }

    private var zeilen: some View {
        VStack(spacing: 0) {
            Rectangle().fill(Inv.line).frame(height: 1)
            if kauf.isPremium {
                InvZeile(title: CoreText.current("settings.premiumActive"), showsChevron: false).accessibilityElement(children: .combine)
            } else if kauf.developerUnlock {
                Button { kauf.setDeveloperUnlock(false) } label: {
                    InvZeile(title: CoreText.current("settings.devActive"), detail: CoreText.current("settings.devOff"), showsChevron: false)
                }
                .buttonStyle(.plain)
            } else {
                InvZeile(title: T("profile.free"), detail: T("profile.free.used", core.gratisGenutzt, core.gate.freeScans), showsChevron: false)
                    .accessibilityElement(children: .combine)
                Button { core.isPaywallPresented = true } label: { InvZeile(title: T("profile.premium")) }.buttonStyle(.plain)
            }
            if kauf.packCredits > 0 {
                InvZeile(title: CoreText.current("settings.paidLeft"), detail: "\(kauf.packCredits)", showsChevron: false)
                    .accessibilityElement(children: .combine)
            }
            if let bis = kauf.passExpires {
                InvZeile(title: String(format: CoreText.current("settings.passUntil"), Datum.lang(bis)), showsChevron: false)
            }
            SprachZeile()
            Button { pfad.append(.auszeichnungen) } label: {
                InvZeile(title: T("collection.badges"), detail: T("profile.badges.count", badges.unlocked.count, badges.all.count))
            }
            .buttonStyle(.plain)
            Button { pfad.append(.daten) } label: { InvZeile(title: T("profile.data")) }.buttonStyle(.plain)
            Button { pfad.append(.hilfe) } label: { InvZeile(title: T("profile.help")) }.buttonStyle(.plain)
        }
    }

    /// Kündigen und Wiederherstellen stehen offen im Profil, nicht auf einer Unterseite.
    private var abo: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { zeigtAbos = true } label: { InvZeile(title: CoreText.current("settings.cancel")) }.buttonStyle(.plain)
            Button(action: wiederherstellen) {
                InvZeile(title: CoreText.current("paywall.restore"), showsChevron: false)
                    .overlay(alignment: .trailing) { if stelltWiederHer { ProgressView() } }
            }
            .buttonStyle(.plain)
            .disabled(stelltWiederHer)
            Text(CoreText.current(kauf.isPremium ? "settings.cancel.help" : "settings.cancel.helpFree"))
                .font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
        }
    }

    private var fuss: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("profile.independent"))
            Text(core.config.displayName + " · " + String(format: CoreText.current("settings.version"), Self.version))
                .frame(minHeight: 44)
                .contentShape(Rectangle())
                .onTapGesture {
                    versionTaps += 1
                    guard versionTaps >= 7, kauf.canUseDeveloperUnlock else { return }
                    versionTaps = 0
                    kauf.setDeveloperUnlock(!kauf.developerUnlock)
                    Haptics.success()
                }
            if core.analysis.isDemo { Text(CoreText.current("settings.demoMode")) }
        }
        .font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 14)
    }

    private static var version: String {
        let info = Bundle.main.infoDictionary ?? [:]
        return "\(info["CFBundleShortVersionString"] as? String ?? "1.0") (\(info["CFBundleVersion"] as? String ?? "1"))"
    }

    private func wiederherstellen() {
        guard !stelltWiederHer else { return }
        stelltWiederHer = true
        Task { @MainActor in
            let outcome = await kauf.restorePurchases()
            stelltWiederHer = false
            if outcome == .restored { Haptics.success() }
            meldung = Kaufmeldung.nach(outcome)
        }
    }
}

/// Zeile „Sprache“: Antippen zeigt die Auswahl, der Wechsel wirkt sofort.
private struct SprachZeile: View {
    @AppStorage(FundLanguage.key) private var language = ""

    var body: some View {
        Menu { LanguagePicker().pickerStyle(.inline) } label: {
            InvZeile(title: T("profile.language"), detail: FundLanguage.options.first { $0.id == language }?.name ?? T("profile.language.system"))
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("profile.language.footer"))
    }
}

/// Nur in Testversionen: bisherige oder neue Gestaltung.
private struct GestaltungZeile: View {
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    var body: some View {
        Menu {
            Picker(T("look.title"), selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            }
            .pickerStyle(.inline)
        } label: {
            InvZeile(title: T("look.title"), detail: (LookVariant(rawValue: lookRaw) ?? .classic).title)
        }
        .buttonStyle(.plain)
        .padding(.top, 12)
    }
}

/// Unterseite des Profils: Zeilen auf weißem Grund mit Zurück-Pfeil.
private struct Profilseite<Content: View>: View {
    let titel: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) { content() }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Inv.edge)
                .padding(.bottom, 24)
        }
        .background(Inv.paper.ignoresSafeArea())
        .navigationTitle(titel)
        .navigationBarTitleDisplayMode(.inline)
        .solidHeader()
    }
}

private struct Kleintext: View {
    let text: String

    var body: some View {
        Text(text).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 12)
    }
}

/// Sicherung erstellen und einspielen, alles löschen.
private struct DatenSeite: View {
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @State private var sicherung: Sicherungswunsch?
    @State private var fragtLoeschen = false
    @State private var loeschenFehlt = false

    var body: some View {
        Profilseite(titel: T("profile.data")) {
            Button { sicherung = .erstellen } label: { InvZeile(title: T("backup.make")) }.buttonStyle(.plain)
            Button { sicherung = .einspielen } label: { InvZeile(title: T("backup.restore")) }.buttonStyle(.plain)
            Kleintext(text: T("backup.hint"))
            Button(role: .destructive) { fragtLoeschen = true } label: {
                Text(CoreText.current("settings.delete")).font(InvFont.text(17)).foregroundStyle(Inv.bad)
                    .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                    .contentShape(Rectangle())
                    .overlay(alignment: .top) { Rectangle().fill(Inv.line).frame(height: 1) }
                    .overlay(alignment: .bottom) { Rectangle().fill(Inv.line).frame(height: 1) }
            }
            .buttonStyle(.plain)
            .padding(.top, 12)
            Kleintext(text: CoreText.current("settings.delete.message"))
        }
        .sicherung($sicherung)
        .confirmationDialog(CoreText.current("settings.delete.confirmTitle"), isPresented: $fragtLoeschen, titleVisibility: .visible) {
            Button(CoreText.current("settings.delete.confirm"), role: .destructive, action: loeschen)
        } message: {
            Text(CoreText.current("settings.delete.message"))
        }
        .alert(T("delete.failed"), isPresented: $loeschenFehlt) { Button(T("common.ok")) {} }
    }

    /// Erst wenn wirklich alles gelöscht ist, beginnt die App wieder mit der Begrüßung.
    private func loeschen() {
        do {
            try Loeschen.alles(context: context, badges: badges)
            core.resetOnboarding()
        } catch {
            loeschenFehlt = true
        }
    }
}

/// Was mit den Fotos geschieht, Zustimmung zurücknehmen, Hilfe und Rechtliches.
private struct HilfeSeite: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL

    private func kern(_ key: String) -> String { String(format: CoreText.current(key), core.config.aiService.name) }

    var body: some View {
        Profilseite(titel: T("profile.help")) {
            VStack(alignment: .leading, spacing: 4) {
                Text(CoreText.current("settings.privacy.title")).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(kern("settings.privacy.body")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 12)
            Rectangle().fill(Inv.line).frame(height: 1)
            if core.config.usesAI {
                if core.hasAIConsent {
                    Button { core.withdrawAIConsent() } label: { InvZeile(title: kern("settings.consent.withdraw"), showsChevron: false) }
                        .buttonStyle(.plain)
                } else {
                    Kleintext(text: kern("settings.consent.none"))
                    Rectangle().fill(Inv.line).frame(height: 1)
                }
                link(kern("consent.privacyOf"), core.config.aiService.privacy)
            }
            link(CoreText.current("paywall.privacy"), core.config.legal.privacy)
            link(CoreText.current("paywall.terms"), core.config.legal.terms)
            if let support = core.config.legal.support { link(CoreText.current("settings.support"), support) }
            // Sprache auch in den iPhone-Einstellungen; dort stehen außerdem Kamera und Mitteilungen dieser App.
            if let settings = URL(string: UIApplication.openSettingsURLString) { link(CoreText.current("settings.language"), settings) }
            // Zeigt die Begrüßung noch einmal. Antworten und Stücke bleiben.
            Button { UserDefaults.standard.set(0, forKey: AppRoot.stageKey) } label: {
                InvZeile(title: CoreText.current("settings.restartIntro"), showsChevron: false)
            }
            .buttonStyle(.plain)
        }
    }

    private func link(_ title: String, _ url: URL) -> some View {
        Button { openURL(url) } label: { InvZeile(title: title) }.buttonStyle(.plain)
    }
}

/// Auszeichnungen als eigene Seite: ruhige Liste statt Kreise.
struct BadgesScreen: View {
    @Environment(BadgeStore.self) private var badges

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(badges.all) { badge in
                    let unlocked = badges.isUnlocked(badge.id)
                    HStack(spacing: 14) {
                        Image(systemName: unlocked ? "checkmark.circle.fill" : "circle")
                            .font(.title3).foregroundStyle(unlocked ? Inv.stamp : Inv.blue)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(badge.title).font(InvFont.text(17, weight: .semibold)).foregroundStyle(unlocked ? Inv.ink : Inv.blue)
                            Text(badge.detail).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 12)
                    .overlay(alignment: .bottom) { Rectangle().fill(Inv.line).frame(height: 1) }
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(unlocked ? .isSelected : [])
                }
            }
            .padding(.horizontal, Inv.edge)
            .padding(.bottom, 24)
        }
        .background(Inv.paper.ignoresSafeArea())
        .navigationTitle(T("collection.badges"))
        .navigationBarTitleDisplayMode(.inline)
        .solidHeader()
    }
}

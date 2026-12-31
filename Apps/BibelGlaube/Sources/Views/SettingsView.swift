import SwiftUI
import SwiftData
import StoreKit
import UIKit
import PhotoCore

/// Abschnitt der Einstellungen: Überschrift und Zeilen mit Haarlinie, ohne Kasten.
struct SettingsSection<Content: View>: View {
    var title: String?
    var footer: String?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let title {
                Text(title)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Palette.ink)
                    .titleSize()
                    .accessibilityAddTraits(.isHeader)
            }
            content
            if let footer {
                Text(footer).font(.footnote).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 10)
            }
        }
        .padding(.top, 22)
    }
}

/// Zeile mit Bedienteil rechts (Schalter, Uhrzeit, Schriftgröße); bei großer Schrift steht es darunter.
struct SettingsRow<Control: View>: View {
    let title: String
    @ViewBuilder let control: Control

    var body: some View {
        AdaptiveStack(spacing: 12) {
            Text(title).font(.body).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            control
        }
        .padding(.vertical, 5)
        .frame(minHeight: 54)
        .hairlineBelow()
    }
}

/// Datenschutz im Klartext, hinter der Zeile in den Einstellungen.
struct PrivacyPage: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(T("core.settings.privacy.title")).font(.title2.weight(.semibold)).foregroundStyle(Palette.ink).titleSize()
                    .accessibilityAddTraits(.isHeader)
                Text(T("core.settings.privacy.body")).font(.body).foregroundStyle(Palette.ink)
                Text(T("core.settings.consent.none")).font(.body).foregroundStyle(Palette.muted)
                Text(T("me.private")).font(.body).foregroundStyle(Palette.muted)
                Button { openURL(core.config.legal.privacy) } label: { LinkLabel(T("core.consent.privacyOf")) }
                    .buttonStyle(.plain)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .scrollEdges()
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 28)
        }
        .subPage(CoreText.current("settings.privacy"))
    }
}

/// Einstellungen: Lesen, Abo, Datenschutz, Sammlung, Hilfe, Rechtliches und ganz unten „Alle Daten löschen“. Eigene Seite der App,
/// weil der Abo-Block des Kerns ein farbiges Band mit festem Funkel-Symbol ist (Wunsch an den Kern in APP.md). Inhalt und
/// Pflichtteile sind dieselben: Abo verwalten, Käufe wiederherstellen, Datenschutz, alles löschen, Hilfe, Rechtliches.
struct SettingsPage: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(BadgeStore.self) private var badges
    @Environment(AppNav.self) private var nav
    @Query private var marks: [VerseMark]
    @AppStorage(Prefs.reminderBlockedKey) private var reminderBlocked = false
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @AppStorage(Prefs.fontSizeKey) private var fontSize = 19.0
    @AppStorage(Prefs.reminderOnKey) private var reminderOn = false
    @AppStorage(Prefs.reminderHourKey) private var reminderHour = 7
    @AppStorage(Prefs.reminderMinuteKey) private var reminderMinute = 0
    @AppStorage("bibel.appearance") private var appearance = 0
    @AppStorage(AppLang.key) private var language = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var showPlus = false
    @State private var showManage = false
    @State private var confirmDelete = false
    @State private var isRestoring = false
    @State private var showRestoreNotice = false
    @State private var restoreNotice: (title: String, message: String) = (title: "", message: "")
    @State private var versionTaps = 0

    private static let subscriptionID = "subscription"
    private static let appearanceKeys = ["settings.appearance.system", "settings.appearance.light", "settings.appearance.dark"]

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }
    private var notes: [VerseMark] { marks.filter(\.hasNote).sorted { $0.changedAt > $1.changedAt } }

    private var reminderDate: Binding<Date> {
        Binding {
            Calendar.current.date(bySettingHour: reminderHour, minute: reminderMinute, second: 0, of: .now) ?? .now
        } set: { new in
            let c = Calendar.current.dateComponents([.hour, .minute], from: new)
            reminderHour = c.hour ?? 7
            reminderMinute = c.minute ?? 0
            Task { await ReminderPlanner.refresh() }
        }
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    reading
                    subscription.id(Self.subscriptionID)
                    privacy
                    collection
                    help
                    legal
                    deletion
                    lookRow
                    versionLine
                }
                .scrollEdges()
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
            .task {
                // Nur für Bildschirmfotos (`-shotScrollTo subscription`): direkt zum Abo.
                guard UserDefaults.standard.string(forKey: "shotScrollTo") == "subscription" else { return }
                try? await Task.sleep(nanoseconds: 600_000_000)
                proxy.scrollTo(Self.subscriptionID, anchor: .center)
            }
        }
        .buttonStyle(.plain)
        .subPage(T("me.settings"))
        .plusPage($showPlus)
        .manageSubscriptionsSheet(isPresented: $showManage)
        .confirmationDialog(CoreText.current("settings.delete.confirmTitle"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(CoreText.current("settings.delete.confirm"), role: .destructive) { deleteAll() }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(CoreText.current("settings.delete.message"))
        }
        .alert(restoreNotice.title, isPresented: $showRestoreNotice) {
            Button(CoreText.current("common.ok"), role: .cancel) {}
        } message: {
            Text(restoreNotice.message)
        }
    }

    // MARK: Lesen

    private var reading: some View {
        SettingsSection(title: T("settings.reading")) {
            Menu {
                Picker(T("settings.translation"), selection: $translationRaw) {
                    ForEach(Translation.allCases) { Text($0.title).tag($0.rawValue) }
                }
            } label: { row(T("settings.translation"), value: translation.title) }
            fontSizeRow
            Menu {
                Picker(T("settings.language"), selection: $language) {
                    Text(T("settings.language.system")).tag("")
                    ForEach(AppLang.codes, id: \.self) { Text(AppLang.nativeName($0)).tag($0) }
                }
            } label: {
                row(T("settings.language"), value: language.isEmpty ? T("settings.language.system") : AppLang.nativeName(language))
            }
            Menu {
                Picker(T("settings.appearance"), selection: $appearance) {
                    ForEach(Self.appearanceKeys.indices, id: \.self) { Text(T(Self.appearanceKeys[$0])).tag($0) }
                }
            } label: { row(T("settings.appearance"), value: T(Self.appearanceKeys[min(max(0, appearance), 2)])) }
            reminderRows
        }
    }

    private var fontSizeRow: some View {
        SettingsRow(title: T("settings.size")) {
            HStack(spacing: 0) {
                sizeButton("minus", T("reader.font.smaller"), isOn: fontSize > 15) { fontSize = max(15, fontSize - 1) }
                Text("\(Int(fontSize))").font(.body).monospacedDigit().foregroundStyle(Palette.ink).frame(minWidth: 28)
                sizeButton("plus", T("reader.font.bigger"), isOn: fontSize < 28) { fontSize = min(28, fontSize + 1) }
            }
            .padding(.trailing, -12)
        }
    }

    private func sizeButton(_ symbol: String, _ label: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 18, weight: .semibold))
                .foregroundStyle(isOn ? Palette.accent : Palette.ring)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .disabled(!isOn)
        .accessibilityLabel(label)
        .accessibilityValue("\(Int(fontSize))")
    }

    @ViewBuilder
    private var reminderRows: some View {
        SettingsRow(title: T("settings.reminder")) {
            Toggle(T("settings.reminder"), isOn: Binding(get: { reminderOn }, set: { on in
                ReminderPlanner.set(on)
                Task { await ReminderPlanner.refresh() }
            }))
            .labelsHidden()
            .tint(Palette.accent)
        }
        if reminderBlocked && !reminderOn { ReminderBlockedNote().padding(.top, 8) }
        if reminderOn {
            SettingsRow(title: T("settings.reminderTime")) {
                DatePicker(T("settings.reminderTime"), selection: reminderDate, displayedComponents: .hourAndMinute).labelsHidden()
            }
        }
    }

    /// Einfache Zeile; der Pfeil steht nur, wo eine Auswahl oder Seite folgt.
    private func row(_ title: String, value: String? = nil, arrow: Bool = true) -> some View {
        LineRow(title: title, value: value, chevron: arrow).hairlineBelow()
    }

    // MARK: Abo

    private var subscription: some View {
        let isPremium = core.purchases.isPremium
        return SettingsSection(title: CoreText.current("settings.subscription"),
                               footer: CoreText.current(isPremium ? "settings.cancel.help" : "settings.cancel.helpFree")) {
            if isPremium {
                row(T("paywall.headline"), value: T("plus.active"), arrow: false)
            } else if core.purchases.developerUnlock {
                Button { core.purchases.setDeveloperUnlock(false) } label: { row(CoreText.current("settings.devOff"), arrow: false) }
            } else {
                Button { showPlus = true } label: { row(T("settings.plus")) }
            }
            Button { Task { await restore() } } label: { row(CoreText.current("paywall.restore"), arrow: false) }
                .disabled(isRestoring)
            Button { showManage = true } label: { row(T("plus.manage")) }
        }
    }

    // MARK: Datenschutz und Sammlung

    private var privacy: some View {
        SettingsSection(title: CoreText.current("settings.privacy")) {
            NavigationLink(value: MeRoute.privacy) { row(T("core.settings.privacy.title")) }
            Button { openURL(core.config.legal.privacy) } label: { row(T("core.consent.privacyOf")) }
        }
    }

    private var collection: some View {
        SettingsSection(title: T("me.collection")) {
            NavigationLink(value: MeRoute.highlights) { row(T("me.highlights")) }
            NavigationLink(value: MeRoute.notes) { row(T("me.notes")) }
            if !notes.isEmpty {
                if core.purchases.hasAccess {
                    ShareLink(item: NotesExport.text(notes, translation: translation)) { row(T("me.export")) }
                } else {
                    Button { showPlus = true } label: { row(T("me.export"), value: "Plus") }
                }
            }
        }
    }

    // MARK: Hilfe, Rechtliches, Löschen

    private var help: some View {
        SettingsSection(title: CoreText.current("settings.help")) {
            if let support = core.config.legal.support {
                Button { openURL(support) } label: { row(CoreText.current("settings.support")) }
            }
            Button {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            } label: { row(T("core.settings.language")) }
            Button(action: restartIntro) { row(CoreText.current("settings.restartIntro"), arrow: false) }
        }
    }

    private var legal: some View {
        SettingsSection(title: CoreText.current("settings.legal")) {
            Button { openURL(core.config.legal.privacy) } label: { row(CoreText.current("paywall.privacy")) }
            Button { openURL(core.config.legal.terms) } label: { row(CoreText.current("paywall.terms")) }
            NavigationLink(value: MeRoute.about) { row(T("me.aboutShort"), value: T("me.publicDomain")) }
        }
    }

    private var deletion: some View {
        Button { confirmDelete = true } label: {
            Text(CoreText.current("settings.delete"))
                .font(.body)
                .foregroundStyle(Palette.danger)
                .frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
                .contentShape(Rectangle())
        }
        .padding(.top, 30)
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung.
    @ViewBuilder
    private var lookRow: some View {
        if LookVariant.isTestBuild {
            Menu {
                Picker(T("look.title"), selection: $lookRaw) {
                    ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
                }
            } label: { row(T("look.title"), value: LookVariant.shown(lookRaw).title) }
                .padding(.top, 22)
        }
    }

    private var versionLine: some View {
        let info = Bundle.main.infoDictionary
        let version = "\(info?["CFBundleShortVersionString"] as? String ?? "1.0") (\(info?["CFBundleVersion"] as? String ?? "1"))"
        return VStack(spacing: 4) {
            Text(core.config.displayName).font(.footnote.weight(.semibold))
            Text(CoreText.current("settings.version").replacingOccurrences(of: "%@", with: version)).font(.caption)
        }
        .foregroundStyle(Palette.muted)
        .frame(maxWidth: .infinity, minHeight: 44)
        .contentShape(Rectangle())
        // Testzugang wie im Kern: siebenmal antippen, nur in TestFlight und Entwicklung wirksam.
        .onTapGesture {
            versionTaps += 1
            guard versionTaps >= 7, core.purchases.canUseDeveloperUnlock else { return }
            versionTaps = 0
            core.purchases.setDeveloperUnlock(!core.purchases.developerUnlock)
            Haptics.success()
        }
        .padding(.top, 24)
    }

    // MARK: Wirkung

    private func restore() async {
        isRestoring = true
        defer { isRestoring = false }
        let outcome = await core.purchases.restorePurchases()
        if outcome == .restored { Haptics.success() }
        guard let text = PlusText.restoreNotice(outcome) else { return }
        restoreNotice = text
        showRestoreNotice = true
    }

    /// Begrüßung noch einmal zeigen; Antworten und alle Einträge bleiben.
    private func restartIntro() {
        let answers = OnboardingStore.load()
        UserDefaults.standard.removeObject(forKey: WelcomeView.seenKey)
        OnboardingStore.reset()
        OnboardingStore.save(answers)
    }

    private func deleteAll() {
        guard AppReset.deleteEverything(in: context) else { return }
        badges.reset()
        nav.forgetPlace()
        Task { await ReminderPlanner.refresh() }
        core.resetOnboarding()
    }
}

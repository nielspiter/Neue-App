import SwiftUI
import SwiftData
import StoreKit
import UIKit
import PhotoCore

/// Karte der Einstellungen: ruhige Fläche, alle Ecken gleich rund (Design-Aufgabe D7).
struct SettingsCard<Content: View>: View {
    var title: String?
    var footer: String?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title { SectionLabel(title).padding(.leading, 16) }
            VStack(spacing: 0) { content }
                .background(Palette.panel, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            if let footer {
                Text(footer).font(.footnote).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 16)
            }
        }
        .padding(.top, 20)
    }
}

/// Zeile einer Karte: 52 pt, Symbol und Text aller Zeilen an derselben linken Kante. Passt der Wert nicht daneben
/// (große Schrift, lange Namen), rutscht er unter den Titel.
struct SettingsRow<Trailing: View>: View {
    let symbol: String
    let title: String
    var value: String?
    var color: Color = Palette.ink
    /// Trennlinie über der Zeile (bei der ersten einer Karte aus).
    var divided = true
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: symbol).font(.body).foregroundStyle(color == Palette.ink ? Palette.accent : color)
                .frame(width: 26)
                .accessibilityHidden(true)
            if let value {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) {
                        Text(title).lineLimit(1)
                        Spacer(minLength: 8)
                        Text(value).foregroundStyle(Palette.muted).lineLimit(1)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                        Text(value).font(.subheadline).foregroundStyle(Palette.muted)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                Text(title).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            trailing
        }
        .font(AppFont.text(17))
        .foregroundStyle(color)
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, minHeight: 52)
        .overlay(alignment: .top) {
            if divided { Rectangle().fill(Palette.line).frame(height: 1).padding(.leading, 54) }
        }
        .contentShape(Rectangle())
    }
}

extension SettingsRow where Trailing == EmptyView {
    init(symbol: String, title: String, value: String? = nil, color: Color = Palette.ink, divided: Bool = true) {
        self.init(symbol: symbol, title: title, value: value, color: color, divided: divided) { EmptyView() }
    }
}

/// Einstellungen: zuerst Sprache und Lesen, das Abo als letzte Gruppe mit drei gleich hohen Zeilen. Eigene Seite der App,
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
    private var notes: [VerseMark] { marks.filter(\.hasNote).sorted { $0.updated > $1.updated } }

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
                    collection
                    privacy
                    help
                    legal
                    subscription.id(Self.subscriptionID)
                    versionLine
                }
                .padding(.horizontal, 16)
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
        .paperBackground()
        .navigationTitle(T("me.settings"))
        .navigationBarTitleDisplayMode(.inline)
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

    // MARK: Sprache und Lesen

    private var reading: some View {
        SettingsCard {
            Menu {
                Picker(T("settings.language"), selection: $language) {
                    Text(T("settings.language.system")).tag("")
                    ForEach(AppLang.codes, id: \.self) { Text(AppLang.nativeName($0)).tag($0) }
                }
            } label: {
                SettingsRow(symbol: "character.bubble", title: T("settings.language"),
                            value: language.isEmpty ? T("settings.language.system") : AppLang.nativeName(language), divided: false) { menuArrow }
            }
            Menu {
                Picker(T("settings.translation"), selection: $translationRaw) {
                    ForEach(Translation.allCases) { Text($0.title).tag($0.rawValue) }
                }
            } label: {
                SettingsRow(symbol: "globe", title: T("settings.translation"), value: translation.title) { menuArrow }
            }
            SettingsRow(symbol: "textformat.size", title: T("settings.fontSize", Int(fontSize))) {
                Stepper(T("settings.fontSize", Int(fontSize)), value: $fontSize, in: 15...28, step: 1).labelsHidden()
            }
            SettingsRow(symbol: "bell", title: T("settings.reminder")) {
                Toggle(T("settings.reminder"), isOn: Binding(get: { reminderOn }, set: { on in
                    ReminderPlanner.set(on)
                    Task { await ReminderPlanner.refresh() }
                }))
                .labelsHidden()
                .tint(Palette.accent)
            }
            if reminderBlocked && !reminderOn {
                ReminderBlockedNote().padding(.leading, 54).padding(.trailing, 16).padding(.bottom, 4)
            }
            if reminderOn {
                SettingsRow(symbol: "clock", title: T("settings.reminderTime")) {
                    DatePicker(T("settings.reminderTime"), selection: reminderDate, displayedComponents: .hourAndMinute).labelsHidden()
                }
            }
            Menu {
                Picker(T("settings.appearance"), selection: $appearance) {
                    ForEach(Self.appearanceKeys.indices, id: \.self) { Text(T(Self.appearanceKeys[$0])).tag($0) }
                }
            } label: {
                SettingsRow(symbol: "moon", title: T("settings.appearance"),
                            value: T(Self.appearanceKeys[min(max(0, appearance), 2)])) { menuArrow }
            }
        }
    }

    private var menuArrow: some View {
        Image(systemName: "chevron.up.chevron.down").font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
            .accessibilityHidden(true)
    }

    private var arrow: some View {
        Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
            .accessibilityHidden(true)
    }

    // MARK: Sammlung

    private var collection: some View {
        SettingsCard(title: T("me.collection"), footer: T("me.private")) {
            NavigationLink { MarkList(kind: .highlights) } label: {
                SettingsRow(symbol: "highlighter", title: T("me.highlights"), divided: false) { arrow }
            }
            NavigationLink { MarkList(kind: .notes) } label: {
                SettingsRow(symbol: "note.text", title: T("me.notes")) { arrow }
            }
            if !notes.isEmpty {
                if core.purchases.hasAccess {
                    ShareLink(item: NotesExport.text(notes, translation: translation)) {
                        SettingsRow(symbol: "square.and.arrow.up", title: T("me.export"))
                    }
                } else {
                    Button { showPlus = true } label: { SettingsRow(symbol: "lock", title: T("me.export"), value: "Plus") }
                }
            }
        }
    }

    // MARK: Datenschutz

    private var privacy: some View {
        SettingsCard(title: CoreText.current("settings.privacy")) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "lock.iphone").foregroundStyle(Palette.accent).frame(width: 26).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("core.settings.privacy.title")).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
                    Text(T("core.settings.privacy.body")).font(.footnote).foregroundStyle(Palette.muted)
                    Text(T("core.settings.consent.none")).font(.footnote).foregroundStyle(Palette.muted)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(16)
            Button { openURL(core.config.legal.privacy) } label: {
                SettingsRow(symbol: "arrow.up.right.square", title: T("core.consent.privacyOf"))
            }
            Button { confirmDelete = true } label: {
                SettingsRow(symbol: "trash", title: CoreText.current("settings.delete"), color: Palette.danger)
            }
        }
    }

    // MARK: Hilfe und Rechtliches

    private var help: some View {
        SettingsCard(title: CoreText.current("settings.help")) {
            if let support = core.config.legal.support {
                Button { openURL(support) } label: {
                    SettingsRow(symbol: "questionmark.circle", title: CoreText.current("settings.support"), divided: false)
                }
            }
            Button {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            } label: {
                SettingsRow(symbol: "gearshape", title: T("core.settings.language"))
            }
            Button(action: restartIntro) {
                SettingsRow(symbol: "arrow.counterclockwise", title: CoreText.current("settings.restartIntro"))
            }
        }
    }

    private var legal: some View {
        SettingsCard(title: CoreText.current("settings.legal")) {
            Button { openURL(core.config.legal.privacy) } label: {
                SettingsRow(symbol: "hand.raised", title: CoreText.current("paywall.privacy"), divided: false)
            }
            Button { openURL(core.config.legal.terms) } label: {
                SettingsRow(symbol: "doc.text", title: CoreText.current("paywall.terms"))
            }
        }
    }

    // MARK: Abo (letzte Gruppe)

    private var subscription: some View {
        let isPremium = core.purchases.isPremium
        return SettingsCard(title: CoreText.current("settings.subscription"),
                            footer: CoreText.current(isPremium ? "settings.cancel.help" : "settings.cancel.helpFree")) {
            if isPremium {
                SettingsRow(symbol: "book", title: T("paywall.headline"), value: T("plus.active"), divided: false)
            } else if core.purchases.developerUnlock {
                Button { core.purchases.setDeveloperUnlock(false) } label: {
                    SettingsRow(symbol: "bookmark.fill", title: CoreText.current("settings.devOff"), divided: false)
                }
            } else {
                Button { showPlus = true } label: {
                    SettingsRow(symbol: "book", title: T("paywall.headline"), value: T("plus.view"), divided: false)
                }
            }
            Button { Task { await restore() } } label: {
                SettingsRow(symbol: "arrow.clockwise", title: CoreText.current("paywall.restore"))
            }
            .disabled(isRestoring)
            Button { showManage = true } label: { SettingsRow(symbol: "creditcard", title: T("plus.manage")) }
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

    /// Begrüßung und Fragebogen noch einmal zeigen; Antworten und alle Einträge bleiben.
    private func restartIntro() {
        let answers = OnboardingStore.load()
        UserDefaults.standard.removeObject(forKey: WelcomeView.seenKey)
        OnboardingStore.reset()
        OnboardingStore.save(answers)
    }

    private func deleteAll() {
        AppReset.deleteEverything(in: context)
        badges.reset()
        nav.forgetPlace()
        Task { await ReminderPlanner.refresh() }
        core.resetOnboarding()
    }
}

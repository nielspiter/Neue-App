import SwiftUI
import StoreKit
import UserNotifications
import PhotoCore

/// Einstellungen: oben das Aussehen in drei kleinen Bildern, darunter offene Zeilen in vier Gruppen. Erklärungen stehen auf der Seite dahinter, rechts steht nur der Stand.
struct SettingsView: View {
    @Environment(CoreServices.self) private var core
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.openURL) private var openURL
    @AppStorage(Prefs.appearanceKey) private var appearance = 0
    @AppStorage(AppLang.key) private var language = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var confirmDelete = false
    @State private var isRestoring = false
    @State private var notice: Notice?
    @State private var versionTaps = 0

    private struct Notice: Identifiable {
        let id = UUID()
        let title: String
        let message: String
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Txt(T("me.settings"), .title).padding(.top, 2).padding(.bottom, 10).accessibilityAddTraits(.isHeader)
                general
                subscription
                data
                help
                version
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Palette.margin)
            .padding(.bottom, 24)
        }
        .scrollForScreenshots()
        .pushedPage()
        .confirmationDialog(C("settings.delete.confirmTitle"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(C("settings.delete.confirm"), role: .destructive) {
                if deleteAll() {
                    core.resetOnboarding()
                } else {
                    notice = Notice(title: T("settings.delete.failed.title"), message: T("settings.delete.failed.text"))
                }
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(C("settings.delete.message"))
        }
        .alert(item: $notice) { info in
            Alert(title: Text(info.title), message: Text(info.message), dismissButton: .cancel(Text(C("common.ok"))))
        }
    }

    private func title(_ text: String) -> some View { Heading(text).padding(.top, 26).padding(.bottom, 2) }

    private func row(_ title: String, value: String? = nil, symbol: String? = "chevron.right", color: Color = Palette.ink,
                     action: @escaping () -> Void) -> some View {
        Button(action: action) { ListRow(title: title, value: value, symbol: symbol, color: color) }
            .buttonStyle(.plain)
    }

    private var general: some View {
        let blocked = dating.blocked.count
        return VStack(alignment: .leading, spacing: 0) {
            Heading(T("settings.appearance")).padding(.top, 6)
            AppearancePicker(selection: $appearance).padding(.top, 12).padding(.bottom, 16)
            Hair()
            Menu {
                Picker(T("settings.language"), selection: $language) {
                    Text(T("settings.language.system")).tag("")
                    ForEach(AppLang.codes, id: \.self) { Text(AppLang.nativeName($0)).tag($0) }
                }
            } label: {
                ListRow(title: T("settings.language"),
                        value: language.isEmpty ? T("settings.language.system") : AppLang.nativeName(language),
                        symbol: "chevron.up.chevron.down")
            }
            .buttonStyle(.plain)
            // Nur in Testversionen.
            if LookVariant.isTestBuild {
                Menu {
                    Picker(T("look.title"), selection: $lookRaw) {
                        ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
                    }
                } label: {
                    ListRow(title: T("look.title"), value: LookVariant.shown(lookRaw).title, symbol: "chevron.up.chevron.down")
                }
                .buttonStyle(.plain)
            }
            SwitchRow(title: T("pause.toggle"), isOn: Binding(get: { dating.paused }, set: { dating.setPaused($0) }))
            if dating.paused { FootLine(text: T("pause.detail")).padding(.vertical, 10) }
            row(T("me.blocked"), value: blocked == 0 ? T("blocked.nobody") : "\(blocked)") { nav.mePath.append(.blocked) }
        }
    }

    private var subscription: some View {
        let purchases = core.purchases
        return VStack(alignment: .leading, spacing: 0) {
            title(C("settings.subscription"))
            if purchases.developerUnlock, !purchases.isPremium {
                row(C("settings.devOff"), value: C("settings.devActive"), symbol: nil) { purchases.setDeveloperUnlock(false) }
            }
            // Solange nichts verkauft wird, gibt es auch nichts wiederherzustellen.
            if AppRecipe.sellsPlus { row(C("paywall.restore"), symbol: nil, action: restore).disabled(isRestoring) }
            row(T("settings.cancelShort"), value: purchases.isPremium ? T("plus.active") : T("settings.noPlan")) { nav.mePath.append(.cancel) }
        }
    }

    private var data: some View {
        VStack(alignment: .leading, spacing: 0) {
            title(T("settings.data"))
            row(T("me.datasheet")) { nav.mePath.append(.datasheet) }
            row(T("settings.consentRow"), value: T(core.hasAIConsent ? "settings.consent.given" : "settings.consent.notYet")) {
                nav.mePath.append(.consent)
            }
            row(C("settings.privacy"), symbol: "arrow.up.right") { openURL(core.config.legal.privacy) }
            row(C("settings.delete.confirm"), symbol: nil, color: Palette.warn) { confirmDelete = true }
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
        return VStack(alignment: .leading, spacing: 8) {
            FootLine(text: T("sample.settings"))
            FootLine(text: T("app.name") + " · " + C("settings.version", "\(number) (\(build))"))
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
        Welcome.again()
        OnboardingStore.reset()
        OnboardingStore.save(answers)
    }

    /// `false`: Die Fotos ließen sich nicht löschen. Dann bleibt auch der Rest, und der Nutzer kann es noch einmal versuchen.
    private func deleteAll() -> Bool {
        guard PhotoStore.deleteAll() else { return false }
        Companion.forget(dating.meetings)
        dating.deleteAll(now: .now)
        nav.reset()
        UserDefaults.standard.removeObject(forKey: Prefs.checkInKey)
        UserDefaults.standard.removeObject(forKey: Prefs.checkInLanguageKey)
        UserDefaults.standard.removeObject(forKey: Prefs.rulesKey)
        UserDefaults.standard.removeObject(forKey: Prefs.circlesKey)
        UserDefaults.standard.removeObject(forKey: LookVariant.storageKey)
        Welcome.again()
        Task {
            let center = UNUserNotificationCenter.current()
            let ids = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(CheckIn.prefix) }
            center.removePendingNotificationRequests(withIdentifiers: ids)
        }
        return true
    }
}

/// Aussehen wählen: derselbe gezeichnete Park bei Tag, bei Nacht oder halb und halb (wie das iPhone).
private struct AppearancePicker: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var selection: Int

    /// Reihenfolge = gespeicherter Wert (`Prefs.appearanceKey`).
    private static let keys = ["settings.appearance.system", "settings.appearance.light", "settings.appearance.dark"]

    var body: some View {
        let big = typeSize.isAccessibilitySize
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16)) : AnyLayout(HStackLayout(alignment: .top, spacing: 10))
        layout {
            ForEach(Self.keys.indices, id: \.self) { index in choice(index, big: big) }
        }
    }

    private func choice(_ index: Int, big: Bool) -> some View {
        let on = selection == index
        let shape = RoundedRectangle(cornerRadius: Palette.smallPictureRadius, style: .continuous)
        return Button {
            Haptics.tick()
            selection = index
        } label: {
            VStack(alignment: big ? .leading : .center, spacing: 8) {
                picture(index)
                    .frame(height: big ? 110 : 70)
                    .clipShape(shape)
                    .overlay { shape.strokeBorder(on ? Palette.accent : Palette.line, lineWidth: on ? 2.5 : 1) }
                Txt(T(Self.keys[index]), .note, on ? Palette.accent : Palette.ink, weight: on ? .semibold : .regular,
                    inset: big ? 40 : Typo.screenWidth * 0.72)
                    .multilineTextAlignment(big ? .leading : .center)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("settings.appearance") + ": " + T(Self.keys[index]))
        .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
    }

    @ViewBuilder
    private func picture(_ index: Int) -> some View {
        switch index {
        case 1: park(.day)
        case 2: park(.night)
        default:
            park(.day).overlay {
                park(.night).mask {
                    HStack(spacing: 0) {
                        Color.clear
                        Color.black
                    }
                }
            }
        }
    }

    /// Bewusst ohne `PlaceScene`: Dort wird im dunklen Aussehen jedes Bild zur Nacht.
    private func park(_ light: DayLight) -> some View {
        Color.clear
            .overlay { Image(PlaceMotif.park.imageName(light)).resizable().scaledToFill() }
            .clipped()
    }
}

/// Seite hinter einer Zeile der Einstellungen: Titel im Inhalt, darunter Text und Knöpfe.
private struct SettingPage<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Txt(title, .title).padding(.top, 2).padding(.bottom, 12).accessibilityAddTraits(.isHeader)
                content
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Palette.margin)
            .padding(.bottom, 24)
        }
        .scrollForScreenshots()
        .pushedPage()
    }
}

/// Blockierte Personen: Aufheben mit einem Tipp.
struct BlockedView: View {
    @Environment(ActiveDatingService.self) private var dating

    var body: some View {
        let people = dating.people.filter { dating.blocked.contains($0.id) }
        SettingPage(title: T("me.blocked")) {
            if people.isEmpty { Txt(T("blocked.empty"), .body, Palette.sub) }
            ForEach(people) { person in
                VStack(spacing: 0) {
                    HStack(spacing: 14) {
                        Portrait(person: person, size: 56)
                        VStack(alignment: .leading, spacing: 0) {
                            Txt(person.nameAge, .body, weight: .semibold, inset: 110)
                            LinkButton(T("blocked.undo")) { dating.unblock(personID: person.id) }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.vertical, 10)
                    Hair()
                }
            }
        }
    }
}

/// Ja zur Foto-KI: was mit den Bildern geschieht, Zurücknehmen und die Hinweise des Dienstes.
struct PhotoConsentView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL

    var body: some View {
        let provider = core.config.aiService
        SettingPage(title: T("settings.consentRow")) {
            Txt(T(core.hasAIConsent ? "settings.consent.given" : "settings.consent.notYet"), .heading, Palette.accent)
            Txt(C("settings.privacy.body", provider.name)).padding(.top, 8)
            if core.hasAIConsent {
                Pill(T("settings.consent.takeBack"), .second) { core.withdrawAIConsent() }.padding(.top, 22)
            } else {
                Txt(C("settings.consent.none", provider.name), .note, Palette.sub).padding(.top, 12)
            }
            Button { openURL(provider.privacy) } label: {
                ListRow(title: C("consent.privacyOf", provider.name), symbol: "arrow.up.right")
            }
            .buttonStyle(.plain)
            .padding(.top, 18)
        }
    }
}

/// Abo kündigen: Wie es geht, und der Knopf zu Apples eigener Seite.
struct CancelView: View {
    @Environment(CoreServices.self) private var core
    @State private var showManage = false

    var body: some View {
        SettingPage(title: T("settings.cancelShort")) {
            Txt(core.purchases.isPremium ? C("settings.cancel.help") : C("settings.cancel.helpFree"))
            Pill(T("settings.cancel.open"), core.purchases.isPremium ? .main : .second) { showManage = true }.padding(.top, 22)
        }
        .manageSubscriptionsSheet(isPresented: $showManage)
    }
}

/// Datenblatt (SOLL.md 10): was heute auf dem iPhone liegt, was zur Foto-KI geht, was später auf den Server geht.
struct DataSheetView: View {
    var body: some View {
        SettingPage(title: T("me.datasheet")) {
            block(T("sheet.local.title"), [T("sheet.local.1"), T("sheet.local.2"), T("sheet.local.3"), T("sheet.local.4"),
                                          T("sheet.local.5")])
            block(T("sheet.ai.title"), [T("sheet.ai.1"), T("sheet.ai.2"), T("sheet.ai.4"), T("sheet.ai.3")])
            block(T("sheet.server.title"), [T("sheet.server.1"), T("sheet.server.2")])
            block(T("sheet.never.title"), [T("sheet.never.1"), T("sheet.never.2"), T("sheet.never.3")])
        }
    }

    private func block(_ title: String, _ lines: [String]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Heading(title).padding(.bottom, 2)
            ForEach(lines, id: \.self) { line in
                Txt(line).padding(.vertical, 11)
                Hair()
            }
        }
        .padding(.bottom, 26)
    }
}

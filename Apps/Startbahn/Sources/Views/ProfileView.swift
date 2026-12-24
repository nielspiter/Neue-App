import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

/// „Ich“: Einstellungen (Sprache, Erinnerungen, Aussehen), Datenblatt, Abo und Rechtliches (`IchAllgemein`).
/// Nicht `CoreSettingsView`: Deren Datenschutz-Teil beschreibt eine Foto-Auswertung durch einen KI-Dienst, die es hier nicht gibt.
struct ProfileView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(AppNav.self) private var nav
    @Environment(\.openURL) private var openURL
    @Environment(\.jetzt) private var now
    @Query private var flights: [Flight]
    @AppStorage(AppLang.key) private var language = ""
    @AppStorage(Prefs.remindersKey) private var reminders = true
    @AppStorage(Prefs.appearanceKey) private var appearance = 0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 0) {
                        PageTitle(text: T("tab.me"), tight: true)
                        Text(T("me.summary", own.count, own.filter { $0.isUpcoming(now: now) }.count))
                            .font(Typo.text(15)).foregroundStyle(Palette.muted)
                    }
                    IchAbo()
                    einstellungen
                    IchAllgemein(titel: T("me.help"), fuss: T("me.datasheet.footer"), onAllesLoeschen: deleteAll) {
                        NavigationLink { DataSheetView() } label: { IchPfeilZeile(titel: T("me.datasheet")) }.buttonStyle(.plain)
                        if flights.contains(where: \.isSample) {
                            IchKnopf(T("sample.remove")) { DemoData.removeSamples(from: context) }
                        } else if own.isEmpty {
                            // Wer eigene Flüge hat, braucht kein Beispiel mehr.
                            IchKnopf(T("sample.show")) {
                                DemoData.seed(into: context)
                                nav.tab = .flights
                            }
                        }
                    }
                }
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .padding(.horizontal, 18).padding(.bottom, 24)
            }
            .background(Palette.paper)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var own: [Flight] { flights.filter { !$0.isSample } }

    private var einstellungen: some View {
        IchTeil(T("me.settings")) {
            if core.purchases.hasAccess {
                IchZeile(T("settings.reminders")) {
                    Toggle(T("settings.reminders"), isOn: $reminders).labelsHidden()
                }
                .onChange(of: reminders) { _, on in
                    Task {
                        if on { _ = await Reminders.requestPermission() }
                        nav.remindersDenied = await ReminderPlanner.refresh(flights: flights, hasAccess: core.purchases.hasAccess) == .denied
                    }
                }
            } else {
                // Ohne Plus bewirkt ein Schalter nichts: sagen, was es braucht.
                Button { Kasse.shared.offen = true } label: {
                    IchZeile(T("settings.reminders")) { Text(verbatim: "Plus").foregroundStyle(Palette.accent) }
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("remindersNeedPlus")
            }
            if nav.remindersDenied {
                IchKnopf(T("remind.denied") + " " + T("remind.settings")) {
                    if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
                }
            }
            IchAuswahl(T("settings.language"), wahl: $language, werte: [""] + AppLang.codes) {
                $0.isEmpty ? T("settings.language.system") : AppLang.nativeName($0)
            }
            .accessibilityIdentifier("languagePicker")
            IchAuswahl(T("settings.appearance"), wahl: $appearance, werte: [0, 1, 2]) {
                T(["settings.appearance.system", "settings.appearance.light", "settings.appearance.dark"][$0])
            }
        }
    }

    /// Alle Flüge einzeln löschen, dazu die Einstellungen.
    static func erase(_ context: ModelContext, defaults: UserDefaults = .standard) {
        for f in (try? context.fetch(FetchDescriptor<Flight>())) ?? [] { context.delete(f) }
        try? context.save()
        Prefs.reset(defaults)
    }

    private func deleteAll() {
        Self.erase(context)
        // Zugestellte Mitteilungen nennen Flug und Uhrzeit.
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        Task { await ReminderPlanner.refresh(flights: [], hasAccess: false) }
    }
}

/// Datenblatt der App (SOLL.md 8): was auf dem iPhone gespeichert wird und was wann hinausgeht.
struct DataSheetView: View {
    var body: some View {
        List {
            Section(T("sheet.local.title")) {
                row("iphone", T("sheet.local.1"))
                row("scalemass", T("sheet.local.2"))
                row("bell", T("sheet.local.3"))
            }
            Section(T("sheet.out.title")) {
                row("wifi.slash", T("sheet.out.1"))
            }
            Section(T("sheet.never.title")) {
                row("person.crop.circle.badge.xmark", T("sheet.never.1"))
                row("megaphone", T("sheet.never.2"))
                row("envelope", T("sheet.never.3"))
            }
        }
        .navigationTitle(T("me.datasheet"))
    }

    private func row(_ symbol: String, _ text: String) -> some View {
        Label { Text(text).font(.subheadline) } icon: { Image(systemName: symbol).foregroundStyle(Palette.accent) }
    }
}

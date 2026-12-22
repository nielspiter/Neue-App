import SwiftUI
import SwiftData
import PhotoCore

/// „Ich“: Einstellungen (Sprache, Erinnerungen, Aussehen), Datenblatt; Abo, Datenschutz, Hilfe und Rechtliches
/// kommen aus dem Kern (`CoreSettingsView`).
struct ProfileView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(AppNav.self) private var nav
    @Environment(\.openURL) private var openURL
    @Query private var flights: [Flight]
    @AppStorage(AppLang.key) private var language = ""
    @AppStorage(Prefs.remindersKey) private var reminders = true
    @AppStorage(Prefs.appearanceKey) private var appearance = 0

    var body: some View {
        NavigationStack {
            CoreSettingsView(layout: CoreSettingsLayout(order: [.app, .subscription, .privacy, .help, .legal]),
                             onDeleteAllData: deleteAll) {
                Section {
                    plusRow
                    LabeledContent(T("me.flights"), value: "\(own.count)")
                    LabeledContent(T("me.upcoming"), value: "\(own.filter { $0.isUpcoming() }.count)")
                } header: {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(T("tab.me")).font(Typo.head(30)).foregroundStyle(Palette.ink)
                        Text(T("me.overview")).font(Typo.text(13, .semibold, .footnote)).foregroundStyle(Palette.muted)
                    }
                    .textCase(nil)
                }

                Section {
                    Picker(selection: $language) {
                        Text(T("settings.language.system")).tag("")
                        ForEach(AppLang.codes, id: \.self) { Text(AppLang.nativeName($0)).tag($0) }
                    } label: {
                        Label(T("settings.language"), systemImage: "character.bubble")
                    }
                    .accessibilityIdentifier("languagePicker")
                    Toggle(isOn: $reminders) {
                        Label(T("settings.reminders"), systemImage: "bell")
                    }
                    .onChange(of: reminders) { _, on in
                        Task {
                            if on { _ = await Reminders.requestPermission() }
                            nav.remindersDenied = await ReminderPlanner.refresh(flights: flights, hasAccess: core.purchases.hasAccess) == .denied
                        }
                    }
                    if nav.remindersDenied {
                        Button(T("remind.denied") + " " + T("remind.settings")) {
                            if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
                        }
                        .font(Typo.text(14))
                    }
                    Picker(selection: $appearance) {
                        Text(T("settings.appearance.system")).tag(0)
                        Text(T("settings.appearance.light")).tag(1)
                        Text(T("settings.appearance.dark")).tag(2)
                    } label: {
                        Label(T("settings.appearance"), systemImage: "moon")
                    }
                } header: {
                    // Überschriften normal geschrieben statt in Großbuchstaben (Blindprüfung 15.12.).
                    Text(T("me.settings")).font(Typo.text(13, .semibold, .footnote)).foregroundStyle(Palette.muted).textCase(nil)
                }

                Section {
                    NavigationLink { DataSheetView() } label: {
                        Label(T("me.datasheet"), systemImage: "list.bullet.rectangle")
                    }
                    if flights.contains(where: \.isSample) {
                        Button(T("sample.remove")) { DemoData.removeSamples(from: context) }
                    } else {
                        Button(T("sample.show")) {
                            DemoData.seed(into: context)
                            nav.tab = .flights
                        }
                    }
                } footer: {
                    Text(T("me.datasheet.footer"))
                }
            }
            // Gleicher heller Grund wie die übrigen Reiter (Nachbildung 15.12.: grauer Systemgrund fiel aus dem Rahmen).
            .font(Typo.text(16))
            .scrollContentBackground(.hidden)
            .background(Palette.paper)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var own: [Flight] { flights.filter { !$0.isSample } }

    /// „Avinota Plus“ als schlichte weiße Zeile ganz oben, Preis rechts (Design-Abnahme D4).
    private var plusRow: some View {
        Button { if !core.purchases.hasAccess { core.isPaywallPresented = true } } label: {
            HStack {
                Text("Avinota Plus").font(Typo.text(17, .semibold)).foregroundStyle(Palette.accent)
                Spacer()
                Group {
                    if core.purchases.hasAccess {
                        Text(T("plus.active"))
                    } else if let price = core.purchases.yearly?.displayPrice {
                        Text(T("plus.perYear", price))
                    }
                }
                .font(Typo.text(15)).foregroundStyle(Palette.muted)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("plusRow")
    }

    private func deleteAll() {
        try? context.delete(model: Flight.self)
        try? context.save()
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

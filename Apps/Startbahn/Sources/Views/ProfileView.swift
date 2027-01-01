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
    @State private var showsSheet = false
    @AppStorage(AppLang.key) private var language = ""
    @AppStorage(Prefs.remindersKey) private var reminders = true
    @AppStorage(Prefs.appearanceKey) private var appearance = 0
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    TitleBlock(title: T("tab.me"), sub: T("me.summary", own.count, Plan.used(own, now: now)))
                    IchAbo().padding(.top, 16)
                    einstellungen
                    IchAllgemein(onAllesLoeschen: deleteAll) {
                        IchKnopf(T("me.datasheet")) { showsSheet = true }.accessibilityIdentifier("dataSheet")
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
                .titlePlace().rand().padding(.bottom, 16)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
            .shotBottom()
            .statusGround()
            .background(Palette.paper)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $showsSheet) { DataSheetView().onAppear { nav.sheetSeen = true } }
            #if DEBUG
            .task {
                guard ShotTime.isShot, UserDefaults.standard.bool(forKey: "shotData") else { return }
                try? await Task.sleep(for: .milliseconds(500))
                showsSheet = true
            }
            #endif
        }
    }

    private var own: [Flight] { flights.filter { !$0.isSample } }

    private var einstellungen: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(text: T("me.settings"))
            if core.purchases.hasAccess {
                SwitchRow(T("settings.reminders"), isOn: $reminders)
                    .onChange(of: reminders) { _, on in
                        Task {
                            if on { _ = await Reminders.requestPermission() }
                            nav.remindersDenied = await ReminderPlanner.refresh(flights: flights, hasAccess: core.purchases.hasAccess) == .denied
                        }
                    }
            } else {
                // Ohne Plus bewirkt ein Schalter nichts: sagen, was es braucht.
                Button { Kasse.shared.open() } label: {
                    Row(T("settings.reminders"), stacks: true) { RowText(text: T("ich.withPlus"), color: Palette.accent) }
                        .accessibilityElement(children: .combine)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("remindersNeedPlus")
            }
            if nav.remindersDenied {
                IchKnopf(T("remind.denied") + " " + T("remind.settings")) {
                    if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
                }
            }
            MenuRow(text: T("settings.language"), selection: $language,
                    options: ([""] + AppLang.codes).map { .init($0, $0.isEmpty ? T("settings.language.system") : AppLang.nativeName($0)) })
                .accessibilityIdentifier("languagePicker")
            MenuRow(text: T("settings.appearance"), selection: $appearance,
                    options: ["settings.appearance.system", "settings.appearance.light", "settings.appearance.dark"].enumerated().map { .init($0.offset, T($0.element)) })
            if LookVariant.isTestBuild {
                MenuRow(text: T("look.title"), selection: $lookRaw, options: LookVariant.allCases.map { .init($0.rawValue, $0.title) })
                    .accessibilityIdentifier("lookVariant")
            }
            Line()
        }
    }

    /// Alle Flüge einzeln löschen, dazu die Einstellungen. `false`: Es ging nicht, alles ist noch da.
    @MainActor
    @discardableResult
    static func erase(_ context: ModelContext, defaults: UserDefaults = .standard) -> Bool {
        // Auch wenn sich die Flüge nicht lesen lassen, ist nichts gelöscht.
        guard context.keep(by: { context in
            for f in try context.fetch(FetchDescriptor<Flight>()) { context.delete(f) }
            try context.save()
        }) else { return false }
        Prefs.reset(defaults)
        LogbookFile.remove()
        return true
    }

    private func deleteAll() -> Bool {
        guard Self.erase(context) else { return false }
        nav.removal = nil
        nav.typedNumber = ""
        nav.typedDay = nil
        // Zugestellte Mitteilungen nennen Flug und Uhrzeit.
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        Task { await ReminderPlanner.refresh(flights: [], hasAccess: false) }
        return true
    }
}

/// Datenblatt der App (SOLL.md 8): was auf dem iPhone gespeichert wird und was wann hinausgeht. Drei Absätze, keine Zeichen.
struct DataSheetView: View {
    static let parts: [(title: String, texts: [String])] = [
        ("sheet.local.title", ["sheet.local.1", "sheet.local.2", "sheet.local.3"]), ("sheet.out.title", ["sheet.out.1"]),
        ("sheet.never.title", ["sheet.never.1", "sheet.never.2", "sheet.never.3"])
    ]

    var body: some View {
        VStack(spacing: 0) {
            PageBar { EmptyView() }
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(text: T("me.datasheet"))
                    ForEach(Self.parts, id: \.0) { part in
                        Text(T(part.title)).schrift(.t17b).foregroundStyle(Palette.ink).padding(.top, 24).accessibilityAddTraits(.isHeader)
                        ForEach(part.texts, id: \.self) { key in
                            Text(T(key)).schrift(.t17).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 8)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .rand().padding(.bottom, 16)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
        }
        .background(Palette.paper)
        .toolbar(.hidden, for: .navigationBar)
    }
}

import SwiftUI
import SwiftData
import PhotoCore

/// „Ich“: oben das Ergebnis des Jahres wie in „Akten“, darunter Gruppen mit einfachen Zeilen auf Papier. Seltenes (Hilfe,
/// Rechtliches) liegt auf einer eigenen Seite; „Alle Daten löschen“ steht rot und abgesetzt am Ende.
@MainActor
struct ProfileView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query private var cases: [CaseFile]
    @AppStorage(AppLang.key) private var language = ""
    @AppStorage(Prefs.remindersKey) private var reminders = true
    @AppStorage(Prefs.appearanceKey) private var appearance = 0
    @Environment(\.today) private var today
    @State private var backup: BackupDocument?
    @State private var exporting = false
    @State private var importing = false
    @State private var note: String?
    @State private var managing = false
    @State private var confirmDelete = false
    /// Beim Löschen springt der Schalter auf „an“ zurück; dann nicht nach Mitteilungen fragen.
    @State private var deleting = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    head
                    plusGroup
                    settingsGroup
                    dataGroup
                    NavigationLink { HelpView() } label: { ListRow(title: T("me.help"), chevron: true) }
                        .buttonStyle(.plain)
                        .overlay(alignment: .top) { hairline }
                        .accessibilityIdentifier("helpRow")
                    Button { confirmDelete = true } label: { ListRow(title: CoreText.current("settings.delete"), color: Palette.bad) }
                        .buttonStyle(.plain)
                        .overlay(alignment: .top) { hairline }
                        .accessibilityIdentifier("deleteAll")
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
            .background(Palette.paper)
            .statusBarShield(Palette.paper)
            .toolbar(.hidden, for: .navigationBar)
            .manageSubscriptionsSheet(isPresented: $managing)
            .fileExporter(isPresented: $exporting, document: backup, contentType: .json,
                          defaultFilename: "Restitu-\(DayKey.string(today))") { result in
                backup = nil
                if case .success = result { note = T("backup.done") } else { note = T("backup.failed") }
            }
            .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in note = restore(result) }
            .alert(note ?? "", isPresented: Binding(get: { note != nil }, set: { if !$0 { note = nil } })) {
                Button(T("common.done"), role: .cancel) {}
            }
            .confirmationDialog(CoreText.current("settings.delete.confirmTitle"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(CoreText.current("settings.delete.confirm"), role: .destructive, action: deleteAll)
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(CoreText.current("settings.delete.message"))
            }
        }
    }

    private var hairline: some View { Rectangle().fill(Palette.line).frame(height: 1) }

    // MARK: Kopf

    private var head: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("tab.me")).font(Typo.head(32)).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 8)
            VStack(alignment: .leading, spacing: 2) {
                Text(T("files.recovered", String(year))).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                Text(recovered.money()).font(Typo.value(44, .largeTitle)).foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.6)
                Text(T("me.counts", cases.count, cases.filter(\.isOpen).count))
                    .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(recovered.money() + ", " + summary)
            .accessibilityIdentifier("meRecovered")
        }
    }

    // MARK: Gruppen

    private func group<Content: View>(_ title: String, @ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(title).padding(.bottom, 6)
            hairline
            content()
        }
    }

    private var plusGroup: some View {
        let purchases = core.purchases
        return group("Restitu Plus") {
            if purchases.isPremium {
                Button { managing = true } label: { ListRow(title: CoreText.current("settings.cancel"), chevron: true) }
                    .buttonStyle(.plain)
            } else {
                Button { core.isPaywallPresented = true } label: { ListRow(title: T("me.plus.open"), chevron: true) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("openPlus")
                if purchases.developerUnlock {
                    Button { purchases.setDeveloperUnlock(false) } label: { ListRow(title: CoreText.current("settings.devOff")) }
                        .buttonStyle(.plain)
                }
            }
            Button { Task { note = RestituPlusView.restoreMessage(await purchases.restorePurchases()) } } label: {
                ListRow(title: CoreText.current("paywall.restore"))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("restorePurchases")
        }
    }

    private var settingsGroup: some View {
        group(T("me.settings")) {
            Menu {
                Picker(T("settings.language"), selection: $language) {
                    Text(T("settings.language.system")).tag("")
                    ForEach(AppLang.codes, id: \.self) { Text(AppLang.nativeName($0)).tag($0) }
                }
            } label: {
                ListRow(title: T("settings.language"), value: language.isEmpty ? T("settings.language.system") : AppLang.nativeName(language), chevron: true)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("languagePicker")
            Menu {
                Picker(T("settings.appearance"), selection: $appearance) {
                    ForEach(Self.looks.indices, id: \.self) { Text(T(Self.looks[$0])).tag($0) }
                }
            } label: {
                ListRow(title: T("settings.appearance"), value: T(Self.looks[min(max(appearance, 0), 2)]), chevron: true)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("appearancePicker")
            Toggle(isOn: $reminders) {
                Text(T("settings.reminders")).font(Typo.text(17, .regular, .body)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .tint(Palette.accent)
            .padding(.vertical, 8)
            .overlay(alignment: .bottom) { hairline }
            .accessibilityIdentifier("remindersToggle")
            .onChange(of: reminders) { _, on in
                Task {
                    if on, !deleting { _ = await Reminders.requestPermission() }
                    await ReminderPlanner.refresh(cases: cases)
                }
            }
        }
    }

    /// Reihenfolge wie die gespeicherte Zahl: 0 iPhone, 1 hell, 2 dunkel.
    private static let looks = ["settings.appearance.system", "settings.appearance.light", "settings.appearance.dark"]

    private var dataGroup: some View {
        VStack(alignment: .leading, spacing: 10) {
            group(T("me.data")) {
                NavigationLink { DataSheetView() } label: { ListRow(title: T("me.datasheet"), chevron: true) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("dataSheetRow")
                if !cases.isEmpty {
                    Button {
                        backup = BackupDocument(cases: cases)
                        exporting = true
                    } label: { ListRow(title: T("backup.export")) }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("backupExport")
                }
                Button { importing = true } label: { ListRow(title: T("backup.import")) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("backupImport")
            }
            Text(T("backup.note")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var year: Int { Calendar.current.component(.year, from: today) }
    private var recovered: Double { Ledger.recovered(cases, year: year) }

    /// „zurückgeholt 2026 · Akten: 4 · offen: 2“ (Bezeichnung + Zahl: keine Ein-/Mehrzahl-Fehler)
    private var summary: String {
        T("me.header", String(year), cases.count, cases.filter(\.isOpen).count)
    }

    /// Alles weg: Akten, geplante und gezeigte Mitteilungen, eigene Einstellungen (Sprache, Aussehen, Erinnerungen, Auswahl vom Start).
    private func deleteAll() {
        deleting = true
        ReminderPlanner.cancelAll()
        for file in cases { context.delete(file) }
        try? context.save()
        Prefs.reset()
        // Zurück zur Begrüßung.
        core.resetOnboarding()
    }

    private func restore(_ result: Result<URL, Error>) -> String {
        guard case .success(let url) = result else { return T("backup.failed") }
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url), let records = BackupDocument.read(data) else { return T("backup.unreadable") }
        let known = Set(cases.map(\.uuid))
        let fresh = records.filter { !known.contains($0.uuid) }
        fresh.forEach { context.insert($0.makeCase()) }
        try? context.save()
        return T("backup.imported", fresh.count)
    }
}

/// Zeile einer Gruppe: links die Bezeichnung, rechts der Wert, bei Seiten und Auswahl ein Pfeil. Bei wenig Platz steht der
/// Wert darunter.
struct ListRow: View {
    let title: String
    var value = ""
    var color: Color = Palette.ink
    var chevron = false

    var body: some View {
        HStack(spacing: 10) {
            if value.isEmpty {
                titleText.fixedSize(horizontal: false, vertical: true).frame(maxWidth: .infinity, alignment: .leading)
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        titleText.lineLimit(1)
                        Spacer(minLength: 0)
                        valueText.lineLimit(1)
                    }
                    VStack(alignment: .leading, spacing: 2) { titleText; valueText }
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            if chevron { Image(systemName: "chevron.right").font(.footnote).foregroundStyle(Palette.muted).accessibilityHidden(true) }
        }
        .multilineTextAlignment(.leading)
        .padding(.vertical, 10)
        .frame(minHeight: 48)
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var titleText: Text { Text(title).font(Typo.text(17, .regular, .body)).foregroundColor(color) }
    private var valueText: Text { Text(value).font(Typo.text(17, .regular, .body)).foregroundColor(Palette.muted) }
}

/// „Was wo gespeichert ist“: je Angabe ein Satz (SOLL.md, Datenschutz).
struct DataSheetView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("me.local")).font(Typo.text(17, .regular, .body)).foregroundStyle(Palette.ink)
                    .padding(.bottom, 18)
                ForEach(["ds.cases", "ds.pass", "ds.letters", "ds.reminders", "ds.catalog", "ds.purchase"], id: \.self) { key in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T(key)).font(Typo.text(16, .medium, .body)).foregroundStyle(Palette.ink)
                        Text(T(key + ".where")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 12)
                    .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
                    .accessibilityElement(children: .combine)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .background(Palette.paper)
        .navigationTitle(T("me.datasheet"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// „Hilfe und Rechtliches“: was die App prüft, Kontakt, Kündigen, Datenschutz, Bedingungen.
@MainActor
struct HelpView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @AppStorage("core.stage") private var coreStage = 0
    @State private var versionTaps = 0

    private var version: String { Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "" }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(T("welcome.scope"))
                    Text(T("proc.disclaimer"))
                }
                .font(Typo.text(17, .regular, .body)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                VStack(alignment: .leading, spacing: 0) {
                    Rectangle().fill(Palette.line).frame(height: 1)
                    if let support = core.config.legal.support { row(CoreText.current("settings.support")) { openURL(support) } }
                    row(CoreText.current("paywall.privacy")) { openURL(core.config.legal.privacy) }
                    row(CoreText.current("paywall.terms")) { openURL(core.config.legal.terms) }
                    row(CoreText.current("settings.restartIntro")) { coreStage = 0 }
                }
                Text(CoreText.current(core.purchases.isPremium ? "settings.cancel.help" : "settings.cancel.helpFree"))
                    .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                // Sieben Mal tippen schaltet in Testfassungen den Testzugang um (nie in der App-Store-Fassung).
                Text(String(format: CoreText.current("settings.version"), version))
                    .font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                    .onTapGesture {
                        versionTaps += 1
                        if versionTaps >= 7, core.purchases.canUseDeveloperUnlock {
                            versionTaps = 0
                            core.purchases.setDeveloperUnlock(!core.purchases.developerUnlock)
                        }
                    }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .background(Palette.paper)
        .navigationTitle(T("me.help"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func row(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { ListRow(title: title, chevron: true) }.buttonStyle(.plain)
    }
}

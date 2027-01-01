import SwiftUI
import StoreKit
import SwiftData
import PhotoCore

/// „Ich“: oben, wie viele Akten offen und erledigt sind, jede als kleine Kehre; darunter Gruppen mit einfachen Zeilen. Seltenes
/// (Hilfe, Rechtliches) liegt auf einer eigenen Seite; „Alle Daten löschen“ steht rot am Ende.
@MainActor
struct ProfileView: View {
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Query private var cases: [CaseFile]
    @AppStorage(AppLang.key) private var language = ""
    @AppStorage(Prefs.remindersKey) private var reminders = true
    @AppStorage(Prefs.appearanceKey) private var appearance = 0
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @Environment(\.today) private var today
    @State private var backup: BackupDocument?
    @State private var exporting = false
    @State private var importing = false
    @State private var note: String?
    @State private var managing = false
    @State private var confirmDelete = false
    /// Beim Löschen springt der Schalter auf „an“ zurück; dann nicht nach Mitteilungen fragen.
    @State private var deleting = false
    /// „Jährlich“ oder „Monatlich“, sobald Apple das laufende Abo nennt.
    @State private var plan = ""
    @State private var catalog = CatalogStore.shared

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    head
                    senderCard
                    plusGroup
                    settingsGroup
                    dataGroup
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

    // MARK: Kopf

    private var head: some View {
        let open = cases.filter(\.isOpen).sorted { $0.createdAt > $1.createdAt }
        let done = cases.filter { !$0.isOpen }.sorted { $0.createdAt > $1.createdAt }
        return VStack(alignment: .leading, spacing: 4) {
            ScreenHeader(title: T("tab.me"))
            Text(Self.summary(open: open.count, done: done.count)).font(Typo.lead()).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("meSummary")
            if !cases.isEmpty {
                Button { nav.tab = .files } label: {
                    HStack(spacing: 0) {
                        let marks = Self.marks(open: open.count, done: done.count)
                        FlowMarks(open: open.prefix(marks.open).map(look), done: done.prefix(marks.done).map(look), more: marks.more)
                        Spacer(minLength: 8)
                        Chevron()
                    }
                    .frame(minHeight: 56)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("tab.files"))
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { nav.tab = .files }
                .accessibilityIdentifier("meFiles")
            }
        }
    }

    /// Der Briefkopf, mit dem der nächste Brief beginnt (`Ledger.prefill`), als kleines Blatt wie der Brief selbst.
    @ViewBuilder private var senderCard: some View {
        if let own = Ledger.sender(cases) {
            VStack(alignment: .leading, spacing: 8) {
                SectionTitle(T("me.sender"))
                VStack(alignment: .leading, spacing: 2) {
                    Text(own.passengerName).font(Typo.text(17, .medium)).foregroundStyle(Palette.ink)
                    ForEach(LetterBuilder.addressLines(own.address), id: \.self) { line in
                        Text(line).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(Palette.sheet, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay { RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Palette.edge, lineWidth: 1) }
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("meSender")
        }
    }

    private func look(_ c: CaseFile) -> MiniLane.Look { MiniLane.look(c, proceeding: catalog.proceeding(id: c.proceedingID), now: today) }

    /// „2 Akten offen, 2 erledigt“
    static func summary(open: Int, done: Int) -> String {
        TPlural("me.open", count: open, open) + ", " + TPlural("me.done", count: done, done)
    }

    /// Höchstens fünf Zeichen, offene zuerst; mindestens ein erledigtes bleibt sichtbar. Der Rest steht als „+3“ da.
    static func marks(open: Int, done: Int, limit: Int = 5) -> (open: Int, done: Int, more: Int) {
        let o = min(open, done > 0 ? limit - 1 : limit)
        let d = min(done, limit - o)
        return (o, d, open + done - o - d)
    }

    // MARK: Gruppen

    private func group<Content: View>(_ title: String, @ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(title)
            content()
        }
    }

    /// Nur für automatische Bildschirmfotos (`-shotPlus YES`, nur Testfassung): Ansicht mit laufendem Jahresabo.
    private var showsPlus: Bool {
        #if DEBUG
        if UserDefaults.standard.bool(forKey: "shotPlus") { return true }
        #endif
        return core.purchases.isPremium
    }

    private var plusGroup: some View {
        let purchases = core.purchases
        return group("Restitu Plus") {
            if showsPlus {
                Button { managing = true } label: { LinkRow(title: CoreText.current("settings.cancel"), value: plan) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("managePlus")
            } else {
                Button { core.isPaywallPresented = true } label: { LinkRow(title: T("me.plus.open")) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("openPlus")
                if purchases.developerUnlock {
                    Hairline()
                    Button { purchases.setDeveloperUnlock(false) } label: { LinkRow(title: CoreText.current("settings.devOff"), opens: false) }
                        .buttonStyle(.plain)
                }
                Hairline()
                Button { Task { note = RestituPlusView.restoreMessage(await purchases.restorePurchases()) } } label: {
                    LinkRow(title: CoreText.current("paywall.restore"), opens: false)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("restorePurchases")
            }
        }
        .task(id: purchases.isPremium) { await readPlan() }
    }

    /// Welcher Tarif läuft, sagt nur Apple.
    private func readPlan() async {
        #if DEBUG
        if UserDefaults.standard.bool(forKey: "shotPlus") { plan = T("plus.yearly"); return }
        #endif
        var found = ""
        for await entitlement in StoreKit.Transaction.currentEntitlements {
            guard case .verified(let transaction) = entitlement else { continue }
            if transaction.productID == core.config.subscriptions.yearlyID { found = T("plus.yearly") }
            if transaction.productID == core.config.subscriptions.monthlyID { found = T("plus.monthly") }
        }
        plan = found
    }

    private var settingsGroup: some View {
        group(T("me.settings")) {
            Menu {
                Picker(T("settings.language"), selection: $language) {
                    Text(T("settings.language.system")).tag("")
                    ForEach(AppLang.codes, id: \.self) { Text(AppLang.nativeName($0)).tag($0) }
                }
            } label: {
                LinkRow(title: T("settings.language"), value: language.isEmpty ? T("settings.language.system") : AppLang.nativeName(language))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("languagePicker")
            Hairline()
            Menu {
                Picker(T("settings.appearance"), selection: $appearance) {
                    ForEach(Self.looks.indices, id: \.self) { Text(T(Self.looks[$0])).tag($0) }
                }
            } label: {
                LinkRow(title: T("settings.appearance"), value: T(Self.looks[min(max(appearance, 0), 2)]))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("appearancePicker")
            Hairline()
            if LookVariant.isTestBuild {
                lookMenu
                Hairline()
            }
            Toggle(isOn: $reminders) {
                Text(T("settings.reminders")).font(Typo.text(16)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .toggleStyle(LineSwitchStyle())
            .accessibilityIdentifier("remindersToggle")
            .onChange(of: reminders) { _, on in
                Task {
                    if on, !deleting { _ = await Reminders.requestPermission() }
                    await ReminderPlanner.refresh(cases: cases)
                }
            }
        }
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung.
    private var lookMenu: some View {
        Menu {
            Picker(T("look.title"), selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            }
        } label: {
            LinkRow(title: T("look.title"), value: (LookVariant(rawValue: lookRaw) ?? .classic).title)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("lookPicker")
    }

    /// Reihenfolge wie die gespeicherte Zahl: 0 iPhone, 1 hell, 2 dunkel.
    private static let looks = ["settings.appearance.system", "settings.appearance.light", "settings.appearance.dark"]

    private var dataGroup: some View {
        group(T("me.data")) {
            NavigationLink { DataSheetView() } label: { LinkRow(title: T("me.datasheet")) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("dataSheetRow")
            Hairline()
            if !cases.isEmpty {
                Button {
                    let receipts = cases.map { ($0.uuid, ReceiptStore.shared.records($0.uuid)) }
                    let document = BackupDocument(cases: cases, receipts: Dictionary(receipts, uniquingKeysWith: { first, _ in first }))
                    // Nie eine leere Datei als gelungene Sicherung ausgeben.
                    guard !document.data.isEmpty else {
                        note = T("backup.failed")
                        return
                    }
                    backup = document
                    exporting = true
                } label: { LinkRow(title: T("backup.export")) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("backupExport")
                Hairline()
            }
            Button { importing = true } label: { LinkRow(title: T("backup.import")) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("backupImport")
            Text(T("backup.note")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 12)
            Hairline()
            NavigationLink { HelpView() } label: { LinkRow(title: T("me.help")) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("helpRow")
            Hairline()
            Button { confirmDelete = true } label: { LinkRow(title: CoreText.current("settings.delete"), opens: false, color: Palette.bad) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("deleteAll")
        }
    }

    /// Alles weg: Akten, geplante und gezeigte Mitteilungen, Belege, vorgemerkte Klagen, eigene Einstellungen (Sprache, Aussehen, Erinnerungen, Auswahl vom Start).
    private func deleteAll() {
        guard CaseStore.remove(cases, from: context) else {
            note = T("delete.failed")
            return
        }
        deleting = true
        ReminderPlanner.cancelAll()
        ReceiptStore.shared.removeAll()
        Prefs.reset()
        CatalogStore.shared.forget()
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
        // Erst die Akten, dann ihre Belege: Ohne Akte gehörten sie zu niemandem.
        guard CaseStore.add(fresh.map { $0.makeCase() }, to: context) else { return T("save.failed") }
        var lost = 0
        for record in fresh { lost += ReceiptStore.shared.restore(record.receipts ?? [], to: record.uuid) }
        return T("backup.imported", fresh.count) + (lost > 0 ? " " + T("receipts.lost", lost) : "")
    }
}

/// Die Akten als kleine Zeichen: links offene, rechts erledigte, dahinter „+3“.
private struct FlowMarks: View {
    let open: [MiniLane.Look]
    let done: [MiniLane.Look]
    let more: Int

    var body: some View {
        // Bei großer Schrift oder schmalem Gerät rücken die Zeichen zusammen, statt abgeschnitten zu werden.
        ViewThatFits(in: .horizontal) {
            row(gap: 14, middle: 36)
            row(gap: 8, middle: 16)
            VStack(alignment: .leading, spacing: 8) { marks(open, gap: 8); marks(done, gap: 8); moreText }
        }
    }

    private func row(gap: CGFloat, middle: CGFloat) -> some View {
        HStack(spacing: middle) {
            if !open.isEmpty { marks(open, gap: gap) }
            if !done.isEmpty { marks(done, gap: gap) }
            moreText
        }
    }

    private func marks(_ looks: [MiniLane.Look], gap: CGFloat) -> some View {
        HStack(spacing: gap) { ForEach(looks.indices, id: \.self) { MiniLane(look: looks[$0]) } }
    }

    @ViewBuilder private var moreText: some View {
        if more > 0 { Text("+\(more)").font(Typo.text(16)).foregroundStyle(Palette.muted).fixedSize() }
    }
}

/// „Was wo gespeichert ist“: je Angabe ein Satz (SOLL.md, Datenschutz).
struct DataSheetView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("me.local")).font(Typo.text(17, .regular, .body)).foregroundStyle(Palette.ink)
                    .padding(.bottom, 18)
                ForEach(["ds.cases", "ds.receipts", "ds.pass", "ds.letters", "ds.reminders", "ds.catalog", "ds.purchase"], id: \.self) { key in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T(key)).font(Typo.text(16, .medium, .body)).foregroundStyle(Palette.ink)
                        Text(T(key + ".where")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 12)
                    .overlay(alignment: .top) { Hairline() }
                    .accessibilityElement(children: .combine)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .background(Palette.paper)
        .statusBarShield(Palette.paper)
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
                    Hairline()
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
        .statusBarShield(Palette.paper)
        .navigationTitle(T("me.help"))
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder private func row(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { LinkRow(title: title) }.buttonStyle(.plain)
        Hairline()
    }
}

import SwiftUI
import StoreKit
import UIKit
import UniformTypeIdentifiers
import PhotoCore

/// „Profil“: dein Monat, Einstellungen, Abo, deine Daten, Hilfe und Rechtliches als ruhige Zeilen.
struct ProfileView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BudgetStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @AppStorage(MRLanguage.key) private var language = ""
    @AppStorage(MRAppearance.key) private var appearance = 0
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @AppStorage(MRPrivacy.lockKey) private var lockOn = false
    @AppStorage(MRPrivacy.hideKey) private var hideAmounts = false
    @AppStorage(NoticeReminders.onKey) private var remindersOn = true
    @State private var monthSheet: MonthValue?
    @State private var showsCategories = false
    @State private var paywall = false
    @State private var manage = false
    @State private var confirmDelete = false
    @State private var share: SharedFile?
    @State private var pickBackup = false
    @State private var restore: Backup?
    @State private var message: String?
    @State private var notificationsDenied = false
    @State private var versionTaps = 0

    /// Welcher Wert geändert werden soll.
    enum MonthValue: String, Identifiable {
        case start, income
        var id: String { rawValue }
    }

    private struct SharedFile: Identifiable {
        let url: URL
        var id: URL { url }
    }

    var body: some View {
        questions(page)
            .sheet(item: $monthSheet) { value in
                MonthValuesSheet(startDay: store.monthStartDay, income: store.monthlyIncome, focusIncome: value == .income)
            }
            .sheet(isPresented: $showsCategories) { OwnCategoriesView() }
            .sheet(item: $share, onDismiss: ExportFile.clear) { file in
                ShareSheet(url: file.url).presentationDetents([.medium, .large])
            }
            .fullScreenCover(isPresented: $paywall) { Bezahlseite { paywall = false } }
            .manageSubscriptionsSheet(isPresented: $manage)
            .fileImporter(isPresented: $pickBackup, allowedContentTypes: [.json]) { readBackup($0) }
            .task { await checkNotifications() }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in Task { await checkNotifications() } }
    }

    /// Rückfragen und Meldungen, getrennt vom Aufbau der Seite.
    private func questions<Page: View>(_ page: Page) -> some View {
        page
            .confirmationDialog(T("delete.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("delete.confirm"), role: .destructive, action: deleteAll)
            } message: {
                Text(T("delete.message"))
            }
            .confirmationDialog(T("backup.replace.title"), isPresented: Binding(get: { restore != nil }, set: { if !$0 { restore = nil } }),
                                titleVisibility: .visible) {
                if let backup = restore {
                    Button(T("backup.replace.confirm"), role: .destructive) { apply(backup) }
                }
            } message: {
                if let backup = restore {
                    Text(T("backup.replace.message", backup.created.dayShortYear, backup.data.entries.count, backup.data.pots.count, backup.data.fixed.count)
                        + (backup.isPartial ? " " + T("backup.partly") : ""))
                }
            }
            .alert(message ?? "", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
                Button(T("common.done"), role: .cancel) {}
            }
    }

    private var page: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    MRCloseHead(title: T("profile.title"), id: "closeProfile") { dismiss() }
                    VStack(alignment: .leading, spacing: 0) { month }.padding(.top, 12)
                    section(T("profile.settings")) { settings }
                    section(T("paywall.headline")) { subscription }
                    section(T("profile.yourData")) { data }
                    section(T("profile.help")) { legal }
                    footer.padding(.top, 12).id("end")
                }
                .padding(.horizontal, MRGrid.margin)
                .padding(.top, MRGrid.top)
                .padding(.bottom, 16)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .task {
                // Nur für Bildschirmfotos: der untere Teil.
                guard UserDefaults.standard.bool(forKey: "shotScroll") else { return }
                try? await Task.sleep(nanoseconds: 500_000_000)
                proxy.scrollTo("restore", anchor: .top)
            }
        }
        .mrScreen()
    }

    private func section<Rows: View>(_ title: String, @ViewBuilder rows: () -> Rows) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            MRSectionHead(title: title).padding(.bottom, 4)
            rows()
        }
        .padding(.top, 24)
    }

    // MARK: Dein Monat

    @ViewBuilder
    private var month: some View {
        Button { monthSheet = .start } label: {
            MRChoiceRow(title: T("profile.monthStart"), value: T("profile.monthStart.value", store.monthStartDay), first: true)
        }
        .buttonStyle(.plain)
        Button { monthSheet = .income } label: {
            MRChoiceRow(title: T("profile.income"), value: store.monthlyIncome > 0 ? store.monthlyIncome.shown(store.currency) : T("profile.income.none"))
        }
        .buttonStyle(.plain)
        Menu {
            ForEach(MRCurrency.codes, id: \.self) { code in Button(MRCurrency.name(code)) { store.setCurrency(code) } }
        } label: { MRChoiceRow(title: T("profile.currency"), value: MRCurrency.name(store.currency)) }
        Button { showsCategories = true } label: {
            MRChoiceRow(title: T("cat.own.title"), value: store.ownCategories.isEmpty ? T("cat.own.none") : "\(store.ownCategories.count)")
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("ownCategories")
    }

    // MARK: Einstellungen

    @ViewBuilder
    private var settings: some View {
        Menu {
            Picker(selection: $language) {
                ForEach(MRLanguage.codes, id: \.self) { Text(MRLanguage.name($0)).tag($0) }
            } label: { EmptyView() }
        } label: { MRChoiceRow(title: T("profile.language"), value: MRLanguage.name(language), first: true) }
        Menu {
            Picker(selection: $appearance) {
                ForEach(MRAppearance.choices, id: \.self) { Text(MRAppearance.title($0)).tag($0) }
            } label: { EmptyView() }
        } label: { MRChoiceRow(title: T("profile.style"), value: MRAppearance.title(appearance)) }
        MRToggleRow(title: T("profile.reminders"), note: T("profile.reminders.sub"), isOn: Binding(get: { remindersOn }, set: { setReminders($0) }))
        if remindersOn && notificationsDenied {
            Button {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            } label: { MRLink(T("profile.reminders.denied"), type: .note, color: MR.over) }
                .buttonStyle(.plain)
        }
        if MRPrivacy.canLock || lockOn {
            MRToggleRow(title: T("profile.lock"), note: T("profile.lock.sub"), isOn: Binding(get: { lockOn }, set: { setLock($0) }))
        }
        MRToggleRow(title: T("profile.hide"), note: T("profile.hide.sub"), isOn: $hideAmounts)
        if LookVariant.isTestBuild { lookMenu }
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung.
    private var lookMenu: some View {
        Menu {
            Picker(selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            } label: { EmptyView() }
        } label: { MRChoiceRow(title: T("look.title"), value: (LookVariant(rawValue: lookRaw) ?? .classic).title) }
            .accessibilityIdentifier("lookVariant")
    }

    // MARK: Abo

    @ViewBuilder
    private var subscription: some View {
        intro(core.purchases.hasAccess ? T("premium.active", AppRecipe.premiumReceiptsPerMonth)
              : T("profile.free", AppRecipe.freePots, AppRecipe.freeReceiptsPerMonth))
        if !core.purchases.hasAccess {
            action(T("premium.show"), color: MR.ac, first: true) { paywall = true }
        }
        action(T("premium.manage"), first: core.purchases.hasAccess) { manage = true }
        action(T("premium.restore")) {
            Task {
                let outcome = await core.purchases.restorePurchases()
                message = outcome == .restored ? T("premium.restored") : RestoreNote.failed(outcome)?.text
            }
        }
        .id("restore")
    }

    // MARK: Deine Daten

    @ViewBuilder
    private var data: some View {
        intro(T("profile.privacy")).padding(.bottom, 4)
        if !store.entries.isEmpty {
            action(T("profile.export2"), T("profile.export.sub"), first: true) { export(store.csv().utf8withBOM, "csv") }
        }
        if !store.isEmpty {
            action(T("backup.save"), T("backup.save.sub"), first: store.entries.isEmpty) { export(try? store.backup().encoded(), "json") }
        }
        action(T("backup.restore"), first: store.isEmpty) { pickBackup = true }
        if core.hasAIConsent {
            action(T("consent.withdraw"), T("consent.withdraw.sub", core.config.aiService.name)) { core.withdrawAIConsent() }
        }
        action(T("delete.action"), color: MR.over, arrow: false) { confirmDelete = true }
            .accessibilityIdentifier("deleteAll")
    }

    // MARK: Hilfe und Rechtliches

    @ViewBuilder
    private var legal: some View {
        if let support = core.config.legal.support { action(T("legal.support"), first: true) { openURL(support) } }
        action(T("legal.privacy"), first: core.config.legal.support == nil) { openURL(core.config.legal.privacy) }
        action(T("legal.ai", core.config.aiService.name)) { openURL(core.config.aiService.privacy) }
        action(T("legal.terms")) { openURL(core.config.legal.terms) }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("profile.noAdvice")).mr(.note).mrWrap()
            Text(T("profile.version", Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0")).mr(.note)
                .mrTap(13)
                .onTapGesture {
                    // Testzugang nur in TestFlight und Entwicklung (der Kern sperrt ihn sonst).
                    versionTaps += 1
                    guard versionTaps >= 7, core.purchases.canUseDeveloperUnlock else { return }
                    versionTaps = 0
                    core.purchases.setDeveloperUnlock(!core.purchases.developerUnlock)
                    Haptics.success()
                }
        }
        .foregroundStyle(MR.sub)
    }

    // MARK: Zeilen

    private func intro(_ text: String) -> some View {
        Text(text.mrTied).mr(.link).foregroundStyle(MR.sub).mrWrap()
    }

    private func action(_ title: String, _ sub: String? = nil, color: Color = MR.ink, first: Bool = false, arrow: Bool = true,
                        run: @escaping () -> Void) -> some View {
        Button(action: run) {
            VStack(spacing: 0) {
                if !first { MRRule() }
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(title).mr(.text).foregroundStyle(color)
                        if let sub { Text(sub).mr(.note).foregroundStyle(MR.sub) }
                    }
                    .mrWrap()
                    Spacer(minLength: 0)
                    if arrow { MRIcon(glyph: .chevronRight, size: 18).foregroundStyle(MR.mute) }
                }
                .padding(.vertical, sub == nil ? 15 : 12)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Wirkung

    private func checkNotifications() async {
        if case .none = await Reminders.promise() { notificationsDenied = true } else { notificationsDenied = false }
    }

    private func setReminders(_ on: Bool) {
        remindersOn = on
        Task {
            if on { _ = await Reminders.requestPermission() }
            await checkNotifications()
            await NoticeReminders.refresh(store)
        }
    }

    private func setLock(_ on: Bool) {
        Task {
            await AppLock.shared.turn(on: on)
            // Mit Sperre nennen Mitteilungen keinen Vertragsnamen.
            await NoticeReminders.refresh(store)
        }
    }

    private func export(_ raw: Data?, _ ending: String) {
        guard let raw, let url = ExportFile.write(raw, name: store.exportName(ending)) else {
            message = T("export.failed")
            return
        }
        share = SharedFile(url: url)
    }

    private func readBackup(_ result: Result<URL, Error>) {
        guard case .success(let url) = result else {
            message = T("statement.error.open")
            return
        }
        let open = url.startAccessingSecurityScopedResource()
        defer { if open { url.stopAccessingSecurityScopedResource() } }
        guard let raw = try? Data(contentsOf: url) else {
            message = T("statement.error.open")
            return
        }
        do {
            restore = try Backup.decode(raw)
        } catch Backup.Failure.newer {
            message = T("backup.newer")
        } catch {
            message = T("backup.unreadable")
        }
    }

    private func apply(_ backup: Backup) {
        store.replaceAll(with: backup.data)
        // Liegt sie noch nicht auf dem iPhone, sagt das die Meldung. Der neue Versuch steht über der Menüleiste.
        if store.unsaved { Haptics.warning() } else { Haptics.success() }
        let text = store.unsaved ? T("save.failed") : T("backup.restored", store.entries.count)
        Task { @MainActor in
            // Erst wenn die Rückfrage ganz zu ist, zeigt iOS die nächste Meldung.
            try? await Task.sleep(nanoseconds: 500_000_000)
            message = text
        }
    }

    private func deleteAll() {
        DataEraser.erase(store)
        Task { await DataEraser.cancelNotices(store) }
        dismiss()
        core.resetOnboarding()
    }
}

extension String {
    /// Mit Kennung am Anfang, damit Tabellenprogramme Umlaute richtig lesen.
    var utf8withBOM: Data { Data([0xEF, 0xBB, 0xBF]) + Data(utf8) }
}

/// Teilen-Blatt des iPhones.
struct ShareSheet: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

/// Monatsbeginn und Geld im Monat ändern.
struct MonthValuesSheet: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var startDay: Int
    @State private var income: AmountInput
    let focusIncome: Bool

    init(startDay: Int, income: Decimal, focusIncome: Bool) {
        _startDay = State(initialValue: startDay)
        _income = State(initialValue: AmountInput(income))
        self.focusIncome = focusIncome
    }

    var body: some View {
        MRForm(fits: true, opensKeyboard: focusIncome, hasChanges: income.isChanged || startDay != store.monthStartDay, canSave: !income.isUnreadable, onCancel: { dismiss() }, onSave: save) {
            MRTitle(T("profile.yourMonth"), icons: 1)
        } content: {
            MRFormRow(T("profile.income"), first: true) {
                MRAmountField(label: T("profile.income"), text: $income.text, currency: store.currency, opensKeyboard: focusIncome)
            }
            Menu {
                DayOfMonthPicker(day: $startDay)
            } label: { MRChoiceRow(title: T("profile.monthStart"), value: T("setup.day", startDay)) }
            MRRule()
            Text(T("profile.monthStart.hint")).mr(.link).foregroundStyle(MR.sub).mrWrap().padding(.top, 12)
        }
    }

    private func save() {
        if startDay != store.monthStartDay { store.setMonthStartDay(startDay) }
        // Nur wer das Feld ändert, ändert das Geld im Monat.
        if income.isChanged { store.setMonthlyIncome(income.value ?? 0) }
        Haptics.success()
        dismiss()
    }
}

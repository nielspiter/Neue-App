import SwiftUI
import StoreKit
import UIKit
import UniformTypeIdentifiers
import PhotoCore

/// „Profil“: dein Monat, Einstellungen, deine Daten, Abo und Rechtliches als ruhige Zeilen.
struct ProfileView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BudgetStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @AppStorage(MRLanguage.key) private var language = ""
    @AppStorage(MRAppearance.key) private var appearance = 0
    @AppStorage(MRPrivacy.lockKey) private var lockOn = false
    @AppStorage(MRPrivacy.hideKey) private var hideAmounts = false
    @AppStorage(NoticeReminders.onKey) private var remindersOn = true
    @State private var monthSheet: MonthValue?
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
                    Text(T("backup.replace.message", backup.created.dayMonthYear, backup.data.entries.count, backup.data.pots.count, backup.data.fixed.count))
                }
            }
            .alert(message ?? "", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
                Button(T("common.done"), role: .cancel) {}
            }
    }

    private var page: some View {
        VStack(spacing: 0) {
            HStack {
                Button { dismiss() } label: {
                    MRIcon(glyph: .close, size: 26).foregroundStyle(MR.ink)
                        .frame(minWidth: 44, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.close"))
                .accessibilityIdentifier("closeProfile")
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 34) {
                        month
                        settings
                        data
                        subscription
                        legal
                        footer.id("end")
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 32)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .task {
                    // Nur für Bildschirmfotos: der untere Teil.
                    guard UserDefaults.standard.bool(forKey: "shotScroll") else { return }
                    try? await Task.sleep(nanoseconds: 500_000_000)
                    proxy.scrollTo("end", anchor: .bottom)
                }
            }
        }
        .mrScreen()
    }

    // MARK: Dein Monat

    private var month: some View {
        VStack(alignment: .leading, spacing: 0) {
            MRTitle(T("profile.title"))
                .padding(.bottom, 10)
            Button { monthSheet = .start } label: { value(T("profile.monthStart"), T("profile.monthStart.value", store.monthStartDay)) }
                .buttonStyle(.plain)
            MRRule()
            Button { monthSheet = .income } label: {
                value(T("profile.income"), store.monthlyIncome > 0 ? store.monthlyIncome.shown(store.currency) : T("profile.income.none"))
            }
            .buttonStyle(.plain)
            MRRule()
            Menu {
                ForEach(MRCurrency.codes, id: \.self) { code in Button(MRCurrency.name(code)) { store.setCurrency(code) } }
            } label: { value(T("profile.currency"), MRCurrency.name(store.currency)) }
        }
    }

    // MARK: Einstellungen

    private var settings: some View {
        VStack(alignment: .leading, spacing: 0) {
            Menu {
                Picker(selection: $language) {
                    ForEach(MRLanguage.codes, id: \.self) { Text(MRLanguage.name($0)).tag($0) }
                } label: { EmptyView() }
            } label: { value(T("profile.language"), MRLanguage.name(language)) }
            MRRule()
            Menu {
                Picker(selection: $appearance) {
                    ForEach(MRAppearance.choices, id: \.self) { Text(MRAppearance.title($0)).tag($0) }
                } label: { EmptyView() }
            } label: { value(T("profile.style"), MRAppearance.title(appearance)) }
            MRRule()
            toggle(T("profile.reminders"), T("profile.reminders.sub"), isOn: Binding(get: { remindersOn }, set: { setReminders($0) }))
            if remindersOn && notificationsDenied {
                Button {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                } label: {
                    Text(T("profile.reminders.denied")).mr(.note).foregroundStyle(MR.over)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            MRRule()
            if MRPrivacy.canLock || lockOn {
                toggle(T("profile.lock"), T("profile.lock.sub"), isOn: Binding(get: { lockOn }, set: { setLock($0) }))
                MRRule()
            }
            toggle(T("profile.hide"), T("profile.hide.sub"), isOn: $hideAmounts)
        }
    }

    // MARK: Deine Daten

    private var data: some View {
        VStack(alignment: .leading, spacing: 0) {
            MRSectionHead(title: T("profile.yourData"))
            Text(T("profile.privacy")).mr(.note).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
                .padding(.bottom, 8)
            if !store.entries.isEmpty {
                action(T("profile.export2"), T("profile.export.sub")) { export(store.csv().utf8withBOM, "csv") }
                MRRule()
            }
            if !store.isEmpty {
                action(T("backup.save"), T("backup.save.sub")) { export(try? store.backup().encoded(), "json") }
                MRRule()
            }
            action(T("backup.restore"), nil) { pickBackup = true }
            if core.hasAIConsent {
                MRRule()
                action(T("consent.withdraw"), T("consent.withdraw.sub", core.config.aiService.name)) { core.withdrawAIConsent() }
            }
            MRRule()
            action(T("delete.action"), nil, color: MR.over) { confirmDelete = true }
                .accessibilityIdentifier("deleteAll")
        }
    }

    // MARK: Abo

    private var subscription: some View {
        VStack(alignment: .leading, spacing: 0) {
            MRSectionHead(title: T("paywall.headline"))
            Text(core.purchases.hasAccess ? T("premium.active", AppRecipe.premiumReceiptsPerMonth)
                 : T("profile.free", AppRecipe.freePots, AppRecipe.freeReceiptsPerMonth))
                .mr(.note).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
                .padding(.bottom, 8)
            if !core.purchases.hasAccess {
                action(T("premium.show"), nil, color: MR.ac) { paywall = true }
                MRRule()
            }
            action(T("premium.manage"), nil) { manage = true }
            MRRule()
            action(T("premium.restore"), nil) {
                Task { message = await core.purchases.restore() ? T("premium.restored") : T("pay.restore.none.message") }
            }
        }
    }

    // MARK: Rechtliches

    private var legal: some View {
        VStack(alignment: .leading, spacing: 0) {
            action(T("legal.privacy"), nil) { openURL(core.config.legal.privacy) }
            MRRule()
            action(T("legal.ai", core.config.aiService.name), nil) { openURL(core.config.aiService.privacy) }
            MRRule()
            action(T("legal.terms"), nil) { openURL(core.config.legal.terms) }
            if let support = core.config.legal.support {
                MRRule()
                action(T("legal.support"), nil) { openURL(support) }
            }
        }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("profile.noAdvice")).fixedSize(horizontal: false, vertical: true)
            Text(T("profile.version", Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"))
                .frame(minHeight: 44)
                .contentShape(Rectangle())
                .onTapGesture {
                    // Testzugang nur in TestFlight und Entwicklung (der Kern sperrt ihn sonst).
                    versionTaps += 1
                    guard versionTaps >= 7, core.purchases.canUseDeveloperUnlock else { return }
                    versionTaps = 0
                    core.purchases.setDeveloperUnlock(!core.purchases.developerUnlock)
                    Haptics.success()
                }
        }
        .mr(.note)
        .foregroundStyle(MR.sub)
    }

    // MARK: Zeilen

    private func value(_ title: String, _ value: String) -> some View {
        MRRow(minHeight: 58) {
            Text(title).mr(.bodyLarge).foregroundStyle(MR.ink).multilineTextAlignment(.leading)
        } value: {
            HStack(spacing: 6) {
                Text(value).mr(.bodyLarge).multilineTextAlignment(.leading)
                MRIcon(glyph: .chevronDown, size: 14)
            }
            .foregroundStyle(MR.sub)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private func toggle(_ title: String, _ sub: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) { texts(title, sub, MR.ink) }
            .toggleStyle(MRToggleStyle())
            .padding(.vertical, 10)
            .frame(minHeight: 58)
    }

    private func action(_ title: String, _ sub: String?, color: Color? = nil, run: @escaping () -> Void) -> some View {
        Button(action: run) {
            HStack(spacing: 12) {
                texts(title, sub, color ?? MR.ink)
                Spacer(minLength: 8)
                MRIcon(glyph: .chevronRight, size: 16).foregroundStyle(MR.mute)
            }
            .padding(.vertical, 10)
            .frame(minHeight: 58)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func texts(_ title: String, _ sub: String?, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).mr(.bodyLarge).foregroundStyle(color)
            if let sub { Text(sub).mr(.note).foregroundStyle(MR.sub) }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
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
        guard case .success(let url) = result else { return }
        let open = url.startAccessingSecurityScopedResource()
        defer { if open { url.stopAccessingSecurityScopedResource() } }
        do {
            restore = try Backup.decode(Data(contentsOf: url))
        } catch Backup.Failure.newer {
            message = T("backup.newer")
        } catch {
            message = T("backup.unreadable")
        }
    }

    private func apply(_ backup: Backup) {
        store.replaceAll(with: backup.data)
        Haptics.success()
        let text = T("backup.restored", store.entries.count)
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
        MRForm(title: T("profile.yourMonth"), canSave: !income.isUnreadable, onCancel: { dismiss() }, onSave: save) {
            MRRow {
                Text(T("profile.income")).mr(.bodyLarge).foregroundStyle(MR.ink)
            } value: {
                MRAmountField(label: T("profile.income"), text: $income.text, currency: store.currency, opensKeyboard: focusIncome)
            }
            MRRule()
            MRRow {
                Text(T("profile.monthStart")).mr(.bodyLarge).foregroundStyle(MR.ink)
            } value: {
                DayOfMonthMenu(day: $startDay)
            }
            MRRule()
            Text(T("profile.monthStart.hint")).mr(.note).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
        }
        .presentationDetents([.medium, .large])
    }

    private func save() {
        if startDay != store.monthStartDay { store.setMonthStartDay(startDay) }
        // Nur wer das Feld ändert, ändert das Geld im Monat.
        if income.isChanged { store.setMonthlyIncome(income.value ?? 0) }
        Haptics.success()
        dismiss()
    }
}

/// Tag im Monat (1–28) aus einer Liste.
struct DayOfMonthMenu: View {
    @Binding var day: Int
    var type: MRType = .bodyLarge
    /// Als kleine Fläche: Auf einen Blick zu sehen, dass sich der Tag ändern lässt.
    var isChip = false

    var body: some View {
        Menu {
            Picker(selection: $day) {
                ForEach(1...28, id: \.self) { Text(T("setup.day", $0)).tag($0) }
            } label: { EmptyView() }
        } label: {
            HStack(spacing: 5) {
                Text(T("setup.day", day)).mr(type)
                MRIcon(glyph: .chevronDown, size: 13)
            }
            .foregroundStyle(MR.ac)
            .padding(.horizontal, isChip ? 10 : 0)
            .padding(.vertical, isChip ? 5 : 0)
            .background(isChip ? MR.tint : Color.clear, in: Capsule(style: .continuous))
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
    }
}

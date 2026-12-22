import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// „Ich“: Farbtyp, Verlauf, gemerkte Teile, eigene Angaben, Sprache, Abo, Datenschutz und Hilfe.
/// Eigene Seite statt der des Kerns, damit alles in der gewählten Sprache steht und nur nennt, was es hier gibt.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \TypeReading.date, order: .reverse) private var readings: [TypeReading]
    @Query private var items: [CheckedItem]
    @State private var hints = SelfHints(answers: OnboardingStore.load())
    @State private var confirmDelete = false
    @State private var showManage = false
    @State private var restoreFailed = false
    @State private var versionTaps = 0
    let onScan: () -> Void

    private static let bottomID = "profile.bottom"
    private static let subscriptionID = "profile.subscription"

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                List {
                    typeSection
                    recordSection
                    hintSection
                    Section { LanguagePicker() }
                    subscriptionSection
                    privacySection
                    helpSection
                    version.id(Self.bottomID)
                }
                .listStyle(.plain)
                .environment(\.defaultMinListRowHeight, 48)
                .task { await scrollForShot(proxy) }
            }
            .navigationTitle(T("tab.profile"))
            .background(Ink.ground)
            .onChange(of: hints) { _, new in new.store() }
        }
        .tint(Ink.text)
        .manageSubscriptionsSheet(isPresented: $showManage)
        .confirmationDialog(coreText("settings.delete.confirmTitle"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(coreText("settings.delete.confirm"), role: .destructive, action: deleteAll)
        } message: {
            Text(T("delete.message"))
        }
        .alert(coreText("paywall.restore.none.title"), isPresented: $restoreFailed) {
            Button(coreText("common.ok"), role: .cancel) {}
        } message: {
            Text(coreText("paywall.restore.none.message"))
        }
    }

    // MARK: Farbtyp

    private var typeSection: some View {
        Section {
            if let reading = readings.first {
                Picker(T("profile.type"), selection: typeBinding(reading)) {
                    ForEach(SeasonType.allCases) { Text($0.title).tag($0) }
                }
                if reading.differs {
                    Button(T("profile.type.detected", reading.detected.title)) {
                        reading.chosenRaw = ""
                        try? context.save()
                    }
                }
            }
            Button(T("profile.redo"), action: onScan)
            if readings.contains(where: { $0.photo != nil }) {
                Button(T("drape.delete"), role: .destructive) {
                    readings.forEach { $0.photo = nil }
                    try? context.save()
                }
            }
        }
    }

    private var recordSection: some View {
        Section {
            NavigationLink { HistoryView() } label: { row(T("history.title"), "\(readings.count)") }
            if let type = readings.first?.type {
                NavigationLink { CheckedItemsView(type: type) } label: { row(T("items.title"), "\(items.count)") }
            }
        }
    }

    private var hintSection: some View {
        Section {
            HintPickers(hints: $hints)
        } header: {
            header(T("profile.section.hints"))
        } footer: {
            Text(T("profile.hints.footer")).quietText(13)
        }
    }

    // MARK: Abo

    private var subscriptionSection: some View {
        Section {
            if core.purchases.isPremium {
                Text(coreText("settings.premiumActive"))
            } else if core.purchases.developerUnlock {
                Text(coreText("settings.devActive"))
                Button(coreText("settings.devOff")) { core.purchases.setDeveloperUnlock(false) }
            } else {
                row(T("profile.free"), "\(core.gate.freeScansLeft)")
                Button(T("profile.premium")) { core.isPaywallPresented = true }
            }
            Button(coreText("paywall.restore")) {
                Task { if await core.purchases.restore() == false { restoreFailed = true } }
            }
            Button(coreText("settings.cancel")) { showManage = true }
        } header: {
            header(coreText("settings.subscription")).id(Self.subscriptionID)
        } footer: {
            Text(core.purchases.isPremium ? coreText("settings.cancel.help") : coreText("settings.cancel.helpFree")).quietText(13)
        }
    }

    // MARK: Datenschutz

    private var privacySection: some View {
        let service = core.config.aiService
        return Section {
            Text(T("privacy.long", service.name)).bodyText(Ink.quiet)
            if core.hasAIConsent {
                Button(coreText("settings.consent.withdraw", service.name)) { core.withdrawAIConsent() }
            } else {
                Text(coreText("settings.consent.none", service.name)).quietText(14)
            }
            Button(T("privacy.link")) { openURL(core.config.legal.privacy) }
            Button(coreText("consent.privacyOf", service.name)) { openURL(service.privacy) }
            Button(coreText("settings.delete"), role: .destructive) { confirmDelete = true }
        } header: {
            header(coreText("settings.privacy"))
        }
    }

    private var helpSection: some View {
        Section {
            if let support = core.config.legal.support {
                Button(coreText("settings.support")) { openURL(support) }
            }
            Button(coreText("settings.restartIntro"), action: restartIntro)
            Button(coreText("paywall.terms")) { openURL(core.config.legal.terms) }
        } header: {
            header(coreText("settings.help"))
        }
    }

    private var version: some View {
        let info = Bundle.main.infoDictionary
        let number = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return VStack(alignment: .leading, spacing: 4) {
            Text("Farbsaison \(number) (\(build))")
            Text(T("honest.note"))
            if core.analysis.isDemo { Text(coreText("settings.demoMode")) }
        }
        .quietText(13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .onTapGesture {
            // Testzugang nur in Testfassungen (nie im App Store), wie im Kern.
            versionTaps += 1
            if versionTaps >= 7, core.purchases.canUseDeveloperUnlock {
                versionTaps = 0
                core.purchases.setDeveloperUnlock(!core.purchases.developerUnlock)
            }
        }
        .listRowSeparator(.hidden)
    }

    // MARK: Bausteine

    private func header(_ title: String) -> some View {
        Text(title).sectionText().textCase(nil).padding(.top, 16)
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value).foregroundStyle(Ink.quiet).monospacedDigit()
        }
    }

    private func typeBinding(_ reading: TypeReading) -> Binding<SeasonType> {
        Binding(
            get: { reading.type },
            set: { type in
                if reading.isManual {
                    reading.detectedRaw = type.rawValue
                    reading.chosenRaw = type.rawValue
                } else {
                    reading.chosenRaw = type.rawValue == reading.detectedRaw ? "" : type.rawValue
                }
                try? context.save()
            }
        )
    }

    /// Zeigt die Begrüßung noch einmal; Antworten und Ergebnisse bleiben.
    private func restartIntro() {
        let answers = OnboardingStore.load()
        OnboardingStore.reset()
        OnboardingStore.save(answers)
        UserDefaults.standard.set(0, forKey: SeasonRoot.stageKey)
    }

    /// Alles, was `delete.message` nennt: Ergebnisse, Tücher-Foto, gemerkte Teile und Farben, Angaben, Erinnerung,
    /// Zwischenspeicher der Auswertung (Kern), Zwischendateien und die Zustimmung.
    private func deleteAll() {
        LocalData.deleteAll(context: context)
        badges.reset()
        core.resetOnboarding()
        UserDefaults.standard.set(0, forKey: SeasonRoot.stageKey)
    }

    /// Nur für Bildschirmfotos: `-shotScrollTo bottom` zeigt das Ende der Seite, `subscription` den Abo-Block.
    private func scrollForShot(_ proxy: ScrollViewProxy) async {
        guard let target = UserDefaults.standard.string(forKey: "shotScrollTo") else { return }
        for _ in 0..<4 {
            try? await Task.sleep(nanoseconds: 350_000_000)
            proxy.scrollTo(target == "subscription" ? Self.subscriptionID : Self.bottomID, anchor: target == "subscription" ? .top : .bottom)
        }
    }
}

/// Löscht alles, was die App selbst auf dem iPhone ablegt (getestet).
@MainActor
enum LocalData {
    static let keys = [Achievements.sharedKey, Achievements.drapeKey, Achievements.neighbourKey, FavoriteColors.key, SeasonRoot.welcomedKey]

    static func deleteAll(context: ModelContext) {
        // Einzeln löschen, damit auch die ausgelagerten Bilder verschwinden.
        ((try? context.fetch(FetchDescriptor<TypeReading>())) ?? []).forEach { context.delete($0) }
        ((try? context.fetch(FetchDescriptor<CheckedItem>())) ?? []).forEach { context.delete($0) }
        try? context.save()
        keys.forEach { UserDefaults.standard.removeObject(forKey: $0) }
        Reminders.cancel([ConfirmReminder.id])
        let folder = FileManager.default.temporaryDirectory
        ((try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? [])
            .forEach { try? FileManager.default.removeItem(at: $0) }
    }
}

import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// „Ich“: die letzten Selfie-Tage, Verlauf, gemerkte Teile, eigene Angaben, Sprache, Abo, Datenschutz und Hilfe.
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
    @State private var restoreNotice: RestoreNotice?
    @State private var isRestoring = false
    @State private var versionTaps = 0
    @State private var saveFailed = false
    let onScan: () -> Void

    /// Breite der Liste: Bis dorthin laufen die Trennlinien, also bis unter Pfeile und Werte.
    @State private var listWidth: CGFloat = 0

    private static let bottomID = "profile.bottom"
    private static let subscriptionID = "profile.subscription"

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                List {
                    headSection
                    Group {
                        recordSection
                        typeSection
                        Section {
                            LanguagePicker()
                            if LookVariant.isTestBuild { LookRow() }
                        }
                        subscriptionSection
                        privacySection
                        helpSection
                        version.id(Self.bottomID)
                    }
                    // Listen und Überschriften beginnen auf derselben Kante wie der Seitentitel.
                    .listRowInsets(EdgeInsets(top: 10, leading: 0, bottom: 10, trailing: 0))
                    .alignmentGuide(.listRowSeparatorTrailing) { listWidth > 0 ? listWidth : $0[.trailing] }
                }
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { listWidth = $0 }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .scrollIndicators(.hidden)
                // Der Rand liegt um die ganze Liste, damit auch die Trennlinien an ihm enden.
                .padding(.horizontal, Ink.margin)
                .font(Face.font(17))
                .environment(\.defaultMinListRowHeight, 48)
                .task { await scrollForShot(proxy) }
            }
            .clockGuard()
            .navigationTitle(T("tab.profile"))
            .toolbar(.hidden, for: .navigationBar)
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
        .alert(restoreNotice?.title ?? "", isPresented: Binding(get: { restoreNotice != nil }, set: { if !$0 { restoreNotice = nil } }),
               presenting: restoreNotice) { _ in
            Button(coreText("common.ok"), role: .cancel) {}
        } message: { Text($0.message) }
        .saveFailedAlert($saveFailed)
    }

    // MARK: Farbtyp

    /// Seitentitel, die letzten drei Selfies und was sie für den Farbtyp bedeuten.
    private var headSection: some View {
        let days = DayStrips.days(from: readings)
        return VStack(alignment: .leading, spacing: 0) {
            Text(T("tab.profile")).heroText()
            if let type = readings.first?.type, !days.isEmpty {
                DayStrips(days: days, height: 168).padding(.top, 20)
                Text(T("profile.days", type.title)).bodyText().fixedSize(horizontal: false, vertical: true).padding(.top, 14)
            }
        }
        .padding(.bottom, 8)
        .listRowInsets(EdgeInsets(top: 3, leading: 0, bottom: 0, trailing: 0))
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
    }

    private var typeSection: some View {
        Section {
            if let reading = readings.first {
                Picker(T("profile.type"), selection: typeBinding(reading)) {
                    ForEach(SeasonType.allCases) { Text($0.title).tag($0) }
                }
                if reading.differs {
                    Button(T("profile.type.detected", reading.detected.title)) {
                        reading.chosenRaw = ""
                        keep()
                    }
                }
            }
            Button(T("profile.redo"), action: onScan)
            if SelfieMemory.shared.data != nil || readings.contains(where: { $0.photo != nil }) {
                Button(T("drape.delete"), role: .destructive) {
                    if !DrapePhoto.store(nil, readings: readings, context: context) { saveFailed = true }
                }
            }
        }
    }

    private var recordSection: some View {
        Section {
            NavigationLink { HistoryView() } label: { row(T("history.title"), "\(readings.count)") }
            if let last = DrapeTestResult.load() {
                Text(T("test.last", last.date.dayMonth, last.shortTitle)).quietText()
            }
            if let type = readings.first?.type {
                NavigationLink { CheckedItemsView(type: type) } label: { row(T("items.title"), "\(items.count)") }
            }
            NavigationLink { HintsView(hints: $hints) } label: { row(T("profile.section.hints"), hints.hair?.title ?? T("profile.unset")) }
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
                isRestoring = true
                Task {
                    restoreNotice = RestoreNotice(await core.purchases.restorePurchases())
                    isRestoring = false
                }
            }
            .disabled(isRestoring)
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
            if !core.config.proxy.isConfigured { Text(T("service.text")) }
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
                reading.choose(type)
                keep()
            }
        )
    }

    /// Sichern oder sagen, dass es nicht ging; dann steht alles wieder wie davor.
    private func keep() {
        if !context.keep() { saveFailed = true }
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
        guard LocalData.deleteAll(context: context) else {
            saveFailed = true
            return
        }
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

/// Nur in Testversionen: bisherige oder neue Gestaltung der Seite „Typ“.
private struct LookRow: View {
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    var body: some View {
        Picker(T("look.title"), selection: $lookRaw) {
            ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
        }
        .accessibilityIdentifier("profile.lookVariant")
    }
}

/// Unterseite „Deine Angaben“: Naturhaarfarbe, gefärbt, Augen, Sonne, Adern.
private struct HintsView: View {
    @Binding var hints: SelfHints

    var body: some View {
        List {
            Section {
                HintPickers(hints: $hints)
            } footer: {
                Text(T("profile.hints.footer")).quietText(13)
            }
        }
        .listStyle(.plain)
        .font(Face.font(17))
        .navigationTitle(T("profile.section.hints"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Rückmeldung nach „Käufe wiederherstellen“ (Bezahlseite und „Ich“). Nur was wirklich feststeht, wird behauptet.
struct RestoreNotice: Identifiable, Equatable {
    let title: String
    let message: String
    var id: String { message }

    /// `nil`, wenn nichts zu sagen ist: gefunden (die Seite zeigt es selbst) oder vom Nutzer abgebrochen.
    init?(_ outcome: Purchases.RestoreOutcome) {
        switch outcome {
        case .restored, .cancelled:
            return nil
        case .notFound:
            title = coreText("paywall.restore.none.title")
            message = coreText("paywall.restore.none.message")
        case .unreachable:
            title = coreText("paywall.restore")
            message = coreText("paywall.restore.unreachable")
        }
    }
}

/// Löscht alles, was die App selbst auf dem iPhone ablegt (getestet).
@MainActor
enum LocalData {
    static let keys = [Achievements.sharedKey, Achievements.drapeKey, Achievements.neighbourKey, FavoriteColors.key, SeasonRoot.welcomedKey,
                       SeasonLanguage.key, DrapeTestResult.key, SeasonQuestions.indexKey, LightHint.key, LookVariant.storageKey]

    /// `false`: Es ließ sich nicht löschen, alles ist noch da. `write` nur für Tests.
    @discardableResult
    static func deleteAll(context: ModelContext, write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        guard let readings = try? context.fetch(FetchDescriptor<TypeReading>()),
              let items = try? context.fetch(FetchDescriptor<CheckedItem>()) else { return false }
        // Einzeln löschen, damit auch die ausgelagerten Bilder verschwinden.
        readings.forEach { context.delete($0) }
        items.forEach { context.delete($0) }
        guard context.keep(by: write) else { return false }
        SelfieMemory.shared.forget()
        keys.forEach { UserDefaults.standard.removeObject(forKey: $0) }
        SeasonLanguage.choose("")
        Reminders.cancel([ConfirmReminder.id])
        let folder = FileManager.default.temporaryDirectory
        ((try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? [])
            .forEach { try? FileManager.default.removeItem(at: $0) }
        return true
    }
}

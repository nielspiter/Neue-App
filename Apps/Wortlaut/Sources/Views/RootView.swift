import SwiftUI
import SwiftData
import PhotoCore

/// Menü nach Leiste-B1: Gespräche · Ordner · [● Aufnehmen] · Suche · Ich.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query(sort: \Conversation.createdAt, order: .reverse) private var conversations: [Conversation]
    /// Bleibt beim Wechsel der App-Sprache erhalten (die Ansicht wird dabei neu gezeichnet).
    @SceneStorage("wortlaut.tab") private var tab = "home"
    @State private var showRecorder = false
    @State private var showConsentNote = false
    @State private var homePath: [Conversation] = []
    @State private var rescued = 0
    @State private var askAlerts = false
    @MainActor private static var didSeed = false
    @MainActor private static var didRescue = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "home", title: T("tab.home"), systemImage: "text.bubble") {
                    ConversationsView(path: $homePath, rescued: rescued, onDismissRescued: { rescued = 0 })
                },
                ShellTab(id: "folders", title: T("tab.folders"), systemImage: "folder") {
                    FoldersView()
                },
                ShellTab(id: "search", title: T("tab.search"), systemImage: "magnifyingglass") {
                    SearchView()
                },
                ShellTab(id: "me", title: T("tab.me"), systemImage: "person") {
                    ProfileView(onBeforeDeleteAll: { homePath = [] })
                }
            ],
            selection: $tab,
            scanLabel: T("tab.record"),
            onScan: startRecording
        )
        .tint(AppRecipe.Palette.brick)
        .fullScreenCover(isPresented: $showRecorder) {
            RecordView(onFinish: { result in
                showRecorder = false
                if let result { save(result) }
            })
        }
        .alert(T("consent.alert.title"), isPresented: $showConsentNote) {
            Button(T("consent.alert.go")) { openRecorder() }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("consent.alert.body"))
        }
        .alert(T("alerts.ask.title"), isPresented: $askAlerts) {
            Button(T("alerts.ask.go")) { Task { await Reminders.requestPermission() } }
            Button(T("alerts.ask.later"), role: .cancel) {}
        } message: {
            Text(T("alerts.ask.body"))
        }
        .task { await rescueOnce() }
        .reviewPrompt(core: core, isBusy: showRecorder)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            createStarterFolders()
            // Bildschirmfotos zeigen nie die echte Aufnahme (kein Mikrofon im Simulator).
            if !UserDefaults.standard.bool(forKey: "shotScan") { openRecorder() }
        }
        .onAppear(perform: prepareForScreenshots)
    }

    /// Prüft die Gratis-Grenze und fragt vor jeder Aufnahme nach der Einwilligung (unter „Ich“ abschaltbar).
    private func startRecording() {
        let dates = conversations.map(\.createdAt)
        guard Allowance.canRecord(dates: dates, hasAccess: core.purchases.hasAccess) else {
            core.isPaywallPresented = true
            return
        }
        if ConsentNote.isOn { showConsentNote = true } else { openRecorder() }
    }

    private func openRecorder() {
        // Ein gerade abgespieltes Gespräch würde sonst mit aufgenommen.
        NotificationCenter.default.post(name: Player.stopAll, object: nil)
        showRecorder = true
    }

    private func save(_ result: RecordingResult) {
        let conversation = Conversation.make(from: result.draft, duration: result.duration)
        context.insert(conversation)
        // Der Absturzschutz verschwindet erst, wenn das Gespräch wirklich gespeichert ist.
        if (try? context.save()) != nil { RescueStore.standard.clear(result.draft.id) }
        core.notePositiveMoment()
        tab = "home"
        homePath = [conversation]
        if !offerPaywallOnce() { offerAlertsOnce() }
    }

    /// Gespräche, die durch Absturz oder leeren Akku nicht gespeichert wurden, einmal je Start der App retten.
    private func rescueOnce() async {
        guard !Self.didRescue, !showRecorder else { return }
        Self.didRescue = true
        rescued = await Rescue.run(store: .standard, context: context)
    }

    /// Nach der zweiten Aufnahme einmal fragen, ob eine Mitteilung kommen darf, wenn die Aufnahme anhält.
    private func offerAlertsOnce() {
        let key = "wortlaut.alertsAsked"
        guard !UserDefaults.standard.bool(forKey: key) else { return }
        Task { @MainActor in
            guard case .ifAllowed = await Reminders.promise() else { return }
            try? await Task.sleep(for: .seconds(1))
            UserDefaults.standard.set(true, forKey: key)
            askAlerts = true
        }
    }

    /// Bezahlseite genau einmal von selbst: nach der ersten fertigen Abschrift (Messlatte A1).
    private func offerPaywallOnce() -> Bool {
        let key = "wortlaut.firstOfferShown"
        guard !core.purchases.hasAccess, !UserDefaults.standard.bool(forKey: key) else { return false }
        UserDefaults.standard.set(true, forKey: key)
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_500_000_000)
            if !core.purchases.hasAccess { core.isPaywallPresented = true }
        }
        return true
    }

    private func createStarterFolders() {
        guard ((try? context.fetchCount(FetchDescriptor<Folder>())) ?? 0) == 0 else { return }
        let use = UserDefaults.standard.string(forKey: "wortlaut.use")
        for (index, name) in AppRecipe.starterFolders(for: use).enumerated() {
            context.insert(Folder(name: name, colorIndex: index))
        }
        try? context.save()
    }

    /// Nur für automatische Bildschirmfotos (`-seedDemo YES`, `-startTab <id>`, `-openFirst YES`).
    private func prepareForScreenshots() {
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab") { tab = start }
        if defaults.bool(forKey: "shotRecord") { showRecorder = true }
        guard defaults.bool(forKey: "seedDemo"), !Self.didSeed else { return }
        // Store-Fotos je Sprache: Beispieldaten in der Sprache der App neu anlegen, wenn sie in einer anderen Sprache vorliegen.
        let language = AppLanguageChoice.effective
        if !conversations.isEmpty {
            guard defaults.string(forKey: "wortlaut.demoLanguage") != language else {
                // Beispieldaten passen schon: nur noch das neueste Gespräch öffnen.
                if defaults.bool(forKey: "openFirst"), let first = conversations.first { homePath = [first] }
                return
            }
            // Einzeln löschen (Sammel-Löschen erreicht die schon geladenen Objekte nicht zuverlässig).
            for item in (try? context.fetch(FetchDescriptor<Conversation>())) ?? [] { context.delete(item) }
            for item in (try? context.fetch(FetchDescriptor<Folder>())) ?? [] { context.delete(item) }
            try? context.save()
        }
        Self.didSeed = true
        defaults.set(language, forKey: "wortlaut.demoLanguage")
        let first = DemoData.seed(into: context)
        if defaults.bool(forKey: "openFirst"), let first { homePath = [first] }
    }
}

/// Hinweis „Alle einverstanden?“ vor jeder Aufnahme. Ab Werk an.
enum ConsentNote {
    static let key = "wortlaut.consentEachTime"
    static var isOn: Bool {
        UserDefaults.standard.object(forKey: key) == nil ? true : UserDefaults.standard.bool(forKey: key)
    }
}

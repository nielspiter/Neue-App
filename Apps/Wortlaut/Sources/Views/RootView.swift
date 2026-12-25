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
    @Binding var rescued: Rescue.Report
    @State private var askAlerts = false
    @State private var offersPlusNext = false
    @State private var showPlus = false
    @State private var saveFailed = false
    @State private var deleteFailed = false
    @MainActor private static var didSeed = false
    @MainActor private static var didRescue = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "home", title: T("tab.home"), systemImage: "text.bubble") {
                    ConversationsView(path: $homePath, rescued: rescued, onRetryRescue: { Task { await rescue() } },
                                      onDismissRescued: { rescued = Rescue.Report() })
                },
                ShellTab(id: "folders", title: T("tab.folders"), systemImage: "folder") {
                    FoldersView()
                },
                ShellTab(id: "search", title: T("tab.search"), systemImage: "magnifyingglass") {
                    SearchView()
                },
                ShellTab(id: "me", title: T("tab.me"), systemImage: "person") {
                    ProfileView()
                }
            ],
            selection: $tab,
            scanLabel: T("tab.record"),
            onScan: startRecording
        )
        .tint(AppRecipe.Palette.brick)
        .environment(\.openPlus, { showPlus = true })
        .onReceive(NotificationCenter.default.publisher(for: Removal.willDelete)) { _ in homePath = [] }
        .fullScreenCover(isPresented: $showPlus) { PlusView { showPlus = false } }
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
            Button(T("alerts.ask.go")) { Task { await Reminders.requestPermission(); offerPlusIfNext() } }
            Button(T("alerts.ask.later"), role: .cancel) { offerPlusIfNext() }
        } message: {
            Text(T("alerts.ask.body"))
        }
        .alert(T("save.failed"), isPresented: $saveFailed) { Button(T("common.ok")) {} }
        .alert(T("me.delete.failed"), isPresented: $deleteFailed) { Button(T("common.ok")) {} }
        .onReceive(NotificationCenter.default.publisher(for: Removal.didFail)) { _ in deleteFailed = true }
        .onChange(of: showRecorder) { _, isOpen in TranscriptWork.shared.recorder(isOpen: isOpen) }
        // Auch nachholen, wenn die App mit einer Aufnahme begonnen hat.
        .task(id: showRecorder) { if !showRecorder { await rescueOnce() } }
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
        let dates = Allowance.counted(conversations.map(\.createdAt), logged: Allowance.logged())
        guard Allowance.canRecord(dates: dates, hasAccess: core.purchases.hasAccess) else {
            showPlus = true
            return
        }
        if ConsentNote.isOn { showConsentNote = true } else { openRecorder() }
    }

    private func openRecorder() {
        // Ein gerade abgespieltes Gespräch würde sonst mit aufgenommen.
        NotificationCenter.default.post(name: Player.stopAll, object: nil)
        showRecorder = true
        if !UserDefaults.standard.bool(forKey: "shotRecord") { Task { await AlertPermission.allowQuietly() } }
    }

    private func save(_ result: RecordingResult) {
        let conversation = Conversation.make(from: result.draft, duration: result.duration)
        context.insert(conversation)
        conversation.gaps = result.draft.gaps ?? []
        Allowance.note(result.draft.startedAt)
        if (try? context.save()) != nil {
            // Der Absturzschutz verschwindet erst, wenn die Tondatei nachweislich lesbar und vollständig ist.
            Task { @MainActor in
                let done = await Rescue.settle(result.draft, conversation: conversation, store: .standard, context: context)
                if !done { rescued.waiting = max(1, rescued.waiting) }
            }
        } else {
            // Ton und Text liegen weiter im Absturzschutz; beim nächsten Start wird das Gespräch daraus angelegt.
            saveFailed = true
        }
        improveTitle(of: conversation)
        core.notePositiveMoment()
        tab = "home"
        homePath = [conversation]
        offerOnce()
    }

    /// Kann das iPhone selbst zusammenfassen, liest dasselbe Modell das Gespräch und findet einen besseren Titel.
    /// Nur, solange niemand den vorgeschlagenen geändert und das Gespräch nicht gelöscht hat.
    private func improveTitle(of conversation: Conversation) {
        guard OnDeviceSummary.isAvailable, let id = conversation.recordingID else { return }
        let suggested = conversation.title
        let paragraphs = conversation.segments.map(\.text)
        let language = conversation.languageCode
        let mark = Removal.log.count
        Task { @MainActor in
            guard let better = await OnDeviceTitle.write(paragraphs, languageCode: language),
                  !Removal.wasDeleted(id, since: mark), conversation.title == suggested else { return }
            conversation.title = better
            try? context.save()
        }
    }

    /// Gespräche, die durch Absturz oder leeren Akku nicht gespeichert wurden, einmal je Start der App retten.
    private func rescueOnce() async {
        guard !Self.didRescue, !showRecorder else { return }
        Self.didRescue = true
        // Reste vom letzten Teilen, falls die App dabei beendet wurde.
        Exporter.clearShared()
        await rescue()
    }

    private func rescue() async {
        rescued = await Rescue.run(store: .standard, context: context)
    }

    /// Nach der ersten fertigen Abschrift je einmal, nacheinander: Mitteilung „angehalten“ und danach die Bezahlseite.
    private func offerOnce() {
        let defaults = UserDefaults.standard
        offersPlusNext = !core.purchases.hasAccess && !defaults.bool(forKey: "wortlaut.firstOfferShown")
        Task { @MainActor in
            let asks = await AlertPermission.status() == .open && !defaults.bool(forKey: "wortlaut.alertsAsked")
            try? await Task.sleep(for: .seconds(2.5))
            guard !showRecorder else { return }
            if asks {
                defaults.set(true, forKey: "wortlaut.alertsAsked")
                askAlerts = true
            } else {
                offerPlusIfNext()
            }
        }
    }

    private func offerPlusIfNext() {
        guard offersPlusNext, !showRecorder, !core.purchases.hasAccess else { return }
        offersPlusNext = false
        UserDefaults.standard.set(true, forKey: "wortlaut.firstOfferShown")
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(0.8))
            if !showRecorder { showPlus = true }
        }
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
        if defaults.bool(forKey: "shotRecord") || defaults.bool(forKey: "qaRecord") { showRecorder = true }
        if defaults.bool(forKey: "showPaywall") { showPlus = true }
        switch defaults.string(forKey: "shotRescue") {
        case "waiting": rescued = Rescue.Report(rescued: 0, waiting: 1, lost: 0)
        case "done": rescued = Rescue.Report(rescued: 1, waiting: 0, lost: 0)
        default: break
        }
        guard defaults.bool(forKey: "seedDemo"), !Self.didSeed else { return }
        // Store-Fotos je Sprache: Beispieldaten in der Sprache der App neu anlegen, wenn sie in einer anderen Sprache vorliegen.
        let language = AppLanguageChoice.effective
        if !conversations.isEmpty {
            guard defaults.string(forKey: "wortlaut.demoLanguage") != DemoData.signature(language) else {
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
        defaults.set(DemoData.signature(language), forKey: "wortlaut.demoLanguage")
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

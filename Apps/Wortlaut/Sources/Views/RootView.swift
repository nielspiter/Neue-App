import SwiftUI
import SwiftData
import PhotoCore

/// Menüleiste mit Gespräche, Ordner, Suche und Profil, bei den Gesprächen darüber „Aufnehmen“. Ein einziger Seitenstapel liegt um sie herum, deshalb
/// verschwindet die Leiste, sobald ein Gespräch, ein Ordner oder eine Einstellung offen ist.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query(sort: \Conversation.createdAt, order: .reverse) private var conversations: [Conversation]
    /// Bleibt beim Wechsel der App-Sprache erhalten (die Ansicht wird dabei neu gezeichnet).
    @SceneStorage("wortlaut.tab") private var tab = "home"
    @State private var showRecorder = false
    /// Vor dieser Aufnahme wurde das Einverständnis bestätigt.
    @State private var consentConfirmed = false
    @State private var showConsent = false
    @State private var showQuestions = false
    @State private var questions = OpenQuestions.both
    /// Nach dem Schließen eines Blatts geht es hier weiter (zwei Blätter gleichzeitig zeigt iOS nicht).
    @State private var startsNext = false
    @State private var path = NavigationPath()
    @Binding var rescued: Rescue.Report
    @State private var askAlerts = false
    @State private var offersPlusNext = false
    @State private var showPlus = false
    @State private var saveFailed = false
    @State private var deleteFailed = false
    @MainActor private static var didSeed = false
    @MainActor private static var didRescue = false

    var body: some View {
        NavigationStack(path: $path) {
            AppShell(selection: $tab, onRecord: startRecording) { page($0).pageText() }
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: Conversation.self) { TranscriptView(conversation: $0) }
                .navigationDestination(for: SearchTarget.self) { target in
                    if let conversation = conversations.first(where: { $0.id == target.id }) {
                        TranscriptView(conversation: conversation, startAt: target.time)
                    }
                }
                .navigationDestination(for: Folder.self) { folder in
                    ConversationList(title: folder.name, items: conversations.filter { $0.folder?.id == folder.id }).pageText()
                }
                .navigationDestination(for: FolderFilter.self) { _ in
                    ConversationList(title: T("folders.none"), items: conversations.filter { $0.folder == nil }).pageText()
                }
                .navigationDestination(for: Route.self) { route in
                    Group {
                        switch route {
                        case .dataSheet: DataSheetView()
                        case .recognitionLanguage: RecognitionLanguageView()
                        case .sharing: ExportSettingsView()
                        }
                    }
                    .pageText()
                }
        }
        .tint(AppRecipe.Palette.ink)
        .environment(\.openPlus, { showPlus = true })
        .onReceive(NotificationCenter.default.publisher(for: Removal.willDelete)) { _ in path = NavigationPath() }
        .fullScreenCover(isPresented: $showPlus) { PlusView { showPlus = false } }
        .fullScreenCover(isPresented: $showRecorder) {
            RecordView(isConsentConfirmed: consentConfirmed, onFinish: { result in
                showRecorder = false
                if let result { save(result) }
            })
        }
        .fullScreenCover(isPresented: $showQuestions, onDismiss: { if takeNext() { askConsent() } }) {
            QuestionsPage(questions: questions, onDone: { startsNext = true; showQuestions = false }, onCancel: { showQuestions = false })
        }
        .sheet(isPresented: $showConsent, onDismiss: { if takeNext() { openRecorder(confirmed: true) } }) {
            ConsentSheet(onConfirm: { startsNext = true; showConsent = false }, onCancel: { showConsent = false })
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
        .onChange(of: showRecorder) { _, isOpen in
            TranscriptWork.shared.recorder(isOpen: isOpen)
            SummaryWork.shared.recorder(isOpen: isOpen)
        }
        // Auch nachholen, wenn die App mit einer Aufnahme begonnen hat.
        .task(id: showRecorder) { if !showRecorder { await rescueOnce() } }
        .reviewPrompt(core: core, isBusy: showRecorder)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            createStarterFolders()
            // Bildschirmfotos zeigen nie die echte Aufnahme (kein Mikrofon im Simulator).
            if !UserDefaults.standard.bool(forKey: "shotScan") { startRecording() }
        }
        .onAppear(perform: prepareForScreenshots)
    }

    @ViewBuilder
    private func page(_ tab: AppTab) -> some View {
        switch tab {
        case .home:
            ConversationsView(path: $path, rescued: rescued, onRetryRescue: { Task { await rescue() } },
                              onDismissRescued: { rescued = Rescue.Report() })
        case .folders: FoldersView(path: $path)
        case .search: SearchView(path: $path)
        case .me: ProfileView(path: $path)
        }
    }

    /// Weg zur Aufnahme: Gratis-Grenze, noch offene Fragen des iPhones, Einverständnis.
    private func startRecording() {
        let dates = Allowance.counted(conversations.map(\.createdAt), logged: Allowance.logged())
        guard Allowance.canRecord(dates: dates, hasAccess: core.purchases.hasPlus) else {
            showPlus = true
            return
        }
        questions = OpenQuestions.current
        if questions.isEmpty { askConsent() } else { showQuestions = true }
    }

    private func askConsent() {
        if ConsentNote.asks(isOn: ConsentNote.isOn, conversations: conversations.count, recorded: Allowance.logged().count) {
            showConsent = true
        } else {
            openRecorder(confirmed: false)
        }
    }

    private func takeNext() -> Bool {
        defer { startsNext = false }
        return startsNext
    }

    private func openRecorder(confirmed: Bool) {
        // Ein gerade abgespieltes Gespräch würde sonst mit aufgenommen.
        NotificationCenter.default.post(name: Player.stopAll, object: nil)
        consentConfirmed = confirmed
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
        open(conversation)
        offerOnce()
    }

    private func open(_ conversation: Conversation) {
        path = NavigationPath()
        path.append(conversation)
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
        offersPlusNext = !core.purchases.hasPlus && !defaults.bool(forKey: "wortlaut.firstOfferShown")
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
        guard offersPlusNext, !showRecorder, !core.purchases.hasPlus else { return }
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

    /// Nur für automatische Bildschirmfotos (`-seedDemo YES`, `-startTab <id>`, `-openFirst YES`, `-openNumber 3`).
    private func prepareForScreenshots() {
        let defaults = UserDefaults.standard
        guard !Self.didSeed else { return }
        if let start = defaults.string(forKey: "startTab") { tab = start }
        if defaults.bool(forKey: "shotRecord") || defaults.bool(forKey: "qaRecord") { consentConfirmed = true; showRecorder = true }
        if defaults.bool(forKey: "showPaywall") { showPlus = true }
        if defaults.bool(forKey: "shotConsent") { showConsent = true }
        if defaults.string(forKey: "shotSheet") == "sharing" { path.append(Route.sharing) }
        if defaults.bool(forKey: "shotQuestions") { questions = OpenQuestions(microphone: false, speech: true); showQuestions = true }
        switch defaults.string(forKey: "shotRescue") {
        case "waiting": rescued = Rescue.Report(rescued: 0, waiting: 1, lost: 0)
        case "done": rescued = Rescue.Report(rescued: 1, waiting: 0, lost: 0)
        default: break
        }
        let isEmpty = defaults.bool(forKey: "seedEmpty")
        guard defaults.bool(forKey: "seedDemo") || isEmpty else { return }
        Self.didSeed = true
        // Beispiele ersetzen immer alles, was von einem früheren Start noch da ist, auch ohne neue Installation.
        // Einzeln löschen (Sammel-Löschen erreicht die schon geladenen Objekte nicht zuverlässig).
        for item in (try? context.fetch(FetchDescriptor<Conversation>())) ?? [] { context.delete(item) }
        for item in (try? context.fetch(FetchDescriptor<Folder>())) ?? [] { context.delete(item) }
        try? context.save()
        BandCache.forgetAll()
        guard !isEmpty else { return }
        let seeded = DemoData.seed(into: context)
        let number = defaults.bool(forKey: "openFirst") ? 1 : defaults.integer(forKey: "openNumber")
        if number > 0, seeded.count >= number { open(seeded[number - 1]) }
    }
}

/// „Sind alle einverstanden?“ vor jeder Aufnahme. Ab Werk an.
enum ConsentNote {
    static let key = "wortlaut.consentEachTime"
    static var isOn: Bool {
        UserDefaults.standard.object(forKey: key) == nil ? true : UserDefaults.standard.bool(forKey: key)
    }

    /// Unter „Profil“ abschaltbar, aber vor der allerersten Aufnahme kommt die Frage immer.
    static func asks(isOn: Bool, conversations: Int, recorded: Int) -> Bool { isOn || (conversations == 0 && recorded == 0) }
}

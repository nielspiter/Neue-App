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
    @MainActor private static var didSeed = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "home", title: T("tab.home"), systemImage: "text.bubble") {
                    ConversationsView(path: $homePath, onRecord: startRecording)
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
            scanTitle: T("tab.record"),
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
            Button(T("consent.alert.go")) {
                UserDefaults.standard.set(true, forKey: "wortlaut.consentSeen")
                showRecorder = true
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("consent.alert.body"))
        }
        .reviewPrompt(core: core, isBusy: showRecorder)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            createStarterFolders()
            // Bildschirmfotos zeigen nie die echte Aufnahme (kein Mikrofon im Simulator).
            if !UserDefaults.standard.bool(forKey: "shotScan") { showRecorder = true }
        }
        .onAppear(perform: prepareForScreenshots)
    }

    /// Prüft die Gratis-Grenze; zeigt vor der ersten Aufnahme (nach dem Einstieg) bei Bedarf den Einwilligungs-Hinweis.
    private func startRecording() {
        let dates = conversations.map(\.createdAt)
        guard Allowance.canRecord(dates: dates, hasAccess: core.purchases.hasAccess) else {
            core.isPaywallPresented = true
            return
        }
        let wantsNote = UserDefaults.standard.object(forKey: "wortlaut.consentEachTime") as? Bool ?? false
        if wantsNote && UserDefaults.standard.bool(forKey: "wortlaut.consentSeen") {
            showConsentNote = true
        } else {
            UserDefaults.standard.set(true, forKey: "wortlaut.consentSeen")
            showRecorder = true
        }
    }

    private func save(_ result: RecordingResult) {
        let date = Date.now
        let fallback = T("conversation.untitled", date.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened, locale: AppLanguageChoice.locale)))
        let conversation = Conversation(
            title: TitleSuggestion.make(from: result.segments, date: date, fallback: fallback),
            createdAt: date, duration: result.duration, audioFile: result.fileName,
            segments: result.segments, languageCode: result.languageCode
        )
        context.insert(conversation)
        try? context.save()
        core.notePositiveMoment()
        tab = "home"
        homePath = [conversation]
        offerPaywallOnce()
    }

    /// Bezahlseite genau einmal von selbst: nach der ersten fertigen Abschrift (Messlatte A1).
    private func offerPaywallOnce() {
        let key = "wortlaut.firstOfferShown"
        guard !core.purchases.hasAccess, !UserDefaults.standard.bool(forKey: key) else { return }
        UserDefaults.standard.set(true, forKey: key)
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_500_000_000)
            if !core.purchases.hasAccess { core.isPaywallPresented = true }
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

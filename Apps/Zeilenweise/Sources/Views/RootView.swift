import SwiftUI
import SwiftData
import PhotoCore

/// Menü: Lesen · Mappe · [Fotografieren] · Wörterbuch · Ich (SOLL.md P1).
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @SceneStorage("zeilenweise.tab") private var tab = "home"
    @State private var showScan = false
    @State private var showLimit = false
    let onLanguageChange: () -> Void

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "home", title: T("tab.home"), systemImage: "text.justify.left") {
                    HomeView(onScan: scan)
                },
                ShellTab(id: "folder", title: T("tab.folder"), systemImage: "folder") {
                    FolderView(onScan: scan)
                },
                ShellTab(id: "dictionary", title: T("tab.dictionary"), systemImage: "book") {
                    DictionaryView()
                },
                ShellTab(id: "me", title: T("tab.me"), systemImage: "person") {
                    MeView(onLanguageChange: onLanguageChange)
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            onScan: scan
        )
        .badgeCelebration(store: badges)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            // Reste eines abgebrochenen Teilens vom letzten Mal.
            ExportFolder.clear()
        }
        .limitAlert($showLimit)
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<HandwritingReading, AnyView>(
                config: AppRecipe.scanConfig(),
                countsAsScan: { output in
                    // Im Abo zählt die App selbst (der Kern zählt nur Gratis- und Paket-Seiten).
                    if output.isUsable, core.purchases.hasAccess { PageAllowance.record(output.fingerprint, month: .own, pack: .own) }
                    return output.isUsable
                },
                rejection: { output in
                    output.isUsable ? nil : ScanRejection(title: T("result.none.title"), tip: output.note.isEmpty ? T("result.none.tip") : output.note)
                },
                onClose: { showScan = false }
            ) { scan in
                AnyView(ResultScreen(scan: scan, onSaved: { tab = "home" }))
            }
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            scan()
        }
    }

    /// Im Abo sind 300 Seiten im Monat enthalten, danach gelten gekaufte Paket-Seiten. Sind auch die verbraucht, öffnet sich statt
    /// der Kamera ein Hinweis mit dem nächsten Termin.
    private func scan() {
        if PageAllowance.isBlocked(core) { showLimit = true } else { showScan = true }
    }
}

extension MonthlyPages {
    static var own: MonthlyPages { MonthlyPages(store: .keychain) }
}

extension PackPages {
    static var own: PackPages { PackPages(store: .keychain) }
}

extension PageAllowance {
    /// Abo aktiv, Monatsmenge verbraucht und keine Paket-Seite mehr übrig.
    @MainActor
    static func isBlocked(_ core: CoreServices) -> Bool {
        isBlocked(hasPlan: core.purchases.hasAccess, month: .own, packLeft: PackPages.own.left(of: core.gate.paidScansLeft))
    }
}

private extension View {
    /// Hinweis, wenn die Monatsmenge verbraucht ist, mit dem nächsten Termin.
    func limitAlert(_ isPresented: Binding<Bool>) -> some View {
        alert(T("limit.title", MonthlyPages.limit), isPresented: isPresented) {
            Button(T("common.close"), role: .cancel) {}
        } message: {
            Text(T("limit.text", MonthlyPages.own.renewal.formatted(.dateTime.day().month(.wide).locale(AppLang.locale))))
        }
    }
}

/// Frisches Ergebnis im Foto-Ablauf: Lesung zeilenweise, „In Mappe“ legt die Seite ab.
struct ResultScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    let scan: ScanResult<HandwritingReading>
    let onSaved: () -> Void
    @State private var target = TargetLanguage.current
    @State private var isSaved = false
    @State private var asksToClose = false
    @State private var asksToRetake = false
    @State private var showsLimit = false

    var body: some View {
        NavigationStack {
            ReadingView(reading: shown.reading, images: scan.images, isDemo: scan.isDemo, target: shown.language,
                        onSave: save, onRetake: retake, onDone: scan.close, onSavedChange: { isSaved = $0 })
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(T("common.close")) { if isSaved { scan.close() } else { asksToClose = true } }
                    }
                }
                .confirmationDialog(T("result.close.title"), isPresented: $asksToClose, titleVisibility: .visible) {
                    Button(T("result.close.discard"), role: .destructive) { scan.close() }
                    Button(T("common.cancel"), role: .cancel) {}
                } message: {
                    Text(T("result.close.text"))
                }
                .confirmationDialog(T("result.close.title"), isPresented: $asksToRetake, titleVisibility: .visible) {
                    Button(T("result.close.retake"), role: .destructive) { scan.retake() }
                    Button(T("common.cancel"), role: .cancel) {}
                } message: {
                    Text(T("result.close.text"))
                }
                .limitAlert($showsLimit)
        }
    }

    /// Die Beispielseite zeigt ihre mitgelieferte Übersetzung in der gewählten Zielsprache.
    private var shown: (reading: HandwritingReading, language: String) {
        scan.isDemo ? LineTranslator.sampleReading(scan.output, in: target) : (reading: scan.output, language: target)
    }

    private func retake() {
        switch RetakeStep.next(isSaved: isSaved, isBlocked: PageAllowance.isBlocked(core)) {
        case .ask: asksToRetake = true
        case .retake: scan.retake()
        // Das Ergebnis bleibt offen: Es darf nicht verloren gehen, nur weil keine neue Seite mehr frei ist.
        case .showLimit: showsLimit = true
        }
    }

    private func save(_ edits: PageEdits) -> SavedDocument? {
        let pages = (scan.isDemo ? [UIImage(named: "demo-feldpost.jpg")].compactMap { $0 } : scan.images)
            .compactMap { ImagePrep.uploadJPEG(ImagePrep.resized($0, maxSide: 2048), fine: true) }
        let document = SavedDocument(reading: shown.reading, pages: pages, targetLanguage: shown.language, edits: edits)
        context.insert(document)
        guard (try? context.save()) != nil else { return nil }
        let all = (try? context.fetch(FetchDescriptor<SavedDocument>())) ?? []
        Achievements.evaluate(documents: all, decidedWord: !edits.chosen.isEmpty, badges: badges)
        core.notePositiveMoment()
        onSaved()
        return document
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab folder`, `-shotWord YES`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
    /// `-shotWord YES`: im Ergebnis gleich das Wort-Detail des ersten unsicheren Worts öffnen.
    static var opensWord: Bool { UserDefaults.standard.bool(forKey: "shotWord") }

    /// `-shotEdit YES`: „Zeile ändern“ der ersten unsicheren Zeile öffnen.
    static var opensEditor: Bool { UserDefaults.standard.bool(forKey: "shotEdit") }
    /// `-shotPhoto YES`: das Originalfoto öffnen.
    static var opensPhoto: Bool { UserDefaults.standard.bool(forKey: "shotPhoto") }
    /// `-shotOpen YES`: vom Start aus die zuletzt gelesene Seite öffnen („Weiterlesen“).
    static var opensPage: Bool { UserDefaults.standard.bool(forKey: "shotOpen") }
    /// `-shotTranslation fr`: Übersetzung in dieser Sprache zeigen.
    static var translation: String? { UserDefaults.standard.string(forKey: "shotTranslation") }
    /// `-shotStrips YES`: Zeilen als Ausschnitt aus dem Foto zeigen.
    static var showsStrips: Bool { UserDefaults.standard.bool(forKey: "shotStrips") }
    /// `-shotIntro YES`: Das Lineal läuft von selbst los und bleibt für das Foto in der fünften Zeile stehen.
    static var stopsIntro: Bool { UserDefaults.standard.bool(forKey: "shotIntro") }
    /// `-shotEnd YES`: „Ich“ gleich ganz nach unten rollen.
    static var scrollsToEnd: Bool { UserDefaults.standard.bool(forKey: "shotEnd") }
    /// `-shotSettings YES`: „Abo, Rechtliches, Daten löschen“ öffnen, ganz unten.
    static var opensSettings: Bool { UserDefaults.standard.bool(forKey: "shotSettings") }
    /// Die größte sichtbare Liste ganz nach unten rollen.
    static func scrollDown() async {
        try? await Task.sleep(for: .milliseconds(1200))
        let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
        func lists(_ view: UIView) -> [UIScrollView] {
            view.subviews.flatMap { lists($0) } + [view as? UIScrollView].compactMap { $0 }
        }
        guard let list = windows.flatMap({ lists($0) }).filter({ $0 is UICollectionView && $0.window != nil && !$0.isHidden })
            .max(by: { $0.contentSize.height < $1.contentSize.height }) else { return }
        // Zweimal: Beim ersten Mal kennt die Liste die Höhe der unteren Zeilen noch nicht.
        for _ in 0..<2 {
            list.setContentOffset(CGPoint(x: 0, y: max(0, list.contentSize.height - list.bounds.height + list.adjustedContentInset.bottom)), animated: false)
            try? await Task.sleep(for: .milliseconds(300))
        }
    }

    /// Beim Fotografieren keine Bewegung abwarten.
    static var isShot: Bool { UserDefaults.standard.object(forKey: "shotStage") != nil }

    /// Sprache der mitgelieferten Übersetzung in `DemoReading.json`.
    static let demoLanguage = "en"

    static func demoReading() -> HandwritingReading? {
        guard let url = Bundle.main.url(forResource: "DemoReading", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(HandwritingReading.self, from: data)
    }

    /// Vier Seiten zu drei Personen, damit Start, Mappe und Wörterbuch echte Inhalte zeigen.
    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        guard UserDefaults.standard.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<SavedDocument>())) ?? 0) == 0,
              let demo = demoReading() else { return }
        let page = UIImage(named: "demo-feldpost.jpg").flatMap { ImagePrep.uploadJPEG($0) }.map { [$0] } ?? []
        let calendar = Calendar.current

        var baptism = demo
        baptism.title = T("demo.baptism.title")
        baptism.documentKind = "church_record"
        baptism.script = "latin_cursive"
        baptism.approximateYear = "1843"
        baptism.people = [Person(name: "Johann Friedrich Hansen", role: T("demo.baptism.role"), uncertain: false)]
        baptism.events = [
            LifeEvent(kind: "baptism", person: "Johann Friedrich Hansen", date: "1843-03-14", place: "Hollingstedt", quote: "", uncertain: false),
            LifeEvent(kind: "marriage", person: "Johann Friedrich Hansen", date: "1868", place: "Hollingstedt", quote: "", uncertain: true),
            LifeEvent(kind: "death", person: "Johann Friedrich Hansen", date: "1917-11-02", place: "Rendsburg", quote: "", uncertain: false)
        ]
        baptism.terms = [Term(term: "Hufner", meaning: T("demo.baptism.term"))]

        var husum = demo
        husum.title = T("demo.husum.title")
        husum.approximateYear = "1902"
        husum.people = [Person(name: "Johann Friedrich Hansen", role: "", uncertain: false)]
        husum.events = []

        var postcard = demo
        postcard.title = T("demo.postcard.title")
        postcard.documentKind = "postcard"
        postcard.approximateYear = "1909"
        postcard.people = [Person(name: "Anna Petersen", role: "", uncertain: false)]
        postcard.events = []

        let samples: [(HandwritingReading, Int, Int)] = [(postcard, -55, 2), (husum, -40, 5), (baptism, -12, 3), (demo, -1, 4)]
        for (reading, days, lastLine) in samples {
            let document = SavedDocument(reading: reading, pages: page, targetLanguage: demoLanguage)
            document.createdAt = calendar.date(byAdding: .day, value: days, to: .now) ?? .now
            document.lastOpened = calendar.date(byAdding: .day, value: days, to: .now) ?? .now
            document.lastLine = lastLine
            context.insert(document)
        }
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<SavedDocument>())) ?? []
        Achievements.evaluate(documents: all, badges: badges)
        badges.justUnlocked = nil
    }
}

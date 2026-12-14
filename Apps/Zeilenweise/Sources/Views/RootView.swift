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
    let onLanguageChange: () -> Void

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "home", title: T("tab.home"), systemImage: "text.alignleft") {
                    HomeView(onScan: { showScan = true })
                },
                ShellTab(id: "folder", title: T("tab.folder"), systemImage: "folder") {
                    FolderView(onScan: { showScan = true })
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
            onScan: { showScan = true }
        )
        .badgeCelebration(store: badges)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
        }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<HandwritingReading, AnyView>(
                config: AppRecipe.scanConfig(),
                countsAsScan: { $0.isUsable },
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
            showScan = true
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

    var body: some View {
        NavigationStack {
            ReadingView(reading: scan.output, images: scan.images, isDemo: scan.isDemo, target: target,
                        onSave: save, onRetake: scan.retake)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(T("common.close")) { scan.close() }
                    }
                }
        }
    }

    private func save(_ chosen: [String: String]) -> SavedDocument? {
        let pages = (scan.isDemo ? [UIImage(named: "demo-feldpost.jpg")].compactMap { $0 } : scan.images)
            .compactMap { ImagePrep.uploadJPEG(ImagePrep.resized($0, maxSide: 2048)) }
        let document = SavedDocument(reading: scan.output, pages: pages, targetLanguage: target, chosen: chosen)
        context.insert(document)
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<SavedDocument>())) ?? []
        Achievements.evaluate(documents: all, decidedWord: !chosen.isEmpty, badges: badges)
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

    static func demoReading() -> HandwritingReading? {
        guard let url = Bundle.main.url(forResource: "DemoReading", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(HandwritingReading.self, from: data)
    }

    /// Drei Seiten zu zwei Personen, damit Start, Mappe und Wörterbuch echte Inhalte zeigen.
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

        let samples: [(HandwritingReading, Int, Int)] = [(husum, -40, 5), (baptism, -12, 3), (demo, -1, 4)]
        for (reading, days, lastLine) in samples {
            let document = SavedDocument(reading: reading, pages: page, targetLanguage: "en")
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

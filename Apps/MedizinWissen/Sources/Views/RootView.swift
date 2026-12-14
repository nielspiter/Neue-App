import SwiftUI
import SwiftData
import PhotoCore

/// Menü „Lernen · Skripte · Ich“ mit Foto-Knopf in der Mitte (entwuerfe/bewertung.md, Menü 3).
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @State private var tab = "learn"
    @State private var showScan = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "learn", title: T("tab.learn"), systemImage: "checkmark.square") {
                    StartView(onScan: { showScan = true })
                },
                ShellTab(id: "decks", title: T("tab.decks"), systemImage: "books.vertical") {
                    DecksView(onScan: { showScan = true })
                },
                ShellTab(id: "me", title: T("tab.me"), systemImage: "person.text.rectangle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            scanTitle: T("scan.short"),
            onScan: { showScan = true }
        )
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context)
        }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<StudyAnalysis, AnyView>(
                config: AppRecipe.scanConfig(),
                countsAsScan: { $0.isUsable },
                rejection: { analysis in
                    analysis.refusalKey.map { ScanRejection(title: T("refusal.title"), tip: T($0)) }
                },
                onClose: { showScan = false }
            ) { scan in
                AnyView(ResultView(
                    images: scan.images, analysis: scan.output, isDemo: scan.isDemo,
                    onRetake: scan.retake,
                    onDone: { saved in
                        if saved { tab = "learn"; core.notePositiveMoment() }
                        scan.close()
                    }
                ))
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

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab decks`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    static func seedIfRequested(context: ModelContext) {
        guard UserDefaults.standard.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<Deck>())) ?? 0) == 0,
              let demo = MedizinWissenApp.demoAnalysis() else { return }
        let now = Date.now
        let main = demo.makeDeck(photos: [], now: now)
        context.insert(main)
        // Zwei weitere Stapel mit verteiltem Lernstand, damit Regal und Zahlen gefüllt sind.
        let extras: [(String, String, Int)] = [(T("demo.deck2"), "pharmacology", 3), (T("demo.deck3"), "anatomy", 5)]
        for (title, subject, box) in extras {
            var copy = demo
            copy.sourceTitle = title
            copy.subject = subject
            let deck = copy.makeDeck(photos: [], now: now)
            for (index, card) in deck.cards.enumerated() {
                card.box = index % 2 == 0 ? box : max(0, box - 2)
                card.due = Calendar.current.date(byAdding: .day, value: index % 3 == 0 ? 0 : 2, to: now) ?? now
            }
            deck.created = Calendar.current.date(byAdding: .day, value: -box, to: now) ?? now
            context.insert(deck)
        }
        try? context.save()
    }
}

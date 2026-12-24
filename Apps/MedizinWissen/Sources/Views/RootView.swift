import SwiftUI
import SwiftData
import PhotoCore

/// Menü „Lernen · Üben · Foto · Skripte · Ich“, der Foto-Knopf genau in der Mitte.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @State private var tab = "learn"
    @State private var showScan = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "learn", title: T("tab.learn"), systemImage: "checkmark.square") {
                    StartView(onScan: { showScan = true })
                },
                ShellTab(id: "practice", title: T("tab.practice"), systemImage: "timer") {
                    PracticeView(onScan: { showScan = true })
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
            // Der Fragebogen kann einen neuen Prüfungstag gesetzt haben.
            Repetition.replan(allCards(), exam: StudyPlan.exam())
            try? context.save()
            syncReminder()
        }
        .onChange(of: scenePhase) { _, phase in if phase != .active { syncReminder() } }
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

    private func allCards() -> [StudyCard] { (try? context.fetch(FetchDescriptor<StudyCard>())) ?? [] }

    private func syncReminder() {
        let dues = allCards().map(\.due)
        Task { await LearnReminder.sync(dues) }
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab decks`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    /// Vor dem ersten Bild: Prüfungstag, damit Lernplan und Lernpuls gefüllt sind.
    static func prepare() {
        guard UserDefaults.standard.bool(forKey: "seedDemo"), StudyPlan.exam() == nil,
              let exam = Calendar.current.date(byAdding: .day, value: 40, to: .now) else { return }
        UserDefaults.standard.set(exam.timeIntervalSince1970, forKey: StudyPlan.examKey)
    }

    static func seedIfRequested(context: ModelContext) {
        guard UserDefaults.standard.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<Deck>())) ?? 0) == 0,
              let demo = SampleDeck.analysis() else { return }
        let now = Date.now
        let photos = [SampleDeck.pageJPEG()].compactMap { $0 }
        let main = demo.shufflingOptions().makeDeck(photos: photos, now: now)
        context.insert(main)
        // Zwei weitere Stapel mit verteiltem Lernstand, damit Regal und Zahlen gefüllt sind.
        let extras: [(String, String, Int)] = [(T("demo.deck2"), "pharmacology", 3), (T("demo.deck3"), "anatomy", 5)]
        for (title, subject, box) in extras {
            var copy = demo
            copy.sourceTitle = title
            copy.subject = subject
            let deck = copy.shufflingOptions().makeDeck(photos: photos, now: now)
            for (index, card) in deck.cards.enumerated() {
                card.box = index % 2 == 0 ? box : max(0, box - 2)
                card.due = Calendar.current.date(byAdding: .day, value: [0, 1, 3, 2][index % 4], to: now) ?? now
            }
            deck.created = Calendar.current.date(byAdding: .day, value: -box, to: now) ?? now
            context.insert(deck)
        }
        let answers = [4, 9, 0, 6, 12, 5, 7]
        for (back, count) in answers.enumerated() {
            guard let day = Calendar.current.date(byAdding: .day, value: -back, to: now) else { continue }
            for i in 0..<count {
                let subject = ["internal_medicine", "pharmacology", "anatomy"][i % 3]
                let date = day.addingTimeInterval(TimeInterval(-i * 40))
                context.insert(Review(date: date, subject: subject, answer: i % 4 == 1 ? .again : (i % 5 == 2 ? .unsure : .sure)))
            }
        }
        for (days, correct) in [(3, 15), (10, 12)] {
            let date = Calendar.current.date(byAdding: .day, value: -days, to: now) ?? now
            context.insert(ExamRecord(date: date, subject: "", correct: correct, total: 20, seconds: 1500))
        }
        try? context.save()
    }
}

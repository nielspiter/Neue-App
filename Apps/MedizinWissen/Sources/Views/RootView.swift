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
                ShellTab(id: "learn", title: T("tab.learn"), systemImage: "rectangle.and.pencil.and.ellipsis") {
                    StartView(onScan: { showScan = true })
                },
                ShellTab(id: "practice", title: T("tab.practice"), systemImage: "checklist") {
                    PracticeView(onScan: { showScan = true })
                },
                ShellTab(id: "decks", title: T("tab.decks"), systemImage: "doc.text") {
                    DecksView(onScan: { showScan = true })
                },
                ShellTab(id: "me", title: T("tab.me"), systemImage: "person") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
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

    /// Vor dem ersten Bild: Prüfungstag, damit Start und Lernplan gefüllt sind.
    static func prepare() {
        guard UserDefaults.standard.bool(forKey: "seedDemo"),
              let exam = Calendar.current.date(byAdding: .day, value: 34, to: .now) else { return }
        UserDefaults.standard.set(exam.timeIntervalSince1970, forKey: StudyPlan.examKey)
    }

    private static var didSeed = false

    /// Ersetzt vorhandene Daten immer: Auch nach einem anderen Startargument ohne Neuinstallation stimmt das Bild.
    static func seedIfRequested(context: ModelContext) {
        guard UserDefaults.standard.bool(forKey: "seedDemo"), !didSeed, SampleDeck.analysis() != nil else { return }
        didSeed = true
        try? StudyStore.wipe(context)
        let now = Date.now
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        func day(_ offset: Int) -> Date { calendar.date(byAdding: .day, value: offset, to: today) ?? now }

        /// Karten in der Reihenfolge des Beispiels, Fallfragen am Ende; `days` = Termin in Tagen ab heute.
        func deck(_ name: String, age: Int, days: [Int], boxes: [Int], wrong: Set<Int> = []) {
            guard let analysis = SampleDeck.analysis(name) else { return }
            let deck = analysis.shufflingOptions().makeDeck(photos: [SampleDeck.pageJPEG(name)].compactMap { $0 }, now: now)
            if name != "diabetes" { deck.title = analysis.topic }
            deck.created = day(-age)
            for (i, card) in deck.cards.enumerated() {
                card.box = i < boxes.count ? boxes[i] : 4
                card.due = i < days.count ? day(days[i]) : day(12)
                card.lastAnswer = wrong.contains(i) ? 0 : 2
            }
            context.insert(deck)
        }
        deck("diabetes", age: 0, days: [0, 9, 0, 0, 0, 0, 10, 10], boxes: [1, 4, 1, 2, 1, 1, 4, 4])
        deck("antidiabetics", age: 4, days: [1, 2, 8, 8, 9], boxes: [1, 1, 3, 3, 3], wrong: [0, 1, 3])
        deck("kidney", age: 9, days: [3, 8, 9, 10, 11, 12], boxes: [2, 3, 4, 4, 4, 4])
        deck("pancreas", age: 15, days: [5, 5, 5, 11, 12, 13], boxes: [3, 3, 3, 4, 4, 4])

        let answers = [0, 9, 0, 6, 12, 5, 7]
        for (back, count) in answers.enumerated() {
            for i in 0..<count {
                let subject = ["internal_medicine", "pharmacology", "anatomy"][i % 3]
                let date = day(-back).addingTimeInterval(TimeInterval(9 * 3600 + i * 40))
                context.insert(Review(date: date, subject: subject, answer: i % 3 == 1 ? .again : (i % 5 == 2 ? .unsure : .sure)))
            }
        }
        for (days, correct) in [(3, 15), (10, 12)] {
            context.insert(ExamRecord(date: day(-days), subject: "", correct: correct, total: 20, seconds: 1500))
        }
        try? context.save()
    }
}

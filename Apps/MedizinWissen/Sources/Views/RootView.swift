import SwiftUI
import SwiftData
import UniformTypeIdentifiers
import PhotoCore

/// Menü „Lernen · Üben · Foto · Skripte · Ich“, der Foto-Knopf genau in der Mitte.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @State private var tab = "learn"
    @State private var showScan = false
    /// PDF aus „Dateien“: erst die Datei, dann die Seiten, dann derselbe Ablauf wie nach einem Foto.
    @State private var wantsPDF = false
    @State private var showFiles = false
    @State private var pdf: PdfScript?
    @State private var pdfImages: [UIImage] = []
    @State private var pdfNumbers: [Int] = []
    @State private var pdfError: String?
    /// Nach einem Neustart: Prüfung und Ergebnis, die noch offen waren.
    @State private var resumed: Resumed?

    private enum Resumed: Identifiable {
        case exam(RunningExam, [StudyCard])
        case result(PendingResult, [Data])
        var id: String {
            switch self {
            case .exam: return "exam"
            case .result: return "result"
            }
        }
    }

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "learn", title: T("tab.learn"), systemImage: "rectangle.and.pencil.and.ellipsis") {
                    StartView(onScan: { showScan = true }, onDecks: { tab = "decks" })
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
            StudyPlan.keepStart()
            Repetition.replan(allCards(), exam: StudyPlan.exam())
            try? context.save()
            syncReminder()
            resume()
            #if DEBUG
            // Bildschirmfoto der Seitenauswahl (`-shotPdf YES`).
            if UserDefaults.standard.bool(forKey: "shotPdf"), pdf == nil, let pages = SampleDeck.pdfPages() { pdf = PdfScript(pages: pages) }
            #endif
        }
        .fullScreenCover(item: $resumed) { item in resumedPage(item) }
        .onChange(of: scenePhase) { _, phase in if phase != .active { syncReminder() } }
        .fileImporter(isPresented: $showFiles, allowedContentTypes: [.pdf]) { open($0) }
        .sheet(item: $pdf, onDismiss: { if !pdfImages.isEmpty { showScan = true } }) { script in
            PdfPagesView(pages: script.pages, onDone: { images, numbers in
                pdfImages = images
                pdfNumbers = numbers
                pdf = nil
            }, onCancel: { pdf = nil })
        }
        .alert(pdfError ?? "", isPresented: Binding(get: { pdfError != nil }, set: { if !$0 { pdfError = nil } })) {
            Button(T("common.close"), role: .cancel) { pdfError = nil }
        }
        .fullScreenCover(isPresented: $showScan, onDismiss: {
            pdfImages = []
            pdfNumbers = []
            if wantsPDF {
                wantsPDF = false
                showFiles = true
            }
        }) { [pdfImages, pdfNumbers] in
            ScriptScanView(pdfImages: pdfImages, pdfNumbers: pdfNumbers, onPDF: {
                wantsPDF = true
                showScan = false
            }, onSaved: {
                tab = "learn"
                core.notePositiveMoment()
            }, onClose: { showScan = false })
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
    }

    /// Gewählte Datei öffnen; danach das Blatt mit den Seiten, sobald die Dateiauswahl zu ist.
    private func open(_ choice: Result<URL, Error>) {
        guard case .success(let url) = choice else {
            afterDismissal { pdfError = T("pdf.error.open") }
            return
        }
        Task { @MainActor in
            do {
                let pages = try await PdfPages.open(url)
                afterDismissal { pdf = PdfScript(pages: pages) }
            } catch {
                let isLocked = (error as? PdfPages.Failure) == .locked
                afterDismissal { pdfError = T(isLocked ? "pdf.error.locked" : "pdf.error.open") }
            }
        }
    }

    private func allCards() -> [StudyCard] { (try? context.fetch(FetchDescriptor<StudyCard>())) ?? [] }

    /// Nur beim ersten Erscheinen nach dem Start; Bildschirmfotos beginnen immer frisch.
    private static var didResume = false

    private func resume() {
        guard !Self.didResume else { return }
        Self.didResume = true
        guard !UserDefaults.standard.bool(forKey: "seedDemo") else { return Unfinished.removeAll() }
        if let exam = RunningExam.load() {
            // Ließen sich die Karten gerade nicht lesen, bleibt der Stand für den nächsten Start liegen.
            guard let all = try? context.fetch(FetchDescriptor<StudyCard>()) else { return }
            if let cards = exam.resolve(all) { resumed = .exam(exam, cards) } else { RunningExam.remove() }
        } else if let pending = PendingResult.load() {
            resumed = .result(pending.result, pending.photos)
        }
    }

    @ViewBuilder
    private func resumedPage(_ item: Resumed) -> some View {
        switch item {
        case .exam(let exam, let cards):
            ExamView(cards: cards, subject: exam.subject, resumed: exam, onClose: { resumed = nil })
        case .result(let pending, let photos):
            ResultView(
                images: [], analysis: pending.analysis, isDemo: false, pdfPages: pending.pdfPages ?? [], restored: (pending.dropped, photos),
                onRetake: {
                    resumed = nil
                    afterDismissal { showScan = true }
                },
                onDone: { saved in
                    if saved { tab = "learn" }
                    resumed = nil
                }
            )
        }
    }

    private func syncReminder() {
        let dues = allCards().map { $0.dueStart() }
        Task { await LearnReminder.sync(dues) }
    }
}

/// Foto-Ablauf, mit der Kamera oder mit fertigen PDF-Seiten.
struct ScriptScanView: View {
    let pdfImages: [UIImage]
    let pdfNumbers: [Int]
    let onPDF: () -> Void
    let onSaved: () -> Void
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    /// Der Kern hat die PDF-Seiten übernommen. Was danach kommt („Neu aufnehmen“), stammt aus der Kamera.
    @State private var pagesTaken = false

    /// Nur die PDF-Seiten selbst überspringen die Prüfung auf Unschärfe und Dunkelheit, Kamerafotos nie.
    nonisolated static func isPDF(_ pdfImages: [UIImage], pagesTaken: Bool) -> Bool { !pdfImages.isEmpty && !pagesTaken }

    /// Seitennummern nur, wenn die ausgewerteten Bilder wirklich die PDF-Seiten sind (gleiche Zahl, gleiche Größe). Nach einem
    /// neuen Kamerafoto bleibt es bei „Foto“.
    nonisolated static func pageNumbers(_ numbers: [Int], presets: [CGSize], shown: [CGSize]) -> [Int] {
        guard numbers.count == presets.count, presets.count == shown.count else { return [] }
        let same = zip(presets, shown).allSatisfy { abs($0.width - $1.width) <= 1 && abs($0.height - $1.height) <= 1 }
        return same ? numbers : []
    }

    nonisolated private static func pixels(_ image: UIImage) -> CGSize {
        CGSize(width: image.size.width * image.scale, height: image.size.height * image.scale)
    }

    /// Der Kern übernimmt vorgegebene Bilder, sobald Zustimmung und Zugang da sind.
    private var takesPages: Bool { !pdfImages.isEmpty && core.hasAIConsent && core.gate.canScan }

    var body: some View {
        ScanFlowView<StudyAnalysis, AnyView>(
            config: AppRecipe.scanConfig(fromPDF: Self.isPDF(pdfImages, pagesTaken: pagesTaken), onPDF: onPDF),
            presetImages: pdfImages,
            countsAsScan: { $0.isUsable },
            rejection: { analysis in
                analysis.refusalKey.map { ScanRejection(title: T("refusal.title"), tip: T($0)) }
            },
            onClose: onClose
        ) { scan in
            AnyView(ResultView(
                images: scan.images, analysis: scan.output, isDemo: scan.isDemo,
                pdfPages: Self.pageNumbers(pdfNumbers, presets: pdfImages.map(Self.pixels), shown: scan.images.map(Self.pixels)),
                onRetake: scan.retake,
                onDone: { saved in
                    if saved { onSaved() }
                    scan.close()
                }
            ))
        }
        .task(id: takesPages) {
            guard takesPages, !pagesTaken else { return }
            // Die Übernahme geschieht im selben Durchgang wie das Erscheinen oder die Zustimmung; ein Foto braucht länger als diese Pause.
            do { try await Task.sleep(nanoseconds: 300_000_000) } catch { return }
            pagesTaken = true
        }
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
        UserDefaults.standard.set(Date.now.timeIntervalSince1970, forKey: StudyPlan.startKey)
    }

    private static var didSeed = false

    /// Ersetzt vorhandene Daten immer: Auch nach einem anderen Startargument ohne Neuinstallation stimmt das Bild.
    static func seedIfRequested(context: ModelContext) {
        guard UserDefaults.standard.bool(forKey: "seedDemo"), !didSeed, SampleDeck.analysis() != nil else { return }
        didSeed = true
        try? StudyStore.wipe(context)
        let now = Date.now
        let calendar = Calendar.current
        // Lerntag, damit auch nachts etwas fällig ist.
        let today = Repetition.studyDay(now)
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
        #if DEBUG
        adjustStart(context: context, now: now, day: day)
        #endif
    }

    #if DEBUG
    /// Zustände der Startseite: `-shotStart none|half|noplace|case|longcase`.
    private static func adjustStart(context: ModelContext, now: Date, day: (Int) -> Date) {
        guard let wanted = UserDefaults.standard.string(forKey: "shotStart"),
              let all = try? context.fetch(FetchDescriptor<StudyCard>()) else { return }
        let queue = TodayQueue.order(Repetition.dueCards(all, now: now))
        switch wanted {
        case "none":
            // Wie nach einer fertigen Runde: heute beantwortet, morgen wieder dran.
            for card in queue {
                card.lastSeen = now
                card.lastAnswer = 2
                card.due = day(1)
            }
        case "half":
            for card in queue.prefix(2) {
                card.box = 2
                card.lastSeen = now
                card.lastAnswer = 2
                card.due = day(3)
            }
        case "noplace":
            guard let card = queue.first else { return }
            card.place = nil
            card.evidenceChecked = true
        case "case", "longcase":
            let cases = all.filter { $0.isQuestion && $0.deck?.subject == queue.first?.deck?.subject }.sorted { $0.front < $1.front }
            guard let card = cases.first(where: { $0.place != nil }) else { return }
            card.due = day(-1)
            if wanted == "longcase" { card.vignette = cases.map(\.vignette).joined(separator: " ") + " " + card.vignette }
        default: return
        }
        try? context.save()
    }
    #endif
}

import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "home"
    @State private var showScan = false
    /// Arbeitskopie und gespeicherte Arbeit über eine Rückfrage hinweg (Rotstift-P2).
    @State private var draft = ResultDraft()

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "home", title: T("tab.home"), systemImage: "tray.full") {
                    HomeView(onScan: { showScan = true }, onShowAll: { tab = "folder" })
                },
                ShellTab(id: "folder", title: T("tab.folder"), systemImage: "folder") {
                    FolderView(onScan: { showScan = true })
                },
                ShellTab(id: "progress", title: T("tab.progress"), systemImage: "chart.line.uptrend.xyaxis") {
                    ProgressScreen(onScan: { showScan = true })
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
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
            ScanFlowView<CorrectionAnalysis, AnyView>(
                config: AppRecipe.scanConfig(answers: OnboardingStore.load()),
                countsAsScan: { $0.isUsable },
                onClose: { draft.reset(); showScan = false }
            ) { scan in
                AnyView(CorrectionResultView(
                    images: ScreenshotSupport.shotImages ?? scan.images,
                    // Antwort auf eine Rückfrage: nur die Antwort kommt dazu, Entscheidungen und Punkte bleiben.
                    analysis: draft.shownAnalysis(for: scan.output, question: scan.question, captureID: scan.captureID),
                    captureID: scan.captureID,
                    draft: draft,
                    isDemo: scan.isDemo && !ScreenshotSupport.showsAsk,
                    onRetake: scan.retake,
                    question: ScreenshotSupport.shotQuestion ?? scan.question,
                    asksLeft: scan.reanalysesLeft,
                    onAsk: scan.ask,
                    onDone: { saved in
                        if saved { tab = "home" }
                        draft.reset()
                        scan.close()
                    },
                    onNext: {
                        // Mehrere Arbeiten am Stück: schließen und gleich wieder die Kamera öffnen.
                        tab = "home"
                        draft.reset()
                        scan.close()
                        Task { @MainActor in
                            try? await Task.sleep(for: .milliseconds(600))
                            showScan = true
                        }
                    },
                    // Beispiel-Modus mit eigenem Foto: Die Positionen gehören zum Beispielblatt, also keine Zeichen aufs Foto.
                    showsMarks: !scan.isDemo || ScreenshotSupport.shotImages != nil
                )
                // Neue Antwort (Rückfrage): Ansicht neu aufbauen, mit der Arbeitskopie aus `draft` und der neuen Antwort.
                .id(scan.question ?? ""))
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

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab folder`).
@MainActor
enum ScreenshotSupport {
    static var showsRedaction: Bool {
        #if DEBUG
        UserDefaults.standard.bool(forKey: "shotRedact")
        #else
        false
        #endif
    }
    /// `-shotAudience child`: Ergebnis gleich in der Kinder-Ansicht zeigen.
    static var audience: Audience? { UserDefaults.standard.string(forKey: "shotAudience").flatMap(Audience.init(rawValue:)) }
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    /// Beispiel-Ergebnisse passend zu den künstlichen Heftseiten: Rechnen (mit einer Aufgabe zum Prüfen) und ein
    /// englischer Text mit Fehlern. `-shotDemo text` wählt den Text.
    static var demoName: String { UserDefaults.standard.string(forKey: "shotDemo") == "text" ? "DemoText" : "DemoRechnen" }

    static func load(_ name: String) -> CorrectionAnalysis? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(CorrectionAnalysis.self, from: data)
    }

    static func demo() -> CorrectionAnalysis? { load("DemoRechnen") }

    /// `-shotDecide correct|wrong|unreadable`: offene Stellen im Beispiel so entscheiden, als hätte ein Erwachsener
    /// aufs Blatt geschaut. Belegbilder für den Abnahmetest (144 überall richtig, 124 überall falsch, unlesbar gesperrt).
    static func decided(_ data: Data?) -> Data? {
        guard let data, let mode = UserDefaults.standard.string(forKey: "shotDecide"),
              var analysis = try? JSONDecoder().decode(CorrectionAnalysis.self, from: data) else { return data }
        for index in analysis.tasksToCheck {
            switch mode {
            case "correct": analysis.tasks[index].decide(correct: true)
            case "wrong": analysis.tasks[index].decide(correct: false)
            case "exclude": analysis.tasks[index].exclude()
            default: analysis.tasks[index].markUnreadable()
            }
        }
        return (try? JSONEncoder().encode(analysis)) ?? data
    }

    private static var isShotScan: Bool { UserDefaults.standard.bool(forKey: "shotScan") }

    /// Bei `-shotScan` das passende Heftfoto statt der Farbfläche des Kerns zeigen.
    static var shotImage: UIImage? {
        guard isShotScan else { return nil }
        let name = demoName == "DemoText" ? "demo-englisch" : "demo-rechnen"
        return bundleImage(name)
    }

    /// Wie `shotImage`, mit `-shotPages 2` zwei Seiten (Beleg für „alle Seiten im Vergleich“, Rotstift-P1).
    static var shotImages: [UIImage]? {
        guard let first = shotImage else { return nil }
        guard UserDefaults.standard.integer(forKey: "shotPages") >= 2,
              let second = bundleImage(demoName == "DemoText" ? "demo-aufsatz" : "demo-englisch") else { return [first] }
        return [first, second]
    }

    private static func bundleImage(_ name: String) -> UIImage? {
        Bundle.main.url(forResource: name, withExtension: "jpg").flatMap { try? Data(contentsOf: $0) }.flatMap(UIImage.init(data:))
    }

    /// `-shotCloseAsk YES`: im Ergebnis gleich die Rückfrage beim Schließen zeigen (Rotstift-P7).
    static var asksOnClose: Bool { isShotScan && UserDefaults.standard.bool(forKey: "shotCloseAsk") }

    /// `-shotDetail YES`: in der Mappe gleich die neueste Arbeit öffnen (Knopf „Blatt ansehen“, Rotstift-P4).
    static var opensDetail: Bool { UserDefaults.standard.bool(forKey: "shotDetail") }

    /// `-shotAsk YES`: Ergebnis mit beantworteter Rückfrage zeigen.
    static var showsAsk: Bool { isShotScan && UserDefaults.standard.bool(forKey: "shotAsk") }
    static var shotQuestion: String? { showsAsk ? T("shot.ask.question") : nil }

    /// `-shotFocus tasks|text|ask|answer`: im Ergebnis zu diesem Teil rollen.
    static var focus: String? { UserDefaults.standard.string(forKey: "shotFocus") }

    /// `-shotOpen collection|sheet|bogen`: Fehler-Sammlung, Übungsblatt oder Korrekturbogen gleich öffnen.
    static var open: String? { UserDefaults.standard.string(forKey: "shotOpen") }

    /// Künstliche Heftseiten (Herkunft in Apps/Rotstift/BEISPIELFOTOS.md), nur für Bildschirmfotos.
    private static func samplePhoto(for subject: Subject) -> Data? {
        let name: String
        switch subject {
        case .math: name = "demo-rechnen"
        case .english: name = "demo-englisch"
        case .german: name = "demo-aufsatz"
        default: return nil
        }
        return Bundle.main.url(forResource: name, withExtension: "jpg").flatMap { try? Data(contentsOf: $0) }
    }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        // Die Bildschirmfotos laufen nacheinander auf derselben Installation: Beispieldaten liegen dann schon vor.
        // Für den Beleg „nicht gewertet“ in der Mappe die offene Stelle der vorhandenen Arbeit nachträglich herausnehmen.
        if UserDefaults.standard.bool(forKey: "seedDemo"), UserDefaults.standard.string(forKey: "shotDecide") == "exclude" {
            for correction in (try? context.fetch(FetchDescriptor<Correction>())) ?? [] where correction.openTasks > 0 {
                guard var analysis = correction.analysis else { continue }
                for index in analysis.tasksToCheck { analysis.tasks[index].exclude() }
                correction.update(analysis)
            }
            try? context.save()
        }
        guard UserDefaults.standard.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<Correction>())) ?? 0) == 0,
              let demo = demo() else { return }
        // Fach, Thema, Tage zurück, erreichter Anteil, Nachbereitung (0 bis 4 Schritte erledigt)
        let samples: [(Subject, String, Int, Double, Int)] = [
            (.math, demo.topic, 0, demo.percent / 100, 1),
            (.german, "Diktat: Wörter mit ie", 3, 0.78, 2),
            (.math, "Schriftliche Addition", 9, 0.64, 4),
            (.english, "Vocabulary: My family", 12, 0.9, 4),
            (.math, "Einmaleins", 20, 0.55, 4),
            (.german, "Nomen und Artikel", 24, 0.7, 4),
            (.science, "Der Wasserkreislauf", 30, 0.85, 3)
        ]
        let text = load("DemoText")
        for sample in samples {
            var analysis = sample.0 == .english ? (text ?? demo) : demo
            // Ältere Arbeiten hat ein Erwachsener schon geprüft; nur die heutige hat noch eine offene Stelle.
            if sample.2 > 0 { for index in analysis.tasksToCheck { analysis.tasks[index].decide(correct: true) } }
            // Beleg für „nicht gewertet“ in der Mappe: die heutige Arbeit ohne die unlesbare Aufgabe werten.
            if sample.2 == 0, UserDefaults.standard.string(forKey: "shotDecide") == "exclude" {
                for index in analysis.tasksToCheck { analysis.tasks[index].exclude() }
            }
            analysis.subject = sample.0.rawValue
            analysis.topic = sample.1
            // Schwerpunkte passend zum Fach (sonst stünde die Siebener-Reihe unter Deutsch).
            if sample.0 == .german { analysis.practiceFocus = ["Wörter mit ie"] }
            if sample.0 == .science { analysis.practiceFocus = [] }
            // Ältere Mathe-Arbeiten bringen eigene Übungen mit, damit das Beispiel-Übungsblatt voll (10 Aufgaben) ist.
            if sample.1 == "Schriftliche Addition" {
                analysis.practice = [PracticeItem(question: "348 + 275 =", hint: "Erst die Einer, dann den Übertrag merken.", answer: "623"),
                                     PracticeItem(question: "509 + 196 =", hint: "", answer: "705"),
                                     PracticeItem(question: "627 + 288 =", hint: "", answer: "915"),
                                     PracticeItem(question: "455 + 367 =", hint: "", answer: "822")]
            }
            if sample.1 == "Einmaleins" {
                analysis.practice = [PracticeItem(question: "7 · 7 =", hint: "", answer: "49"),
                                     PracticeItem(question: "8 · 7 =", hint: "", answer: "56"),
                                     PracticeItem(question: "6 · 8 =", hint: "", answer: "48"),
                                     PracticeItem(question: "9 · 7 =", hint: "", answer: "63")]
            }
            let photo = samplePhoto(for: sample.0)
            let correction = Correction(analysis: analysis, photo: photo, learner: .hare, pages: photo.map { [$0] } ?? [])
            correction.createdAt = Calendar.current.date(byAdding: .day, value: -sample.2, to: .now) ?? .now
            correction.pointsMax = 20
            correction.pointsAwarded = (20 * sample.3 * 2).rounded() / 2
            if sample.4 >= 1 { correction.discussedAt = correction.createdAt }
            if sample.4 >= 2 { correction.understoodAt = correction.createdAt }
            if sample.4 >= 3 { correction.practiceDone = Set(0..<analysis.practice.count) }
            if sample.4 >= 4 { correction.repeatedAt = correction.createdAt }
            context.insert(correction)
        }
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<Correction>())) ?? []
        Achievements.evaluate(corrections: all, badges: badges)
        badges.justUnlocked = nil
    }
}

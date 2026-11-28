import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "home"
    @State private var showScan = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "home", title: T("tab.home"), systemImage: "tray") {
                    HomeView(onScan: { showScan = true }, onShowAll: { tab = "letters" })
                },
                ShellTab(id: "letters", title: T("tab.letters"), systemImage: "folder") {
                    LettersView(onScan: { showScan = true })
                },
                ShellTab(id: "help", title: T("tab.help"), systemImage: "lifepreserver") {
                    HelpView()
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
            ScanFlowView<LetterAnalysis, LetterResultView>(
                config: AppRecipe.scanConfig(),
                countsAsScan: { $0.isUsable },
                onClose: { showScan = false }
            ) { scan in
                LetterResultView(
                    images: scan.images, analysis: scan.output, isDemo: scan.isDemo,
                    onRetake: scan.retake,
                    question: scan.question, asksLeft: scan.reanalysesLeft, onAsk: scan.ask,
                    onDone: { saved in
                        if saved { tab = "home" }
                        scan.close()
                    }
                )
                .id(scan.question ?? "")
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

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab letters`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    static func demoAnalysis() -> LetterAnalysis? {
        guard let url = Bundle.main.url(forResource: "DemoLetter", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(LetterAnalysis.self, from: data)
    }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        guard UserDefaults.standard.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<LetterCase>())) ?? 0) == 0,
              let demo = demoAnalysis() else { return }
        // (Absender, Art, Betreff, Frist in Tagen, erledigte Schritte, abgeschlossen, Dringlichkeit)
        let samples: [(String, String, String, Int?, Int, Bool, String)] = [
            (demo.sender.name, demo.sender.kind, demo.subject, 9, 1, false, demo.urgency),
            ("Jobcenter Berlin Mitte", "job_center", T("demo.s2"), 4, 0, false, "high"),
            ("Hausverwaltung Schröder", "landlord", T("demo.s3"), 26, 0, false, "medium"),
            ("AOK Nordost", "health_insurance", T("demo.s4"), nil, 0, false, "low"),
            ("Stadtwerke", "utility", T("demo.s5"), -12, 3, true, "low")
        ]
        for (index, sample) in samples.enumerated() {
            var analysis = demo
            analysis.sender.name = sample.0
            analysis.sender.kind = sample.1
            analysis.subject = sample.2
            analysis.urgency = sample.6
            let item = LetterCase(analysis: analysis, pages: [])
            item.createdAt = Calendar.current.date(byAdding: .day, value: -index * 3 - 1, to: .now) ?? .now
            item.deadline = sample.3.flatMap { Calendar.current.date(byAdding: .day, value: $0, to: .now) }
            item.deadlineConfirmed = true
            item.completedSteps = sample.4
            if sample.5 { item.closedAt = Calendar.current.date(byAdding: .day, value: -14, to: .now) }
            context.insert(item)
        }
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<LetterCase>())) ?? []
        Achievements.evaluate(cases: all, badges: badges)
        badges.justUnlocked = nil
    }
}

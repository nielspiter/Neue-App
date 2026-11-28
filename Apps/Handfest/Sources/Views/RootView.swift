import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "home"
    @State private var showScan = false
    @State private var showQuick = false
    @State private var quick = QuickAnswers()
    @State private var startAfterQuick = false
    @State private var openCase: RepairCase?

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "home", title: T("tab.home"), systemImage: "house") {
                    HomeView(onScan: { askFirst() })
                },
                ShellTab(id: "cases", title: T("tab.cases"), systemImage: "list.clipboard") {
                    CasesView(onScan: { askFirst() }, openCase: $openCase)
                },
                ShellTab(id: "ledger", title: T("tab.ledger"), systemImage: "eurosign.circle") {
                    LedgerView(onScan: { askFirst() })
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            onScan: { askFirst() }
        )
        .badgeCelebration(store: badges)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            if ScreenshotSupport.opensCase {
                openCase = Ledger.sortedOpen((try? context.fetch(FetchDescriptor<RepairCase>())) ?? []).first
            }
        }
        .sheet(isPresented: $showQuick, onDismiss: {
            if startAfterQuick {
                startAfterQuick = false
                showScan = true
            }
        }) {
            QuickQuestionsSheet { answers in
                quick = answers
                startAfterQuick = true
                showQuick = false
            }
        }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<RepairAnalysis, ProblemResultView>(
                config: AppRecipe.scanConfig(answers: OnboardingStore.load(), quick: quick),
                countsAsScan: { $0.isUsable },
                onClose: { showScan = false }
            ) { scan in
                ProblemResultView(
                    image: ScreenshotSupport.shotImage ?? scan.image, analysis: scan.output, isDemo: scan.isDemo,
                    onRetake: scan.retake,
                    onDone: { saved in
                        if let saved {
                            tab = "cases"
                            openCase = saved
                        }
                        scan.close()
                    }
                )
            }
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            quick = QuickAnswers()
            showScan = true
        }
    }

    /// Vor jedem Foto zwei Fragen zum Antippen (überspringbar).
    private func askFirst() {
        quick = QuickAnswers()
        showQuick = true
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab cases`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
    static var opensCase: Bool { UserDefaults.standard.bool(forKey: "openCase") }

    /// Freies Beispielfoto des tropfenden Hahns (Resources/Samples/LIZENZEN.md).
    static var sampleTap: UIImage? {
        Bundle.main.url(forResource: "demo-wasserhahn", withExtension: "jpg").flatMap { UIImage(contentsOfFile: $0.path) }
    }

    /// Bei automatischen Bildschirmfotos das Beispielfoto statt des einfarbigen Platzhalters.
    static var shotImage: UIImage? {
        UserDefaults.standard.bool(forKey: "shotScan") ? sampleTap : nil
    }

    /// Beispiel-Antworten des Fragebogens, damit Plan- und Profil-Fotos echte Werte zeigen.
    nonisolated static func seedAnswersIfRequested() {
        guard UserDefaults.standard.bool(forKey: "seedDemo"), OnboardingStore.load().values.isEmpty else { return }
        OnboardingStore.save(OnboardingAnswers(values: ["housing": "rent", "area": "city", "skill": "some", "tools": "basic"]))
    }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<RepairCase>())) ?? 0) == 0,
              let url = Bundle.main.url(forResource: "DemoRepair", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let demo = try? JSONDecoder().decode(RepairAnalysis.self, from: data) else { return }

        // Der Beispiel-Schaden (tropfender Wasserhahn) als laufendes Projekt mit zwei Angeboten.
        let tap = RepairCase(analysis: demo, photo: sampleTap.flatMap { ImagePrep.thumbnailJPEG($0) })
        tap.path = .pro
        tap.doneSteps = ["secure"]
        tap.quotes = [
            Quote(company: "Sanitär Becker", amount: 145,
                  included: [T("quote.item.callout"), T("quote.item.labour"), T("quote.item.material"), T("quote.item.vat")]),
            Quote(company: "Hahn & Söhne", amount: 239)
        ]
        tap.createdAt = Calendar.current.date(byAdding: .day, value: -4, to: .now) ?? .now
        context.insert(tap)

        // Weitere Beispiele mit angepassten Texten und Kosten.
        let samples: [(String, String, String, Double, Double, RepairPath, Double, Int)] = [
            ("Silikonfuge in der Dusche schimmelt", "damp_mold", "minor", 180, 12, .diy, 14, 6),
            ("Zimmertür schleift am Boden", "doors_windows", "cosmetic", 120, 8, .diy, 0, 12),
            ("Riss in der Fliese am Waschbecken", "tiles_floor", "minor", 160, 25, .open, 0, 3),
            ("Steckdose locker in der Wand", "electrical", "urgent", 110, 0, .pro, 95, 20)
        ]
        for sample in samples {
            var analysis = demo
            analysis.issue.title = sample.0
            analysis.issue.category = sample.1
            analysis.severity = sample.2
            let factor = sample.3 / max(demo.proCost.typical, 1)
            analysis.proCost = PriceEstimate(low: demo.proCost.low * factor, typical: sample.3, high: demo.proCost.high * factor, currency: demo.proCost.currency)
            analysis.diy.costLow = sample.4 * 0.7
            analysis.diy.costHigh = sample.4 * 1.3
            analysis.safety.immediateActions = []
            if sample.1 == "electrical" {
                analysis.safety = Safety(hazard: "electrical", proOnly: true, immediateActions: [], warning: "")
                analysis.diy.steps = []
            }
            let item = RepairCase(analysis: analysis, photo: nil)
            item.path = sample.5
            item.createdAt = Calendar.current.date(byAdding: .day, value: -sample.7, to: .now) ?? .now
            if sample.6 > 0 {
                item.finalCost = sample.6
                item.doneAt = Calendar.current.date(byAdding: .day, value: 2, to: item.createdAt)
            }
            context.insert(item)
        }
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<RepairCase>())) ?? []
        Achievements.evaluate(cases: all, badges: badges)
        badges.justUnlocked = nil
    }
}

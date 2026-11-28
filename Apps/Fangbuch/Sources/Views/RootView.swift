import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "water"
    @State private var showScan = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "water", title: T("tab.water"), systemImage: "water.waves") {
                    WaterView(onScan: { showScan = true }, onShowLog: { tab = "log" })
                },
                ShellTab(id: "log", title: T("tab.log"), systemImage: "book.closed") {
                    LogView(onScan: { showScan = true })
                },
                ShellTab(id: "records", title: T("tab.records"), systemImage: "trophy") {
                    RecordsView(onScan: { showScan = true })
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
            ScanFlowView<CatchAnalysis, CatchResultView>(
                config: AppRecipe.scanConfig(profile: AnglerProfile(answers: OnboardingStore.load())),
                countsAsScan: { $0.isUsable },
                onClose: { showScan = false }
            ) { scan in
                CatchResultView(
                    image: scan.image, analysis: scan.output.cleaned, isDemo: scan.isDemo,
                    onRetake: scan.retake,
                    onDone: { saved in
                        if saved { tab = "log" }
                        scan.close()
                    }
                )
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

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab log`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<Catch>())) ?? 0) == 0,
              let url = Bundle.main.url(forResource: "DemoCatch", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let demo = try? JSONDecoder().decode(CatchAnalysis.self, from: data).cleaned else { return }
        defaults.set("Ammersee", forKey: WaterView.waterKey)
        // Erfundene Beispiel-Fänge: Art, Latein, Länge, gemessen, Köder, Gewässer, zurückgesetzt, Tage zurück, Schonmaß.
        let samples: [(String, String, Double, Bool, Bait, String, Bool, Int, Double)] = [
            ("Barsch", "Perca fluviatilis", 31, true, .softbait, "Ammersee", true, 0, 0),
            ("Hecht", "Esox lucius", 78, true, .wobbler, "Ammersee", true, 2, 50),
            ("Zander", "Sander lucioperca", 56, true, .softbait, "Isar", false, 5, 50),
            ("Rotauge", "Rutilus rutilus", 24, false, .maggot, "Vereinsweiher", true, 9, 0),
            ("Karpfen", "Cyprinus carpio", 71, true, .boilie, "Vereinsweiher", true, 13, 35),
            ("Barsch", "Perca fluviatilis", 27, false, .spinner, "Ammersee", true, 16, 0),
            ("Bachforelle", "Salmo trutta fario", 34, true, .spinner, "Isar", false, 21, 26),
            ("Hecht", "Esox lucius", 46, true, .softbait, "Ammersee", true, 27, 50),
            ("Brachse", "Abramis brama", 48, false, .worm, "Vereinsweiher", true, 34, 0)
        ]
        for sample in samples {
            var analysis = demo
            analysis.species = SpeciesInfo(commonName: sample.0, latinName: sample.1, family: demo.species.family,
                                           confidence: "high", alternatives: [])
            analysis.rules.minSizeCm = sample.8
            analysis.rules.closedNow = "no"
            analysis.lengthCm = sample.2
            analysis.lengthLowCm = sample.2 - 3
            analysis.lengthHighCm = sample.2 + 3
            let date = Calendar.current.date(byAdding: .day, value: -sample.7, to: .now) ?? .now
            let item = Catch(analysis: analysis, lengthCm: sample.2, measured: sample.3, bait: sample.4,
                             water: sample.5, released: sample.6, photo: nil, date: date)
            context.insert(item)
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges, newRecord: true)
        badges.justUnlocked = nil
    }
}

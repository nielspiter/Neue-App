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
        // Beispiel-Profil für die Bildschirmfotos: Bayern (geprüfte Tabelle), ein paar Zielfische.
        var answers = OnboardingStore.load()
        if answers["state"] == nil {
            AnglerProfile(region: .by, targets: [.pike, .zander, .perch, .brown_trout], baits: [.softbait, .wobbler]).apply(to: &answers)
            OnboardingStore.save(answers)
        }
        // Erfundene Beispiel-Fänge: Art, Länge, gemessen, Köder, Gewässer, zurückgesetzt, Tage zurück.
        let samples: [(FishSpecies, Double, Bool, Bait, String, Bool, Int)] = [
            (.perch, 31, true, .softbait, "Ammersee", true, 0),
            (.pike, 78, true, .wobbler, "Ammersee", true, 2),
            (.zander, 56, true, .softbait, "Isar", false, 5),
            (.roach, 24, false, .maggot, "Vereinsweiher", true, 9),
            (.carp, 71, true, .boilie, "Vereinsweiher", true, 13),
            (.perch, 27, false, .spinner, "Ammersee", true, 16),
            (.brown_trout, 34, true, .spinner, "Isar", false, 21),
            (.pike, 46, true, .softbait, "Ammersee", true, 27),
            (.bream, 48, false, .worm, "Vereinsweiher", true, 34)
        ]
        for sample in samples {
            var analysis = demo
            analysis.species = SpeciesInfo(speciesID: sample.0.rawValue, commonName: sample.0.title, latinName: "", confidence: "confirmed")
            analysis.alternatives = []
            analysis.lengthCm = sample.1
            analysis.lengthLowCm = sample.1 - 3
            analysis.lengthHighCm = sample.1 + 3
            let date = Calendar.current.date(byAdding: .day, value: -sample.6, to: .now) ?? .now
            let item = Catch(analysis: analysis, region: .by, lengthCm: sample.1, measured: sample.2, bait: sample.3,
                             water: sample.4, released: sample.5, photo: Self.demoPhoto(for: sample.0), date: date)
            context.insert(item)
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges, newRecord: true)
        badges.justUnlocked = nil
    }

    /// Gemeinfreie Beispielfotos (Resources/DemoPhotos, Herkunft in LIZENZEN.md), nur im Bildschirmfoto-/Demo-Modus.
    static func demoPhoto(for species: FishSpecies) -> Data? {
        let name: String
        switch species {
        case .pike: name = "demo-hecht"
        case .perch: name = "demo-barsch"
        case .brown_trout: name = "demo-forelle"
        default: return nil
        }
        guard let url = Bundle.main.url(forResource: name, withExtension: "jpg") else { return nil }
        return try? Data(contentsOf: url)
    }
}

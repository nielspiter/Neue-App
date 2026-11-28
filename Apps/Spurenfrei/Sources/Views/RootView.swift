import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "check"
    @State private var showScan = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "check", title: T("tab.check"), systemImage: "checkmark.shield") {
                    ShieldView(onScan: { showScan = true }, onShowCard: { tab = "card" }, onShowShelf: { tab = "shelf" })
                },
                ShellTab(id: "shelf", title: T("tab.shelf"), systemImage: "square.stack.3d.up") {
                    ShelfView(onScan: { showScan = true })
                },
                ShellTab(id: "card", title: T("tab.card"), systemImage: "person.text.rectangle") {
                    AllergyCardScreen()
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
            ScanFlowView<AllergenAnalysis, CheckResultView>(
                config: AppRecipe.scanConfig(profile: Household.combined(Household.loadPeople())),
                countsAsScan: { $0.isUsable },
                onClose: { showScan = false }
            ) { scan in
                CheckResultView(
                    images: scan.images, analysis: scan.output.cleaned, isDemo: scan.isDemo,
                    onRetake: scan.retake,
                    onShowCard: {
                        tab = "card"
                        scan.close()
                    },
                    onDone: scan.close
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

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab shelf`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo") else { return }
        // Für Bildschirmfotos ein Beispielprofil, falls der Fragebogen übersprungen wurde.
        if AllergyProfile.load().isEmpty {
            AllergyProfile(allergens: [.nuts, .peanuts, .sesame], custom: ["Kiwi"], severity: .severe).save()
        }
        if Household.extras(from: defaults.data(forKey: Household.extrasKey) ?? Data()).isEmpty {
            Household.saveExtras([ExtraPerson(id: "mia", name: "Mia",
                                              profile: AllergyProfile(allergens: [.milk, .eggs], severity: .allergy))])
        }
        guard ((try? context.fetchCount(FetchDescriptor<Check>())) ?? 0) == 0,
              let url = Bundle.main.url(forResource: "DemoCheck", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let demo = try? JSONDecoder().decode(AllergenAnalysis.self, from: data).cleaned else { return }

        // Erfundene Beispielprodukte: Name, Marke, Tage zurück, Befunde.
        let samples: [(String, String, Int, [Finding], CheckKind)] = [
            ("Knusper-Müsli Beere", "Hofgold", 0, demo.findings, .label),
            ("Hafer-Kekse", "Backstube Nord", 2, [Finding(allergen: .gluten, status: .contains, evidence: "Haferflocken")], .label),
            ("Pad Thai", "", 5, [Finding(allergen: .peanuts, status: .possible, evidence: "Erdnusssauce typisch")], .dish),
            ("Tomaten-Pesto", "Sole Verde", 12, [Finding(allergen: .milk, status: .contains, evidence: "formaggio")], .label),
            ("Knusper-Müsli Beere", "Hofgold", 120, [Finding(allergen: .gluten, status: .contains, evidence: "Haferflocken"),
                                                    Finding(allergen: .nuts, status: .traces, evidence: "Spuren von Nüssen")], .label),
            ("Sesam-Cracker", "Kornkraft", 130, [Finding(allergen: .sesame, status: .contains, evidence: "Sesam"),
                                                 Finding(allergen: .gluten, status: .contains, evidence: "Weizenmehl")], .label)
        ]
        for sample in samples {
            var analysis = demo
            analysis.product = ProductInfo(name: sample.0, brand: sample.1)
            analysis.kind = sample.4
            if sample.2 != 0 {
                analysis.findings = sample.3
                analysis.customFindings = []
                analysis.labelLanguage = sample.0 == "Tomaten-Pesto" ? "it" : "de"
                analysis.listReadable = sample.4 == .dish ? .partial : .full
            }
            let check = Check(analysis: analysis, photo: nil)
            check.isFavorite = sample.0 == "Hafer-Kekse"
            check.date = Calendar.current.date(byAdding: .day, value: -sample.2, to: .now) ?? .now
            context.insert(check)
        }
        try? context.save()
        UserDefaults.standard.set(true, forKey: Keys.cardShown)
        Achievements.evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
    }
}

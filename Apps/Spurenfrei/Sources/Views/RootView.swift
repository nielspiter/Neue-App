import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query private var checks: [Check]
    @State private var tab = "check"
    @State private var showScan = false
    @State private var opened: Check?
    /// Nach dem Schließen einer gespeicherten Prüfung die Kamera öffnen.
    @State private var scanAfterClosing = false

    private let tabs = ["check", "shelf", "card", "profile"]

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "check", title: T("tab.check"), systemImage: "text.viewfinder") {
                    ShieldView(onScan: { showScan = true }, onOpen: { opened = $0 }, onShowShelf: { tab = "shelf" },
                               onShowProfile: { tab = "profile" })
                },
                ShellTab(id: "shelf", title: T("tab.shelf"), systemImage: "line.3.horizontal") {
                    ShelfView(onScan: { showScan = true }, onOpen: { opened = $0 })
                },
                ShellTab(id: "card", title: T("tab.card"), systemImage: "doc.text") {
                    AllergyCardScreen(onShowProfile: { tab = "profile" })
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("home.scan"),
            hidesScanButtonOn: Set(tabs),
            reservesBarInStacks: true,
            onScan: { showScan = true }
        )
        .badgeCelebration(store: badges)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            opened = ScreenshotSupport.checkToOpen(context: context)
        }
        .fullScreenCover(isPresented: $showScan) { scanFlow }
        .fullScreenCover(item: $opened, onDismiss: {
            guard scanAfterClosing else { return }
            scanAfterClosing = false
            showScan = true
        }) { check in
            CheckDetailView(
                check: check,
                onClose: { opened = nil },
                onScan: {
                    scanAfterClosing = true
                    opened = nil
                },
                onShowCard: {
                    tab = "card"
                    opened = nil
                }
            )
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: checks.count, initial: true) { RecheckReminder.reschedule(checks: checks) }
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
    }

    private var scanFlow: some View {
        ScanFlowView<AllergenAnalysis, CheckResultView>(
            config: AppRecipe.scanConfig(),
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
}

/// Beispiel-Ergebnis in der Sprache der App (Demo ohne eingerichteten Dienst und Bildschirmfotos).
enum DemoData {
    static func json() -> Data? {
        let isGerman = Bundle.main.preferredLocalizations.first?.hasPrefix("de") ?? true
        let name = isGerman ? "DemoCheck" : "DemoCheckEN"
        return Bundle.main.url(forResource: name, withExtension: "json").flatMap { try? Data(contentsOf: $0) }
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab shelf`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    /// Beispielprofil: Nüsse, Erdnüsse, Sesam und Kiwi, schwere Allergie.
    static var sampleProfile: AllergyProfile {
        AllergyProfile(allergens: [.peanuts, .nuts, .sesame], custom: [T("sample.kiwi")], severity: .severe)
    }

    /// `-shotOpen none|dish|partial` öffnet gleich das passende Beispielprodukt.
    private static var openRequest: String? { UserDefaults.standard.string(forKey: "shotOpen") }

    static func checkToOpen(context: ModelContext) -> Check? {
        let names = ["none": T("sample.cookies"), "dish": T("sample.dish"), "partial": T("sample.bar")]
        guard let request = openRequest, let name = names[request] else { return nil }
        let all = (try? context.fetch(FetchDescriptor<Check>())) ?? []
        return all.first { $0.productName == name }
    }

    private struct Sample {
        let name: String
        let brand: String
        let daysAgo: Int
        var kind = CheckKind.label
        var language = T("sample.language")
        var ingredients: [Ingredient] = []
        var traces = ""
        var tracesMeaning = ""
        var readable = Readability.full
        var photo: String?
    }

    /// Setzt Beispielprofil und Beispielprodukte und ersetzt, was von früheren Bildern da ist.
    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        guard UserDefaults.standard.bool(forKey: "seedDemo"), let data = DemoData.json(),
              let demo = try? JSONDecoder().decode(AllergenAnalysis.self, from: data).cleaned else { return }
        sampleProfile.save()
        Household.saveExtras([ExtraPerson(id: "mia", name: "Mia", profile: AllergyProfile(allergens: [.milk, .eggs], severity: .allergy))])
        UserDefaults.standard.set(Person.meID, forKey: Household.activeKey)
        for old in (try? context.fetch(FetchDescriptor<Check>())) ?? [] { context.delete(old) }

        // Beim Bild des frischen Ergebnisses ist diese Packung gerade erst fotografiert: Verglichen wird mit der alten Prüfung.
        if !UserDefaults.standard.bool(forKey: "shotScan") { add(demo, daysAgo: 0, photo: "sample-muesli", context: context) }
        for sample in samples(muesli: demo.product) {
            var analysis = demo
            analysis.product = ProductInfo(name: sample.name, brand: sample.brand)
            analysis.kind = sample.kind
            analysis.labelLanguage = sample.language
            analysis.ingredients = sample.ingredients
            analysis.tracesOriginal = sample.traces
            analysis.tracesStatement = sample.tracesMeaning.isEmpty ? sample.traces : sample.tracesMeaning
            analysis.listReadable = sample.readable
            analysis.findings = sample.kind == .dish
                ? [Finding(allergen: .peanuts, status: .contains, evidence: T("sample.dish.seen"))] : []
            analysis.note = ""
            analysis.tip = ""
            let check = add(analysis, daysAgo: sample.daysAgo, photo: sample.photo, context: context)
            check.isFavorite = sample.name == T("sample.cookies")
        }
        try? context.save()
        UserDefaults.standard.set(true, forKey: Keys.cardShown)
        Achievements.evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
    }

    /// Erfundene Beispielprodukte.
    private static func samples(muesli: ProductInfo) -> [Sample] {
        func list(_ key: String) -> [Ingredient] {
            T(key).components(separatedBy: "; ").map { Ingredient(text: $0, translation: "") }
        }
        var all: [Sample] = [
            Sample(name: T("sample.cookies"), brand: "Backstube Nord", daysAgo: 2, ingredients: list("sample.cookies.list"), photo: "sample-kekse"),
            Sample(name: T("sample.dish"), brand: "", daysAgo: 5, kind: .dish, language: "", readable: .partial, photo: "sample-padthai"),
            Sample(name: "Pesto alla Genovese", brand: "Sole Verde", daysAgo: 12, language: "it",
                   ingredients: [
                    Ingredient(text: "Basilico (45 %)", translation: T("sample.pesto.basil")),
                    Ingredient(text: "Olio di girasole", translation: T("sample.pesto.oil")),
                    Ingredient(text: "Formaggio Grana Padano", translation: T("sample.pesto.cheese")),
                    Ingredient(text: "Pinoli", translation: T("sample.pesto.pine")),
                    Ingredient(text: "Sale", translation: T("sample.pesto.salt"))
                   ],
                   traces: "Può contenere tracce di frutta a guscio.", tracesMeaning: T("sample.pesto.traces"), photo: "sample-pesto"),
            Sample(name: muesli.name, brand: muesli.brand, daysAgo: 120, ingredients: list("sample.muesli.list"),
                   traces: T("sample.muesli.traces"), photo: "sample-muesli"),
            Sample(name: T("sample.crackers"), brand: "Kornkraft", daysAgo: 130, ingredients: list("sample.crackers.list"), photo: "sample-cracker")
        ]
        // Nur für das Bild der halb gelesenen Liste, sonst stünde ein fünftes Produkt in der Übersicht.
        if openRequest == "partial" {
            all.append(Sample(name: T("sample.bar"), brand: "", daysAgo: 0, ingredients: list("sample.bar.list"), readable: .partial))
        }
        return all
    }

    @discardableResult
    private static func add(_ analysis: AllergenAnalysis, daysAgo: Int, photo: String?, context: ModelContext) -> Check {
        let picture = photo.flatMap { Bundle.main.url(forResource: $0, withExtension: "jpg") }.flatMap { try? Data(contentsOf: $0) }
        let check = Check(analysis: analysis, photo: picture)
        // Eine Minute zurück, damit das nächste Foto sicher die neuere Prüfung ist.
        let day = Calendar.current.date(byAdding: .day, value: -daysAgo, to: .now) ?? .now
        check.date = day.addingTimeInterval(-60)
        context.insert(check)
        return check
    }
}

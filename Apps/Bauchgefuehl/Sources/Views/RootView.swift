import SwiftUI
import SwiftData
import PhotoCore

/// Hauptbereich: vier Reiter, solange die Begleitung läuft (danach `ClosingView`, siehe `AppRoute`).
struct MainTabs: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(DayClock.self) private var day
    @Query private var caffeine: [CaffeineEntry]
    /// Bleibt beim Sprachwechsel im selben Reiter.
    private static var lastTab = "home"
    @State private var tab = MainTabs.lastTab
    @State private var showScan = false
    @State private var opened: FoodCheck?
    @State private var showsShotSheet = false
    /// Ein echtes Ergebnis war zu sehen: Danach kommt einmal das Angebot.
    @State private var sawResult = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "home", title: T("tab.home"), systemImage: "house") { HomeView(onScan: { showScan = true }, onOpenCheck: { opened = $0 }) },
                ShellTab(id: "food", title: T("tab.food"), systemImage: "fork.knife") { FoodView(onScan: { showScan = true }, onOpenCheck: { opened = $0 }) },
                ShellTab(id: "tools", title: T("tab.tools"), systemImage: "slider.horizontal.3") {
                    ToolsView(onScan: { showScan = true }, onOpenCheck: { opened = $0 })
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person") { ProfileScreen() }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            // „Heute“ und „Essen“ haben den Knopf auf der Seite; auf den anderen wäre er im Weg.
            hidesScanButtonOn: ["home", "food", "tools", "profile"],
            onScan: { showScan = true }
        )
        // Der Kern-Einstieg setzt die Farben der Kamera; der Hauptbereich ist tintenfarben.
        .badgeCelebration(store: badges)
        .environment(\.theme, AppRecipe.theme)
        .tint(Pass.ink)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            showsShotSheet = ScreenshotSupport.sheet != nil
        }
        // Beim Start und nach einem Sprachwechsel (dann entsteht diese Ansicht neu): geplante Mitteilungen in der jetzigen Sprache.
        // Nach einem Update ersetzt das auch früher geplante Texte, die noch die Art des Termins nannten.
        .task {
            await AppointmentReminder.refresh((try? context.fetch(FetchDescriptor<Appointment>())) ?? [])
            await SupplementLog.refreshText()
        }
        .onChange(of: tab) { _, new in MainTabs.lastTab = new }
        .sheet(item: $opened) { CheckDetailSheet(check: $0) }
        .sheet(isPresented: $showsShotSheet) {
            switch ScreenshotSupport.sheet {
            case "end": EndPregnancySheet()
            case "due": DueDateSheet()
            case "notice": NoticeSheet()
            default: NavigationStack { UrgentView() }
            }
        }
        .fullScreenCover(isPresented: $showScan, onDismiss: offerAfterFirstResult) {
            ScanFlowView<FoodCheckAnalysis, FoodResultView>(
                config: AppRecipe.scanConfig(caffeineToday: Caffeine.total(caffeine, on: day.now)),
                countsAsScan: { $0.countsAsCheck },
                onClose: { showScan = false }
            ) { scan in
                FoodResultView(
                    images: scan.images, analysis: ScreenshotSupport.shown(scan.output), isDemo: scan.isDemo,
                    onRetake: scan.retake,
                    onDone: { saved in
                        if saved { tab = "food" }
                        scan.close()
                    },
                    reanalyze: (scan.canReanalyze && !scan.isDemo) ? Optional(scan.reanalyze) : nil,
                    corrected: !scan.corrections.isEmpty,
                    onShown: { if !scan.isDemo && scan.output.countsAsCheck { sawResult = true } }
                )
            }
        }
        .reviewPrompt(core: core, isBusy: showScan)
        // Für Bildschirmfotos öffnet der Kern die Kamera direkt.
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
        .tellsWhenNotSaved()
        // Zuletzt: So erreicht „Rückgängig“ auch die Blätter darüber.
        .modifier(UndoHost(lift: 80, tab: tab))
    }

    /// Nach dem ersten eigenen Ergebnis einmal das Angebot, sobald der Foto-Ablauf zu ist. Schließbar; Warnungen bleiben frei.
    private func offerAfterFirstResult() {
        guard FirstOffer.take(hasResult: sawResult, hasAccess: core.purchases.hasAccess) else { return }
        let services = core
        Task { @MainActor in
            // Kurz warten, bis der Foto-Ablauf ganz geschlossen ist.
            try? await Task.sleep(nanoseconds: 500_000_000)
            if !services.purchases.hasAccess { services.isPaywallPresented = true }
        }
    }
}

/// Das Angebot nach der ersten eigenen Prüfung kommt genau einmal.
enum FirstOffer {
    static let key = "bauch.firstOfferShown"

    static func take(hasResult: Bool, hasAccess: Bool, defaults: UserDefaults = .standard) -> Bool {
        guard hasResult, !hasAccess, !ScreenshotSupport.isActive, !defaults.bool(forKey: key) else { return false }
        defaults.set(true, forKey: key)
        return true
    }
}

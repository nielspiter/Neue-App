import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \SmileCheck.date, order: .reverse) private var checks: [SmileCheck]
    @State private var tab = "today"
    @State private var showScan = false
    @State private var photoDay = PhotoDay()
    @State private var historyPath: [HistoryRoute] = []
    @State private var profilePath: [ProfileRoute] = []

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "today", title: T("tab.today"), systemImage: "rectangle.split.1x2") {
                    TodayView(onScan: startScan, onDentist: {
                        profilePath = [.dentist]
                        tab = "profile"
                    })
                },
                ShellTab(id: "history", title: T("tab.history"), systemImage: "rectangle.stack") {
                    HistoryView(path: $historyPath, onScan: startScan)
                },
                ShellTab(id: "diary", title: T("tab.diary"), systemImage: "cup.and.saucer") {
                    DiaryView()
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person") {
                    ProfileScreen(path: $profilePath)
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            // Jeder Bereich hat seinen eigenen, festen Foto-Knopf; ein schwebender läge auf den Fotos.
            hidesScanButtonOn: ["today", "history", "diary", "profile"],
            reservesBarInStacks: true,
            onScan: startScan
        )
        .badgeCelebration(store: badges)
        .onAppear(perform: prepareShots)
        .fullScreenCover(isPresented: $showScan) {
            if ScreenshotSupport.canScan(isConfigured: core.analysis.proxy.isConfigured) { scanFlow } else { ScanOffView { showScan = false } }
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            startScan()
        }
    }

    private var scanFlow: some View {
        let last = TrendSet.comparable(checks).first
        return ScanFlowView<SmileAnalysis, DatedResult>(
            config: AppRecipe.scanConfig(isFollowUp: last != nil),
            countsAsScan: { $0.costsFreeScan },
            rejection: { analysis in
                analysis.isUsable ? nil : ScanRejection(tip: analysis.note.isEmpty ? T("reject.tip") : analysis.note)
            },
            onClose: { showScan = false }
        ) { scan in
            DatedResult(scan: scan, photoDay: photoDay, onDone: { isSaved in
                scan.close()
                offerAfterFirstStage(scan.output, isDemo: scan.isDemo)
                if isSaved {
                    historyPath = []
                    tab = "history"
                }
            })
        }
        .environment(\.capturePage, { page in AnyView(CapturePage(context: page, last: last, photoDay: photoDay)) })
    }

    static let firstOfferKey = "laechelcheck.firstOfferShown"

    /// Das Angebot kommt von selbst genau einmal: nach der ersten echten Farbstufe, jederzeit schließbar.
    static func offersPaywall(_ analysis: SmileAnalysis, isDemo: Bool, hasAccess: Bool, wasShown: Bool) -> Bool {
        analysis.costsFreeScan && !isDemo && !hasAccess && !wasShown
    }

    private func offerAfterFirstStage(_ analysis: SmileAnalysis, isDemo: Bool) {
        let defaults = UserDefaults.standard
        let wasShown = defaults.bool(forKey: Self.firstOfferKey)
        guard Self.offersPaywall(analysis, isDemo: isDemo, hasAccess: core.purchases.hasAccess, wasShown: wasShown) else { return }
        defaults.set(true, forKey: Self.firstOfferKey)
        Task { @MainActor in
            // Warten, bis die Kamera ganz geschlossen ist.
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            if !core.purchases.hasAccess, !showScan { core.isPaywallPresented = true }
        }
    }

    private func startScan() {
        photoDay.reset()
        showScan = true
    }

    private func prepareShots() {
        ScreenshotSupport.seedIfRequested(context: context, badges: badges)
        // Neue Termine nachlegen, ohne nach der Erlaubnis zu fragen.
        PhotoRhythm.replan(context)
        if UserDefaults.standard.bool(forKey: "shotScanOff") { showScan = true }
        if let start = ScreenshotSupport.startTab { tab = start }
        guard let page = ScreenshotSupport.startPage else { return }
        if let route = ProfileRoute(rawValue: page) { profilePath = [route] }
        if page == "compare" { historyPath = [.compare] }
        if page == "photo" {
            let saved = (try? context.fetch(FetchDescriptor<SmileCheck>(sortBy: [SortDescriptor(\.date, order: .reverse)]))) ?? []
            if let newest = saved.first { historyPath = [.photo(newest.id)] }
        }
    }
}

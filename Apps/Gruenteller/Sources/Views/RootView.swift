import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(TargetsStore.self) private var targetsStore
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query private var plates: [Plate]
    @Query private var logs: [SupplementLog]

    @State private var tab = "week"
    @State private var showScan = false
    @State private var showQuick = false
    /// „Ohne Foto“ an der Kamera: Das Eingabe-Blatt öffnet sich, sobald die Kamera zu ist.
    @State private var quickAfterScan = false
    /// Teller aus Fotos vor dem Öffnen der Kamera: daran ist zu sehen, ob einer dazugekommen ist.
    @State private var photoPlatesBefore = 0

    @Environment(DayClock.self) private var clock
    @Environment(\.scenePhase) private var scenePhase

    /// Leere Plätze der Woche. Sie bleiben auf dem iPhone und ordnen dort die Ideen.
    private var gaps: [Nutrient] {
        WeekStatus.compute(entries: plates.entries, supplements: logs.taken, targets: targetsStore.current).gaps.map(\.nutrient)
    }

    private var photoPlates: Int { plates.filter { $0.source == "photo" }.count }

    private func scanEnded() {
        if quickAfterScan {
            quickAfterScan = false
            showQuick = true
        } else if FirstOffer.isDue(newPhotoPlate: photoPlates > photoPlatesBefore && !core.analysis.isDemo, hasAccess: core.purchases.hasAccess) {
            core.isPaywallPresented = true
        }
    }

    private func refreshShoppingReminder() {
        let targets = targetsStore.current
        let gap = ShoppingReminder.gap(entries: plates.entries, supplements: logs.taken, targets: targets, now: clock.now)
        Task { await ShoppingReminder.refresh(gap: gap, owned: targets.ownedFoods) }
    }

    private func openListIfAsked() {
        guard ReminderTap.wantsList else { return }
        ReminderTap.wantsList = false
        showScan = false
        showQuick = false
        tab = "shop"
    }

    private var scanConfig: ScanFlowConfig {
        var config = AppRecipe.scanConfig()
        config.alternateEntry = AlternateEntry(title: T("quick.title")) {
            quickAfterScan = true
            showScan = false
        }
        return config
    }

    /// Erst die Zustimmung, dann Kamera und Auswertung des Kerns.
    @ViewBuilder
    private var scan: some View {
        if PlateConsent.isNeeded(core) {
            PlateConsent(onAgree: { withAnimation { core.giveAIConsent() } }, onDecline: { showScan = false })
        } else {
            ScanFlowView<PlateAnalysis, PlateResultView>(
                config: scanConfig,
                countsAsScan: { $0.isFood },
                onClose: { showScan = false }
            ) { scan in
                PlateResultView(image: scan.image, analysis: scan.output, isDemo: scan.isDemo, gaps: gaps,
                                focusSquare: scan.focusSquare, onDone: scan.close, onRetake: scan.retake)
            }
        }
    }

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "week", title: T("tab.week"), systemImage: "chart.pie") {
                    WeekView(onScan: { showScan = true }, onOpenShopping: { tab = "shop" })
                },
                ShellTab(id: "journey", title: T("tab.journey"), systemImage: "circle.grid.2x2") {
                    JourneyView(onScan: { showScan = true }, onOpenShopping: { tab = "shop" })
                },
                ShellTab(id: "shop", title: T("tab.shop"), systemImage: "bag") {
                    ShoppingView(onScan: { showScan = true })
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("next.scan"),
            // Fotografieren steht groß auf der Woche; ein zweiter schwebender Knopf wäre doppelt.
            hidesScanButtonOn: ["week", "journey", "shop", "profile"],
            reservesBarInStacks: true,
            onScan: { showScan = true }
        )
        .badgeCelebration(store: badges)
        .tellsWhenNotSaved()
        // An anderer Stelle weitergemacht: „Rückgängig“ hat ausgedient.
        .onChange(of: tab) { _, _ in UndoCenter.shared.clear() }
        .fullScreenCover(isPresented: $showScan, onDismiss: scanEnded) {
            scan
        }
        .onChange(of: showScan) { _, open in if open { photoPlatesBefore = photoPlates } }
        .onChange(of: plates.count, initial: true) { _, _ in refreshShoppingReminder() }
        .onReceive(NotificationCenter.default.publisher(for: ReminderTap.opened)) { _ in openListIfAsked() }
        .sheet(isPresented: $showQuick) { QuickEntryView() }
        .reviewPrompt(core: core, isBusy: showScan || showQuick)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
        // Beim Zurückholen der App: neuer Tag, neue Haken, neue Erinnerung.
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                clock.refresh()
                refreshShoppingReminder()
            }
        }
        .onAppear {
            ScreenshotSupport.seedIfRequested(context: context, targetsStore: targetsStore, badges: badges)
            if let start = ScreenshotSupport.startTab { tab = start }
            openListIfAsked()
        }
    }
}

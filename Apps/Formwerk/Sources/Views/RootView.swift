import Combine
import SwiftUI
import SwiftData
import PhotoCore

/// Hauptbereich mit eigener, flacher Menüleiste: vier gleich breite Plätze, die Kamera liegt als Knopf im Inhalt.
struct RootView: View {
    enum Tab: String, CaseIterable, Identifiable {
        case home, compare, progress, profile
        var id: String { rawValue }

        var title: String {
            switch self {
            case .home: return T("tab.home")
            case .compare: return T("tab.compare")
            case .progress: return T("tab.progress")
            case .profile: return T("tab.profile")
            }
        }

        var symbol: String {
            switch self {
            case .home: return "calendar"
            case .compare: return "rectangle.split.2x1"
            case .progress: return "chart.xyaxis.line"
            case .profile: return "person"
            }
        }
    }

    @Environment(\.theme) private var theme
    @Environment(\.scenePhase) private var scenePhase
    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \CheckIn.date, order: .reverse) private var checkIns: [CheckIn]

    /// `false` = Der Speicher ließ sich nicht öffnen; das steht dann oben auf jeder Seite.
    let isPersistent: Bool

    @State private var tab = Tab.home
    @State private var showScan = false
    @State private var confirmEarly = false
    /// Der heutige Tag für alle Seiten. Ohne Auffrischen stünde nach Mitternacht noch „1 Tag“ da.
    @State private var today = Date.now
    @AppStorage(FormLanguage.key) private var language = ""

    var body: some View {
        layout
            .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in today = .now }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in today = .now }
            .onChange(of: scenePhase) { _, phase in
                guard phase == .active else { return }
                today = .now
                Task { await refreshReminders() }
            }
            // Neuer, gelöschter oder eingelesener Check-in: Termin und Erinnerung ziehen mit.
            .onChange(of: checkIns.first?.date) { _, _ in
                today = .now
                Task { await refreshReminders() }
            }
            .onChange(of: planStore.plan) { _, plan in core.paywall = AppRecipe.paywall(plan: plan) }
            .onChange(of: language) { _, _ in Task { await refreshReminders() } }
            .task {
                ScreenshotSupport.seedIfRequested(context: context, planStore: planStore, badges: badges)
                if let start = ScreenshotSupport.startTab.flatMap(Tab.init(rawValue:)) { tab = start }
                await refreshReminders()
                await CheckInStore.bringUpToDate(in: context)
            }
            .task { await ScreenshotSupport.scrollIfRequested() }
    }

    private var layout: some View {
        VStack(spacing: 0) {
            if !isPersistent {
                Text(T("store.failed"))
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Ink.text)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
            }
            // Nach einem Sprachwechsel zeichnen sich Seite und Menüleiste neu.
            page.id(language).frame(maxWidth: .infinity, maxHeight: .infinity)
            bar.id(language)
        }
        .background(Ink.ground.ignoresSafeArea())
        .badgeCelebration(store: badges)
        .confirmationDialog(T("early.title"), isPresented: $confirmEarly, titleVisibility: .visible) {
            Button(T("early.go")) { showScan = true }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("early.body"))
        }
        .fullScreenCover(isPresented: $showScan) {
            CheckInFlow(previous: checkIns.first, onClose: { showScan = false })
        }
        .reviewPrompt(core: core, isBusy: showScan)
        // Öffnet den Ablauf für Bildschirmfotos (`-shotScan YES`, `-shotCameraPreview YES`).
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
    }

    @ViewBuilder
    private var page: some View {
        switch tab {
        case .home: HomeView(now: today, onCheckIn: requestScan, onCompare: { tab = .compare })
        case .compare: CompareView(onCheckIn: requestScan)
        case .progress: ProgressScreen(now: today, onCheckIn: requestScan)
        case .profile: ProfileScreen()
        }
    }

    private var bar: some View {
        VStack(spacing: 0) {
            Hairline()
            HStack(spacing: 0) {
                ForEach(Tab.allCases) { item in
                    Button { tab = item } label: {
                        VStack(spacing: 3) {
                            Image(systemName: item.symbol).font(.system(size: 20, weight: .medium)).frame(height: 24)
                            Text(item.title).font(.system(size: 11, weight: .medium)).lineLimit(1).minimumScaleFactor(0.8)
                        }
                        .foregroundStyle(item == tab ? theme.accent : Ink.sub)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(item == tab ? .isSelected : [])
                    // Beschriftung wächst nicht mit; gedrückt halten zeigt sie bei großer Schrift groß.
                    .accessibilityShowsLargeContentViewer {
                        Label(item.title, systemImage: item.symbol)
                    }
                }
            }
        }
        .background(Ink.ground.ignoresSafeArea(edges: .bottom))
    }

    /// Ein Check-in wenige Tage nach dem letzten zeigt kaum Veränderung: kurz nachfragen, nicht verbieten.
    private func requestScan() {
        if CheckInMath.isTooSoon(last: checkIns.first?.date) {
            confirmEarly = true
        } else {
            showScan = true
        }
    }

    /// Erinnerungen nach Rückkehr in die App neu setzen, ohne nach der Erlaubnis zu fragen.
    private func refreshReminders() async {
        await CheckInReminder.reschedule(plan: planStore.plan, last: checkIns.first?.date, asks: false)
        await TrainingReminder.reschedule(plan: planStore.plan, asks: false)
    }
}

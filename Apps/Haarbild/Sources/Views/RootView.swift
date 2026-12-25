import Combine
import SwiftUI
import SwiftData
import PhotoCore

/// Drei Bereiche: Heute, Vergleich, Ich. Die Leiste ist flach und liegt nie über dem Inhalt.
struct RootView: View {
    enum Area: String, CaseIterable, Identifiable {
        case today, timeline, profile
        var id: String { rawValue }
        var title: String { T("tab.\(rawValue)") }
    }

    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \HairCheck.date, order: .reverse) private var checks: [HairCheck]
    @Query(sort: \Treatment.start) private var treatments: [Treatment]
    @Query private var logs: [CareLog]

    @State private var area: Area = .today
    /// Einmal geöffnete Bereiche bleiben bestehen, damit Auswahl und Scrollstand nicht verloren gehen.
    @State private var opened: Set<Area> = [.today]
    @State private var showGuide = false
    @State private var openCameraAfterGuide = false
    @State private var showScan = false
    /// „Jetzt“ für alle Ansichten; springt um Mitternacht und beim Öffnen der App weiter.
    @State private var now = CoreClock.now

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                ForEach(Area.allCases) { item in
                    if opened.contains(item) {
                        content(item)
                            .opacity(area == item ? 1 : 0)
                            .allowsHitTesting(area == item)
                            .accessibilityHidden(area != item)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            bar
        }
        .background(Ink.page.ignoresSafeArea())
        .badgeCelebration(store: badges)
        // Vor jedem Check: Aufnahme wie beim letzten Mal (gleiches Licht, gleiche Perspektive).
        .sheet(isPresented: $showGuide, onDismiss: {
            if openCameraAfterGuide {
                openCameraAfterGuide = false
                showScan = true
            }
        }) {
            CaptureGuideSheet(template: checks.latestReliable, lastDate: HairMath.lastCheck(checks)?.date, now: now) {
                openCameraAfterGuide = true
                showGuide = false
            }
            .presentationDetents([.large])
            .presentationBackground(Ink.page)
        }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<HairAnalysis, HairResultView>(
                config: AppRecipe.scanConfig(plan: planStore.plan, previous: checks.latestReliable, treatments: treatments),
                countsAsScan: { $0.isUsable },
                onClose: { showScan = false }
            ) { scan in
                HairResultView(images: scan.images, analysis: scan.output, isDemo: scan.isDemo,
                               canAsk: scan.canReanalyze, onAsk: scan.reanalyze,
                               onDone: scan.close, onRetake: scan.retake)
            }
        }
        .reviewPrompt(core: core, isBusy: showScan || showGuide)
        // Öffnet den Analyse-Ablauf für Bildschirmfotos (`-shotScan YES`).
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
        .onAppear(perform: prepare)
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            now = CoreClock.now
            Task { await refreshReminders() }
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in
            now = CoreClock.now
        }
        // Neuer, gelöschter oder verschobener Check, anderer Rhythmus: Erinnerung sofort neu stellen.
        .onChange(of: reminderKey) { _, _ in Task { await refreshReminders() } }
    }

    @ViewBuilder
    private func content(_ item: Area) -> some View {
        switch item {
        case .today:
            TodayView(now: now, onCheck: requestScan, onCompare: { open(.timeline) })
        case .timeline:
            TimelineScreen(now: now, onCheck: requestScan)
        case .profile:
            ProfileScreen()
        }
    }

    private var bar: some View {
        VStack(spacing: 0) {
            Hairline()
            HStack(spacing: 0) {
                ForEach(Area.allCases) { item in
                    Button { open(item) } label: {
                        VStack(spacing: 5) {
                            HairMark()
                                .stroke(Ink.text, style: StrokeStyle(lineWidth: 1.4, lineCap: .round))
                                .frame(width: 15, height: 11)
                                .opacity(area == item ? 1 : 0)
                            Text(item.title)
                                .font(.subheadline.weight(area == item ? .semibold : .regular))
                                .foregroundStyle(area == item ? Ink.text : Ink.muted)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        // Drei Wörter in einer Zeile: Die Leiste wächst nur so weit, dass keines bricht.
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(area == item ? .isSelected : [])
                    .accessibilityIdentifier("tab.\(item.rawValue)")
                }
            }
            .padding(.horizontal, 12)
        }
        .background(Ink.page.ignoresSafeArea(edges: .bottom))
    }

    private var reminderKey: String {
        let last = HairMath.lastCheck(checks)?.date.timeIntervalSince1970 ?? 0
        return "\(last)-\(planStore.plan?.rhythmWeeks ?? 0)"
    }

    private func refreshReminders() async {
        await CheckReminder.refresh(plan: planStore.plan, lastCheck: HairMath.lastCheck(checks)?.date)
        await CareReminder.refresh(doneToday: logs.contains { Calendar.current.isDate($0.date, inSameDayAs: CoreClock.now) })
    }

    private func prepare() {
        ScreenshotSupport.seedIfRequested(context: context, planStore: planStore, badges: badges)
        if let start = ScreenshotSupport.startTab.flatMap(Area.init(rawValue:)) { open(start) }
        if ScreenshotSupport.showGuide { showGuide = true }
        // Bildschirmfoto der Kamera (`-shotCamera YES`): Zustimmungs-Seite überspringen, Kamera mit Wasserwaage zeigen.
        if ScreenshotSupport.showCamera { core.giveAIConsent() }
        Task { await refreshReminders() }
    }

    private func open(_ item: Area) {
        opened.insert(item)
        area = item
    }

    private func requestScan() { showGuide = true }
}

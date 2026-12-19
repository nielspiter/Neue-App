import SwiftUI
import SwiftData
import PhotoCore

/// Menüleiste: Heute · Runden · [Start] · Verlauf · Ich.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.scenePhase) private var scenePhase
    @Environment(Recorder.self) private var recorder
    @Environment(\.modelContext) private var context
    @Query(sort: \Activity.start, order: .reverse) private var activities: [Activity]
    @Query(sort: \HomeRoute.created) private var routes: [HomeRoute]
    @State private var tab = "today"
    @State private var showRecord = false
    @State private var finished: Recording?

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "today", title: T("tab.today"), systemImage: "flag.checkered") {
                    TodayView(onStart: start)
                },
                ShellTab(id: "routes", title: T("tab.routes"), systemImage: "point.topleft.down.to.point.bottomright.curvepath") {
                    RoutesView(onStart: start)
                },
                ShellTab(id: "history", title: T("tab.history"), systemImage: "list.bullet.rectangle") {
                    HistoryView()
                },
                ShellTab(id: "me", title: T("tab.me"), systemImage: "person.crop.square") {
                    MeView()
                }
            ],
            selection: $tab,
            scanLabel: T("start.label"),
            scanTitle: T("tab.start"),
            onScan: { start(AppRecipe.mainSport, nil) }
        )
        .fullScreenCover(isPresented: $showRecord) {
            RecordView { result in
                showRecord = false
                if let result {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { finished = result }
                }
            }
            .environment(recorder)
            .environment(core)
        }
        .sheet(item: $finished) { rec in
            SummaryView(mode: .new(rec)) { finished = nil }
                .interactiveDismissDisabled()
        }
        .onAppear(perform: prepare)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { importFromHealth() }
        }
        .reviewPrompt(core: core, isBusy: showRecord || finished != nil)
    }

    /// Startet eine Einheit (optional auf einer Hausrunde).
    private func start(_ sport: Sport, _ route: HomeRoute?) {
        guard !recorder.isActive else { showRecord = true; return }
        let target = route.flatMap { Library.target(for: $0, activities: activities) }
        recorder.liveShowsGap = core.purchases.hasAccess
        recorder.start(sport: sport, target: target, candidates: Library.targets(routes: routes, activities: activities))
        Haptics.success()
        showRecord = true
    }

    /// Neue Trainings aus Apple Health übernehmen (nur wenn im Profil eingeschaltet, nie für Bildschirmfotos).
    private func importFromHealth() {
        guard HealthLink.isOn, !DemoData.requested, !recorder.isActive else { return }
        Task { await HealthLink.importNew(context: context) }
    }

    private func prepare() {
        importFromHealth()
        // Nach einem Neustart der App kann keine Aufzeichnung mehr laufen: alte Sperrbildschirm-Anzeigen weg.
        if !recorder.isActive { LiveRun.end() }
        DemoData.seedIfRequested(context: context)
        if let start = UserDefaults.standard.string(forKey: "startTab") { tab = start }
        switch UserDefaults.standard.string(forKey: "shotOpen") {
        case "record":
            if let snap = DemoData.recordingSnapshot(context: context) {
                recorder.showDemo(target: snap.0, sofar: snap.1)
                showRecord = true
            }
        case "summary":
            let all = (try? context.fetch(FetchDescriptor<Activity>(sortBy: [SortDescriptor(\.start, order: .reverse)]))) ?? []
            let routes = (try? context.fetch(FetchDescriptor<HomeRoute>())) ?? []
            if let last = all.first(where: { $0.routeID == DemoData.lakeID }),
               let lake = routes.first(where: { $0.id == DemoData.lakeID }) {
                // Wie gerade gelaufen: Vergleich mit der Bestzeit (eine frühere Einheit).
                let target = Library.target(for: lake, activities: all.filter { $0.id != last.id })
                finished = Recording(sport: last.sport, start: last.start, points: last.points, moving: last.moving,
                                     distance: last.distance, target: target)
            }
        default:
            break
        }
    }
}

extension Recording: Identifiable {
    var id: Date { start }
}

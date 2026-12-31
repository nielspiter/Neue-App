import SwiftUI
import SwiftData
import PhotoCore

/// Menüleiste: Heute · Runden · Verlauf · Ich. Gestartet wird auf „Heute“ und in jeder Runde.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.scenePhase) private var scenePhase
    @Environment(Recorder.self) private var recorder
    @Environment(\.modelContext) private var context
    @Query(sort: \Activity.start, order: .reverse) private var activities: [Activity]
    @Query(sort: \HomeRoute.created) private var routes: [HomeRoute]
    @State private var tab = "today"
    @State private var day = AppDay()
    @State private var showRecord = false
    @State private var finished: Recording?
    @State private var showLocationHint = false
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Neue Gestaltung: ganze Seite „ohne Standort“ und was nach dem Erlauben weitergeht.
    @State private var showsLocationPage = false
    @State private var blocked: BlockedStart?
    @State private var goesOn = false
    @State private var showsPlus = false
    @State private var undo = UndoCenter()
    /// Unterbrochene Einheit (App war beendet), die noch gespeichert oder fortgesetzt werden kann.
    @State private var interrupted: Recording?

    var body: some View {
        PageTabs(
            tabs: [
                ShellTab(id: "today", title: T("tab.today"), systemImage: "flag.checkered") {
                    TodayView(onStart: start, today: day.today, onRoutes: { tab = "routes" })
                },
                ShellTab(id: "routes", title: T("tab.routes"), systemImage: "point.topleft.down.to.point.bottomright.curvepath") {
                    RoutesView(onStart: start)
                },
                ShellTab(id: "history", title: T("tab.history"), systemImage: "list.bullet.rectangle") {
                    HistoryView(today: day.today)
                },
                ShellTab(id: "me", title: T("tab.me"), systemImage: "person.crop.square") {
                    MeView()
                }
            ],
            selection: $tab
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
            // Die Sicherung löscht die Auswertung selbst, sobald gespeichert oder verworfen ist.
            SummaryView(mode: .new(rec)) { finished = nil }
                .interactiveDismissDisabled()
        }
        .alert(T("loc.title"), isPresented: $showLocationHint) {
            Button(T("loc.settings"), action: LocationHint.openSettings)
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T(recorder.access == .reduced ? "loc.reduced" : "loc.denied"))
        }
        .fullScreenCover(isPresented: $showsLocationPage, onDismiss: goOn) {
            LocationPage(goTitle: blocked?.title ?? T("today.start.run")) {
                goesOn = true
                showsLocationPage = false
            }
            .environment(recorder)
        }
        .alert(T("draft.title"), isPresented: Binding(get: { interrupted != nil }, set: { if !$0 { interrupted = nil } }),
               presenting: interrupted) { draft in
            Button(T("draft.resume")) { resume(draft) }
            Button(T("sum.save")) { finished = draft }
            Button(T("rec.discard"), role: .destructive) { RunDraft.clear() }
        } message: { draft in
            Text(T("draft.body", draft.sport.title, "\(Units.distance(draft.distance)) \(Units.distanceUnit)", RouteMath.durationText(draft.moving)))
        }
        .fullScreenCover(isPresented: $showsPlus) { PlusView() }
        .onAppear(perform: prepare)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { importFromHealth() }
        }
        .modifier(DayChange(day: day))
        // Wer auf einem anderen Reiter weitermacht, braucht „Rückgängig“ nicht mehr.
        .onChange(of: tab) { _, _ in undo.clear() }
        .tellsWhenNotSaved()
        // Beim Öffnen und sobald Apple die Abos geliefert hat: Erinnerung vor Testende passt zum Stand des Abos.
        .task(id: "\(scenePhase == .active)\(core.purchases.products.count)") {
            if scenePhase == .active { await TrialReminder.sync(core.purchases) }
        }
        .reviewPrompt(core: core, isBusy: showRecord || finished != nil)
        .environment(undo)
    }

    /// Startet eine Einheit (optional auf einer Hausrunde).
    private func start(_ sport: Sport, _ route: HomeRoute?) {
        guard !recorder.isActive else { showRecord = true; return }
        // Ein neuer Start überschreibt die Sicherung: Liegt noch eine Einheit darin, wird zuerst nach ihr gefragt.
        if let draft = unsaved() {
            interrupted = draft
            return
        }
        let target = route.flatMap { Library.target(for: $0, activities: activities) }
        recorder.liveShowsGap = core.purchases.hasAccess
        guard recorder.start(sport: sport, target: target, candidates: Library.targets(routes: routes, activities: activities)) else {
            tellBlocked(.start(sport, route))
            return
        }
        Haptics.success()
        showRecord = true
    }

    private func resume(_ draft: Recording) {
        recorder.liveShowsGap = core.purchases.hasAccess
        guard recorder.resume(from: draft, candidates: Library.targets(routes: routes, activities: activities)) else {
            tellBlocked(.resume(draft))
            return
        }
        showRecord = true
    }

    /// Ohne Standort startet nichts: bisher eine Meldung, in der neuen Gestaltung eine Seite mit dem Weg dorthin und zurück.
    private func tellBlocked(_ what: BlockedStart) {
        blocked = what
        if LookVariant.shown(lookRaw) == .bold { showsLocationPage = true } else { showLocationHint = true }
    }

    /// Erst wenn die Seite weg ist: Zwei ganze Seiten auf einmal zeigt iOS nicht.
    private func goOn() {
        guard goesOn, let what = blocked else { return }
        goesOn = false
        blocked = nil
        switch what {
        case .start(let sport, let route): start(sport, route)
        case .resume(let draft): resume(draft)
        }
    }

    /// Eine Einheit, die nur in der Sicherung liegt. Steht sie schon im Verlauf, ist die Sicherung überflüssig.
    private func unsaved() -> Recording? {
        guard !DemoData.requested, let draft = RunDraft.load() else { return nil }
        if draft.distance >= 50, Library.stored(draft, context: context) == nil { return draft }
        RunDraft.clear()
        return nil
    }

    /// Neue Trainings aus Apple Health übernehmen (nur wenn im Profil eingeschaltet, nie für Bildschirmfotos).
    private func importFromHealth() {
        // Wartet noch eine eigene Aufzeichnung auf „Speichern“, käme derselbe Lauf der Uhr vor ihr an und stünde doppelt da (`HealthLink.isTwin`).
        guard HealthLink.isOn, !DemoData.requested, !recorder.isActive, finished == nil, interrupted == nil, !showRecord else { return }
        Task { await HealthLink.importNew(context: context, tells: false) }
    }

    private func prepare() {
        // Nach einem Neustart der App kann keine Aufzeichnung mehr laufen: alte Sperrbildschirm-Anzeigen weg.
        if !recorder.isActive {
            LiveRun.end()
            if finished == nil, let draft = unsaved() { interrupted = draft }
        }
        importFromHealth()
        DemoData.seedIfRequested(context: context)
        if UserDefaults.standard.bool(forKey: "shotOffer") { DemoData.showOffer(context: context) }
        DemoData.showExtremes(context: context)
        if !DemoData.requested { Task { await Library.upgrade(context: context) } }
        if let start = UserDefaults.standard.string(forKey: "startTab") { tab = start }
        // Belegbild „Rückgängig“ auf „Heute“.
        if DemoData.shot("shotUndo") != nil { undo.propose(T("undo.run", "\(Sport.run.title) · \(Units.distance(7400)) \(Units.distanceUnit)")) {} }
        switch UserDefaults.standard.string(forKey: "shotOpen") {
        case "record":
            if let snap = DemoData.recordingSnapshot(context: context) {
                recorder.showDemo(target: snap.0, sofar: snap.1, phase: DemoData.shot("shotRecord") == "pause" ? .autoPaused : .running)
                showRecord = true
            }
        case "plus":
            showsPlus = true
        case "locationOff":
            recorder.forcedAccess = DemoData.shot("shotAccess") == "reduced" ? .reduced : (DemoData.shot("shotAccess") == "ready" ? .ready : .denied)
            tellBlocked(.start(.run, nil))
        case "summary":
            let all = (try? context.fetch(FetchDescriptor<Activity>(sortBy: [SortDescriptor(\.start, order: .reverse)]))) ?? []
            let routes = (try? context.fetch(FetchDescriptor<HomeRoute>())) ?? []
            if let last = all.first(where: { $0.routeID == DemoData.lakeID }),
               let lake = routes.first(where: { $0.id == DemoData.lakeID }) {
                // Wie gerade gelaufen: Vergleich mit der Bestzeit (eine frühere Einheit).
                let target = Library.target(for: lake, activities: all.filter { $0.id != last.id })
                let recording = Recording(sport: last.sport, start: last.start, points: last.points, moving: last.moving,
                                          distance: last.distance, target: target)
                // Erst wenn das Fenster steht, sonst verschluckt iOS das Blatt manchmal.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { finished = recording }
            }
        default:
            break
        }
    }
}

/// Was ohne Standort nicht starten konnte.
enum BlockedStart {
    case start(Sport, HomeRoute?)
    case resume(Recording)

    @MainActor var title: String {
        switch self {
        case .start(let sport, _): return T("today.start.\(sport.rawValue)")
        case .resume: return T("draft.resume")
        }
    }
}

extension Recording: Identifiable {
    var id: Date { start }
}

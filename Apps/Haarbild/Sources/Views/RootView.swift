import Combine
import SwiftUI
import SwiftData
import PhotoCore

/// Was während eines Checks über die Kamera hinweg gemerkt wird: die Antworten davor und das zuletzt gezeigte Ergebnis.
@MainActor
struct ScanMemory {
    /// Vor der Kamera angegeben.
    var changes: [HairChange] = []
    /// Im getippten Text erkannte Beschwerden, nur die Art. Die App fragt danach, sie behauptet nichts.
    var symptoms: [Symptom] = []
    /// Der Schalter „Haare fallen plötzlich oder stark aus“.
    var hasLoss = false
    /// Eigener Eindruck zum Verlauf (`HairFeeling`), leer = nichts angegeben.
    var feeling = ""
    /// Mit „Trifft nicht zu“ beantwortet. Kommt dasselbe in einer neuen Notiz wieder vor, fragt die App noch einmal.
    var declined: [Symptom] = []
    /// Das Ergebnis, zu dem zuletzt etwas geschrieben wurde.
    var noted: HairAnalysis?
    /// Zuletzt gezeigtes Ergebnis mit seinen Fotos. Scheitert eine Nachfrage, ist es wieder da.
    var images: [UIImage] = []
    var shown: HairAnalysis?
    /// Bei einer reinen Frage bleibt diese Einschätzung stehen; die neue Auswertung liefert nur die Antwort.
    var base: HairAnalysis?
    /// Zu unsichere Fotos in diesem Durchgang.
    var weakShots = 0
    /// Ein zu unsicheres Startbild wurde trotzdem ganz angesehen (zählt einmal als Check).
    var isAccepted = false

    /// - Returns: `true` beim ersten Mal für diese Fotos.
    mutating func accept() -> Bool {
        defer { isAccepted = true }
        return !isAccepted
    }

    /// Der Grund der KI für einen Arzthinweis gibt nach einer Notiz oft nur den Text wieder. Dann steht ein fester Satz da, der nichts behauptet.
    func output(_ new: HairAnalysis) -> HairAnalysis {
        var result = base?.answered(by: new) ?? new
        if let noted, result.seeDoctor { result.doctorReason = noted.seeDoctor ? noted.doctorReason : T("doctor.afterNote") }
        return result
    }

    /// Auf den Schalter aufmerksam machen: Der Text klingt nach Ausfall, oder die KI rät erst seit der Notiz zur Praxis.
    func asksLoss(_ shown: HairAnalysis) -> Bool {
        symptoms.contains(.lossAsked) || (shown.seeDoctor && noted.map { !$0.seeDoctor } == true)
    }

    /// Alles, was zu diesem Ergebnis gehört und mit ihm gespeichert wird: erkannt, offen gefragt, angetippt.
    func stated(_ shown: HairAnalysis) -> [Symptom] {
        symptoms.filter { $0 != .lossAsked } + (asksLoss(shown) ? [.lossAsked] : []) + (hasLoss ? [.loss] : [])
    }

    mutating func decline(_ shown: HairAnalysis) { declined = Symptom.declining(stated(shown), already: declined) }

    /// - Parameter current: das Ergebnis, zu dem gefragt wird.
    mutating func ask(_ additions: [String: String], about current: HairAnalysis) {
        let typed = additions.values.flatMap { Symptom.found(in: $0) + (Symptom.mentionsLoss($0) ? [.lossAsked] : []) }
        declined.removeAll(where: typed.contains)
        symptoms = Symptom.allCases.filter { symptoms.contains($0) || typed.contains($0) }
        noted = current
        base = AskSheet.isOnlyQuestion(additions) ? current : nil
    }

    /// Neues Foto: nichts vom alten Ergebnis bleibt. Was über Beschwerden geschrieben wurde, gilt weiter.
    mutating func retake() {
        if let shown, shown.isUsable, shown.hasZones, !shown.isSure { weakShots += 1 }
        isAccepted = false
        images = []
        shown = nil
        base = nil
        noted = nil
    }
}

/// Drei Bereiche: Heute, Vergleich, Ich. Die Leiste ist flach und liegt nie über dem Inhalt.
struct RootView: View {
    enum Area: String, CaseIterable, Identifiable {
        case today, timeline, profile
        var id: String { rawValue }
        var title: String { T("tab.\(rawValue)") }

        /// Zeichen in der neuen Gestaltung; gewählt steht es gefüllt da.
        func symbol(isOn: Bool) -> String {
            let name: String
            switch self {
            case .today: name = "house"
            case .timeline: name = "square.split.2x1"
            case .profile: name = "person.crop.circle"
            }
            return isOn ? name + ".fill" : name
        }
    }

    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \HairCheck.date, order: .reverse) private var checks: [HairCheck]
    @Query(sort: \Treatment.start) private var treatments: [Treatment]
    @Query private var logs: [CareLog]

    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var area: Area = .today
    /// Einmal geöffnete Bereiche bleiben bestehen, damit Auswahl und Scrollstand nicht verloren gehen.
    @State private var opened: Set<Area> = [.today]
    @State private var showGuide = false
    @State private var openCameraAfterGuide = false
    @State private var showScan = false
    @State private var memory = ScanMemory()
    /// Ein wieder geöffnetes Ergebnis nach einer gescheiterten Nachfrage.
    @State private var restored: PendingScan<HairAnalysis>?
    @State private var scanID = UUID()
    /// „Jetzt“ für alle Ansichten; springt um Mitternacht und beim Öffnen der App weiter.
    @State private var now = CoreClock.now

    var body: some View {
        // Hier gelesen, damit der Kamera-Ablauf unten immer den neuesten Stand bekommt.
        let _ = (memory.changes.count, memory.symptoms.count, memory.hasLoss, memory.declined.count, memory.shown == nil, memory.base == nil, scanID, restored == nil)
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
            CaptureGuideSheet(template: checks.latestReliable, lastDate: HairMath.scheduleDate(checks), now: now) { changes in
                restored = nil
                memory = ScanMemory(changes: changes)
                openCameraAfterGuide = true
                showGuide = false
            }
            .presentationDetents([.large])
            .presentationBackground(Ink.page)
        }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<HairAnalysis, HairResultView>(
                config: AppRecipe.scanConfig(plan: planStore.plan, previous: checks.latestReliable, treatments: treatments),
                countsAsScan: { countsAsCheck($0) },
                fallback: memory.shown == nil ? nil : ScanFallback(title: T("ask.keep")) { _ in reopen() },
                resuming: restored,
                onClose: { showScan = false }
            ) { scan in
                let analysis = ScreenshotSupport.shotAnalysis(memory.output(scan.output))
                HairResultView(images: scan.images, analysis: analysis, isDemo: scan.isDemo,
                               changes: ScreenshotSupport.resultCase == "newStart" ? [.cut] : memory.changes, symptoms: memory.stated(analysis),
                               declined: memory.declined, loss: $memory.hasLoss, feeling: $memory.feeling,
                               onDecline: { memory.decline(analysis) },
                               weakBefore: memory.weakShots, isAccepted: memory.isAccepted,
                               onAccept: { if memory.accept(), !scan.isDemo { core.gate.recordSuccessfulScan() } },
                               canAsk: scan.canReanalyze,
                               onAsk: { additions in
                                   memory.ask(additions, about: analysis)
                                   scan.reanalyze(additions)
                               },
                               onShown: {
                                   memory.images = scan.images
                                   memory.shown = analysis
                               },
                               onDone: scan.close,
                               onRetake: {
                                   memory.retake()
                                   scan.retake()
                               })
            }
            .id(scanID)
        }
        .reviewPrompt(core: core, isBusy: showScan || showGuide)
        // Öffnet den Analyse-Ablauf für Bildschirmfotos (`-shotScan YES`).
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            restored = nil
            memory = ScanMemory()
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
            TodayView(now: now, isFront: area == .today && !showGuide && !showScan, onCheck: requestScan, onCompare: { open(.timeline) })
        case .timeline:
            TimelineScreen(now: now, onCheck: requestScan)
        case .profile:
            ProfileScreen(now: now)
        }
    }

    private var bar: some View {
        VStack(spacing: 0) {
            Hairline()
            HStack(spacing: 0) {
                ForEach(Area.allCases) { item in
                    Button { open(item) } label: {
                        barLabel(item, isOn: area == item)
                            .foregroundStyle(area == item ? Ink.text : Ink.muted)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            // Drei Wörter in einer Zeile: Die Leiste wächst nur so weit, dass keines bricht.
                            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                            .frame(maxWidth: .infinity, minHeight: 48)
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

    /// Bisher nur das Wort, in der neuen Gestaltung mit Zeichen darüber.
    @ViewBuilder
    private func barLabel(_ item: Area, isOn: Bool) -> some View {
        if LookVariant.shown(lookRaw) == .bold {
            VStack(spacing: 2) {
                Image(systemName: item.symbol(isOn: isOn))
                    .font(.system(size: 20, weight: .medium))
                    .frame(height: 24)
                    .accessibilityHidden(true)
                Text(item.title).font(.footnote.weight(isOn ? .semibold : .medium))
            }
            .padding(.top, 5)
        } else {
            Text(item.title).font(.subheadline.weight(isOn ? .semibold : .regular))
        }
    }

    private var reminderKey: String {
        let last = HairMath.scheduleDate(checks)?.timeIntervalSince1970 ?? 0
        return "\(last)-\(planStore.plan?.rhythmWeeks ?? 0)-\(planStore.plan?.startDate.timeIntervalSince1970 ?? 0)"
    }

    private func refreshReminders() async {
        await CheckReminder.refresh(plan: planStore.plan, lastCheck: HairMath.scheduleDate(checks))
        await CareReminder.refresh(doneToday: logs.contains { $0.isOn(CoreClock.now) })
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

    /// Ein unbrauchbares Foto und ein zu unsicheres Startbild kosten keinen Gratis-Check. Wer das unsichere Ergebnis trotzdem ganz
    /// ansieht, verbraucht einen (`onAccept`), sonst gäbe es volle Ergebnisse ohne Grenze.
    private func countsAsCheck(_ analysis: HairAnalysis) -> Bool {
        let hasStart = HairMath.hasStart(checks)
        return analysis.isUsable && !analysis.isTooWeakForStart(hasStart: hasStart, restarts: hasStart && !memory.changes.isEmpty)
    }

    /// Nachfrage gescheitert (kein Netz): das letzte Ergebnis mit denselben Fotos wieder zeigen.
    private func reopen() {
        guard let shown = memory.shown, !memory.images.isEmpty else { return }
        memory.base = nil
        restored = .restored(id: UUID(), images: memory.images, started: .now, output: shown)
        scanID = UUID()
    }
}

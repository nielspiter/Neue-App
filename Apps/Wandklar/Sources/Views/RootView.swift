import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(ReminderCenter.self) private var reminders
    @AppStorage(AppLanguage.key) private var language = ""
    /// Bleibt beim Sprachwechsel (die App wird dann neu gezeichnet) auf dem offenen Bereich.
    @SceneStorage("wandklar.tab") private var tab = "home"
    @State private var showScan = false
    /// Stelle, die gerade erneut fotografiert wird.
    @State private var scanTarget: Spot?
    @State private var openSpot: Spot?
    /// Mängelanzeige nach dem Speichern: erst merken, dann öffnen, wenn die Prüfung ganz geschlossen ist (sonst zwei Seiten gleichzeitig).
    @State private var letterWaiting: UUID?
    @State private var letterFor: UUID?
    /// Foto aus der Mediathek (Startseite „Aus Fotos wählen“), mit dem die Prüfung sofort beginnt.
    @State private var presetPhoto: UIImage?
    /// Raum, der beim ersten Start vor dem Foto gewählt wurde (geht als Angabe mit und ist beim Speichern vorgewählt).
    @State private var presetRoom: Room?
    /// Kringel und Messung der laufenden Prüfung: überstehen eine Rückfrage, nicht aber ein neues Foto.
    @State private var draft = FindingDraft()

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $tab) {
                HomeView(onScanRoom: { startScan(nil, room: $0) }, onRecheck: { startScan($0) }, onOpen: { open($0) }, onPhoto: { startScan(nil, photo: $0) })
                    .tag("home")
                    .toolbar(.hidden, for: .tabBar)
                SpotsView(openSpot: $openSpot, letterFor: $letterFor, onScan: { startScan(nil) }, onRecheck: { startScan($0) })
                    .tag("spots")
                    .toolbar(.hidden, for: .tabBar)
                AirView()
                    .tag("air")
                    .toolbar(.hidden, for: .tabBar)
                ProfileScreen(onOpen: { open($0) })
                    .tag("profile")
                    .toolbar(.hidden, for: .tabBar)
            }
            WandTabBar(selection: $tab, onNew: { startScan(nil) })
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .wandBackground()
        // Darüber zerbrechen Wörter; die Stufe ist immer noch gut doppelt so groß wie die normale Schrift.
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .badgeCelebration(store: badges)
        .task(id: "\(scenePhase == .active)\(language)") {
            // Beim Start, beim Zurückkehren und nach einem Sprachwechsel: Erlaubnis neu lesen, Erinnerungen neu planen.
            guard scenePhase == .active else { return }
            await reminders.sync(spots: (try? context.fetch(FetchDescriptor<Spot>())) ?? [])
        }
        .onAppear {
            NotificationTap.shared.onTap = { openNotification($0) }
            if let waiting = NotificationTap.shared.takeWaiting() { openNotification(waiting) }
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            if UserDefaults.standard.bool(forKey: "openSpot") {
                let all = (try? context.fetch(FetchDescriptor<Spot>())) ?? []
                // `-openSpotRoom living`: diese Stelle statt der mit den meisten Fotos öffnen.
                if let room = UserDefaults.standard.string(forKey: "openSpotRoom"), let match = all.first(where: { $0.roomRaw == room }) {
                    openSpot = match
                } else {
                    openSpot = all.max { $0.checks.count < $1.checks.count }
                }
            }
            ScreenshotSupport.scrollToBottomIfRequested()
        }
        .fullScreenCover(isPresented: $showScan, onDismiss: scanClosed) {
            ScanFlowView<MoldAnalysis, AnyView>(
                config: AppRecipe.scanConfig(spot: scanTarget, room: presetRoom),
                presetImages: presetPhoto.map { [$0] } ?? [],
                // Nachkontrollen sind über `isFreeOfCharge` in der ScanFlowConfig frei (siehe Recipe.scanConfig).
                countsAsScan: { $0.isUsable },
                onClose: { showScan = false }
            ) { scan in
                AnyView(FindingResultView(
                    images: scan.images, analysis: ScreenshotSupport.adapted(scan.output, isDemo: scan.isDemo, target: scanTarget), isDemo: scan.isDemo, target: scanTarget, presetRoom: presetRoom,
                    draft: draft, captureID: scan.captureID, onRetake: scan.retake,
                    question: scan.question, asksLeft: scan.reanalysesLeft, onAsk: scan.ask,
                    onLetter: { letterWaiting = $0.id },
                    onDone: { spot in
                        scan.close()
                        if let spot { open(spot) }
                    }
                )
                .id("\(scan.captureID)\(scan.question ?? "")"))
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            #if DEBUG
            // Nur für Bildschirmfotos: `-shotRecheck YES` macht aus dem Beispiel-Befund das Kontrollfoto der Zimmerecke.
            if UserDefaults.standard.bool(forKey: "shotRecheck") {
                ScreenshotSupport.seedIfRequested(context: context, badges: badges)
                let all = (try? context.fetch(FetchDescriptor<Spot>())) ?? []
                startScan(all.first { $0.room == .living })
                return
            }
            #endif
            startScan(nil)
        }
    }

    private func scanClosed() {
        scanTarget = nil
        presetPhoto = nil
        presetRoom = nil
        letterFor = letterWaiting
        letterWaiting = nil
    }

    private func startScan(_ spot: Spot?, photo: UIImage? = nil, room: Room? = nil) {
        scanTarget = spot
        presetPhoto = photo
        presetRoom = room
        showScan = true
    }

    /// Angetippte Mitteilung: Kontrollfoto → die Stelle, Lüften → der Lüftungsplan.
    private func openNotification(_ identifier: String) {
        if let id = CheckReminder.spotID(from: identifier) {
            let all = (try? context.fetch(FetchDescriptor<Spot>())) ?? []
            if let spot = all.first(where: { $0.id == id }) { open(spot) }
        } else if AiringLog.reminderIDs.contains(identifier) {
            tab = "air"
        }
    }

    private func open(_ spot: Spot) {
        tab = "spots"
        openSpot = spot
    }
}

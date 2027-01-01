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
    @State private var scan: ScanRequest?
    /// Foto, dessen Auswertung gescheitert ist: Nach dem Schließen fragt die App, wohin es soll.
    @State private var keptWaiting: KeptPhoto?
    @State private var kept: KeptPhoto?
    @State private var openSpot: Spot?
    /// Mängelanzeige nach dem Speichern: erst merken, dann öffnen, wenn die Prüfung ganz geschlossen ist (sonst zwei Seiten gleichzeitig).
    @State private var letterWaiting: UUID?
    @State private var letterFor: UUID?

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $tab) {
                HomeView(onScanRoom: { startScan(nil, room: $0) }, onRecheck: { startScan($0) }, onOpen: { open($0) }, onLetter: openLetter,
                         onPhoto: { startScan(nil, photo: $0, date: $1) })
                    .tag("home")
                    .toolbar(.hidden, for: .tabBar)
                SpotsView(openSpot: $openSpot, letterFor: $letterFor, onScan: { startScan(nil) }, onRecheck: { startScan($0) }, onRate: rate)
                    .tag("spots")
                    .toolbar(.hidden, for: .tabBar)
                AirView()
                    .tag("air")
                    .toolbar(.hidden, for: .tabBar)
                ProfileScreen(onOpen: { open($0) })
                    .tag("profile")
                    .toolbar(.hidden, for: .tabBar)
            }
            UndoBar()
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
            restoreKept()
        }
        .fullScreenCover(item: $scan, onDismiss: scanClosed) { request in
            ScanSheet(request: request, onKeep: keep, onLetter: { letterWaiting = $0.id }, onOpen: { open($0) }, onClose: { scan = nil })
        }
        .sheet(item: $kept) { photo in KeepPhotoSheet(photo: photo, onSettled: { KeptDraft.remove() }) { open($0) } }
        .reviewPrompt(core: core, isBusy: scan != nil)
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

    /// Schon beim Scheitern auf dem iPhone ablegen: Sonst wäre das Foto weg, wenn die App vor „Foto speichern“ endet.
    private func keep(_ photo: KeptPhoto?) {
        guard var photo else {
            keptWaiting = nil
            KeptDraft.remove()
            return
        }
        photo.isStored = photo.draft?.write() ?? false
        keptWaiting = photo
    }

    private func restoreKept() {
        guard scan == nil, kept == nil, keptWaiting == nil, let draft = KeptDraft.read() else { return }
        kept = KeptPhoto(draft, spots: (try? context.fetch(FetchDescriptor<Spot>())) ?? [])
        if kept == nil { KeptDraft.remove() }
    }

    private func scanClosed() {
        kept = keptWaiting
        keptWaiting = nil
        letterFor = letterWaiting
        letterWaiting = nil
    }

    private func startScan(_ spot: Spot?, photo: UIImage? = nil, date: PhotoDate? = nil, room: Room? = nil) {
        scan = ScanRequest(target: spot, photo: photo, date: date, room: room)
    }

    /// Auswertung eines ohne Netz gespeicherten Fotos nachholen.
    private func rate(_ spot: Spot, _ check: SpotCheck) {
        guard let image = check.photo.flatMap(UIImage.init(data:)) else { return }
        scan = ScanRequest(target: spot, photo: image, date: check.photoDate, rating: check)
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

    /// Neue Gestaltung von „Prüfen“: die Stelle öffnen und darüber gleich ihre Mängelanzeige.
    private func openLetter(_ spot: Spot) {
        letterFor = spot.id
        open(spot)
    }

    private func open(_ spot: Spot) {
        tab = "spots"
        openSpot = spot
    }
}

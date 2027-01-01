import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @State private var tab = "today"
    @State private var showScan = false
    /// Foto aus der Mediathek, das gerade ausgewertet wird, samt Aufnahmezeit und Ort aus der Datei.
    @State private var library: LibraryPhoto?
    @State private var pickingLibrary = false
    @State private var pickedItem: PhotosPickerItem?
    @State private var libraryFailed = false
    /// Das gewählte Foto kommt noch, z. B. aus iCloud; `nil` = es lädt keins.
    @State private var libraryLoad: UUID?
    /// Auf „Heute“ geöffnete Seiten (auch für Bildschirmfotos).
    @State private var todayPath: [FangStep] = []
    /// „Heute“ zeigt die neue Gestaltung mit Wasser bis an die Menüleiste.
    @State private var isUnderWater = false
    @State private var shotClub = false
    @State private var shotManual = false
    @State private var shotBackup = false
    /// Bestimmung gescheitert (kein Netz, Dienst weg, kein Fisch erkannt): Eintrag von Hand mit genau diesem Foto.
    @State private var manualStart: ManualStart?
    @State private var manualSaved = false
    /// Wann die Fotos dieses Ablaufs aufgenommen wurden.
    @State private var shotClock = ShotClock()
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Neue Gestaltung: Ohne Netz liegt die eigene Seite `BoldOffline` über der Fehlerseite des Kerns.
    @State private var offline: OfflineScan?
    /// Aufnahme, die gerade noch einmal ausgewertet wird: Ihre Fotos beginnen den Ablauf von vorn.
    @State private var retried: OfflineScan?
    /// Faire Obergrenze erreicht (`FairCap`): ruhiger Satz statt Kamera.
    @State private var capReached: AnalysisStart?

    /// Zweiter Platz der Leiste: „Gewässer“ (gewählte Fassung) oder – vorbereitete Alternative, BEGRUENDUNG.md
    /// „Menüleiste B“ – das Fangbuch, mit Startargument `-variant.menu fangbuch`.
    private var secondTab: ShellTab {
        if MenuVariant.logbookTab {
            return ShellTab(id: "log", title: T("me.log"), systemImage: "book.closed") {
                LogView(onScan: { openScan() })
            }
        }
        return ShellTab(id: "waters", title: T("tab.waters"), systemImage: "water.waves") {
            WatersView(onScan: { openScan() })
        }
    }

    var body: some View {
        // Menü wie im Leitbild (LEITBILD.md): Heute · Gewässer · Beißzeit · Ich; „Fang fotografieren“ steht voll nur auf Heute, sonst als Kamera neben dem Titel.
        FangShell(
            tabs: [
                ShellTab(id: "today", title: T("tab.today"), systemImage: "fish") {
                    WaterView(onScan: { openScan() }, path: $todayPath, isUnderWater: $isUnderWater)
                },
                secondTab,
                ShellTab(id: "bite", title: T("tab.bite"), systemImage: "clock") {
                    BiteView(onScan: { openScan() })
                },
                ShellTab(id: "me", title: T("tab.me"), systemImage: "person") {
                    ProfileScreen(onScan: { openScan() })
                }
            ],
            selection: $tab,
            isUnderWater: isUnderWater && tab == "today"
        )
        .badgeCelebration(store: badges)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = ScreenshotSupport.tabID(for: start) }
            #if DEBUG
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            #endif
            switch ScreenshotSupport.shotOpen {
            case "calendar": todayPath = [.calendar]
            case "detail": todayPath = Self.entryPath(ScreenshotSupport.newestCatch(of: .brown_trout, context: context))
            case "confirm": todayPath = Self.entryPath(ScreenshotSupport.estimatedCatch(context: context))
            case "club":
                ClubRules.set(ClubRule(minSizeCm: 60), for: .pike)
                shotClub = true
            case "manual", "discard": shotManual = true
            case "backup": shotBackup = true
            #if DEBUG
            case "undo":
                if let item = ScreenshotSupport.newestCatch(of: .pike, context: context) { CatchUndo.shared.showSample(item) }
            #endif
            default: break
            }
            Achievements.refreshVerdicts(context: context)
            if FairCap.shotReached { capReached = .dayCapReached }
        }
        // Testwoche oder Abo: für die faire Obergrenze (`FairCap`), nur aus StoreKit auf diesem iPhone.
        .task(id: core.purchases.hasAccess) { await FangbuchTrial.refresh() }
        // Nur die nächsten Termine passen in die Planung: bei jedem Start nachplanen, ohne nach Erlaubnis zu fragen.
        .task {
            guard UserDefaults.standard.bool(forKey: SeasonReminders.enabledKey) else { return }
            await SeasonReminders.reschedule(profile: AnglerProfile(answers: OnboardingStore.load()), port: .silent)
        }
        .sheet(isPresented: Binding(get: { capReached != nil }, set: { if !$0 { capReached = nil } })) {
            CapReachedSheet(start: capReached ?? .dayCapReached)
        }
        .sheet(isPresented: $shotManual) { ManualEntryView() }
        .sheet(isPresented: $shotBackup) { NavigationStack { BackupView() } }
        .sheet(isPresented: $shotClub) { ClubRuleEditor(species: .pike) }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<CatchAnalysis, CatchResultView>(
                config: scanConfig,
                presetImages: startImages,
                // Als Gratis-Fang zählt nur ein brauchbares, echtes Ergebnis (ein Fisch mit Namen). Bei Netz- oder Dienstfehlern
                // zeigt der Kern die Fehlerseite und zählt nichts; diese Stelle wird dann nie erreicht.
                // Faire Obergrenze: Dieselbe Stelle zählt jede gelungene Bestimmung für dieses iPhone (`FairCap.noteResult`).
                countsAsScan: { FairCap.noteResult($0, isDemo: core.analysis.isDemo, inTrial: FangbuchTrial.isInTrial) },
                // Zeit gleich beim ersten Fehler festhalten, nicht erst beim Eintragen.
                onFailure: { failed($0) },
                fallback: ScanFallback(title: T("manual.fromPhoto")) { failure in
                    startManual(failure.image, note: ownNote(failure.userDescription, failure.image), capture: failure.captureID)
                },
                onClose: { showScan = false }
            ) { scan in
                CatchResultView(
                    image: scan.image, analysis: scan.output.cleaned, isDemo: scan.isDemo,
                    origin: PhotoOrigin.of(scan.image, picked: library, isShot: ScreenshotSupport.showsExample),
                    shotTime: shotClock.time(of: scan.captureID),
                    onRetake: { retake(scan.retake, close: scan.close) },
                    onManual: { startManual(scan.image, note: ownNote(scan.userDescription ?? "", scan.image), capture: scan.captureID) },
                    onDone: { saved in
                        if saved { tab = "today" }
                        scan.close()
                    }
                )
            }
            // Ein neues Foto aus der Mediathek beginnt den Ablauf von vorn, sofort mit der Auswertung.
            .id(retried?.id ?? library?.id)
            .accessibilityHidden(offline != nil)
            .overlay { offlinePage }
            .onAppear(perform: showOfflineShot)
            .overlay { if libraryLoad != nil { PhotoLoadingPage { libraryLoad = nil } } }
            .photosPicker(isPresented: $pickingLibrary, selection: $pickedItem, matching: .images, preferredItemEncoding: .current)
            .onChange(of: pickedItem) { _, item in loadLibrary(item) }
            .alert(T("scan.library.failed"), isPresented: $libraryFailed) { Button(T("common.close"), role: .cancel) {} }
            // Liegt über der Fehlerseite: Wer abbricht, kann dasselbe Foto dort noch einmal auswerten lassen.
            .sheet(item: $manualStart, onDismiss: closeAfterManual) { start in
                ManualEntryView(start: start) { manualSaved = true }
            }
        }
        .onChange(of: scenePhase) { _, new in
            guard new != .active else { return }
            shotClock.leftApp()
            // Auf der Seite eines Fangs Getipptes: jetzt sichern, falls iOS die App im Hintergrund beendet.
            CatchStore.keepChanges(in: context)
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            openScan()
        }
    }

    private var scanConfig: ScanFlowConfig {
        var config = AppRecipe.scanConfig(profile: AnglerProfile(answers: OnboardingStore.load()),
                                          onLibrary: { pickingLibrary = true },
                                          onStart: { shotClock.analysisStarts(FangClock.now) },
                                          note: { shotClock.takeNote() })
        // Dasselbe Foto wurde schon geprüft oder trotz Hinweis gewählt: Es geht ohne zweite Rückfrage in die Auswertung.
        if retried != nil { config.checksPhotoQuality = false }
        return config
    }

    /// Fotos, mit denen der Ablauf ohne Kamera beginnt: ein neuer Versuch oder das Bild aus der Mediathek.
    private var startImages: [UIImage] {
        if let retried { return retried.images }
        if let library { return [library.image] }
        return []
    }

    @ViewBuilder private var offlinePage: some View {
        if let offline {
            BoldOffline(scan: offline,
                        onPick: { startManual(offline.image, note: offline.note, capture: offline.capture, species: $0) },
                        onRetry: { retryOffline(offline) },
                        onClose: { showScan = false })
        }
    }

    private static func entryPath(_ item: Catch?) -> [FangStep] { item.map { [FangStep.entry($0)] } ?? [] }

    /// Jeder Weg zur Kamera: zuerst die faire Obergrenze (`FairCap`), danach der Ablauf des Kerns wie bisher
    /// (Zustimmung, Gratis-Fänge, Bezahlseite).
    private func openScan() {
        let start: AnalysisStart = FairCap.start(core)
        guard start == .allowed else {
            capReached = start
            return
        }
        library = nil
        pickedItem = nil
        libraryLoad = nil
        offline = nil
        retried = nil
        shotClock = ShotClock()
        showScan = true
    }

    /// Eintrag von Hand mit genau diesem Foto, seiner Aufnahmezeit und den eigenen Worten.
    private func startManual(_ image: UIImage, note: String, capture: UUID, species: FishSpecies? = nil) {
        manualSaved = false
        manualStart = ManualStart(
            image: image, note: note,
            origin: PhotoOrigin.of(image, picked: library, isShot: ScreenshotSupport.showsExample), now: FangClock.now,
            shot: shotClock.time(of: capture), species: species
        )
    }

    private func ownNote(_ typed: String, _ image: UIImage) -> String {
        OfflineScan.note(typed: typed, image: image, retried: retried)
    }

    /// Jeder gescheiterte Versuch: Zeit festhalten. Ohne Netz zeigt die neue Gestaltung ihre eigene Seite, alles andere bleibt beim Kern.
    private func failed(_ failure: ScanFailure) {
        let time: ShotClock.Time? = shotClock.time(of: failure.captureID)
        guard LookVariant.shown(lookRaw) == .bold, failure.reason == .analysis(.offline) else { return }
        offline = OfflineScan(images: failure.images, note: ownNote(failure.userDescription, failure.image), capture: failure.captureID,
                              origin: PhotoOrigin.of(failure.image, picked: library, isShot: ScreenshotSupport.showsExample), shot: time)
    }

    /// „Erneut versuchen“: Der Kern bietet seinen eigenen Knopf nicht nach außen an, darum beginnt der Ablauf mit denselben Fotos von vorn.
    /// Aufnahmezeit und eigene Worte kommen mit.
    private func retryOffline(_ scan: OfflineScan) {
        shotClock.repeats(scan.shot, note: scan.note)
        retried = scan
        offline = nil
    }

    /// Bildschirmfoto `-shotScan YES -shotOffline YES`: Der Kern zeigt die Fehlerseite dann, ohne einen Fehler zu melden.
    private func showOfflineShot() {
        #if DEBUG
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "shotScan"), defaults.bool(forKey: "shotOffline"), LookVariant.shown(lookRaw) == .bold else { return }
        guard offline == nil, retried == nil else { return }
        let name = ((defaults.string(forKey: "qaPhoto") ?? "demo-forelle.jpg") as NSString).deletingPathExtension
        guard let image = ScreenshotSupport.demoFile(name).flatMap({ UIImage(data: $0) }) else { return }
        offline = OfflineScan(images: [image], note: "", capture: UUID(), origin: .camera, shot: nil)
        #endif
    }

    /// Von Hand gespeichert: weiter zu „Heute“, wo der Fang steht. Abgebrochen: zurück auf der Fehlerseite.
    private func closeAfterManual() {
        guard manualSaved else { return }
        manualSaved = false
        tab = "today"
        showScan = false
    }

    /// Aufnahmezeit und Ort lesen, bevor das Bild verkleinert wird und beides verliert. Beides bleibt auf dem iPhone.
    private func loadLibrary(_ item: PhotosPickerItem?) {
        guard let item else { return }
        pickedItem = nil
        let load = UUID()
        libraryLoad = load
        Task { @MainActor in
            let data = try? await item.loadTransferable(type: Data.self)
            // Abgebrochen, geschlossen oder schon ein anderes Foto gewählt.
            guard showScan, libraryLoad == load else { return }
            libraryLoad = nil
            guard let data, let image = ImagePrep.downsampled(data: data) else {
                libraryFailed = true
                return
            }
            offline = nil
            retried = nil
            library = LibraryPhoto(image: image, stamp: PhotoStamp.read(from: data))
        }
    }

    /// „Neues Foto“ aus einem offenen Ergebnis: an der Grenze statt der Kamera erst den Ablauf schließen, dann den ruhigen
    /// Satz zeigen (zwei Blätter gleichzeitig gehen verloren, darum kurz warten).
    private func retake(_ retake: @escaping () -> Void, close: @escaping () -> Void) {
        let start: AnalysisStart = FairCap.start(core)
        guard start != .allowed else {
            retake()
            return
        }
        close()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { capReached = start }
    }
}

/// Faire Obergrenze erreicht: Ergebnis und nächster Schritt, ruhig, ohne Zähler und ohne Kaufhinweis.
/// Nächster Schritt ist „Ohne Foto eintragen“: Das läuft ohne KI, mit Urteil aus der Tabelle, und zählt nie.
struct CapReachedSheet: View {
    @Environment(\.dismiss) private var dismiss
    let start: AnalysisStart
    /// Statt des Satzes gleich den Eintrag ohne Foto zeigen (schließt mit „Abbrechen“ oder „Sichern“ das ganze Blatt).
    @State private var manual = false

    var body: some View {
        Group {
            if manual {
                ManualEntryView()
            } else {
                VStack(spacing: 0) {
                    FangHeader(closing: T("cap.title")) { dismiss() }
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            Text(FairCap.reachedText(start))
                                .font(FangStyle.text(.body))
                                .foregroundStyle(FangStyle.ink)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(T("cap.stillWorks"))
                                .font(FangStyle.text(.footnote))
                                .foregroundStyle(FangStyle.sub)
                                .fixedSize(horizontal: false, vertical: true)
                            Button(T("manual.button")) { manual = true }
                                .buttonStyle(FangPrimaryButtonStyle())
                        }
                        .padding(FangStyle.gutter)
                    }
                }
                .padding(.top, 10)
                .fangBackground()
            }
        }
        .presentationDetents(detents)
    }

    private var detents: Set<PresentationDetent> {
        manual ? [.large] : [.medium, .large]
    }
}

/// Was auf den Beispielfotos zu sehen ist (`Resources/DemoPhotos`).
enum DemoPhoto {
    /// Maul und Schwanzende auf den Beispielfotos, am Bild gemessen (1536 × 1024 Punkte). Dort steht das Maßband auf 0 und auf der Länge
    /// aus den Beispielen.
    static let ends: [String: FishEnds] = [
        "demo-forelle": FishEnds(mouthX: 0.0710, mouthY: 0.5127, tailX: 0.8672, tailY: 0.5127),
        "demo-forelle-klein": FishEnds(mouthX: 0.0697, mouthY: 0.4785, tailX: 0.7839, tailY: 0.4785),
        "demo-barsch": FishEnds(mouthX: 0.0794, mouthY: 0.5322, tailX: 0.9421, tailY: 0.5322),
        "demo-hecht": FishEnds(mouthX: 0.0573, mouthY: 0.5029, tailX: 0.9551, tailY: 0.5029),
        "demo-zander": FishEnds(mouthX: 0.0853, mouthY: 0.5322, tailX: 0.9238, tailY: 0.5322)
    ]

    /// Beispielfotos vom Gewässer ohne Fisch: Dort zeigt die App „Kein Fisch erkannt“.
    static func showsNoFish(_ photo: String) -> Bool {
        ["demo-see", "demo-teich", "demo-fluss"].contains((photo as NSString).deletingPathExtension)
    }

    /// Der Fisch auf einem Beispielfoto: Art und Länge wie auf seinem Maßband.
    struct Fish {
        let name: String
        let species: FishSpecies
        let latin: String
        let cm: Double
        let low: Double
        let high: Double
    }

    static let trout = Fish(name: "demo-forelle", species: .brown_trout, latin: "Salmo trutta fario", cm: 52, low: 49, high: 55)
    static let fishes: [Fish] = [
        trout,
        Fish(name: "demo-forelle-klein", species: .brown_trout, latin: "Salmo trutta fario", cm: 23, low: 22, high: 24),
        Fish(name: "demo-barsch", species: .perch, latin: "Perca fluviatilis", cm: 34, low: 33, high: 35),
        Fish(name: "demo-hecht", species: .pike, latin: "Esox lucius", cm: 74, low: 71, high: 77),
        Fish(name: "demo-zander", species: .zander, latin: "Sander lucioperca", cm: 58, low: 55, high: 61)
    ]

    /// Fisch zum Foto (`-qaPhoto demo-hecht.jpg`, mit oder ohne Endung); ohne bekannten Namen die große Forelle.
    static func fish(_ photo: String) -> Fish {
        let name = (photo as NSString).deletingPathExtension
        return fishes.first { $0.name == name } ?? trout
    }
}

#if DEBUG
extension CatchAnalysis {
    /// Sonderfälle der Fangkarte für Bildschirmfotos: `-shotFish doubt` (Art unsicher), `unknown` (Art außerhalb der Liste), `close` (die
    /// Schätzung berührt das Schonmaß der Forelle), `noends` (Maul und Schwanzende unbekannt), `nolength` (kein Maßband im Bild).
    mutating func applyShot(_ name: String) {
        switch name {
        case "doubt":
            species.confidence = "medium"
        case "unknown":
            species = SpeciesInfo(speciesID: FishSpecies.other.rawValue, commonName: "Gadus morhua", latinName: "Gadus morhua", confidence: "high")
        case "close":
            (lengthLowCm, lengthCm, lengthHighCm) = (24, 26, 28)
        case "noends":
            ends = nil
        case "nolength":
            hasReference = false
            (lengthLowCm, lengthCm, lengthHighCm) = (0, 0, 0)
            ends = nil
        default:
            break
        }
    }
}
#endif

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab log`).
@MainActor
enum ScreenshotSupport {
    /// Bildschirmfoto-Lauf: Bewegungen stehen sofort am Ende, damit jedes Bild den fertigen Stand zeigt.
    static var isRunning: Bool {
        #if DEBUG
        return ["seedDemo", "seedEmpty", "shotScan"].contains { UserDefaults.standard.bool(forKey: $0) }
        #else
        return false
        #endif
    }
    /// Beispiel-Ergebnis und Beispielfoto statt der eigenen Aufnahme (`-shotScan YES`, `-seedDemo YES`, `-qaPhoto …`), nur im Testbau.
    nonisolated static var showsExample: Bool {
        #if DEBUG
        let defaults = UserDefaults.standard
        return ["seedDemo", "seedEmpty", "shotScan"].contains { defaults.bool(forKey: $0) } || !(defaults.string(forKey: "qaPhoto") ?? "").isEmpty
        #else
        return false
        #endif
    }
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
    /// Alte Kennungen der Bildschirmfotos (`log`, `records`, `profile`) liegen seit dem Leitbild-Menü unter „Ich“.
    static func tabID(for start: String) -> String {
        switch start {
        case "log", "records", "profile": return "me"
        case "water": return "today"
        default: return start
        }
    }
    /// Fangbuch oder Rekorde im Bereich „Ich“ gleich geöffnet (aus `-startTab log|records`).
    static var startLink: ProfileScreen.MeLink? {
        switch startTab {
        case "log": return .log
        case "records": return .records
        default: return nil
        }
    }
    /// Pfad im Bereich „Ich“ beim Start; `-shotLog catch|backup` öffnet aus dem Fangbuch gleich einen Fang oder die Sicherung.
    static func startPath(_ link: ProfileScreen.MeLink, context: ModelContext) -> [ProfileScreen.MeLink] {
        guard link == .log else { return [link] }
        switch UserDefaults.standard.string(forKey: "shotLog") {
        case "catch":
            guard let item = newestCatch(of: .brown_trout, context: context) else { return [link] }
            return [link, .entry(item)]
        case "backup": return [link, .backup]
        default: return [link]
        }
    }
    /// `-shotOpen calendar|detail|confirm|club|manual|discard|backup`, mit `-shotScan YES` auch `measured|short|measure|saved`: öffnet eine Ansicht für die
    /// Gegenprüfung.
    static var shotOpen: String? { UserDefaults.standard.string(forKey: "shotOpen") }
    /// `-shotFocus bite`: Rekorde bis zur Beißzeit-Auswertung scrollen.
    static var shotFocus: String? { UserDefaults.standard.string(forKey: "shotFocus") }

    static let demoProfile = AnglerProfile(region: .by, targets: [.pike, .zander, .perch, .brown_trout], baits: [.softbait, .wobbler])

    /// Profil für den Plan: im Bildschirmfoto-Modus (`-seedDemo YES`) ohne gewähltes Land das Beispiel Bayern.
    static func profile(for answers: OnboardingAnswers) -> AnglerProfile {
        if UserDefaults.standard.bool(forKey: "seedDemo"), answers["state"] == nil { return demoProfile }
        return AnglerProfile(answers: answers)
    }

    static func estimatedCatch(context: ModelContext) -> Catch? {
        ((try? context.fetch(FetchDescriptor<Catch>())) ?? []).first { !$0.measured }
    }

    static func newestCatch(of species: FishSpecies, context: ModelContext) -> Catch? {
        let all = (try? context.fetch(FetchDescriptor<Catch>(sortBy: [SortDescriptor(\.date, order: .reverse)]))) ?? []
        return all.first { $0.fishSpecies == species }
    }

    /// Gratis-Fotos für die Anzeige: Die Zählung des Kerns bleibt unberührt. Außerhalb der Bildschirmfotos `nil`.
    static var shownFreePhotos: Int? {
        #if DEBUG
        let defaults = UserDefaults.standard
        if defaults.bool(forKey: "seedDemo") { return 1 }
        if defaults.bool(forKey: "seedEmpty") { return 3 }
        #endif
        return nil
    }

    #if DEBUG
    /// Ein erfundener Beispielfang.
    struct Sample {
        let species: FishSpecies
        /// 0 = ohne Maß.
        let cm: Double
        let bait: Bait
        let water: String
        let released: Bool
        let daysBack: Int
        let hour: Int
        let minute: Int
        /// Beispielfoto vom Gewässer (`Resources/DemoPhotos`), wie ein von Hand hinzugefügtes Bild.
        var place: String? = nil
        /// Mit dem Beispielfoto der Art; die Fänge von heute haben es immer.
        var showsFish = false
    }

    /// Zwölf erfundene Fänge, neueste zuerst. Der Tag ist der 13. Juni 2026 (`-shotDate`). Die Gewässer sind erfunden und tragen keinen
    /// echten Ortsnamen, denn die Fotos dazu zeigen andere Orte. Barsch, Forelle, Zander und Hecht sind so lang wie auf dem Maßband im Foto.
    static func samples() -> [Sample] {
        let club = T("demo.water.club"), river = T("demo.water.river"), lake = T("demo.water.lake")
        return [
            Sample(species: .perch, cm: 34, bait: .softbait, water: river, released: true, daysBack: 0, hour: 9, minute: 12),
            Sample(species: .brown_trout, cm: 52, bait: .spinner, water: river, released: false, daysBack: 0, hour: 5, minute: 48),
            Sample(species: .zander, cm: 58, bait: .softbait, water: lake, released: false, daysBack: 6, hour: 20, minute: 34, showsFish: true),
            Sample(species: .pike, cm: 74, bait: .wobbler, water: lake, released: true, daysBack: 8, hour: 5, minute: 21, showsFish: true),
            Sample(species: .roach, cm: 0, bait: .maggot, water: club, released: true, daysBack: 14, hour: 5, minute: 33, place: "demo-teich"),
            Sample(species: .perch, cm: 30, bait: .spinner, water: lake, released: true, daysBack: 21, hour: 6, minute: 5, place: "demo-see"),
            Sample(species: .roach, cm: 27, bait: .maggot, water: club, released: true, daysBack: 28, hour: 20, minute: 52),
            Sample(species: .pike, cm: 63, bait: .softbait, water: lake, released: true, daysBack: 34, hour: 5, minute: 40),
            Sample(species: .carp, cm: 71, bait: .boilie, water: club, released: true, daysBack: 35, hour: 18, minute: 20),
            Sample(species: .brown_trout, cm: 34, bait: .spinner, water: river, released: false, daysBack: 42, hour: 6, minute: 30, place: "demo-fluss"),
            Sample(species: .bream, cm: 48, bait: .worm, water: club, released: true, daysBack: 43, hour: 14, minute: 10),
            Sample(species: .roach, cm: 22, bait: .maggot, water: club, released: true, daysBack: 49, hour: 19, minute: 15)
        ]
    }

    /// `-seedDemo YES`: ersetzt alle Fänge durch die Beispiele. `-seedEmpty YES`: ein leeres Fangbuch mit Beispiel-Profil.
    /// Vorhandene Beispiele werden immer ersetzt, auch wenn die App zwischen zwei Bildern nicht neu installiert wurde.
    static func seedIfRequested(context: ModelContext, badges: BadgeStore, defaults: UserDefaults = .standard) {
        let filled = defaults.bool(forKey: "seedDemo")
        guard filled || defaults.bool(forKey: "seedEmpty") else { return }
        for old in (try? context.fetch(FetchDescriptor<Catch>())) ?? [] { context.delete(old) }
        // Beispiel-Profil für die Bildschirmfotos: Bayern (mit Regel-Tabelle), ein paar Zielfische.
        var answers = OnboardingStore.load()
        demoProfile.apply(to: &answers)
        OnboardingStore.save(answers)
        defaults.set(filled ? T("demo.water.river") : "", forKey: WaterView.waterKey)
        defaults.set(filled ? Bait.softbait.rawValue : Bait.other.rawValue, forKey: Bait.storageKey)
        badges.reset()
        guard filled else {
            try? context.save()
            return
        }
        // Beim Bild „Neuer Rekord“ fehlt der heutige Barsch, denn genau der wird gerade gespeichert.
        let list = shotOpen == "saved" ? Array(samples().dropFirst()) : samples()
        // `-shotFew YES`: nur der erste Fang.
        let shown = defaults.bool(forKey: "shotFew") ? Array(list.prefix(1)) : list
        for sample in shown { context.insert(demoCatch(sample)) }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges, newRecord: true)
        badges.justUnlocked = nil
    }

    static func demoCatch(_ sample: Sample, calendar: Calendar = WaterTime.central) -> Catch {
        let day = calendar.date(byAdding: .day, value: -sample.daysBack, to: FangClock.now) ?? FangClock.now
        let date = calendar.date(bySettingHour: sample.hour, minute: sample.minute, second: 0, of: day) ?? day
        let showsFish = sample.daysBack == 0 || sample.showsFish
        var analysis = CatchAnalysis.manual(species: sample.species, name: sample.species.title, lengthCm: sample.cm)
        if showsFish { analysis.ends = demoName(for: sample.species).flatMap { DemoPhoto.ends[$0] } }
        let item = Catch(analysis: analysis, region: .by,
                         lengthCm: sample.cm, measured: sample.cm > 0, bait: sample.bait, water: sample.water,
                         released: sample.released, photo: showsFish ? demoPhoto(for: sample.species) : sample.place.flatMap { demoFile($0) }, date: date)
        // Von Hand eingetragenes Beispiel-Wetter (kein Abruf im Demo-Modus).
        let weather: [(Double, Double, CatchWeather.Sky)] = [(16, 1012, .cloudy), (14, 1004, .rain), (12, 1018, .clear), (17, 1007, .cloudy)]
        let pick = weather[sample.daysBack % weather.count]
        item.weatherTempC = pick.0
        item.pressureHPa = pick.1
        item.skyRaw = pick.2.rawValue
        return item
    }
    #endif

    /// Freie Beispielfotos (Resources/DemoPhotos, Herkunft in LIZENZEN.md), nur im Bildschirmfoto-/Demo-Modus.
    static func demoPhoto(for species: FishSpecies) -> Data? {
        demoName(for: species).flatMap { demoFile($0) }
    }

    static func demoName(for species: FishSpecies) -> String? {
        switch species {
        case .pike: return "demo-hecht"
        case .perch: return "demo-barsch"
        case .brown_trout: return "demo-forelle"
        case .zander: return "demo-zander"
        default: return nil
        }
    }

    static func demoFile(_ name: String) -> Data? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "jpg") else { return nil }
        return try? Data(contentsOf: url)
    }
}

/// Vorbereitete Alternativen (BEGRUENDUNG.md „vorbereitet“): umschaltbar ohne neuen Bau, z. B. über Startargumente
/// (`-variant.menu fangbuch`) für Bildschirmfotos. Standard bleibt die gewählte Fassung.
enum MenuVariant {
    static let key = "variant.menu"
    /// Fangbuch statt Gewässer in der Menüleiste (Einwand Astra, Entwurf „Menüleiste B“).
    static var logbookTab: Bool { UserDefaults.standard.string(forKey: key) == "fangbuch" }
}

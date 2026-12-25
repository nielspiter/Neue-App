import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "today"
    @State private var showScan = false
    @State private var shotCatch: Catch?
    @State private var shotCalendar = false
    @State private var shotClub = false
    @State private var shotManual = false
    @State private var shotBackup = false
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
        // Menü wie im Leitbild (LEITBILD.md): Heute · Gewässer · [Fang] · Beißzeit · Ich, Mittelknopf aus der Kern-Leiste.
        TabShell(
            tabs: [
                ShellTab(id: "today", title: T("tab.today"), systemImage: "fish") {
                    WaterView(onScan: { openScan() })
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
            scanLabel: T("scan.button"),
            scanTitle: T("tab.catch"),
            onScan: { openScan() }
        )
        .badgeCelebration(store: badges)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = ScreenshotSupport.tabID(for: start) }
            #if DEBUG
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            #endif
            switch ScreenshotSupport.shotOpen {
            case "calendar": shotCalendar = true
            case "detail": shotCatch = ScreenshotSupport.newestCatch(of: .brown_trout, context: context)
            case "confirm": shotCatch = ScreenshotSupport.estimatedCatch(context: context)
            case "club":
                ClubRules.set(ClubRule(minSizeCm: 60), for: .pike)
                shotClub = true
            case "manual": shotManual = true
            case "backup": shotBackup = true
            default: break
            }
            Achievements.refreshVerdicts(context: context)
            if FairCap.shotReached { capReached = .dayCapReached }
        }
        // Ältere Fänge mit Foto nach und nach freistellen, einmal je Fang.
        .task { await CatchCutout.fillIn(context: context) }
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
        .sheet(item: $shotCatch) { item in
            NavigationStack { CatchDetailView(item: item) }
        }
        .sheet(isPresented: $shotManual) { ManualEntryView() }
        .sheet(isPresented: $shotBackup) { NavigationStack { BackupView() } }
        .sheet(isPresented: $shotClub) { ClubRuleEditor(species: .pike) }
        .sheet(isPresented: $shotCalendar) {
            NavigationStack { calendarShot }
        }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<CatchAnalysis, CatchResultView>(
                config: AppRecipe.scanConfig(profile: AnglerProfile(answers: OnboardingStore.load())),
                // Als Gratis-Fang zählt nur ein brauchbares, echtes Ergebnis (ein Fisch mit Namen). Bei Netz- oder Dienstfehlern
                // zeigt der Kern die Fehlerseite und zählt nichts; diese Stelle wird dann nie erreicht.
                // Faire Obergrenze: Dieselbe Stelle zählt jede gelungene Bestimmung für dieses iPhone (`FairCap.noteResult`).
                countsAsScan: { FairCap.noteResult($0, isDemo: core.analysis.isDemo, inTrial: FangbuchTrial.isInTrial) },
                onClose: { showScan = false }
            ) { scan in
                CatchResultView(
                    image: scan.image, analysis: scan.output.cleaned, isDemo: scan.isDemo,
                    onRetake: { retake(scan.retake, close: scan.close) },
                    onDone: { saved in
                        if saved { tab = "today" }
                        scan.close()
                    }
                )
            }
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            openScan()
        }
    }

    private var calendarShot: some View {
        let profile = AnglerProfile(answers: OnboardingStore.load())
        return SeasonCalendarView(region: profile.region, targets: profile.targets)
    }

    /// Jeder Weg zur Kamera: zuerst die faire Obergrenze (`FairCap`), danach der Ablauf des Kerns wie bisher
    /// (Zustimmung, Gratis-Fänge, Bezahlseite).
    private func openScan() {
        let start: AnalysisStart = FairCap.start(core)
        guard start == .allowed else {
            capReached = start
            return
        }
        showScan = true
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
                NavigationStack {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            FangTitle(text: T("cap.title"))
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
                    .fangBackground()
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button(T("common.close")) { dismiss() }
                        }
                    }
                }
            }
        }
        .presentationDetents(detents)
    }

    private var detents: Set<PresentationDetent> {
        manual ? [.large] : [.medium, .large]
    }
}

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
    /// `-shotOpen calendar|detail|confirm|club|manual|backup`, mit `-shotScan YES` auch `measured|measure|saved`: öffnet eine Ansicht für die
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
    /// Freigestelltes Beispiel zum Barschfoto: Der Simulator kann nicht freistellen.
    static func demoCutout(for species: FishSpecies) -> Data? {
        guard UserDefaults.standard.bool(forKey: "seedDemo"), species == .perch else { return nil }
        return UIImage(named: "beispiel-barsch")?.pngData()
    }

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
    }

    /// Zwölf erfundene Fänge, neueste zuerst. Der Tag ist der 13. Juni 2026 (`-shotDate`).
    static func samples() -> [Sample] {
        let club = T("demo.water.club")
        return [
            Sample(species: .perch, cm: 36, bait: .softbait, water: "Loisach", released: true, daysBack: 0, hour: 9, minute: 12),
            Sample(species: .brown_trout, cm: 52, bait: .spinner, water: "Loisach", released: false, daysBack: 0, hour: 5, minute: 48),
            Sample(species: .zander, cm: 58, bait: .softbait, water: "Ammersee", released: false, daysBack: 6, hour: 20, minute: 34),
            Sample(species: .pike, cm: 78, bait: .wobbler, water: "Ammersee", released: true, daysBack: 8, hour: 5, minute: 21),
            Sample(species: .roach, cm: 0, bait: .maggot, water: club, released: true, daysBack: 14, hour: 5, minute: 33),
            Sample(species: .perch, cm: 31, bait: .spinner, water: "Ammersee", released: true, daysBack: 21, hour: 6, minute: 5),
            Sample(species: .roach, cm: 27, bait: .maggot, water: club, released: true, daysBack: 28, hour: 20, minute: 52),
            Sample(species: .pike, cm: 63, bait: .softbait, water: "Ammersee", released: true, daysBack: 34, hour: 5, minute: 40),
            Sample(species: .carp, cm: 71, bait: .boilie, water: club, released: true, daysBack: 35, hour: 18, minute: 20),
            Sample(species: .brown_trout, cm: 34, bait: .spinner, water: "Loisach", released: false, daysBack: 42, hour: 6, minute: 30),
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
        defaults.set(filled ? "Loisach" : "", forKey: WaterView.waterKey)
        defaults.set(filled ? Bait.softbait.rawValue : Bait.other.rawValue, forKey: Bait.storageKey)
        badges.reset()
        guard filled else {
            try? context.save()
            return
        }
        // Beim Bild „Neuer Rekord“ fehlt der heutige Barsch, denn genau der wird gerade gespeichert.
        let list = shotOpen == "saved" ? Array(samples().dropFirst()) : samples()
        for sample in list { context.insert(demoCatch(sample)) }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges, newRecord: true)
        badges.justUnlocked = nil
    }

    static func demoCatch(_ sample: Sample, calendar: Calendar = .current) -> Catch {
        let day = calendar.date(byAdding: .day, value: -sample.daysBack, to: FangClock.now) ?? FangClock.now
        let date = calendar.date(bySettingHour: sample.hour, minute: sample.minute, second: 0, of: day) ?? day
        let isToday = sample.daysBack == 0
        let item = Catch(analysis: .manual(species: sample.species, name: sample.species.title, lengthCm: sample.cm), region: .by,
                         lengthCm: sample.cm, measured: sample.cm > 0, bait: sample.bait, water: sample.water,
                         released: sample.released, photo: isToday ? demoPhoto(for: sample.species) : nil, date: date)
        item.cutout = isToday ? demoCutout(for: sample.species) : nil
        item.cutoutTried = true
        // Von Hand eingetragenes Beispiel-Wetter (kein Abruf im Demo-Modus).
        let weather: [(Double, Double, CatchWeather.Sky)] = [(16, 1012, .cloudy), (14, 1004, .rain), (12, 1018, .clear), (17, 1007, .cloudy)]
        let pick = weather[sample.daysBack % weather.count]
        item.weatherTempC = pick.0
        item.pressureHPa = pick.1
        item.skyRaw = pick.2.rawValue
        return item
    }
    #endif

    /// Gemeinfreie Beispielfotos (Resources/DemoPhotos, Herkunft in LIZENZEN.md), nur im Bildschirmfoto-/Demo-Modus.
    static func demoPhoto(for species: FishSpecies) -> Data? {
        let name: String
        switch species {
        case .pike: name = "demo-hecht"
        case .perch: name = "demo-barsch"
        case .brown_trout: name = "demo-forelle"
        default: return nil
        }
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

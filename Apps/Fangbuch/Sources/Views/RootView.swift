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
    @State private var shotUnproven = false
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
                ShellTab(id: "today", title: T("tab.today"), systemImage: "sunrise") {
                    WaterView(onShowLog: { tab = "me" })
                },
                secondTab,
                ShellTab(id: "bite", title: T("tab.bite"), systemImage: "clock") {
                    BiteView(onScan: { openScan() })
                },
                ShellTab(id: "me", title: T("tab.me"), systemImage: "doc.text") {
                    ProfileScreen(onScan: { openScan() })
                }
            ],
            selection: $tab,
            // Ohne Wort darunter zeichnet der Kern den Fang-Knopf 64 pt groß (Design D1): ein Knopf für den Fang, sonst keiner.
            scanLabel: T("scan.button"),
            onScan: { openScan() }
        )
        .badgeCelebration(store: badges)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = ScreenshotSupport.tabID(for: start) }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            switch ScreenshotSupport.shotOpen {
            case "calendar": shotCalendar = true
            case "calendarUnproven": shotUnproven = true
            case "detail": shotCatch = ScreenshotSupport.newestCatch(of: .perch, context: context)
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
        .sheet(isPresented: $shotUnproven) { NavigationStack { SeasonCalendarView(region: .ni) } }
        .sheet(isPresented: $shotCalendar) {
            NavigationStack { SeasonCalendarView(region: AnglerProfile(answers: OnboardingStore.load()).region) }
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
/// Nächster Schritt ist „Ohne Foto eintragen“: Das läuft ohne KI, mit Ampel aus der Tabelle, und zählt nie.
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
                            FangTitle(text: T("cap.title"), size: 34)
                            Text(FairCap.reachedText(start))
                                .font(FangStyle.text(.body))
                                .foregroundStyle(FangStyle.ink)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(T("cap.stillWorks"))
                                .font(FangStyle.text(.footnote))
                                .foregroundStyle(FangStyle.sub)
                                .fixedSize(horizontal: false, vertical: true)
                            Button { manual = true } label: {
                                Label(T("manual.button"), systemImage: "pencil")
                            }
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
    /// `-shotOpen calendar|detail|club`: öffnet eine Ansicht für die Gegenprüfung.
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
        ((try? context.fetch(FetchDescriptor<Catch>())) ?? []).first { !$0.measured && $0.lengthCm > 0 }
    }

    static func newestCatch(of species: FishSpecies, context: ModelContext) -> Catch? {
        let all = (try? context.fetch(FetchDescriptor<Catch>(sortBy: [SortDescriptor(\.date, order: .reverse)]))) ?? []
        return all.first { $0.fishSpecies == species }
    }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<Catch>())) ?? 0) == 0,
              let url = Bundle.main.url(forResource: "DemoCatch", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let demo = try? JSONDecoder().decode(CatchAnalysis.self, from: data).cleaned else { return }
        defaults.set("Ammersee", forKey: WaterView.waterKey)
        // Beispiel-Profil für die Bildschirmfotos: Bayern (geprüfte Tabelle), ein paar Zielfische.
        var answers = OnboardingStore.load()
        if answers["state"] == nil {
            demoProfile.apply(to: &answers)
            OnboardingStore.save(answers)
        }
        // Erfundene Beispiel-Fänge: Art, Länge, gemessen, Köder, Gewässer, zurückgesetzt, Tage zurück.
        let samples: [(FishSpecies, Double, Bool, Bait, String, Bool, Int)] = [
            (.perch, 31, true, .softbait, "Ammersee", true, 0),
            (.pike, 78, true, .wobbler, "Ammersee", true, 2),
            (.zander, 56, true, .softbait, "Isar", false, 5),
            (.roach, 24, false, .maggot, "Vereinsweiher", true, 9),
            (.carp, 71, true, .boilie, "Vereinsweiher", true, 13),
            (.perch, 27, false, .spinner, "Ammersee", true, 16),
            (.brown_trout, 34, true, .spinner, "Isar", false, 21),
            (.pike, 46, true, .softbait, "Ammersee", true, 27),
            (.bream, 48, false, .worm, "Vereinsweiher", true, 34)
        ]
        for sample in samples {
            var analysis = demo
            analysis.species = SpeciesInfo(speciesID: sample.0.rawValue, commonName: sample.0.title, latinName: "", confidence: "confirmed")
            analysis.alternatives = []
            analysis.lengthCm = sample.1
            analysis.lengthLowCm = sample.1 - 3
            analysis.lengthHighCm = sample.1 + 3
            // Verschiedene Uhrzeiten (früh, abends, Dämmerung) statt überall derselben.
            let hours = [6, 19, 7, 17, 5, 20, 8, 18, 16]
            let day = Calendar.current.date(byAdding: .day, value: -sample.6, to: .now) ?? .now
            let hour = hours[samples.firstIndex { $0.0 == sample.0 && $0.6 == sample.6 } ?? 0]
            let date = Calendar.current.date(bySettingHour: hour, minute: (sample.6 * 7) % 60, second: 0, of: day) ?? day
            let item = Catch(analysis: analysis, region: .by, lengthCm: sample.1, measured: sample.2, bait: sample.3,
                             water: sample.4, released: sample.5, photo: Self.demoPhoto(for: sample.0), date: date)
            // Von Hand eingetragenes Beispiel-Wetter (kein Abruf im Demo-Modus).
            let weather: [(Double, Double, CatchWeather.Sky)] = [(6, 1012, .cloudy), (9, 1004, .rain), (4, 1018, .clear), (11, 1007, .cloudy)]
            let pick = weather[sample.6 % weather.count]
            item.weatherTempC = pick.0
            item.pressureHPa = pick.1
            item.skyRaw = pick.2.rawValue
            context.insert(item)
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges, newRecord: true)
        badges.justUnlocked = nil
    }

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

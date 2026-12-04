import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "water"
    @State private var showScan = false
    @State private var shotCatch: Catch?
    @State private var shotCalendar = false
    @State private var shotClub = false
    @State private var quotaNotice: CatchQuota.Start?
    @State private var showManual = false
    /// Zuletzt gezähltes Foto (eine Auswertung zählt einmal, auch wenn die Ansicht neu erscheint).
    @State private var countedImage: ObjectIdentifier?

    /// Alle Foto-Knöpfe laufen hier durch: mit Abo zuerst die faire Obergrenze, sonst entscheidet der Kern.
    private func startScan() {
        let start = CatchQuota.standard.start(hasAccess: core.purchases.hasAccess)
        if start == .allowed { showScan = true } else { quotaNotice = start }
    }

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "water", title: T("tab.water"), systemImage: "water.waves") {
                    WaterView(onScan: startScan, onShowLog: { tab = "log" })
                },
                ShellTab(id: "log", title: T("tab.log"), systemImage: "book.closed") {
                    LogView(onScan: startScan)
                },
                ShellTab(id: "records", title: T("tab.records"), systemImage: "trophy") {
                    RecordsView(onScan: startScan)
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            // Schwebender Knopf nur im Fangbuch; „Am Wasser“ hat den Foto-Knopf in der Karte, Rekorde und Profil brauchen keinen.
            hidesScanButtonOn: ["water", "records", "profile"],
            onScan: startScan
        )
        .badgeCelebration(store: badges)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            switch ScreenshotSupport.shotOpen {
            case "calendar": shotCalendar = true
            case "detail": shotCatch = ScreenshotSupport.newestCatch(of: .perch, context: context)
            case "confirm": shotCatch = ScreenshotSupport.estimatedCatch(context: context)
            case "club":
                ClubRules.set(ClubRule(minSizeCm: 60), for: .pike)
                shotClub = true
            default: break
            }
        }
        .sheet(item: $shotCatch) { item in
            NavigationStack { CatchDetailView(item: item) }
        }
        .sheet(item: $quotaNotice) { notice in
            QuotaNoticeView(notice: notice) {
                quotaNotice = nil
                showManual = true
            }
            .presentationDetents([.medium])
        }
        .sheet(isPresented: $showManual) { ManualEntryView() }
        .sheet(isPresented: $shotClub) { ClubRuleEditor(species: .pike) }
        .sheet(isPresented: $shotCalendar) {
            NavigationStack { SeasonCalendarView(region: AnglerProfile(answers: OnboardingStore.load()).region) }
        }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<CatchAnalysis, CatchResultView>(
                config: AppRecipe.scanConfig(profile: AnglerProfile(answers: OnboardingStore.load())),
                countsAsScan: { $0.isUsable },
                onClose: { showScan = false }
            ) { scan in
                CatchResultView(
                    image: scan.image, analysis: scan.output.cleaned, isDemo: scan.isDemo,
                    onRetake: scan.retake,
                    onDone: { saved in
                        if saved { tab = "log" }
                        scan.close()
                    }
                )
                .onAppear {
                    let id = ObjectIdentifier(scan.image)
                    guard !scan.isDemo, scan.output.isUsable, countedImage != id else { return }
                    countedImage = id
                    CatchQuota.standard.record()
                }
            }
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            startScan()
        }
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab log`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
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
            // Ungefährer Ort (auf etwa 1 km gerundet) für die Gewässer-Übersicht; Vereinsweiher ohne Ort.
            let places: [String: (Double, Double)] = ["Ammersee": (47.99, 11.12), "Isar": (48.13, 11.58)]
            if let place = places[sample.4] {
                item.latitude = place.0
                item.longitude = place.1
            }
            context.insert(item)
        }
        // Beispiel-Tage ohne Fang (für Erfolgsquote und Gewässer).
        for (water, daysBack) in [("Isar", 7), ("Ammersee", 11), ("Vereinsweiher", 24)] {
            let day = Calendar.current.date(byAdding: .day, value: -daysBack, to: .now) ?? .now
            context.insert(BlankDay(date: day, water: water))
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

extension CatchQuota.Start: Identifiable {
    var id: String { "\(self)" }
}

/// Ruhiger Hinweis, wenn die faire Obergrenze erreicht ist: kein Kaufhinweis, der Weg von Hand daneben.
struct QuotaNoticeView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let notice: CatchQuota.Start
    let onManual: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Image(systemName: "hourglass").font(.largeTitle).foregroundStyle(theme.accent)
            Text(T("quota.title")).font(theme.heading(.title2))
            Text(notice == .monthlyCapReached ? T("quota.month", CatchQuota.monthlyCap) : T("quota.day", CatchQuota.dailyCap))
                .font(theme.font(.body))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button(action: onManual) { Label(T("manual.button"), systemImage: "square.and.pencil") }
                .buttonStyle(.primary)
            Button(T("quota.close")) { dismiss() }
                .buttonStyle(.secondary)
        }
        .padding(24)
    }
}

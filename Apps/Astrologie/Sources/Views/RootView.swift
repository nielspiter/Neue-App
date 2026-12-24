import SwiftUI
import SwiftData
import PhotoCore

/// Zeichnet die App neu, wenn Sprache oder Schriftgröße wechseln (Texte und Schriften werden beim Zeichnen gerechnet).
struct RootContainer: View {
    @AppStorage(AspektaLanguage.key) private var language = ""
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Beginnt auf der im Einstieg gewählten Seite. Liegt hier, damit ein Sprachwechsel im Profil nicht auf die Startseite springt.
    @State private var tab = StartPage.current()

    var body: some View {
        RootView(tab: $tab)
            .id("\(language)|\(typeSize)")
            .dynamicTypeSize(...InkFont.largest)
    }
}

/// Menüleiste: Heute · Horoskop · Tagebuch · Himmel · Profil (D2: kein Mittelknopf).
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Binding var tab: String
    @State private var showScan = false
    @State private var showQuickEntry = false
    @State private var showBirth = false
    @State private var birth: BirthData? = BirthStore.load()
    @State private var sensors = SkySensors()
    @Environment(\.scenePhase) private var scenePhase
    @MainActor private static var didSeed = false
    @MainActor private static var usedStartTab = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "today", title: T("tab.today"), systemImage: "sun.max") {
                    TodayView(birth: birth, sensors: sensors, onPhoto: { showScan = true }, onText: { showQuickEntry = true },
                              onSetup: { showBirth = true }, onOpenDiary: { tab = "diary" }, onOpenSky: { tab = "sky" })
                },
                ShellTab(id: "chart", title: T("tab.chart"), systemImage: "circle.circle") {
                    ChartScreen(birth: birth, onSetup: { showBirth = true })
                },
                ShellTab(id: "diary", title: T("tab.diary"), systemImage: "book.closed") {
                    DiaryScreen(birth: birth, onPhoto: { showScan = true }, onText: { showQuickEntry = true })
                },
                ShellTab(id: "sky", title: T("tab.sky"), systemImage: "moon.stars") {
                    SkyScreen(birth: birth, sensors: sensors, onSetup: { showBirth = true })
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen(birth: birth, onEditBirth: { showBirth = true })
                }
            ],
            selection: $tab,
            scanLabel: T("today.diary.photo"),
            hidesScanButtonOn: ["today", "chart", "diary", "sky", "profile"],
            onScan: { showScan = true }
        )
        .badgeCelebration(store: badges)
        .onAppear { seedForScreenshots() }
        // Mitteilungen reichen 30 Tage voraus: bei jedem Öffnen (auch aus dem Hintergrund) und nach geänderten Geburtsdaten neu planen.
        .task(id: PlanTrigger(birth: birth, isActive: scenePhase == .active)) {
            if scenePhase == .active { _ = await DailyReminder.refresh(birth: birth) }
        }
        .sheet(isPresented: $showBirth, onDismiss: { birth = BirthStore.load() }) {
            BirthSetupView(onDone: {
                birth = BirthStore.load()
                showBirth = false
            }, onCancel: { showBirth = false })
        }
        .sheet(isPresented: $showQuickEntry) {
            DiaryEntrySheet(image: nil, reading: nil, birth: birth) { saved in
                showQuickEntry = false
                if saved { tab = "diary" }
            }
        }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<DiaryReading, DiaryEntrySheet>(
                config: AppRecipe.diaryConfig(),
                countsAsScan: { $0.isUsable },
                rejection: { output in
                    output.isUsable ? nil : ScanRejection(title: T("reject.title"), tip: output.tip.isEmpty ? T("reject.tip") : output.tip)
                },
                onClose: { showScan = false }
            ) { scan in
                DiaryEntrySheet(image: scan.image, reading: scan.output, birth: birth) { saved in
                    if saved { tab = "diary" }
                    scan.close()
                }
            }
        }
        .reviewPrompt(core: core, isBusy: showScan || showQuickEntry)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
    }

    private struct PlanTrigger: Equatable {
        let birth: BirthData?
        let isActive: Bool
    }

    /// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab chart`).
    private func seedForScreenshots() {
        let defaults = UserDefaults.standard
        if !Self.usedStartTab, let start = defaults.string(forKey: "startTab") { tab = start; Self.usedStartTab = true }
        guard defaults.bool(forKey: "seedDemo"), !Self.didSeed else { return }
        Self.didSeed = true
        if BirthStore.load() == nil { BirthStore.save(.demo); birth = .demo }
        guard ((try? context.fetchCount(FetchDescriptor<DiaryEntry>())) ?? 0) == 0, let birth else { return }
        DemoDiary.seed(context: context, birth: birth)
        let days = DiaryStore.countDays(context: context)
        Achievements.evaluate(days: days, companions: 0, badges: badges)
        badges.justUnlocked = nil
    }
}

/// Beispiel-Tagebuch (16 Tage) und ein Vergleich, nur für Bildschirmfotos.
@MainActor
enum DemoDiary {
    static func seed(context: ModelContext, birth: BirthData) {
        let texts = T("demo.diary").split(separator: "|").map(String.init)
        let moods = [4, 3, 2, 4, 5, 3, 2, 3, 4, 4, 2, 3, 5, 4, 3, 2]
        // Reihenfolge vom ältesten zum neuesten Tag; Fotos liegen bei Frühstück (12), Essen (3) und Park (8).
        let order = [0, 1, 2, 4, 5, 6, 7, 9, 10, 11, 14, 15, 12, 13, 3, 8]
        let photos = [12: ("demo-fruehstueck", "demo.kw.breakfast"), 3: ("demo-pasta", "demo.kw.dinner"), 8: ("demo-wiese", "demo.kw.park")]
        for (position, i) in order.enumerated() {
            let date = Calendar.current.date(byAdding: .day, value: -order.count + position, to: SkyClock.now) ?? SkyClock.now
            let photo = photos[i]
            let data = photo.flatMap { Bundle.main.url(forResource: $0.0, withExtension: "jpg") }.flatMap { try? Data(contentsOf: $0) }
            context.insert(DiaryEntry(createdAt: date, mood: moods[i], text: texts.isEmpty ? "" : texts[i % texts.count], photo: data,
                                      keywords: photo.map { T($0.1).components(separatedBy: ", ") } ?? [],
                                      transitKeys: DiaryStore.transitKeys(birth: birth, date: date)))
        }
        context.insert(Companion(name: "Lena", birth: .demoFriend))
        try? context.save()
    }
}

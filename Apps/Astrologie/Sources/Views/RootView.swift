import SwiftUI
import SwiftData
import PhotoCore

/// Zeichnet die App neu, wenn Sprache oder Schriftgröße wechseln (Texte und Schriften werden beim Zeichnen gerechnet).
struct RootContainer: View {
    @AppStorage(AspektaLanguage.key) private var language = ""
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Beginnt auf „Heute“ oder der im Profil gewählten Seite. Liegt hier, damit ein Sprachwechsel im Profil nicht auf die Startseite springt.
    @State private var tab = StartPage.current()

    var body: some View {
        RootView(tab: $tab)
            .id("\(language)|\(typeSize)")
            .dynamicTypeSize(...InkFont.largest)
    }
}

private struct SaveNoticeAlert: ViewModifier {
    @Bindable var notice: SaveNotice

    func body(content: Content) -> some View {
        content.alert(T("diary.save.failed"), isPresented: $notice.isShown) { Button("OK", role: .cancel) {} }
    }
}

/// Menüleiste: Heute · Horoskop · Tagebuch · Himmel · Profil (D2: kein Mittelknopf).
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Binding var tab: String
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var showScan = false
    @State private var showQuickEntry = false
    @State private var showBirth = false
    /// Nur für Bildschirmfotos (`-shotDay YES`): das Blatt „Wie war dein Tag?“ mit Beispielfoto.
    @State private var showShotDay = false
    @State private var birth: BirthData? = BirthStore.load()
    @State private var sensors = SkySensors()
    @State private var undo = UndoCenter()
    @Environment(\.scenePhase) private var scenePhase
    @MainActor private static var didSeed = false
    @MainActor private static var usedStartTab = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "today", title: T("tab.today"), systemImage: TabSymbol.today) {
                    TodayView(birth: birth, sensors: sensors, onPhoto: { showScan = true }, onText: { showQuickEntry = true },
                              onSetup: { showBirth = true }, onOpenDiary: { tab = "diary" }, onOpenSky: { tab = "sky" })
                },
                ShellTab(id: "chart", title: T("tab.chart"), systemImage: TabSymbol.chart) {
                    ChartScreen(birth: birth, onSetup: { showBirth = true })
                },
                ShellTab(id: "diary", title: T("tab.diary"), systemImage: TabSymbol.diaryTab(LookVariant.shown(lookRaw))) {
                    DiaryScreen(birth: birth, onPhoto: { showScan = true }, onText: { showQuickEntry = true })
                },
                ShellTab(id: "sky", title: T("tab.sky"), systemImage: TabSymbol.sky) {
                    SkyScreen(birth: birth, sensors: sensors, onSetup: { showBirth = true })
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: TabSymbol.profile) {
                    ProfileScreen(birth: birth, onEditBirth: { showBirth = true })
                }
            ],
            selection: $tab,
            scanLabel: T("today.diary.photo"),
            hidesScanButtonOn: ["today", "chart", "diary", "sky", "profile"],
            onScan: { showScan = true }
        )
        .environment(undo)
        .modifier(SaveNoticeAlert(notice: SaveNotice.shared))
        // An anderer Stelle weitergemacht: Das Angebot „Rückgängig“ hat ausgedient.
        .onChange(of: tab) { _, _ in undo.clear() }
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
            DiaryScan(birth: birth, onSaved: { tab = "diary" }, onClose: { showScan = false })
        }
        .fullScreenCover(isPresented: $showShotDay) {
            DiaryEntrySheet(image: DemoDiary.dinner, reading: DemoDiary.dinnerReading, birth: birth, preset: (mood: 4, text: DemoDiary.text(3))) { _ in
                showShotDay = false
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
        #if DEBUG
        // `-seedBirth YES`: Geburtsdaten ohne einen Eintrag, nur für dieses Bild und nicht gesichert.
        if defaults.bool(forKey: "seedBirth"), birth == nil {
            var sample = BirthData.demo
            // `-shotNoTime YES`: ohne Geburtszeit.
            if defaults.bool(forKey: "shotNoTime") { sample.timeKnown = false }
            birth = sample
        }
        #endif
        guard defaults.bool(forKey: "seedDemo"), !Self.didSeed else { return }
        Self.didSeed = true
        BirthStore.save(.demo)
        birth = .demo
        DemoDiary.seed(context: context, birth: .demo)
        #if DEBUG
        // `-shotNoPattern YES`: 14 Tage ohne Zusammenhang, heute noch nichts eingetragen.
        if defaults.bool(forKey: "shotNoPattern") { DemoDiary.seedQuiet(context: context) }
        #endif
        Achievements.evaluate(days: DiaryStore.countDays(context: context), companions: 1, badges: badges)
        badges.justUnlocked = nil
        if defaults.bool(forKey: "shotDay") { showShotDay = true }
        if defaults.bool(forKey: "shotUndo") {
            // Nach dem Wechsel zum Startreiter, sonst räumt er das Angebot gleich wieder weg.
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(600))
                undo.propose(T("undo.entry")) {}
            }
        }
    }
}

/// Tagebuch-Foto: Kamera, Auswertung, dann das Blatt zum Sichern. Scheitert die Auswertung (auch weil der Dienst nicht eingerichtet ist),
/// zeigt der Kern den Grund; ein Eintrag entsteht dann nicht und keine Gratis-Auswertung ist verbraucht.
struct DiaryScan: View {
    let birth: BirthData?
    /// Vorhandenes Foto statt Kamera (Tests).
    var photos: [UIImage] = []
    var onFailure: ((ScanFailure) -> Void)?
    let onSaved: () -> Void
    let onClose: () -> Void

    var body: some View {
        ScanFlowView<DiaryReading, DiaryEntrySheet>(
            config: AppRecipe.diaryConfig(),
            presetImages: photos,
            countsAsScan: { $0.isUsable },
            rejection: { output in
                output.isUsable ? nil : ScanRejection(title: T("reject.title"), tip: output.tip.isEmpty ? T("reject.tip") : output.tip)
            },
            onFailure: onFailure,
            onClose: onClose
        ) { scan in
            DiaryEntrySheet(image: scan.image, reading: scan.output, wasSent: !scan.isDemo, birth: birth) { saved in
                if saved { onSaved() }
                scan.close()
            }
        }
    }
}

/// Beispiel-Tagebuch und ein Vergleich, nur für Bildschirmfotos: 56 abgeschlossene Tage und heute. Ersetzt, was schon da ist.
/// Die Stimmung folgt einem Muster (stand der Mond quer zur Geburts-Sonne, war der Tag schwer); den Bericht dazu rechnet die App selbst.
@MainActor
enum DemoDiary {
    static let days = 56
    /// Stimmungen der übrigen Tage und der schweren Tage.
    nonisolated static let moods = [4, 3, 4, 5, 3, 4, 4, 3, 5, 4, 3, 4, 4, 5, 3, 4, 2, 4, 5, 4, 3, 4, 4, 3, 5, 4, 4, 3]
    nonisolated static let heavyMoods = [1, 2, 1, 2, 1]

    /// Stimmung für jeden der 56 Tage; `isHeavy` = der Mond stand an diesem Tag quer.
    nonisolated static func mood(day i: Int, isHeavy: Bool, heavyBefore: Int) -> Int {
        isHeavy ? heavyMoods[heavyBefore % heavyMoods.count] : moods[(i * 5 + 3) % moods.count]
    }

    static func text(_ i: Int) -> String {
        let texts = T("demo.diary").split(separator: "|").map(String.init)
        return texts.isEmpty ? "" : texts[i % texts.count]
    }

    private static func photo(_ name: String) -> Data? {
        Bundle.main.url(forResource: name, withExtension: "jpg").flatMap { try? Data(contentsOf: $0) }
    }

    static var dinner: UIImage? { photo("demo-scan").flatMap(UIImage.init(data:)) }
    static var dinnerReading: DiaryReading {
        DiaryReading(isUsable: true, keywords: T("demo.kw.dinner").components(separatedBy: ", "), scene: "food", moodGuess: "", reflection: "",
                     needsSupport: false, tip: "")
    }

    /// Stimmungen von 14 Tagen, die mit keinem Winkel zusammenhängen (geprüft in `LookVariantTests`).
    nonisolated static let quietMoods = [4, 3, 4, 2, 4, 3, 5, 4, 1, 3, 4, 2, 3, 4]

    /// Nur für Bildschirmfotos: Tagebuch mit dem Ergebnis „Kein Zusammenhang“.
    static func seedQuiet(context: ModelContext) {
        for old in (try? context.fetch(FetchDescriptor<DiaryEntry>())) ?? [] { context.delete(old) }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: SkyClock.now)
        for (i, mood) in quietMoods.enumerated() {
            guard let day = calendar.date(byAdding: .day, value: i - quietMoods.count, to: today),
                  let date = calendar.date(bySettingHour: 20, minute: 0, second: 0, of: day) else { continue }
            context.insert(DiaryEntry(createdAt: date, mood: mood, text: "", transitKeys: []))
        }
        try? context.save()
    }

    static func seed(context: ModelContext, birth: BirthData) {
        for old in (try? context.fetch(FetchDescriptor<DiaryEntry>())) ?? [] { context.delete(old) }
        for old in (try? context.fetch(FetchDescriptor<Companion>())) ?? [] { context.delete(old) }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: SkyClock.now)
        // Sätze nach Stimmung: schwere, mittlere, helle Tage.
        let heavyTexts = [2, 6, 10, 15], middleTexts = [11, 14, 1], lightTexts = [0, 4, 7, 9, 8, 12]
        let special = [54: (text: 5, photo: "demo-katze", keywords: "demo.kw.cat"), 47: (text: 12, photo: "demo-fruehstueck", keywords: "demo.kw.breakfast"),
                       55: (text: 13, photo: "", keywords: "")]
        var heavy = 0
        for i in 0..<days {
            guard let day = calendar.date(byAdding: .day, value: i - days, to: today),
                  let date = calendar.date(bySettingHour: 20, minute: 0, second: 0, of: day) else { continue }
            let keys = DiaryStore.transitKeys(birth: birth, date: date)
            let isHeavy = keys.contains("moon.square.sun")
            let value = mood(day: i, isHeavy: isHeavy, heavyBefore: heavy)
            if isHeavy { heavy += 1 }
            let pool = value <= 2 ? heavyTexts : (value == 3 ? middleTexts : lightTexts)
            let extra = isHeavy ? nil : special[i]
            let hasPhoto = extra.map { !$0.photo.isEmpty } ?? false
            context.insert(DiaryEntry(createdAt: date, mood: value, text: text(extra?.text ?? pool[i % pool.count]),
                                      photo: hasPhoto ? extra.flatMap { photo($0.photo) } : nil,
                                      keywords: hasPhoto ? T(extra?.keywords ?? "").components(separatedBy: ", ") : [], transitKeys: keys))
        }
        context.insert(DiaryEntry(createdAt: SkyClock.now, mood: 4, text: text(3), photo: photo("demo-scan"),
                                  keywords: T("demo.kw.dinner").components(separatedBy: ", "), transitKeys: DiaryStore.transitKeys(birth: birth, date: SkyClock.now)))
        context.insert(Companion(name: "Lena", birth: .demoFriend))
        try? context.save()
    }
}

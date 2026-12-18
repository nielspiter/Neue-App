import SwiftUI
import SwiftData
import PhotoCore

/// Menüleiste: Heute · Horoskop · [Tagebuch-Foto] · Himmel · Profil (UEBERGABE.md, SOLL 11).
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "today"
    @State private var showScan = false
    @State private var showQuickEntry = false
    @State private var showBirth = false
    @State private var birth: BirthData? = BirthStore.load()
    @MainActor private static var didSeed = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "today", title: T("tab.today"), systemImage: "sun.max") {
                    TodayView(birth: birth, onDiary: { showScan = true }, onQuickEntry: { showQuickEntry = true }, onSetup: { showBirth = true })
                },
                ShellTab(id: "chart", title: T("tab.chart"), systemImage: "circle.circle") {
                    ChartScreen(birth: birth, onSetup: { showBirth = true })
                },
                ShellTab(id: "sky", title: T("tab.sky"), systemImage: "camera.viewfinder") {
                    SkyScreen(birth: birth)
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen(onEditBirth: { showBirth = true })
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            labelsAllTabs: true,
            onScan: { showScan = true }
        )
        .badgeCelebration(store: badges)
        .onAppear { seedForScreenshots() }
        .sheet(isPresented: $showBirth, onDismiss: { birth = BirthStore.load() }) {
            BirthSetupView(onDone: {
                birth = BirthStore.load()
                showBirth = false
            })
        }
        .sheet(isPresented: $showQuickEntry) {
            DiaryEntrySheet(image: nil, reading: nil, birth: birth) { showQuickEntry = false }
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
                DiaryEntrySheet(image: scan.image, reading: scan.output, birth: birth) {
                    tab = "today"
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

    /// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab chart`).
    private func seedForScreenshots() {
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab") { tab = start }
        guard defaults.bool(forKey: "seedDemo"), !Self.didSeed else { return }
        Self.didSeed = true
        if BirthStore.load() == nil { BirthStore.save(.demo); birth = .demo }
        guard ((try? context.fetchCount(FetchDescriptor<DiaryEntry>())) ?? 0) == 0, let birth else { return }
        DemoDiary.seed(context: context, birth: birth)
        let count = (try? context.fetchCount(FetchDescriptor<DiaryEntry>())) ?? 0
        Achievements.evaluate(entries: count, companions: 0, badges: badges)
        badges.justUnlocked = nil
    }
}

/// Beispiel-Tagebuch (16 Tage) für Bildschirmfotos und den ersten Eindruck im Demo-Modus.
@MainActor
enum DemoDiary {
    static func seed(context: ModelContext, birth: BirthData) {
        let natal = NatalChart(birth: birth).positions
        let texts = T("demo.diary").split(separator: "|").map(String.init)
        let moods = [4, 3, 2, 4, 5, 3, 2, 3, 4, 4, 2, 3, 5, 4, 3, 2]
        for i in 0..<16 {
            let date = Calendar.current.date(byAdding: .day, value: -16 + i, to: .now) ?? .now
            let keys = Transits.today(natal: natal, at: date, limit: 6).map(\.key)
            let text = texts.isEmpty ? "" : texts[i % texts.count]
            context.insert(DiaryEntry(createdAt: date, mood: moods[i], text: text, transitKeys: keys))
        }
        try? context.save()
    }
}

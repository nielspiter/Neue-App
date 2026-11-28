import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \SmileCheck.date, order: .reverse) private var checks: [SmileCheck]
    @State private var tab = "today"
    @State private var showScan = false
    @State private var showIntro = false
    @AppStorage("laechelcheck.introSeen") private var introSeen = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "today", title: T("tab.today"), systemImage: "sun.horizon") {
                    TodayView(onScan: startScan, onDiary: { tab = "diary" }, onProfile: { tab = "profile" })
                },
                ShellTab(id: "history", title: T("tab.history"), systemImage: "chart.line.uptrend.xyaxis") {
                    HistoryView(onScan: startScan)
                },
                ShellTab(id: "diary", title: T("tab.diary"), systemImage: "book.closed") {
                    DiaryView()
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            onScan: startScan
        )
        .badgeCelebration(store: badges)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
        }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<SmileAnalysis, ShadeResultView>(
                config: AppRecipe.scanConfig(isFollowUp: !checks.isEmpty),
                countsAsScan: { $0.isUsable },
                rejection: { analysis in
                    analysis.isUsable ? nil : ScanRejection(tip: analysis.note.isEmpty ? T("reject.tip") : analysis.note)
                },
                onClose: { showScan = false }
            ) { scan in
                ShadeResultView(scan: scan, onDone: {
                    scan.close()
                    tab = "history"
                })
            }
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            startScan()
        }
        .sheet(isPresented: $showIntro) {
            IntroSheet {
                introSeen = true
                showIntro = false
                showScan = true
            }
            .presentationDetents([.large])
        }
    }

    /// Vor dem allerersten Foto eine kurze Einweisung (Fenster, Blatt, Blitz aus), danach direkt zur Kamera.
    private func startScan() {
        if !introSeen && checks.isEmpty && !UserDefaults.standard.bool(forKey: "shotScan") {
            showIntro = true
        } else {
            showScan = true
        }
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab history`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    nonisolated static func seedAnswersIfRequested() {
        guard UserDefaults.standard.bool(forKey: "seedDemo"), OnboardingStore.load().values.isEmpty else { return }
        OnboardingStore.save(OnboardingAnswers(values: [
            "goal": "whitening", "habits": "coffee,tea", "whitening": "home_kit", "dentist": "year", "birthYear": "1992"
        ]))
    }

    static func demoAnalysis() -> SmileAnalysis? {
        guard let url = Bundle.main.url(forResource: "DemoSmile", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(SmileAnalysis.self, from: data)
    }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<SmileCheck>())) ?? 0) == 0,
              let demo = demoAnalysis() else { return }
        let calendar = Calendar.current
        func daysAgo(_ days: Int) -> Date { calendar.date(byAdding: .day, value: -days, to: .now) ?? .now }

        WhiteningPlan.method = .homeKit
        WhiteningPlan.start = daysAgo(22)
        PhotoRhythm.intervalDays = 7
        DentistPlan.lastVisit = calendar.date(byAdding: .month, value: -5, to: .now)

        // Fünf Fotos: vor der Aufhellung, dann wöchentlich. Eines ohne Blatt bei Lampenlicht (weniger vergleichbar).
        let series: [(days: Int, nearest: String, low: String, high: String, light: String, paper: Bool)] = [
            (29, "A3", "D4", "D3", "daylight", true),
            (22, "A3", "A3", "B3", "daylight", true),
            (15, "D4", "C1", "A3", "too_warm", false),
            (8, "C2", "C1", "D4", "daylight", true),
            (1, "C1", "A2", "C2", "daylight", true)
        ]
        for (index, item) in series.enumerated() {
            var analysis = demo
            analysis.shade.nearest = item.nearest
            analysis.shade.lighterBound = item.low
            analysis.shade.darkerBound = item.high
            analysis.photo.lighting = item.light
            analysis.photo.whiteReference = item.paper ? "paper_visible" : "none"
            let photo = DemoArt.smile(stage: ShadeScale.stage(of: item.nearest), paper: item.paper, seed: index)
            context.insert(SmileCheck(analysis: analysis, photo: photo, date: daysAgo(item.days),
                                      whitening: item.days > 22 ? .none : .homeKit))
        }

        // Tagebuch der letzten Woche.
        let diary: [(Int, StainKind)] = [(0, .coffee), (0, .coffee), (1, .coffee), (1, .tea), (2, .coffee), (2, .redWine),
                                         (3, .coffee), (4, .tea), (4, .coffee), (5, .coffee), (6, .cola)]
        for (days, kind) in diary {
            context.insert(StainEntry(kind: kind, date: calendar.date(byAdding: .hour, value: -days * 24 - 2, to: .now) ?? .now))
        }
        for days in 1...9 {
            for slot in BrushLog.Slot.allCases { BrushLog.toggle(slot, on: daysAgo(days)) }
        }
        BrushLog.toggle(.morning, on: .now)

        try? context.save()
        let checks = (try? context.fetch(FetchDescriptor<SmileCheck>())) ?? []
        let entries = (try? context.fetch(FetchDescriptor<StainEntry>())) ?? []
        Achievements.evaluate(checks: checks, diary: entries, badges: badges)
        badges.justUnlocked = nil
    }
}

/// Gezeichnete Beispielbilder (Lächeln mit weißem Blatt), damit keine echten Gesichter in Bildschirmfotos landen.
enum DemoArt {
    static func smile(stage: Int, paper: Bool, seed: Int) -> Data? {
        let size = CGSize(width: 600, height: 600)
        let image = UIGraphicsImageRenderer(size: size).image { ctx in
            let cg = ctx.cgContext
            // Hintergrund und Gesicht
            UIColor(red: 0.86, green: 0.89, blue: 0.92, alpha: 1).setFill()
            cg.fill(CGRect(origin: .zero, size: size))
            let skin = [UIColor(red: 0.93, green: 0.76, blue: 0.64, alpha: 1),
                        UIColor(red: 0.78, green: 0.58, blue: 0.44, alpha: 1),
                        UIColor(red: 0.55, green: 0.38, blue: 0.27, alpha: 1)][seed % 3]
            skin.setFill()
            cg.fillEllipse(in: CGRect(x: 90, y: 40, width: 420, height: 560))
            if paper {
                UIColor.white.setFill()
                cg.fill(CGRect(x: 470, y: 300, width: 130, height: 180))
            }
            // Lippen
            UIColor(red: 0.72, green: 0.33, blue: 0.36, alpha: 1).setFill()
            let lips = UIBezierPath()
            lips.move(to: CGPoint(x: 170, y: 380))
            lips.addQuadCurve(to: CGPoint(x: 430, y: 380), controlPoint: CGPoint(x: 300, y: 340))
            lips.addQuadCurve(to: CGPoint(x: 170, y: 380), controlPoint: CGPoint(x: 300, y: 520))
            lips.fill()
            // Zähne in der Farbe der Stufe
            let c = ShadeScale.color(of: stage)
            UIColor(red: c.red, green: c.green, blue: c.blue, alpha: 1).setFill()
            let teeth = UIBezierPath()
            teeth.move(to: CGPoint(x: 195, y: 384))
            teeth.addQuadCurve(to: CGPoint(x: 405, y: 384), controlPoint: CGPoint(x: 300, y: 362))
            teeth.addQuadCurve(to: CGPoint(x: 195, y: 384), controlPoint: CGPoint(x: 300, y: 470))
            teeth.fill()
            UIColor(white: 0.55, alpha: 0.35).setStroke()
            for x in stride(from: 230.0, through: 370.0, by: 35.0) {
                cg.stroke(CGRect(x: x, y: 372, width: 0.8, height: 50))
            }
        }
        return image.jpegData(compressionQuality: 0.8)
    }
}

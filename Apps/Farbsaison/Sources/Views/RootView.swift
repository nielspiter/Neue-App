import SwiftUI
import SwiftData
import PhotoCore

/// Menü mit genau dem, was die App ausmacht: Typ, Palette, Tücher-Probe, Verlauf der Selfies, Profil.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "type"
    @State private var showScan = false
    @State private var showLightCheck = false
    @State private var scanAfterLightCheck = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "type", title: T("tab.type"), systemImage: "paintpalette") {
                    TypeView(onScan: startScan, onShowDrape: { tab = "drape" }, onShowPalette: { tab = "palette" })
                },
                ShellTab(id: "palette", title: T("tab.palette"), systemImage: "swatchpalette") {
                    PaletteView(onScan: startScan)
                },
                ShellTab(id: "drape", title: T("tab.drape"), systemImage: "person.crop.square") {
                    DrapeScreen(onScan: startScan)
                },
                ShellTab(id: "history", title: T("tab.history"), systemImage: "clock.arrow.circlepath") {
                    HistoryView(onScan: startScan)
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen(onScan: startScan)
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
        .sheet(isPresented: $showLightCheck, onDismiss: {
            // Kamera erst öffnen, wenn das Blatt ganz zu ist.
            if scanAfterLightCheck { scanAfterLightCheck = false; showScan = true }
        }) {
            LightCheckSheet {
                scanAfterLightCheck = true
                showLightCheck = false
            }
            .presentationDetents([.large])
        }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<ColorAnalysis, ReadingResultView>(
                config: AppRecipe.faceScan(answers: OnboardingStore.load()),
                countsAsScan: { $0.isUsable },
                onClose: { showScan = false }
            ) { scan in
                ReadingResultView(
                    image: scan.image, analysis: scan.output, isDemo: scan.isDemo,
                    onRetake: scan.retake,
                    onDone: { next in
                        scan.close()
                        if let next { tab = next }
                    }
                )
            }
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
    }

    /// Vor jedem Selfie zuerst der Licht-Check.
    private func startScan() { showLightCheck = true }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab history`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<TypeReading>())) ?? 0) == 0,
              let url = Bundle.main.url(forResource: "DemoColor", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let demo = try? JSONDecoder().decode(ColorAnalysis.self, from: data) else { return }
        // Ein Selfie bestätigt den Typ, eines bei Kunstlicht wich ab und wurde festgehalten.
        // Das Demo-Ergebnis ist dann das zweite bestätigende Selfie: überall „Sicherheit: mittel“.
        let samples: [(String, String, Int)] = [
            ("soft_summer", "good", 6),
            ("soft_autumn", "ok", 2)
        ]
        var previous: SeasonType?
        for (index, sample) in samples.enumerated() {
            var analysis = demo
            analysis.subtype = sample.0
            analysis.lighting = sample.1
            let reading = TypeReading(analysis: analysis, photoHash: "seed-\(index)")
            reading.date = Calendar.current.date(byAdding: .day, value: -sample.2, to: .now) ?? .now
            if let locked = ColorInsights.lockedChoice(previous: previous, detected: reading.detected) {
                reading.chosenRaw = locked.rawValue
            }
            previous = reading.type
            if index == 0 { reading.photo = demoPortrait().jpegData(compressionQuality: 0.85) }
            context.insert(reading)
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
    }

    /// Gezeichnetes Platzhalter-Porträt (kein echtes Gesicht) für das Bildschirmfoto der Tücher-Probe.
    static func demoPortrait() -> UIImage {
        let size = CGSize(width: 600, height: 800)
        return UIGraphicsImageRenderer(size: size).image { ctx in
            UIColor(red: 0.90, green: 0.90, blue: 0.88, alpha: 1).setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            UIColor(red: 0.62, green: 0.55, blue: 0.47, alpha: 1).setFill()
            ctx.cgContext.fillEllipse(in: CGRect(x: 130, y: 90, width: 340, height: 420))
            ctx.cgContext.fill(CGRect(x: 130, y: 300, width: 340, height: 300))
            UIColor(red: 0.93, green: 0.80, blue: 0.74, alpha: 1).setFill()
            ctx.cgContext.fill(CGRect(x: 250, y: 470, width: 100, height: 140))
            ctx.cgContext.fillEllipse(in: CGRect(x: 175, y: 160, width: 250, height: 330))
            UIColor(red: 0.42, green: 0.48, blue: 0.47, alpha: 1).setFill()
            ctx.cgContext.fillEllipse(in: CGRect(x: 230, y: 290, width: 30, height: 20))
            ctx.cgContext.fillEllipse(in: CGRect(x: 340, y: 290, width: 30, height: 20))
            UIColor(red: 0.78, green: 0.55, blue: 0.56, alpha: 1).setFill()
            ctx.cgContext.fillEllipse(in: CGRect(x: 265, y: 405, width: 70, height: 22))
        }
    }
}

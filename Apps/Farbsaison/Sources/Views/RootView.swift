import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \TypeReading.date, order: .reverse) private var readings: [TypeReading]
    @State private var tab = "palette"
    @State private var scanMode: ScanMode?
    @State private var showLightCheck = false
    @State private var faceAfterLightCheck = false

    private var currentType: SeasonType? { readings.first?.type }

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "palette", title: T("tab.palette"), systemImage: "swatchpalette") {
                    PaletteView(onFaceScan: startFaceScan, onGarmentScan: { scanMode = .garment }, onShowLook: { tab = "look" })
                },
                ShellTab(id: "checks", title: T("tab.checks"), systemImage: "tshirt") {
                    ChecksView(onScan: startMainScan)
                },
                ShellTab(id: "look", title: T("tab.look"), systemImage: "paintbrush.pointed") {
                    LookView(onFaceScan: startFaceScan)
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: currentType == nil ? T("scan.button.face") : T("scan.button.garment"),
            onScan: startMainScan
        )
        .badgeCelebration(store: badges)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
        }
        .sheet(isPresented: $showLightCheck, onDismiss: {
            // Kamera erst öffnen, wenn das Blatt ganz zu ist.
            if faceAfterLightCheck { faceAfterLightCheck = false; scanMode = .face }
        }) {
            LightCheckSheet {
                faceAfterLightCheck = true
                showLightCheck = false
            }
            .presentationDetents([.large])
        }
        .fullScreenCover(item: $scanMode) { mode in
            scanFlow(mode)
        }
        .reviewPrompt(core: core, isBusy: scanMode != nil)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            scanMode = ScreenshotSupport.shotMode ?? (currentType == nil ? .face : .garment)
        }
    }

    /// Mittelknopf: ohne Farbtyp erst das Selfie (mit Licht-Check), danach Kleidung prüfen.
    private func startMainScan() {
        if currentType == nil { startFaceScan() } else { scanMode = .garment }
    }

    private func startFaceScan() { showLightCheck = true }

    @ViewBuilder
    private func scanFlow(_ mode: ScanMode) -> some View {
        let type = currentType ?? .softSummer
        ScanFlowView<ColorAnalysis, ResultRouter>(
            config: mode == .face ? AppRecipe.faceScan(answers: OnboardingStore.load()) : AppRecipe.garmentScan(type: type),
            countsAsScan: { mode == .face ? $0.cleaned.isUsableFace : $0.cleaned.isUsableGarment },
            onClose: { scanMode = nil }
        ) { scan in
            ResultRouter(
                mode: mode, scan: scan, type: type,
                onFinished: { next in
                    scan.close()
                    if let next { tab = next }
                }
            )
        }
    }
}

/// Zeigt je nach Analyse-Art die passende Ergebnis-Ansicht.
struct ResultRouter: View {
    let mode: ScanMode
    let scan: ScanResult<ColorAnalysis>
    let type: SeasonType
    /// Schließen, optional mit Reiter, der danach offen sein soll.
    let onFinished: (String?) -> Void

    var body: some View {
        switch mode {
        case .face:
            ReadingResultView(image: scan.image, analysis: scan.output.cleaned, isDemo: scan.isDemo,
                              onRetake: scan.retake, onDone: { onFinished("palette") })
        case .garment:
            GarmentResultView(image: scan.image, analysis: scan.output.cleaned, type: type, isDemo: scan.isDemo,
                              onRetake: scan.retake, onDone: { onFinished("checks") })
        }
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab checks -shotMode garment`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
    static var shotMode: ScanMode? { UserDefaults.standard.string(forKey: "shotMode").flatMap(ScanMode.init(rawValue:)) }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<TypeReading>())) ?? 0) == 0,
              let url = Bundle.main.url(forResource: "DemoColor", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let demo = try? JSONDecoder().decode(ColorAnalysis.self, from: data).cleaned else { return }
        let reading = TypeReading(analysis: demo)
        reading.date = Calendar.current.date(byAdding: .day, value: -6, to: .now) ?? .now
        context.insert(reading)
        // Erfundene Beispiel-Teile: Name, Farbe, Urteil, Wert, Entscheidung, Tage zurück.
        let samples: [(String, String, String, Int, Decision, Int)] = [
            (T("seed.1"), "#8C9DAD", "great", 92, .buy, 0),
            (T("seed.2"), "#CC5500", "avoid", 18, .skip, 1),
            (T("seed.3"), "#B5838D", "great", 88, .owned, 2),
            (T("seed.4"), "#000000", "careful", 46, .owned, 3),
            (T("seed.5"), "#9AA59A", "good", 76, .open, 4),
            (T("seed.6"), "#FFD700", "avoid", 12, .skip, 5)
        ]
        for sample in samples {
            var analysis = demo
            analysis.kind = "garment"
            analysis.garment.item = sample.0
            analysis.garment.colors = [Swatch(name: ColorMath.word(ColorMath.parseHex(sample.1) ?? 0), hex: sample.1)]
            analysis.garment.verdict = sample.2
            analysis.garment.score = sample.3
            let check = GarmentCheck(analysis: analysis, type: reading.type, photo: nil)
            check.decisionRaw = sample.4.rawValue
            check.date = Calendar.current.date(byAdding: .day, value: -sample.5, to: .now) ?? .now
            context.insert(check)
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
    }
}

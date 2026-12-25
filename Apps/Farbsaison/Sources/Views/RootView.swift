import SwiftUI
import SwiftData
import PhotoCore

enum SeasonTab: String, CaseIterable, Identifiable {
    case type, palette, drape, profile
    var id: String { rawValue }
    var title: String { T("tab.\(rawValue)") }
}

/// Einstieg: Begrüßung → Fragebogen → erste Richtung → App. Die Bezahlseite kommt nie von selbst, nur vor einem
/// weiteren Selfie nach den Gratis-Auswertungen oder wenn man sie selbst öffnet.
struct SeasonRoot: View {
    /// Dieselbe Stufe wie im Kern: 0 Fragebogen, 1 Plan, 2 fertig.
    static let stageKey = "core.stage"
    static let welcomedKey = "farbsaison.welcomed"

    @Environment(CoreServices.self) private var core
    @AppStorage(SeasonRoot.stageKey) private var stage = 0
    @AppStorage(SeasonRoot.welcomedKey) private var welcomed = false
    @AppStorage(SeasonLanguage.key) private var language = ""
    @State private var answers = OnboardingStore.load()
    @State private var tab: SeasonTab = .type

    private var showsWelcome: Bool { !welcomed && UserDefaults.standard.integer(forKey: "shotQuestion") == 0 }

    var body: some View {
        @Bindable var core = core
        Group {
            switch stage {
            case 2:
                RootView(tab: $tab)
            case 1:
                PlanView(answers: answers) { withAnimation { stage = 2 } }
            default:
                if showsWelcome {
                    WelcomeView { withAnimation { welcomed = true } }
                } else {
                    OnboardingFlow(questions: AppRecipe.questions, minimumAge: core.config.minimumAge,
                                   initial: answers, finishTitle: T("q.finish")) { result in
                        answers = result
                        OnboardingStore.save(result)
                        withAnimation { stage = 1 }
                    }
                }
            }
        }
        .id(language)
        .transition(.opacity)
        .tint(Ink.text)
        .environment(\.theme, core.config.theme)
        .environment(\.locale, SeasonLanguage.locale)
        .onChange(of: stage) { _, new in
            // „Begrüßung neu starten“ und „Alle Daten löschen“ beginnen wieder ganz vorn.
            if new == 0 {
                answers = OnboardingStore.load()
                welcomed = false
                tab = .type
            }
        }
        .fullScreenCover(isPresented: $core.isPaywallPresented) {
            SeasonPaywall { core.isPaywallPresented = false }
                .environment(core)
                .environment(\.locale, SeasonLanguage.locale)
                .tint(Ink.text)
        }
    }
}

/// Begrüßung: der Fächer, eine Frage, ein Satz, ein Knopf.
struct WelcomeView: View {
    let onStart: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                CoverFan(colors: SeasonType.overview)
                Text(T("intro.title")).heroText(44)
                Text(T("intro.sub")).bodyText(Ink.quiet)
            }
            .padding(.horizontal, Ink.margin)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .clockGuard()
        .inkGround()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 10) {
                Button(T("intro.start"), action: onStart).buttonStyle(InkButtonStyle())
                Text(T("intro.free")).quietText(14).multilineTextAlignment(.center)
            }
            .padding(.horizontal, Ink.margin)
            .padding(.vertical, 12)
            .background(Ink.ground.ignoresSafeArea())
        }
    }
}

/// Hauptbereich mit vier Textreitern; Kamera nur über Knöpfe im Inhalt.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \TypeReading.date, order: .reverse) private var readings: [TypeReading]
    @Binding var tab: SeasonTab
    @State private var showScan = false
    @State private var showLightCheck = false
    @State private var scanAfterLightCheck = false
    @State private var showCheck = false
    @State private var showTest = false
    @State private var paywallAfterScan = false

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                switch tab {
                case .type: TypeView(onScan: startScan, onCheck: { showCheck = true }, onTest: { showTest = true }, onShow: { tab = $0 })
                case .palette: PaletteView(onScan: startScan, onCheck: { showCheck = true }, onTest: { showTest = true })
                case .drape: DrapeScreen(onScan: startScan, onTest: { showTest = true })
                case .profile: ProfileScreen(onScan: startScan)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            TextTabBar(selection: $tab, marker: readings.first?.type.marker)
        }
        .inkGround()
        .ignoresSafeArea(.keyboard)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            if ScreenshotSupport.opensCheck { showCheck = true }
            if ScreenshotSupport.opensLightCheck { showLightCheck = true }
            if ScreenshotSupport.opensTest { showTest = true }
        }
        .sheet(isPresented: $showLightCheck, onDismiss: {
            // Kamera erst öffnen, wenn das Blatt ganz zu ist.
            if scanAfterLightCheck { scanAfterLightCheck = false; showScan = true }
        }) {
            LightCheckSheet {
                scanAfterLightCheck = true
                showLightCheck = false
            }
        }
        .sheet(isPresented: $showCheck) {
            if let type = readings.first?.type { ColorCheckView(type: type) }
        }
        .fullScreenCover(isPresented: $showTest) {
            DrapeTestView(currentType: readings.first?.type, photoData: readings.lazy.compactMap(\.photo).first,
                          onAdopt: adopt, onFinish: keepPhoto)
                .environment(\.locale, SeasonLanguage.locale)
                .tint(Ink.text)
        }
        .fullScreenCover(isPresented: $showScan, onDismiss: {
            if paywallAfterScan { paywallAfterScan = false; core.isPaywallPresented = true }
        }) {
            scanFlow
        }
        .reviewPrompt(core: core, isBusy: showScan || showTest)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
    }

    private var scanFlow: some View {
        ScanFlowView<ColorAnalysis, ReadingResultView>(
            config: AppRecipe.faceScan(),
            countsAsScan: { $0.isUsable },
            onClose: { showScan = false }
        ) { scan in
            ReadingResultView(
                image: scan.image, analysis: scan.output, isDemo: scan.isDemo,
                canReanalyse: scan.canReanalyze,
                onReanalyse: { scan.reanalyze([:]) },
                onRetake: {
                    if core.gate.canScan {
                        scan.retake()
                    } else {
                        paywallAfterScan = true
                        scan.close()
                    }
                },
                onDone: { next in
                    scan.close()
                    if let next { tab = next }
                }
            )
        }
    }

    /// Im Tücher-Test selbst bestimmter Typ: gilt ab jetzt, der bisherige Verlauf bleibt.
    private func adopt(_ type: SeasonType, photo: UIImage?) {
        let new = TypeReading(manual: type)
        context.insert(new)
        if let photo {
            DrapePhoto.store(photo, readings: [new] + readings, context: context)
        } else {
            try? context.save()
        }
        Achievements.evaluate(context: context, badges: badges)
        tab = .type
    }

    /// Ein im Test gemachtes Foto wird das Tücher-Foto, sobald es einen Farbtyp gibt.
    private func keepPhoto(_ photo: UIImage?) {
        guard let photo, !readings.isEmpty else { return }
        DrapePhoto.store(photo, readings: readings, context: context)
    }

    /// Vor jedem Selfie der Licht-Check; sind die Gratis-Auswertungen verbraucht, vorher die Bezahlseite.
    private func startScan() {
        if core.gate.canScan { showLightCheck = true } else { core.isPaywallPresented = true }
    }
}

extension SeasonType {
    /// Erste Palettenfarbe, die als Strich auf hellem und dunklem Grund gut zu sehen ist.
    var marker: NamedColor {
        palette.first { (0.25...0.72).contains(ColorMath.luminance($0.hex)) } ?? palette[0]
    }
}

/// Menüleiste nur aus Wörtern; der offene Reiter trägt einen Strich in einer Farbe der eigenen Palette.
struct TextTabBar: View {
    @Binding var selection: SeasonTab
    let marker: NamedColor?

    var body: some View {
        HStack(spacing: 0) {
            ForEach(SeasonTab.allCases) { tab in
                let isOn = tab == selection
                Button {
                    if !isOn { Haptics.tick() }
                    selection = tab
                } label: {
                    Text(tab.title)
                        .font(Face.fixed(16, isOn ? .semibold : .regular))
                        .foregroundStyle(isOn ? Ink.text : Ink.quiet)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .overlay(alignment: .top) {
                            if isOn {
                                Rectangle().fill(marker.map { Color(hex: $0.hex) } ?? Ink.text).frame(width: 34, height: 4)
                            }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? [.isSelected] : [])
                .accessibilityShowsLargeContentViewer { Text(tab.title) }
            }
        }
        .padding(.horizontal, 8)
        .background(Ink.ground.ignoresSafeArea())
        .overlay(alignment: .top) { Rectangle().fill(Ink.line).frame(height: 0.5) }
    }
}

/// Nur für automatische Bildschirmfotos in der CI (z. B. `-seedDemo YES -startTab palette`).
@MainActor
enum ScreenshotSupport {
    static var startTab: SeasonTab? { UserDefaults.standard.string(forKey: "startTab").flatMap { SeasonTab(rawValue: $0) } }
    static var opensCheck: Bool { UserDefaults.standard.string(forKey: "shotCheck") != nil }
    static var opensLightCheck: Bool { UserDefaults.standard.bool(forKey: "shotLight") }
    static var opensTest: Bool { UserDefaults.standard.string(forKey: "shotTest") != nil }
    static var isShot: Bool { UserDefaults.standard.string(forKey: "shotStage") != nil }

    /// Für das Bildschirmfoto der Kleidungsprüfung: mitgeliefertes, gemeinfreies Foto eines grünen Pullovers.
    static var checkPhoto: UIImage? {
        guard UserDefaults.standard.string(forKey: "shotCheck") == "photo",
              let url = Bundle.main.url(forResource: "beispiel-pullover", withExtension: "jpg") else { return nil }
        return UIImage(contentsOfFile: url.path)
    }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        guard UserDefaults.standard.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<TypeReading>())) ?? 0) == 0 else { return }
        // Ein Selfie bestätigt den Typ, eines bei Kunstlicht wich ab und wurde festgehalten.
        // Das Beispiel-Ergebnis ist dann das zweite bestätigende Selfie: überall „Sicherheit mittel“.
        let samples: [(String, String, Int)] = [("soft_summer", "good", 6), ("soft_autumn", "ok", 2)]
        var previous: SeasonType?
        for (index, sample) in samples.enumerated() {
            var analysis = ColorAnalysis.example
            analysis.subtype = sample.0
            analysis.lighting = sample.1
            if sample.0 == "soft_autumn" { analysis.runnerUp = "soft_summer" }
            let reading = TypeReading(analysis: analysis, photoHash: "seed-\(index)", imageHash: "seed-\(index)")
            reading.date = Calendar.current.date(byAdding: .day, value: -sample.2, to: .now) ?? .now
            if let locked = ColorInsights.lockedChoice(previous: previous, detected: reading.detected) {
                reading.chosenRaw = locked.rawValue
            }
            previous = reading.type
            context.insert(reading)
        }
        for (index, color) in [UInt32(0x6E87A5), 0x9FB0A0, 0xD97B1E].enumerated() {
            let item = CheckedItem(color: color, thumbnail: nil)
            item.date = Calendar.current.date(byAdding: .day, value: -index, to: .now) ?? .now
            context.insert(item)
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
    }
}

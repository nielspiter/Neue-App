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

    private var ownPaywall: PaywallPageBuilder {
        { onClose in AnyView(SeasonPaywall(onClose: onClose).environment(\.locale, SeasonLanguage.locale).tint(Ink.text)) }
    }

    var body: some View {
        @Bindable var core = core
        Group {
            switch stage {
            case 2:
                RootView(tab: $tab)
            case 1:
                PlanView(answers: answers) {
                    // Der Knopf führt gleich zum ersten Selfie: `RootView` prüft Dienst und Licht wie bei jedem Selfie-Knopf.
                    core.wantsImmediateScan = true
                    withAnimation { stage = 2 }
                }
            default:
                if showsWelcome {
                    WelcomeView { withAnimation { welcomed = true } }
                } else {
                    SeasonQuestions(initial: answers) { result in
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
        // Auch vor einem Selfie ohne freie Auswertung zeigt der Kern die Bezahlseite der App.
        .environment(\.paywallPage, ownPaywall)
        .onChange(of: stage) { _, new in
            // „Begrüßung neu starten“ und „Alle Daten löschen“ beginnen wieder ganz vorn.
            if new == 0 {
                answers = OnboardingStore.load()
                welcomed = false
                UserDefaults.standard.removeObject(forKey: SeasonQuestions.indexKey)
                LightHint.showAgain()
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

/// Begrüßung: vier Menschen mit Tuch, darunter die zwölf Farbtypen als Streifen in vier Jahreszeiten, eine Frage, ein Satz, ein Knopf.
struct WelcomeView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let onStart: () -> Void

    var body: some View {
        GeometryReader { proxy in
            if typeSize.isAccessibilitySize { largePage } else { page(rail: min(404, max(150, proxy.size.height - 400))) }
        }
        .inkGround()
    }

    /// Größte Schrift: Gesichter und Streifen sind so kurz, dass der Hinweis auf Beispielbilder und die Frage ganz über dem Knopf stehen,
    /// aber lang genug für den Namen auf dem kürzesten Streifen. Darunter rollt der Rest.
    private var largePage: some View {
        VStack(spacing: 0) {
            WholeBlocksScroll {
                VStack(spacing: 0) {
                    SampleFaces(height: 110)
                    SeasonRails(height: 150)
                }
                Text(T("intro.examples")).quietText(13).dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    .padding(.horizontal, Ink.margin).padding(.top, 8)
                Text(T("intro.title")).heroText()
                    .padding(.horizontal, Ink.margin).padding(.top, 10)
                Text(T("intro.sub")).bodyText(Ink.quiet).dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .padding(.horizontal, Ink.margin).padding(.top, 12)
                Text(T("intro.free")).quietText().dynamicTypeSize(...DynamicTypeSize.accessibility3)
                    .padding(.horizontal, Ink.margin).padding(.top, 14).padding(.bottom, 16)
            }
            Button(T("intro.start"), action: onStart).buttonStyle(InkButtonStyle())
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                .padding(.horizontal, Ink.margin)
                .padding(.top, 10)
                .padding(.bottom, 8)
        }
        .clockGuard()
    }

    private func page(rail: CGFloat) -> some View {
        // Wird es eng, bleiben nur die Streifen: Der Hinweis auf Beispielbilder soll immer mit im Bild stehen.
        let faces: CGFloat = rail >= 240 ? min(170, rail * 0.42) : 0
        return ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                VStack(spacing: 0) {
                    if faces > 0 { SampleFaces(height: faces) }
                    SeasonRails(height: rail - faces)
                }
                .edgeToEdge()
                Text(T("intro.title")).heroText().padding(.top, 22)
                Text(T("intro.sub")).bodyText(Ink.quiet)
                if faces > 0 { Text(T("intro.examples")).quietText(13) }
            }
            .padding(.horizontal, Ink.margin)
            .padding(.bottom, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .clockGuard()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 12) {
                Button(T("intro.start"), action: onStart).buttonStyle(InkButtonStyle())
                Text(T("intro.free")).quietText().multilineTextAlignment(.center)
            }
            .padding(.horizontal, Ink.margin)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .frame(maxWidth: .infinity)
            .background(Ink.ground.ignoresSafeArea())
            .overlay(alignment: .top) { SoftEdge() }
        }
    }
}

/// Hauptbereich mit vier Reitern; Kamera nur über Knöpfe im Inhalt.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query(sort: \TypeReading.date, order: .reverse) private var readings: [TypeReading]
    @Binding var tab: SeasonTab
    @State private var showScan = false
    @State private var showLightCheck = false
    @State private var scanAfterLightCheck = false
    /// Das nächste Selfie zeigt jemand anderen: nur ansehen, nichts speichern.
    @State private var isForOther = false
    @State private var showCheck = false
    @State private var showTest = false
    @State private var paywallAfterScan = false
    @State private var showsNoService = false
    @State private var saveFailed = false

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
            LightCheckSheet { forOther in
                isForOther = forOther
                LightHint.markSeen()
                scanAfterLightCheck = true
                showLightCheck = false
            }
        }
        .fullScreenCover(isPresented: $showCheck) {
            if let type = readings.first?.type {
                ColorCheckView(type: type)
                    .environment(\.locale, SeasonLanguage.locale)
                    .tint(Ink.text)
            }
        }
        .fullScreenCover(isPresented: $showTest) {
            DrapeTestView(currentType: readings.first?.type, photoData: readings.lazy.compactMap(\.photo).first ?? SelfieMemory.shared.data,
                          onAdopt: adopt, onFinish: keepPhoto)
                .environment(\.locale, SeasonLanguage.locale)
                .tint(Ink.text)
        }
        .fullScreenCover(isPresented: $showScan, onDismiss: {
            if paywallAfterScan { paywallAfterScan = false; core.isPaywallPresented = true }
        }) {
            scanFlow
        }
        .alert(T("service.title"), isPresented: $showsNoService) {
            Button(T("common.close"), role: .cancel) {}
        } message: { Text(T("service.text")) }
        .saveFailedAlert($saveFailed)
        .reviewPrompt(core: core, isBusy: showScan || showTest)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            // Bildschirmfotos (`-shotScan`, `-shotCameraPreview`) öffnen den Ablauf ohne Licht-Blatt.
            if ScreenshotSupport.isShot {
                isForOther = false
                showScan = true
            } else {
                startScan()
            }
        }
    }

    private var scanFlow: some View {
        ScanFlowView<ColorAnalysis, ReadingResultView>(
            config: AppRecipe.faceScan(forOther: isForOther) { isForOther.toggle() },
            countsAsScan: { LightHint.counts($0) },
            onClose: { showScan = false }
        ) { scan in
            ReadingResultView(
                image: scan.image, analysis: scan.output, isDemo: scan.isDemo,
                isForOther: isForOther, canReanalyse: scan.canReanalyze,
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
        let isKept = photo.map { DrapePhoto.store($0, readings: [new] + readings, context: context) } ?? context.keep()
        guard isKept else {
            afterClosing { saveFailed = true }
            return
        }
        Achievements.evaluate(context: context, badges: badges)
        tab = .type
    }

    /// Ein im Test gemachtes Foto wird das Tücher-Foto, sobald es einen Farbtyp gibt.
    private func keepPhoto(_ photo: UIImage?) {
        guard let photo, !readings.isEmpty else { return }
        if !DrapePhoto.store(photo, readings: readings, context: context) { afterClosing { saveFailed = true } }
    }

    /// Vor dem ersten Selfie und nach einem abgelehnten Foto der Licht-Check, sonst direkt die Kamera;
    /// sind die Gratis-Auswertungen verbraucht, vorher die Bezahlseite.
    private func startScan() {
        // Ohne eingerichteten Dienst weder Kamera noch Bezahlseite.
        guard core.config.proxy.isConfigured else {
            showsNoService = true
            return
        }
        guard core.gate.canScan else {
            core.isPaywallPresented = true
            return
        }
        if LightHint.isDue() {
            showLightCheck = true
        } else {
            isForOther = false
            showScan = true
        }
    }
}

extension SeasonType {
    /// Erste Palettenfarbe, die als Strich auf hellem und dunklem Grund gut zu sehen ist.
    var marker: NamedColor {
        palette.first { (0.25...0.72).contains(ColorMath.luminance($0.hex)) } ?? palette[0]
    }
}

extension SeasonTab {
    /// Zeichen über dem Wort; „Typ“ trägt die Streifen der App (`RailGlyph`).
    var symbol: String? {
        switch self {
        case .type: return nil
        case .palette: return "paintpalette"
        case .drape: return "person.bust"
        case .profile: return "person.crop.circle"
        }
    }
}

/// Vier hängende Streifen, einer länger: Zeichen des Reiters „Typ“.
struct RailGlyph: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        for index in 0..<4 {
            let x = rect.minX + rect.width * (0.125 + 0.25 * CGFloat(index))
            path.move(to: CGPoint(x: x, y: rect.minY))
            path.addLine(to: CGPoint(x: x, y: index == 1 ? rect.maxY : rect.minY + rect.height * 0.66))
        }
        return path
    }
}

/// Menüleiste: Zeichen und Wort; am offenen Reiter hängt ein Streifenende in einer Farbe der eigenen Palette.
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
                    label(tab, isOn: isOn)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(isOn ? [.isSelected] : [])
                .accessibilityShowsLargeContentViewer { Text(tab.title) }
            }
        }
        .padding(.horizontal, 8)
        .background(Ink.ground.ignoresSafeArea())
        .overlay(alignment: .top) { Rectangle().fill(Ink.line).frame(height: 0.5) }
    }

    private func label(_ tab: SeasonTab, isOn: Bool) -> some View {
        VStack(spacing: 2) {
            glyph(tab, isOn: isOn).frame(width: 26, height: 24)
            Text(tab.title)
                .font(Face.fixed(13, isOn ? .semibold : .regular))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .foregroundStyle(isOn ? Ink.text : Ink.quiet)
        .padding(.top, 11)
        .frame(maxWidth: .infinity, minHeight: 54, alignment: .top)
        .overlay(alignment: .top) {
            if isOn { SwatchFace(color: marker?.hex ?? 0x6F86A6, teeth: 6, isWoven: false).frame(width: 34, height: 9) }
        }
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private func glyph(_ tab: SeasonTab, isOn: Bool) -> some View {
        if let symbol = tab.symbol {
            Image(systemName: symbol).font(.system(size: 19, weight: isOn ? .semibold : .regular))
        } else {
            RailGlyph()
                .stroke(style: StrokeStyle(lineWidth: isOn ? 2.2 : 1.6, lineCap: .round, lineJoin: .round))
                .frame(width: 18, height: 18)
        }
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

    /// Beispiel-Ergebnis nur für automatische Bildschirmfotos des Ergebnisses. Sonst `nil`: Ohne eingerichteten Dienst sagt die
    /// App das, statt das Beispiel als eigenen Farbtyp auszugeben; gespeichert und gezählt wird dann nichts.
    static var scanResult: Data? {
        let defaults = UserDefaults.standard
        guard isShot, defaults.bool(forKey: "shotScan"), !defaults.bool(forKey: "shotNoService") else { return nil }
        return try? JSONEncoder().encode(defaults.bool(forKey: "shotDiffers") ? ColorAnalysis.differingExample : .example)
    }

    /// Anprobe mit zwei Farben am eigenen Foto (`-shotCompare YES`).
    static var comparesCloths: Bool { isShot && UserDefaults.standard.bool(forKey: "shotCompare") }

    /// Für das Bildschirmfoto der Kleidungsprüfung: mitgeliefertes, gemeinfreies Foto eines Strickpullovers (QUELLEN.md).
    static var checkPhoto: UIImage? {
        guard UserDefaults.standard.string(forKey: "shotCheck") == "photo" else { return nil }
        return picture("beispiel-pruefen")
    }

    /// Gemessene Stelle auf `checkPhoto`.
    static let checkSpot = CGPoint(x: 0.5, y: 0.72)

    private static func picture(_ name: String) -> UIImage? {
        Bundle.main.url(forResource: name, withExtension: "jpg").flatMap { UIImage(contentsOfFile: $0.path) }
    }

    private static var didSeed = false

    /// Beispieldaten ersetzen alles, was von einem früheren Bildschirmfoto noch da ist.
    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        guard UserDefaults.standard.bool(forKey: "seedDemo"), isShot, !didSeed else { return }
        didSeed = true
        ((try? context.fetch(FetchDescriptor<TypeReading>())) ?? []).forEach { context.delete($0) }
        ((try? context.fetch(FetchDescriptor<CheckedItem>())) ?? []).forEach { context.delete($0) }
        SelfHints(hair: .darkBrown, dyed: .natural).store()
        seedReadings(context)
        // `-shotNoItems YES`: noch kein Teil gemerkt.
        if !UserDefaults.standard.bool(forKey: "shotNoItems") { seedItems(context) }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
    }

    private static func day(_ back: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: -back, to: .now) ?? .now
    }

    /// Zwei Tage bestätigen den Typ, einer dazwischen wich ab und änderte nichts: überall „An 2 Tagen bestätigt“.
    private static func seedReadings(_ context: ModelContext) {
        var samples: [(type: String, light: String, back: Int)] = [("soft_autumn", "good", 6), ("soft_summer", "ok", 2), ("soft_autumn", "good", 0)]
        // `-shotMajority YES`: Ein anderer Typ zeigte sich an mehr Tagen.
        if UserDefaults.standard.bool(forKey: "shotMajority") {
            samples = [("soft_autumn", "good", 9), ("soft_summer", "good", 6), ("soft_summer", "ok", 4), ("soft_summer", "good", 2)]
        }
        // `-shotType <Typ>`: alle Tage zeigen diesen Typ.
        if let type = UserDefaults.standard.string(forKey: "shotType"), SeasonType(rawValue: type) != nil {
            samples = [(type, "good", 3), (type, "good", 0)]
        }
        var previous: SeasonType?
        for (index, sample) in samples.enumerated() {
            var analysis = ColorAnalysis.example
            analysis.subtype = sample.type
            analysis.lighting = sample.light
            if sample.type == "soft_summer" {
                analysis = .differingExample
                analysis.lighting = sample.light
            }
            let reading = TypeReading(analysis: analysis, photoHash: "seed-\(index)", imageHash: "seed-\(index)")
            reading.date = day(sample.back)
            if let locked = ColorInsights.lockedChoice(previous: previous, detected: reading.detected) {
                reading.chosenRaw = locked.rawValue
            }
            previous = reading.type
            context.insert(reading)
            // `-shotPhoto <Bild>`: ein Beispielmensch steht für das eigene Foto.
            if index == samples.count - 1, let name = UserDefaults.standard.string(forKey: "shotPhoto") {
                reading.photo = UIImage(named: name)?.jpegData(compressionQuality: 0.9)
            }
        }
    }

    /// Farben mit der Messung der App aus den Beispielfotos gelesen.
    private static func seedItems(_ context: ModelContext) {
        // In der neuen Gestaltung ein ganzer Pullover: Die Nahaufnahme der Maschen ist in der kleinen Lage nicht zu erkennen.
        let isNew = LookVariant.shown(UserDefaults.standard.string(forKey: LookVariant.storageKey) ?? "") == .bold
        let samples: [(color: UInt32, photo: String, back: Int)] = [
            (0xDAC4A2, isNew ? "beispiel-pullover" : "beispiel-strick", 0), (0x5E694B, "beispiel-mantel", 3), (0x5B7993, "beispiel-jeans", 4), (0xF8359D, "beispiel-tuch", 5)
        ]
        for sample in samples {
            let item = CheckedItem(color: sample.color, thumbnail: picture(sample.photo)?.jpegData(compressionQuality: 0.85))
            item.date = day(sample.back)
            context.insert(item)
        }
    }
}

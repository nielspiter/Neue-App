import SwiftUI
import SwiftData
import PhotoCore

/// Eine Aufnahme-Runde. „Foto ergänzen“ (Blattkunde-P2) startet eine zweite Runde mit den bisherigen Fotos plus dem neuen: Sie zählt nicht
/// als weitere Auswertung und geht einmal je Bestimmung. Klappt sie nicht, bleibt das erste Ergebnis erhalten (`kept`).
struct ScanRound<Output> {
    let id = UUID()
    /// Fotos, die sofort ausgewertet werden (leer = Kamera öffnen).
    var images: [UIImage] = []
    /// Ergebnis der ersten Runde.
    var kept: (images: [UIImage], output: Output)?
    /// In dieser Runde wurde ein neues Ergebnis gezeigt.
    var finished = false
    /// Das erste Ergebnis wird wieder gezeigt, weil die zweite Runde nichts gebracht hat.
    var showsKept = false

    var isExtra: Bool { kept != nil }

    /// Ergänzen geht einmal und nur, solange höchstens drei Fotos da sind (der Dienst nimmt vier).
    static func canAdd(isExtra: Bool, photoCount: Int) -> Bool { !isExtra && photoCount < 4 }
}

/// Menüleiste, auf jeder Seite gleich: Start · Doktor · [Kamera] · Garten · Profil.
struct RootView: View {
    @Binding var tab: String
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @State private var showScan = false
    @State private var showDoctor = false
    /// In diesem Durchgang stand ein eigenes Ergebnis da (nie das Beispiel).
    @State private var sawResult = false
    @State private var plantRound = ScanRound<PlantID>()
    @State private var doctorRound = ScanRound<Diagnosis>()
    /// Fall, den der Reiter „Doktor“ öffnen soll (Zeile auf dem Start).
    @State private var openCase: DoctorCase?
    /// Garten oder Herbar im Reiter „Garten“; `-gardenRegister herbar` öffnet für Bildschirmfotos das Herbar.
    @State private var register = UserDefaults.standard.string(forKey: "gardenRegister") ?? "garden"
    @State private var desk = WaterDesk()
    /// Beispieldaten liegen schon da, bevor die erste Seite sie liest (nur bei Bildschirmfotos ein Schritt vorher).
    @State private var isReady = !UserDefaults.standard.bool(forKey: "seedDemo")
    /// Heutiger Tag für alle Seiten: Bleibt die App über Nacht offen, springt er mit (sonst stünden gestrige Aufgaben da).
    @State private var today = Date.now
    /// Schon geplante Mitteilungen behalten ihren Text: Nach einem Sprachwechsel müssen sie neu geplant werden.
    @AppStorage(PlantLanguage.key) private var language = ""
    /// Beispieldaten nur einmal pro Start anlegen (onAppear kann mehrfach kommen).
    @MainActor private static var didSeed = false

    var body: some View {
        Group {
            if isReady { shell } else { Herb.sheet.ignoresSafeArea() }
        }
        .environment(\.herbToday, today)
        .environment(desk)
        .badgeCelebration(store: badges)
        .onAppear {
            seedForScreenshots()
            isReady = true
        }
        .onChange(of: scenePhase, initial: true) { _, phase in
            guard phase == .active else { return }
            refreshDay()
        }
        .onChange(of: language) { _, _ in refreshDay() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in refreshDay() }
        .fullScreenCover(isPresented: $showScan, onDismiss: offerAfterFirstResult) { plantFlow.modifier(WholeWords()).modifier(SteadyTop()) }
        .fullScreenCover(isPresented: $showDoctor) { doctorFlow.modifier(WholeWords()) }
        .reviewPrompt(core: core, isBusy: showScan || showDoctor)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            if UserDefaults.standard.bool(forKey: "doctorShot") { startDoctor() } else { startScan() }
        }
    }

    private var shell: some View {
        TabShell(
            tabs: [
                ShellTab(id: "start", title: T("tab.start"), systemImage: "house") {
                    StartView(onScan: startScan, onOpenCase: showCase, onGarden: { register = "garden"; tab = "garden" })
                },
                ShellTab(id: "doctor", title: T("tab.doctor"), systemImage: "stethoscope") {
                    DoctorView(onNewCase: startDoctor, openCase: $openCase)
                },
                ShellTab(id: "garden", title: T("tab.garden"), systemImage: "drop") {
                    GardenView(onScan: startScan, register: $register)
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            onScan: startScan
        )
    }

    // MARK: Bestimmen

    @ViewBuilder private var plantFlow: some View {
        if plantRound.showsKept, let kept = plantRound.kept, let image = kept.images.first {
            PlantResultView(image: image, analysis: kept.output, isDemo: core.analysis.isDemo, note: T("more.failed"),
                            onAddPhoto: nil, onRetake: retakePlant, onDone: finishScan)
        } else {
            ScanFlowView<PlantID, PlantResultView>(
                config: plantConfig,
                presetImages: plantRound.images,
                countsAsScan: { $0.isUsable },
                rejection: { $0.rejection },
                onClose: {
                    if plantRound.isExtra && !plantRound.finished { plantRound.showsKept = true } else { showScan = false }
                }
            ) { scan in
                PlantResultView(
                    image: scan.image, analysis: scan.output, isDemo: scan.isDemo,
                    onAddPhoto: addPlantPhoto(images: scan.images, output: scan.output),
                    onRetake: retakePlant,
                    onShown: {
                        if plantRound.isExtra { plantRound.finished = true }
                        if !scan.isDemo { sawResult = true }
                    },
                    onDone: finishScan
                )
            }
            .id(plantRound.id)
        }
    }

    private var plantConfig: ScanFlowConfig {
        var config = AppRecipe.scanConfig(answers: OnboardingStore.load())
        config.isFreeOfCharge = plantRound.isExtra
        return config
    }

    /// „Foto ergänzen“: bisherige Fotos plus das neue, ohne weitere Auswertung zu zählen. `nil` = geht hier nicht (mehr).
    private func addPlantPhoto(images: [UIImage], output: PlantID) -> ((UIImage) -> Void)? {
        guard ScanRound<PlantID>.canAdd(isExtra: plantRound.isExtra, photoCount: images.count) else { return nil }
        return { photo in
            plantRound = ScanRound<PlantID>(images: images + [photo], kept: (images: images, output: output))
        }
    }

    private func startScan() {
        guard core.gate.canScan || isShotScan else {
            core.isPaywallPresented = true
            return
        }
        plantRound = ScanRound()
        sawResult = false
        showScan = true
    }

    /// Nach dem ersten eigenen Ergebnis einmal das Angebot, sobald der Foto-Ablauf zu ist.
    private func offerAfterFirstResult() {
        guard FirstOffer.take(hasResult: sawResult, hasAccess: core.purchases.hasAccess) else { return }
        let services = core
        Task { @MainActor in
            // Warten, bis der Foto-Ablauf ganz geschlossen ist.
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            if !services.purchases.hasAccess { services.isPaywallPresented = true }
        }
    }

    /// Automatische Bildschirmfotos zeigen das Beispiel-Ergebnis auch nach verbrauchten Gratis-Auswertungen.
    private var isShotScan: Bool { UserDefaults.standard.bool(forKey: "shotScan") }

    /// Neues Foto aus dem Ergebnis. War es die letzte Gratis-Auswertung, schließt der Ablauf, und die Bezahlseite erscheint.
    private func retakePlant() {
        if core.gate.canScan {
            plantRound = ScanRound()
        } else {
            showScan = false
            core.offerPaywallSoon()
        }
    }

    private func finishScan(_ destination: String?) {
        if let destination {
            // Nur im Herbar gesichert: dort landet man auch.
            register = destination
            tab = "garden"
        }
        showScan = false
    }

    // MARK: Doktor

    @ViewBuilder private var doctorFlow: some View {
        if doctorRound.showsKept, let kept = doctorRound.kept, let image = kept.images.first {
            DiagnosisResultView(image: image, diagnosis: kept.output, isDemo: core.analysis.isDemo, note: T("more.failed"),
                                onAddPhoto: nil, onRetake: retakeDoctor, onDone: finishDoctor)
        } else {
            ScanFlowView<Diagnosis, DiagnosisResultView>(
                config: doctorConfig,
                presetImages: doctorRound.images,
                countsAsScan: { $0.isUsable },
                rejection: { $0.rejection },
                onClose: {
                    if doctorRound.isExtra && !doctorRound.finished { doctorRound.showsKept = true } else { showDoctor = false }
                }
            ) { scan in
                DiagnosisResultView(
                    image: scan.image, diagnosis: scan.output, isDemo: scan.isDemo,
                    onAddPhoto: addDoctorPhoto(images: scan.images, output: scan.output),
                    onRetake: retakeDoctor,
                    onShown: { if doctorRound.isExtra { doctorRound.finished = true } },
                    onDone: finishDoctor
                )
            }
            .id(doctorRound.id)
        }
    }

    private var doctorConfig: ScanFlowConfig {
        var config = AppRecipe.doctorConfig(answers: OnboardingStore.load())
        config.isFreeOfCharge = doctorRound.isExtra
        return config
    }

    private func addDoctorPhoto(images: [UIImage], output: Diagnosis) -> ((UIImage) -> Void)? {
        guard ScanRound<Diagnosis>.canAdd(isExtra: doctorRound.isExtra, photoCount: images.count) else { return nil }
        return { photo in
            doctorRound = ScanRound<Diagnosis>(images: images + [photo], kept: (images: images, output: output))
        }
    }

    private func retakeDoctor() {
        if core.gate.canScan {
            doctorRound = ScanRound()
        } else {
            showDoctor = false
            core.offerPaywallSoon()
        }
    }

    private func startDoctor() {
        guard core.gate.canScan || isShotScan else {
            core.isPaywallPresented = true
            return
        }
        doctorRound = ScanRound()
        showDoctor = true
    }

    private func finishDoctor(_ saved: Bool) {
        if saved { tab = "doctor" }
        showDoctor = false
    }

    private func showCase(_ item: DoctorCase) {
        openCase = item
        tab = "doctor"
    }

    // MARK: Tag

    /// Neuer Tag, Zeitumstellung oder Rückkehr in die App: Seiten neu zeichnen und Erinnerungen aus dem heutigen Stand planen.
    private func refreshDay() {
        today = .now
        Task { await Watering.refresh(context: context) }
    }

    /// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab garden`).
    private func seedForScreenshots() {
        let defaults = UserDefaults.standard
        if !Self.didSeed, let start = defaults.string(forKey: "startTab") { tab = start }
        guard defaults.bool(forKey: "seedDemo"), !Self.didSeed else { return }
        // Beispieldaten ersetzen, was da ist: Jedes Bildschirmfoto beginnt mit demselben Garten in der richtigen Sprache.
        try? context.deleteEach(Specimen.self)
        try? context.deleteEach(DoctorCase.self)
        Self.didSeed = true
        // Im Beispielhaushalt lebt eine Katze: Profil und Gift-Hinweise zeigen, wen es betrifft.
        var answers = OnboardingStore.load()
        // `-shotNoPets YES`: ein Haushalt ohne Tiere und Kinder.
        answers.values["household"] = defaults.bool(forKey: "shotNoPets") ? "none" : "cat"
        OnboardingStore.save(answers)
        DemoGarden.seed(context: context)
        let specimens = (try? context.fetch(FetchDescriptor<Specimen>())) ?? []
        let cases = (try? context.fetch(FetchDescriptor<DoctorCase>())) ?? []
        Achievements.evaluate(specimens: specimens, cases: cases, badges: badges)
        badges.justUnlocked = nil
        // `-shotWatered YES`: der Start gleich nach „Gegossen“, mit „Rückgängig“.
        if defaults.bool(forKey: "shotWatered"), let plant = Watering.dueToday(specimens).first {
            desk.water(plant, context: context, stays: true)
        }
    }
}

/// Beispiel-Garten für Bildschirmfotos und den ersten Eindruck im Demo-Modus.
@MainActor
enum DemoGarden {
    /// Der Beispiel-Garten ist geladen (nur Bildschirmfotos): Fotoverläufe tragen dann die Marke „Beispiel“.
    nonisolated static var isShown: Bool { UserDefaults.standard.bool(forKey: "seedDemo") }

    /// Beispielfoto aus Resources/DemoPhotos (Wikimedia Commons, Pexels oder mit KI erzeugt; Quellen und Lizenzen in DemoPhotos/QUELLEN.md).
    static func photo(_ name: String) -> Data? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "jpg") else { return nil }
        return try? Data(contentsOf: url)
    }

    /// Fensterblatt (0): giftig für Hund und Katze, leicht für Kinder. Zitronenbaum (2): laut ASPCA giftig für Hund und Katze
    /// (ätherische Öle, Psoralene). Farn (3): zeigt „unbekannt“.
    nonisolated static func toxicity(_ index: Int) -> Toxicity {
        switch index {
        case 0: return Toxicity(humans: .mild, dogs: .toxic, cats: .toxic, note: "", source: "ASPCA")
        case 2: return Toxicity(humans: .safe, dogs: .toxic, cats: .toxic, note: "", source: "ASPCA")
        case 3: return Toxicity(humans: .unknown, dogs: .unknown, cats: .unknown, note: "", source: "")
        default: return Toxicity(humans: .safe, dogs: .safe, cats: .safe, note: "", source: "ASPCA")
        }
    }

    /// Namen der Beispielpflanzen in der gewählten Sprache (`demo.garden`, `demo.herbar`).
    nonisolated static func names(_ key: String) -> [String] {
        T(key).split(separator: "|").map { $0.split(separator: ";").first.map { String($0) } ?? "" }
    }

    static func seed(context: ModelContext) {
        let calendar = Calendar.current
        func day(_ n: Int) -> Date { calendar.date(byAdding: .day, value: n, to: .now) ?? .now }
        let entries = T("demo.garden").split(separator: "|").map { $0.split(separator: ";").map(String.init) }
        var number = 39
        for (index, entry) in entries.enumerated() where entry.count >= 4 {
            number += 1
            let every = Int(entry[2]) ?? 7
            let analysis = PlantID(
                isPlant: true, commonName: entry[0], botanicalName: entry[1], family: entry[3], confidence: "high",
                features: [], lookalikes: [],
                toxicity: toxicity(index),
                // Farn (3) braucht keinen Dünger: zeigt „kein Dünger nötig“ statt „fällig“ (Blattkunde-P7).
                care: Care(waterEveryDays: every, water: "", light: "", soil: "", temperature: "", fertilize: "",
                           fertilizeEveryDays: index == 3 ? 0 : 14, lightLevel: index == 1 || index == 2 ? 4 : 2),
                kind: "houseplant"
            )
            let specimen = Specimen(number: number, analysis: analysis, photo: photo("garden-\(index)"), inGarden: true, createdAt: day(-30 + index))
            // Eigener Abstand: So zeigen die Bildschirmfotos im Winter dasselbe wie im Sommer.
            specimen.waterEveryDaysOverride = every
            // Verschiedene Stände: Der Farn (3) ist heute fällig, Basilikum morgen, Zitronenbaum in drei, Fensterblatt in sechs Tagen.
            // Frühere Gießtage stehen im Verlauf.
            let lastOffsets = [-1, -1, -1, -3]
            let last = day(index < lastOffsets.count ? lastOffsets[index] : 0)
            specimen.careLog = []
            for back in stride(from: 2, through: 0, by: -1) {
                if let date = calendar.date(byAdding: .day, value: -back * max(every, 1), to: last), date >= specimen.createdAt {
                    Watering.markWatered(specimen, at: date)
                }
            }
            specimen.lastWatered = last
            if index != 3 { Watering.markFertilized(specimen, at: day(-(10 + index * 3))) }
            // Das Fensterblatt im Lauf eines Monats: gesund, dann der Fall unten, dann ohne das kranke Blatt.
            if index == 0 {
                specimen.laterPhotos = [("doctor-0", -21), ("garden-0-spaeter", -7)].compactMap { name, offset in
                    photo(name).map { FollowUp(date: day(offset), photo: $0) }
                }
            }
            context.insert(specimen)
        }
        // Zwei reine Herbar-Belege vom Spaziergang.
        for (offset, entry) in T("demo.herbar").split(separator: "|").map({ $0.split(separator: ";").map(String.init) }).enumerated() where entry.count >= 3 {
            number += 1
            // Lupine (1): alle Teile giftig, vor allem die Samen.
            let tox: ToxicLevel = offset == 0 ? .safe : .toxic
            let analysis = PlantID(isPlant: true, commonName: entry[0], botanicalName: entry[1], family: entry[2], confidence: "high",
                                   toxicity: Toxicity(humans: tox, dogs: tox, cats: tox, note: "", source: ""), kind: "wild")
            context.insert(Specimen(number: number, analysis: analysis, photo: photo("herbar-\(offset)"), inGarden: false, createdAt: day(-2 - offset)))
        }
        // Drei Fälle, der neueste offen und mit einem Kontrollfoto. Das Fensterblatt ist die Pflanze aus dem Garten.
        func addCase(_ number: Int, plant: String, key: String, photo name: String, createdAt: Date, recheckDays: Int,
                     spot: DamageSpot) -> DoctorCase {
            let diagnosis = Diagnosis(
                isPlant: true, plantName: plant, problem: T("\(key).problem"), quickFix: T("\(key).fix"),
                causes: [Cause(title: T("\(key).c1"), likelihood: "high", check: T("\(key).c1.check"))],
                steps: [], recheckDays: recheckDays, severity: "mild", spot: spot
            )
            let item = DoctorCase(number: number, diagnosis: diagnosis, photo: photo(name), createdAt: createdAt)
            context.insert(item)
            return item
        }
        let monstera = addCase(7, plant: entries.first?.first ?? "", key: "demo.case", photo: "doctor-0", createdAt: day(-21), recheckDays: 14,
                               spot: DamageSpot(x: 0.55, y: 0.775, r: 0.12))
        if let later = photo("garden-0-spaeter") { monstera.addFollowUp(photo: later, note: T("demo.case.progress"), at: day(-7)) }
        _ = addCase(6, plant: T("demo.case2.plant"), key: "demo.case2", photo: "doctor-1", createdAt: day(-24), recheckDays: 28,
                    spot: DamageSpot(x: 0.4, y: 0.72, r: 0.2))
        addCase(5, plant: T("demo.case3.plant"), key: "demo.case3", photo: "doctor-2", createdAt: day(-34), recheckDays: 14,
                spot: DamageSpot(x: 0.36, y: 0.385, r: 0.1)).closedAt = day(-2)
        try? context.save()
    }
}

// Abgelehnte Fotos zählen nie als Auswertung (Soll X2/X3).
extension PlantID {
    var rejection: ScanRejection? {
        if isFungus { return ScanRejection(title: T("reject.fungus.title"), tip: T("reject.fungus.tip")) }
        if isArtificial { return ScanRejection(title: T("reject.fake.title"), tip: T("reject.fake.tip")) }
        guard !isUsable else { return nil }
        return ScanRejection(title: T("reject.none.title"), tip: shown.tip.isEmpty ? T("reject.none.tip") : shown.tip)
    }
}

extension Diagnosis {
    var rejection: ScanRejection? {
        if isArtificial { return ScanRejection(title: T("reject.fake.title"), tip: T("reject.fake.tip")) }
        return isUsable ? nil : ScanRejection(title: T("reject.none.title"), tip: shown.tip.isEmpty ? T("reject.none.tip") : shown.tip)
    }
}

/// Neue Gestaltung, nur iPhones mit Home-Taste: Die Statusleiste bleibt von der Kamera bis zum Ergebnis ausgeblendet. Kommt sie dort dazwischen
/// zurück, rutscht die ganze Seite um ihre Höhe nach unten, und die unteren Knöpfe sind angeschnitten. Alle anderen iPhones halten den Platz
/// oben immer frei: Dort stehen Uhrzeit und Batterie auf dem Ergebnis, lesbar durch den Schleier von `PhotoPage`.
private struct SteadyTop: ViewModifier {
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    func body(content: Content) -> some View {
        if LookVariant.shown(lookRaw) == .bold, Self.hasHomeButton { content.statusBarHidden() } else { content }
    }

    /// Ohne Streifen am unteren Rand. Das ändert sich nicht, wenn die Statusleiste kommt oder geht.
    @MainActor private static var hasHomeButton: Bool {
        let windows: [UIWindow] = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
        return (windows.first?.safeAreaInsets.bottom ?? 0) < 1
    }
}

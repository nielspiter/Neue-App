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

/// Menüleiste nach Entwurf Platz 1: Start · Doktor · [Bestimmen] · Garten · Profil.
struct RootView: View {
    @Binding var tab: String
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @State private var showScan = false
    @State private var showDoctor = false
    @State private var plantRound = ScanRound<PlantID>()
    @State private var doctorRound = ScanRound<Diagnosis>()
    /// Fall, den der Reiter „Doktor“ öffnen soll (Zeile auf dem Start).
    @State private var openCase: DoctorCase?
    /// Heutiger Tag für alle Seiten: Bleibt die App über Nacht offen, springt er mit (sonst stünden gestrige Aufgaben da).
    @State private var today = Date.now
    /// Beispieldaten nur einmal pro Start anlegen (onAppear kann mehrfach kommen).
    @MainActor private static var didSeed = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "start", title: T("tab.start"), systemImage: "house") {
                    StartView(onScan: startScan, onDoctor: startDoctor, onOpenCase: showCase, onGarden: { tab = "garden" })
                },
                ShellTab(id: "doctor", title: T("tab.doctor"), systemImage: "stethoscope") {
                    DoctorView(onNewCase: startDoctor, openCase: $openCase)
                },
                ShellTab(id: "garden", title: T("tab.garden"), systemImage: "drop") {
                    GardenView(onScan: startScan)
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "list.bullet.rectangle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            // Start hat einen eigenen großen Knopf „Foto aufnehmen“: dort kein zweiter Kameraknopf (Blattkunde-D3).
            hidesScanButtonOn: ["start"],
            hidesDockScan: true,
            labelsAllTabs: true,
            onScan: startScan
        )
        .environment(\.herbToday, today)
        .badgeCelebration(store: badges)
        .onAppear { seedForScreenshots() }
        .onChange(of: scenePhase, initial: true) { _, phase in
            guard phase == .active else { return }
            refreshDay()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in refreshDay() }
        .fullScreenCover(isPresented: $showScan) { plantFlow }
        .fullScreenCover(isPresented: $showDoctor) { doctorFlow }
        .reviewPrompt(core: core, isBusy: showScan || showDoctor)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            if UserDefaults.standard.bool(forKey: "doctorShot") { startDoctor() } else { startScan() }
        }
    }

    // MARK: Bestimmen

    @ViewBuilder private var plantFlow: some View {
        if plantRound.showsKept, let kept = plantRound.kept, let image = kept.images.first {
            PlantResultView(image: image, analysis: kept.output, isDemo: core.analysis.isDemo, note: T("more.failed"),
                            onAddPhoto: nil, onRetake: startScan, onDone: finishScan)
        } else {
            ScanFlowView<PlantID, PlantResultView>(
                config: plantConfig,
                presetImages: plantRound.images,
                countsAsScan: { $0.isUsable },
                rejection: { output in
                    if output.isFungus { return ScanRejection(title: T("reject.fungus.title"), tip: T("reject.fungus.tip")) }
                    if !output.isUsable {
                        return ScanRejection(title: T("reject.none.title"), tip: output.tip.isEmpty ? T("reject.none.tip") : output.tip)
                    }
                    return nil
                },
                onClose: {
                    if plantRound.isExtra && !plantRound.finished { plantRound.showsKept = true } else { showScan = false }
                }
            ) { scan in
                PlantResultView(
                    image: scan.image, analysis: scan.output, isDemo: scan.isDemo,
                    onAddPhoto: addPlantPhoto(images: scan.images, output: scan.output),
                    onRetake: plantRound.isExtra ? startScan : scan.retake,
                    onShown: { if plantRound.isExtra { plantRound.finished = true } },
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
        plantRound = ScanRound()
        showScan = true
    }

    private func finishScan(_ destination: String?) {
        if let destination { tab = destination }
        showScan = false
    }

    // MARK: Doktor

    @ViewBuilder private var doctorFlow: some View {
        if doctorRound.showsKept, let kept = doctorRound.kept, let image = kept.images.first {
            DiagnosisResultView(image: image, diagnosis: kept.output, isDemo: core.analysis.isDemo, note: T("more.failed"),
                                onAddPhoto: nil, onRetake: restartDoctor, onDone: finishDoctor)
        } else {
            ScanFlowView<Diagnosis, DiagnosisResultView>(
                config: doctorConfig,
                presetImages: doctorRound.images,
                countsAsScan: { $0.isUsable },
                rejection: { output in
                    output.isUsable ? nil : ScanRejection(title: T("reject.none.title"), tip: output.tip.isEmpty ? T("reject.none.tip") : output.tip)
                },
                onClose: {
                    if doctorRound.isExtra && !doctorRound.finished { doctorRound.showsKept = true } else { showDoctor = false }
                }
            ) { scan in
                DiagnosisResultView(
                    image: scan.image, diagnosis: scan.output, isDemo: scan.isDemo,
                    onAddPhoto: addDoctorPhoto(images: scan.images, output: scan.output),
                    onRetake: doctorRound.isExtra ? restartDoctor : scan.retake,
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

    private func restartDoctor() { doctorRound = ScanRound() }

    private func startDoctor() {
        guard core.gate.canScan else {
            core.isPaywallPresented = true
            return
        }
        restartDoctor()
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
        Task { await Watering.scheduleAll(context: context) }
    }

    /// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab garden`).
    private func seedForScreenshots() {
        let defaults = UserDefaults.standard
        if !Self.didSeed, let start = defaults.string(forKey: "startTab") { tab = start }
        guard defaults.bool(forKey: "seedDemo"), !Self.didSeed else { return }
        // Fotos in einer anderen Sprache: Beispielgarten mit den Namen dieser Sprache neu anlegen.
        if defaults.string(forKey: "seedLanguage") != PlantLanguage.effective {
            try? context.delete(model: Specimen.self)
            try? context.delete(model: DoctorCase.self)
            defaults.set(PlantLanguage.effective, forKey: "seedLanguage")
        }
        guard ((try? context.fetchCount(FetchDescriptor<Specimen>())) ?? 0) == 0 else { return }
        Self.didSeed = true
        DemoGarden.seed(context: context)
        let specimens = (try? context.fetch(FetchDescriptor<Specimen>())) ?? []
        let cases = (try? context.fetch(FetchDescriptor<DoctorCase>())) ?? []
        Achievements.evaluate(specimens: specimens, cases: cases, badges: badges)
        badges.justUnlocked = nil
    }
}

/// Beispiel-Garten für Bildschirmfotos und den ersten Eindruck im Demo-Modus.
@MainActor
enum DemoGarden {
    /// Gemeinfreies Beispielfoto aus Resources/DemoPhotos (Wikimedia Commons, CC0/gemeinfrei; Quellen in DemoPhotos/QUELLEN.md).
    static func photo(_ name: String) -> Data? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "jpg") else { return nil }
        return try? Data(contentsOf: url)
    }

    /// Fensterblatt (0): giftig für Hund und Katze, leicht für Kinder. Zitronenbaum (2): laut ASPCA giftig für Hund und Katze
    /// (ätherische Öle, Psoralene). Farn (3): zeigt „unbekannt“.
    static func toxicity(_ index: Int) -> Toxicity {
        switch index {
        case 0: return Toxicity(humans: .mild, dogs: .toxic, cats: .toxic, note: "", source: "ASPCA")
        case 2: return Toxicity(humans: .safe, dogs: .toxic, cats: .toxic, note: "", source: "ASPCA")
        case 3: return Toxicity(humans: .unknown, dogs: .unknown, cats: .unknown, note: "", source: "")
        default: return Toxicity(humans: .safe, dogs: .safe, cats: .safe, note: "", source: "ASPCA")
        }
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
                           fertilizeEveryDays: index == 3 ? 0 : 14, lightLevel: index == 1 ? 4 : 2),
                kind: "houseplant"
            )
            let specimen = Specimen(number: number, analysis: analysis, photo: photo("garden-\(index)"), inGarden: true, createdAt: day(-30 + index))
            // Verschiedene Stände: Zitronenbaum (2) ist heute fällig (Start zeigt „Heute gießen“, Blattkunde-P3),
            // die anderen in den nächsten Tagen. Frühere Gießtage stehen im Verlauf (Punkte im Wochenstreifen, D7).
            let lastOffsets = [-2, -1, -4, -1]
            let last = day(index < lastOffsets.count ? lastOffsets[index] : 0)
            specimen.careLog = []
            for back in stride(from: 2, through: 0, by: -1) {
                if let date = calendar.date(byAdding: .day, value: -back * max(every, 1), to: last), date >= specimen.createdAt {
                    Watering.markWatered(specimen, at: date)
                }
            }
            specimen.lastWatered = last
            if index != 3 { Watering.markFertilized(specimen, at: day(-(10 + index * 3))) }
            context.insert(specimen)
        }
        // Zwei reine Herbar-Belege vom Spaziergang.
        for (offset, entry) in T("demo.herbar").split(separator: "|").map({ $0.split(separator: ";").map(String.init) }).enumerated() where entry.count >= 3 {
            number += 1
            // Lupine (1): alle Teile giftig, vor allem die Samen; nur „wahrscheinlich“ bestimmt.
            let tox: ToxicLevel = offset == 0 ? .safe : .toxic
            let analysis = PlantID(isPlant: true, commonName: entry[0], botanicalName: entry[1], family: entry[2], confidence: offset == 0 ? "high" : "medium",
                                   toxicity: Toxicity(humans: tox, dogs: tox, cats: tox, note: "", source: ""), kind: "wild")
            context.insert(Specimen(number: number, analysis: analysis, photo: photo("herbar-\(offset)"), inGarden: false, createdAt: day(-2 - offset)))
        }
        let diagnosis = Diagnosis(
            isPlant: true, plantName: entries.first?.first ?? "", problem: T("demo.case.problem"), quickFix: T("demo.case.fix"),
            causes: [Cause(title: T("demo.case.c1"), likelihood: "high", check: T("demo.case.c1.check"))],
            steps: [], recheckDays: 14, severity: "mild"
        )
        context.insert(DoctorCase(number: 7, diagnosis: diagnosis, photo: photo("doctor-0"), createdAt: day(-3)))
        try? context.save()
    }
}

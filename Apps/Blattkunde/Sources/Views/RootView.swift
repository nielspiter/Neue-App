import SwiftUI
import SwiftData
import PhotoCore

/// Menüleiste nach Entwurf Platz 1: Start · Doktor · [Bestimmen] · Garten · Profil.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "start"
    @State private var showScan = false
    @State private var showDoctor = false
    /// Beispieldaten nur einmal pro Start anlegen (onAppear kann mehrfach kommen).
    @MainActor private static var didSeed = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "start", title: T("tab.start"), systemImage: "house") {
                    StartView(onScan: { showScan = true }, onDoctor: startDoctor, onGarden: { tab = "garden" })
                },
                ShellTab(id: "doctor", title: T("tab.doctor"), systemImage: "stethoscope") {
                    DoctorView(onNewCase: startDoctor)
                },
                ShellTab(id: "garden", title: T("tab.garden"), systemImage: "drop") {
                    GardenView(onScan: { showScan = true })
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "list.bullet.rectangle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            // Start hat einen eigenen großen Knopf „Foto aufnehmen“: dort kein zweiter Kameraknopf (Blattkunde-D3).
            hidesScanButtonOn: ["start"],
            labelsAllTabs: true,
            onScan: { showScan = true }
        )
        .badgeCelebration(store: badges)
        .onAppear { seedForScreenshots() }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<PlantID, PlantResultView>(
                config: AppRecipe.scanConfig(answers: OnboardingStore.load()),
                countsAsScan: { $0.isUsable },
                rejection: { output in
                    if output.isFungus { return ScanRejection(title: T("reject.fungus.title"), tip: T("reject.fungus.tip")) }
                    if !output.isUsable {
                        return ScanRejection(title: T("reject.none.title"), tip: output.tip.isEmpty ? T("reject.none.tip") : output.tip)
                    }
                    return nil
                },
                onClose: { showScan = false }
            ) { scan in
                PlantResultView(
                    image: scan.image, analysis: scan.output, isDemo: scan.isDemo,
                    onRetake: scan.retake,
                    onDone: { destination in
                        if let destination { tab = destination }
                        scan.close()
                    }
                )
            }
        }
        .fullScreenCover(isPresented: $showDoctor) {
            ScanFlowView<Diagnosis, DiagnosisResultView>(
                config: AppRecipe.doctorConfig(answers: OnboardingStore.load()),
                countsAsScan: { $0.isUsable },
                rejection: { output in
                    output.isUsable ? nil : ScanRejection(title: T("reject.none.title"), tip: output.tip.isEmpty ? T("reject.none.tip") : output.tip)
                },
                onClose: { showDoctor = false }
            ) { scan in
                DiagnosisResultView(
                    image: scan.image, diagnosis: scan.output, isDemo: scan.isDemo,
                    onRetake: scan.retake,
                    onDone: { saved in
                        if saved { tab = "doctor" }
                        scan.close()
                    }
                )
            }
        }
        .reviewPrompt(core: core, isBusy: showScan || showDoctor)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            if UserDefaults.standard.bool(forKey: "doctorShot") { showDoctor = true } else { showScan = true }
        }
    }

    private func startDoctor() {
        guard core.gate.canScan else {
            core.isPaywallPresented = true
            return
        }
        showDoctor = true
    }

    /// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab garden`).
    private func seedForScreenshots() {
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab") { tab = start }
        guard defaults.bool(forKey: "seedDemo"), !Self.didSeed,
              ((try? context.fetchCount(FetchDescriptor<Specimen>())) ?? 0) == 0 else { return }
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
                // Fensterblatt (0): giftig für Hund und Katze, leicht für Kinder; Farn (3): Gift unbekannt (zeigt „unbekannt“).
                toxicity: Toxicity(humans: index == 0 ? .mild : (index == 3 ? .unknown : .safe), dogs: index == 0 ? .toxic : (index == 3 ? .unknown : .safe),
                                   cats: index == 0 ? .toxic : (index == 3 ? .unknown : .safe), note: "", source: "ASPCA"),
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
            let analysis = PlantID(isPlant: true, commonName: entry[0], botanicalName: entry[1], family: entry[2], confidence: offset == 0 ? "high" : "medium",
                                   toxicity: Toxicity(humans: .safe, dogs: .safe, cats: .safe, note: "", source: ""), kind: "wild")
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

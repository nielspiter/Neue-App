import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    /// Bleibt beim Sprachwechsel (die App wird dann neu gezeichnet) auf dem offenen Bereich.
    @SceneStorage("wandklar.tab") private var tab = "home"
    @State private var showScan = false
    /// Stelle, die gerade erneut fotografiert wird.
    @State private var scanTarget: Spot?
    @State private var openSpot: Spot?
    /// Foto aus der Mediathek (Startseite „Aus Fotos wählen“), mit dem die Prüfung sofort beginnt.
    @State private var presetPhoto: UIImage?
    /// Raum, der beim ersten Start vor dem Foto gewählt wurde (geht als Angabe mit und ist beim Speichern vorgewählt).
    @State private var presetRoom: Room?

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "home", title: T("tab.home"), systemImage: "magnifyingglass") {
                    HomeView(onScan: { startScan(nil) }, onScanRoom: { startScan(nil, room: $0) }, onRecheck: { startScan($0) }, onOpen: { open($0) }, onPhoto: { startScan(nil, photo: $0) })
                },
                ShellTab(id: "spots", title: T("tab.spots"), systemImage: "clock.arrow.circlepath") {
                    SpotsView(openSpot: $openSpot, onScan: { startScan(nil) }, onRecheck: { startScan($0) })
                },
                ShellTab(id: "air", title: T("tab.air"), systemImage: "wind") {
                    AirView()
                },
                ShellTab(id: "profile", title: T("tab.profile"), systemImage: "person.crop.circle") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            // Kern-Leiste `.dock` bleibt (Entwurf Menüleiste); Wort unter dem Mittelknopf wie im Entwurf „Neue Stelle“.
            scanTitle: T("tab.new"),
            onScan: { startScan(nil) }
        )
        .badgeCelebration(store: badges)
        .onAppear {
            if let start = ScreenshotSupport.startTab { tab = start }
            ScreenshotSupport.seedIfRequested(context: context, badges: badges)
            if UserDefaults.standard.bool(forKey: "openSpot") {
                let all = (try? context.fetch(FetchDescriptor<Spot>())) ?? []
                // `-openSpotRoom bathroom`: diese Stelle statt der mit den meisten Fotos öffnen.
                if let room = UserDefaults.standard.string(forKey: "openSpotRoom"), let match = all.first(where: { $0.roomRaw == room }) {
                    openSpot = match
                } else {
                    openSpot = all.max { $0.checks.count < $1.checks.count }
                }
            }
        }
        .fullScreenCover(isPresented: $showScan, onDismiss: { scanTarget = nil; presetPhoto = nil; presetRoom = nil }) {
            ScanFlowView<MoldAnalysis, AnyView>(
                config: AppRecipe.scanConfig(spot: scanTarget, room: presetRoom),
                presetImages: presetPhoto.map { [$0] } ?? [],
                // Nachkontrollen sind über `isFreeOfCharge` in der ScanFlowConfig frei (siehe Recipe.scanConfig).
                countsAsScan: { $0.isUsable },
                onClose: { showScan = false }
            ) { scan in
                AnyView(FindingResultView(
                    images: scan.images, analysis: scan.output, isDemo: scan.isDemo, target: scanTarget, presetRoom: presetRoom,
                    onRetake: scan.retake,
                    question: scan.question, asksLeft: scan.reanalysesLeft, onAsk: scan.ask,
                    onDone: { spot in
                        scan.close()
                        if let spot { open(spot) }
                    }
                )
                .id(scan.question ?? ""))
            }
        }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            startScan(nil)
        }
    }

    private func startScan(_ spot: Spot?, photo: UIImage? = nil, room: Room? = nil) {
        scanTarget = spot
        presetPhoto = photo
        presetRoom = room
        showScan = true
    }

    private func open(_ spot: Spot) {
        tab = "spots"
        openSpot = spot
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab spots -openSpot YES`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
    /// `-openSheet cause|guide|letter|pdf`: in der geöffneten Stelle gleich dieses Blatt zeigen.
    static var openSheet: String? { UserDefaults.standard.string(forKey: "openSheet") }
    /// `-shotFocus compare`: in der Stelle zum Vergleich rollen.
    static var focus: String? { UserDefaults.standard.string(forKey: "shotFocus") }

    nonisolated static func seedAnswersIfRequested() {
        guard UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        // `-seedHousehold none`: ohne empfindliche Menschen, dann zeigt die App die Schritte zum Selbst-Entfernen.
        // Die Fotos laufen nacheinander auf einer Installation; deshalb den Haushalt bei jedem Start setzen.
        var answers = OnboardingStore.load()
        let household = UserDefaults.standard.string(forKey: "seedHousehold") ?? "kids"
        guard answers.values.isEmpty || answers["household"] != household else { return }
        if answers["housing"] == nil { answers["housing"] = "rent" }
        answers["household"] = household
        OnboardingStore.save(answers)
    }

    static func demoAnalysis() -> MoldAnalysis? {
        guard let url = Bundle.main.url(forResource: "DemoMold", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(MoldAnalysis.self, from: data)
    }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<Spot>())) ?? 0) == 0,
              let demo = demoAnalysis() else { return }
        let calendar = Calendar.current
        func daysAgo(_ days: Int) -> Date { calendar.date(byAdding: .day, value: -days, to: .now) ?? .now }

        // 1. Schlafzimmer-Ecke: drei Fotos, wird kleiner, Ursachen-Check gemacht, Vermieter informiert.
        let corner = Spot(room: .bedroom, label: T("demo.spot1"), kind: .mold)
        corner.createdAt = daysAgo(21)
        corner.causeAnswers = ["outer_wall": .yes, "windows_wet": .yes, "laundry": .yes, "furniture": .yes,
                               "after_rain": .no, "water_above": .no, "summer_too": .no]
        corner.landlordNotifiedAt = daysAgo(19)
        corner.nextCheckAt = daysAgo(0)
        context.insert(corner)
        // Fotos im Wochenabstand, das nächste ist heute fällig. Dasselbe Beispielfoto, also dieselbe Größenklasse.
        for (days, area) in [(21, 1000.0), (14, 960.0), (7, 920.0)] {
            var analysis = demo
            analysis.areaCm2 = area
            let photo = DemoPhoto.data(["demo-scan"]) ?? DemoArt.wall(stain: area, seed: 1)
            let check = SpotCheck(analysis: analysis, photo: photo, date: daysAgo(days))
            context.insert(check)
            check.spot = corner
        }

        // 2. Bad-Fuge: zwei Fotos im Wochenabstand (weit und nah), das neuere Foto zeigt sichtbar mehr Belag, also eine Größenklasse höher („Wird größer“).
        let joint = Spot(room: .bathroom, label: T("demo.spot2"), kind: .mold)
        joint.createdAt = daysAgo(14)
        joint.nextCheckAt = daysAgo(0)
        context.insert(joint)
        for (days, area, name) in [(14, 300.0, "demo-schimmel-fuge"), (7, 900.0, "demo-schimmel-fuge-vergleich")] {
            var jointAnalysis = demo
            jointAnalysis.finding.title = T("demo.spot2.title")
            jointAnalysis.areaCm2 = area
            let photo = DemoPhoto.data([name]) ?? DemoArt.wall(stain: area, seed: 2, tiles: true)
            let jointCheck = SpotCheck(analysis: jointAnalysis, photo: photo, date: daysAgo(days))
            context.insert(jointCheck)
            jointCheck.spot = joint
        }

        // 3. Alter Wasserfleck im Flur: erledigt.
        let ceiling = Spot(room: .hallway, label: T("demo.spot3"), kind: .waterDamage)
        ceiling.createdAt = daysAgo(40)
        ceiling.resolvedAt = daysAgo(20)
        context.insert(ceiling)
        var ceilingAnalysis = demo
        ceilingAnalysis.finding.kind = FindingKind.waterDamage.rawValue
        ceilingAnalysis.finding.title = T("demo.spot3.title")
        ceilingAnalysis.moldLikely = false
        ceilingAnalysis.areaCm2 = 1400
        let ceilingCheck = SpotCheck(analysis: ceilingAnalysis, photo: DemoArt.wall(stain: 1400, seed: 3, ring: true), date: daysAgo(40))
        context.insert(ceilingCheck)
        ceilingCheck.spot = ceiling

        // Messwerte und Lüftungsplan.
        for (days, humidity, temperature) in [(6, 68.0, 19.5), (5, 66.0, 20.0), (4, 63.0, 20.5), (3, 61.0, 20.0), (2, 58.0, 20.5), (1, 56.0, 21.0), (0, 55.0, 21.0)] {
            context.insert(ClimateReading(room: .bedroom, humidity: humidity, temperature: temperature, date: daysAgo(days)))
        }
        defaults.set(true, forKey: AiringLog.activeKey)
        defaults.set(3, forKey: AiringLog.peopleKey)
        defaults.set(true, forKey: AiringLog.laundryKey)
        let plan = AiringLog.plan
        for days in 1...6 {
            for hour in plan.hours { AiringLog.toggle(hour: hour, plan: plan, on: daysAgo(days)) }
        }
        for hour in plan.hours.prefix(2) { AiringLog.toggle(hour: hour, plan: plan, on: .now) }

        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<Spot>())) ?? []
        Achievements.evaluate(spots: all, readings: 7, badges: badges)
        badges.justUnlocked = nil
    }
}

/// Freie Beispielfotos aus Resources/DemoPhotos (Herkunft in LIZENZEN.md); das erste vorhandene zählt.
enum DemoPhoto {
    static func data(_ names: [String]) -> Data? {
        for name in names {
            for type in ["jpg", "jpeg"] {
                if let url = Bundle.main.url(forResource: name, withExtension: type), let data = try? Data(contentsOf: url) {
                    return data
                }
            }
        }
        return nil
    }
}

/// Ersatz, solange kein freies Foto da ist: gezeichnete Beispielbilder (Wand mit Fleck) für Bildschirmfotos, damit keine echten Fotos nötig sind.
enum DemoArt {
    static func wall(stain area: Double, seed: Int, tiles: Bool = false, ring: Bool = false) -> Data? {
        let size = CGSize(width: 600, height: 600)
        let image = UIGraphicsImageRenderer(size: size).image { ctx in
            let cg = ctx.cgContext
            UIColor(red: 0.93, green: 0.91, blue: 0.86, alpha: 1).setFill()
            cg.fill(CGRect(origin: .zero, size: size))
            if tiles {
                UIColor(red: 0.85, green: 0.87, blue: 0.88, alpha: 1).setFill()
                cg.fill(CGRect(origin: .zero, size: size))
                UIColor(white: 0.75, alpha: 1).setStroke()
                for i in stride(from: 0.0, through: 600.0, by: 150.0) {
                    cg.stroke(CGRect(x: i, y: -1, width: 0.5, height: 602))
                    cg.stroke(CGRect(x: -1, y: i, width: 602, height: 0.5))
                }
            } else {
                // Zimmerecke
                UIColor(red: 0.86, green: 0.84, blue: 0.79, alpha: 1).setFill()
                cg.fill(CGRect(x: 300, y: 0, width: 300, height: 600))
            }
            let radius = CGFloat(sqrt(area)) * 4.2
            let center = CGPoint(x: 300, y: tiles ? 450 : 380)
            if ring {
                UIColor(red: 0.72, green: 0.6, blue: 0.42, alpha: 0.55).setFill()
                cg.fillEllipse(in: CGRect(x: center.x - radius, y: 250 - radius * 0.6, width: radius * 2, height: radius * 1.2))
                UIColor(red: 0.93, green: 0.91, blue: 0.86, alpha: 1).setFill()
                cg.fillEllipse(in: CGRect(x: center.x - radius * 0.8, y: 250 - radius * 0.45, width: radius * 1.6, height: radius * 0.9))
                return
            }
            var rng = SeededGenerator(seed: UInt64(seed))
            let dots = Int(min(max(area / 6, 20), 260))
            for _ in 0..<dots {
                let angle = Double.random(in: 0..<(2 * .pi), using: &rng)
                let distance = CGFloat(Double.random(in: 0..<1, using: &rng)).squareRoot() * radius
                let dot = CGFloat(Double.random(in: 3..<11, using: &rng))
                let alpha = CGFloat(Double.random(in: 0.35..<0.85, using: &rng))
                UIColor(red: 0.16, green: 0.17, blue: 0.15, alpha: alpha).setFill()
                cg.fillEllipse(in: CGRect(x: center.x + cos(angle) * distance, y: center.y + sin(angle) * distance * 0.8, width: dot, height: dot))
            }
        }
        return image.jpegData(compressionQuality: 0.8)
    }
}

/// Einfacher Zufallsgenerator mit festem Startwert, damit die Beispielbilder immer gleich aussehen.
struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed &+ 0x9E3779B97F4A7C15 }
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

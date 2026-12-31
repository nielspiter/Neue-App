import SwiftUI
import SwiftData
import PhotoCore

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab spots -openSpot YES`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
    /// `-openSheet cause|guide|letter|pdf`: in der geöffneten Stelle gleich dieses Blatt zeigen.
    static var openSheet: String? { UserDefaults.standard.string(forKey: "openSheet") }
    /// `-openBlocks why,remove`: diese Blöcke im Befund aufklappen.
    nonisolated static var openBlocks: Set<String> {
        Set((UserDefaults.standard.string(forKey: "openBlocks") ?? "").split(separator: ",").map(String.init))
    }

    /// `-shotScroll bottom`: die größte Liste der Seite ganz nach unten rollen; `-shotScroll 0.5`: bis zur Hälfte.
    static func scrollToBottomIfRequested() {
        guard let wanted = UserDefaults.standard.string(forKey: "shotScroll"), let share = wanted == "bottom" ? 1 : Double(wanted) else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
            func scrollViews(_ view: UIView) -> [UIScrollView] {
                ((view as? UIScrollView).map { [$0] } ?? []) + view.subviews.flatMap(scrollViews)
            }
            let visible = windows.flatMap { window in
                scrollViews(window).filter { !$0.isHidden && $0.convert($0.bounds, to: window).intersects(window.bounds) }
            }
            guard let target = visible.max(by: { $0.contentSize.height - $0.bounds.height < $1.contentSize.height - $1.bounds.height }) else { return }
            let top = -target.adjustedContentInset.top
            let bottom = max(top,
                             target.contentSize.height + target.adjustedContentInset.bottom - target.bounds.height)
            target.setContentOffset(CGPoint(x: 0, y: top + (bottom - top) * CGFloat(share)), animated: false)
        }
    }

    /// Auf den Bildschirmfotos steht die Uhr oben auf 9:41; Seiten mit Uhrzeit rechnen dort mit derselben Zeit.
    nonisolated static func clock(_ date: Date = .now) -> Date {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "seedDemo") else { return date }
        return Calendar.current.date(bySettingHour: 9, minute: 41, second: 0, of: date) ?? date
        #else
        return date
        #endif
    }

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

    /// Beispiel-Ergebnis nur für die eigenen Bildschirmfotos (Debug-Bau mit Startargument). Jeder andere Bau ohne Dienst-Adresse
    /// meldet ehrlich „zurzeit nicht möglich“, statt ein erfundenes Ergebnis zum Foto des Nutzers zu zeigen.
    nonisolated static func demoResult(defaults: UserDefaults = .standard) -> Data? {
        #if DEBUG
        guard defaults.bool(forKey: "shotScan"), defaults.bool(forKey: "seedDemo") else { return nil }
        return Bundle.main.url(forResource: "DemoMold", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        #else
        return nil
        #endif
    }

    static func demoAnalysis() -> MoldAnalysis? {
        guard let url = Bundle.main.url(forResource: "DemoMold", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(MoldAnalysis.self, from: data)
    }

    /// Der Beispiel-Befund spricht von der Wand hinter dem Kleiderschrank. Als Kontrollfoto der Zimmerecke (`-shotRecheck YES`) braucht er andere Texte.
    nonisolated static func adapted(_ analysis: MoldAnalysis, isDemo: Bool, target: Spot?) -> MoldAnalysis {
        #if DEBUG
        guard isDemo, UserDefaults.standard.bool(forKey: "shotRecheck"), target != nil else { return analysis }
        return corner(analysis)
        #else
        return analysis
        #endif
    }

    /// Fläche der Zimmerecke auf den drei Beispielfotos. Das Verhältnis folgt den eingekreisten Bildpunkten (7885, 24443, 105884),
    /// der Maßstab ist am Fensterrahmen geschätzt (0,7 mm je Bildpunkt): zuerst kleiner als eine Hand, heute etwa DIN A4.
    nonisolated static let cornerAreas: [Double] = [39, 120, 519]

    nonisolated static func corner(_ analysis: MoldAnalysis, area: Double = cornerAreas[2]) -> MoldAnalysis {
        var corner = analysis
        corner.finding.title = T("demo.spot1.title")
        corner.finding.summary = T("demo.spot1.title") + "."
        corner.finding.look = ""
        corner.immediateSteps = [T("demo.step.air"), T("demo.step.warm")]
        corner.defectDescription = ""
        corner.areaCm2 = area
        return corner
    }

    @MainActor private static var seeded = false

    /// Legt die Beispielstellen an und ersetzt dabei alle vorhandenen Daten: Die Fotos laufen nacheinander auf einer Installation.
    /// `-seedToday YES`: In der Zimmerecke ist das heutige Kontrollfoto schon gemacht.
    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "seedDemo"), !seeded, let demo = demoAnalysis() else { return }
        seeded = true
        seed(demo, today: UserDefaults.standard.bool(forKey: "seedToday"), context: context, badges: badges)
        #endif
    }

    /// `-seedCase gleich|fastgleich|kleiner|eins|unvergleichbar|harmlos|jetzt|viele`: andere Zustände der Zimmerecke für Bildschirmfotos.
    static func shape(_ spot: Spot, as name: String, demo: MoldAnalysis, context: ModelContext) {
        let timeline: [SpotCheck] = spot.timeline
        guard timeline.count >= 2, let latest = timeline.last else { return }
        let before: SpotCheck = timeline[timeline.count - 2]
        switch name {
        case "gleich", "fastgleich":
            let shift: CGFloat = name == "gleich" ? 0.012 : 0.001
            guard let now = latest.outline else { return }
            before.outline = Outline(points: now.points.map { CGPoint(x: $0.x + shift, y: $0.y + shift) }, aspect: now.aspect)
            before.photo = latest.photo
            before.rate(corner(demo, area: latest.areaCm2))
        case "kleiner":
            before.outline = DemoOutline.cornerToday
            before.photo = DemoPhoto.data("murento-ecke-3")
            before.rate(corner(demo, area: cornerAreas[2]))
        case "eins":
            for check in timeline.dropLast() { spot.remove(check, from: context) }
        case "unvergleichbar":
            before.outline = DemoOutline.wardrobe[0]
            before.photo = DemoPhoto.data("demo-schrank-1")
            before.setMeasured(widthCm: 10, heightCm: 12)
        case "harmlos":
            for check in timeline.dropLast() { spot.remove(check, from: context) }
            var calm = corner(demo, area: 60)
            calm.finding.kind = FindingKind.dampStain.rawValue
            calm.moldLikely = false
            calm.urgency = Urgency.observe.rawValue
            calm.professional.needed = false
            latest.rate(calm)
            spot.kindRaw = FindingKind.dampStain.rawValue
        case "jetzt":
            var urgent = corner(demo, area: latest.areaCm2)
            urgent.urgency = Urgency.actNow.rawValue
            latest.rate(urgent)
        case "viele":
            for (room, photo) in [(Room.kitchen, "demo-schrank-2"), (Room.kids, "murento-ecke-1")] {
                let other = Spot(room: room, label: "", kind: .mold)
                context.insert(other)
                let outline: Outline = room == .kitchen ? DemoOutline.wardrobe[1] : DemoOutline.cornerFirst
                let check = SpotCheck(analysis: corner(demo, area: 39), photo: DemoPhoto.data(photo), date: latest.date, outline: outline, dateSource: .camera)
                context.insert(check)
                check.spot = other
            }
        default: break
        }
    }

    static func seed(_ demo: MoldAnalysis, today: Bool, context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        for spot in (try? context.fetch(FetchDescriptor<Spot>())) ?? [] { context.delete(spot) }
        for check in (try? context.fetch(FetchDescriptor<SpotCheck>())) ?? [] { context.delete(check) }
        for reading in (try? context.fetch(FetchDescriptor<ClimateReading>())) ?? [] { context.delete(reading) }

        let calendar = Calendar.current
        func daysAgo(_ days: Int) -> Date { calendar.date(byAdding: .day, value: -days, to: .now) ?? .now }
        func add(_ analysis: MoldAnalysis, photo: String, days: Int, outline: Outline, to spot: Spot) {
            let check = SpotCheck(analysis: analysis, photo: DemoPhoto.data(photo), date: daysAgo(days), outline: outline, dateSource: .camera)
            context.insert(check)
            check.spot = spot
        }

        // 1. Wohnzimmer, Ecke am Fenster: von Woche zu Woche größer, das nächste Kontrollfoto ist heute dran.
        let growing = Spot(room: .living, label: T("demo.spot1"), kind: .mold)
        growing.createdAt = daysAgo(14)
        growing.nextCheckAt = daysAgo(today ? -7 : 0)
        context.insert(growing)
        let growingDays: [Int] = today ? [14, 7, 0] : [14, 7]
        for (index, days) in growingDays.enumerated() {
            add(corner(demo, area: cornerAreas[index]), photo: "murento-ecke-\(index + 1)", days: days, outline: DemoOutline.corner[index], to: growing)
        }

        #if DEBUG
        if let name = defaults.string(forKey: "seedCase") { shape(growing, as: name, demo: demo, context: context) }
        #endif

        // 2. Schlafzimmer, hinter dem Schrank: zwei Fotos, unverändert, Ursachen-Check gemacht, Vermietung informiert.
        let wardrobe = Spot(room: .bedroom, label: T("demo.spot2"), kind: .mold)
        wardrobe.createdAt = daysAgo(14)
        wardrobe.causeAnswers = ["outer_wall": .yes, "windows_wet": .yes, "laundry": .yes, "furniture": .yes,
                                 "after_rain": .no, "water_above": .no, "summer_too": .no]
        wardrobe.landlordNotifiedAt = daysAgo(12)
        wardrobe.nextCheckAt = daysAgo(-7)
        context.insert(wardrobe)
        for (index, days) in [14, 7].enumerated() {
            add(demo, photo: "demo-schrank-\(index + 1)", days: days, outline: DemoOutline.wardrobe[index], to: wardrobe)
        }

        // 3. Silikonfuge im Bad: erledigt, eine Fachfirma war da. Die App behauptet nicht, sie habe es gelöst.
        let joint = Spot(room: .bathroom, label: T("demo.spot3"), kind: .mold)
        joint.createdAt = daysAgo(40)
        joint.resolvedAt = daysAgo(20)
        context.insert(joint)
        var jointAnalysis = demo
        jointAnalysis.finding.title = T("demo.spot3.title")
        jointAnalysis.finding.summary = T("demo.spot3.title") + "."
        jointAnalysis.finding.look = ""
        jointAnalysis.surface = "silicone_joint"
        jointAnalysis.immediateSteps = [T("demo.step.air")]
        jointAnalysis.defectDescription = ""
        jointAnalysis.areaCm2 = 80
        add(jointAnalysis, photo: "demo-fuge", days: 40, outline: DemoOutline.joint, to: joint)
        // `-seedWater YES`: Am Schrank deutet eine Antwort auf Wasser.
        if defaults.bool(forKey: "seedWater") { wardrobe.causeAnswers["after_rain"] = .yes }
        joint.markProfessionalVisit(sensitive: AppRecipe.isSensitive)

        // Messwerte und Lüftungsplan.
        for (days, humidity, temperature) in [(6, 68.0, 19.5), (5, 66.0, 20.0), (4, 63.0, 20.5), (3, 61.0, 20.0), (2, 58.0, 20.5), (1, 56.0, 21.0), (0, 55.0, 21.0)] {
            context.insert(ClimateReading(room: .bedroom, humidity: humidity, temperature: temperature, date: daysAgo(days)))
        }
        defaults.set(true, forKey: AiringLog.activeKey)
        defaults.set(3, forKey: AiringLog.peopleKey)
        defaults.set(true, forKey: AiringLog.laundryKey)
        let plan = AiringLog.plan
        for days in 0...6 {
            let done = AiringLog.doneHours(on: daysAgo(days)), wanted = Set(days == 0 ? plan.hours.filter { $0 <= 9 } : plan.hours)
            for hour in plan.hours where done.contains(hour) != wanted.contains(hour) { AiringLog.toggle(hour: hour, plan: plan, on: daysAgo(days)) }
        }

        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<Spot>())) ?? []
        Achievements.evaluate(spots: all, readings: 7, badges: badges)
        badges.justUnlocked = nil
    }
}

/// Umrisse, von Hand auf die Beispielfotos gelegt (Einstieg, leerer Verlauf, Bezahlseite und Bildschirmfotos).
enum DemoOutline {
    /// Wand hinter dem Kleiderschrank auf dem Beispielfoto `demo-scan`.
    static let scan = Outline(points: points([
        (0.213, 0.785), (0.229, 0.732), (0.256, 0.688), (0.285, 0.648), (0.317, 0.613), (0.352, 0.583), (0.376, 0.546), (0.378, 0.492),
        (0.382, 0.434), (0.402, 0.382), (0.435, 0.347), (0.472, 0.331), (0.512, 0.327), (0.553, 0.326), (0.591, 0.32), (0.625, 0.301),
        (0.655, 0.268), (0.685, 0.226), (0.717, 0.19), (0.756, 0.174), (0.791, 0.189), (0.812, 0.236), (0.823, 0.298), (0.827, 0.36),
        (0.82, 0.416), (0.801, 0.461), (0.771, 0.496), (0.736, 0.524), (0.7, 0.552), (0.665, 0.58), (0.631, 0.609), (0.597, 0.638),
        (0.564, 0.668), (0.532, 0.699), (0.5, 0.73), (0.468, 0.763), (0.436, 0.796), (0.404, 0.827), (0.37, 0.857), (0.335, 0.885),
        (0.297, 0.909), (0.26, 0.922), (0.23, 0.901), (0.214, 0.848)
    ]), aspect: 1024.0 / 683)
    /// Zimmerecke am Fenster, jedes Mal größer (`murento-ecke-1` bis `-3`): eng um die gemessenen dunklen Punkte,
    /// ähnliche Form; alle beginnen in derselben Raumecke und wachsen von dort nach rechts unten.
    static let corner: [Outline] = [cornerFirst, cornerSecond, cornerToday]
    /// Wand hinter dem Kleiderschrank, zwei Fotos, gleich groß (`demo-schrank-1` und `-2`).
    static let wardrobe: [Outline] = [wardrobeFirst, wardrobeSecond]

    static let cornerFirst = Outline(points: points([
        (0.2587, 0.2923), (0.2662, 0.2916), (0.2744, 0.2914), (0.2827, 0.2914), (0.2910, 0.2915), (0.2994, 0.2916), (0.3077, 0.2916),
        (0.3160, 0.2918), (0.3242, 0.2921), (0.3318, 0.2930), (0.3383, 0.2951), (0.3428, 0.2985), (0.3446, 0.3030), (0.3442, 0.3081),
        (0.3420, 0.3132), (0.3388, 0.3183), (0.3350, 0.3232), (0.3309, 0.3281), (0.3267, 0.3328), (0.3224, 0.3375), (0.3177, 0.3422),
        (0.3128, 0.3466), (0.3073, 0.3507), (0.3015, 0.3545), (0.2954, 0.3583), (0.2892, 0.3620), (0.2830, 0.3653), (0.2768, 0.3676),
        (0.2713, 0.3679), (0.2668, 0.3658), (0.2638, 0.3617), (0.2617, 0.3567), (0.2600, 0.3512), (0.2585, 0.3458), (0.2571, 0.3403),
        (0.2555, 0.3349), (0.2541, 0.3294), (0.2525, 0.3239), (0.2511, 0.3185), (0.2496, 0.3130), (0.2484, 0.3076), (0.2479, 0.3024),
        (0.2490, 0.2978), (0.2527, 0.2944)
    ]), aspect: 1024.0 / 1536)
    static let cornerSecond = Outline(points: points([
        (0.2743, 0.2719), (0.2882, 0.2724), (0.3022, 0.2738), (0.3163, 0.2755), (0.3304, 0.2773), (0.3444, 0.2792), (0.3585, 0.2811),
        (0.3722, 0.2834), (0.3849, 0.2866), (0.3954, 0.2912), (0.4020, 0.2977), (0.4038, 0.3057), (0.4012, 0.3140), (0.3956, 0.3224),
        (0.3886, 0.3306), (0.3812, 0.3388), (0.3737, 0.3470), (0.3662, 0.3551), (0.3587, 0.3631), (0.3510, 0.3713), (0.3435, 0.3794),
        (0.3359, 0.3875), (0.3282, 0.3955), (0.3198, 0.4028), (0.3105, 0.4085), (0.2998, 0.4110), (0.2887, 0.4099), (0.2780, 0.4056),
        (0.2687, 0.3992), (0.2615, 0.3915), (0.2561, 0.3829), (0.2522, 0.3738), (0.2489, 0.3646), (0.2461, 0.3552), (0.2436, 0.3458),
        (0.2411, 0.3364), (0.2388, 0.3270), (0.2365, 0.3175), (0.2345, 0.3081), (0.2338, 0.2989), (0.2354, 0.2900), (0.2405, 0.2824),
        (0.2494, 0.2766), (0.2610, 0.2731)
    ]), aspect: 1024.0 / 1536)
    static let cornerToday = Outline(points: points([
        (0.2766, 0.2527), (0.3040, 0.2519), (0.3324, 0.2530), (0.3610, 0.2549), (0.3896, 0.2569), (0.4182, 0.2591), (0.4468, 0.2616),
        (0.4747, 0.2649), (0.5009, 0.2703), (0.5239, 0.2792), (0.5413, 0.2919), (0.5517, 0.3076), (0.5553, 0.3253), (0.5542, 0.3439),
        (0.5499, 0.3625), (0.5425, 0.3806), (0.5315, 0.3978), (0.5176, 0.4143), (0.5023, 0.4305), (0.4863, 0.4465), (0.4699, 0.4622),
        (0.4530, 0.4777), (0.4347, 0.4921), (0.4143, 0.5045), (0.3912, 0.5135), (0.3654, 0.5186), (0.3381, 0.5200), (0.3114, 0.5182),
        (0.2876, 0.5122), (0.2690, 0.5013), (0.2562, 0.4862), (0.2480, 0.4686), (0.2425, 0.4500), (0.2383, 0.4310), (0.2345, 0.4120),
        (0.2308, 0.3930), (0.2272, 0.3740), (0.2235, 0.3549), (0.2200, 0.3358), (0.2172, 0.3169), (0.2166, 0.2983), (0.2209, 0.2813),
        (0.2326, 0.2670), (0.2520, 0.2575)
    ]), aspect: 1024.0 / 1536)
    private static let wardrobeFirst = Outline(points: points([
        (0.218, 0.803), (0.235, 0.749), (0.262, 0.704), (0.292, 0.664), (0.324, 0.628), (0.361, 0.597), (0.385, 0.559), (0.387, 0.504),
        (0.391, 0.444), (0.412, 0.391), (0.445, 0.355), (0.484, 0.339), (0.525, 0.334), (0.566, 0.334), (0.605, 0.328), (0.64, 0.308),
        (0.671, 0.274), (0.701, 0.232), (0.734, 0.195), (0.774, 0.178), (0.81, 0.193), (0.832, 0.241), (0.843, 0.305), (0.847, 0.369),
        (0.84, 0.426), (0.821, 0.472), (0.79, 0.507), (0.753, 0.537), (0.717, 0.565), (0.681, 0.594), (0.646, 0.624), (0.612, 0.653),
        (0.578, 0.684), (0.545, 0.716), (0.512, 0.748), (0.48, 0.781), (0.447, 0.815), (0.413, 0.847), (0.379, 0.878), (0.343, 0.906),
        (0.304, 0.931), (0.266, 0.945), (0.236, 0.923), (0.219, 0.868)
    ]), aspect: 1000.0 / 667)
    private static let wardrobeSecond = Outline(points: points([
        (0.193, 0.773), (0.213, 0.722), (0.242, 0.676), (0.27, 0.631), (0.3, 0.591), (0.336, 0.561), (0.36, 0.523), (0.358, 0.466),
        (0.363, 0.409), (0.389, 0.364), (0.425, 0.33), (0.463, 0.308), (0.503, 0.3), (0.546, 0.306), (0.585, 0.307), (0.616, 0.281),
        (0.644, 0.236), (0.676, 0.192), (0.712, 0.16), (0.748, 0.147), (0.781, 0.16), (0.806, 0.201), (0.822, 0.262), (0.827, 0.33),
        (0.82, 0.392), (0.799, 0.439), (0.766, 0.471), (0.729, 0.496), (0.692, 0.522), (0.656, 0.551), (0.622, 0.583), (0.589, 0.616),
        (0.556, 0.65), (0.523, 0.683), (0.489, 0.714), (0.455, 0.744), (0.42, 0.774), (0.387, 0.807), (0.355, 0.845), (0.323, 0.881),
        (0.286, 0.906), (0.245, 0.91), (0.21, 0.883), (0.192, 0.831)
    ]), aspect: 1000.0 / 667)
    /// Silikonfuge an der Badewanne (`demo-fuge`): das dichteste Stück, sonst wäre der Ausschnitt nur ein Strich.
    static let joint = Outline(points: points([
        (0.713, 0.452), (0.734, 0.453), (0.756, 0.457), (0.777, 0.464), (0.799, 0.473), (0.82, 0.485), (0.839, 0.499), (0.858, 0.516),
        (0.874, 0.534), (0.889, 0.554), (0.902, 0.573), (0.913, 0.593), (0.922, 0.612), (0.928, 0.63), (0.931, 0.648), (0.931, 0.665),
        (0.927, 0.68), (0.92, 0.694), (0.91, 0.705), (0.898, 0.714), (0.882, 0.72), (0.865, 0.723), (0.846, 0.723), (0.826, 0.719),
        (0.805, 0.713), (0.784, 0.705), (0.763, 0.694), (0.742, 0.682), (0.722, 0.669), (0.703, 0.655), (0.686, 0.639), (0.67, 0.622),
        (0.657, 0.603), (0.646, 0.584), (0.637, 0.564), (0.632, 0.545), (0.629, 0.526), (0.629, 0.509), (0.633, 0.493), (0.639, 0.48),
        (0.649, 0.47), (0.661, 0.462), (0.677, 0.456), (0.694, 0.453)
    ]), aspect: 1024.0 / 683)

    private static func points(_ pairs: [(Double, Double)]) -> [CGPoint] { pairs.map { CGPoint(x: $0.0, y: $0.1) } }
}

/// Beispielfotos aus Resources/DemoPhotos (Herkunft in BILDNACHWEISE.md).
enum DemoPhoto {
    static func data(_ name: String) -> Data? {
        Bundle.main.url(forResource: name, withExtension: "jpg").flatMap { try? Data(contentsOf: $0) }
    }

    static func image(_ name: String) -> UIImage? { data(name).flatMap(UIImage.init(data:)) }
}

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

    /// `-shotScroll bottom`: die größte Liste der Seite ganz nach unten rollen.
    static func scrollToBottomIfRequested() {
        guard UserDefaults.standard.string(forKey: "shotScroll") == "bottom" else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
            func scrollViews(_ view: UIView) -> [UIScrollView] {
                ((view as? UIScrollView).map { [$0] } ?? []) + view.subviews.flatMap(scrollViews)
            }
            let visible = windows.flatMap { window in
                scrollViews(window).filter { !$0.isHidden && $0.convert($0.bounds, to: window).intersects(window.bounds) }
            }
            guard let target = visible.max(by: { $0.contentSize.height - $0.bounds.height < $1.contentSize.height - $1.bounds.height }) else { return }
            let bottom = max(-target.adjustedContentInset.top,
                             target.contentSize.height + target.adjustedContentInset.bottom - target.bounds.height)
            target.setContentOffset(CGPoint(x: 0, y: bottom), animated: false)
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

    static func seed(_ demo: MoldAnalysis, today: Bool, context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        for spot in (try? context.fetch(FetchDescriptor<Spot>())) ?? [] { context.delete(spot) }
        for check in (try? context.fetch(FetchDescriptor<SpotCheck>())) ?? [] { context.delete(check) }
        for reading in (try? context.fetch(FetchDescriptor<ClimateReading>())) ?? [] { context.delete(reading) }

        let calendar = Calendar.current
        func daysAgo(_ days: Int) -> Date { calendar.date(byAdding: .day, value: -days, to: .now) ?? .now }
        func add(_ analysis: MoldAnalysis, photo: String, days: Int, outline: Outline, to spot: Spot) {
            let check = SpotCheck(analysis: analysis, photo: DemoPhoto.data(photo), date: daysAgo(days), outline: outline)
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
        joint.doneSteps = ["pro"]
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
        (0.2598, 0.2934), (0.2671, 0.2927), (0.2750, 0.2925), (0.2831, 0.2925), (0.2912, 0.2926), (0.2993, 0.2927), (0.3074, 0.2927),
        (0.3154, 0.2929), (0.3234, 0.2932), (0.3308, 0.2941), (0.3371, 0.2961), (0.3414, 0.2994), (0.3432, 0.3038), (0.3428, 0.3087),
        (0.3407, 0.3137), (0.3376, 0.3186), (0.3339, 0.3234), (0.3299, 0.3281), (0.3258, 0.3327), (0.3216, 0.3373), (0.3171, 0.3418),
        (0.3123, 0.3461), (0.3070, 0.3501), (0.3013, 0.3538), (0.2954, 0.3575), (0.2894, 0.3611), (0.2834, 0.3643), (0.2774, 0.3665),
        (0.2720, 0.3668), (0.2677, 0.3647), (0.2647, 0.3608), (0.2627, 0.3559), (0.2611, 0.3506), (0.2596, 0.3453), (0.2582, 0.3400),
        (0.2567, 0.3347), (0.2553, 0.3294), (0.2538, 0.3241), (0.2524, 0.3188), (0.2510, 0.3135), (0.2498, 0.3082), (0.2493, 0.3032),
        (0.2504, 0.2987), (0.2540, 0.2954)
    ]), aspect: 1024.0 / 1536)
    static let cornerSecond = Outline(points: points([
        (0.2756, 0.2739), (0.2891, 0.2744), (0.3027, 0.2758), (0.3164, 0.2774), (0.3301, 0.2792), (0.3437, 0.2810), (0.3573, 0.2829),
        (0.3706, 0.2851), (0.3830, 0.2882), (0.3932, 0.2927), (0.3996, 0.2990), (0.4013, 0.3067), (0.3988, 0.3148), (0.3934, 0.3230),
        (0.3866, 0.3309), (0.3794, 0.3389), (0.3721, 0.3468), (0.3648, 0.3547), (0.3575, 0.3625), (0.3501, 0.3704), (0.3428, 0.3783),
        (0.3354, 0.3862), (0.3279, 0.3939), (0.3198, 0.4010), (0.3107, 0.4065), (0.3004, 0.4090), (0.2896, 0.4079), (0.2792, 0.4037),
        (0.2702, 0.3975), (0.2632, 0.3900), (0.2579, 0.3817), (0.2541, 0.3729), (0.2509, 0.3639), (0.2482, 0.3548), (0.2458, 0.3457),
        (0.2434, 0.3365), (0.2411, 0.3274), (0.2389, 0.3182), (0.2370, 0.3091), (0.2363, 0.3001), (0.2378, 0.2915), (0.2428, 0.2841),
        (0.2514, 0.2785), (0.2627, 0.2751)
    ]), aspect: 1024.0 / 1536)
    static let cornerToday = Outline(points: points([
        (0.2798, 0.2566), (0.3064, 0.2558), (0.3340, 0.2569), (0.3617, 0.2587), (0.3895, 0.2607), (0.4173, 0.2628), (0.4450, 0.2652),
        (0.4721, 0.2684), (0.4976, 0.2737), (0.5199, 0.2823), (0.5368, 0.2946), (0.5469, 0.3099), (0.5504, 0.3271), (0.5493, 0.3451),
        (0.5451, 0.3632), (0.5379, 0.3808), (0.5273, 0.3975), (0.5138, 0.4135), (0.4989, 0.4292), (0.4834, 0.4447), (0.4675, 0.4600),
        (0.4510, 0.4750), (0.4333, 0.4890), (0.4135, 0.5010), (0.3910, 0.5098), (0.3660, 0.5147), (0.3395, 0.5161), (0.3136, 0.5143),
        (0.2905, 0.5085), (0.2724, 0.4979), (0.2600, 0.4833), (0.2520, 0.4662), (0.2467, 0.4481), (0.2426, 0.4297), (0.2389, 0.4112),
        (0.2353, 0.3928), (0.2318, 0.3743), (0.2282, 0.3558), (0.2248, 0.3373), (0.2221, 0.3189), (0.2215, 0.3009), (0.2257, 0.2843),
        (0.2371, 0.2705), (0.2559, 0.2612)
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

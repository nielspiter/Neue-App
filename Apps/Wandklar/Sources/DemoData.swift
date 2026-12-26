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

    /// Fläche der Zimmerecke auf den drei Beispielfotos, grob am Fensterrahmen abgeschätzt.
    nonisolated static let cornerAreas: [Double] = [110, 220, 600]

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
        for (index, days) in (today ? [14, 7, 0] : [14, 7]).enumerated() {
            add(corner(demo, area: cornerAreas[index]), photo: "demo-ecke-\(index + 1)", days: days, outline: DemoOutline.corner[index], to: growing)
        }

        // 2. Schlafzimmer, hinter dem Schrank: drei Fotos, unverändert, Ursachen-Check gemacht, Vermietung informiert.
        let wardrobe = Spot(room: .bedroom, label: T("demo.spot2"), kind: .mold)
        wardrobe.createdAt = daysAgo(21)
        wardrobe.causeAnswers = ["outer_wall": .yes, "windows_wet": .yes, "laundry": .yes, "furniture": .yes,
                                 "after_rain": .no, "water_above": .no, "summer_too": .no]
        wardrobe.landlordNotifiedAt = daysAgo(19)
        wardrobe.nextCheckAt = daysAgo(-7)
        context.insert(wardrobe)
        for (index, days) in [21, 14, 7].enumerated() {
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
            let done = AiringLog.doneHours(on: daysAgo(days)), wanted = Set(days == 0 ? Array(plan.hours.prefix(2)) : plan.hours)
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
    /// Zimmerecke am Fenster, jedes Mal größer (`demo-ecke-1` bis `-3`).
    static let corner: [Outline] = [cornerFirst, cornerSecond, cornerToday]
    /// Wand hinter dem Kleiderschrank, drei Wochen, gleich groß (`demo-schrank-1` bis `-3`).
    static let wardrobe: [Outline] = [wardrobeFirst, wardrobeSecond, wardrobeThird]

    static let cornerFirst = Outline(points: points([
        (0.589, 0.387), (0.604, 0.394), (0.617, 0.403), (0.629, 0.416), (0.638, 0.431), (0.645, 0.449), (0.648, 0.469), (0.648, 0.492),
        (0.644, 0.515), (0.638, 0.539), (0.63, 0.56), (0.621, 0.579), (0.611, 0.596), (0.6, 0.613), (0.588, 0.629), (0.576, 0.646),
        (0.564, 0.662), (0.551, 0.675), (0.539, 0.682), (0.526, 0.683), (0.513, 0.676), (0.502, 0.664), (0.492, 0.648), (0.483, 0.628),
        (0.475, 0.608), (0.466, 0.587), (0.457, 0.568), (0.449, 0.549), (0.44, 0.53), (0.432, 0.509), (0.425, 0.487), (0.421, 0.465),
        (0.421, 0.444), (0.427, 0.425), (0.437, 0.41), (0.45, 0.399), (0.465, 0.393), (0.48, 0.391), (0.496, 0.391), (0.512, 0.39),
        (0.527, 0.388), (0.543, 0.385), (0.558, 0.383), (0.574, 0.383)
    ]), aspect: 1024.0 / 683)
    static let cornerSecond = Outline(points: points([
        (0.55, 0.294), (0.565, 0.312), (0.583, 0.326), (0.6, 0.339), (0.615, 0.359), (0.626, 0.383), (0.635, 0.409), (0.643, 0.435),
        (0.65, 0.463), (0.656, 0.49), (0.659, 0.519), (0.653, 0.546), (0.642, 0.575), (0.628, 0.599), (0.611, 0.616), (0.592, 0.629),
        (0.574, 0.642), (0.558, 0.664), (0.543, 0.688), (0.525, 0.699), (0.506, 0.695), (0.486, 0.689), (0.467, 0.682), (0.449, 0.667),
        (0.432, 0.649), (0.418, 0.624), (0.411, 0.59), (0.405, 0.556), (0.394, 0.53), (0.383, 0.507), (0.38, 0.48), (0.388, 0.455),
        (0.398, 0.429), (0.405, 0.402), (0.407, 0.372), (0.407, 0.342), (0.411, 0.313), (0.422, 0.291), (0.439, 0.278), (0.457, 0.267),
        (0.476, 0.261), (0.495, 0.264), (0.514, 0.27), (0.533, 0.278)
    ]), aspect: 1024.0 / 683)
    static let cornerToday = Outline(points: points([
        (0.643, 0.218), (0.676, 0.232), (0.709, 0.254), (0.741, 0.286), (0.768, 0.325), (0.781, 0.37), (0.78, 0.419), (0.771, 0.47),
        (0.76, 0.521), (0.752, 0.572), (0.743, 0.622), (0.735, 0.673), (0.725, 0.722), (0.712, 0.772), (0.695, 0.819), (0.675, 0.862),
        (0.649, 0.895), (0.619, 0.915), (0.584, 0.917), (0.549, 0.899), (0.525, 0.863), (0.507, 0.82), (0.485, 0.784), (0.453, 0.761),
        (0.421, 0.738), (0.397, 0.704), (0.38, 0.66), (0.369, 0.61), (0.362, 0.557), (0.357, 0.504), (0.354, 0.453), (0.35, 0.404),
        (0.344, 0.352), (0.335, 0.292), (0.328, 0.235), (0.336, 0.194), (0.363, 0.183), (0.401, 0.189), (0.44, 0.197), (0.475, 0.201),
        (0.509, 0.203), (0.543, 0.204), (0.576, 0.206), (0.61, 0.21)
    ]), aspect: 1024.0 / 683)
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
    private static let wardrobeThird = Outline(points: points([
        (0.211, 0.797), (0.228, 0.741), (0.249, 0.691), (0.276, 0.648), (0.309, 0.613), (0.347, 0.584), (0.375, 0.549), (0.381, 0.495),
        (0.386, 0.434), (0.407, 0.378), (0.439, 0.34), (0.477, 0.324), (0.518, 0.322), (0.559, 0.322), (0.598, 0.317), (0.633, 0.298),
        (0.663, 0.262), (0.693, 0.217), (0.727, 0.18), (0.765, 0.17), (0.8, 0.188), (0.826, 0.231), (0.839, 0.29), (0.841, 0.356),
        (0.831, 0.418), (0.809, 0.466), (0.778, 0.499), (0.742, 0.526), (0.705, 0.551), (0.669, 0.579), (0.635, 0.609), (0.601, 0.64),
        (0.567, 0.672), (0.534, 0.706), (0.502, 0.74), (0.469, 0.775), (0.437, 0.808), (0.403, 0.841), (0.369, 0.872), (0.333, 0.899),
        (0.296, 0.923), (0.257, 0.935), (0.223, 0.913), (0.205, 0.857)
    ]), aspect: 1000.0 / 667)
    /// Silikonfuge an der Badewanne (`demo-fuge`).
    static let joint = Outline(points: points([
        (0.167, 0.27), (0.194, 0.261), (0.237, 0.28), (0.281, 0.303), (0.319, 0.322), (0.353, 0.339), (0.385, 0.353), (0.418, 0.368),
        (0.452, 0.384), (0.487, 0.4), (0.523, 0.417), (0.56, 0.435), (0.596, 0.453), (0.632, 0.47), (0.668, 0.487), (0.702, 0.503),
        (0.736, 0.518), (0.769, 0.534), (0.803, 0.551), (0.841, 0.573), (0.881, 0.601), (0.91, 0.636), (0.908, 0.675), (0.876, 0.689),
        (0.836, 0.684), (0.799, 0.67), (0.764, 0.651), (0.731, 0.628), (0.697, 0.605), (0.663, 0.583), (0.628, 0.563), (0.592, 0.543),
        (0.557, 0.524), (0.522, 0.506), (0.487, 0.488), (0.452, 0.469), (0.417, 0.451), (0.384, 0.433), (0.35, 0.414), (0.316, 0.396),
        (0.28, 0.378), (0.242, 0.362), (0.202, 0.345), (0.172, 0.315)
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

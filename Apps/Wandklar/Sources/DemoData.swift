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

    /// Der Beispiel-Befund spricht von einer Zimmerecke. Als Kontrollfoto der Stelle im Bad (`-shotRecheck YES`) braucht er andere Schritte.
    nonisolated static func adapted(_ analysis: MoldAnalysis, isDemo: Bool, target: Spot?) -> MoldAnalysis {
        #if DEBUG
        guard isDemo, UserDefaults.standard.bool(forKey: "shotRecheck"), target != nil else { return analysis }
        return bath(analysis)
        #else
        return analysis
        #endif
    }

    nonisolated static func bath(_ analysis: MoldAnalysis) -> MoldAnalysis {
        var bath = analysis
        bath.finding.title = T("demo.spot2.title")
        bath.finding.summary = T("demo.spot2.title") + "."
        bath.finding.look = ""
        bath.immediateSteps = [T("demo.step.air"), T("demo.step.shower")]
        bath.defectDescription = ""
        return bath
    }

    @MainActor private static var seeded = false

    /// Legt die Beispielstellen an und ersetzt dabei alle vorhandenen Daten: Die Fotos laufen nacheinander auf einer Installation.
    /// `-seedToday YES`: Im Bad ist das heutige Kontrollfoto schon gemacht.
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

        // 1. Bad, Silikonfuge: von Woche zu Woche größer, das nächste Kontrollfoto ist heute dran.
        let joint = Spot(room: .bathroom, label: T("demo.spot2"), kind: .mold)
        joint.createdAt = daysAgo(14)
        joint.nextCheckAt = daysAgo(today ? -7 : 0)
        context.insert(joint)
        for (index, days) in (today ? [14, 7, 0] : [14, 7]).enumerated() {
            var analysis = bath(demo)
            analysis.areaCm2 = [140, 280, 560][index]
            add(analysis, photo: "demo-bad-\(index + 1)", days: days, outline: DemoOutline.bath[index], to: joint)
        }

        // 2. Schlafzimmer-Ecke: drei Fotos, unverändert, Ursachen-Check gemacht, Vermietung informiert.
        let corner = Spot(room: .bedroom, label: T("demo.spot1"), kind: .mold)
        corner.createdAt = daysAgo(21)
        corner.causeAnswers = ["outer_wall": .yes, "windows_wet": .yes, "laundry": .yes, "furniture": .yes,
                               "after_rain": .no, "water_above": .no, "summer_too": .no]
        corner.landlordNotifiedAt = daysAgo(19)
        corner.nextCheckAt = daysAgo(-7)
        context.insert(corner)
        for (index, days) in [21, 14, 7].enumerated() {
            add(demo, photo: "demo-ecke-\(index + 1)", days: days, outline: DemoOutline.wallCorner[index], to: corner)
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
        add(ceilingAnalysis, photo: "demo-decke", days: 40, outline: DemoOutline.ceiling, to: ceiling)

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
    /// Zimmerecke auf dem Beispielfoto `demo-scan`.
    static let scan = Outline(points: points([(0.70, 0.42), (0.735, 0.37), (0.79, 0.375), (0.825, 0.43), (0.838, 0.55), (0.83, 0.70),
                                              (0.80, 0.80), (0.745, 0.81), (0.70, 0.74), (0.683, 0.60)]), aspect: 1200.0 / 745)
    /// Silikonfuge im Bad, drei Wochen, jedes Mal größer (`demo-bad-1` bis `-3`).
    static let bath: [Outline] = [bathFirst, bathSecond, bathToday]
    /// Zimmerecke, drei Wochen, gleich groß (`demo-ecke-1` bis `-3`).
    static let wallCorner: [Outline] = [cornerFirst, cornerSecond, cornerThird]

    static let bathFirst = Outline(points: points([
        (0.689, 0.242), (0.708, 0.235), (0.729, 0.231), (0.75, 0.231), (0.768, 0.237), (0.785, 0.249), (0.801, 0.268), (0.814, 0.29),
        (0.821, 0.312), (0.822, 0.337), (0.817, 0.365), (0.809, 0.393), (0.799, 0.417), (0.787, 0.434), (0.772, 0.448), (0.756, 0.463),
        (0.742, 0.481), (0.733, 0.506), (0.727, 0.535), (0.72, 0.564), (0.71, 0.589), (0.697, 0.608), (0.681, 0.625), (0.663, 0.637),
        (0.645, 0.645), (0.626, 0.648), (0.604, 0.646), (0.584, 0.639), (0.569, 0.627), (0.559, 0.608), (0.552, 0.583), (0.549, 0.554),
        (0.55, 0.526), (0.554, 0.498), (0.563, 0.468), (0.574, 0.439), (0.584, 0.41), (0.595, 0.382), (0.607, 0.353), (0.619, 0.326),
        (0.632, 0.303), (0.645, 0.283), (0.658, 0.266), (0.673, 0.253)
    ]), aspect: 820.0 / 541)
    static let bathSecond = Outline(points: points([
        (0.729, 0.209), (0.76, 0.205), (0.794, 0.208), (0.822, 0.219), (0.844, 0.24), (0.862, 0.27), (0.87, 0.302), (0.868, 0.337),
        (0.857, 0.374), (0.841, 0.405), (0.819, 0.425), (0.793, 0.439), (0.771, 0.46), (0.758, 0.494), (0.748, 0.535), (0.734, 0.571),
        (0.714, 0.599), (0.69, 0.623), (0.659, 0.641), (0.617, 0.65), (0.568, 0.654), (0.521, 0.655), (0.478, 0.657), (0.437, 0.657),
        (0.403, 0.649), (0.378, 0.629), (0.36, 0.601), (0.352, 0.57), (0.356, 0.537), (0.37, 0.503), (0.392, 0.474), (0.426, 0.459),
        (0.468, 0.45), (0.507, 0.438), (0.539, 0.419), (0.567, 0.395), (0.592, 0.368), (0.613, 0.333), (0.631, 0.293), (0.651, 0.26),
        (0.675, 0.237), (0.701, 0.22)
    ]), aspect: 820.0 / 541)
    static let bathToday = Outline(points: points([
        (0.78, 0.074), (0.835, 0.058), (0.888, 0.063), (0.932, 0.101), (0.963, 0.163), (0.972, 0.25), (0.961, 0.336), (0.929, 0.394),
        (0.885, 0.433), (0.836, 0.445), (0.79, 0.458), (0.764, 0.507), (0.739, 0.562), (0.706, 0.604), (0.659, 0.636), (0.58, 0.648),
        (0.488, 0.651), (0.389, 0.654), (0.293, 0.654), (0.206, 0.655), (0.137, 0.643), (0.099, 0.604), (0.085, 0.555), (0.088, 0.506),
        (0.115, 0.466), (0.177, 0.448), (0.256, 0.44), (0.336, 0.437), (0.415, 0.433), (0.484, 0.419), (0.544, 0.392), (0.589, 0.338),
        (0.627, 0.274), (0.662, 0.208), (0.698, 0.148), (0.737, 0.104)
    ]), aspect: 820.0 / 541)
    private static let cornerFirst = Outline(points: points([
        (0.53, 0.174), (0.555, 0.174), (0.581, 0.179), (0.606, 0.189), (0.627, 0.205), (0.643, 0.228), (0.657, 0.256), (0.668, 0.29),
        (0.678, 0.329), (0.685, 0.376), (0.69, 0.429), (0.692, 0.484), (0.693, 0.534), (0.693, 0.579), (0.691, 0.621), (0.686, 0.66),
        (0.676, 0.696), (0.662, 0.729), (0.643, 0.76), (0.621, 0.786), (0.597, 0.805), (0.57, 0.817), (0.539, 0.823), (0.508, 0.822),
        (0.48, 0.817), (0.454, 0.808), (0.43, 0.794), (0.408, 0.773), (0.391, 0.743), (0.379, 0.698), (0.37, 0.641), (0.365, 0.581),
        (0.362, 0.526), (0.362, 0.478), (0.364, 0.433), (0.368, 0.39), (0.376, 0.35), (0.387, 0.313), (0.401, 0.278), (0.417, 0.248),
        (0.436, 0.222), (0.457, 0.203), (0.481, 0.188), (0.506, 0.179)
    ]), aspect: 640.0 / 595)
    private static let cornerSecond = Outline(points: points([
        (0.54, 0.203), (0.564, 0.203), (0.588, 0.206), (0.612, 0.215), (0.633, 0.229), (0.649, 0.25), (0.664, 0.276), (0.675, 0.308),
        (0.686, 0.345), (0.694, 0.389), (0.701, 0.44), (0.705, 0.492), (0.708, 0.54), (0.709, 0.582), (0.709, 0.623), (0.705, 0.66),
        (0.698, 0.694), (0.685, 0.727), (0.668, 0.757), (0.648, 0.783), (0.626, 0.802), (0.6, 0.814), (0.571, 0.821), (0.542, 0.822),
        (0.515, 0.818), (0.49, 0.81), (0.466, 0.798), (0.445, 0.779), (0.428, 0.751), (0.414, 0.708), (0.404, 0.655), (0.397, 0.598),
        (0.392, 0.546), (0.39, 0.5), (0.39, 0.457), (0.393, 0.416), (0.399, 0.378), (0.408, 0.342), (0.42, 0.308), (0.435, 0.278),
        (0.451, 0.253), (0.471, 0.234), (0.493, 0.219), (0.517, 0.209)
    ]), aspect: 640.0 / 595)
    private static let cornerThird = Outline(points: points([
        (0.533, 0.199), (0.557, 0.199), (0.583, 0.203), (0.607, 0.213), (0.628, 0.228), (0.644, 0.25), (0.658, 0.277), (0.67, 0.31),
        (0.68, 0.348), (0.687, 0.394), (0.693, 0.447), (0.697, 0.5), (0.698, 0.55), (0.699, 0.593), (0.697, 0.635), (0.693, 0.673),
        (0.684, 0.708), (0.671, 0.741), (0.653, 0.772), (0.632, 0.798), (0.608, 0.817), (0.582, 0.829), (0.552, 0.835), (0.521, 0.836),
        (0.493, 0.831), (0.468, 0.822), (0.444, 0.809), (0.423, 0.789), (0.405, 0.76), (0.392, 0.716), (0.383, 0.66), (0.377, 0.601),
        (0.373, 0.548), (0.372, 0.501), (0.373, 0.456), (0.377, 0.414), (0.384, 0.375), (0.394, 0.338), (0.407, 0.304), (0.423, 0.273),
        (0.441, 0.248), (0.461, 0.229), (0.484, 0.214), (0.509, 0.204)
    ]), aspect: 640.0 / 595)
    /// Wasserfleck an der Decke (`demo-decke`).
    static let ceiling = Outline(points: points([
        (0.396, 0.204), (0.436, 0.195), (0.479, 0.194), (0.522, 0.198), (0.563, 0.205), (0.604, 0.217), (0.645, 0.233), (0.683, 0.253),
        (0.716, 0.275), (0.745, 0.302), (0.77, 0.332), (0.79, 0.364), (0.804, 0.399), (0.813, 0.437), (0.816, 0.478), (0.814, 0.519),
        (0.807, 0.559), (0.796, 0.595), (0.779, 0.631), (0.758, 0.664), (0.734, 0.695), (0.706, 0.725), (0.674, 0.753), (0.639, 0.778),
        (0.603, 0.795), (0.563, 0.805), (0.521, 0.808), (0.478, 0.807), (0.437, 0.8), (0.396, 0.787), (0.355, 0.769), (0.317, 0.747),
        (0.283, 0.722), (0.254, 0.696), (0.229, 0.667), (0.208, 0.635), (0.193, 0.6), (0.185, 0.562), (0.182, 0.521), (0.184, 0.48),
        (0.191, 0.441), (0.203, 0.404), (0.22, 0.37), (0.242, 0.337), (0.266, 0.306), (0.294, 0.276), (0.325, 0.246), (0.36, 0.221)
    ]), aspect: 640.0 / 480)

    private static func points(_ pairs: [(Double, Double)]) -> [CGPoint] { pairs.map { CGPoint(x: $0.0, y: $0.1) } }
}

/// Beispielfotos aus Resources/DemoPhotos (Herkunft in BILDNACHWEISE.md).
enum DemoPhoto {
    static func data(_ name: String) -> Data? {
        Bundle.main.url(forResource: name, withExtension: "jpg").flatMap { try? Data(contentsOf: $0) }
    }

    static func image(_ name: String) -> UIImage? { data(name).flatMap(UIImage.init(data:)) }
}

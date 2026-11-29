import SwiftUI
import SwiftData
import PhotoCore

/// Nur für automatische Bildschirmfotos in der CI (Startargumente, z. B. `-seedDemo YES -startTab timeline`).
/// Im normalen Betrieb ohne Wirkung.
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
    static var showGuide: Bool { UserDefaults.standard.bool(forKey: "showGuide") }

    static func seedIfRequested(context: ModelContext, planStore: PlanStore, badges: BadgeStore) {
        guard UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        let existing = (try? context.fetchCount(FetchDescriptor<HairCheck>())) ?? 0
        guard existing == 0 else { return }
        let calendar = Calendar.current
        let start = calendar.date(byAdding: .day, value: -58, to: .now) ?? .now
        let year = calendar.component(.year, from: .now) - 34
        var plan = HairPlan.make(
            from: OnboardingAnswers(values: [
                "concern": "temples", "sex": "male", "birthYear": String(year), "onset": "years",
                "family": "yes", "hairType": "straight", "washes": "4", "care": "massage", "rhythm": "4"
            ]),
            now: start
        )
        // Drei Checks mit ruhiger, realistischer Entwicklung (Ansatz stabil, Oberkopf leicht besser).
        let steps: [(days: Int, hairline: Double, top: Double, crown: Double)] = [
            (-58, 5, 5.5, 6.5),
            (-30, 5, 6, 6.5),
            (-2, 5.5, 6.5, 7)
        ]
        var lastAnalysis: HairAnalysis?
        for (index, step) in steps.enumerated() {
            let analysis = HairAnalysis(
                usable: true, issue: "none", confidence: "medium", scale: "norwood",
                stageLow: 2, stageHigh: 3,
                densityIndex: (step.hairline + step.top + step.crown) / 3,
                zones: [
                    ZoneRating(zone: "hairline", density: step.hairline, comment: T("demo.zone.hairline")),
                    ZoneRating(zone: "top", density: step.top, comment: T("demo.zone.top")),
                    ZoneRating(zone: "crown", density: step.crown, comment: T("demo.zone.crown"))
                ],
                pattern: T("demo.pattern"), hairType: T("demo.hairType"),
                scalp: "healthy", scalpNote: "",
                carePlan: [
                    CareSuggestion(title: T("demo.care.1"), detail: T("demo.care.1.d"), reason: T("demo.care.1.r"), frequency: "daily"),
                    CareSuggestion(title: T("demo.care.2"), detail: T("demo.care.2.d"), reason: T("demo.care.2.r"), frequency: "per_wash"),
                    CareSuggestion(title: T("demo.care.3"), detail: T("demo.care.3.d"), reason: T("demo.care.3.r"), frequency: "weekly")
                ],
                changeVsPrevious: index > 0 ? T("demo.change") : "",
                comparable: index > 0 ? "yes" : "first", comparableNote: "",
                seeDoctor: false, doctorReason: "",
                summary: T("demo.summary"), note: ""
            )
            lastAnalysis = analysis
            let date = calendar.date(byAdding: .day, value: step.days, to: .now) ?? .now
            let photos = HairZone.allCases.map { zone -> Data? in
                let density: Double = zone == .hairline ? step.hairline : zone == .top ? step.top : step.crown
                // Hinterkopf: echtes, gemeinfreies Foto (kein Gesicht), immer derselbe Kopf, damit die Zeitreise stimmig ist.
                if zone == .crown, let real = demoPhoto("demo-haar-lang") { return real }
                return DemoArt.hair(zone: zone, density: density, seed: index).jpegData(compressionQuality: 0.8)
            }
            context.insert(HairCheck(date: date, photo: photos[0], extraPhotos: photos.dropFirst().compactMap { $0 }, analysis: analysis))
        }
        if let lastAnalysis { plan.adopt(lastAnalysis.carePlan) }
        planStore.plan = plan
        // Pflege der letzten Tage abgehakt (heute noch nicht alles).
        for day in 0...9 {
            let date = calendar.date(byAdding: .day, value: -day, to: .now) ?? .now
            for item in plan.routine where item.isDaily && (day > 0 || item.id == "massage") {
                context.insert(CareLog(date: date, itemID: item.id))
            }
            if day % 2 == 1, let weekly = plan.routine.first(where: { !$0.isDaily }) {
                context.insert(CareLog(date: date, itemID: weekly.id))
            }
        }
        context.insert(Treatment(name: T("demo.treatment"), start: calendar.date(byAdding: .day, value: -40, to: .now) ?? .now))
        try? context.save()
        Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
        badges.justUnlocked = nil
    }

    /// Echte Beispielfotos (CC0, Quelle in `Resources/DemoPhotos/QUELLEN.md`), verkleinert wie ein gespeicherter Check.
    private static func demoPhoto(_ name: String) -> Data? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "jpg"),
              let data = try? Data(contentsOf: url), let image = UIImage(data: data) else { return nil }
        return ImagePrep.resized(image, maxSide: 1024).jpegData(compressionQuality: 0.75)
    }
}

/// Gezeichnete Haar-Ansicht als Platzhalter-Foto für Bildschirmfotos (keine echten Fotos im Repo).
enum DemoArt {
    static func hair(zone: HairZone, density: Double, seed: Int, size: CGSize = CGSize(width: 600, height: 800)) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            let cg = context.cgContext
            let w = size.width, h = size.height
            // Hintergrund und Kopfhaut
            UIColor(red: 0.93, green: 0.90, blue: 0.88, alpha: 1).setFill()
            cg.fill(CGRect(origin: .zero, size: size))
            UIColor(red: 0.89, green: 0.74, blue: 0.64, alpha: 1).setFill()
            let head = CGRect(x: w * 0.1, y: zone == .hairline ? h * 0.18 : h * 0.08, width: w * 0.8, height: h * 0.9)
            cg.fillEllipse(in: head)
            // Haare: kurze Striche, Anzahl nach Dichte; beim Ansatz bleibt Stirn frei (Ecken je nach Dichte).
            var generator = SeededGenerator(seed: UInt64(seed * 31 + zone.photoIndex * 7 + 1))
            let count = Int(220 + density * 140)
            UIColor(red: 0.30, green: 0.20, blue: 0.14, alpha: 0.85).setStroke()
            cg.setLineWidth(3)
            cg.setLineCap(.round)
            for _ in 0..<count {
                let x = CGFloat.random(in: head.minX...head.maxX, using: &generator)
                let y = CGFloat.random(in: head.minY...head.maxY, using: &generator)
                let dx = (x - head.midX) / (head.width / 2), dy = (y - head.midY) / (head.height / 2)
                guard dx * dx + dy * dy < 0.92 else { continue }
                if zone == .hairline {
                    // Stirn unten frei, Ecken links und rechts je nach Dichte zurückgesetzt.
                    let recede = CGFloat(10 - density) * 0.035
                    let limit = head.minY + head.height * (0.55 - abs(dx) * 0.1 - (abs(dx) > 0.4 ? recede * 3 : 0))
                    if y > limit { continue }
                } else if zone == .crown {
                    // Lichtere Mitte am Wirbel
                    let r = sqrt(dx * dx + dy * dy)
                    if r < 0.2 * CGFloat(10 - density) / 5, Double.random(in: 0...1, using: &generator) < 0.7 { continue }
                } else {
                    // Scheitel in der Mitte
                    if abs(dx) < 0.03 { continue }
                }
                let angle = atan2(dy, dx) + .pi / 2 + CGFloat.random(in: -0.4...0.4, using: &generator)
                let length: CGFloat = 18
                cg.move(to: CGPoint(x: x, y: y))
                cg.addLine(to: CGPoint(x: x + cos(angle) * length, y: y + sin(angle) * length))
                cg.strokePath()
            }
        }
    }
}

/// Einfacher, wiederholbarer Zufall (gleiche Bilder bei jedem Lauf).
struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed == 0 ? 0x9E3779B97F4A7C15 : seed }
    mutating func next() -> UInt64 {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return state
    }
}

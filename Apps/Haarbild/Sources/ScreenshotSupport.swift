import SwiftUI
import SwiftData
import PhotoCore

/// Nur für automatische Bildschirmfotos in der CI (Startargumente, z. B. `-seedDemo YES -startTab timeline`).
/// Im normalen Betrieb ohne Wirkung.
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
    static var showGuide: Bool { UserDefaults.standard.bool(forKey: "showGuide") }
    /// Läuft gerade das Bildschirmfoto-Werkzeug? In der ausgelieferten App immer `false`.
    static var isShot: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "shotScan")
        #else
        return false
        #endif
    }
    /// Nur für das Bildschirmfoto-Werkzeug: Kamera statt Zustimmung oder Ergebnis zeigen. Greift nur in Test-Builds
    /// und nur, wenn alle drei Startargumente gesetzt sind (`-shotScan YES -shotConsent YES -shotCamera YES`).
    /// In der App aus dem App Store oder TestFlight (Release) ist es immer aus.
    static var showCamera: Bool { showCamera(defaults: .standard) }

    /// Beispieldaten nur in Test-Builds, damit sie nie zwischen echten Checks landen.
    private static var isSeeding: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "seedDemo")
        #else
        return false
        #endif
    }

    /// Leerer Stand direkt nach dem Fragebogen (`-seedEmpty YES`), nur in Test-Builds.
    private static var isEmptyShot: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "seedEmpty")
        #else
        return false
        #endif
    }

    /// Je Start nur einmal vorbereiten (die Funktion wird von zwei Seiten gerufen).
    private static var didSeed = false

    static func showCamera(defaults: UserDefaults) -> Bool {
        #if DEBUG
        return defaults.bool(forKey: "shotCamera") && defaults.bool(forKey: "shotScan") && defaults.bool(forKey: "shotConsent")
        #else
        return false
        #endif
    }

    static func seedIfRequested(context: ModelContext, planStore: PlanStore, badges: BadgeStore) {
        guard isSeeding || isEmptyShot, !didSeed else { return }
        didSeed = true
        // Jedes Foto beginnt frisch, sonst stünden Beispieltexte noch in der Sprache des vorigen Fotos.
        for item in (try? context.fetch(FetchDescriptor<HairCheck>())) ?? [] { context.delete(item) }
        for item in (try? context.fetch(FetchDescriptor<CareLog>())) ?? [] { context.delete(item) }
        for item in (try? context.fetch(FetchDescriptor<Treatment>())) ?? [] { context.delete(item) }
        try? context.save()
        badges.reset()
        guard isSeeding else {
            planStore.plan = HairPlan.make(from: OnboardingAnswers(values: ["concern": "general", "washes": "3"]))
            return
        }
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
        // Drei Checks, eine stimmige Geschichte: kleine Schwankungen unter der Schwelle, also überall „kein deutlicher Unterschied“.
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
                changeVsPrevious: "",
                comparable: index > 0 ? "yes" : "first", comparableNote: "",
                seeDoctor: false, doctorReason: "",
                summary: T("demo.summary"), note: ""
            )
            lastAnalysis = analysis
            let date = calendar.date(byAdding: .day, value: step.days, to: .now) ?? .now
            let photos = HairZone.allCases.map { zone in
                DemoArt.hair(zone: zone, earlier: index == 0).jpegData(compressionQuality: 0.8)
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
}

/// Gezeichnete Haar-Ansichten für Bildschirmfotos und das Beispiel-Ergebnis (selbst erzeugt, keine echten Personen).
enum DemoArt {
    static func hair(zone: HairZone, earlier: Bool) -> UIImage {
        let name: String
        switch zone {
        case .hairline: name = earlier ? "demo-ansatz-frueher" : "demo-scan"
        case .top: name = earlier ? "demo-oberkopf-frueher" : "demo-oberkopf"
        case .crown: name = earlier ? "demo-wirbel-frueher" : "demo-wirbel"
        }
        guard let url = Bundle.main.url(forResource: name, withExtension: "jpg"),
              let image = UIImage(contentsOfFile: url.path) else {
            return ImagePrep.placeholder(color: .darkGray)
        }
        return image
    }
}

import SwiftUI
import SwiftData
import PhotoCore

/// Nur für automatische Bildschirmfotos in der CI (Startargumente, z. B. `-seedDemo YES -startTab timeline`).
/// Im normalen Betrieb ohne Wirkung.
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
    static var showGuide: Bool { UserDefaults.standard.bool(forKey: "showGuide") }
    /// Öffnet auf der Seite „Vergleich“ gleich die große Naht (`-shotCompare YES`).
    static var showCompare: Bool { UserDefaults.standard.bool(forKey: "shotCompare") }
    /// Öffnet unter „Ich“ eine Unterseite (`-shotProfilePage care` oder `data`).
    static var profilePage: String? { UserDefaults.standard.string(forKey: "shotProfilePage") }
    /// Antwort auf dem Blatt vor der Kamera (`-shotGuide wet` oder `cut`).
    nonisolated static var guideAnswer: String? { shotValue("shotGuide") }
    /// Ergebnis nach Schneiden, Färben oder Rasieren (`-shotResult newStart`), unsicheres Foto (`weak`), zu schlechtes Startbild
    /// (`badStart`) oder dasselbe ohne Vergleich gesichert (`noStart`).
    nonisolated static var resultCase: String? { shotValue("shotResult") }
    nonisolated static var keepsWithoutStart: Bool { resultCase == "noStart" }
    /// Vorausgefüllte Frage im Nachfragen-Blatt (`-shotAsk YES`), damit der Hinweis auf die Praxis zu sehen ist.
    nonisolated static var askText: String { shotValue("shotAsk").map { $0 == "loss" ? T("demo.ask.loss") : T("demo.ask") } ?? "" }

    nonisolated private static func shotValue(_ key: String) -> String? {
        #if DEBUG
        return UserDefaults.standard.string(forKey: key)
        #else
        return nil
        #endif
    }

    /// Beispiel-Ergebnis für besondere Bildschirmfotos anpassen. In der echten App unverändert.
    nonisolated static func shotAnalysis(_ analysis: HairAnalysis) -> HairAnalysis {
        guard let resultCase, resultCase != "newStart" else { return analysis }
        var result = analysis
        result.capture = resultCase == "weak" ? "partly" : "poor"
        result.captureIssues = ["wet", "uneven_light"]
        return result
    }

    /// Öffnet auf „Vergleich“ den neuesten Check (`-shotDetail YES`) oder ein Blatt (`-shotSheet import` oder `treat`).
    nonisolated static var showDetail: Bool { shotValue("shotDetail") != nil }
    nonisolated static var sheet: String? { shotValue("shotSheet") }

    /// Rollt die Pflege-Seite gleich bis zur Haarstruktur (`-shotCareType YES`).
    static var scrollsToHairType: Bool { UserDefaults.standard.bool(forKey: "shotCareType") }

    /// Rollt „Heute“ gleich bis zur Pflege (`-shotScrollCare YES`).
    static var scrollsToCare: Bool { UserDefaults.standard.bool(forKey: "shotScrollCare") }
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

    /// Auf den Seiten liegen erzeugte Beispielfotos: Dann steht der Hinweis darunter (`SampleNote`). In der echten App immer `false`.
    static var showsSamples: Bool { isSeeding }

    /// Leerer Stand direkt nach dem Fragebogen (`-seedEmpty YES`), nur in Test-Builds.
    private static var isEmptyShot: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "seedEmpty")
        #else
        return false
        #endif
    }

    /// Nur das Startbild von vor zwei Tagen (`-seedStart YES`).
    private static var startOnly: Bool { UserDefaults.standard.bool(forKey: "seedStart") }
    /// Der Ansatz war früher sichtbar dichter (`-seedThinner YES`): Das Ergebnis meldet dann eine Veränderung.
    static var thinner: Bool { UserDefaults.standard.bool(forKey: "seedThinner") }

    /// Verbrauchte Gratis-Checks passend zu den Beispieldaten; sonst `nil` (dann gilt der echte Zähler).
    static var sampleFreeUsed: Int? {
        // Beim Ergebnis und in der Kamera entsteht der dritte Check gerade erst.
        if isSeeding { return startOnly ? 1 : isShot ? AppRecipe.freeChecks - 1 : AppRecipe.freeChecks }
        return isEmptyShot ? 0 : nil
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
        let start = calendar.date(byAdding: .day, value: startOnly ? -2 : thinner ? -86 : -58, to: .now) ?? .now
        let year = calendar.component(.year, from: .now) - 34
        var plan = HairPlan.make(
            from: OnboardingAnswers(values: [
                "concern": "temples", "sex": "male", "birthYear": String(year), "onset": "years",
                "family": "yes", "hairType": "wavy", "washes": "4", "care": "massage", "rhythm": "4"
            ]),
            now: start
        )
        // Drei Checks, eine stimmige Geschichte: kleine Schwankungen unter der Schwelle, also überall „kein Unterschied“.
        var steps: [(days: Int, hairline: Double, top: Double, crown: Double)] = [
            (-58, thinner ? 9.5 : 6, 5.5, 6.5),
            (-30, thinner ? 5.5 : 6, 6, 6.5),
            (-2, 5.5, 6.5, 7)
        ]
        // Eine Veränderung ist frühestens mit dem vierten Check sicher: davor zwei dichte, danach zwei lichtere.
        if thinner { steps = [(-86, 9.5, 6, 6.5), (-58, 9.5, 6, 6.5), (-30, 5.5, 6, 6.5), (-2, 5.5, 6.5, 7)] }
        // Bei jedem Check anderes Haar (`-seedRestarts YES`): Es kommt nie ein Vergleich zustande.
        let restarts = shotValue("seedRestarts") != nil
        if restarts { steps[0].hairline = 8.5 }
        if startOnly {
            steps = [(-2, 6, 5.5, 6.5)]
        } else if isShot {
            // Das neue Ergebnis ist hier selbst der dritte Check, vier Wochen nach dem zweiten.
            steps.removeLast()
        }
        // Das neueste Foto zählt nicht mit (`-seedOut YES`): ungleiches Licht, schiefer Winkel.
        let isOut = shotValue("seedOut") != nil
        var lastAnalysis: HairAnalysis?
        for (index, step) in steps.enumerated() {
            var analysis = HairAnalysis(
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
                    CareSuggestion(title: T("demo.care.1"), detail: T("demo.care.1.d"), reason: T("demo.care.1.r"), frequency: "weekly"),
                    CareSuggestion(title: T("demo.care.2"), detail: T("demo.care.2.d"), reason: T("demo.care.2.r"), frequency: "per_wash"),
                    CareSuggestion(title: T("demo.care.3"), detail: T("demo.care.3.d"), reason: T("demo.care.3.r"), frequency: "weekly")
                ],
                changeVsPrevious: "",
                comparable: index == 0 ? "first" : shotValue("seedWeak") != nil ? "partly" : "yes", comparableNote: "",
                seeDoctor: false, doctorReason: "",
                summary: T("demo.summary"), note: ""
            )
            let isOutNow = isOut && index == steps.count - 1
            if isOutNow {
                analysis.comparable = "no"
                analysis.capture = "poor"
                analysis.captureIssues = ["uneven_light", "angle"]
            }
            lastAnalysis = analysis
            let date = calendar.date(byAdding: .day, value: step.days, to: .now) ?? .now
            let photos = HairZone.allCases.map { zone -> Data? in
                DemoArt.hair(zone: zone, step: thinner ? max(index - 1, 0) : index, steady: !thinner && !restarts && !isOutNow).jpegData(compressionQuality: 0.8)
            }
            let check = HairCheck(date: date, photo: photos[0], extraPhotos: photos.dropFirst().compactMap { $0 }, analysis: analysis)
            // Angetippter Ausfall (`-seedSymptom YES`) oder eine Frage aus einem älteren Check (`-seedSymptom old`) oder eine offene Frage nach Ausfall (`-seedSymptom asked`): der Hinweis auf die Praxis auf „Heute“ und in der Einzelansicht.
            if index == steps.count - 1, let seed = shotValue("seedSymptom") { check.symptoms = Symptom.raw(seed == "old" ? [.pain, .sudden] : seed == "asked" ? [.lossAsked] : [.loss]) }
            if restarts, index > 0 {
                check.changes = HairChange.coloured.rawValue
                check.role = HairCheck.Role.newStart.rawValue
            }
            // Nach dem Schneiden ohne neues Startbild (`-seedCut YES`): das Angebot in der Einzelansicht.
            if index == steps.count - 1, shotValue("seedCut") != nil { check.changes = HairChange.cut.rawValue }
            context.insert(check)
        }
        if let lastAnalysis { plan.adopt(lastAnalysis.carePlan) }
        planStore.plan = plan
        // Pflege seit dem Startbild abgehakt, mit einzelnen Lücken (heute noch nicht alles).
        for day in 0...(startOnly ? 2 : 57) where day < 10 || day % 9 != 4 {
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

/// Haar-Ansichten für Begrüßung, Bezahlseite und Beispiel-Ergebnis, mit KI erzeugt (die Menschen gibt es nicht).
/// Überall als Beispiel gekennzeichnet. Alle Bilder eines Bereichs zeigen
/// dieselbe Stelle, das mittlere mit etwas anderem Winkel und Licht.
enum DemoArt {
    /// - Parameters:
    ///   - step: 0 = ältestes Bild, 1 = mittleres, 2 = neuestes.
    ///   - steady: Auch der Ansatz bleibt gleich. Sonst wird er von Bild zu Bild sichtbar lichter; Oberkopf und Wirbel nie.
    static func hair(zone: HairZone, step: Int, steady: Bool = false) -> UIImage {
        let index = min(max(step, 0), 2)
        switch zone {
        case .hairline:
            let names = steady ? ["demo-ansatz-frueher", "demo-ansatz-mitte", "demo-scan"]
                : ["demo-ansatz-frueher", "demo-scan", "demo-ansatz-lichter"]
            return file(names[index])
        case .top: return file(["demo-oberkopf-frueher", "demo-oberkopf-mitte", "demo-oberkopf"][index])
        case .crown: return file(["demo-wirbel-frueher", "demo-wirbel-mitte", "demo-wirbel"][index])
        }
    }

    /// Bilder der Fragen: drei andere Köpfe (grau, schwarz, blond), damit nicht überall dasselbe Haar zu sehen ist.
    static func question(_ zone: HairZone) -> UIImage {
        switch zone {
        case .hairline: return file("demo-frage-ansatz")
        case .top: return file("demo-frage-oberkopf")
        case .crown: return file("demo-frage-wirbel")
        }
    }

    /// Die vier Haarstrukturen zum Antippen auf der Pflege-Seite; `id` wie in `AppRecipe.hairTypes`.
    static func hairType(_ id: String) -> UIImage { file("haartyp-\(id)") }

    private static func file(_ name: String) -> UIImage {
        guard let url = Bundle.main.url(forResource: name, withExtension: "jpg") else { return ImagePrep.placeholder(color: .darkGray) }
        return PhotoCache.image("beispiel." + name) { try? Data(contentsOf: url) } ?? ImagePrep.placeholder(color: .darkGray)
    }
}

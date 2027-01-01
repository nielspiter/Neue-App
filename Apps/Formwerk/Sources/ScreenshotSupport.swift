import SwiftUI
import SwiftData
import PhotoCore

/// Nur für automatische Bildschirmfotos in der CI (Startargumente, z. B. `-seedDemo YES -startTab progress`).
/// Im normalen Betrieb ohne Wirkung.
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
    static var compareMode: CompareView.Mode? {
        UserDefaults.standard.string(forKey: "shotCompare").flatMap(CompareView.Mode.init(rawValue:))
    }

    /// Kamera mit Beispielbild statt Kamerabild (`-shotCameraPreview YES`).
    static var showsCamera: Bool { UserDefaults.standard.bool(forKey: "shotCameraPreview") }
    /// Gleich die Auswertung zeigen (`-shotScan YES`, mit `-shotConsent YES` die Zustimmung davor).
    static var opensAnalysis: Bool { UserDefaults.standard.bool(forKey: "shotScan") }

    /// Übersicht nach dem ersten Foto (`-shotReview YES` zusammen mit `-shotCameraPreview YES`).
    static var showsReview: Bool { UserDefaults.standard.bool(forKey: "shotReview") }
    /// Stand des Punkts auf der Zeitleiste im Vergleich, 0 bis 1 (`-shotTimeline 0.5`).
    static var timeline: Double? { UserDefaults.standard.string(forKey: "shotTimeline").flatMap(Double.init) }

    /// Im Verlauf liegen die Fotos der Beispielperson (`-seedDemo YES`): Dann steht „Beispielperson“ darunter.
    static var showsExamples: Bool { UserDefaults.standard.bool(forKey: "seedDemo") }

    /// `-shotIssue too_dark` (nur in Entwicklungs-Fassungen, zusammen mit `-shotScan YES`): Das Foto war nicht zu gebrauchen.
    static func shown(_ found: PhysiqueAnalysis) -> PhysiqueAnalysis {
        #if DEBUG
        guard let issue = UserDefaults.standard.string(forKey: "shotIssue") else { return found }
        var bad = found
        bad.usable = false
        bad.issue = issue
        bad.note = ""
        return bad
        #else
        return found
        #endif
    }

    /// Leerer Raum anstelle des Kamerabilds.
    static let room: UIImage = ExampleBody.room()
    /// Linien und Zahlen der Beispiel-Check-ins kommen von der gezeichneten Figur, nicht aus den Fotos der Beispielperson.
    /// Gerade so viel, dass die App es nennt: Schultern +4 %, Taille −5 %.
    static let beginning = ExampleBody.Variation(waist: 0.005)
    static let today = ExampleBody.Variation(shoulders: 0.0078)
    /// Das Foto dazwischen muss beides bestätigen (`OutlineComparison.witnessShare`), sonst steht überall „noch unsicher“.
    static let between = ExampleBody.Variation(shoulders: 0.0072, waist: 0.0003)
    static let liveOutline: BodyOutline? = line(today)
    /// Alle Beispielfotos: dieselbe Kleidung, iPhone gleich geneigt.
    static let capture = CaptureInfo(pitch: 2, height: 0.55, outfit: "beispiel")

    /// Linie der gezeichneten Figur, wie nach einer Aufnahme mit der Kamera der App.
    static func line(_ variation: ExampleBody.Variation) -> BodyOutline? {
        var outline = BodyOutline.trace(ExampleBody.mask(variation: variation))
        outline?.capture = capture
        return outline
    }
    /// `-shotOutfit YES`: Die Frage nach der Kleidung ist schon beantwortet.
    static var answersOutfit: Bool { UserDefaults.standard.bool(forKey: "shotOutfit") }
    /// `-shotCare expecting|lowbmi`: Beispiel-Verlauf mit Schutzhinweis.
    static var care: String? { UserDefaults.standard.string(forKey: "shotCare") }
    /// `-shotStory one|open|same|narrower|clothes|hidden|due`: Beispiel-Verlauf mit nur einem Foto, ohne Bestätigung, ohne Veränderung, mit schmaleren
    /// Schultern, mit anderer Kleidung, mit ausgeblendeten Zahlen oder mit einem Foto, das heute fällig ist.
    static var story: String? { UserDefaults.standard.string(forKey: "shotStory") }
    /// Das „gerade gemachte“ Foto: die Beispielperson heute. Direkt auf dem Foto liegt ihre eigene Linie.
    static let livePicture: UIImage = ExampleCheckIn.now.picture?.image ?? room
    static let livePhotoLine: BodyOutline? = photoLine(.now)
    private static let startPhotoLine: BodyOutline? = photoLine(.first)

    private static func photoLine(_ photo: ExampleCheckIn) -> BodyOutline? {
        var outline = photo.picture?.outline
        outline?.capture = capture
        return outline
    }

    /// Jahrespreis. In den Bildschirmfotos derselbe Beispielpreis wie auf der Bezahlseite, sonst immer der von Apple.
    @MainActor
    static func yearlyPrice(_ purchases: Purchases) -> String? {
        #if DEBUG
        if showsExamples { return purchases.config.sampleYearlyPrice.formatted(.currency(code: "EUR").locale(FormLanguage.locale)) }
        #endif
        return purchases.yearly?.textPrice
    }

    /// Linie, die genau auf dem Beispielfoto dieses Tages liegt.
    static func photoLine(on date: Date) -> BodyOutline? {
        let isRecent = date > Date.now.addingTimeInterval(story == "due" ? -20 * 86_400 : -10 * 86_400)
        return isRecent ? livePhotoLine : startPhotoLine
    }

    /// `-shotScrollEnd YES`: ans Ende der Seite scrollen (letzte Zeilen im Profil).
    @MainActor
    static func scrollIfRequested() async {
        guard UserDefaults.standard.bool(forKey: "shotScrollEnd") else { return }
        // Mehrmals: Eine Liste kennt ihre volle Höhe erst, wenn die unteren Zeilen einmal da waren.
        for _ in 0..<8 {
            try? await Task.sleep(nanoseconds: 200_000_000)
            let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
            for view in windows.compactMap({ tallestScrollView(in: $0) }) {
                let end = view.contentSize.height + view.adjustedContentInset.bottom - view.bounds.height
                if end > 0 { view.setContentOffset(CGPoint(x: view.contentOffset.x, y: end), animated: false) }
            }
        }
    }

    @MainActor
    private static func tallestScrollView(in root: UIView) -> UIScrollView? {
        var best = root as? UIScrollView
        for child in root.subviews {
            if let found = tallestScrollView(in: child), found.contentSize.height > (best?.contentSize.height ?? 0) { best = found }
        }
        return best
    }

    /// `-shotStage 0|1|2` (Kern): 0 = kein Bildschirmfoto oder Fragebogen.
    static var stage: Int { UserDefaults.standard.integer(forKey: "shotStage") }
    /// `-shotSend YES`: „Das wird geschickt“ zeigen.
    static var showsSend: Bool { UserDefaults.standard.bool(forKey: "shotSend") }
    /// `-shotDetail YES`: den neuesten Check-in im Verlauf öffnen.
    static var opensDetail: Bool { UserDefaults.standard.bool(forKey: "shotDetail") }
    /// `-shotImport YES`: „Ältere Fotos“ mit einem Beispielfoto öffnen.
    static var opensImport: Bool { UserDefaults.standard.bool(forKey: "shotImport") }

    static let oldDate = Date.now.addingTimeInterval(-120 * 86_400)

    /// Beispielfoto mit verdecktem Kopf. Es zeigt den ganzen Körper, deshalb genügt hier die Linie; echte Fotos prüft `HeadRule`.
    static var coveredPicture: UIImage { covered(livePicture, livePhotoLine) }

    static func covered(_ picture: UIImage, _ line: BodyOutline?) -> UIImage {
        guard let line, line.aspect > 0 else { return picture }
        let height = CGFloat(line.bodyHeight), aspect = CGFloat(line.aspect)
        let area = CGRect(x: (CGFloat(line.axis) - height * 0.09) / aspect, y: CGFloat(line.top) - height * 0.03, width: height * 0.18 / aspect, height: height * 0.19)
        return Redaction.apply([area.intersection(CGRect(x: 0, y: 0, width: 1, height: 1))], to: picture)
    }

    /// Angaben der Beispielperson.
    static func plan(startingAt start: Date = .now) -> BodyPlan {
        let year = TextLanguage.calendar.component(.year, from: .now) - 29
        return BodyPlan.make(
            from: OnboardingAnswers(values: [
                "goal": "recomp", "sex": "male", "birthYear": String(year), "height": "181", "weight": "84.2",
                "experience": "intermediate", "trainingDays": "4", "focusWish": "shoulders,back",
                "rhythm": "2", "bodyFeel": "good", "numbers": "show"
            ]),
            now: start
        )
    }

    @MainActor
    static func seedIfRequested(context: ModelContext, planStore: PlanStore, badges: BadgeStore) {
        guard UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        let existing = (try? context.fetchCount(FetchDescriptor<CheckIn>())) ?? 0
        // Die Beispieltexte liegen im Verlauf: Bei einer anderen Sprache, einer neuen Fassung der Beispiele oder an einem
        // anderen Tag neu anlegen, statt alte Einträge stehen zu lassen.
        let mark = "v9 \(care ?? "") \(story ?? "") \(FormLanguage.effective) \(Calendar.current.startOfDay(for: .now).timeIntervalSince1970)"
        let seeded = UserDefaults.standard.string(forKey: "formwerk.seed")
        guard existing != (story == "one" ? 1 : story == "open" ? 2 : 3) || seeded != mark else { return }
        CheckInStore.deleteEverything(in: context)
        UserDefaults.standard.set(mark, forKey: "formwerk.seed")
        let calendar = Calendar.current
        // Alle zwei Wochen ein Foto: Liegt das letzte 14 Tage zurück, ist heute das nächste dran.
        let shift: Int = story == "due" ? -12 : 0
        let start = calendar.date(byAdding: .day, value: -44 + shift, to: .now) ?? .now
        planStore.plan = plan(startingAt: start)
        if care == "expecting" {
            planStore.plan?.sex = .female
            planStore.plan?.isExpecting = true
        } else if care == "lowbmi" {
            planStore.plan?.weightKg = 56
        }
        if story == "hidden" { planStore.plan?.hideBodyFat = true }
        // Drei Fotos: Schultern +4 %, Taille −5 %. Das zweite, ohne KI gespeichert, zeigt schon dieselbe Richtung und bestätigt sie.
        // Gewicht nur am ersten Tag.
        struct Step {
            let days: Int
            let photo: ExampleCheckIn
            let line: ExampleBody.Variation
            let weight: Double
            var low = 0.0, high = 0.0
            /// Schultern, Brust, Arme, Rumpf, Beine. Leer = ohne KI.
            var scores: [Double] = []
        }
        var steps = [
            Step(days: -44, photo: .first, line: beginning, weight: 84.2, low: 17, high: 21, scores: [2.5, 6.5, 6, 3.5, 7.5]),
            Step(days: -16, photo: .first, line: between, weight: 0),
            Step(days: -2, photo: .now, line: today, weight: 0, low: 16, high: 20, scores: [4.5, 6.5, 6, 3.5, 7.5])
        ]
        switch story ?? "" {
        case "one": steps = [steps[2]]
        case "open": steps.remove(at: 1)
        case "same": steps = steps.map { Step(days: $0.days, photo: $0.photo, line: today, weight: $0.weight, low: $0.low, high: $0.high, scores: $0.scores) }
        case "narrower":
            let lines: [ExampleBody.Variation] = [.init(shoulders: 0.0095), .init(shoulders: 0.0015), .init()]
            steps = zip(steps, lines).map { Step(days: $0.days, photo: $0.photo, line: $1, weight: $0.weight, low: $0.low, high: $0.high, scores: $0.scores) }
        default: break
        }
        for step in steps {
            let regions = zip(["shoulders", "chest", "arms", "core", "legs"], step.scores).map { RegionRating(region: $0, score: $1, comment: "") }
            let analysis = regions.isEmpty ? nil : PhysiqueAnalysis(
                usable: true, issue: "none",
                bodyFat: BodyFatRange(low: step.low, high: step.high),
                confidence: "medium",
                summary: T("demo.summary"),
                regions: regions,
                strengths: [T("demo.strength")],
                focus: [
                    FocusArea(region: "shoulders", why: T("demo.focus.shoulders"), exercises: [T("demo.ex.lateral"), T("demo.ex.press")]),
                    FocusArea(region: "core", why: T("demo.focus.core"), exercises: [T("demo.ex.plank"), T("demo.ex.legraise")])
                ],
                posture: "", changeVsPrevious: "",
                wellbeingFlag: false, note: ""
            )
            let date = calendar.date(byAdding: .day, value: step.days + shift, to: .now) ?? .now
            guard let picture = step.photo.picture else { continue }
            var outline = line(step.line)
            if story == "clothes", step.days == -2 { outline?.capture?.outfit = "andere" }
            try? CheckInStore.add(images: [picture.image], date: date, outline: outline, analysis: analysis,
                                  weightKg: step.weight, in: context)
        }
        for (day, waist) in [(-43, 90.0), (-29, 89.0), (-2, 88.0)] {
            context.insert(BodyMeasure(date: calendar.date(byAdding: .day, value: day, to: .now) ?? .now, waistCm: waist))
        }
        for day in [-1, -3, -5, -8, -9, -11, -12, -15] {
            context.insert(Workout(date: calendar.date(byAdding: .day, value: day, to: .now) ?? .now, focus: ["shoulders", "core"]))
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
        badges.justUnlocked = nil
    }
}

extension CheckIn {
    /// Linie für alles, was direkt auf dem Foto liegt. Bei echten Check-ins ist es dieselbe wie überall.
    var photoLine: BodyOutline? { ScreenshotSupport.showsExamples ? ScreenshotSupport.photoLine(on: date) : outline }
}

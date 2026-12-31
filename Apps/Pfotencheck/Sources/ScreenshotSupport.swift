import SwiftUI
import SwiftData
import PhotoCore

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab history`).
/// Im normalen Betrieb ohne Wirkung.
@MainActor
enum ScreenshotSupport {
    /// Läuft die App gerade für Bildschirmfotos? Dann plant sie keine Mitteilungen.
    static var isRunning: Bool { UserDefaults.standard.string(forKey: "shotStage") != nil }

    /// Legt Beispieldaten an, falls gewünscht, und gibt den Start-Bereich zurück.
    static func prepare(context: ModelContext, badges: BadgeStore) -> String? {
        let defaults = UserDefaults.standard
        // `-seedEmpty YES`: ohne Tiere und Checks. `-seedDemo YES`: immer frische Beispiele in der gewählten Sprache statt der alten.
        if isRunning, defaults.bool(forKey: "seedEmpty") || defaults.bool(forKey: "seedDemo") {
            for check in (try? context.fetch(FetchDescriptor<HealthCheck>())) ?? [] { context.delete(check) }
            for pet in (try? context.fetch(FetchDescriptor<Pet>())) ?? [] { context.delete(pet) }
            try? context.save()
            [Contact.phoneKey, Contact.nameKey, CareReminders.weeklyKey, CareReminders.monthlyKey, CareReminders.checkupKey]
                .forEach { defaults.removeObject(forKey: $0) }
        }
        if defaults.bool(forKey: "seedDemo"), ((try? context.fetchCount(FetchDescriptor<Pet>())) ?? 0) == 0 {
            seed(context: context, badges: badges, withPhotos: !defaults.bool(forKey: "seedNoPhoto"))
        }
        // `-shotUndo YES`: die Zeile nach dem Löschen eines Checks.
        if isRunning, defaults.bool(forKey: "shotUndo") { UndoCenter.shared.propose(T("undo.check")) {} }
        return defaults.string(forKey: "startTab")
    }

    /// Beispiel-Antwort für die Fotos. `-shotResult none|noneGift|limited|poor|unsure|open|denied|calm|many|today|emergency`: kein Tier erkannt, schwaches Foto, unsichere Einschätzung, Notiz nicht
    /// verstanden (neutral mit dem Rat anzurufen), Gefahrenwort verneint.
    static func demoData() -> Data? {
        guard var analysis = demoAnalysis() else { return nil }
        switch UserDefaults.standard.string(forKey: "shotResult") {
        case "none", "noneGift": analysis.isAnimal = false
        case "limited":
            analysis.photoQuality = "limited"
            analysis.urgency = "watch"
        case "open", "denied": analysis.urgency = "watch"
        case "today", "emergency", "poor":
            let wanted: String = UserDefaults.standard.string(forKey: "shotResult") ?? ""
            if wanted == "poor" { analysis.photoQuality = wanted } else { analysis.urgency = wanted }
        // `calm`: beobachten, die KI nennt sonst nichts. `many`: vier Zeichen für den Notfall.
        case "calm":
            analysis.urgency = "watch"
            analysis.warningSigns = []
            analysis.untilVet = []
            analysis.possibleCauses = []
            analysis.vetQuestions = []
        case "many": analysis.warningSigns += [T("flag.bleeding"), T("flag.breathing")]
        case "unsure":
            analysis.confidence = "low"
            analysis.urgency = "watch"
        default: break
        }
        return try? JSONEncoder().encode(analysis)
    }

    static func demoAnalysis() -> PetCheckAnalysis? {
        guard let url = AppLang.bundle.url(forResource: "DemoCheck", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(PetCheckAnalysis.self, from: data)
    }

    /// Bei automatischen Bildschirmfotos die Aufnahme der Beispielpfote statt des einfarbigen Platzhalters.
    static var shotImages: [UIImage]? {
        #if DEBUG
        if UserDefaults.standard.bool(forKey: "shotScan"), ["none", "noneGift"].contains(UserDefaults.standard.string(forKey: "shotResult") ?? ""),
           let sofa = DemoPet.image("demo-sofa") { return [blurred(sofa)] }
        #endif
        guard UserDefaults.standard.bool(forKey: "shotScan"), let paw = DemoPet.image("demo-pfote-befund") else { return nil }
        return [paw]
    }

    #if DEBUG
    /// Verwackelt, damit „Kein Tier erkannt“ zum Bild passt: winzig gezeichnet und wieder groß gezogen.
    private static func blurred(_ image: UIImage) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let ratio: CGFloat = image.size.height / max(image.size.width, 1)
        let tiny = CGSize(width: 12, height: max(1, (12 * ratio).rounded()))
        let small = UIGraphicsImageRenderer(size: tiny, format: format).image { _ in image.draw(in: CGRect(origin: .zero, size: tiny)) }
        let large = CGSize(width: 1_200, height: (1_200 * ratio).rounded())
        return UIGraphicsImageRenderer(size: large, format: format).image { drawing in
            drawing.cgContext.interpolationQuality = .high
            small.draw(in: CGRect(origin: .zero, size: large))
        }
    }
    #endif

    /// `withPhotos: false` (`-seedNoPhoto YES`): Tiere ohne eigenes Foto und ohne Checks.
    private static func seed(context: ModelContext, badges: BadgeStore, withPhotos: Bool) {
        guard let demo = demoAnalysis() else { return }
        let calendar = Calendar.current
        func ago(_ days: Int) -> Date { calendar.date(byAdding: .day, value: -days, to: .now) ?? .now }

        let bello = Pet(name: "Bello", species: .dog, ageGroup: .adult, lastCheckup: calendar.date(byAdding: .month, value: -4, to: .now))
        bello.createdAt = ago(60)
        bello.weightKg = 24
        bello.checkIns = [CheckIn(date: ago(12), appetite: "normal", drinking: "normal", energy: "normal", weightKg: 24)]
        let mia = Pet(name: "Mia", species: .cat, ageGroup: .adult, lastCheckup: calendar.date(byAdding: .month, value: -3, to: .now))
        mia.createdAt = ago(59)
        mia.checkIns = [CheckIn(date: ago(10), appetite: "normal", drinking: "normal", energy: "normal", weightKg: 4.2)]
        context.insert(bello)
        context.insert(mia)
        // Neue Gestaltung (`-lookVariant bold`): Tierfoto und Stellenfoto zeigen dieselbe Pfote von derselben Seite.
        let isBold: Bool = LookVariant.shown(UserDefaults.standard.string(forKey: LookVariant.storageKey) ?? "") == .bold
        // `-shotCalm YES`: Alles ist erledigt, nichts ist offen.
        let isCalm: Bool = UserDefaults.standard.bool(forKey: "shotCalm")
        if withPhotos, let dog = isBold ? DemoPet.boldPortrait(isCalm: isCalm) : DemoPet.portrait(.dog) {
            bello.apply(dog)
            DemoPet.faces[bello.portraitID] = DemoPet.sofaLook()
            if isBold { DemoPet.usual[bello.portraitID] = DemoPet.dogLook() }
        }
        if let cat = DemoPet.portrait(.cat) {
            mia.apply(cat)
            DemoPet.faces[mia.portraitID] = DemoPet.windowLook()
        }

        let defaults = UserDefaults.standard
        defaults.set(bello.id.uuidString, forKey: "pfote.selectedPet")
        defaults.set("Tierarztpraxis am Park", forKey: Contact.nameKey)
        defaults.set("030 5550142", forKey: Contact.phoneKey)
        defaults.set(true, forKey: CareReminders.weeklyKey)
        defaults.set(true, forKey: CareReminders.checkupKey)

        @discardableResult
        func add(_ pet: Pet, days: Int, area: BodyArea, urgency: Urgency, headline: String, photo: String, body: Int = 0, follow: Int = 0,
                 vet: Bool = false, done: Bool = false, note: String = "", side: BodySide? = nil) -> HealthCheck {
            var analysis = demo
            // Die Beispiel-Antwort beschreibt nur die Stelle an der Pfote; die anderen Checks zeigen nur ihre eigene Überschrift.
            if area != .paw || pet.species != .dog {
                analysis.observations = []
                analysis.possibleCauses = []
                analysis.warningSigns = []
                analysis.untilVet = []
                analysis.vetQuestions = []
                analysis.urgencyReason = ""
            }
            analysis.headline = headline
            analysis.urgency = urgency.rawValue
            analysis.followUpDays = follow
            analysis.bodyCondition = BodyCondition(score: body, summary: "")
            var image: UIImage? = DemoPet.image(photo)
            if isBold, area == .paw { image = image.map { DemoPet.mirrored($0) } }
            let check = HealthCheck(date: ago(days), pet: pet, area: area, urgency: urgency, analysis: analysis,
                                    photo: image.flatMap { ImagePrep.thumbnailJPEG($0) })
            check.place(CheckSession(petID: pet.id, area: area, side: side))
            check.sinceRaw = "days"
            check.generalRaw = "normal"
            check.vetVisited = vet
            check.followUpDone = done
            check.note = note
            context.insert(check)
            return check
        }
        if withPhotos {
            let pawSide: BodySide = isBold ? .left : .right
            let first = add(bello, days: 9, area: .paw, urgency: Urgency(raw: demo.urgency), headline: demo.headline, photo: "demo-pfote-befund",
                            follow: 7, side: pawSide)
            // Nach über einer Woche bleibt es bei „in den nächsten Tagen“, auch wenn die Stelle besser aussieht (`Triage.floor`).
            let second = add(bello, days: 2, area: .paw, urgency: .soon, headline: T("demo.h.paw2"),
                             photo: isBold ? "demo-pfote-kontrolle-nah" : "demo-pfote-kontrolle", follow: 3, side: pawSide)
            follow(second, after: first)
            if isCalm {
                second.vetVisited = true
                second.followUpDone = true
            }
            add(bello, days: 12, area: .figure, urgency: .watch, headline: T("demo.h.figure2"), photo: "demo-garten", body: 5, done: true)
            add(bello, days: 16, area: .ear, urgency: .watch, headline: T("demo.h.ear"), photo: "demo-ohr", follow: 3, done: true, side: .left)
            add(bello, days: 27, area: .mouth, urgency: .watch, headline: T("demo.h.mouth"), photo: "demo-lefze", done: true)
            add(bello, days: 45, area: .figure, urgency: .watch, headline: T("demo.h.figure1"), photo: "demo-hund", body: 5, done: true)
            add(mia, days: 20, area: .eye, urgency: .watch, headline: T("demo.h.eye"), photo: "demo-auge-katze", done: true)
        }
        // `-shotCare YES`: Impfung und Termin eingetragen. `-shotPassed YES`: das erste Tier ist verstorben, seine Akte steht offen.
        if defaults.bool(forKey: "shotCare") {
            bello.careDates = [CareDate(kind: .vaccination, last: ago(200), next: calendar.date(byAdding: .day, value: 165, to: .now), reminds: true),
                               CareDate(kind: .visit, next: calendar.date(byAdding: .day, value: 6, to: .now), reminds: true)]
        }
        if defaults.bool(forKey: "shotPassed") {
            RecordRules.setPassed(ago(3), pet: bello, checks: (try? context.fetch(FetchDescriptor<HealthCheck>())) ?? [])
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
    }

    /// Das zweite Foto ist das Kontrollfoto zum ersten, so wie es die App nach einem echten Kontrollfoto ablegt.
    private static func follow(_ second: HealthCheck, after first: HealthCheck) {
        first.followUpDone = true
        first.superseded = true
        second.followUpOfID = first.id
        second.sinceRaw = "week"
        guard var analysis = second.analysis else { return }
        analysis.observations = [T("demo.paw2.seen"), T("demo.paw2.wound")]
        analysis.urgencyReason = T("demo.paw2.reason")
        second.analysisData = try? JSONEncoder().encode(analysis)
    }
}

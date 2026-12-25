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
        return defaults.string(forKey: "startTab")
    }

    static func demoAnalysis() -> PetCheckAnalysis? {
        guard let url = AppLang.bundle.url(forResource: "DemoCheck", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(PetCheckAnalysis.self, from: data)
    }

    /// Bei automatischen Bildschirmfotos der Beispielhund statt des einfarbigen Platzhalters. Der Ausschnitt um das Maul ist so weit,
    /// dass er ohne Vergrößerung reicht: `demo-lefze` stammt aus nur 150 Bildpunkten und wäre auf dieser Seite unscharf.
    static var shotImages: [UIImage]? {
        guard UserDefaults.standard.bool(forKey: "shotScan"), let source = DemoPet.image("demo-hund")?.cgImage,
              let part = source.cropping(to: CGRect(x: 80, y: 0, width: 540, height: 540)) else { return nil }
        return [UIImage(cgImage: part)]
    }

    /// `withPhotos: false` (`-seedNoPhoto YES`): Tiere ohne eigenes Foto und ohne Checks.
    private static func seed(context: ModelContext, badges: BadgeStore, withPhotos: Bool) {
        guard let demo = demoAnalysis() else { return }
        let calendar = Calendar.current
        func ago(_ days: Int) -> Date { calendar.date(byAdding: .day, value: -days, to: .now) ?? .now }

        let bello = Pet(name: "Bello", species: .dog, ageGroup: .adult, lastCheckup: calendar.date(byAdding: .month, value: -4, to: .now))
        bello.createdAt = ago(60)
        bello.weightKg = 31
        bello.checkIns = [CheckIn(date: ago(12), appetite: "normal", drinking: "normal", energy: "normal", weightKg: 31)]
        let mia = Pet(name: "Mia", species: .cat, ageGroup: .adult, lastCheckup: calendar.date(byAdding: .month, value: -3, to: .now))
        mia.createdAt = ago(59)
        mia.checkIns = [CheckIn(date: ago(10), appetite: "normal", drinking: "normal", energy: "normal", weightKg: 4.2)]
        context.insert(bello)
        context.insert(mia)
        if withPhotos, let dog = DemoPet.portrait(.dog) { bello.apply(dog) }
        if let cat = DemoPet.portrait(.cat) { mia.apply(cat) }

        let defaults = UserDefaults.standard
        defaults.set(bello.id.uuidString, forKey: "pfote.selectedPet")
        defaults.set("Tierarztpraxis am Park", forKey: Contact.nameKey)
        defaults.set("030 5550142", forKey: Contact.phoneKey)
        defaults.set(true, forKey: CareReminders.weeklyKey)
        defaults.set(true, forKey: CareReminders.checkupKey)

        func add(_ pet: Pet, days: Int, area: BodyArea, urgency: Urgency, headline: String, photo: String, body: Int = 0, follow: Int = 0,
                 vet: Bool = false, done: Bool = false, note: String = "", side: BodySide? = nil) {
            var analysis = demo
            // Die Beispiel-Antwort beschreibt nur die Stelle an der Lefze; die anderen Checks zeigen nur ihre eigene Überschrift.
            if area != .mouth || pet.species != .dog {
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
            let check = HealthCheck(date: ago(days), pet: pet, area: area, urgency: urgency, analysis: analysis,
                                    photo: DemoPet.image(photo).flatMap { ImagePrep.thumbnailJPEG($0) })
            check.place(CheckSession(petID: pet.id, area: area, side: side))
            check.sinceRaw = "days"
            check.generalRaw = "normal"
            check.vetVisited = vet
            check.followUpDone = done
            check.note = note
            context.insert(check)
        }
        if withPhotos {
            add(bello, days: 3, area: .mouth, urgency: Urgency(raw: demo.urgency), headline: demo.headline, photo: "demo-lefze", follow: 3)
            add(bello, days: 9, area: .figure, urgency: .watch, headline: T("demo.h.figure2"), photo: "demo-hund", body: 5, done: true)
            add(bello, days: 16, area: .ear, urgency: .watch, headline: T("demo.h.ear"), photo: "demo-ohr", follow: 3, done: true, side: .right)
            add(bello, days: 27, area: .paw, urgency: .today, headline: T("demo.h.paw"), photo: "demo-pfote", vet: true, done: true, side: .right)
            add(bello, days: 45, area: .figure, urgency: .soon, headline: T("demo.h.figure1"), photo: "demo-hund", body: 6, vet: true, done: true)
            add(mia, days: 20, area: .eye, urgency: .watch, headline: T("demo.h.eye"), photo: "demo-auge", done: true)
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
    }
}

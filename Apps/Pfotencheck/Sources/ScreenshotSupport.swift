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
        // `-seedEmpty YES`: ohne Tiere und Checks beginnen; zusammen mit `seedDemo` neue Beispiele in der gewählten Sprache.
        if isRunning, defaults.bool(forKey: "seedEmpty") {
            for check in (try? context.fetch(FetchDescriptor<HealthCheck>())) ?? [] { context.delete(check) }
            for pet in (try? context.fetch(FetchDescriptor<Pet>())) ?? [] { context.delete(pet) }
            try? context.save()
        }
        if defaults.bool(forKey: "seedDemo"), ((try? context.fetchCount(FetchDescriptor<Pet>())) ?? 0) == 0 {
            seed(context: context, badges: badges)
        }
        return defaults.string(forKey: "startTab")
    }

    static func demoAnalysis() -> PetCheckAnalysis? {
        guard let url = AppLang.bundle.url(forResource: "DemoCheck", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(PetCheckAnalysis.self, from: data)
    }

    /// Freie Beispielfotos (Resources/Samples/LIZENZEN.md).
    static func sampleImage(_ species: Species) -> UIImage? {
        let name = species == .cat ? "demo-katze" : "demo-hund"
        return Bundle.main.url(forResource: name, withExtension: "jpg").flatMap { UIImage(contentsOfFile: $0.path) }
    }

    /// Bei automatischen Bildschirmfotos das Hundefoto statt des einfarbigen Platzhalters.
    static var shotImages: [UIImage]? {
        guard UserDefaults.standard.bool(forKey: "shotScan"), let image = sampleImage(.dog) else { return nil }
        return [image]
    }

    private static func seed(context: ModelContext, badges: BadgeStore) {
        guard let demo = demoAnalysis() else { return }
        let calendar = Calendar.current
        func ago(_ days: Int) -> Date { calendar.date(byAdding: .day, value: -days, to: .now) ?? .now }

        let bello = Pet(name: "Bello", species: .dog, ageGroup: .adult, lastCheckup: calendar.date(byAdding: .month, value: -4, to: .now))
        bello.createdAt = ago(60)
        bello.coatRaw = Coat.ginger.rawValue
        bello.weightKg = 18.5
        bello.checkIns = [CheckIn(date: ago(12), appetite: "normal", drinking: "normal", energy: "normal", weightKg: 18.5)]
        let mia = Pet(name: "Mia", species: .cat, ageGroup: .senior, lastCheckup: calendar.date(byAdding: .month, value: -5, to: .now))
        mia.createdAt = ago(59)
        mia.coatRaw = Coat.grey.rawValue
        context.insert(bello)
        context.insert(mia)
        UserDefaults.standard.set(bello.id.uuidString, forKey: "pfote.selectedPet")

        @discardableResult
        func add(_ pet: Pet, days: Int, area: BodyArea, urgency: Urgency, headline: String, body: Int = 0, follow: Int = 0,
                 vet: Bool = false, done: Bool = false, note: String = "", side: BodySide? = nil, spot: CGPoint? = nil) -> HealthCheck {
            var analysis = demo
            // Die Beispiel-Antwort beschreibt nur die Hautstelle; die anderen Checks zeigen nur ihre eigene Überschrift.
            if area != .skin {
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
            let photo = sampleImage(pet.species).flatMap { ImagePrep.thumbnailJPEG($0) }
            let check = HealthCheck(date: ago(days), pet: pet, area: area, urgency: urgency, analysis: analysis, photo: photo)
            check.place(CheckSession(petID: pet.id, area: area, side: side, spot: spot))
            check.vetVisited = vet
            check.followUpDone = done
            check.note = note
            context.insert(check)
            return check
        }
        let flank = CGPoint(x: 206, y: 118)
        let skin = add(bello, days: 3, area: .skin, urgency: Urgency(raw: demo.urgency), headline: demo.headline, follow: 3, side: .left, spot: flank)
        skin.sinceRaw = "days"
        skin.generalRaw = "normal"
        add(bello, days: 9, area: .figure, urgency: .watch, headline: T("demo.h.figure2"), body: 5, done: true)
        add(bello, days: 16, area: .ear, urgency: .watch, headline: T("demo.h.ear"), follow: 3, done: true, side: .right)
        add(bello, days: 27, area: .eye, urgency: .today, headline: T("demo.h.eye"), vet: true, done: true, note: T("demo.note.eye"), side: .left)
        add(bello, days: 45, area: .figure, urgency: .soon, headline: T("demo.h.figure1"), body: 6, vet: true, done: true)
        add(mia, days: 4, area: .mouth, urgency: .soon, headline: T("demo.h.mouth"), follow: 14)
        add(mia, days: 20, area: .coat, urgency: .watch, headline: T("demo.h.coat"), done: true)
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
    }
}

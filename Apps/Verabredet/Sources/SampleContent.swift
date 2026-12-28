import Foundation
import UIKit

/// Beispielinhalte des Beispiel-Dienstes: echte Orte in Wien und Berlin, erfundene Personen und Pläne. Jede Person trägt
/// die Marke „Beispiel“ und nie das Zeichen „echt“ (es wurde ja niemand geprüft); mit dem Server entfallen sie.
/// Ihre Texte stehen in allen acht Sprachen in `Localizable.strings` und folgen der gewählten Sprache.
enum SampleContent {
    private static func id(_ n: Int) -> UUID {
        let digits = String(n)
        return UUID(uuidString: "00000000-0000-4000-8000-" + String(repeating: "0", count: max(0, 12 - digits.count)) + digits)!
    }

    static let mara = id(1), jonas = id(2), sophie = id(3), lukas = id(4), nina = id(5)
    static let lena = id(6), tarek = id(7), paula = id(8), jan = id(9)

    private struct PersonSeed {
        let id: UUID
        let key: String
        let name: String
        let age: Int
        let city: String
        let intent: Intent
        let gender: Gender
    }

    private static let cast: [PersonSeed] = [
        PersonSeed(id: mara, key: "mara", name: "Mara", age: 34, city: "wien", intent: .serious, gender: .woman),
        PersonSeed(id: jonas, key: "jonas", name: "Jonas", age: 36, city: "wien", intent: .serious, gender: .man),
        PersonSeed(id: sophie, key: "sophie", name: "Sophie", age: 29, city: "wien", intent: .open, gender: .woman),
        PersonSeed(id: lukas, key: "lukas", name: "Lukas", age: 41, city: "wien", intent: .serious, gender: .man),
        PersonSeed(id: nina, key: "nina", name: "Nina", age: 38, city: "wien", intent: .serious, gender: .woman),
        PersonSeed(id: lena, key: "lena", name: "Lena", age: 33, city: "berlin", intent: .serious, gender: .woman),
        PersonSeed(id: tarek, key: "tarek", name: "Tarek", age: 35, city: "berlin", intent: .open, gender: .man),
        PersonSeed(id: paula, key: "paula", name: "Paula", age: 31, city: "berlin", intent: .serious, gender: .woman),
        PersonSeed(id: jan, key: "jan", name: "Jan", age: 39, city: "berlin", intent: .open, gender: .man)
    ]

    /// Beruf und Sätze in der Sprache der App (`person.<name>.job`, `person.<name>.1` bis `.3`).
    static var people: [Person] {
        cast.map { p in
            Person(id: p.id, firstName: p.name, age: p.age, cityID: p.city, job: T("person.\(p.key).job"), intent: p.intent,
                   sentences: (1...3).map { T("person.\(p.key).\($0)") }, verifiedAt: nil, gender: p.gender, isSample: true)
        }
    }

    /// Schlüssel der Beispiel-Pläne (`plan.sample.<name>`) und der Beispiel-Sätze (`ask.<name>`).
    static var planKeys: [String] { cast.map { "plan.sample.\($0.key)" } }
    private static func key(of person: UUID) -> String? { cast.first { $0.id == person }?.key }

    private struct PlanSeed {
        let owner: UUID
        /// Wochentag wie in `Calendar` (1 = Sonntag … 7 = Samstag), damit ein Sonntags-Flohmarkt auch sonntags ist. In Wien ist der Sonntag
        /// frei: Dort steht auf den Bildschirmfotos der eigene Plan.
        let weekday: Int
        let hour: Int
        let minute: Int
        let city: String
        let district: String
        let minutes: Int
    }

    private static let week: [PlanSeed] = [
        PlanSeed(owner: jonas, weekday: 5, hour: 19, minute: 30, city: "wien", district: "Neubau", minutes: 120),
        PlanSeed(owner: sophie, weekday: 6, hour: 18, minute: 0, city: "wien", district: "Innere Stadt", minutes: 90),
        PlanSeed(owner: mara, weekday: 7, hour: 11, minute: 0, city: "wien", district: "Wieden", minutes: 120),
        PlanSeed(owner: lukas, weekday: 7, hour: 16, minute: 0, city: "wien", district: "Innere Stadt", minutes: 60),
        PlanSeed(owner: nina, weekday: 7, hour: 14, minute: 0, city: "wien", district: "Leopoldstadt", minutes: 120),
        PlanSeed(owner: tarek, weekday: 5, hour: 18, minute: 30, city: "berlin", district: "Kreuzberg", minutes: 90),
        PlanSeed(owner: lena, weekday: 6, hour: 16, minute: 0, city: "berlin", district: "Mitte", minutes: 150),
        PlanSeed(owner: paula, weekday: 7, hour: 14, minute: 0, city: "berlin", district: "Neukölln", minutes: 120),
        PlanSeed(owner: jan, weekday: 1, hour: 12, minute: 0, city: "berlin", district: "Prenzlauer Berg", minutes: 120)
    ]

    /// Nächster Termin an diesem Wochentag, der noch in der Zukunft liegt (heute bis in sieben Tagen).
    static func next(weekday: Int, hour: Int, minute: Int, after now: Date, calendar: Calendar) -> Date {
        let base = calendar.startOfDay(for: now)
        for offset in 0...7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: base), calendar.component(.weekday, from: day) == weekday,
                  let date = calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day), date > now else { continue }
            return date
        }
        return now.addingTimeInterval(7 * 86_400)
    }

    /// Bringt die Beispieldaten auf den Stand der laufenden Fassung, ohne Eigenes zu ändern: Personen und ihre
    /// Texte auffrischen, erfundene „eigene“ Einträge der ersten Fassung entfernen, je Stadt eine Woche mit Plänen.
    static func prepare(_ s: inout SampleDatingService.Snapshot, meID: UUID, now: Date) {
        s.people = people
        if s.version < SampleDatingService.Snapshot.currentVersion {
            removeInventedEntries(from: &s, meID: meID)
            s.version = SampleDatingService.Snapshot.currentVersion
        }
        followLanguage(&s, meID: meID)
        for city in Cities.all where !s.plans.contains(where: { $0.ownerID != meID && $0.cityID == city.id && $0.start > now && $0.status == .open }) {
            addWeek(into: &s, cityID: city.id, now: now)
        }
    }

    /// Pläne und Sätze der Beispiel-Personen in der gewählten Sprache. Eigene Texte bleiben, wie sie sind.
    private static func followLanguage(_ s: inout SampleDatingService.Snapshot, meID: UUID) {
        for i in s.plans.indices where s.plans[i].ownerID != meID {
            if let name = key(of: s.plans[i].ownerID) { s.plans[i].what = T("plan.sample.\(name)") }
        }
        for i in s.applications.indices where s.applications[i].applicantID != meID {
            if let name = key(of: s.applications[i].applicantID) { s.applications[i].sentence = T("ask.\(name)") }
        }
    }

    static func addWeek(into s: inout SampleDatingService.Snapshot, cityID: String, now: Date) {
        for seed in week where seed.city == cityID {
            s.plans.append(DatePlan(id: UUID(), ownerID: seed.owner, what: T("plan.sample.\(key(of: seed.owner) ?? "")"),
                                    start: next(weekday: seed.weekday, hour: seed.hour, minute: seed.minute, after: now, calendar: Cities.city(seed.city).calendar),
                                    cityID: seed.city, district: seed.district, durationMinutes: seed.minutes,
                                    createdAt: now, status: .open))
        }
    }

    /// Texte, die die erste Fassung dem Nutzer in den Mund gelegt hat. Sie dienen nur noch zum Aufräumen beim Update.
    static let inventedSentences = [
        "Ich bin fast jeden Samstag am Naschmarkt und kenne den Stand mit den alten Kameras – den zeig ich dir.",
        "Ich falle beim Eislaufen garantiert einmal hin – du darfst lachen."
    ]
    static let inventedPlan = "Spaziergang am Donaukanal, danach Kaffee"

    private static func removeInventedEntries(from s: inout SampleDatingService.Snapshot, meID: UUID) {
        let invented = s.applications.filter { $0.applicantID == meID && inventedSentences.contains($0.sentence) }
        let planIDs = Set(invented.map(\.planID))
        let own = Set(s.plans.filter { $0.ownerID == meID && $0.what == inventedPlan }.map(\.id))
        s.meetings.removeAll { planIDs.contains($0.planID) || own.contains($0.planID) }
        s.applications.removeAll { planIDs.contains($0.planID) || own.contains($0.planID) }
        s.plans.removeAll { planIDs.contains($0.id) || own.contains($0.id) }
    }

    /// Zwei Beispiel-Anfragen für einen eigenen Plan, passend zu Stadt und „Wen möchten Sie treffen?“.
    /// Blockierte fallen vorher heraus, damit andere passende Personen nachrücken.
    static func applicants(cityID: String, seeking: Seeking, blocked: Set<UUID> = []) -> [(UUID, String)] {
        let order = cityID == Cities.berlin.id ? [lena, tarek, paula, jan] : [nina, lukas, sophie, jonas]
        let fitting = order.filter { id in
            !blocked.contains(id) && cast.contains { $0.id == id && seeking.matches($0.gender) }
        }
        return fitting.prefix(2).map { id in (id, T("ask.\(key(of: id) ?? "")")) }
    }

    /// Gezeichnete Bilder derselben erfundenen Person: Selfie, Gesicht und unterwegs. Das Beispiel-Ergebnis der Foto-KI steht immer neben
    /// ihnen, nie neben den eigenen Fotos.
    static let selfieName = "foto-beispiel-selfie"
    static let photoNames = ["foto-beispiel-gesicht", "foto-beispiel-unterwegs"]

    /// Auftrag für das Beispiel-Ergebnis, solange die Foto-KI nicht verbunden ist: nur Musterfotos.
    static func checkJob(_ mode: AppRecipe.CheckMode) -> CheckJob {
        CheckJob(mode: mode, selfie: mode == .verify ? UIImage(named: selfieName) : nil, photos: photoNames.compactMap { UIImage(named: $0) },
                 photoFiles: photoNames)
    }

    #if DEBUG
    /// Heute auf allen Bildschirmfotos: Donnerstag, 28. Januar 2027, 9:41 Uhr in Wien.
    static var screenshotNow: Date {
        Cities.vienna.calendar.date(from: DateComponents(year: 2027, month: 1, day: 28, hour: 9, minute: 41)) ?? .now
    }

    /// Voller Beispiel-Stand für Bildschirmfotos: eigener Plan am Sonntag mit zwei Anfragen, Treffen mit Gespräch.
    /// - Parameters:
    ///   - withMeeting: `false` = niemand hat zugesagt, alle fünf Pläne in Wien sind offen.
    ///   - withApplication: `true` = dazu eine eigene Anfrage an Sophie, die noch wartet.
    static func seedScreenshots(into s: inout SampleDatingService.Snapshot, meID: UUID, now: Date, withMeeting: Bool, withApplication: Bool) {
        s.me.firstName = "Daniel"
        // 37 Jahre alt, auch wenn das echte Datum des Geräts ein paar Wochen früher liegt.
        s.me.birthDate = Calendar.current.date(byAdding: .day, value: -100, to: Calendar.current.date(byAdding: .year, value: -37, to: now) ?? now)
        s.me.job = T("demo.job")
        s.me.intent = .serious
        s.me.sentences = (1...3).map { T("demo.\($0)") }
        if withMeeting { seedMeeting(into: &s, meID: meID, now: now) }
        if withApplication, let plan = s.plans.first(where: { $0.ownerID == sophie }) {
            s.applications.append(PlanApplication(id: UUID(), planID: plan.id, applicantID: meID, sentence: T("demo.ask.sophie"),
                                                  sentAt: now.addingTimeInterval(-14 * 3_600), status: .pending))
        }
        let mine = DatePlan(id: UUID(), ownerID: meID, what: T("demo.plan"),
                            start: next(weekday: 1, hour: 14, minute: 0, after: now, calendar: Cities.vienna.calendar), cityID: "wien", district: "Leopoldstadt",
                            durationMinutes: 90, createdAt: now.addingTimeInterval(-86_400), status: .open)
        s.plans.append(mine)
        for (person, sentence) in applicants(cityID: "wien", seeking: .everyone) {
            s.applications.append(PlanApplication(id: UUID(), planID: mine.id, applicantID: person, sentence: sentence,
                                                  sentAt: now.addingTimeInterval(-3 * 3_600), status: .pending))
        }
    }

    /// Zugesagtes Treffen mit Mara. Die Anfrage dazu ging am Montag hinaus und zählt für diese Woche: Von zweien ist noch eine frei.
    private static func seedMeeting(into s: inout SampleDatingService.Snapshot, meID: UUID, now: Date) {
        guard let i = s.plans.firstIndex(where: { $0.ownerID == mara }) else { return }
        s.plans[i].status = .agreed
        s.applications.append(PlanApplication(id: UUID(), planID: s.plans[i].id, applicantID: meID, sentence: T("demo.ask.mara"),
                                              sentAt: now.addingTimeInterval(-3 * 86_400), status: .accepted))
        let yesterday = Cities.vienna.calendar.startOfDay(for: now).addingTimeInterval(-5 * 3_600 - 36 * 60)
        s.meetings.append(Meeting(id: UUID(), planID: s.plans[i].id, partnerID: mara, start: s.plans[i].start, status: .agreed,
                                  cancelledAt: nil, extensionByMe: false, extensionByPartner: false, messages: [
                                    ChatMessage(id: UUID(), fromMe: false, text: T("demo.msg.1"), sentAt: yesterday),
                                    ChatMessage(id: UUID(), fromMe: true, text: T("demo.msg.2"), sentAt: yesterday.addingTimeInterval(17 * 60))
                                  ]))
    }
    #endif
}

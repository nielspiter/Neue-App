import Foundation

/// Beispielinhalte des Beispiel-Dienstes: echte Orte in Wien und Berlin, glaubwürdige Pläne, keine erfundenen Bewertungen.
/// Personen sind Beispiele und als solche im Datenblatt und in den Store-Texten benannt; mit dem Server entfallen sie.
/// Texte anderer Personen sind Nutzerinhalte und bleiben in ihrer Sprache (Deutsch), wie später auf dem Server.
enum SampleContent {
    private static func id(_ n: Int) -> UUID {
        let digits = String(n)
        return UUID(uuidString: "00000000-0000-4000-8000-" + String(repeating: "0", count: max(0, 12 - digits.count)) + digits)!
    }

    static let mara = id(1), jonas = id(2), sophie = id(3), lukas = id(4), nina = id(5)
    static let lena = id(6), tarek = id(7), paula = id(8), jan = id(9)

    static let people: [Person] = [
        Person(id: mara, firstName: "Mara", age: 34, cityID: "wien", job: "Grafikerin", intent: .serious, sentences: [
            "Ich sammle alte Kameras und benutze sie auch.",
            "Samstags bin ich am Naschmarkt, sonntags im Kaffeehaus.",
            "Ich suche jemanden, mit dem man gut schweigen kann."
        ], verifiedAt: nil),
        Person(id: jonas, firstName: "Jonas", age: 36, cityID: "wien", job: "Lehrer", intent: .serious, sentences: [
            "Ich lese zu viel und koche zu wenig.",
            "Im Winter gehe ich gern zu Lesungen.",
            "Ehrlichkeit ist mir wichtiger als Witz."
        ], verifiedAt: nil),
        Person(id: sophie, firstName: "Sophie", age: 29, cityID: "wien", job: "Ärztin in Ausbildung", intent: .open, sentences: [
            "Ich arbeite Schichten und plane deshalb gern im Voraus.",
            "Eislaufen kann ich besser als tanzen.",
            "Ich lache laut und oft."
        ], verifiedAt: nil),
        Person(id: lukas, firstName: "Lukas", age: 41, cityID: "wien", job: "Tischler", intent: .serious, sentences: [
            "Ich baue Möbel und repariere Fahrräder.",
            "Museen mag ich in kleinen Portionen.",
            "Ich habe eine Tochter, sie ist jedes zweite Wochenende bei mir."
        ], verifiedAt: nil),
        Person(id: nina, firstName: "Nina", age: 38, cityID: "wien", job: "Juristin", intent: .serious, sentences: [
            "Ich gehe jeden Sonntag lange spazieren.",
            "Ich mag klare Worte und warme Maroni.",
            "Ich suche etwas Ernstes."
        ], verifiedAt: nil),
        Person(id: lena, firstName: "Lena", age: 33, cityID: "berlin", job: "Produktdesignerin", intent: .serious, sentences: [
            "Ich gehe lieber in Ausstellungen als in Bars.",
            "Am Kanal fahre ich jeden Morgen Rad.",
            "Ich suche jemanden für die langen Sonntage."
        ], verifiedAt: nil),
        Person(id: tarek, firstName: "Tarek", age: 35, cityID: "berlin", job: "Koch", intent: .open, sentences: [
            "Ich koche beruflich und esse privat am liebsten Streetfood.",
            "Donnerstags bin ich in der Markthalle.",
            "Ich bin neugierig und pünktlich."
        ], verifiedAt: nil),
        Person(id: paula, firstName: "Paula", age: 31, cityID: "berlin", job: "Bibliothekarin", intent: .serious, sentences: [
            "Ich lasse auf dem Tempelhofer Feld Drachen steigen.",
            "Ich lese Krimis und löse sie nie.",
            "Ich suche etwas, das bleibt."
        ], verifiedAt: nil),
        Person(id: jan, firstName: "Jan", age: 39, cityID: "berlin", job: "Fahrradmechaniker", intent: .open, sentences: [
            "Ich schraube an alten Rädern.",
            "Sonntags bin ich im Mauerpark.",
            "Ich höre lieber zu, als zu reden."
        ], verifiedAt: nil)
    ]

    private struct PlanSeed {
        let owner: UUID
        let what: String
        let day: Int
        let hour: Int
        let minute: Int
        let city: String
        let district: String
        let minutes: Int
    }

    private static let week: [PlanSeed] = [
        PlanSeed(owner: jonas, what: "Lesung im Literaturhaus, danach ein Glas", day: 1, hour: 19, minute: 30, city: "wien", district: "Neubau", minutes: 120),
        PlanSeed(owner: sophie, what: "Eislaufen am Rathausplatz", day: 2, hour: 18, minute: 0, city: "wien", district: "Innere Stadt", minutes: 90),
        PlanSeed(owner: mara, what: "Flohmarkt am Naschmarkt, danach Melange im Café Sperl", day: 3, hour: 15, minute: 0, city: "wien", district: "Wieden", minutes: 120),
        PlanSeed(owner: lukas, what: "Bruegel-Saal im KHM, eine Stunde", day: 3, hour: 19, minute: 0, city: "wien", district: "Innere Stadt", minutes: 60),
        PlanSeed(owner: nina, what: "Prater Hauptallee bis zum Lusthaus", day: 4, hour: 11, minute: 0, city: "wien", district: "Leopoldstadt", minutes: 120),
        PlanSeed(owner: tarek, what: "Streetfood in der Markthalle Neun", day: 1, hour: 18, minute: 30, city: "berlin", district: "Kreuzberg", minutes: 90),
        PlanSeed(owner: lena, what: "Hamburger Bahnhof, danach Kaffee am Kanal", day: 2, hour: 16, minute: 0, city: "berlin", district: "Mitte", minutes: 150),
        PlanSeed(owner: paula, what: "Tempelhofer Feld, Drachen steigen lassen", day: 4, hour: 14, minute: 0, city: "berlin", district: "Neukölln", minutes: 120),
        PlanSeed(owner: jan, what: "Mauerpark-Flohmarkt, danach Currywurst", day: 5, hour: 12, minute: 0, city: "berlin", district: "Prenzlauer Berg", minutes: 120)
    ]

    static func at(day: Int, hour: Int, minute: Int, from now: Date, calendar: Calendar = .current) -> Date {
        let base = calendar.startOfDay(for: now)
        let d = calendar.date(byAdding: .day, value: day, to: base) ?? base
        return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: d) ?? d
    }

    /// Neue Woche mit Plänen anderer (ohne eigene Daten zu ändern).
    /// Wer im Beispiel die Echtheits-Prüfung schon bestanden hat (Datum relativ zum ersten Start).
    private static let verified: [UUID: Int] = [mara: 2, jonas: 5, sophie: 1, nina: 9, lena: 3, paula: 6]

    static func peopleVerified(now: Date) -> [Person] {
        people.map { p in
            var p = p
            if let days = verified[p.id] { p.verifiedAt = now.addingTimeInterval(-Double(days) * 86_400) }
            return p
        }
    }

    static func addWeek(into s: inout SampleDatingService.Snapshot, meID: UUID, now: Date) {
        if s.people.isEmpty { s.people = peopleVerified(now: now) }
        for seed in week {
            s.plans.append(DatePlan(id: UUID(), ownerID: seed.owner, what: seed.what,
                                    start: at(day: seed.day, hour: seed.hour, minute: seed.minute, from: now),
                                    cityID: seed.city, district: seed.district, durationMinutes: seed.minutes,
                                    createdAt: now, status: .open))
        }
    }

    /// Erster Start: Pläne der Woche, ein zugesagtes Treffen mit Gespräch, eine wartende Bewerbung und ein eigener Plan
    /// mit zwei eingegangenen Bewerbungen, damit jeder Ablauf sofort ausprobiert werden kann.
    static func seed(into s: inout SampleDatingService.Snapshot, meID: UUID, now: Date) {
        s.people = peopleVerified(now: now)
        addWeek(into: &s, meID: meID, now: now)
        let weekStart = Quota.week(containing: now).start

        // Zugesagtes Treffen: Maras Flohmarkt (Bewerbung aus der Vorwoche, zählt nicht mehr ins Kontingent).
        if let i = s.plans.firstIndex(where: { $0.ownerID == mara }) {
            s.plans[i].status = .agreed
            let plan = s.plans[i]
            let app = PlanApplication(id: UUID(), planID: plan.id, applicantID: meID,
                                      sentence: "Ich bin fast jeden Samstag am Naschmarkt und kenne den Stand mit den alten Kameras – den zeig ich dir.",
                                      sentAt: weekStart.addingTimeInterval(-86_400), status: .accepted)
            s.applications.append(app)
            s.meetings.append(Meeting(id: UUID(), planID: plan.id, partnerID: mara, start: plan.start, status: .agreed,
                                      cancelledAt: nil, extensionByMe: false, extensionByPartner: false, messages: [
                                        ChatMessage(id: UUID(), fromMe: false, text: "Treffen wir uns beim Kamera-Stand? Ich trag eine grüne Mütze.",
                                                    sentAt: now.addingTimeInterval(-3 * 3_600)),
                                        ChatMessage(id: UUID(), fromMe: true, text: "Passt! Ich bin ab 14:50 da.",
                                                    sentAt: now.addingTimeInterval(-2 * 3_600))
                                      ]))
        }
        // Wartende Bewerbung: Sophies Eislaufen (heute geschickt, zählt ins Kontingent).
        if let plan = s.plans.first(where: { $0.ownerID == sophie }) {
            s.applications.append(PlanApplication(id: UUID(), planID: plan.id, applicantID: meID,
                                                  sentence: "Ich falle beim Eislaufen garantiert einmal hin – du darfst lachen.",
                                                  sentAt: max(weekStart, now.addingTimeInterval(-600)), status: .pending))
        }
        // Eigener Plan mit zwei Bewerbungen.
        let mine = DatePlan(id: UUID(), ownerID: meID, what: "Spaziergang am Donaukanal, danach Kaffee",
                            start: at(day: 5, hour: 17, minute: 0, from: now), cityID: "wien", district: "Leopoldstadt",
                            durationMinutes: 90, createdAt: now.addingTimeInterval(-86_400), status: .open)
        s.plans.append(mine)
        s.applications.append(PlanApplication(id: UUID(), planID: mine.id, applicantID: lukas,
                                              sentence: "Ich wohne ums Eck und kenne das ruhigste Café am Kanal.",
                                              sentAt: now.addingTimeInterval(-5 * 3_600), status: .pending))
        s.applications.append(PlanApplication(id: UUID(), planID: mine.id, applicantID: nina,
                                              sentence: "Donaukanal im Winter mag ich sehr – ich bring Maroni mit.",
                                              sentAt: now.addingTimeInterval(-3 * 3_600), status: .pending))
    }
}

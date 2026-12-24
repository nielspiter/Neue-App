import Foundation

/// Beispielinhalte des Beispiel-Dienstes: echte Orte in Wien und Berlin, erfundene Personen und Pläne. Jede Person trägt
/// überall die Marke „Beispiel“ und nie das Zeichen „echt“ (es wurde ja niemand geprüft); mit dem Server entfallen sie.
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
        ], verifiedAt: nil, gender: .woman, isSample: true),
        Person(id: jonas, firstName: "Jonas", age: 36, cityID: "wien", job: "Lehrer", intent: .serious, sentences: [
            "Ich lese zu viel und koche zu wenig.",
            "Im Winter gehe ich gern zu Lesungen.",
            "Ehrlichkeit ist mir wichtiger als Witz."
        ], verifiedAt: nil, gender: .man, isSample: true),
        Person(id: sophie, firstName: "Sophie", age: 29, cityID: "wien", job: "Ärztin in Ausbildung", intent: .open, sentences: [
            "Ich arbeite Schichten und plane deshalb gern im Voraus.",
            "Eislaufen kann ich besser als tanzen.",
            "Ich lache laut und oft."
        ], verifiedAt: nil, gender: .woman, isSample: true),
        Person(id: lukas, firstName: "Lukas", age: 41, cityID: "wien", job: "Tischler", intent: .serious, sentences: [
            "Ich baue Möbel und repariere Fahrräder.",
            "Museen mag ich in kleinen Portionen.",
            "Ich habe eine Tochter, sie ist jedes zweite Wochenende bei mir."
        ], verifiedAt: nil, gender: .man, isSample: true),
        Person(id: nina, firstName: "Nina", age: 38, cityID: "wien", job: "Juristin", intent: .serious, sentences: [
            "Ich gehe jeden Sonntag lange spazieren.",
            "Ich mag klare Worte und warme Maroni.",
            "Ich suche etwas Ernstes."
        ], verifiedAt: nil, gender: .woman, isSample: true),
        Person(id: lena, firstName: "Lena", age: 33, cityID: "berlin", job: "Produktdesignerin", intent: .serious, sentences: [
            "Ich gehe lieber in Ausstellungen als in Bars.",
            "Am Kanal fahre ich jeden Morgen Rad.",
            "Ich suche jemanden für die langen Sonntage."
        ], verifiedAt: nil, gender: .woman, isSample: true),
        Person(id: tarek, firstName: "Tarek", age: 35, cityID: "berlin", job: "Koch", intent: .open, sentences: [
            "Ich koche beruflich und esse privat am liebsten Streetfood.",
            "Donnerstags bin ich in der Markthalle.",
            "Ich bin neugierig und pünktlich."
        ], verifiedAt: nil, gender: .man, isSample: true),
        Person(id: paula, firstName: "Paula", age: 31, cityID: "berlin", job: "Bibliothekarin", intent: .serious, sentences: [
            "Ich lasse auf dem Tempelhofer Feld Drachen steigen.",
            "Ich lese Krimis und löse sie nie.",
            "Ich suche etwas, das bleibt."
        ], verifiedAt: nil, gender: .woman, isSample: true),
        Person(id: jan, firstName: "Jan", age: 39, cityID: "berlin", job: "Fahrradmechaniker", intent: .open, sentences: [
            "Ich schraube an alten Rädern.",
            "Sonntags bin ich im Mauerpark.",
            "Ich höre lieber zu, als zu reden."
        ], verifiedAt: nil, gender: .man, isSample: true)
    ]

    private struct PlanSeed {
        let owner: UUID
        let what: String
        /// Wochentag wie in `Calendar` (1 = Sonntag … 7 = Samstag), damit ein Sonntags-Flohmarkt auch sonntags ist.
        let weekday: Int
        let hour: Int
        let minute: Int
        let city: String
        let district: String
        let minutes: Int
    }

    private static let week: [PlanSeed] = [
        PlanSeed(owner: jonas, what: "Lesung im Literaturhaus, danach ein Glas", weekday: 5, hour: 19, minute: 30, city: "wien", district: "Neubau", minutes: 120),
        PlanSeed(owner: sophie, what: "Eislaufen am Rathausplatz", weekday: 6, hour: 18, minute: 0, city: "wien", district: "Innere Stadt", minutes: 90),
        PlanSeed(owner: mara, what: "Flohmarkt am Naschmarkt, danach Melange im Café Sperl", weekday: 7, hour: 15, minute: 0, city: "wien", district: "Wieden", minutes: 120),
        PlanSeed(owner: lukas, what: "Bruegel-Saal im KHM, eine Stunde", weekday: 7, hour: 16, minute: 0, city: "wien", district: "Innere Stadt", minutes: 60),
        PlanSeed(owner: nina, what: "Prater Hauptallee bis zum Lusthaus", weekday: 1, hour: 11, minute: 0, city: "wien", district: "Leopoldstadt", minutes: 120),
        PlanSeed(owner: tarek, what: "Streetfood in der Markthalle Neun", weekday: 5, hour: 18, minute: 30, city: "berlin", district: "Kreuzberg", minutes: 90),
        PlanSeed(owner: lena, what: "Hamburger Bahnhof, danach Kaffee am Kanal", weekday: 6, hour: 16, minute: 0, city: "berlin", district: "Mitte", minutes: 150),
        PlanSeed(owner: paula, what: "Tempelhofer Feld, Drachen steigen lassen", weekday: 7, hour: 14, minute: 0, city: "berlin", district: "Neukölln", minutes: 120),
        PlanSeed(owner: jan, what: "Mauerpark-Flohmarkt, danach Currywurst", weekday: 1, hour: 12, minute: 0, city: "berlin", district: "Prenzlauer Berg", minutes: 120)
    ]

    /// Nächster Termin an diesem Wochentag, der noch in der Zukunft liegt (heute bis in sieben Tagen).
    static func next(weekday: Int, hour: Int, minute: Int, after now: Date, calendar: Calendar = .current) -> Date {
        let base = calendar.startOfDay(for: now)
        for offset in 0...7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: base), calendar.component(.weekday, from: day) == weekday,
                  let date = calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day), date > now else { continue }
            return date
        }
        return now.addingTimeInterval(7 * 86_400)
    }

    /// Bringt die Beispieldaten auf den Stand der laufenden Fassung, ohne Eigenes zu ändern: Personen auffrischen,
    /// erfundene „eigene“ Einträge der ersten Fassung entfernen, je Stadt eine Woche mit Plänen.
    static func prepare(_ s: inout SampleDatingService.Snapshot, meID: UUID, now: Date) {
        s.people = people
        if s.version < SampleDatingService.Snapshot.currentVersion {
            removeInventedEntries(from: &s, meID: meID)
            s.version = SampleDatingService.Snapshot.currentVersion
        }
        for city in Cities.all where !s.plans.contains(where: { $0.ownerID != meID && $0.cityID == city.id && $0.start > now && $0.status == .open }) {
            addWeek(into: &s, cityID: city.id, now: now)
        }
    }

    static func addWeek(into s: inout SampleDatingService.Snapshot, cityID: String, now: Date) {
        for seed in week where seed.city == cityID {
            s.plans.append(DatePlan(id: UUID(), ownerID: seed.owner, what: seed.what,
                                    start: next(weekday: seed.weekday, hour: seed.hour, minute: seed.minute, after: now),
                                    cityID: seed.city, district: seed.district, durationMinutes: seed.minutes,
                                    createdAt: now, status: .open))
        }
    }

    /// Texte, die die erste Fassung dem Nutzer in den Mund gelegt hat.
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

    /// Zwei Beispiel-Bewerbungen für einen eigenen Plan, passend zu Stadt und „Wen möchten Sie treffen?“.
    /// Blockierte fallen vorher heraus, damit andere passende Personen nachrücken.
    static func applicants(cityID: String, seeking: Seeking, blocked: Set<UUID> = []) -> [(UUID, String)] {
        let all: [(UUID, String)] = cityID == Cities.berlin.id
            ? [(lena, "Genau das wollte ich schon lange wieder machen."), (tarek, "Ich kenne dort ein gutes Café für danach."),
               (paula, "Ich bin dabei und bringe Tee mit."), (jan, "Klingt gut, ich komme mit dem Rad.")]
            : [(lukas, "Ich wohne ums Eck und kenne ein ruhiges Café für danach."), (nina, "Das mag ich sehr, ich bringe Maroni mit."),
               (sophie, "Nach der Frühschicht passt mir das perfekt."), (jonas, "Da bin ich dabei, ich war lange nicht dort.")]
        return Array(all.filter { id, _ in !blocked.contains(id) && people.contains { $0.id == id && seeking.matches($0.gender) } }.prefix(2))
    }

    #if DEBUG
    /// Voller Beispiel-Stand für Bildschirmfotos: jeder Stand der zwei Kreise einmal, eigener Plan, Treffen mit Gespräch.
    static func seedScreenshots(into s: inout SampleDatingService.Snapshot, meID: UUID, now: Date) {
        s.me.firstName = "Daniel"
        s.me.birthDate = Calendar.current.date(byAdding: .year, value: -37, to: now)
        s.me.job = "Koch"
        s.me.sentences = [
            "Ich koche sonntags für zu viele Leute.",
            "Am liebsten gehe ich durch Märkte und Antiquariate.",
            "Ich suche etwas Ernstes, aber ohne Eile."
        ]
        if let i = s.plans.firstIndex(where: { $0.ownerID == mara }) {
            s.plans[i].status = .agreed
            s.applications.append(PlanApplication(id: UUID(), planID: s.plans[i].id, applicantID: meID, sentence: inventedSentences[0],
                                                  sentAt: now.addingTimeInterval(-9 * 86_400), status: .accepted))
            s.meetings.append(Meeting(id: UUID(), planID: s.plans[i].id, partnerID: mara, start: s.plans[i].start, status: .agreed,
                                      cancelledAt: nil, extensionByMe: false, extensionByPartner: false, messages: [
                                        ChatMessage(id: UUID(), fromMe: false, text: "Treffen wir uns beim Kamera-Stand? Ich trage eine grüne Mütze.",
                                                    sentAt: now.addingTimeInterval(-3 * 3_600)),
                                        ChatMessage(id: UUID(), fromMe: true, text: "Passt! Ich bin ab 14:50 da.",
                                                    sentAt: now.addingTimeInterval(-2 * 3_600))
                                      ]))
        }
        if let plan = s.plans.first(where: { $0.ownerID == sophie }) {
            s.applications.append(PlanApplication(id: UUID(), planID: plan.id, applicantID: meID, sentence: inventedSentences[1],
                                                  sentAt: now.addingTimeInterval(-60), status: .pending))
        }
        let mine = DatePlan(id: UUID(), ownerID: meID, what: inventedPlan,
                            start: next(weekday: 1, hour: 17, minute: 0, after: now), cityID: "wien", district: "Leopoldstadt",
                            durationMinutes: 90, createdAt: now.addingTimeInterval(-86_400), status: .open)
        s.plans.append(mine)
        for (person, sentence) in applicants(cityID: "wien", seeking: .everyone) {
            s.applications.append(PlanApplication(id: UUID(), planID: mine.id, applicantID: person, sentence: sentence,
                                                  sentAt: now.addingTimeInterval(-3 * 3_600), status: .pending))
        }
    }
    #endif
}

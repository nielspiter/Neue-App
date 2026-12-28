import XCTest
@testable import Blattkunde

/// Feste Prüfungen ohne Oberfläche: Sätze der KI, Giftnotruf, Winter, Wochenstreifen (Nachprüfung 28.12.2026).
final class PlantTextTests: XCTestCase {
    private var vienna: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return calendar
    }

    private func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 9) -> Date {
        vienna.date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
    }

    private func plant(_ confidence: String, _ tox: Toxicity, tip: String = "") -> PlantID {
        var plant = PlantID(isPlant: true, commonName: "X", botanicalName: "", confidence: confidence, toxicity: tox)
        plant.tip = tip
        return plant
    }

    // MARK: M1

    /// Entwarnungen in allen acht Sprachen, auch umschrieben.
    private let reassuring = [
        "de": ["Ungiftig für Katzen.", "Die Pflanze ist nicht giftig.", "Gilt als unbedenklich.", "Für Haustiere ungefährlich.", "Enthält keine bekannten Giftstoffe.", "Völlig harmlos.", "Keine Gefahr für Kinder.", "Giftig ist die Pflanze nicht.", "Frei von Giftstoffen.", "Keine Giftwirkung bekannt.", "Haustierfreundlich."],
        "en": ["Non-toxic to cats.", "Nontoxic.", "This plant is not poisonous.", "Safe for pets.", "Considered harmless.", "Not known to be toxic.", "Pet-friendly.", "Free of toxins."],
        "fr": ["Non toxique pour les chats.", "La plante n'est pas toxique.", "Sans danger pour les animaux.", "Inoffensive.", "Aucune substance toxique connue."],
        "es": ["No tóxica para gatos.", "No es venenosa.", "Es inofensiva.", "Segura para mascotas.", "Sin riesgo para niños."],
        "it": ["Non tossica per i gatti.", "Non è velenosa.", "Priva di sostanze tossiche.", "Innocua per gli animali.", "Sicura per i bambini."],
        "pt": ["Não tóxica para gatos.", "Não é venenosa.", "Inofensiva para cães.", "Segura para crianças."],
        "nl": ["Niet giftig voor katten.", "Ongiftig.", "Onschadelijk voor honden.", "Veilig voor huisdieren."],
        "pl": ["Nietrująca dla kotów.", "Roślina nie jest trująca.", "Nieszkodliwa.", "Bezpieczna dla psów."]
    ]

    private let warnings = [
        "de": "Giftig für Katzen.", "en": "Toxic to cats.", "fr": "Toxique pour les chats.", "es": "Tóxica para gatos.",
        "it": "Tossica per i gatti.", "pt": "Tóxica para gatos.", "nl": "Giftig voor katten.", "pl": "Trująca dla kotów."
    ]

    func testUncertainPlantHidesReassuringNote() {
        for (language, lines) in reassuring {
            let warning = warnings[language] ?? ""
            for line in lines {
                let tox = Toxicity(humans: .safe, dogs: .safe, cats: .toxic, note: warning + " " + line, source: line)
                for level in ["medium", "low"] {
                    let shown = plant(level, tox, tip: line).shown
                    XCTAssertEqual(shown.toxicity.note, warning, "\(language): \(line)")
                    XCTAssertEqual(shown.toxicity.source, "", "\(language): \(line)")
                    XCTAssertEqual(shown.tip, "", "\(language): \(line)")
                    XCTAssertEqual(shown.toxicity.humans, .unknown)
                    XCTAssertEqual(shown.toxicity.cats, .toxic)
                }
                // Der Pflanzen-Doktor kennt die Pflanze nur geschätzt.
                if PlantText.saysNonToxic(line) { XCTAssertEqual(PlantText.shown(line, .hidesNonToxic), "", line) }
            }
        }
    }

    /// Warnungen bleiben auch bei unsicherer Bestimmung stehen.
    func testWarningsStay() {
        let more = ["Monstera deliciosa ist giftig.", "Nicht harmlos: Saft reizt die Haut.", "Not safe for cats.", "Nicht essbar.",
                    "Non comestible.", "No es comestible.", "Not edible.", "Niet eetbaar.", "Niejadalna.", "Ungenießbar.", "Darf nicht gegessen werden.",
                    "Ne se mange pas.", "Kann z. B. Erbrechen auslösen."]
        for line in Array(warnings.values) + more {
            XCTAssertEqual(PlantText.shown(line, .hidesReassurance), line)
            XCTAssertEqual(PlantText.shown(line, .always), line)
        }
        for line in warnings.values { XCTAssertTrue(PlantText.warnsOfPoison(line), line) }
    }

    /// Widersprechen sich Stufen, Satz und Quelle, gilt auch bei sicherer Bestimmung kein „ungiftig“.
    func testContradictionHidesReassurance() {
        let none = Toxicity(humans: .unknown, dogs: .unknown, cats: .unknown, note: "Ungiftig.", source: "ASPCA: non-toxic")
        XCTAssertEqual(plant("high", none).shownToxicity.note, "")
        XCTAssertEqual(plant("high", none).shownToxicity.source, "")
        let warned = plant("high", Toxicity(humans: .safe, dogs: .safe, cats: .safe, note: "Giftig für Katzen.", source: ""))
        XCTAssertEqual(warned.shownToxicity.cats, .unknown)
        XCTAssertEqual(warned.shownToxicity.note, "Giftig für Katzen.")
        XCTAssertTrue(warned.withholdsSafe)
        // Sicher und stimmig: nichts wird versteckt.
        let fine = Toxicity(humans: .safe, dogs: .safe, cats: .safe, note: "Ungiftig für Katzen.", source: "ASPCA: non-toxic")
        XCTAssertEqual(plant("high", fine).shownToxicity, fine)
        // „Harmlos“ in einem Pflegesatz des Doktors bleibt.
        XCTAssertEqual(PlantText.shown("Harmlose Alterung.", .hidesNonToxic), "Harmlose Alterung.")
    }

    // MARK: K1

    /// „Essbar“ und Heilwirkung nie, auch nicht bei sicherer Bestimmung.
    func testNeverClaimsFoodOrHealing() {
        let lines = [
            "Die Beeren sind essbar.", "Kann roh gegessen werden.", "Alte Heilpflanze.", "Als Tee beliebt.",
            "The leaves are edible.", "Used as a herbal remedy.", "Delicious in salads.",
            "Feuilles comestibles.", "Bonne en tisane.", "Plante médicinale.",
            "Hojas comestibles.", "Planta medicinal.", "Se puede comer cruda.",
            "Foglie commestibili.", "Pianta officinale.", "Ottima in insalata.",
            "Folhas comestíveis.", "Pode ser comida crua.",
            "De bladeren zijn eetbaar.", "Geneeskrachtig kruid.", "Kan rauw worden gegeten.",
            "Liście są jadalne.", "Roślina lecznicza.", "Nadaje się do jedzenia."
        ]
        for line in lines {
            XCTAssertEqual(PlantText.shown(line, .always), "", line)
            XCTAssertEqual(PlantText.shown("Hell stellen. " + line + " Wenig gießen.", .always), "Hell stellen. Wenig gießen.", line)
        }
        let sure = plant("high", Toxicity(humans: .safe, dogs: .safe, cats: .safe, note: "Ungiftig. Blätter essbar.", source: ""), tip: "Als Tee beliebt.")
        XCTAssertEqual(sure.shown.toxicity.note, "Ungiftig.")
        XCTAssertEqual(sure.shown.tip, "")
    }

    /// Gewöhnliche Pflegesätze bleiben, wie sie sind.
    func testCareSentencesStay() {
        for line in ["Erst gießen, wenn die oberen 3 cm trocken sind.", "Water when the top inch is dry; no direct sun.", "Arroser une fois par semaine, sans excès.",
                     "Regar sin encharcar.", "Annaffiare senza ristagni.", "Regar sem encharcar.", "Niet in de volle zon zetten.", "Nie stawiać w pełnym słońcu.",
                     "Mag het lekker warm hebben.", "Le meilleur remède : moins d'eau.", "Safely repot in spring."] {
            XCTAssertEqual(PlantText.shown(line, .hidesReassurance), line)
        }
    }

    // MARK: M4

    func testPoisonHelpPerCountry() {
        let numbers = ["AT": "01 406 43 43", "CH": "145", "ES": "91 562 04 20", "PT": "800 250 250", "BE": "070 245 245", "LU": "8002 5500",
                       "IE": "01 809 2166", "US": "1-800-222-1222", "AU": "13 11 26", "NZ": "0800 764 766"]
        for (region, number) in numbers {
            XCTAssertEqual(PoisonHelp.forRegion(region).people, .center(PoisonHelp.Line(number: number)), region)
        }
        for (region, count) in ["DE": 7, "FR": 8, "IT": 10, "CA": 2] {
            guard case .regional(let lines) = PoisonHelp.forRegion(region).people else { return XCTFail(region) }
            XCTAssertEqual(lines.count, count, region)
            XCTAssertEqual(Set(lines.map(\.number)).count, count, region)
            XCTAssertTrue(lines.allSatisfy { !$0.place.isEmpty }, region)
        }
        // Jedes Bundesland genau einmal.
        if case .regional(let lines) = PoisonHelp.forRegion("DE").people {
            XCTAssertEqual(Set(lines.flatMap { $0.place.components(separatedBy: ", ") }).count, 16)
        }
        // Keine Giftzentrale für Privatleute: Arzt bzw. 111.
        XCTAssertEqual(PoisonHelp.forRegion("NL").people, .doctor)
        XCTAssertEqual(PoisonHelp.forRegion("GB").people, .healthLine(PoisonHelp.Line(place: "NHS", number: "111")))
        let emergency = ["AT": "144", "CH": "144", "DE": "112", "FR": "15", "NL": "112", "PL": "112", "GB": "999", "US": "911", "AU": "000", "NZ": "111", "BR": "192", "SE": "112"]
        for (region, number) in emergency { XCTAssertEqual(PoisonHelp.forRegion(region).emergency?.number, number, region) }
        for region in ["PL", "SE", "BR"] { XCTAssertEqual(PoisonHelp.forRegion(region).people, .emergencyOnly, region) }
        // Unbekanntes Land: keine Nummer statt einer falschen.
        for region in ["JP", "", nil] {
            XCTAssertEqual(PoisonHelp.forRegion(region).people, .unknown)
            XCTAssertNil(PoisonHelp.forRegion(region).emergency)
        }
        for region in PoisonHelp.listed { XCTAssertNotEqual(PoisonHelp.forRegion(region).people, .unknown, region) }
        XCTAssertEqual(PoisonHelp.Line(number: "1-800-222-1222").url?.absoluteString, "tel:18002221222")
        XCTAssertEqual(PoisonHelp.Line(number: "01 406 43 43").url?.absoluteString, "tel:014064343")
    }

    // MARK: M3, K3

    func testWateringIntervalInWinter() {
        func days(_ month: Int, _ region: String, _ seasonal: Bool = true) -> Int {
            Watering.interval(everyDays: 7, seasonal: seasonal, now: date(2026, month, 15), region: region, calendar: vienna)
        }
        XCTAssertEqual(days(6, "AT"), 7)
        XCTAssertEqual(days(12, "AT"), 11)
        XCTAssertEqual(days(12, "AU"), 7)
        XCTAssertEqual(days(6, "AU"), 11)
        XCTAssertEqual(days(6, "BR"), 11, "Brasilien liegt auf der Südhalbkugel")
        XCTAssertEqual(days(12, "BR"), 7)
        XCTAssertEqual(days(12, "AT", false), 7, "Eigener Abstand bleibt")
        XCTAssertEqual(Watering.interval(everyDays: 0, seasonal: true, now: date(2026, 12, 15), region: "AT", calendar: vienna), 0)
        func due(_ anchor: Date, _ region: String = "AT", _ seasonal: Bool = true) -> Date? {
            Watering.wateringDue(anchor: anchor, everyDays: 7, seasonal: seasonal, region: region, calendar: vienna)
        }
        XCTAssertEqual(due(date(2026, 12, 1)), date(2026, 12, 12, 0))
        XCTAssertEqual(due(date(2026, 6, 1)), date(2026, 6, 8, 0))
        XCTAssertEqual(due(date(2026, 12, 1), "AT", false), date(2026, 12, 8, 0))
        XCTAssertEqual(due(date(2026, 6, 1), "NZ"), date(2026, 6, 12, 0))
        // Über den Jahreszeitenwechsel rückt der Termin nie zurück und springt nie.
        for start in [date(2026, 10, 15), date(2027, 2, 10)] {
            var last = due(start)!
            for offset in 1...30 {
                let next = due(vienna.date(byAdding: .day, value: offset, to: start)!)!
                let step = vienna.dateComponents([.day], from: last, to: next).day!
                XCTAssertTrue((0...2).contains(step), "\(step)")
                last = next
            }
        }
        XCTAssertNil(Watering.wateringDue(anchor: nil, everyDays: 7, seasonal: true, region: "AT", calendar: vienna))
    }

    /// Die Mitteilung rechnet genauso wie die Anzeige.
    func testReminderUsesWinterInterval() {
        func first(_ less: Bool) -> Date? {
            let plant = Watering.ReminderPlant(name: "Farn", waterAnchor: date(2026, 12, 1), waterEveryDays: 7, fertilizeAnchor: date(2026, 12, 1),
                                               fertilizeEveryDays: 0, watersLessInWinter: less)
            return Watering.plannedReminders([plant], hour: 8, now: date(2026, 12, 2), region: "AT", calendar: vienna).first?.date
        }
        XCTAssertEqual(first(true), date(2026, 12, 12, 8))
        XCTAssertEqual(first(false), date(2026, 12, 8, 8))
    }

    // MARK: Wochenstreifen

    /// Gegossen, fällig und Düngen bleiben im Streifen drei verschiedene Dinge.
    func testWeekMarksSeparateWateredDueAndFertilize() {
        // Mittwoch, 16.12.2026; Woche Mo 14. bis So 20.
        let now = date(2026, 12, 16, 10)
        func day(_ d: Int) -> Date { date(2026, 12, d) }
        let marks = Watering.weekMarks(waterAnchor: day(14), everyDays: 3, wateredDates: [day(14)], fertilizeAnchor: day(5),
                                       fertilizeEveryDays: 14, now: now, region: "AT", calendar: vienna)
        XCTAssertEqual(marks.count, 7)
        XCTAssertEqual(marks.map(\.watered), [true, false, false, false, false, false, false])
        XCTAssertEqual(marks.map(\.waterDue), [false, false, false, true, false, false, true], "Do 17. und So 20. fällig, Mo nur gegossen")
        XCTAssertEqual(marks.map(\.fertilizeDue), [false, false, false, false, false, true, false], "Düngen Sa 19.")
        // Überfällig: heute fällig, nicht in der Vergangenheit.
        let overdue = Watering.weekMarks(waterAnchor: day(10), everyDays: 3, fertilizeAnchor: nil, fertilizeEveryDays: 0, now: now, region: "AT", calendar: vienna)
        XCTAssertEqual(overdue.map(\.waterDue), [false, false, true, false, false, true, false])
        XCTAssertFalse(overdue.contains { $0.fertilizeDue })
        // Heute gegossen: Punkt heute, kein Tropfen mehr in dieser Woche.
        let fresh = Watering.weekMarks(waterAnchor: day(16), everyDays: 7, wateredDates: [day(16)], fertilizeAnchor: day(16), fertilizeEveryDays: 0,
                                       now: now, region: "AT", calendar: vienna)
        XCTAssertEqual(fresh.map(\.watered), [false, false, true, false, false, false, false])
        XCTAssertFalse(fresh.contains { $0.waterDue })
        // Winterabstand und Winterpause gelten auch hier.
        let winter = Watering.weekMarks(waterAnchor: day(10), everyDays: 7, seasonal: true, fertilizeAnchor: day(5), fertilizeEveryDays: 14,
                                        winterPause: true, now: now, region: "AT", calendar: vienna)
        XCTAssertFalse(winter.contains { $0.waterDue || $0.fertilizeDue })
    }
}

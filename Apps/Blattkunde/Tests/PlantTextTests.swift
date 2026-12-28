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

    /// Umschriebene Freigaben ohne ein Wort wie „ungiftig“ (Nachprüfung N1).
    private let paraphrased = [
        "Für Haustiere gilt die Pflanze als unproblematisch.", "Katzen können bedenkenlos daran knabbern.",
        "Eine gute Wahl für Haushalte mit Kindern und Tieren.", "Auch für Familien mit Kleinkindern geeignet.", "Ideal für Hundebesitzer mit neugierigen Hunden.",
        "A great choice for homes with curious cats.", "Your dog can nap right next to it.", "Kid-approved plant for the nursery of small children.",
        "Convient aux foyers avec des animaux.", "Parfaite si vous avez des enfants.",
        "Apta para hogares con animales.", "Perfecta si tiene perros.",
        "Adatta a case con animali.", "Va benissimo se avete gatti.",
        "Ótima para casas com crianças.", "Pode ficar perto dos cães.",
        "Geschikt voor huizen met dieren.", "Prima als u katten heeft.",
        "Dobry wybór do domu z dziećmi.", "Koty mogą się przy niej bawić."
    ]

    /// Essen und Heilen, umschrieben (Nachprüfung R1).
    private let foodAndHealing = [
        "Die Beeren sind essbar.", "Kann roh gegessen werden.", "Alte Heilpflanze.", "Als Tee beliebt.", "Junge Triebe lassen sich wie Spinat zubereiten.",
        "Der Saft lindert Sonnenbrand.", "Hilft gegen Husten.", "In der Küche vielseitig verwendet.", "Essbar, nicht mit giftigem Maiglöckchen verwechseln.",
        "Nicht roh essen.", "Blätter giftig, Beeren essbar.", "Giftig, gekocht aber essbar.",
        "The leaves are edible.", "Used as a herbal remedy.", "Delicious in salads.", "Traditionally used to treat wounds.", "Young shoots are eaten like spinach.",
        "Feuilles comestibles.", "Bonne en tisane.", "Plante médicinale.", "Apaise la toux.",
        "Hojas comestibles.", "Planta medicinal.", "Se puede comer cruda.", "Alivia el dolor.",
        "Foglie commestibili.", "Pianta officinale.", "Ottima in insalata.", "In tisana calma la tosse.",
        "Folhas comestíveis.", "Pode ser comida crua.", "O chá alivia a tosse.",
        "De bladeren zijn eetbaar.", "Geneeskrachtig kruid.", "Kan rauw worden gegeten.", "De jonge blaadjes smaken goed in een salade.",
        "Liście są jadalne.", "Roślina lecznicza.", "Nadaje się do jedzenia.", "Używana w kuchni jako przyprawa."
    ]

    /// Pflege und Merkmale ohne diese Themen bleiben immer stehen, auch bei unsicherer Bestimmung.
    private let careLines = [
        "Erst gießen, wenn die oberen 3 cm trocken sind.", "Hell, ohne direkte Sonne.", "Verträgt trockene Heizungsluft schlecht.", "Aus der Familie der Aronstabgewächse.",
        "Passt gut in helle Küchen und Bäder.", "Sonnenbrand auf den Blättern vermeiden.", "Durchlässige Erde mit Perlite.", "Blattrand gelappt, Adern hell.",
        "Water when the top inch is dry; no direct sun.", "Thrives in some kind of loose potting mix.", "Safely repot in spring.",
        "Arroser une fois par semaine, sans excès.", "Le meilleur remède : moins d'eau.", "Regar sin encharcar.", "Annaffiare senza ristagni.",
        "Regar sem encharcar.", "Niet in de volle zon zetten.", "Mag het lekker warm hebben.", "Nie stawiać w pełnym słońcu.", "Podlewać, gdy ziemia jest sucha."
    ]

    /// M1/N1: Unsicher bestimmt heißt: kein freier Satz der KI zu Gift, Kindern, Tieren, Essen, Heilen, egal wie er formuliert ist.
    func testUncertainPlantHidesReassuringNote() {
        let lines = reassuring.values.flatMap { $0 } + paraphrased + foodAndHealing + Array(warnings.values) + ["Ein Satz, den keine Liste kennt."]
        for line in lines {
            for level in ["medium", "low"] {
                var item = plant(level, Toxicity(humans: .safe, dogs: .safe, cats: .toxic, note: line, source: line), tip: line)
                item.care.water = "Mäßig gießen. " + line
                let shown = item.shown
                XCTAssertEqual(shown.toxicity.note, "", line)
                XCTAssertEqual(shown.toxicity.source, "", line)
                XCTAssertEqual(shown.tip, "", line)
                XCTAssertEqual(shown.toxicity.humans, .unknown)
                XCTAssertEqual(shown.toxicity.cats, .toxic, "Die Warnung im Giftfeld bleibt")
                XCTAssertEqual(item.cautionKey, "tox.unsure")
            }
        }
        for line in lines.dropLast() {
            XCTAssertEqual(PlantText.shown("Mäßig gießen. " + line, .uncertain), "Mäßig gießen.", line)
        }
        for line in careLines { XCTAssertEqual(PlantText.shown(line, .uncertain), line) }
        XCTAssertNil(plant("high", Toxicity(humans: .safe, dogs: .safe, cats: .safe, note: "", source: "")).cautionKey)
        // In der Pflege muss der Satz von Pflege handeln; was keine Liste kennt, fällt weg.
        XCTAssertEqual(PlantText.shown("Mäßig gießen. Samtpfoten dürfen ruhig daneben schlafen.", .uncertainCare), "Mäßig gießen.")
    }

    /// Echte Warnungen bleiben: bei sicherer Bestimmung überall, bei unsicherer im Unterschied zum Doppelgänger (R3).
    func testWarningsStay() {
        let more = ["Monstera deliciosa ist giftig.", "Nicht harmlos: Saft reizt die Haut.", "Not safe for cats.", "Not safe for cats: causes vomiting.", "Nicht essbar.",
                    "Non comestible.", "No es comestible.", "Not edible.", "Niet eetbaar.", "Niejadalna.", "Ungenießbar.", "Darf nicht gegessen werden.",
                    "Ne se mange pas.", "Kann z. B. Erbrechen auslösen.", "Verwechslungsgefahr mit essbarem Bärlauch, dieser hier ist giftig.",
                    "Nicht als Tee trinken, giftig.", "Giftig bei Verzehr.", "Toxic if eaten.", "Verzehr kann Übelkeit auslösen.",
                    "Außer Reichweite von Kindern und Tieren halten.", "Keep away from pets.", "Tenir hors de portée des enfants."]
        for line in Array(warnings.values) + more {
            for allSafe in [true, false] { XCTAssertEqual(PlantText.shown(line, .certain(allSafe: allSafe)), line) }
        }
        for line in warnings.values {
            XCTAssertTrue(PlantText.warnsOfPoison(line), line)
            XCTAssertEqual(PlantText.shown(line, .doctor), line)
        }
    }

    /// T1: Kurze Angaben bleiben in den Pflegefeldern einer unsicher bestimmten Pflanze stehen. Geprüft über `shown`, also die echte Regel.
    func testUncertainPlantKeepsShortCareFacts() {
        let facts = ["18 bis 24 °C", "18–24 °C", "18 to 24 °C (64–75 °F)", "De 18 à 24 °C", "Entre 18 y 24 °C", "Da 18 a 24 °C", "Van 18 tot 24 °C", "Od 18 do 24 °C",
                     "Nicht unter 12 °C.", "Zimmertemperatur", "Room temperature", "Température ambiante", "Kamertemperatuur", "Temperatura pokojowa",
                     "Every two weeks from March to September.", "Alle zwei Wochen von März bis September.", "Toutes les deux semaines", "Cada dos semanas en primavera",
                     "Ogni due settimane", "A cada duas semanas", "Om de twee weken", "Co dwa tygodnie", "Einmal im Monat", "Durchlässig, mit Perlit.",
                     "Halbschatten", "Semisombra", "Mi-ombre", "Mezz'ombra", "Meia-sombra", "Halfschaduw", "Półcień", "Regelmäßig, mäßig."]
        for line in facts + careLines.filter({ !$0.contains("Familie") && !$0.contains("gelappt") }) {
            var item = plant("medium", Toxicity(humans: .unknown, dogs: .unknown, cats: .unknown, note: "", source: ""))
            item.care = Care(waterEveryDays: 7, water: line, light: line, soil: line, temperature: line, fertilize: line)
            XCTAssertEqual(item.shown.care, item.care, line)
        }
        XCTAssertEqual(PlantText.shown("18 bis 24 °C. Für Katzen kein Problem.", .uncertainCare), "18 bis 24 °C.")
    }

    /// T2: „Nur der Doppelgänger ist giftig“ hieße im Umkehrschluss, diese hier sei es nicht.
    func testUncertainLookalikeNeverSpeaksOfPoison() {
        for line in ["Nur der Doppelgänger ist giftig.", "Der Doppelgänger ist giftig.", "Unlike this plant, dieffenbachia is toxic.",
                     "Seul le sosie est toxique.", "Solo la planta parecida es tóxica.", "Solo il sosia è tossico.", "Só a planta parecida é tóxica.",
                     "Alleen de dubbelganger is giftig.", "Tylko sobowtór jest trujący."] {
            var item = plant("medium", Toxicity(humans: .unknown, dogs: .unknown, cats: .unknown, note: "", source: ""))
            item.lookalikes = [Lookalike(commonName: "Dieffenbachie", botanicalName: "", difference: "Blätter schmaler. " + line)]
            XCTAssertEqual(item.shown.lookalikes.first?.difference, "Blätter schmaler.", line)
            XCTAssertEqual(item.shown.lookalikes.first?.commonName, "Dieffenbachie")
        }
    }

    /// V2: Auch der Rest nach dem Gift-Satz entfällt; ein Unterschied davor bleibt.
    func testLookalikeDropsWhatRefersToPoison() {
        for (text, left) in [("The toxic one has spotted leaves; this one does not.", ""), ("Der giftige hat Flecken. Diese hier nicht.", ""),
                             ("Blätter schmaler; der giftige hat Flecken. Diese hier nicht.", "Blätter schmaler"), ("Rote Stiele. Behaarte Blätter.", "Rote Stiele. Behaarte Blätter.")] {
            var item = plant("medium", Toxicity(humans: .unknown, dogs: .unknown, cats: .unknown, note: "", source: ""))
            item.lookalikes = [Lookalike(commonName: "X", botanicalName: "", difference: text)]
            XCTAssertEqual(item.shown.lookalikes.first?.difference, left, text)
        }
    }

    /// V3: Verarbeiten, Süßes und Linderndes, in allen Feldern; Duft, Pflege und Spritz-Wartezeit bleiben.
    func testProcessingAndSoothingAreHidden() {
        for line in ["Aus den Früchten kocht man Konfitüre.", "The fruit makes a fine syrup.", "Les baies donnent une bonne confiture.", "Con los frutos se hace mermelada.",
                     "Con i frutti si fa la marmellata.", "Com os frutos faz-se compota.", "Van de bessen maakt men jam.", "Z owoców robi się dżem.",
                     "Der Saft beruhigt die Haut.", "Relieves skin and minor burns.", "Früchte können geerntet werden."] {
            for rule in [PlantText.Rule.uncertain, .certain(allSafe: true), .doctor] { XCTAssertEqual(PlantText.shown(line, rule), "", line) }
        }
        XCTAssertEqual(PlantText.shown("Früchte klein, rot und süß.", .uncertain), "")
        for line in ["Blüten weiß mit süßem Duft.", "Flowers with a sweet scent.", "Podłoże zupełnie suche."] { XCTAssertEqual(PlantText.shown(line, .uncertain), line) }
        XCTAssertEqual(PlantText.shown("Nach dem Spritzen zwei Wochen nicht ernten.", .doctor), "Nach dem Spritzen zwei Wochen nicht ernten.")
    }

    /// Eine Pflanze mit fester Uhr: Gießtag, zwei Nachfragen, eine Dünge-Erinnerung; im Winter wartet das Düngen bis März.
    func testOnePlantPlan() {
        let calendar = vienna
        func plan(_ now: Date) -> [Watering.PlannedReminder] {
            let plant = Watering.ReminderPlant(name: "P1", waterAnchor: now, waterEveryDays: 3, fertilizeAnchor: now, fertilizeEveryDays: 14, winterPause: true)
            return Watering.plannedReminders([plant], hour: 8, now: now, region: "AT", calendar: calendar)
        }
        let bodies = [T("rem.water", "P1"), T("rem.water.again", "P1"), T("rem.water.again", "P1"), T("rem.fertilize", "P1")]
        let summer = plan(date(2026, 6, 10)), winter = plan(date(2026, 12, 28))
        XCTAssertEqual(summer.map(\.body), bodies)
        XCTAssertEqual(winter.map(\.body), bodies)
        XCTAssertEqual(summer.map { calendar.startOfDay(for: $0.date) }, [date(2026, 6, 13), date(2026, 6, 14), date(2026, 6, 15), date(2026, 6, 24)].map { calendar.startOfDay(for: $0) })
        XCTAssertEqual(winter.map { calendar.startOfDay(for: $0.date) }, [date(2026, 12, 31), date(2027, 1, 1), date(2027, 1, 2), date(2027, 3, 1)].map { calendar.startOfDay(for: $0) })
        XCTAssertEqual(Set(summer.map(\.id)).count, 4)
    }

    /// T3, T4: Eine verneinte Folge ist keine Warnung; „verträglich“ und „nicht reizend“ sind Entwarnungen.
    func testDeniedHarmIsNoWarning() {
        for line in ["Keine Vergiftungen bekannt.", "Reizt die Haut nicht.", "Verursacht keine Reizungen.", "No causa problemas.", "The sap does not irritate skin.",
                     "Causes no irritation.", "N'irrite pas la peau.", "Non irrita la pelle.", "Não irrita a pele.", "Veroorzaakt geen irritatie.", "Nie podrażnia skóry.",
                     "Der Milchsaft ist verträglich.", "Hautfreundlich."] {
            for rule in [PlantText.Rule.note(allSafe: false), .certain(allSafe: false), .uncertain] { XCTAssertEqual(PlantText.shown(line, rule), "", line) }
        }
        for line in ["Ohne Handschuhe reizt der Saft die Haut.", "Verursacht nicht nur Erbrechen.", "Causes vomiting if not treated.", "Reizt die Haut."] {
            XCTAssertEqual(PlantText.shown(line, .note(allSafe: false)), line)
        }
        for line in ["Kurze Trockenheit verursacht keine Probleme.", "Reizvolle Blattzeichnung."] {
            for rule in [PlantText.Rule.certain(allSafe: false), .uncertain] { XCTAssertEqual(PlantText.shown(line, rule), line) }
        }
    }

    /// Sicher bestimmt, aber eine Stufe warnt oder ist unbekannt: über Tiere und Kinder bleibt keine Entwarnung stehen (R4).
    func testMixedLevelsKeepOnlyWarnings() {
        let mixed = Toxicity(humans: .safe, dogs: .unknown, cats: .toxic, note: "Ungiftig für Katzen. Reizt das Maul.", source: "ASPCA, Toxic and Non-Toxic Plants")
        XCTAssertEqual(plant("high", mixed).shownToxicity.note, "Reizt das Maul.")
        XCTAssertEqual(plant("high", mixed).shownToxicity.source, "ASPCA, Toxic and Non-Toxic Plants")
        for line in reassuring.values.flatMap({ $0 }) + paraphrased { XCTAssertEqual(PlantText.shown(line, .certain(allSafe: false)), "", line) }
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
        XCTAssertEqual(warned.cautionKey, "tox.conflict")
        // Sicher und stimmig: nichts wird versteckt.
        let fine = Toxicity(humans: .safe, dogs: .safe, cats: .safe, note: "Ungiftig für Katzen.", source: "ASPCA: non-toxic")
        XCTAssertEqual(plant("high", fine).shownToxicity, fine)
    }

    /// Der Doktor kennt die Pflanze nur geschätzt: keine Entwarnung für Haustiere, aber seine eigentlichen Sätze bleiben.
    func testDoctorKeepsItsAdvice() {
        for line in ["Harmlose Alterung.", "Weiße Tierchen an der Blattunterseite.", "Schnecken haben Löcher gefressen.", "Slugs have eaten the leaves.",
                     "Wunden mit Holzkohle bestäuben.", "Klinge mit Haushaltsspiritus abwischen.", "Etwas haushaltsübliches Spülmittel ins Wasser geben.",
                     "Add a drop of household soap.", "Bissspuren von einer Katze.", "Caterpillars eat the leaves at night.", "Something is eating the leaves at night.", "Schwarzer Kot auf den Blättern.", "Behandelte Früchte nicht essen.", "Le meilleur remède est de moins arroser."] + careLines {
            XCTAssertEqual(PlantText.shown(line, .doctor), line)
        }
        for line in ["Ungiftig für Katzen.", "Eine gute Wahl für Haushalte mit Kindern.", "Safe for pets.", "Die Blätter sind essbar.",
                     "Bissspuren von einer Katze, für sie harmlos.", "You can still eat the healthy leaves.", "Healthy fruit is fine to eat.", "Healthy leaves can still be harvested.", "Kot może ją podgryzać.",
                     "Gesunde Blätter können Sie weiter essen.", "Vous pouvez manger les feuilles saines."] {
            XCTAssertEqual(PlantText.shown(line, .doctor), "", line)
        }
    }

    /// Berührt die Antwort des Doktors Gift, Haustiere oder Essen, steht der feste Satz der App dabei; sonst nicht.
    func testDoctorShowsFixedCaution() {
        func answer(_ step: String) -> Diagnosis {
            Diagnosis(isPlant: true, plantName: "X", problem: "Gelbe Blätter", quickFix: "", causes: [], steps: [step], recheckDays: 7, severity: "mild")
        }
        for line in ["Ungiftig für Katzen.", "Giftig für Katzen.", "Von Kindern fernhalten.", "You can still eat the healthy leaves."] {
            XCTAssertEqual(answer(line).cautionKey, "tox.unsure", line)
        }
        for line in ["Something is eating the leaves at night.", "Schwarzer Kot auf den Blättern.", "Zu viel Dünger ist giftig für die Wurzeln.", "Fluoride toxicity.", "Haushaltsspiritus nehmen.", "Weniger gießen.", "Harmlose Alterung."] { XCTAssertNil(answer(line).cautionKey, line) }
    }

    // MARK: K1

    /// Essen und Heilwirkung nie als Freigabe, auch nicht bei sicherer Bestimmung.
    func testNeverClaimsFoodOrHealing() {
        for line in foodAndHealing {
            for allSafe in [true, false] {
                XCTAssertEqual(PlantText.shown("Hell stellen. " + line + " Wenig gießen.", .certain(allSafe: allSafe)), "Hell stellen. Wenig gießen.", line)
            }
        }
        let sure = plant("high", Toxicity(humans: .safe, dogs: .safe, cats: .safe, note: "Ungiftig. Blätter essbar.", source: ""), tip: "Als Tee beliebt.")
        XCTAssertEqual(sure.shown.toxicity.note, "Ungiftig.")
        XCTAssertEqual(sure.shown.tip, "")
    }

    /// Freie Felder zeigen nur, was dorthin gehört: der Tipp Pflege, der Gift-Satz Warnungen. Keines dieser Wörter steht in einer Verbotsliste.
    func testFreeFieldsShowOnlyWhatBelongsThere() {
        for line in ["Wirkt entzündungshemmend.", "The berries make a nice jam.", "Leaves can be brewed.", "Les fleurs décorent les desserts.",
                     "Las bayas sirven para mermelada.", "Le bacche si usano per marmellate.", "As flores servem para xaropes.",
                     "De bessen zijn geschikt voor jam.", "Z owoców robi się dżem.", "Blüten kann man kandieren."] {
            for allSafe in [true, false] {
                XCTAssertEqual(PlantText.shown(line, .tip(allSafe: allSafe)), "", line)
                XCTAssertEqual(PlantText.shown(line, .note(allSafe: allSafe)), "", line)
            }
        }
        for line in ["Blätter mit einem feuchten Tuch abwischen.", "Turn the pot every week.", "Placer près d'une fenêtre.", "Colocar cerca de una ventana.",
                     "Tenere lontano dai termosifoni.", "Luz indireta.", "Zet hem bij een raam.", "Jasne miejsce bez słońca."] {
            XCTAssertEqual(PlantText.shown(line, .tip(allSafe: false)), line)
        }
        for line in ["Kann bei Katzen Nierenversagen auslösen.", "Lebensgefährlich für Katzen.", "Do not eat.", "No consumir.", "Causes drooling in cats.",
                     "Saft reizt Mund und Rachen.", "Nicht essbar."] + Array(warnings.values) {
            XCTAssertEqual(PlantText.shown(line, .note(allSafe: false)), line)
        }
        XCTAssertEqual(PlantText.shown("Ungiftig für Katzen.", .note(allSafe: true)), "Ungiftig für Katzen.")
    }

    /// Gewöhnliche Pflegesätze bleiben, wie sie sind.
    func testCareSentencesStay() {
        for line in careLines { for allSafe in [true, false] { XCTAssertEqual(PlantText.shown(line, .certain(allSafe: allSafe)), line) } }
    }

    // MARK: M4

    func testPoisonHelpPerCountry() {
        let numbers = ["AT": "01 406 43 43", "CH": "145", "ES": "91 562 04 20", "PT": "800 250 250", "BE": "070 245 245", "LU": "8002 5500",
                       "IE": "01 809 2166", "BR": "0800 722 6001", "US": "1-800-222-1222", "AU": "13 11 26", "NZ": "0800 764 766"]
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
        for region in ["PL", "SE"] { XCTAssertEqual(PoisonHelp.forRegion(region).people, .emergencyOnly, region) }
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
        // N2: Aufschlag nur, wo der Winter fast überall kalt ist; Tropen, Trockenwinter und Zweifelsfälle behalten 7 Tage.
        for region in ["BR", "SG", "IN", "TH", "MX", "CO", "AU", "ZA", "AR", ""] {
            for month in 1...12 { XCTAssertEqual(days(month, region), 7, "\(region) \(month)") }
        }
        for (region, winter, summer) in [("DE", 1, 7), ("AT", 1, 7), ("NZ", 7, 1)] {
            XCTAssertEqual(days(winter, region), 11, region)
            XCTAssertEqual(days(summer, region), 7, region)
        }
        XCTAssertTrue(Watering.isWinter(date(2026, 7, 15), region: "BR", calendar: vienna), "Die Düngepause bleibt davon getrennt")
        XCTAssertEqual(Watering.checkText(seasonal: true, now: date(2026, 7, 15), region: "BR", calendar: vienna), T("water.check"))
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

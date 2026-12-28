import Foundation

/// Das Fuchs-Lexikon: feste Texte der App zu häufigen Funden und zu Gruppen, ohne Internet, in acht Sprachen
/// (Resources/Lexikon). Die KI wählt höchstens die Kennung aus; keinen Satz, den ein Kind sieht, schreibt sie selbst.
/// Hinweis und Schild kommen nie von hier, sondern immer aus `SafetyRules`, `HazardWords` und `HarmlessThings`.
enum Lexicon {
    struct Entry {
        let id: String
        let names: [String]
        let small: [String]
        let middle: [String]
        /// Drei Sätze, die ohne die der Mittleren auskommen. Der zweite steht bei den Mittleren allein unter „Wusstest du?“.
        let big: [String]
        /// Ein Merkmal zum Selberschauen.
        let feature: String
        /// Erste Antwort ist die richtige.
        let riddle: (question: String, options: [String])
        let followUps: [FollowUp]

        init?(line: String) {
            let cells = line.components(separatedBy: "|").map { $0.trimmingCharacters(in: .whitespaces) }
            guard cells.count == 18, !cells.contains(where: \.isEmpty) else { return nil }
            id = cells[0]
            names = cells[1].components(separatedBy: "/").map { $0.trimmingCharacters(in: .whitespaces) }
            small = [cells[2], cells[3]]
            middle = [cells[4], cells[5]]
            big = [cells[6], cells[7], cells[8]]
            feature = cells[9]
            riddle = (cells[10], [cells[11], cells[12], cells[13]])
            followUps = [FollowUp(question: cells[14], answer: cells[15]), FollowUp(question: cells[16], answer: cells[17])]
        }

        /// Je Altersstufe andere Sätze: kurz für die Kleinen, mehr Wissen für die Großen.
        func explanation(for age: AgeBand) -> [String] {
            switch age {
            case .small: return small
            case .middle: return middle
            case .big: return big
            }
        }

        /// „Wusstest du?“, nur in der Mitte: Die Kleinen hören kurze Sätze, die Großen lesen alles schon in der Erklärung.
        func funFact(for age: AgeBand) -> String { age == .middle ? big[1] : "" }

        /// Die richtige Antwort steht je Eintrag an einer anderen, aber festen Stelle.
        var quiz: QuizQuestion {
            let place = id.unicodeScalars.reduce(0) { $0 + Int($1.value) } % 3
            var options = Array(riddle.options.dropFirst())
            options.insert(riddle.options[0], at: place)
            return QuizQuestion(question: riddle.question, options: options, correct: place)
        }
    }

    /// Was die App zu einem Fund erzählen darf.
    struct Hit {
        let entry: Entry
        /// Rätsel, Nachfragen und Merkmal nur, wenn nichts dagegen spricht.
        let canAsk: Bool
        /// Der Name selbst steht im Lexikon.
        let isExact: Bool
    }

    // MARK: Kennungen

    private struct Spec {
        let parent: String?
        let kinds: Set<String>
    }

    /// Eintrag, Gruppe darüber (`-` = keine), passende Arten der KI. Eine Kennung mit falscher Art zählt nicht: Die Ente aus Gummi ist kein Vogel.
    private static let specs: [String: Spec] = {
        let rows = """
        ladybird beetle animal
        ant insect animal
        bee insect animal
        snail crawler animal
        earthworm crawler animal
        dog mammal animal
        cat mammal animal
        horse mammal animal
        cow mammal animal
        rabbit mammal animal
        hedgehog mammal animal
        squirrel mammal animal
        duck bird animal
        blackbird bird animal
        hen bird animal
        pigeon bird animal
        frog - animal
        dandelion flower plant
        dandelion_clock flower plant
        daisy flower plant
        sunflower flower plant
        rose flower plant
        tulip flower plant
        clover - plant
        oak tree plant
        horse_chestnut wild_fruit plant,thing,food
        acorn wild_fruit plant,thing,food
        pine_cone wild_fruit plant,thing
        grass - plant
        moss - plant
        fern - plant
        feather - animal,thing
        stick - plant,thing
        puddle - thing,sky,rock
        cloud - sky
        moon sky_light sky
        rainbow - sky
        snowman - thing,toy_art,sky
        apple fruit food,plant
        banana fruit food,plant
        tomato vegetable food,plant
        carrot vegetable food,plant
        bread dish food,thing
        excavator vehicle vehicle
        tractor vehicle vehicle
        car vehicle vehicle
        bus vehicle vehicle
        train vehicle vehicle
        fire_engine truck vehicle
        bicycle vehicle vehicle
        airplane vehicle vehicle
        ball toy toy_art,thing
        teddy toy toy_art,thing
        toy_car toy toy_art,thing
        doll toy toy_art,thing
        puzzle toy toy_art,thing
        spoon kitchen thing
        cup kitchen thing
        chair furniture thing
        table furniture thing
        bed furniture thing
        lamp device thing
        clock household thing
        book household thing
        pencil household thing
        umbrella household thing
        backpack household thing
        shoe clothing thing
        bridge - building
        church - building
        traffic_light - thing,building
        beetle = animal
        butterfly = animal
        insect = animal
        spider = animal
        bird = animal
        mammal = animal
        fish = animal
        reptile = animal
        flower = plant
        tree = plant
        leaf = plant,thing
        wild_fruit = plant,thing,food
        stone = rock,thing
        shell = animal,thing,rock
        truck = vehicle
        boat = vehicle
        tool = thing
        furniture = thing
        toy = toy_art,thing
        clothing = thing
        kitchen = thing
        device = thing
        instrument = thing,toy_art
        fruit = food,plant
        house = building
        elephant mammal animal
        lion mammal animal
        giraffe mammal animal
        monkey mammal animal
        penguin bird animal
        crocodile reptile animal
        zebra mammal animal
        tiger mammal animal
        bear mammal animal
        crab sea_animal animal
        starfish sea_animal animal
        seagull bird animal
        sandcastle - thing,toy_art
        sea - thing,sky,rock
        lighthouse house building
        garbage_truck truck vehicle
        police_car vehicle vehicle
        crane vehicle vehicle,thing,building
        tram vehicle vehicle
        helicopter vehicle vehicle
        motorcycle vehicle vehicle
        slide playground thing,toy_art,building
        swing playground thing,toy_art,building
        castle house building
        sun sky_light sky
        snow - sky,thing
        bricks toy toy_art,thing
        stairs house_part building,thing
        window house_part building,thing
        key household thing
        toilet household thing
        bathtub household thing
        toothbrush household thing
        fridge device thing
        tv device thing
        pizza dish food
        cake dish food
        ice_cream dish food
        egg dish food
        caterpillar insect animal
        sheep mammal animal
        pig mammal animal
        sea_animal = animal
        crawler = animal
        dish = food
        vegetable = food,plant
        vehicle = vehicle
        sky_light = sky
        playground = thing,toy_art,building
        house_part = building,thing
        houseplant = plant,thing
        household = thing
        guinea_pig mammal animal
        hamster mammal animal
        deer mammal animal
        rhino mammal animal
        kangaroo mammal animal
        fox mammal animal
        goat mammal animal
        donkey mammal animal
        seal mammal animal
        hippo mammal animal
        meerkat mammal animal
        owl bird animal
        parrot bird animal
        tadpole - animal
        spider_web - thing,animal
        bird_nest - thing,animal,plant
        chocolate dish food,thing
        lightning - sky
        vacuum_cleaner device thing
        washing_machine device thing
        globe household thing
        board_game toy toy_art,thing
        cheese dish food
        road_sign - thing,building
        mailbox - thing,building
        """
        var out: [String: Spec] = [:]
        for row in rows.split(separator: "\n") {
            let cells = row.split(separator: " ").map(String.init)
            guard cells.count == 3 else { continue }
            let parent = cells[1] == "=" ? cells[0] : cells[1] == "-" ? nil : cells[1]
            out[cells[0]] = Spec(parent: parent, kinds: Set(cells[2].split(separator: ",").map(String.init)))
        }
        return out
    }()

    static var allIDs: Set<String> { Set(specs.keys) }
    static func kinds(of id: String) -> Set<String> { specs[id]?.kinds ?? [] }
    static func isGroup(_ id: String) -> Bool { specs[id]?.parent == id }
    /// Die Gruppe über einem Eintrag; eine Gruppe ist ihre eigene. `nil`: Dann gelten die allgemeinen Sätze (`FindFacts`).
    static func group(of id: String?) -> String? { id.flatMap { specs[$0]?.parent } }

    // MARK: Texte

    /// Texte einer Sprache.
    final class Book {
        let entries: [Entry]
        private let byID: [String: Entry]
        private let byName: [String: String]

        init(_ text: String) {
            entries = text.components(separatedBy: "\n").compactMap(Entry.init(line:))
            byID = Dictionary(entries.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            byName = Dictionary(entries.flatMap { entry in entry.names.map { (WordPattern.plain($0), entry.id) } }, uniquingKeysWith: { first, _ in first })
        }

        subscript(_ id: String) -> Entry? { byID[id] }

        /// Der ganze Name, ohne Farbe und „groß“, passend zur Art des Funds.
        func id(named name: String, kind: String?, language: String) -> String? {
            let plain = WordPattern.plain(name)
            guard let id = byName[plain] ?? byName[HarmlessThings.withoutColor(plain, language: language)] else { return nil }
            guard let kind else { return id }
            return Lexicon.specs[id]?.kinds.contains(kind) == true ? id : nil
        }

        /// „Rosenkäfer-Puppe“ nicht, „Weinbergschnecke Schnecke“ schon: Der Name des Eintrags steht als eigenes Wort im Namen.
        func names(_ id: String, in name: String) -> Bool {
            let full = " " + WordPattern.plain(name) + " "
            return byID[id]?.names.contains { full.contains(" " + WordPattern.plain($0) + " ") } == true
        }
    }

    private static let books = NSCache<NSString, Book>()

    static func book(for language: String) -> Book {
        if let known = books.object(forKey: language as NSString) { return known }
        let url = Bundle.main.url(forResource: "lexikon-\(language)", withExtension: "txt")
            ?? Bundle.main.url(forResource: "lexikon-en", withExtension: "txt")
        let book = Book(url.flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? "")
        books.setObject(book, forKey: language as NSString)
        return book
    }

    // MARK: Zuordnung

    /// Mit Schild: Tiere (Löwe, Krokodil), Pflanzen, Fahrzeuge und Gebäude sind zum Anschauen da, dort erzählt der genaue Eintrag, sonst die
    /// Gruppe. Dinge mit Schild behalten die Sätze zur Gefahr; Ausnahmen sind `lookOnly`. Ein Rätsel gibt es unter dem Schild nie.
    static func underShield(_ hit: Hit, for find: FindAnalysis, level: SafetyLevel) -> Hit? {
        // Zum Werkzeug erzählt der Fuchs nur unter genau den Namen im Eintrag (Spaten, „Werkzeug“). Messer, Säge, Axt behalten die Sätze zur Gefahr.
        if lookOnly.contains(hit.entry.id), hit.entry.id != "tool" || (hit.isExact && level == .askAdult) { return hit }
        guard ["animal", "plant", "vehicle", "building", "sky"].contains(find.subjectKind) else { return nil }
        if hit.isExact { return hit }
        guard find.subjectKind == "animal", let entry = group(of: hit.entry.id).flatMap({ book(for: find.textLanguage)[$0] }) else { return nil }
        return Hit(entry: entry, canAsk: false, isExact: false)
    }

    /// Ihre Sätze beschreiben nur und laden zu nichts ein.
    private static let lookOnly: Set<String> = ["sea", "tool", "traffic_light", "road_sign"]

    /// Name, Oberbegriff und Kennung müssen zusammenpassen. Unbekannte Kennung, unsicherer Fund oder Widerspruch: nur der Gruppentext.
    static func hit(for find: FindAnalysis, region: String? = Locale.current.region?.identifier) -> Hit? {
        // Zu Pilzen und Unbekanntem gibt es nur die allgemeinen Sätze.
        guard find.isUsable, find.subjectKind != "fungus", find.origin != .unknown else { return nil }
        let language = find.textLanguage, book = book(for: language)
        // Hat die Familie den Namen eingetippt, gilt die Art der KI nicht mehr; nur Spielzeug bleibt Spielzeug.
        let kind: String? = find.origin == .family && find.subjectKind != "toy_art" ? nil : find.subjectKind
        // „Blackbird“ ist in Nordamerika ein anderer Vogel als die Amsel: Dort gibt es nur den Gruppentext.
        let otherBlackbird = language == "en" && ["US", "CA"].contains(region ?? "") && !["common blackbird", "eurasian blackbird"].contains(WordPattern.plain(find.name))
        func local(_ id: String?) -> String? { id == "blackbird" && otherBlackbird ? "bird" : id }
        let named = local(book.id(named: find.name, kind: kind, language: language))
        let broad = local(find.group.flatMap { book.id(named: $0, kind: kind, language: language) })
        let said = local(find.lexiconId.flatMap { id in specs[id]?.kinds.contains(find.subjectKind) == true ? id : nil })

        func hit(_ id: String?, asks: Bool, exact: Bool = false) -> Hit? {
            id.flatMap { book[$0] }.map { Hit(entry: $0, canAsk: asks, isExact: exact) }
        }

        if find.origin == .family || find.certainty == .guess {
            return hit(group(of: named ?? broad ?? said), asks: false)
        }
        if let named {
            // Ein älterer Dienst schickt keine Kennung: Dann reicht der Name.
            let agrees = find.lexiconId == nil || said == named || (said != nil && said == group(of: named))
                || (isGroup(named) && said != nil && group(of: said) == named)
            return agrees ? hit(named, asks: true, exact: true) : hit(group(of: named), asks: false)
        }
        guard let said else {
            return find.lexiconId == nil ? hit(broad, asks: true) : hit(group(of: broad), asks: false)
        }
        if isGroup(said) {
            let fits = broad == nil || group(of: broad) == said
            return fits ? hit(said, asks: true) : hit(group(of: broad), asks: false)
        }
        // Eine genaue Kennung zu einem Namen, den die App nicht kennt: nur, wenn Name oder Oberbegriff sie auch nennen.
        if broad == said || book.names(said, in: find.name) { return hit(said, asks: true) }
        return hit(group(of: broad ?? said), asks: false)
    }
}

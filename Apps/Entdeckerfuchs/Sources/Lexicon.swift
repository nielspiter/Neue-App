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
        let big: [String]
        /// Ein Merkmal zum Selberschauen.
        let feature: String
        /// Erste Antwort ist die richtige.
        let riddle: (question: String, options: [String])
        let followUps: [FollowUp]

        init?(line: String) {
            let cells = line.components(separatedBy: "|").map { $0.trimmingCharacters(in: .whitespaces) }
            guard cells.count == 17, !cells.contains(where: \.isEmpty) else { return nil }
            id = cells[0]
            names = cells[1].components(separatedBy: "/").map { $0.trimmingCharacters(in: .whitespaces) }
            small = [cells[2], cells[3]]
            middle = [cells[4], cells[5]]
            big = [cells[6], cells[7]]
            feature = cells[8]
            riddle = (cells[9], [cells[10], cells[11], cells[12]])
            followUps = [FollowUp(question: cells[13], answer: cells[14]), FollowUp(question: cells[15], answer: cells[16])]
        }

        /// Je Altersstufe andere Sätze: kurz für die Kleinen, mehr Wissen für die Großen.
        func explanation(for age: AgeBand) -> [String] {
            switch age {
            case .small: return small
            case .middle: return middle
            case .big: return big + [middle[1]]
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
        snail - animal
        earthworm - animal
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
        moon - sky
        rainbow - sky
        snowman - thing,toy_art,sky
        apple fruit food,plant
        banana fruit food,plant
        tomato - food,plant
        carrot - food,plant
        bread - food,thing
        excavator - vehicle
        tractor - vehicle
        car - vehicle
        bus - vehicle
        train - vehicle
        fire_engine truck vehicle
        bicycle - vehicle
        airplane - vehicle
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
        clock - thing
        book - thing
        pencil - thing
        umbrella - thing
        backpack - thing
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

    /// Name, Oberbegriff und Kennung müssen zusammenpassen. Unbekannte Kennung, unsicherer Fund oder Widerspruch: nur der Gruppentext.
    static func hit(for find: FindAnalysis) -> Hit? {
        // Zu Pilzen und Unbekanntem gibt es nur die allgemeinen Sätze.
        guard find.isUsable, find.subjectKind != "fungus", find.origin != .unknown else { return nil }
        let language = find.textLanguage, book = book(for: language)
        // Hat die Familie den Namen eingetippt, gilt die Art der KI nicht mehr; nur Spielzeug bleibt Spielzeug.
        let kind: String? = find.origin == .family && find.subjectKind != "toy_art" ? nil : find.subjectKind
        let named = book.id(named: find.name, kind: kind, language: language)
        let broad = find.group.flatMap { book.id(named: $0, kind: kind, language: language) }
        let said = find.lexiconId.flatMap { id in specs[id]?.kinds.contains(find.subjectKind) == true ? id : nil }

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

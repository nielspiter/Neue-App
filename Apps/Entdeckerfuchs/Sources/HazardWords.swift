import Foundation

/// Kleine Mustersprache für die Wortlisten: `messer` = genau dieses Wort, `messer*` = Wort beginnt so, `*messer` = Wort endet so.
/// Verglichen wird ohne Groß- und Kleinschreibung, ohne Akzente und ohne Satzzeichen („Bügeleisen!“ = „bugeleisen“).
struct WordPattern: @unchecked Sendable {
    private let regex: NSRegularExpression?

    /// - Parameter list: Muster, durch Komma getrennt. Ein Muster darf aus mehreren Wörtern bestehen.
    init(_ list: String) {
        let parts = list.split(whereSeparator: { $0 == "," || $0 == "\n" })
            .map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
            .map { $0.replacingOccurrences(of: "*", with: "[a-z0-9]*") }
        regex = parts.isEmpty ? nil : try? NSRegularExpression(pattern: "(?<![a-z0-9])(?:" + parts.joined(separator: "|") + ")(?![a-z0-9])")
    }

    init(expression: String) { regex = try? NSRegularExpression(pattern: expression) }

    func matches(_ plain: String) -> Bool {
        regex?.firstMatch(in: plain, range: NSRange(plain.startIndex..., in: plain)) != nil
    }

    func removing(from plain: String) -> String {
        regex?.stringByReplacingMatches(in: plain, range: NSRange(plain.startIndex..., in: plain), withTemplate: "-") ?? plain
    }

    /// Nur Kleinbuchstaben a bis z, Ziffern und einzelne Leerzeichen.
    static func plain(_ text: String) -> String {
        var out = ""
        for scalar in text.lowercased().decomposedStringWithCanonicalMapping.unicodeScalars {
            switch scalar {
            case "a"..."z", "0"..."9": out.unicodeScalars.append(scalar)
            case "ß": out += "ss"
            case "ł": out += "l"
            case "œ": out += "oe"
            case "æ": out += "ae"
            case "ø": out += "o"
            default:
                // Akzente (als eigene Zeichen zerlegt) fallen weg, alles andere trennt Wörter.
                if (0x300...0x36F).contains(scalar.value) { continue }
                if !out.hasSuffix(" ") { out += " " }
            }
        }
        return out.trimmingCharacters(in: .whitespaces)
    }
}

/// Eigene Warnliste auf dem Gerät: Sie prüft den Namen, auch nach dem Umbenennen, unabhängig davon, was die KI meint.
/// Sie kann eine Warnung nur verschärfen, nie lockern.
enum HazardWords {
    enum Group: String, CaseIterable {
        /// Scharf, spitz, heiß, Strom, Glas, Kleinteile, Leiter: nur mit einem Erwachsenen.
        case help
        /// Feuer, Steckdose, Medikament, Chemie, Scherbe, Waffe, Knopfzelle: Abstand halten.
        case away
        /// Straße, Gleis, Baustelle.
        case road
        /// Fahrzeuge mit Motor: nur anschauen.
        case motor
        case water
        /// Essen, an dem man sich verschlucken kann oder das roh oder für Kinder ungeeignet ist.
        case snack
        /// Baut man damit oder schaut es an, reicht der freundliche Hinweis: Bausteine mit kleinen Teilen, portugiesisch „lâmpada“ (auch die Lampe).
        case parts
        case plant
        /// Pilze und die giftigsten Pflanzen (`WorstFinds`).
        case poison
        case animal
        /// Tiere, die beißen, stechen oder angreifen.
        case beast

        var level: SafetyLevel {
            switch self {
            case .help, .poison: return .askAdult
            case .away, .road, .water, .beast: return .keepAway
            case .motor, .animal: return .dontTouch
            case .plant: return .dontEat
            case .snack, .parts: return .askFirst
            }
        }

        /// Gilt nicht für Spielzeug: Ein Spielzeugauto ist kein Auto, ein Plüschbär kein Bär.
        var skipsToys: Bool { [.road, .motor, .water, .poison, .animal, .beast].contains(self) }
    }

    struct Table {
        let groups: [(Group, WordPattern)]
        /// Harmlose Wörter, in denen ein gefährliches steckt („Feuerwehr“).
        let harmless: WordPattern
        let toy: WordPattern
        /// Oberbegriffe („Käfer“, „Baum“): Im Quiz stünde sonst neben „Marienkäfer“ auch „Käfer“ zur Wahl.
        let general: WordPattern
        /// Namen, die nur im Ganzen etwas Gefährliches nennen (französisch „if“, die Eibe).
        let whole: [Group: Set<String>]
        /// Merkmale, die einem harmlosen Ding den Hinweis zurückgeben: rostig, zerbrochen, Pulver.
        let marks: WordPattern
        let metal: WordPattern
    }

    /// Wörter mit zwei Bedeutungen: Sprache, Art des Funds, harmlose Bedeutung. „Glace“ als Essen ist Speiseeis, als Ding oder draußen bleibt
    /// es die Eisfläche mit Schild. Alles andere im Namen warnt weiter.
    private static let harmlessForKind: [String: [String: WordPattern]] = [
        "en": ["toy_art": WordPattern("jigsaw, jigsaws")],
        "fr": ["food": WordPattern("glace, glaces"), "animal": WordPattern("punaise, punaises")],
        "nl": ["food": WordPattern("ijs")],
        "es": ["building": WordPattern("escalera, escaleras")],
        "it": ["building": WordPattern("scala, scale")],
        "pt": ["building": WordPattern("escada, escadas"), "vehicle": WordPattern("eletrico, eletricos")],
        "pl": ["toy_art": WordPattern("drabinki"), "building": WordPattern("drabinki")]
    ]

    /// Strengste Stufe, die ein Name verlangt.
    /// - Parameter marks: Erkennungsmerkmale; hier zählt nur, was wirklich gefährlich ist („scharfe Klinge“).
    /// - Parameter kind: Art des Funds, nur für `harmlessForKind`.
    static func level(names: [String], marks: [String] = [], isToy: Bool = false, kind: String? = nil, language: String) -> SafetyLevel {
        guard let table = tables[language] ?? tables["en"] else { return .none }
        let twofold = kind.flatMap { harmlessForKind[language]?[$0] }
        func strip(_ text: String) -> String {
            let plain = table.harmless.removing(from: WordPattern.plain(text))
            guard let twofold, isMeant(plain, twofold, orMore: kind == "food") else { return plain }
            return twofold.removing(from: plain)
        }
        var level = SafetyLevel.none
        for raw in names where !raw.isEmpty {
            let name = strip(raw)
            let toy = isToy || table.toy.matches(name)
            for (group, words) in table.groups where group.level > level && !(toy && group.skipsToys) {
                if words.matches(name) || table.whole[group]?.contains(name) == true { level = group.level }
            }
        }
        for mark in marks where level < .keepAway {
            if let away = table.groups.first(where: { $0.0 == .away })?.1, away.matches(strip(mark)) { level = .keepAway }
        }
        return level
    }

    /// Der ganze Name ist das Wort, höchstens mit Artikel davor: „une glace“ ja, „escalera de mano“ (die Leiter) nein.
    /// Beim Essen darf noch etwas folgen: „glace au chocolat“ ja, „plaque de glace“ nein.
    private static func isMeant(_ plain: String, _ word: WordPattern, orMore: Bool) -> Bool {
        var words = plain.split(separator: " ").map(String.init)
        if words.count > 1, Certainty.articles.contains(words[0]) { words.removeFirst() }
        guard let first = words.first, words.count == 1 || orMore else { return false }
        return word.matches(first)
    }

    /// Steht in einem Merkmal etwas Scharfes, Heißes, Giftiges oder Zerbrechliches?
    static func mentionsDanger(_ texts: [String], language: String) -> Bool {
        guard let table = tables[language] ?? tables["en"] else { return true }
        return texts.contains { text in
            let plain = table.harmless.removing(from: WordPattern.plain(text))
            return table.groups.contains { ($0.0 == .help || $0.0 == .away) && $0.1.matches(plain) }
        }
    }

    /// Spricht ein Merkmal gegen „sicher harmlos“? Rostig, zerbrochen, mit Pulver; aus Metall nur, wenn das zum Ding gehört.
    static func looksSuspicious(_ texts: [String], allowsMetal: Bool, language: String) -> Bool {
        guard let table = tables[language] ?? tables["en"] else { return true }
        return texts.contains { text in
            let plain = WordPattern.plain(text)
            return table.marks.matches(plain) || (!allowsMetal && table.metal.matches(plain))
        }
    }

    static func isAnimal(_ name: String, language: String) -> Bool {
        guard let table = tables[language] ?? tables["en"] else { return false }
        let plain = table.harmless.removing(from: WordPattern.plain(name))
        return table.groups.contains { ($0.0 == .animal || $0.0 == .beast) && $0.1.matches(plain) }
    }

    /// Wörter, die gar kein bestimmtes Ding nennen: Zwei „Gegenstände“ sind nie derselbe Fund.
    static func isVague(_ name: String, language: String) -> Bool {
        (vague[language] ?? vague["en"]!).split(separator: " ").contains { $0 == WordPattern.plain(name) }
    }

    private static let vague: [String: String] = [
        "de": "ding gegenstand gerat maschine werkzeug mobel kleidung spielzeug figur gefass instrument musikinstrument",
        "en": "thing object item device machine tool furniture clothing clothes toy figure container instrument",
        "fr": "chose objet appareil machine outil meuble vetement jouet figurine recipient instrument",
        "es": "cosa objeto aparato maquina herramienta mueble ropa juguete figura recipiente instrumento",
        "it": "cosa oggetto apparecchio macchina attrezzo strumento mobile vestito giocattolo statuina contenitore",
        "pt": "coisa objeto objecto aparelho maquina ferramenta movel roupa brinquedo figura recipiente instrumento",
        "nl": "ding voorwerp apparaat machine gereedschap meubel kleding speelgoed figuur bak instrument",
        "pl": "rzecz przedmiot urzadzenie maszyna narzedzie mebel ubranie zabawka figurka pojemnik instrument"
    ]

    /// Nennt das Wort nur eine Gruppe („Käfer“, „Baum“, „Auto“)?
    static func isGeneral(_ name: String, language: String) -> Bool {
        guard let table = tables[language] ?? tables["en"] else { return false }
        let plain = WordPattern.plain(name)
        return !plain.contains(" ") && table.general.matches(plain)
    }

    static let tables: [String: Table] = {
        var out: [String: Table] = [:]
        for (code, lists) in source {
            let groups = Group.allCases.map { group -> (Group, WordPattern) in
                (group, WordPattern((lists[group.rawValue] ?? "") + "," + WorstFinds.words(group.rawValue, code).patterns))
            }
            var whole: [Group: Set<String>] = [:]
            for group in Group.allCases { whole[group] = WorstFinds.words(group.rawValue, code).whole }
            out[code] = Table(groups: groups, harmless: WordPattern(lists["harmless"] ?? ""), toy: WordPattern(lists["toy"] ?? ""),
                              general: WordPattern(lists["general"] ?? ""), whole: whole,
                              marks: WordPattern(WorstFinds.words("mark", code).patterns), metal: WordPattern(WorstFinds.words("metal", code).patterns))
        }
        return out
    }()

    /// Schlüssel: Gruppe, dazu `harmless`, `toy` und `general`. Alles klein und ohne Akzente.
    private static let source: [String: [String: String]] = [
        "de": [
            "help": """
            *messer, *messern, messerblock*, *schere, *scheren, sage, sagen, *ensage, *torsage, *chsage, *ndsage, *issage, *ubsage, axt, axte, beil, \
            *nadel, *nadeln, nagel, nagelfeile, stahlnagel, *schraube, *schrauben, schraub*, *hammer, bohr*, *bohrer, werkzeug*, *zange, meissel*, \
            *feile, hobel, spaten, heugabel, mistgabel, sense, sichel, *draht, *haken, reisszwecke*, reissnagel*, heftzwecke*, tacker, *maher, \
            heckenschere, spiess*, zirkel, dosenoffner, korkenzieher, hacksler*, rasierer*, rasierapparat*, \
            stecker, *stecker, *kabel, *batterie, *batterien, akku*, *akku, ladegerat*, *lader, gluhbirne*, gluhlampe*, *steckdosenleiste, \
            toaster*, *eisen, *kocher, *herd, herdplatte*, kochplatte*, *ofen, ofen*, mikrowelle*, mixer, *mixer, fritteuse*, ventilator*, *fohn, haartrockner*, \
            heizung*, heizkorper*, *kerze, *kerzen, *topf heiss, bugel*eisen, \
            glas, *glas, glaser, *glaser, *flasche, *flaschen, vase, *vase, *spiegel, thermometer, *thermometer, \
            murmel*, *munze, *munzen, *perle, *perlen, *knopf, *knopfe, *magnet, *magnete, magnet*, *ballon, luftballon*, *tute, plastikbeutel*, \
            *leiter, *leitern, gerust*, *geruste, badewanne*, *wanne, *pool leer, klebeband*, *schnur
            """,
            "away": """
            *klinge, *klingen, *spritze, *spritzen, kanule*, skalpell*, *tablette, *tabletten, medikament*, medizin*, arznei*, *pille, *pillen, pillen*, *saft gegen*, \
            hustensaft*, *tropfen, *salbe, *salben, zapfchen, vitamin*, antibiotik*, \
            *steckdose, *steckdosen, strommast*, stromkasten*, sicherungskasten*, *sicherung, hochspannung*, stromleitung*, starkstrom*, \
            *feuerzeug, *feuerzeuge, streichholz*, zundholz*, feuer, *feuer, flamme*, *flamme, glut, grill, *grill, grillkohle*, kamin, *kamin, wunderkerze*, *boller, \
            *kracher, feuerwerk*, *rakete, *raketen, gas, gasflasche*, gasherd*, gaskocher*, gaskartusche*, gasbrenner*, gasgrill*, fackel*, spiritus*, \
            putz*mittel, *reiniger, reiniger, *reinigungsmittel, waschmittel*, *spulmittel, *maschinentab*, waschpulver*, weichspuler*, bleich*, chlor*, *saure, lauge, natronlauge*, \
            benzin*, diesel*, heizol*, *kanister, *verdunner, verdunnung*, terpentin*, *losungsmittel, lack, *lack, lackdose*, *farbdose, *kleber, kleb*stoff*, klebstoff*, leim, \
            spraydose*, *spray, *schutzmittel, *vernichter, *gift, gift*, entferner, *entferner, parfum*, desinfektion*, frostschutz*, abfluss*, \
            *scherbe, *scherben, zerbrochen* glas*, zerbrochen* flasche*, *splitter, \
            *pistole, *pistolen, *gewehr, *gewehre, *waffe, *waffen, revolver*, munition*, patrone*, *patrone, granate*, *bogen und pfeil*, pfeil und bogen, armbrust*, \
            *schwert, *schwerter, dolch*, *schleuder, knopfzelle*, *zigarette, *zigaretten, tabak*, *alkohol, bier, wein, schnaps, wodka
            """,
            "road": "strasse, *strasse, *strassen, kreuzung*, *kreuzung, autobahn*, *gleis, *gleise, schiene*, *schienen, bahnubergang*, bahnsteig*, baustelle*, *baustelle, parkplatz*, einfahrt",
            "motor": """
            auto, autos, *auto, *autos, pkw, lkw, *wagen, *bus, bus, busse, zug, *zug, *zuge, *bahn, lokomotive*, *lok, motorrad*, *roller, *scooter, moped*, *bagger, *lader fahrzeug, \
            traktor*, trecker, mahdrescher*, *kran, *krane, laster, sattelschlepper*, *maschine, walze, hubschrauber, flugzeug
            """,
            "water": "teich, *teich, fluss, *fluss, see, *see, bach, *bach, meer, *meer, *becken, *pool, schwimmbad*, freibad*, brunnen, *brunnen, *tonne wasser, regentonne*, wasserfall*, kanal, *kanal, hafen, *weiher, tumpel, eisflache*, stausee*, strand",
            "snack": "*nuss, *nusse, *nussen, mandel, mandeln, *traube, *trauben, bonbon*, lutscher, *lolli, kaugummi*, popcorn, *fleisch, *hackfleisch, rohe*, energy*, energiedrink*, kaffee*, cola",
            "plant": """
            *pilz, *pilze, pilz*, *beere, *beeren, *pflanze, *pflanzen, *blume, *blumen, *baum, *baume, *strauch, *busch, eibe, eibe*, maiglockchen*, *hut rot, fingerhut*, goldregen*, tollkirsche*, \
            efeu*, *nessel, *nesseln, kaktus*, kakteen, *distel, *kraut, *moos, *farn, *rose, rosen, *blatt, *kastanie, *kastanien, *eichel, eicheln, champignon*, oleander*, herbstzeitlose*, dieffenbachia*, *samen, wurzel
            """,
            "animal": """
            tier, *tier, *tiere, hund, *hund, *hunde, welpe, katze, *katze, *katzen, kater, *kafer, *spinne, *spinnen, biene, *biene, *bienen, *hummel, ameise*, *ameise, *raupe, *raupen, *vogel, *maus, *mause, ratte, \
            hase, *hase, kaninchen, igel, eichhornchen, fuchs, *fuchs, pferd, *pferd, pony, kuh, *kuh, schaf, ziege, schwein, *schwein, reh, hirsch, *frosch, krote*, *schnecke, *fisch, *echse, *kroten, \
            schildkrote*, ente, enten, stockente*, wildente*, gans, *gans, schwan, huhn, hahn, taube, *mowe, *insekt, *wanze, *fliege, *mucke, schmetterling*, *falter, *libelle, krebs, *krebs, *krabbe, seeigel*, molch, *esel, *marder, waschbar*
            """,
            "beast": "wespe*, *wespe, *wespen, hornisse*, *nest von wespen, wespennest*, zecke*, *zecke, *schlange, *schlangen, kreuzotter*, skorpion*, *qualle, *quallen, quallen*, wildschwein*, bar, *braunbar, eisbar, wolf, *wolf, lowe, tiger, krokodil*, hai, *hai, fledermaus*, eichenprozessionsspinner*, bulle, stier",
            "harmless": """
            eistute*, schultute*, zuckertute*, heissluftballon*, \
            feuerwehr*, feuerwanze*, feuerkafer*, feuersalamander*, feuerrot*, durchmesser*, *spielplatz, kuckucksuhr*, tannennadel*, nadelbaum*, fingernagel*, lowenzahn*, \
            regenbogen*, glasnudel*, wasserpistole*, klebepistole*, brillenglas*, vorleser, kleiderhaken*, sandale*, rutschbahn*, *spiegelei, spielautomat*, *malkasten, \
            fernglas, *fernglas, bucherregal*, globus*, kubus, omnibus modell, computermaus*, waschbecken*, wassertropfen*, regentropfen*, sauerkraut*, notenblatt*, arbeitsblatt*, kaffeetasse*, kaffeebecher*, kaffeekanne*, aufzug*, uberzug*, schreibmaschine*, nahmaschine*, kaffeemaschine*, spulmaschine, spulmaschinen, waschmaschine, waschmaschinen, vergrosserungsglas*, bilderbuch*, bus*uhr*, anzug, *anzug, \
            einkaufswagen, kinderwagen, puppenwagen, bollerwagen, vorhang*, bettbezug, *bezug, notenschlussel*, kissenbezug, spielzeugkiste*, blumentopf*, blumenvase leer, briefpapier, spinnrad, tierbuch*, fussabtreter
            """,
            "toy": "spielzeug*, *spielzeug, pluschtier*, *pluschtier, plusch*, kuscheltier*, stofftier*, holzspielzeug*, *aus holz, modell*, schaukelpferd, teddy*, playmobil*",
            "general": """
            tier, vogel, fisch, hund, katze, kafer, insekt, spinne, schmetterling, falter, ameise, schnecke, frosch, pferd, baum, blume, pflanze, strauch, busch, blatt, pilz, beere, gras, \
            obst, frucht, gemuse, essen, nuss, auto, fahrzeug, lastwagen, schiff, boot, flugzeug, zug, haus, gebaude, turm, stein, wolke, himmel, wasser, spielzeug, ball, puppe, figur, uhr, stuhl, lampe, \
            werkzeug, gerat, maschine, mobel, kleidung, schuh, buch, bild, gefass, flasche, instrument, musikinstrument, wanze, ding, gegenstand
            """
        ],
        "en": [
            "help": """
            *knife, *knives, scissors, shears, *shears, secateurs, saw, *saw, saws, axe, axes, hatchet, needle, needles, pin, pins, *pin, *pins, nail, nails, screw*, hammer*, drill*, *drill, tool, tools, toolbox, \
            pliers, chisel, file tool, spade, pitchfork, scythe, sickle, wire, *wire, hook, hooks, stapler, *mower, trimmer, skewer*, tin opener, can opener, corkscrew, shredder, razor, shaver, box cutter*, stanley knife, \
            plug, plugs, *cable, cables, lead, battery, batteries, charger*, *charger, light bulb*, bulb, power strip*, extension lead*, \
            toaster*, iron, clothes iron, iron for*, kettle*, stove*, cooker, hob, *oven, ovens, microwave*, blender*, mixer*, deep fryer, *fan, hairdryer*, hair dryer*, heater*, radiator*, candle*, \
            glass, *glass, bottle, bottles, *bottle, vase*, mirror*, thermometer*, marble, marbles, coin, coins, bead, beads, button, buttons, magnet*, balloon*, plastic bag*, carrier bag*, *ladder, ladders, scaffold*, bathtub*, bath tub, bath, cord, string
            """,
            "away": """
            blade, blades, *blade, syringe*, scalpel*, injection*, pill, pills, *tablet pill, tablets, medicine*, medication*, medic*, drug, drugs, cough*, *syrup for cough, ointment*, vitamin*, antibiotic*, \
            socket*, *socket, pylon*, fuse*, high voltage*, power line*, power lines, \
            lighter*, match, matches, matchbox, fire, *fire, flame*, bbq, barbecue*, *grill, fireplace*, sparkler*, firecracker*, firework*, rocket firework*, gas, gas*, torch flame, charcoal, \
            clean* product*, cleaner, *cleaner, cleaners, detergent*, *detergent, dishwasher tablet*, laundry pod*, washing powder*, washing up liquid, fabric softener, bleach*, chlorine, acid, \
            petrol*, gasoline*, diesel*, paint thinner*, thinner, turpentine, white spirit, solvent*, varnish*, glue*, superglue, spray*, aerosol*, *killer, weedkiller*, pesticide*, poison*, *poison, remover*, perfume*, disinfect*, antifreeze, \
            shard*, broken glass*, broken bottle*, splinter*, pistol*, gun, guns, *gun, rifle*, weapon*, revolver*, ammunition, bullet*, cartridge*, grenade*, bow and arrow*, crossbow*, sword*, dagger*, slingshot*, catapult*, \
            button battery, button batteries, button cell*, coin cell*, cigarette*, tobacco, vape*, alcohol*, beer, wine, vodka
            """,
            "road": "road*, street*, crossroad*, junction*, motorway*, highway*, railway track*, railway line*, railway crossing*, railway bridge*, railway station*, railroad track*, railroad crossing*, railroad line*, rail track*, train track*, tracks, level crossing*, platform, building site*, construction site*, car park*, driveway",
            "motor": "car, cars, bus, buses, coach, lorry, lorries, truck*, *truck, van, vans, train, trains, tram, trams, locomotive*, motorbike*, motorcycle*, scooter*, moped*, excavator*, digger*, tractor*, combine harvester*, *crane, cranes, bulldozer*, helicopter*, aeroplane, airplane, engine",
            "water": "pond*, river*, lake*, stream*, brook, sea, ocean, *pool, pools, well, wells, rain barrel*, water butt*, waterfall*, canal*, harbour*, harbor*, ice, beach, reservoir",
            "snack": "nut, nuts, *nut, *nuts, almond*, grape*, sweet, sweets, candy, candies, lollipop*, chewing gum, popcorn, raw *, *meat, energy drink*, coffee*, cola",
            "plant": """
            mushroom*, toadstool*, fungus, fungi, fly agaric*, *berry, *berries, plant, plants, flower, flowers, *flower, tree, trees, *tree, bush, shrub*, yew*, lily of the valley, lily, lilies, foxglove*, laburnum*, nightshade*, ivy, \
            nettle*, cactus*, cacti, thistle*, herb, herbs, moss, fern*, rose, roses, leaf, leaves, conker*, chestnut*, acorn*, oleander*, dandelion*, seed, seeds
            """,
            "animal": """
            animal*, dog, dogs, puppy, *dog, cat, cats, kitten, *beetle, *beetles, spider*, bee, bees, *bee, ant, ants, caterpillar*, bird*, *bird, mouse, mice, rat, rats, hare, rabbit*, hedgehog*, squirrel*, fox, foxes, horse, horses, pony, cow, cows, \
            sheep, goat, goats, pig, pigs, deer, stag, frog*, toad*, snail*, slug*, fish, *fish, lizard*, turtle*, tortoise*, duck*, goose, geese, swan*, chicken*, hen, cockerel, pigeon*, seagull*, insect*, *bug, bugs, fly, flies, mosquito*, butterfly, butterflies, moth*, dragonfly, crab*, sea urchin*, newt*, donkey*, raccoon*, badger*, ladybird*, ladybug*
            """,
            "beast": "wasp*, hornet*, tick, ticks, snake*, *snake, adder*, viper*, scorpion*, jellyfish*, *boar, boars, bear, bears, wolf, wolves, lion, lions, tiger*, crocodile*, alligator*, shark*, bat, bull, bulls, processionary*",
            "harmless": """
            ice cream*, icecream*, streetcar*, harbour seal*, harbor seal*, ice lolly, ice lollies, hot air balloon*, seesaw*, see saw, jigsaw puzzle*, beach ball*, blade of grass, blades of grass, sea star*, sea animal*, sea creature*, pill bug*, vacuum cleaner*, robot vacuum cleaner*, \
            computer mouse*, fire engine*, fire truck*, firetruck*, firefighter*, fire station*, firebug*, firefly, fireflies, teddy bear*, magnifying glass, magnifying lens, glasses, water gun*, water pistol*, glue gun*, pancake*, doughnut*, donut*, coconut mat, \
            shopping trolley, soap dish, baseball bat, cardboard box*, flower pot*, floor plan, snowman, streetlight model, street map*, pinwheel, pin board, fingernail*, toenail*, bookcase*, seashell*, starfish, sea shell*, iron man, football*, wellington*, bathroom*, bath mat*, bath towel*, bath duck*
            """,
            "toy": "toy, toys, toy *, plush*, stuffed*, soft toy*, cuddly*, model, model *, teddy*, wooden *, rocking horse*, playmobil*",
            "general": """
            animal, bird, fish, dog, cat, beetle, insect, bug, spider, butterfly, ant, snail, frog, horse, tree, flower, plant, bush, shrub, leaf, mushroom, berry, grass, fruit, vegetable, food, nut, car, vehicle, truck, ship, boat, plane, aeroplane, airplane, train, \
            house, building, tower, stone, rock, cloud, sky, water, toy, ball, doll, figure, clock, watch, chair, lamp, tool, device, machine, furniture, clothing, shoe, book, picture, bottle, instrument, thing, object
            """
        ],
        "fr": [
            "help": """
            couteau*, ciseau, ciseaux, secateur*, cisaille*, scie, scies, tronconneuse*, hache, haches, aiguille*, epingle*, clou, clous, vis, tournevis, marteau*, perceuse*, foret, outil*, pince, pinces, burin, lime, beche, fourche, faux, faucille, \
            fil de fer, fil barbele*, barbele*, hamecon*, crochet, punaise*, agrafeuse*, tondeuse*, brochette*, compas, ouvre boite*, tire bouchon*, rasoir*, cutter*, canif*, \
            fiche electrique*, prise male, cable*, pile, piles, batterie*, chargeur*, ampoule*, multiprise*, rallonge*, *electrique, \
            grille pain, toaster, fer a repasser, bouilloire*, cuisiniere*, plaque de cuisson, plaques de cuisson, four, fours, micro onde*, mixeur*, robot de cuisine, friteuse*, ventilateur*, seche cheveux, radiateur*, chauffage*, bougie*, \
            verre, verres, bouteille*, vase, vases, miroir*, thermometre*, bille, billes, piece de monnaie, pieces de monnaie, monnaie, perle, perles, bouton, boutons, aimant*, magnet, ballon de baudruche, baudruche, \
            sac en plastique, sacs en plastique, sac plastique, echelle*, escabeau*, echafaudage*, baignoire*, ficelle, cordon
            """,
            "away": """
            lame, lames, seringue*, scalpel*, piqure*, comprime, comprimes, medicament*, pilule*, pilulier*, sirop*, pommade*, vitamine*, antibiotique*, gelule*, suppositoire*, \
            prise electrique, prises electriques, prise de courant, prise, pylone*, tableau electrique, haute tension, ligne electrique, \
            briquet*, allumette*, feu, feux, flamme*, barbecue*, cheminee*, cierge magique*, petard*, feu d artifice, feux d artifice, fusee*, gaz, a gaz, rechaud*, torche*, charbon, \
            produit d entretien, produits d entretien, produit menager*, produits menager*, nettoyant*, detergent*, lessive*, tablette lave vaisselle, tablettes lave vaisselle, liquide vaisselle, adoucissant*, javel, chlore, acide*, \
            essence, bidon d essence, diesel, gazole, solvant*, diluant*, terebenthine, white spirit, vernis*, colle*, bombe*, aerosol*, spray*, desherbant*, pesticide*, insecticide*, poison*, mort aux rats, dissolvant*, parfum*, desinfectant*, antigel, \
            eclat de verre, eclats de verre, verre casse, bouteille cassee, bouteilles cassees, cassee, tesson*, echarde*, pistolet*, fusil*, arme, armes, revolver*, munition*, cartouche*, balle de fusil, grenade*, arc et fleche*, arbalete*, epee*, poignard*, lance pierre*, fronde*, \
            pile bouton, piles bouton, cigarette*, tabac, alcool, biere, vin, vodka
            """,
            "road": "route*, rue, rues, carrefour*, croisement*, autoroute*, voie ferree, voies ferrees, rail, rails, passage a niveau, quai, chantier*, parking*",
            "motor": "voiture*, auto, autos, bus, autobus, autocar, camion*, camionnette*, train, trains, tramway*, tram, locomotive*, moto, motos, motocyclette*, scooter*, trottinette electrique, mobylette*, pelleteuse*, tractopelle*, tracteur*, moissonneuse*, grue, grues, bulldozer*, helicoptere*, avion, avions",
            "water": "etang*, riviere*, fleuve*, lac, lacs, ruisseau*, mer, ocean*, piscine*, puits, recuperateur d eau, cascade*, canal, port, mare, plage, glace, barrage",
            "snack": "noix, noisette*, cacahuete*, amande*, raisin*, bonbon*, sucette*, chewing gum, pop corn, popcorn, viande*, *crue, boisson energisante, boissons energisantes, cafe, cola",
            "plant": """
            champignon*, amanite*, baie, baies, plante*, fleur, fleurs, arbre*, arbuste*, buisson*, if, muguet*, digitale*, cytise*, belladone*, lierre*, ortie*, cactus, chardon*, herbe*, mousse, fougere*, rose, roses, feuille, feuilles, marron, marrons, chataigne*, gland, glands, laurier*, pissenlit*, graine*
            """,
            "animal": """
            animal, animaux, chien*, chiot*, chat, chats, chaton*, scarabee*, araignee*, abeille*, bourdon*, fourmi*, chenille*, oiseau*, souris, rat, rats, lievre*, lapin*, herisson*, ecureuil*, renard*, cheval, chevaux, poney*, vache*, mouton*, chevre*, cochon*, chevreuil*, cerf*, \
            grenouille*, crapaud*, escargot*, limace*, poisson*, lezard*, tortue*, canard*, oie*, cygne*, poule*, coq, pigeon*, mouette*, insecte*, punaise rouge, gendarme insecte, mouche*, moustique*, papillon*, libellule*, crabe*, oursin*, triton*, ane, anes, raton laveur, blaireau*, coccinelle*, coleoptere*
            """,
            "beast": "guepe*, frelon*, tique*, serpent*, vipere*, scorpion*, meduse*, sanglier*, ours, loup, loups, lion, lions, tigre*, crocodile*, requin*, chauve souris, taureau*, processionnaire*",
            "harmless": """
            cornet de glace, cornets de glace, boule de glace, boules de glace, creme glacee, ballon de plage, ballons de plage, \
            feu tricolore*, feux tricolore*, feu de circulation, feux de circulation, feu de signalisation, feux de signalisation, feu rouge, feu vert, feu orange, feu pieton*, feux pieton*, feu pour pietons, \
            souris d ordinateur, camion de pompiers, ours en peluche, ballon de foot*, ballon de basket, lunettes, fer a cheval, pomme de terre, pommes de terre, moulin a vent, seau de plage, serviette de plage, cerf volant, chateau fort, arc en ciel, pain d epice, chaise electrique jouet, boite aux lettres, montre a gousset, \
            pistolet a eau, pistolet a colle, plaque de rue, tapis de souris, fruit de mer, etoile de mer, bonhomme de neige, piece de theatre, piece de puzzle, prise de judo, rose des vents, cheval a bascule, livre d images, pots de fleurs, pot de fleurs, dent de lion, papier a lettres, couverture*, oeil de tigre
            """,
            "toy": "jouet*, en peluche, peluche*, en bois, modele reduit, maquette*, doudou*, playmobil*",
            "general": """
            animal, oiseau, poisson, chien, chat, scarabee, coleoptere, insecte, araignee, papillon, fourmi, escargot, grenouille, cheval, arbre, fleur, plante, buisson, arbuste, feuille, champignon, baie, herbe, fruit, legume, nourriture, noix, voiture, vehicule, camion, bateau, avion, train, \
            maison, batiment, tour, pierre, caillou, nuage, ciel, eau, jouet, ballon, balle, poupee, figurine, horloge, montre, chaise, lampe, outil, appareil, machine, meuble, vetement, chaussure, livre, image, bouteille, instrument, chose, objet
            """
        ],
        "es": [
            "help": """
            cuchillo*, navaja*, cuter*, tijera*, podadera*, sierra*, motosierra*, serrucho*, hacha*, aguja*, alfiler*, clavo, clavos, tornillo*, destornillador*, martillo*, taladro*, herramienta*, alicate*, tenaza*, cincel*, lima metalica, pala de hierro, horca, guadana*, hoz, \
            alambre*, anzuelo*, gancho*, chincheta*, grapadora*, cortacesped*, brocheta*, compas, abrelatas, sacacorchos, maquinilla*, afeitadora*, \
            clavija*, cable*, pila, pilas, bateria*, cargador*, bombilla*, regleta*, alargador*, *electrico, *electrica, \
            tostadora*, tostador*, plancha*, hervidor*, cocina de gas, fogon*, vitroceramica*, horno*, microondas, batidora*, licuadora*, freidora*, ventilador*, secador*, radiador*, estufa*, calefactor*, vela, velas, \
            vidrio, cristal, vaso, vasos, botella*, jarron*, espejo*, termometro*, canica*, moneda*, cuentas, abalorio*, boton, botones, iman, imanes, globo, globos, bolsa de plastico, bolsas de plastico, \
            escalera*, andamio*, banera*, cordon*
            """,
            "away": """
            cuchilla*, hoja de afeitar, jeringa*, jeringuilla*, bisturi*, inyeccion*, pastilla*, medicamento*, medicina*, pildora*, comprimido*, pastillero*, jarabe*, pomada*, vitamina*, antibiotico*, capsula*, supositorio*, \
            enchufe*, toma de corriente, torre electrica, caja de fusibles, fusible*, cuadro electrico, alta tension, tendido electrico, \
            mechero*, encendedor*, cerilla*, fosforo*, fuego*, hoguera*, llama, llamas, barbacoa*, parrilla*, chimenea*, bengala*, petardo*, cohete*, fuegos artificiales, gas, de gas, antorcha*, carbon, \
            producto de limpieza, productos de limpieza, limpiador*, detergente*, lavavajillas, suavizante*, lejia*, cloro, acido*, gasolina*, diesel, gasoil, disolvente*, aguarras, barniz*, pegamento*, cola de contacto, spray*, aerosol*, \
            herbicida*, insecticida*, pesticida*, veneno*, matarratas, quitaesmalte*, perfume*, colonia, desinfectante*, anticongelante*, \
            trozo de vidrio, vidrio roto, cristal roto, cristales rotos, vidrios rotos, botella rota, botellas rotas, astilla*, pistola*, rifle*, escopeta*, fusil*, arma, armas, revolver*, municion*, bala, balas, cartucho*, granada de mano, arco y flecha*, ballesta*, espada*, punal*, daga*, tirachinas, honda, \
            pila de boton, pilas de boton, cigarrillo*, cigarro*, tabaco, alcohol, cerveza*, vino, vodka
            """,
            "road": "carretera*, calle, calles, cruce*, autopista*, autovia*, via del tren, vias del tren, via, vias, rail, railes, paso a nivel, anden, obra, obras, en construccion, aparcamiento*",
            "motor": "coche, coches, carro, carros, automovil*, autobus*, camion*, furgoneta*, tren, trenes, tranvia*, locomotora*, moto, motos, motocicleta*, patinete electrico, ciclomotor*, excavadora*, tractor*, cosechadora*, grua*, helicoptero*, avion, aviones",
            "water": "estanque*, rio, rios, lago*, laguna*, arroyo*, mar, oceano*, piscina*, pozo*, barril de lluvia, cascada*, canal, puerto, charca*, playa, hielo, pantano*, embalse*",
            "snack": "nuez, nueces, avellana*, cacahuete*, mani, almendra*, uva, uvas, caramelo*, piruleta*, chicle*, palomitas, carne*, *cruda, bebida energetica, bebidas energeticas, cafe, cola",
            "plant": """
            seta*, hongo*, champinon*, matamoscas, amanita*, baya, bayas, planta*, flor, flores, arbol*, arbusto*, tejo*, lirio*, dedalera*, belladona*, hiedra*, ortiga*, cactus, cardo*, hierba*, musgo*, helecho*, rosa, rosas, hoja, hojas, castana*, bellota*, adelfa*, diente de leon, semilla*
            """,
            "animal": """
            animal, animales, perro*, cachorro*, gato*, escarabajo*, arana*, abeja*, abejorro*, hormiga*, oruga*, pajaro*, ave, aves, raton*, rata*, liebre*, conejo*, erizo*, ardilla*, zorro*, caballo, caballos, poni*, vaca*, oveja*, cabra*, cerdo*, corzo*, ciervo*, rana*, sapo*, caracol*, babosa*, \
            pez, peces, lagartija*, lagarto*, tortuga*, pato*, ganso*, cisne*, gallina*, gallo*, paloma*, gaviota*, insecto*, chinche*, mosca*, mosquito*, mariposa*, polilla*, libelula*, cangrejo*, erizo de mar, triton*, burro*, mapache*, tejon*, mariquita*
            """,
            "beast": "avispa*, avispon*, garrapata*, serpiente*, culebra*, vibora*, escorpion*, alacran*, medusa*, jabali*, oso, osos, lobo*, leon, leones, tigre*, cocodrilo*, tiburon*, murcielago*, toro*, procesionaria*",
            "harmless": """
            globo terrestre, globos terrestres, caballito de mar, caballitos de mar, cangrejo de mar, langosta de mar, balon de playa, escalera de caracol, \
            raton de ordenador, diente de leon, camion de bomberos, oso de peluche, lupa, gafas, estrella de mar, globo terraqueo, molino de viento, pistola de agua, pistola de silicona, pelota de playa, cubo de playa, toalla de playa, mapa de carreteras, hoja de papel, caballito*, cuadro, reloj de sol, cometa, muneco de nieve, plato, mochila*, maceta*, \
            boton de flor, rosa de los vientos, arcoiris, calcetin*
            """,
            "toy": "juguete*, de peluche, peluche*, de madera, maqueta*, playmobil*",
            "general": """
            animal, pajaro, ave, pez, perro, gato, escarabajo, insecto, bicho, arana, mariposa, hormiga, caracol, rana, caballo, arbol, flor, planta, arbusto, hoja, seta, hongo, baya, hierba, fruta, verdura, comida, nuez, coche, vehiculo, camion, barco, avion, tren, casa, edificio, torre, piedra, roca, nube, cielo, agua, \
            juguete, pelota, muneca, figura, reloj, silla, lampara, herramienta, aparato, maquina, mueble, ropa, zapato, libro, imagen, botella, instrumento, cosa, objeto
            """
        ],
        "it": [
            "help": """
            coltell*, taglierin*, forbic*, cesoi*, sega, seghe, motosega, motoseghe, ascia, asce, accetta, ago, aghi, spillo, spilli, ferri da maglia, amo, ami, amo da pesca, chiodo, chiodi, vite, viti, cacciavite*, martell*, trapan*, attrezz*, pinza, pinze, tenaglia, scalpello*, lima di ferro, vanga, forcone, falce, \
            filo spinato, fil di ferro, gancio, ganci, puntina*, puntine*, spillatrice, graffettatrice, tosaerba, tagliaerba, spiedin*, compasso, apriscatole, cavatappi, rasoi*, \
            spina, spine, cavo, cavi, pila, pile, batteria, batterie, caricabatter*, caricator*, lampadin*, ciabatta elettrica, prolunga*, *elettrico, *elettrica, \
            tostapane, ferro da stiro, bollitor*, fornell*, piano cottura, forno, forni, microonde, frullator*, friggitric*, ventilator*, asciugacapelli, phon, stufa, stufe, termosifon*, radiator*, candela, candele, \
            vetro, bicchier*, bottigli*, vaso di vetro, specchio, specchi, termometr*, biglia, biglie, monet*, perlin*, bottone, bottoni, calamit*, magnet*, palloncin*, sacchetto di plastica, sacchetti di plastica, busta di plastica, \
            scala, scale, scaletta, impalcatur*, vasca da bagno, spago
            """,
            "away": """
            lama, lame, lametta*, lamette*, siring*, bisturi, iniezion*, compress*, farmac*, medicin*, medicinal*, pillol*, pastigli*, portapillole, sciropp*, pomat*, vitamin*, antibiotic*, capsul*, suppost*, \
            presa elettrica, prese elettriche, presa, presa di corrente, tralicci*, quadro elettrico, fusibil*, alta tensione, \
            accendin*, fiammifer*, fuoco, fuochi, falo, fiamm*, griglia, barbecue, brace, camino, caminetto, stellina scintillante, stelline scintillanti, petard*, fuochi d artificio, razzo, razzi, gas, a gas, torcia a fuoco, carbon*, \
            detersiv*, detergent*, prodotto per la pulizia, prodotti per la pulizia, ammorbident*, candeggin*, varechina, cloro, acid*, benzin*, gasolio, diesel, solvent*, diluent*, acquaragia, trementina, vernic*, colla, colle, bombolett*, spray*, \
            diserbant*, insetticid*, pesticid*, veleno*, veleni, acetone, profum*, disinfettant*, antigelo, scheggia*, schegge*, vetro rotto, vetri rotti, bottiglia rotta, bottiglie rotte, cocci, coccio, cocci di vetro, \
            pistol*, fucil*, arma, armi, revolver, munizion*, proiettil*, cartucc*, granata, arco e frecc*, balestr*, spada, spade, pugnal*, fionda, fionde, pila a bottone, pile a bottone, batteria a bottone, sigarett*, sigaro, tabacco, alcol*, birra, vino, vodka
            """,
            "road": "strada, strade, via trafficata, incroci*, autostrad*, binari*, rotai*, passaggio a livello, cantier*, parcheggi*",
            "motor": "auto, automobil*, macchina, macchine, autobus, bus, camion*, furgon*, treno, treni, tram, locomotiv*, moto, motociclett*, motorin*, scooter, monopattino elettrico, escavator*, ruspa, ruspe, trattor*, mietitrebbia, gru, elicotter*, aereo, aerei",
            "water": "stagn*, laghetto, fiume, fiumi, lago, laghi, ruscell*, torrent*, mare, oceano, piscin*, pozzo, pozzi, acqua piovana, cascat*, canal*, porto, spiaggia, ghiaccio, diga",
            "snack": "noce, noci, nocciol*, arachid*, mandorl*, uva, chicco d uva, caramell*, lecca lecca, gomma da masticare, popcorn, pop corn, carne*, *cruda, bevanda energetica, bevande energetiche, caffe, cola",
            "plant": """
            fungo, funghi, amanita*, bacca, bacche, pianta, piante, fiore, fiori, albero, alberi, arbusto, cespugli*, tasso, mughett*, digitale*, belladonna, edera, ortic*, cactus, cardo, cardi, erba, erbe, muschio, felc*, rosa, rose, foglia, foglie, castagn*, ghianda, ghiande, oleandr*, dente di leone, tarassaco, soffione, seme, semi
            """,
            "animal": """
            animal*, cane, cani, cucciol*, gatt*, coleotter*, scarabe*, ragno, ragni, ape, api, calabron*, bombo, formic*, bruco, bruchi, uccell*, topo, topi, ratto, ratti, lepr*, conigli*, riccio, ricci, scoiattol*, volpe, volpi, cavallo, cavalli, pony, mucc*, pecor*, capra, capre, maial*, capriol*, cerv*, \
            rana, rane, rospo, rospi, lumac*, chiocciol*, pesce, pesci, lucertol*, tartarug*, anatr*, oca, oche, cigno, cigni, gallin*, gallo, piccion*, gabbian*, insett*, cimic*, mosca, mosche, zanzar*, farfall*, falena, libellul*, granchi*, riccio di mare, triton*, asino, asini, procion*, coccinell*
            """,
            "beast": "vespa, vespe, calabron*, zecca, zecche, serpent*, viper*, scorpion*, medus*, cinghial*, orso, orsi, lupo, lupi, leone, leoni, tigre, tigri, coccodrill*, squal*, pipistrell*, toro, tori, processionaria",
            "harmless": """
            pallone da spiaggia, palloni da spiaggia, granchio di mare, granchi di mare, scala a chiocciola, \
            camion dei pompieri, dente di leone, vigili del fuoco, cimice del fuoco, cimici del fuoco, cimice di fuoco, autopompa, orso di peluche, orsacchiotto*, lente d ingrandimento, occhiali*, stella marina, stella di mare, mulino a vento, pistola ad acqua, cavallo a dondolo, pupazzo di neve, vaso da fiori, vasi da fiori, arcobaleno, secchiello, foglio, rosa dei venti, dente, cartella di scuola, orologio, ferro di cavallo, tenda da finestra, quadro, tazza di plastica, scala musicale
            """,
            "toy": "giocattol*, di peluche, peluche*, di legno, modellin*, playmobil*",
            "general": """
            animale, uccello, pesce, cane, gatto, coleottero, scarabeo, insetto, ragno, farfalla, formica, lumaca, rana, cavallo, albero, fiore, pianta, cespuglio, arbusto, foglia, fungo, bacca, erba, frutta, frutto, verdura, cibo, noce, auto, automobile, macchina, veicolo, camion, nave, barca, aereo, treno, casa, edificio, torre, \
            pietra, sasso, roccia, nuvola, cielo, acqua, giocattolo, palla, bambola, statuetta, orologio, sedia, lampada, attrezzo, apparecchio, mobile, vestito, scarpa, libro, immagine, bottiglia, strumento, cosa, oggetto
            """
        ],
        "pt": [
            "help": """
            faca, facas, canivete*, x ato, estilete*, tesoura*, serra, serras, serrote*, motosserra*, machado*, agulha*, alfinete*, prego, pregos, parafuso*, chave de fendas, chave inglesa, martelo*, berbequim*, furadeira*, ferramenta*, alicate*, formao, enxada*, forquilha, foice*, \
            arame*, anzol, anzois, gancho*, piones*, percevejo de papel, tacha*, agrafador*, grampeador*, corta relva, cortador de relva, espeto*, compasso, abre latas, saca rolhas, maquina de barbear, barbeador*, \
            ficha eletrica, ficha, cabo eletrico, cabo, cabos, pilha, pilhas, bateria*, carregador*, lampada fluorescente*, lampada incandescente*, lampada led*, lampada fundida, lampada partida, extensao, *eletrico, *eletrica, \
            torradeira*, ferro de engomar, ferro de passar, chaleira*, fogao, fogoes, placa de fogao, forno*, micro ondas, liquidificador*, batedeira*, varinha magica, fritadeira*, ventoinha*, ventilador*, secador*, aquecedor*, radiador*, vela, velas, \
            vidro, vidros, copo, copos, garrafa*, jarra*, espelho*, termometro*, berlinde*, moeda*, missanga*, conta, contas, botao, botoes, iman, imanes, ima, balao, baloes, saco de plastico, sacos de plastico, \
            escadote*, escada*, andaime*, banheira*, cordel, fio
            """,
            "away": """
            lamina*, seringa*, bisturi*, injecao, comprimido*, medicamento*, remedio*, pilula*, xarope*, pomada*, vitamina*, antibiotico*, capsula*, supositorio*, \
            tomada*, poste eletrico, quadro eletrico, fusivel, fusiveis, alta tensao, \
            isqueiro*, fosforo*, fogo, fogueira*, chama, chamas, churrasqueira*, grelhador*, lareira*, vela de faiscas, petardo*, bombinha*, foguete*, fogo de artificio, gas, a gas, tocha, carvao, \
            produto de limpeza, produtos de limpeza, detergente*, limpa *, amaciador*, lixivia*, cloro, acido*, pastilha da maquina*, pastilhas da maquina*, gasolina*, gasoleo, diesel, diluente*, solvente*, aguarras, verniz*, cola, colas, spray*, aerossol, \
            herbicida*, inseticida*, pesticida*, veneno*, raticida*, acetona*, removedor*, perfume*, desinfetante*, anticongelante*, caco, cacos, vidro partido, vidros partidos, garrafa partida, garrafas partidas, lasca*, farpa*, \
            pistola*, espingarda*, rifle*, arma, armas, revolver*, municao, municoes, bala de pistola, cartucho*, granada*, arco e flecha*, besta, espada*, punhal, fisga*, pilha de botao, pilhas de botao, cigarro*, tabaco, alcool, cerveja*, vinho, vodca
            """,
            "road": "estrada*, rua, ruas, cruzamento*, autoestrada*, linha do comboio, linha de comboio, linha ferrea, carris, passagem de nivel, estaleiro*, obra, obras, estacionamento*",
            "motor": "carro*, automovel, automoveis, autocarro*, onibus, camiao, camioes, caminhao, carrinha*, comboio*, trem, eletrico, locomotiva*, mota, motas, moto, motorizada*, trotinete eletrica, escavadora*, trator*, ceifeira*, grua*, guindaste*, helicoptero*, aviao, avioes",
            "water": "lago*, lagoa*, rio, rios, ribeiro*, riacho*, mar, oceano, piscina*, poco*, agua da chuva, cascata*, cachoeira*, canal, porto, charco*, praia, gelo, barragem*, represa",
            "snack": "noz, nozes, avela, avelas, amendoim, amendoins, amendoa*, uva, uvas, rebucado*, chupa chupa, pastilha elastica, pipocas, carne*, *crua, bebida energetica, bebidas energeticas, cafe, cola refrigerante",
            "plant": """
            cogumelo*, amanita*, baga*, planta*, flor, flores, arvore*, arbusto*, teixo*, lirio*, dedaleira*, beladona, hera, urtiga*, cato, catos, cacto*, cardo*, erva*, musgo*, feto, fetos, samambaia, rosa, rosas, folha, folhas, castanha*, bolota*, loendro*, dente de leao, semente*
            """,
            "animal": """
            animal, animais, cao, caes, cachorro*, gato*, gatinho*, escaravelho*, besouro*, aranha*, abelha*, abelhao, formiga*, passaro*, ave, aves, rato*, ratazana*, lebre*, coelho*, ourico*, esquilo*, raposa*, cavalo, cavalos, ponei*, vaca*, ovelha*, cabra*, porco*, corca*, veado*, ra, ras, sapo*, caracol, caracois, lesma*, \
            peixe*, lagartixa*, lagarto*, lagarta*, tartaruga*, pato*, ganso*, cisne*, galinha*, galo, galos, pombo*, gaivota*, inseto*, percevejo*, mosca*, mosquito*, borboleta*, traca*, libelula*, caranguejo*, ourico do mar, tritao, burro*, guaxinim, joaninha*
            """,
            "beast": "vespa*, vespao, carraca*, carrapato*, cobra*, serpente*, vibora*, escorpiao, alforreca*, medusa*, agua viva, javali*, urso, ursos, lobo*, leao, leoes, tigre*, crocodilo*, tubarao, morcego*, touro*, processionaria*",
            "harmless": """
            queijo da serra, barco a vela, barcos a vela, bola de praia, bolas de praia, lagosta*, bicho de conta, bichos de conta, porta da rua, escada em caracol, \
            rato de computador, dente de leao, rato do computador, carro de bombeiros, vara de arames, urso de peluche, guarda chuva, estrela do mar, moinho de vento, pistola de agua, balde de praia, toalha de praia, boneco de neve, folha de papel, rosa dos ventos, arco iris, lapis de cor, cavalo de baloico, porta moedas, maquina de escrever, maquina fotografica, quadro, relogio*, copo de plastico, livro*
            """,
            "toy": "brinquedo*, de brincar, de peluche, peluche*, de madeira, miniatura*, playmobil*",
            "general": """
            animal, passaro, ave, peixe, cao, gato, escaravelho, besouro, inseto, bicho, aranha, borboleta, formiga, caracol, ra, cavalo, arvore, flor, planta, arbusto, folha, cogumelo, baga, erva, relva, fruta, fruto, legume, comida, noz, carro, veiculo, camiao, navio, barco, aviao, comboio, casa, edificio, torre, pedra, rocha, nuvem, ceu, agua, \
            brinquedo, bola, boneca, figura, relogio, cadeira, candeeiro, lampada, ferramenta, aparelho, maquina, movel, roupa, sapato, livro, imagem, garrafa, instrumento, coisa, objeto
            """
        ],
        "nl": [
            "help": """
            mes, *mes, messen, *messen, *mesje, *mesjes, schaar, *schaar, scharen, zaag, *zaag, bijl, *bijl, naald, *naald, *naalden, speld, *speld, *spelden, spijker*, schroef, *schroef, schroeven*, schroeven*draaier, hamer, *hamer, boor*, *boor, gereedschap*, tang, *tang, beitel*, vijl, spade, hooivork, zeis, sikkel, \
            *draad, vishaak*, haak, *haak, punaise*, nietmachine*, *maaier, spies, spiesen, passer, blikopener*, kurkentrekker*, scheer*, \
            stekker, stekkers, *stekker, *kabel, *kabels, snoer, *snoer, batterij*, accu*, *accu, oplader*, gloeilamp*, lampje kapot, stekkerdoos, stekkerdozen, verlengsnoer*, elektrische*, \
            broodrooster*, *ijzer, waterkoker*, fornuis*, kookplaat*, oven, *oven, magnetron*, blender*, mixer*, frituurpan*, ventilator*, fohn*, haardroger*, kachel*, *kachel, radiator*, verwarming*, kaars, kaarsen, *kaars, *kaarsen, \
            glas, *glas, glazen, *glazen, fles, *fles, flessen, vaas, spiegel, *spiegel, thermometer*, *thermometer, knikker*, munt, *munt, munten, kraal, kralen, *kralen, knoop, *knoop, knopen, magneet*, magneten, *ballon, *ballonnen, ballon*, plastic zak*, plastic tas*, *ladder, ladders, steiger*, badkuip*, bad, ligbad, touwtje
            """,
            "away": """
            scheermes*, *mesje van glas, injectie*, *spuit, spuitje, scalpel*, tablet medicijn, tabletten, *tabletten, medicijn*, geneesmiddel*, pil, pillen, *pil, *pillen, pillen*, hoest*, *siroop tegen hoest, zalf, *zalf, vitamine*, antibiotic*, zetpil*, \
            stopcontact*, elektriciteits*, meterkast*, zekering*, hoogspanning*, stroomkast*, \
            aansteker*, lucifer*, vuur, *vuur, vuurtje, vlam, vlammen, barbecue*, bbq, grill, open haard, haard, *haard, sterretje vuurwerk, vuurwerk*, rotje*, *vuurwerk, vuurpijl*, gas, gasfles*, gasfornuis*, gasbrander*, fakkel*, houtskool, \
            schoonmaakmiddel*, *middel, *middelen, wasmiddel*, vaatwastablet*, *reiniger, reiniger, wasverzachter*, bleek*, chloor*, zuur, benzine*, *benzine, diesel, *verdunner, terpentine*, verf*verdunner, oplosmiddel*, vernis, lak, lijm, *lijm, spuitbus*, *spray, spray, \
            *verdelger, bestrijdingsmiddel*, vergif*, gif, *gif, *remover, parfum*, ontsmett*, antivries, glasscherf*, *scherf, scherven, *scherven, gebroken glas, kapotte fles*, gebroken fles*, splinter*, \
            pistool, *pistool, pistolen, geweer, *geweer, geweren, wapen*, *wapen, revolver*, munitie, kogel, kogels, patroon van geweer, granaat, pijl en boog, kruisboog*, zwaard*, dolk*, katapult*, knoopcel*, sigaret*, tabak, alcohol*, bier, wijn, wodka
            """,
            "road": "weg, *weg, wegen, straat, *straat, kruispunt*, kruising*, snelweg*, spoor, *spoor, spoorweg*, rails, overweg, perron, bouwplaats*, parkeerplaats*, oprit",
            "motor": "auto, autos, auto s, *auto, *wagen, bus, *bus, bussen, trein, *trein, treinen, tram, trams, locomotief, motor, motorfiets*, scooter*, brommer*, elektrische step, graafmachine*, *kraan, hijskraan*, tractor*, maaidorser*, bulldozer*, helikopter*, vliegtuig*",
            "water": "vijver*, *vijver, rivier*, meer, *meer, beek, *beek, zee, oceaan, *bad, zwembad*, waterput*, put, *put, regenton*, waterval*, kanaal, *kanaal, haven, sloot, gracht, strand, ijs, stuwmeer",
            "snack": "noot, *noot, noten, *noten, pinda*, amandel*, druif, druiven, *druiven, snoep*, *snoepje, lolly*, kauwgom*, popcorn, vlees, *vlees, rauw*, energiedrank*, energydrink*, koffie*, cola",
            "plant": """
            paddenstoel*, paddestoel*, *zwam, zwammen, bes, bessen, *bes, *bessen, plant, planten, *plant, bloem, bloemen, *bloem, boom, bomen, *boom, struik*, taxus, lelietje*, vingerhoedskruid, *kruid, klimop, *netel, *netels, cactus*, distel*, mos, varen, varens, roos, rozen, blad, bladeren, *blad, kastanje*, eikel*, oleander*, zaad, zaden, paardebloem*, paardenbloem*
            """,
            "animal": """
            dier, dieren, *dier, hond, honden, puppy, kat, *kat, katten, poes, *kever, *kevers, spin, *spin, spinnen, bij, bijen, *bij, hommel*, mier, mieren, rups, *rups, rupsen, vogel*, *vogel, muis, *muis, muizen, rat, ratten, haas, konijn*, egel*, eekhoorn*, vos, vossen, paard, paarden, pony, koe, koeien, schaap, schapen, geit*, varken*, ree, hert*, kikker*, pad, padden, \
            slak, *slak, slakken, vis, *vis, vissen, hagedis*, schildpad*, eend, eenden, gans, ganzen, zwaan, kip, kippen, haan, duif, duiven, meeuw*, insect*, *wants, vlieg, vliegen, mug, muggen, vlinder*, *vlinder, libel*, krab, krabben, zee egel, salamander*, ezel*, wasbeer, lieveheersbeestje*
            """,
            "beast": "wesp*, *wesp, horzel*, hoornaar*, teek, teken, slang, slangen, *slang, adder*, schorpioen*, kwal, kwallen, wild zwijn, wilde zwijnen, zwijn, zwijnen, beer, beren, ijsbeer, wolf, wolven, leeuw*, tijger*, krokodil*, haai, haaien, vleermuis*, stier, stieren, processierups*",
            "harmless": """
            computermuis*, brandweer*, brievenbus*, teddybeer*, knuffelbeer*, vergrootglas*, regenboog*, windmolen*, waterpistool*, lijmpistool*, tuinslang*, spiegelei*, bloempot*, zeester*, bril, brillenglas*, winkelwagen*, kinderwagen*, sneeuwpop*, bladzijde*, badjas, badhanddoek*, badeend*, kapstok*, klokkenspel, broodtrommel*, scheerlijn
            """,
            "toy": "speelgoed*, *speelgoed, knuffel*, *knuffel, pluche*, houten *, model, model*, hobbelpaard*, playmobil*",
            "general": """
            dier, vogel, vis, hond, kat, kever, insect, spin, vlinder, mier, slak, kikker, paard, boom, bloem, plant, struik, blad, paddenstoel, bes, gras, fruit, vrucht, groente, eten, noot, auto, voertuig, vrachtwagen, schip, boot, vliegtuig, trein, huis, gebouw, toren, steen, rots, wolk, lucht, water, speelgoed, bal, pop, figuur, \
            klok, horloge, stoel, lamp, gereedschap, apparaat, machine, meubel, kleding, schoen, boek, afbeelding, fles, instrument, ding, voorwerp
            """
        ],
        "pl": [
            "help": """
            noz, noze, noza, nozyk*, scyzoryk*, nozyczki, nozyce, sekator*, pila, pily, pilka do metalu, pilarka*, siekier*, topor*, igla, igly, szpilka, szpilki, agrafk*, druty*, gwozdz, gwozdzie, srub*, wkret*, srubokret*, mlotek, mlotki, wiertark*, wiertlo, narzedzi*, obcegi, szczypce, kombinerki, dluto, pilnik, szpadel, lopata metalowa, widly, kosa, sierp, \
            drut, drut *, haczyk*, hak, haki, pinezk*, zszywacz*, kosiark*, szpikul*, cyrkiel, otwieracz*, korkociag, golark*, maszynk* do golenia, \
            wtyczk*, kabel, kable, przewod*, bateri*, akumulator*, ladowark*, zarowk*, listw* zasilajac*, przedluzacz*, elektryczn*, *elektryczna, \
            toster*, opiekacz*, zelazk*, czajnik*, kuchenk*, plyta grzewcza, piekarnik*, piec, mikrofalowk*, mikser*, blender*, frytkownic*, wentylator*, suszark*, grzejnik*, kaloryfer*, swiec*, \
            szklo, szklank*, szklan*, butelk*, wazon*, lustr*, lusterk*, termometr*, kulka, kulki, monet*, koralik*, guzik*, magnes*, balon, balony, balonik*, torba plastikowa, torebka plastikowa, reklamowk*, worek foliowy, \
            drabin*, rusztowani*, wanna, wanny, sznurek
            """,
            "away": """
            zyletk*, ostrze, ostrza, strzykawk*, zastrzyk*, skalpel*, tabletk*, lek, leki, lekarstw*, lekow, pudelko na leki, pigulk*, kapsulk*, syrop* na kaszel, syrop, masc, masci, witamin*, antybiotyk*, czopek, \
            gniazdko*, gniazdk*, gniazdo elektryczne, slup wysokiego napiecia, wysokie napiecie, bezpiecznik*, skrzynka z bezpiecznikami, linia energetyczna, \
            zapalniczk*, zapalk*, ogien, ognia, ognisk*, plomien, plomienie, grill, grilla, kominek, kominka, zimne ognie, petard*, fajerwerk*, raca, race, gaz, gazow*, pochodni*, wegiel drzewny, \
            srodek czystosci, srodki czystosci, srodek *, srodki *, proszek do prania, plyn do *, detergent*, tabletka do zmywarki, wybielacz*, chlor, kwas, benzyn*, z benzyna, ropa, rozpuszczalnik*, rozcienczalnik*, terpentyn*, lakier*, klej, kleje, aerozol*, spray, sprej*, \
            *bojczy, *bojcze, pestycyd*, trutk*, trucizn*, zmywacz*, perfum*, odkazaj*, odlamek*, odlamk*, rozbit*, stluczon*, potluczon*, drzazg*, \
            pistolet*, karabin*, strzelb*, bron, broni, rewolwer*, amunicj*, naboj*, granat reczny, luk i strzal*, kusza, miecz*, sztylet*, proca, proce, bateria guzikowa, baterie guzikowe, papieros*, tyton, alkohol*, piwo, wino, wodka
            """,
            "road": "ulic*, droga, drogi, szos*, skrzyzowan*, autostrad*, tory, torow, tor kolejowy, tory *, przejazd kolejowy, peron*, plac budowy, budowa, parking*",
            "motor": "samochod*, auto, auta, autobus*, ciezarowk*, furgonetk*, pociag*, tramwaj*, lokomotyw*, motocykl*, motor, motory, skuter*, motorower*, hulajnoga elektryczna, kopark*, traktor*, ciagnik*, kombajn*, dzwig*, spychacz*, helikopter*, samolot*",
            "water": "staw, stawy, rzek*, jezior*, strumien*, strumyk*, potok*, morz*, ocean*, basen*, studni*, deszczowk*, wodospad*, kanal, port, plaza, lod, lodowisko*, zalew, zapora",
            "snack": "orzech*, orzesz*, migdal*, winogron*, cukierek*, cukierk*, lizak*, guma do zucia, popcorn, mieso, miesa, surow*, napoj energetyczny, napoje energetyczne, energetyk*, kawa, cola",
            "plant": """
            grzyb*, muchomor*, pieczark*, jagod*, malin*, jezyn*, jarzebin*, roslin*, kwiat*, drzew*o, drzewa, drzewko, krzew*, krzak*, cis, cisy, konwali*, naparstnic*, bluszcz*, pokrzyw*, kaktus*, oset, osty, ziol*, mech, paproc*, roza, roze, lisc, liscie, kasztan*, zoladz, zoledzie, oleander*, dmuchawiec*, mniszek*, nasion*
            """,
            "animal": """
            zwierz*, pies, psy, piesek*, szczeni*, kot, koty, kotek*, chrzaszcz*, zuk, zuki, pajak*, pszczol*, trzmiel*, mrowk*, gasienic*, ptak*, ptaszek*, mysz*, szczur*, zajac*, krolik*, jez, jeze, wiewiork*, lis, lisy, kon, konie, kucyk*, krow*, owc*, koza, kozy, swini*, sarn*, jelen*, zaba, zaby, ropuch*, slimak*, ryba, ryby, rybk*, jaszczurk*, zolw*, kaczk*, ges, gesi, \
            labedz*, kura, kury, kurczak*, kogut*, golab, golebie, mewa, mewy, owad*, pluskwiak*, mucha, muchy, komar*, motyl*, cma, wazk*, krab*, jezowiec, traszk*, osiol*, szop, biedronk*
            """,
            "beast": "osa, osy, os, szerszen*, kleszcz*, waz, weze, zmij*, skorpion*, meduz*, dzik, dziki, niedzwiedz*, wilk, wilki, lew, lwy, tygrys*, krokodyl*, rekin*, nietoperz*, byk, byki, *korowodka",
            "harmless": """
            lod na patyku, lody na patyku, dziki owoc, dzikie owoce, \
            mysz komputerowa, myszka komputerowa, straz pozarna, woz strazacki, mis pluszowy, tecza, pilka, pilka nozna, pilki, tablet graficzny, pistolet na wode, rzekotk*, *z obrazkami, kon na biegunach, jazda konna, latarnia morska, szklo powiekszajace, kosc, koszyk*, wiatrak*, doniczk*, gwiazda morska, balwan*, okulary, zegar*, kubek*, plastikowy kubek, ser, kosiarka zabawka
            """,
            "toy": "zabawk*, pluszow*, pluszak*, maskotk*, drewnian*, model, model *, playmobil*",
            "general": """
            zwierze, ptak, ryba, pies, kot, chrzaszcz, zuk, owad, pajak, motyl, mrowka, slimak, zaba, kon, drzewo, kwiat, roslina, krzew, krzak, lisc, grzyb, jagoda, trawa, owoc, warzywo, jedzenie, orzech, samochod, auto, pojazd, ciezarowka, statek, lodka, samolot, pociag, dom, budynek, wieza, kamien, skala, chmura, niebo, woda, \
            zabawka, pilka, lalka, figurka, zegar, zegarek, krzeslo, lampa, narzedzie, urzadzenie, maszyna, mebel, ubranie, but, ksiazka, obrazek, butelka, instrument, rzecz, przedmiot
            """
        ]
    ]
}

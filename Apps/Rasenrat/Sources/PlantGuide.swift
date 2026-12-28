import Foundation

/// Eigenes Wissen der App zu häufigen Rasenpflanzen: woran man sie erkennt, was sie über den Boden sagt, was hilft.
/// Die Texte stehen fest in `Localizable.strings` („plant.<id>…“) und sind fachlich noch gegenzulesen. Über Gift sagen sie nichts;
/// dafür gibt es `PlantSafety`.
struct PlantGuide: Equatable {
    let id: String
    /// Anfang des botanischen Namens, klein. Nur die Gattung, wo der Text für alle ihre Arten im Rasen passt.
    let latin: [String]
    /// Art des eigenen Rats.
    var method: WeedMethod = .byHand
    /// Allgemeine Maßnahmen, die der eigene Rat schon nennt.
    var covers: Set<Measure> = []

    var name: String { T("plant.\(id)") }
    var look: String { T("plant.\(id).look") }
    var soil: String { T("plant.\(id).soil") }
    var help: String { T("plant.\(id).help") }

    static let all: [PlantGuide] = [
        PlantGuide(id: "clover", latin: ["trifolium repens"], covers: [.overseed]),
        PlantGuide(id: "red_clover", latin: ["trifolium pratense"], covers: [.cutRegrowth]),
        PlantGuide(id: "black_medic", latin: ["medicago lupulina"]),
        PlantGuide(id: "dandelion", latin: ["taraxacum"]),
        PlantGuide(id: "daisy", latin: ["bellis"], covers: [.mowHigher]),
        PlantGuide(id: "broad_plantain", latin: ["plantago major"], covers: [.aerate]),
        PlantGuide(id: "ribwort", latin: ["plantago lanceolata"], covers: [.feed]),
        PlantGuide(id: "chickweed", latin: ["stellaria media"], covers: [.overseed]),
        PlantGuide(id: "mouse_ear", latin: ["cerastium"], covers: [.overseed]),
        PlantGuide(id: "speedwell", latin: ["veronica"]),
        PlantGuide(id: "selfheal", latin: ["prunella"], covers: [.overseed]),
        PlantGuide(id: "bugle", latin: ["ajuga"], covers: [.overseed]),
        PlantGuide(id: "yarrow", latin: ["achillea"], covers: [.waterDeep]),
        PlantGuide(id: "ground_ivy", latin: ["glechoma"]),
        PlantGuide(id: "buttercup", latin: ["ranunculus repens"], covers: [.aerate]),
        PlantGuide(id: "celandine", latin: ["ficaria", "ranunculus ficaria"]),
        PlantGuide(id: "ragwort", latin: ["jacobaea vulgaris", "senecio jacobaea"]),
        PlantGuide(id: "horsetail", latin: ["equisetum"], covers: [.aerate]),
        PlantGuide(id: "st_johns_wort", latin: ["hypericum"]),
        PlantGuide(id: "crabgrass", latin: ["digitaria"], covers: [.overseed]),
        PlantGuide(id: "annual_meadow", latin: ["poa annua"], method: .care, covers: [.waterDeep]),
        PlantGuide(id: "couch", latin: ["elymus repens", "elytrigia repens", "agropyron repens"]),
        PlantGuide(id: "foxtail", latin: ["setaria"], method: .care),
        PlantGuide(id: "thistle", latin: ["cirsium", "carduus"]),
        PlantGuide(id: "sorrel", latin: ["rumex acetosella"], covers: [.soilTest]),
        PlantGuide(id: "dock", latin: ["rumex obtusifolius", "rumex crispus"], covers: [.feed]),
        PlantGuide(id: "nettle", latin: ["urtica"], covers: [.feed]),
        PlantGuide(id: "bindweed", latin: ["convolvulus arvensis"]),
        PlantGuide(id: "shepherds_purse", latin: ["capsella"], method: .care),
        PlantGuide(id: "bittercress", latin: ["cardamine hirsuta"]),
        PlantGuide(id: "catsear", latin: ["hypochaeris", "hypochoeris"]),
        PlantGuide(id: "hawkweed", latin: ["hieracium pilosella", "pilosella"], covers: [.feed]),
        PlantGuide(id: "hawksbit", latin: ["scorzoneroides autumnalis", "leontodon autumnalis"], covers: [.aerate]),
        PlantGuide(id: "cinquefoil", latin: ["potentilla reptans"]),
        PlantGuide(id: "oxalis", latin: ["oxalis corniculata", "oxalis stricta", "oxalis dillenii"]),
        PlantGuide(id: "knotgrass", latin: ["polygonum aviculare"], method: .care, covers: [.aerate, .overseed]),
        PlantGuide(id: "birdsfoot", latin: ["lotus corniculatus"]),
        PlantGuide(id: "dead_nettle", latin: ["lamium"]),
        PlantGuide(id: "pearlwort", latin: ["sagina"], covers: [.aerate, .mowHigher]),
        PlantGuide(id: "violet", latin: ["viola"], covers: [.overseed]),
        PlantGuide(id: "wild_carrot", latin: ["daucus"]),
        PlantGuide(id: "spurge", latin: ["euphorbia"]),
        PlantGuide(id: "cranesbill", latin: ["geranium"], covers: [.overseed]),
        PlantGuide(id: "ground_elder", latin: ["aegopodium"])
    ]

    /// Eigene Namen in der Sprache der App, einmal gelesen.
    private static let names = Dictionary(all.map { (PlantWords.plain($0.name), $0) }, uniquingKeysWith: { first, _ in first })

    /// Der botanische Name entscheidet. Fehlt er, muss der Name genau stimmen; widersprechen sich beide, gilt keiner.
    static func find(name: String, botanical: String) -> PlantGuide? {
        let latin = PlantWords.plain(botanical), plain = PlantWords.plain(name)
        let byLatin = all.first { guide in guide.latin.contains { latin.hasPrefix(" \($0) ") } }
        let byName = names[plain]
        if latin.trimmingCharacters(in: .whitespaces).isEmpty { return byName }
        guard let byLatin, byName == nil || byName == byLatin else { return nil }
        return byLatin
    }
}

/// Was eine Pflanze über den Boden sagt. Die KI wählt nur die Kennung, der Satz steht fest in der App („sign.<Kennung>“).
enum PlantSign: String, CaseIterable {
    case nitrogenPoor = "nitrogen_poor", nutrientRich = "nutrient_rich", compacted, moist, dry, acid, mownShort = "mown_short", thin, shady

    var text: String { T("sign.\(rawValue)") }
}

/// Was gegen eine Pflanze hilft. Die KI wählt nur die Kennung, der Satz steht fest in der App („measure.<Kennung>“).
enum Measure: String, CaseIterable {
    case overseed, feed, soilTest = "soil_test"
    case digOut = "dig_out", rakeOut = "rake_out", cutRegrowth = "cut_regrowth", beforeSeed = "before_seed"
    case mowHigher = "mow_higher", waterDeep = "water_deep", aerate

    var text: String { T("measure.\(rawValue)") }

    var method: WeedMethod {
        switch self {
        case .overseed, .feed, .soilTest: return .natural
        case .digOut, .rakeOut, .cutRegrowth, .beforeSeed: return .byHand
        case .mowHigher, .waterDeep, .aerate: return .care
        }
    }

    /// Antworten ohne Kennungen nennen nur den Weg.
    static func standard(_ method: WeedMethod) -> Measure {
        switch method {
        case .natural: return .overseed
        case .byHand: return .digOut
        case .care: return .mowHigher
        }
    }
}

/// Was im Foto für eine Ursache spricht, als Kennung („seen.<Kennung>“).
enum Evidence: String, CaseIterable {
    case onlyInShade = "only_in_shade", openSoil = "open_soil", mossCushions = "moss_cushions", roundSpots = "round_spots", paleOverall = "pale_overall"
    case strawColoured = "straw_coloured", wornPath = "worn_path", cutShort = "cut_short", feltLayer = "felt_layer", weedsBetween = "weeds_between"

    var text: String { T("seen.\(rawValue)") }
}

/// Ein Schritt gegen ein Unkraut, immer mit festem Text der App.
struct WeedStep: Equatable {
    let text: String
    let method: WeedMethod
}

extension Weed {
    var guide: PlantGuide? { warning == .fungus ? nil : PlantGuide.find(name: name, botanical: botanical) }

    /// Woran man sie erkennt; nur bei Pflanzen, die die App kennt.
    var look: String? { guide?.look }

    /// Was sie über den Boden sagt.
    var soil: [String] {
        if warning == .fungus { return [] }
        if let guide { return [guide.soil] }
        return Array((signs ?? []).compactMap(PlantSign.init(rawValue:)).prefix(2).map(\.text))
    }

    /// Der eigene Rat zu dieser Pflanze, sonst der erste Schritt. Steht in der Liste.
    var lead: WeedStep? { guide.map { WeedStep(text: $0.help, method: $0.method) } ?? steps.first }

    /// Höchstens vier Schritte: biologisch, von Hand, Pflege.
    var steps: [WeedStep] {
        if warning == .fungus { return [WeedStep(text: T("measure.remove_fungus"), method: .byHand)] }
        var seen = Set<Measure>()
        var chosen = (measures ?? []).compactMap(Measure.init(rawValue:)).filter { seen.insert($0).inserted }
        var own: [WeedStep] = []
        if let guide {
            own = [WeedStep(text: guide.help, method: guide.method)]
            // Das Entfernen beschreibt der eigene Rat genauer.
            chosen = chosen.filter { $0.method != .byHand && !guide.covers.contains($0) }
            if chosen.isEmpty { chosen = [Measure.overseed, .mowHigher].filter { !guide.covers.contains($0) } }
        } else if chosen.isEmpty {
            chosen = [.overseed, .digOut, .mowHigher]
        }
        return WeedMethod.ordered(own + chosen.prefix(4 - own.count).map { WeedStep(text: $0.text, method: $0.method) })
    }
}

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
    /// Was bei dieser Pflanze nach dem eigenen Rat noch hilft.
    var also: [Measure] = []
    /// Eine Quelle nennt Schäden bei Menschen oder Tieren, oder sie ist leicht mit einer giftigen zu verwechseln: mindestens „kann giftig sein“.
    /// Ohne diese Angabe sagt die App, dass sie es nicht weiß, nie dass die Pflanze ungiftig ist. Eine Quelle je Pflanze: APP.md.
    var mayHarm = false

    var name: String { T("plant.\(id)") }
    var look: String { T("plant.\(id).look") }
    var soil: String { T("plant.\(id).soil") }
    var help: String { T("plant.\(id).help") }

    static let all: [PlantGuide] = [
        PlantGuide(id: "clover", latin: ["trifolium repens"], covers: [.overseed], also: [.feed], mayHarm: true),
        PlantGuide(id: "red_clover", latin: ["trifolium pratense"], covers: [.cutRegrowth], also: [.overseed], mayHarm: true),
        PlantGuide(id: "black_medic", latin: ["medicago lupulina"], also: [.waterDeep], mayHarm: true),
        PlantGuide(id: "dandelion", latin: ["taraxacum"], also: [.overseed]),
        PlantGuide(id: "daisy", latin: ["bellis"], covers: [.mowHigher], also: [.aerate], mayHarm: true),
        PlantGuide(id: "broad_plantain", latin: ["plantago major"], covers: [.aerate], also: [.overseed]),
        PlantGuide(id: "ribwort", latin: ["plantago lanceolata"], covers: [.feed], also: [.waterDeep]),
        PlantGuide(id: "chickweed", latin: ["stellaria media"], covers: [.overseed], also: [.mowHigher], mayHarm: true),
        PlantGuide(id: "mouse_ear", latin: ["cerastium"], covers: [.overseed], also: [.feed, .mowHigher]),
        PlantGuide(id: "speedwell", latin: ["veronica"], also: [.overseed, .mowHigher]),
        PlantGuide(id: "selfheal", latin: ["prunella"], covers: [.overseed], also: [.aerate]),
        PlantGuide(id: "bugle", latin: ["ajuga"], covers: [.overseed], also: [.mowHigher], mayHarm: true),
        PlantGuide(id: "yarrow", latin: ["achillea"], covers: [.waterDeep], also: [.feed], mayHarm: true),
        PlantGuide(id: "ground_ivy", latin: ["glechoma"], also: [.overseed], mayHarm: true),
        PlantGuide(id: "buttercup", latin: ["ranunculus repens"], covers: [.aerate], also: [.soilTest], mayHarm: true),
        PlantGuide(id: "celandine", latin: ["ficaria", "ranunculus ficaria"], also: [.aerate, .overseed], mayHarm: true),
        PlantGuide(id: "ragwort", latin: ["jacobaea vulgaris", "senecio jacobaea"], also: [.overseed], mayHarm: true),
        PlantGuide(id: "horsetail", latin: ["equisetum"], covers: [.aerate], also: [.soilTest], mayHarm: true),
        PlantGuide(id: "st_johns_wort", latin: ["hypericum"], also: [.feed], mayHarm: true),
        PlantGuide(id: "crabgrass", latin: ["digitaria"], covers: [.overseed], also: [.waterDeep, .mowHigher], mayHarm: true),
        PlantGuide(id: "annual_meadow", latin: ["poa annua"], method: .care, covers: [.waterDeep], also: [.aerate, .overseed]),
        PlantGuide(id: "couch", latin: ["elymus repens", "elytrigia repens", "agropyron repens"], also: [.overseed], mayHarm: true),
        PlantGuide(id: "foxtail", latin: ["setaria"], method: .care, also: [.overseed, .mowHigher], mayHarm: true),
        PlantGuide(id: "thistle", latin: ["cirsium", "carduus"], also: [.aerate, .overseed], mayHarm: true),
        PlantGuide(id: "sorrel", latin: ["rumex acetosella"], covers: [.soilTest], also: [.overseed, .feed], mayHarm: true),
        PlantGuide(id: "dock", latin: ["rumex obtusifolius", "rumex crispus"], covers: [.feed], also: [.aerate], mayHarm: true),
        PlantGuide(id: "nettle", latin: ["urtica"], covers: [.feed], also: [.overseed], mayHarm: true),
        PlantGuide(id: "bindweed", latin: ["convolvulus arvensis"], also: [.overseed], mayHarm: true),
        PlantGuide(id: "shepherds_purse", latin: ["capsella"], method: .care, also: [.overseed], mayHarm: true),
        PlantGuide(id: "bittercress", latin: ["cardamine hirsuta"], also: [.overseed]),
        PlantGuide(id: "catsear", latin: ["hypochaeris", "hypochoeris"], also: [.feed], mayHarm: true),
        PlantGuide(id: "hawkweed", latin: ["hieracium pilosella", "pilosella"], covers: [.feed], also: [.soilTest]),
        PlantGuide(id: "hawksbit", latin: ["scorzoneroides autumnalis", "leontodon autumnalis"], covers: [.aerate], also: [.overseed], mayHarm: true),
        PlantGuide(id: "cinquefoil", latin: ["potentilla reptans"], also: [.aerate, .overseed]),
        PlantGuide(id: "oxalis", latin: ["oxalis corniculata", "oxalis stricta", "oxalis dillenii"], also: [.overseed, .waterDeep], mayHarm: true),
        PlantGuide(id: "knotgrass", latin: ["polygonum aviculare"], method: .care, covers: [.aerate, .overseed], also: [.mowHigher], mayHarm: true),
        PlantGuide(id: "birdsfoot", latin: ["lotus corniculatus"], also: [.feed, .waterDeep], mayHarm: true),
        PlantGuide(id: "dead_nettle", latin: ["lamium"], also: [.overseed], mayHarm: true),
        PlantGuide(id: "pearlwort", latin: ["sagina"], covers: [.aerate, .mowHigher], also: [.overseed]),
        PlantGuide(id: "violet", latin: ["viola"], covers: [.overseed], also: [.mowHigher], mayHarm: true),
        PlantGuide(id: "wild_carrot", latin: ["daucus"], also: [.overseed, .mowHigher], mayHarm: true),
        PlantGuide(id: "spurge", latin: ["euphorbia"], also: [.overseed], mayHarm: true),
        PlantGuide(id: "cranesbill", latin: ["geranium"], covers: [.overseed], also: [.mowHigher]),
        PlantGuide(id: "ground_elder", latin: ["aegopodium"], also: [.overseed], mayHarm: true)
    ]

    /// Eigene Namen in der Sprache der App, einmal gelesen.
    private static let names = Dictionary(all.map { (PlantWords.plain($0.name), $0) }, uniquingKeysWith: { first, _ in first })

    /// Gattungen, von denen mindestens eine Art im Rasen Schaden anrichten kann; gilt vorsichtig auch für andere Arten.
    private static let riskyGenera = Set(all.filter(\.mayHarm).flatMap(\.latin).compactMap { $0.split(separator: " ").first.map { " \($0) " } })
    private static let riskyNames = Dictionary(uniqueKeysWithValues: all.filter(\.mayHarm).map { ($0.id, PlantWords.plain($0.name).trimmingCharacters(in: .whitespaces)) }).values.sorted()

    /// Kann sie nach dem Wissen der App schaden? Botanischer Name oder Name genügt, auch wenn sich beide widersprechen („Gemeine Schafgarbe“).
    static func mayHarm(name: String, botanical: String) -> Bool {
        let latin = PlantWords.plain(botanical), plain = PlantWords.plain(name)
        return riskyGenera.contains(where: latin.hasPrefix) || riskyNames.contains(where: plain.contains)
    }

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

    /// Erst entfernen, dann den Boden vorbereiten, dann nachsäen, dann pflegen. Nachsaat vor dem Ausstechen wäre umsonst.
    private static let sequence: [Measure] = [.digOut, .rakeOut, .cutRegrowth, .beforeSeed, .aerate, .soilTest, .overseed, .feed, .waterDeep, .mowHigher]
    static func inOrder(_ measures: [Measure]) -> [Measure] { sequence.filter(measures.contains) }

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

    /// Höchstens vier Schritte. Der eigene Rat steht immer zuerst, danach in der Reihenfolge der Arbeit.
    var steps: [WeedStep] {
        if warning == .fungus { return [WeedStep(text: T("measure.remove_fungus"), method: .byHand)] }
        let named = (measures ?? []).compactMap(Measure.init(rawValue:))
        guard let guide else {
            let chosen = Measure.inOrder(named.isEmpty ? [.digOut, .overseed, .mowHigher] : named)
            return chosen.prefix(4).map { WeedStep(text: $0.text, method: $0.method) }
        }
        // Das Entfernen beschreibt der eigene Rat genauer. Die KI ergänzt nur, was sie am Foto sieht; „nachsäen“ und „höher mähen“ passen immer
        // und stehen deshalb nur da, wo sie zu dieser Pflanze gehören.
        let seen = named.filter { $0.method != .byHand && ![.overseed, .mowHigher].contains($0) && !guide.also.contains($0) && !guide.covers.contains($0) }
        let more = Measure.inOrder(guide.also + seen.prefix(3 - guide.also.count))
        return [WeedStep(text: guide.help, method: guide.method)] + more.map { WeedStep(text: $0.text, method: $0.method) }
    }
}

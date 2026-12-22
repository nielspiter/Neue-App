import Foundation

/// Fahrgestellnummer (VIN, ISO 3779), offline auf dem iPhone entschlüsselt. Nichts davon geht ins Netz.
///
/// Aufbau (17 Zeichen): 1–3 Hersteller (WMI) · 4–8 Fahrzeugbeschreibung · 9 Prüfziffer (Pflicht in Nordamerika,
/// in Europa freiwillig) · 10 Modelljahr · 11 Werk · 12–17 laufende Nummer.
/// Quellen der Regeln: ISO 3779/3780, US-Bundesvorschrift 49 CFR Part 565 (Prüfziffer, Modelljahr-Zeichen).
struct VIN: Equatable, Sendable {
    /// Bereinigt: Großbuchstaben, ohne Leer- und Trennzeichen.
    let text: String

    init(_ raw: String) {
        text = VIN.clean(raw)
    }

    static func clean(_ raw: String) -> String {
        raw.uppercased().filter { $0.isLetter || $0.isNumber }
    }

    /// Diese Buchstaben gibt es in einer Fahrgestellnummer nie (Verwechslung mit 1 und 0).
    static let forbidden: Set<Character> = ["I", "O", "Q"]

    private var chars: [Character] { Array(text) }

    var isComplete: Bool { text.count == 17 }

    /// Zeichen, die nicht vorkommen dürfen (I, O, Q, Sonderzeichen), mit Stelle 1…17.
    var invalidPositions: [Int] {
        chars.enumerated().compactMap { index, ch in
            (VIN.forbidden.contains(ch) || VIN.value(of: ch) == nil) ? index + 1 : nil
        }
    }

    var isWellFormed: Bool { isComplete && invalidPositions.isEmpty }

    func char(_ position: Int) -> Character? {
        let c = chars
        guard position >= 1, position <= c.count else { return nil }
        return c[position - 1]
    }

    /// Hersteller-Kennung (Stellen 1–3).
    var wmi: String { String(text.prefix(3)) }

    /// Nordamerika (Stelle 1: 1–5): Prüfziffer Pflicht, Modelljahr-Zeichen immer gesetzt.
    var isNorthAmerican: Bool {
        guard let first = char(1) else { return false }
        return "12345".contains(first)
    }

    // MARK: Prüfziffer (Stelle 9)

    /// Wert eines Zeichens für die Prüfziffer (Buchstaben nach Tabelle, Ziffern wie sie sind).
    static func value(of ch: Character) -> Int? {
        if let digit = ch.wholeNumberValue, ch.isASCII { return digit }
        let table: [Character: Int] = [
            "A": 1, "B": 2, "C": 3, "D": 4, "E": 5, "F": 6, "G": 7, "H": 8,
            "J": 1, "K": 2, "L": 3, "M": 4, "N": 5, "P": 7, "R": 9,
            "S": 2, "T": 3, "U": 4, "V": 5, "W": 6, "X": 7, "Y": 8, "Z": 9,
        ]
        return table[ch]
    }

    /// Gewichte je Stelle; Stelle 9 (die Prüfziffer selbst) zählt nicht.
    static let weights = [8, 7, 6, 5, 4, 3, 2, 10, 0, 9, 8, 7, 6, 5, 4, 3, 2]

    /// Errechnete Prüfziffer („0“…„9“ oder „X“). `nil`, wenn die Nummer unvollständig ist oder ungültige Zeichen hat.
    var expectedCheckDigit: Character? {
        guard isWellFormed else { return nil }
        var sum = 0
        for (index, ch) in chars.enumerated() {
            guard let v = VIN.value(of: ch) else { return nil }
            sum += v * VIN.weights[index]
        }
        let rest = sum % 11
        return rest == 10 ? "X" : Character(String(rest))
    }

    enum CheckResult: Equatable, Sendable {
        /// Prüfziffer stimmt.
        case valid
        /// Prüfziffer stimmt nicht; in Nordamerika ein klarer Fehler (Tippfehler oder falsche Nummer).
        case invalid(expected: Character)
        /// Außerhalb Nordamerikas ist die Prüfziffer freiwillig: keine Aussage (z. B. „Z“ bei VW in Europa).
        case notUsed
        /// Nummer unvollständig oder mit ungültigen Zeichen.
        case incomplete
    }

    var checkResult: CheckResult {
        guard let expected = expectedCheckDigit, let actual = char(9) else { return .incomplete }
        if actual == expected { return .valid }
        return isNorthAmerican ? .invalid(expected: expected) : .notUsed
    }

    // MARK: Modelljahr (Stelle 10)

    /// Reihenfolge der Jahreszeichen ab 1980 (ohne I, O, Q, U, Z und 0), Zyklus 30 Jahre.
    static let yearCodes: [Character] = Array("ABCDEFGHJKLMNPRSTVWXY123456789")

    /// Mögliche Modelljahre aus Stelle 10, das ältere zuerst; leer, wenn die Stelle nichts Belegtes aussagt.
    /// Jedes Zeichen steht für zwei Jahre (S = 1995 oder 2025). Es entscheidet, in dieser Reihenfolge: in Nordamerika
    /// Stelle 7 (Ziffer = bis 2009, Buchstabe = ab 2010), sonst die Erstzulassung (das nähere Jahr), sonst das erkannte
    /// Modell (alle Modelle der Tabelle kamen nach 2000). Hilft nichts davon, bleiben beide Jahre stehen.
    /// Außerhalb Nordamerikas nur bei Marken, die das Zeichen belegt setzen (`Manufacturer.usesYearCode`).
    func modelYears(referenceYear: Int, registrationYear: Int? = nil) -> [Int] {
        guard isWellFormed, let code = char(10), let index = VIN.yearCodes.firstIndex(of: code) else { return [] }
        let older = 1980 + index
        let newer = older + 30
        if isNorthAmerican, let seventh = char(7) {
            return [seventh.isNumber ? older : newer]
        }
        guard manufacturer?.usesYearCode == true else { return [] }
        guard newer <= referenceYear + 1 else { return [older] }
        if let registrationYear {
            return [abs(registrationYear - older) < abs(registrationYear - newer) ? older : newer]
        }
        return model == nil ? [older, newer] : [newer]
    }

    /// Das Modelljahr, wenn es eindeutig ist.
    func modelYear(referenceYear: Int, registrationYear: Int? = nil) -> Int? {
        let years = modelYears(referenceYear: referenceYear, registrationYear: registrationYear)
        return years.count == 1 ? years[0] : nil
    }

    /// „2016“ oder „1995 oder 2025“; `nil` ohne Aussage.
    func modelYearText(referenceYear: Int, registrationYear: Int? = nil) -> String? {
        let years = modelYears(referenceYear: referenceYear, registrationYear: registrationYear)
        guard let first = years.first else { return nil }
        return years.count > 1 ? T("vin.year.or", String(first), String(years[1])) : String(first)
    }

    // MARK: Hersteller, Modell, Werk

    var manufacturer: Manufacturer? { Manufacturer.lookup(wmi) }

    /// Modellcode (Stellen 7–8) beim VW-Konzern, z. B. „AU“ = Golf VII.
    var modelCode: String? {
        guard isWellFormed, let m = manufacturer, m.group == .vwGroup else { return nil }
        return String(chars[6...7])
    }

    /// Modell nach der belegten Tabelle; `nil`, wenn der Code dort nicht (oder bei einer anderen Marke) steht.
    var model: VehicleModel? {
        guard let code = modelCode, let brand = manufacturer?.brand, let model = VehicleModel.table[code],
              model.brands.contains(brand) else { return nil }
        return model
    }

    var modelName: String? { model?.name }

    /// Vorschlag für den Namen eines neuen Autos („Volkswagen Golf VII“). Steht der Code für mehrere Modelle, nur die Marke.
    var suggestedName: String? {
        guard let brand = manufacturer?.brand else { return nil }
        guard let model, !model.isAmbiguous else { return brand }
        return brand + " " + model.name
    }

    /// Wahrscheinlich dieselbe Nummer mit Tippfehler: gleich lang und höchstens zwei Stellen anders, oder die alte war unvollständig.
    func isLikelyCorrection(of old: VIN) -> Bool {
        guard old.isWellFormed else { return true }
        guard old.text.count == text.count else { return false }
        return zip(old.text, text).filter { $0 != $1 }.count <= 2
    }

    /// Werk (Stelle 11). Klartext nur, wo die Zuordnung bekannt ist (VW, Audi); sonst nur das Zeichen.
    var plantCode: Character? { isWellFormed ? char(11) : nil }

    var plantName: String? {
        guard let code = plantCode, let m = manufacturer else { return nil }
        return VIN.plants[m.wmiBrand]?[code]
    }

    /// Laufende Nummer (Stellen 12–17).
    var serial: String { isWellFormed ? String(text.suffix(6)) : "" }

    /// Werke je Marke (Stelle 11), nur bekannte Zuordnungen.
    static let plants: [String: [Character: String]] = [
        "Volkswagen": ["W": "Wolfsburg", "E": "Emden", "H": "Hannover", "P": "Zwickau"],
        "Audi": ["A": "Ingolstadt", "N": "Neckarsulm", "1": "Győr"],
    ]
}

/// Modell hinter einem Code (Stellen 7–8) des VW-Konzerns. Nur öffentlich belegte Codes (Quellen je Zeile in `ZAHLEN.md`);
/// ein Code ohne Beleg fehlt hier und führt zu „nicht abgleichbar“, nie zu einem Verdacht.
struct VehicleModel: Equatable, Sendable {
    /// Anzeige („Golf VII“). Teilen sich mehrere Modelle den Code, stehen alle da („Leon III, Ateca“).
    let name: String
    let brands: [String]
    /// Modellnamen, die zu diesem Code passen (klein, ohne Zeichen). Die Namen der ganzen Tabelle sind zugleich die
    /// einzigen, die einem anderen Code widersprechen können.
    let names: [String]
    /// Passen auch, sind aber zu mehrdeutig für einen Widerspruch („CC“ steht auch für den Hubraum).
    var alsoFits: [String] = []

    var isAmbiguous: Bool { name.contains(",") }

    private static func vw(_ name: String, _ names: String..., also: [String] = []) -> VehicleModel {
        VehicleModel(name: name, brands: ["Volkswagen"], names: names, alsoFits: also)
    }

    private static func audi(_ name: String, _ names: String...) -> VehicleModel {
        VehicleModel(name: name, brands: ["Audi"], names: names)
    }

    private static func seat(_ name: String, _ names: String...) -> VehicleModel {
        VehicleModel(name: name, brands: ["SEAT"], names: names)
    }

    private static func skoda(_ name: String, _ names: String...) -> VehicleModel {
        VehicleModel(name: name, brands: ["Škoda"], names: names)
    }

    static let table: [String: VehicleModel] = [
        "1K": vw("Golf V/VI, Jetta", "golf", "jetta"), "5G": vw("Golf VII", "golf"), "AU": vw("Golf VII", "golf"),
        "CD": vw("Golf VIII", "golf"), "BU": vw("Jetta VII", "jetta"), "6R": vw("Polo V", "polo"), "AW": vw("Polo VI", "polo"),
        "3C": vw("Passat, CC", "passat", also: ["cc"]), "3G": vw("Passat B8", "passat"),
        "AN": vw("Arteon", "arteon", also: ["cc"]), "3H": vw("Arteon", "arteon", also: ["cc"]),
        "5N": vw("Tiguan", "tiguan"), "AD": vw("Tiguan II", "tiguan"), "BW": vw("Tiguan II", "tiguan"), "AX": vw("Tiguan II", "tiguan"),
        "1T": vw("Touran", "touran"), "A1": vw("T-Roc", "troc"), "C1": vw("T-Cross", "tcross"),
        "E2": vw("ID.4", "id4", also: ["id5"]), "E8": vw("ID.4", "id4", also: ["id5"]),
        "2K": vw("Caddy", "caddy"),
        "7N": VehicleModel(name: "Sharan, Alhambra", brands: ["Volkswagen", "SEAT"], names: ["sharan", "alhambra"]),
        "8V": audi("A3 (8V)", "a3", "s3", "rs3"), "GA": audi("Q2", "q2", "sq2"), "8U": audi("Q3", "q3", "rsq3"),
        "F3": audi("Q3 II", "q3", "rsq3"), "8R": audi("Q5", "q5", "sq5"),
        "5F": seat("Leon III, Ateca", "leon", "ateca"), "KL": seat("Leon IV", "leon"), "K1": seat("Born", "born"),
        "NE": skoda("Octavia III", "octavia"), "NX": skoda("Octavia IV", "octavia"), "PJ": skoda("Fabia IV", "fabia"),
        "NW": skoda("Scala, Kamiq", "scala", "kamiq"), "NU": skoda("Karoq", "karoq"), "NS": skoda("Kodiaq", "kodiaq"),
        "3V": skoda("Superb III", "superb"), "NP": skoda("Superb III", "superb"),
    ]

    /// Alle Modellnamen der Tabelle.
    static let known = Set(table.values.flatMap(\.names))
}

/// Hersteller nach WMI (Stellen 1–3). Häufigste Marken in Europa und Nordamerika.
struct Manufacturer: Equatable, Sendable {
    enum Group: Sendable { case vwGroup, other }

    /// Marke, wie sie im Inserat steht („Volkswagen“).
    let brand: String
    /// Zusatz („Pkw“, „Nutzfahrzeuge“, „USA“ …), leer wenn keiner.
    let detail: String
    let group: Group
    /// Setzt diese Marke das Modelljahr-Zeichen (Stelle 10) auch in Europa? Nur belegte Fälle (`ZAHLEN.md`); bei allen anderen
    /// steht kein Jahr, denn ein falsches Jahr wäre ein falscher Verdacht.
    var usesYearCode: Bool { group == .vwGroup || ["Opel", "Volvo", "Tesla"].contains(brand) }
    /// Marke für die Werk-Tabelle.
    var wmiBrand: String { brand }

    static func lookup(_ wmi: String) -> Manufacturer? {
        table[wmi.uppercased()]
    }

    private static func m(_ brand: String, _ detail: String = "", vw: Bool = false) -> Manufacturer {
        Manufacturer(brand: brand, detail: detail, group: vw ? .vwGroup : .other)
    }

    /// WMI-Tabelle (Stand 12/2026): jede Kennung gegen eine öffentliche Liste geprüft, siehe `ZAHLEN.md`.
    static let table: [String: Manufacturer] = [
        "WVW": m("Volkswagen", "Pkw", vw: true), "WVG": m("Volkswagen", "SUV", vw: true),
        "1VW": m("Volkswagen", "USA", vw: true), "1V2": m("Volkswagen", "USA", vw: true),
        "3VW": m("Volkswagen", "Mexiko", vw: true), "3VV": m("Volkswagen", "Mexiko", vw: true),
        "WV1": m("Volkswagen", "Nutzfahrzeuge", vw: true),
        "WV2": m("Volkswagen", "Bus", vw: true), "WAU": m("Audi", vw: true), "WUA": m("Audi", "Sport", vw: true),
        "WA1": m("Audi", "SUV", vw: true), "TRU": m("Audi", "Ungarn", vw: true),
        "TMB": m("Škoda", vw: true), "VSS": m("SEAT", vw: true), "WP0": m("Porsche"), "WP1": m("Porsche", "SUV"),
        "WBA": m("BMW"), "WBS": m("BMW", "M"), "WBY": m("BMW", "i"), "WMW": m("MINI"),
        "WDB": m("Mercedes-Benz"), "WDD": m("Mercedes-Benz"), "WDC": m("Mercedes-Benz", "SUV"),
        "W1K": m("Mercedes-Benz"), "W1N": m("Mercedes-Benz", "SUV"), "W1V": m("Mercedes-Benz", "Van"), "WME": m("smart"),
        "W0L": m("Opel"), "W0V": m("Opel"), "WF0": m("Ford", "Deutschland"),
        "VF1": m("Renault"), "VF3": m("Peugeot"), "VF7": m("Citroën"), "VR1": m("DS"), "VR3": m("Peugeot"), "VR7": m("Citroën"),
        "UU1": m("Dacia"), "ZFA": m("Fiat"), "ZAR": m("Alfa Romeo"), "ZFF": m("Ferrari"), "ZHW": m("Lamborghini"),
        "SAL": m("Land Rover"), "SAJ": m("Jaguar"), "YV1": m("Volvo"), "YS3": m("Saab"),
        "KMH": m("Hyundai"), "TMA": m("Hyundai", "Tschechien"), "KNA": m("Kia"), "KNE": m("Kia"), "U5Y": m("Kia", "Slowakei"),
        "JTD": m("Toyota"), "JTN": m("Toyota"), "SB1": m("Toyota", "UK"), "VNK": m("Toyota", "Frankreich"), "NMT": m("Toyota", "Türkei"),
        "JHM": m("Honda"), "JN1": m("Nissan"), "SJN": m("Nissan", "UK"), "JMZ": m("Mazda"), "JSA": m("Suzuki"), "TSM": m("Suzuki", "Ungarn"),
        "JMB": m("Mitsubishi"), "JF1": m("Subaru"),
        "1FA": m("Ford", "USA"), "1FT": m("Ford", "USA"), "1G1": m("Chevrolet", "USA"), "1GC": m("Chevrolet", "USA"),
        "1HG": m("Honda", "USA"), "1N4": m("Nissan", "USA"), "4T1": m("Toyota", "USA"), "2T1": m("Toyota", "Kanada"),
        "5YJ": m("Tesla", "USA"), "7SA": m("Tesla", "USA"), "LRW": m("Tesla", "China"), "XP7": m("Tesla", "Deutschland"),
        "1C4": m("Jeep", "USA"), "1J4": m("Jeep", "USA"),
    ]
}

/// Abgleich der entschlüsselten Fahrgestellnummer mit den Angaben im Inserat.
enum ListingMatch: Equatable, Sendable {
    /// Passt.
    case match
    /// Passt nicht: nachfragen.
    case mismatch
    /// Steht nicht im Inserat (oder nicht in der Nummer): keine Aussage.
    case unknown

    /// Hersteller gegen Inserat. „Passt nicht“ nur, wenn im Inserat eine bekannte andere Marke steht, die auch nicht unter
    /// derselben Kennung verkauft wird. Unbekanntes und Tippfehler: keine Aussage.
    static func make(_ decoded: String?, listing: String) -> ListingMatch {
        guard let decoded, !listing.trimmed.isEmpty else { return .unknown }
        let own = normalize(decoded)
        let found = makes(in: listing)
        if found.contains(own) || !found.isDisjoint(with: sameCode[own] ?? []) { return .match }
        let short = normalize(listing)
        if short.count >= 3, own.hasPrefix(short) { return .match } // „Merc“
        if found.isEmpty || !found.isDisjoint(with: sharedPlants[own] ?? []) { return .unknown }
        return .mismatch
    }

    /// Modell gegen Inserat. „Passt nicht“ nur bei eindeutigem Widerspruch: Der Code ist belegt, im Inserat steht ein anderer
    /// belegter Modellname und keiner, der zum Code passt.
    static func model(_ model: VehicleModel?, listing: String) -> ListingMatch {
        guard let model, !listing.trimmed.isEmpty else { return .unknown }
        let parts = words(listing)
        func contains(_ name: String) -> Bool { parts.contains { mentions(name, in: $0) } }
        if (model.names + model.alsoFits).contains(where: contains) { return .match }
        return VehicleModel.known.contains(where: contains) ? .mismatch : .unknown
    }

    /// Modelljahr gegen Erstzulassung: Das Modelljahr beginnt oft im Vorjahr, und Lagerwagen werden bis zu zwei Jahre später
    /// zugelassen. Beides ist normal und gilt als passend.
    static func year(_ modelYear: Int?, registrationYear: Int?) -> ListingMatch {
        guard let modelYear, let registrationYear else { return .unknown }
        return (-1...2).contains(registrationYear - modelYear) ? .match : .mismatch
    }

    /// Marken, die unter derselben Hersteller-Kennung verkauft werden: gilt als passend.
    private static let sameCode: [String: Set<String>] = [
        "seat": ["cupra"], "citroen": ["ds"], "ds": ["citroen"], "fiat": ["abarth"], "opel": ["vauxhall"], "mini": ["bmw"],
        "hyundai": ["genesis"], "toyota": ["scion"], "nissan": ["infiniti", "datsun"], "jeep": ["chrysler", "dodge"],
    ]

    /// Marken, die Autos füreinander bauen oder früher zusammengehörten: kein Widerspruch, aber auch keine Bestätigung.
    private static let sharedPlants: [String: Set<String>] = {
        let groups: [Set<String>] = [
            ["renault", "dacia", "alpine", "nissan", "mitsubishi", "smart", "mercedesbenz", "opel", "fiat"],
            ["peugeot", "citroen", "ds", "opel", "fiat", "toyota", "mitsubishi", "alfaromeo", "lancia", "jeep", "chrysler", "dodge", "abarth"],
            ["toyota", "lexus", "subaru", "suzuki", "mazda"], ["suzuki", "opel", "fiat", "subaru"], ["ford", "mazda"],
            ["jaguar", "landrover"], ["hyundai", "kia"], ["bmw", "mini", "alpina"],
            ["opel", "chevrolet", "saab"], ["volvo", "polestar"], ["mercedesbenz", "chrysler", "smart"],
        ]
        var result: [String: Set<String>] = [:]
        for group in groups {
            for make in group { result[make, default: []].formUnion(group.subtracting([make])) }
        }
        return result
    }()

    /// Schreibweisen je Marke. Nur diese Marken können widersprechen.
    private static let makeWords: [String: [String]] = [
        "volkswagen": ["volkswagen", "vw"], "mercedesbenz": ["mercedes", "benz", "mb", "amg", "maybach"], "bmw": ["bmw"], "mini": ["mini"],
        "audi": ["audi"], "skoda": ["skoda"], "seat": ["seat"], "cupra": ["cupra"], "porsche": ["porsche"], "opel": ["opel"],
        "vauxhall": ["vauxhall"], "ford": ["ford"], "renault": ["renault"], "dacia": ["dacia"], "alpine": ["alpine"], "peugeot": ["peugeot"],
        "citroen": ["citroen"], "ds": ["ds", "ds3", "ds4", "ds5", "ds7", "ds9"], "fiat": ["fiat"], "abarth": ["abarth"],
        "alfaromeo": ["alfa"], "lancia": ["lancia"], "ferrari": ["ferrari"], "lamborghini": ["lamborghini"], "jeep": ["jeep"],
        "chrysler": ["chrysler"], "dodge": ["dodge"], "landrover": ["landrover", "rangerover"], "jaguar": ["jaguar"], "volvo": ["volvo"],
        "polestar": ["polestar"], "saab": ["saab"], "hyundai": ["hyundai"], "genesis": ["genesis"], "kia": ["kia"], "toyota": ["toyota"],
        "lexus": ["lexus"], "scion": ["scion"], "honda": ["honda"], "nissan": ["nissan"], "infiniti": ["infiniti"], "datsun": ["datsun"],
        "mazda": ["mazda"], "suzuki": ["suzuki"], "mitsubishi": ["mitsubishi"], "subaru": ["subaru"], "chevrolet": ["chevrolet"],
        "tesla": ["tesla"], "smart": ["smart"], "alpina": ["alpina"], "man": ["man"],
    ]

    private static func makes(in listing: String) -> Set<String> {
        let parts = words(listing)
        return Set(makeWords.filter { entry in entry.value.contains { parts.contains($0) } }.keys)
    }

    /// Wörter einer Angabe, dazu je zwei benachbarte zusammen („Land Rover“ → landrover, „RS 3“ → rs3, „T-Roc“ → troc).
    private static func words(_ text: String) -> Set<String> {
        let single = text.split { !$0.isLetter && !$0.isNumber }.map { normalize(String($0)) }.filter { !$0.isEmpty }
        return Set(single + zip(single, single.dropFirst()).map { $0 + $1 })
    }

    /// Steht der Modellname in diesem Wort? Kurze Namen nur am Wortanfang und nicht vor weiteren Ziffern
    /// („a3sportback“ ja, „a35“ nein), lange auch mittendrin („egolf“, „golf7“).
    private static func mentions(_ name: String, in word: String) -> Bool {
        if name.count <= 2, !name.contains(where: \.isNumber) { return word == name }
        guard name.contains(where: \.isNumber) else { return word.contains(name) }
        guard word.hasPrefix(name) else { return false }
        return !(word.dropFirst(name.count).first?.isNumber ?? false)
    }

    private static func normalize(_ text: String) -> String {
        text.lowercased().folding(options: [.diacriticInsensitive], locale: Locale(identifier: "en"))
            .filter { $0.isLetter || $0.isNumber }
    }
}

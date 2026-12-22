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

    /// Modelljahr aus Stelle 10. Zwei mögliche Jahre (z. B. G = 1986 oder 2016): In Nordamerika entscheidet
    /// Stelle 7 (Ziffer = bis 2009, Buchstabe = ab 2010); sonst gilt das jüngste Jahr, das nicht in der Zukunft liegt.
    /// Außerhalb Nordamerikas nur bei Marken, die das Zeichen durchgehend setzen (`Manufacturer.usesYearCode`); bei anderen
    /// bedeutet Stelle 10 etwas anderes, dann gibt es keine Aussage statt eines falschen Jahres.
    /// Mit Erstzulassung gilt von beiden Jahren das nähere (T = 1996 oder 2026).
    func modelYear(referenceYear: Int, registrationYear: Int? = nil) -> Int? {
        guard isWellFormed, let code = char(10), let index = VIN.yearCodes.firstIndex(of: code) else { return nil }
        let older = 1980 + index
        let newer = older + 30
        if isNorthAmerican, let seventh = char(7) {
            return seventh.isNumber ? older : newer
        }
        guard manufacturer?.usesYearCode == true else { return nil }
        guard newer <= referenceYear + 1 else { return older }
        if let registrationYear, abs(registrationYear - older) < abs(registrationYear - newer) { return older }
        return newer
    }

    // MARK: Hersteller, Modell, Werk

    var manufacturer: Manufacturer? { Manufacturer.lookup(wmi) }

    /// Modellcode (Stellen 7–8) beim VW-Konzern in Europa, z. B. „AU“ = Golf VII.
    var modelCode: String? {
        guard isWellFormed, let m = manufacturer, m.group == .vwGroup else { return nil }
        return String(chars[6...7])
    }

    var modelName: String? {
        guard let code = modelCode else { return nil }
        return VIN.vwModels[code]
    }

    /// Werk (Stelle 11). Klartext nur, wo die Zuordnung bekannt ist (VW, Audi); sonst nur das Zeichen.
    var plantCode: Character? { isWellFormed ? char(11) : nil }

    var plantName: String? {
        guard let code = plantCode, let m = manufacturer else { return nil }
        return VIN.plants[m.wmiBrand]?[code]
    }

    /// Laufende Nummer (Stellen 12–17).
    var serial: String { isWellFormed ? String(text.suffix(6)) : "" }

    /// Modellcodes des VW-Konzerns (Stellen 7–8), nur gängige und sichere Zuordnungen.
    static let vwModels: [String: String] = [
        "1K": "Golf V/VI", "AU": "Golf VII", "CD": "Golf VIII", "AW": "Polo VI", "6R": "Polo V",
        "3C": "Passat B6/B7", "3G": "Passat B8", "5N": "Tiguan I", "AD": "Tiguan II", "1T": "Touran I",
        "5E": "Octavia III", "NX": "Octavia IV", "8V": "A3 (8V)", "8K": "A4 (B8)", "8W": "A4 (B9)",
        "5F": "Leon III", "KL": "Leon IV",
    ]

    /// Werke je Marke (Stelle 11), nur bekannte Zuordnungen.
    static let plants: [String: [Character: String]] = [
        "Volkswagen": ["W": "Wolfsburg", "E": "Emden", "H": "Hannover", "P": "Zwickau"],
        "Audi": ["A": "Ingolstadt", "N": "Neckarsulm", "1": "Győr"],
    ]
}

/// Hersteller nach WMI (Stellen 1–3). Häufigste Marken in Europa und Nordamerika.
struct Manufacturer: Equatable, Sendable {
    enum Group: Sendable { case vwGroup, other }

    /// Marke, wie sie im Inserat steht („Volkswagen“).
    let brand: String
    /// Zusatz („Pkw“, „Nutzfahrzeuge“, „USA“ …), leer wenn keiner.
    let detail: String
    let group: Group
    /// Setzt diese Marke das Modelljahr-Zeichen (Stelle 10) auch in Europa durchgehend? Nur sichere Fälle; Mercedes-Benz,
    /// BMW, Ford, Renault, Peugeot, Citroën, Fiat, Toyota und andere nutzen die Stelle in Europa anders oder uneinheitlich.
    var usesYearCode: Bool {
        group == .vwGroup || ["Porsche", "Opel", "Volvo", "Saab", "Jaguar", "Land Rover", "Hyundai", "Kia", "Tesla"].contains(brand)
    }
    /// Marke für die Werk-Tabelle.
    var wmiBrand: String { brand }

    static func lookup(_ wmi: String) -> Manufacturer? {
        table[wmi.uppercased()]
    }

    private static func m(_ brand: String, _ detail: String = "", vw: Bool = false) -> Manufacturer {
        Manufacturer(brand: brand, detail: detail, group: vw ? .vwGroup : .other)
    }

    /// WMI-Tabelle (Stand 12/2026, gängige Kennungen nach SAE/ISO-Zuteilung).
    static let table: [String: Manufacturer] = [
        "WVW": m("Volkswagen", "Pkw", vw: true), "WV1": m("Volkswagen", "Nutzfahrzeuge", vw: true),
        "WV2": m("Volkswagen", "Bus", vw: true), "WAU": m("Audi", vw: true), "WUA": m("Audi", "Sport", vw: true),
        "TMB": m("Škoda", vw: true), "VSS": m("SEAT", vw: true), "WP0": m("Porsche"), "WP1": m("Porsche", "SUV"),
        "WBA": m("BMW"), "WBS": m("BMW", "M"), "WBY": m("BMW", "i"), "WMW": m("MINI"),
        "WDB": m("Mercedes-Benz"), "WDD": m("Mercedes-Benz"), "WDC": m("Mercedes-Benz", "SUV"),
        "W1K": m("Mercedes-Benz"), "W1N": m("Mercedes-Benz", "SUV"), "W1V": m("Mercedes-Benz", "Van"), "WME": m("smart"),
        "W0L": m("Opel"), "W0V": m("Opel"), "WF0": m("Ford", "Deutschland"),
        "VF1": m("Renault"), "VF3": m("Peugeot"), "VF7": m("Citroën"), "VR3": m("Peugeot"), "VR7": m("Citroën"),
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

    /// Hersteller: gleich, wenn eine Angabe die andere enthält („VW“ ↔ „Volkswagen“ über Kurzformen).
    static func make(_ decoded: String?, listing: String) -> ListingMatch {
        let l = normalize(listing)
        guard let decoded, !l.isEmpty else { return .unknown }
        let d = normalize(decoded)
        let aliases: [String: [String]] = [
            "volkswagen": ["vw"], "mercedesbenz": ["mercedes", "mb", "benz"], "skoda": ["škoda"], "citroen": ["citroën"],
            "landrover": ["rangerover"], "alfaromeo": ["alfa"], "mini": ["bmwmini"],
        ]
        let names = [d] + (aliases[d] ?? [])
        return names.contains { l.contains($0) || $0.contains(l) } ? .match : .mismatch
    }

    /// Modell: gleich, wenn das erste Wort des Inserats im entschlüsselten Namen steht („Golf“ ↔ „Golf VII“).
    static func model(_ decoded: String?, listing: String) -> ListingMatch {
        guard let decoded else { return .unknown }
        let first = listing.split(separator: " ").first.map(String.init) ?? ""
        let l = normalize(first)
        guard !l.isEmpty else { return .unknown }
        return normalize(decoded).contains(l) ? .match : .mismatch
    }

    /// Modelljahr gegen Erstzulassung: Das Modelljahr beginnt oft im Vorjahr, und Lagerwagen werden bis zu zwei Jahre später
    /// zugelassen. Beides ist normal und gilt als passend.
    static func year(_ modelYear: Int?, registrationYear: Int?) -> ListingMatch {
        guard let modelYear, let registrationYear else { return .unknown }
        return (-1...2).contains(registrationYear - modelYear) ? .match : .mismatch
    }

    private static func normalize(_ text: String) -> String {
        text.lowercased().folding(options: [.diacriticInsensitive], locale: Locale(identifier: "en"))
            .filter { $0.isLetter || $0.isNumber }
    }
}

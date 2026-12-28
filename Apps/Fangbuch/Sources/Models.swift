import Foundation
import CoreLocation
import SwiftData
import PhotoCore

// MARK: - Antwort der KI (Format im Proxy unter recipes/fishing.ts)
// Die KI liefert nur Art, Verwechslungsarten und Länge. Schonmaß und Schonzeit kommen aus `RulesTables`.

struct CatchAnalysis: Codable, Equatable {
    var isFish: Bool
    var species: SpeciesInfo
    var alternatives: [AlternativeSpecies]
    var features: [String]
    var hasReference: Bool
    var lengthCm: Double
    var lengthLowCm: Double
    var lengthHighCm: Double
    var weightG: Double
    var sizeBasis: String
    var handling: String
    var funFact: String
    var tip: String
    /// Maul und Schwanzende auf dem Foto; fehlt bei älteren Fängen und wenn die Auswertung sie nicht sicher sieht.
    var ends: FishEnds? = nil

    enum CodingKeys: String, CodingKey {
        case isFish = "is_fish", species, alternatives, features, hasReference = "has_reference"
        case lengthCm = "length_cm", lengthLowCm = "length_low_cm", lengthHighCm = "length_high_cm"
        case weightG = "weight_g", sizeBasis = "size_basis", handling, funFact = "fun_fact", tip, ends = "fish_ends"
    }

    /// Brauchbar = ein Fisch mit erkannter Art. Sonst kostet das Foto keine Gratis-Analyse.
    var isUsable: Bool { isFish && !species.commonName.trimmingCharacters(in: .whitespaces).isEmpty }

    var fishSpecies: FishSpecies { species.fish }
    /// Name für alle Seiten: bei bekannten Arten immer der feste Name der App, sonst der Name aus der Auswertung.
    var speciesName: String { fishSpecies == .other ? species.commonName : fishSpecies.title }
    var alternativeSpecies: [FishSpecies] { alternatives.map(\.fish).filter { $0 != .other } }

    /// Länge, wie sie die Einordnung verwenden darf: ohne Bezugsgegenstand keine Länge.
    var lengthInfo: LengthInfo {
        guard hasReference, lengthCm > 0 else { return .unknown }
        return .estimated(low: lengthLowCm, mid: lengthCm, high: lengthHighCm)
    }

    /// Aufgeräumt: Längen in sinnvoller Reihenfolge und Grenzen, Listen gekürzt.
    var cleaned: CatchAnalysis {
        var copy = self
        let mid = min(max(lengthCm, 0), 300)
        var low = min(max(lengthLowCm, 0), 300)
        var high = min(max(lengthHighCm, 0), 300)
        if low == 0 || low > mid { low = mid }
        if high == 0 || high < mid { high = mid }
        copy.lengthCm = mid
        copy.lengthLowCm = low
        copy.lengthHighCm = high
        if mid == 0 { copy.hasReference = false }
        copy.weightG = max(weightG, 0)
        copy.ends = ends?.checked
        copy.features = Array(features.filter { !$0.isEmpty }.prefix(4))
        let own = fishSpecies
        copy.alternatives = Array(alternatives.filter { other in
            !other.name.isEmpty && other.speciesID != species.speciesID && (own == .other || other.fish != own)
        }.prefix(2))
        // „Bestätigt“ kann nur der Nutzer. Widersprechen sich Kennung und Name, ist die Art unsicher und die andere bleibt im Blick.
        if !["high", "medium", "low"].contains(species.confidence) { copy.species.confidence = "low" }
        if own != .other, !FishNames.agree(own, name: species.commonName, latin: species.latinName) {
            copy.species.confidence = "low"
            let others = [species.commonName, species.latinName].compactMap(FishNames.species(named:)).filter { $0 != own }
            for other in others where !copy.alternativeSpecies.contains(other) {
                copy.alternatives.insert(AlternativeSpecies(speciesID: other.rawValue, name: other.title, difference: ""), at: 0)
            }
            // Ein Name, den die App nicht kennt („Dorsch“ zur Kennung Hecht), geht nicht unter: Er steht beim Bestätigen dabei.
            let name = species.commonName.trimmingCharacters(in: .whitespacesAndNewlines)
            if !name.isEmpty, FishNames.species(named: name) == nil, !copy.alternatives.contains(where: { $0.name == name }) {
                copy.alternatives.insert(AlternativeSpecies(speciesID: FishSpecies.other.rawValue, name: name, difference: ""), at: 0)
            }
        }
        return copy
    }

    /// Eintrag ohne Foto: keine KI-Auswertung.
    static func manual(species: FishSpecies, name: String, lengthCm: Double) -> CatchAnalysis {
        CatchAnalysis(
            isFish: true,
            species: SpeciesInfo(speciesID: species.rawValue, commonName: name, latinName: "", confidence: "confirmed"),
            alternatives: [], features: [], hasReference: lengthCm > 0, lengthCm: lengthCm, lengthLowCm: lengthCm,
            lengthHighCm: lengthCm, weightG: 0, sizeBasis: "", handling: "", funFact: "", tip: ""
        )
    }
}

struct SpeciesInfo: Codable, Equatable {
    var speciesID: String
    var commonName: String
    var latinName: String
    var confidence: String

    enum CodingKeys: String, CodingKey {
        case speciesID = "species_id", commonName = "common_name", latinName = "latin_name", confidence
    }

    var fish: FishSpecies { FishNames.species(id: speciesID, name: commonName) }
}

struct AlternativeSpecies: Codable, Equatable, Hashable {
    var speciesID: String
    var name: String
    /// Woran man die beiden unterscheidet.
    var difference: String

    enum CodingKeys: String, CodingKey {
        case speciesID = "species_id", name, difference
    }

    var fish: FishSpecies { FishNames.species(id: speciesID, name: name) }
}

// MARK: - Profil aus dem Fragebogen

enum FishingRegion: String, CaseIterable, Identifiable {
    case bw, by, be, bb, hb, hh, he, mv, ni, nw, rp, sl, sn, st, sh, th, at, ch, other
    var id: String { rawValue }
    var title: String { T("region.\(rawValue)") }
    /// Wie viel der Tabelle dieser Region am amtlichen Text belegt ist.
    enum Coverage: Equatable {
        case none, unproven, partial, full
        var title: String {
            switch self {
            case .none: return T("region.notVerified")
            case .unproven: return T("region.unproven")
            case .partial: return T("region.partial")
            case .full: return T("region.verified")
            }
        }
    }

    static func coverage(of table: RegionTable?) -> Coverage {
        guard let table else { return .none }
        if table.provenCount == 0 { return .unproven }
        return table.provenCount == table.rules.count ? .full : .partial
    }

    var coverage: Coverage { Self.coverage(of: RulesTables.table(for: self)) }
    /// Das Siegel nur, wenn wirklich jeder Eintrag belegt ist.
    var symbol: String {
        switch coverage {
        case .none: return "mappin.circle"
        case .unproven, .partial: return "doc.text"
        case .full: return "checkmark.seal.fill"
        }
    }
    var hasTable: Bool { coverage != .none }
    /// Mindestens ein belegter Eintrag: Nur dann gibt es Grün und Erinnerungen.
    var hasProvenRules: Bool { coverage == .partial || coverage == .full }
    /// Für Sätze wie „Für … haben wir die Regeln noch nicht geprüft“ („dein Land“ statt „Anderes Land“).
    var phrase: String { self == .other ? T("region.other.phrase") : title }
}

enum Bait: String, CaseIterable, Identifiable {
    case worm, maggot, corn, boilie, dough, deadbait, softbait, wobbler, spinner, spoon, fly, other
    var id: String { rawValue }
    var title: String { T("bait.\(rawValue)") }
    var symbol: String {
        switch self {
        case .worm: return "scribble"
        case .maggot: return "ellipsis"
        case .corn: return "circle.grid.2x2.fill"
        case .boilie: return "circle.fill"
        case .dough: return "seal.fill"
        case .deadbait: return "fish"
        case .softbait: return "lizard.fill"
        case .wobbler: return "capsule.fill"
        case .spinner: return "fanblades.fill"
        case .spoon: return "leaf.fill"
        case .fly: return "ant.fill"
        case .other: return "ellipsis.circle"
        }
    }
    static let storageKey = "fangbuch.bait"
}

struct AnglerProfile: Equatable {
    var region: FishingRegion
    var targets: [FishSpecies]
    var baits: [Bait]

    init(region: FishingRegion, targets: [FishSpecies] = [], baits: [Bait] = []) {
        self.region = region
        self.targets = targets
        self.baits = baits
    }

    init(answers: OnboardingAnswers) {
        region = FishingRegion(rawValue: answers["state"] ?? "") ?? .other
        targets = answers.list("targets").compactMap(FishSpecies.init(rawValue:))
        baits = answers.list("baits").compactMap(Bait.init(rawValue:))
    }

    /// Köder in sinnvoller Reihenfolge: Lieblingsköder zuerst, dann alle anderen.
    var orderedBaits: [Bait] {
        baits + Bait.allCases.filter { !baits.contains($0) }
    }

    /// Angaben für die KI: nur Region (für die Wahrscheinlichkeit der Arten) und Zielfische. Keine Regeln.
    func context() -> [String: String] {
        var context: [String: String] = ["state": region.promptValue]
        if !targets.isEmpty { context["targets"] = targets.map(\.rawValue).joined(separator: ", ") }
        return context
    }

    /// Zurück in die Antworten schreiben (Änderung im Profil).
    func apply(to answers: inout OnboardingAnswers) {
        answers["state"] = region.rawValue
        answers["targets"] = targets.map(\.rawValue).joined(separator: ",")
        answers["baits"] = baits.map(\.rawValue).joined(separator: ",")
    }
}

extension FishingRegion {
    /// Name für die KI (eindeutig, mit Land).
    var promptValue: String {
        switch self {
        case .at: return "Austria"
        case .ch: return "Switzerland"
        case .other: return "unknown"
        default: return "\(T("region.\(rawValue)")), Germany"
        }
    }
}

// MARK: - Gespeicherter Fang (nur auf dem iPhone)

@Model
final class Catch {
    /// Feste Kennung, damit eine Sicherung beim Einlesen keine Doppelten anlegt. Leer bei Fängen aus älteren Fassungen.
    var uid: String = ""
    var date: Date = Date()
    var species: String = ""
    var speciesID: String = FishSpecies.other.rawValue
    var latinName: String = ""
    var confidence: String = "high"
    /// Verwechslungsarten als Komma-Liste der Kennungen.
    var alternativesRaw: String = ""
    var regionRaw: String = FishingRegion.other.rawValue
    /// Länge in cm: selbst gemessen oder geschätzt (0 = unbekannt).
    var lengthCm: Double = 0
    var measured: Bool = false
    var weightG: Double = 0
    var baitRaw: String = Bait.other.rawValue
    /// Name des Gewässers (frei eingegeben), z. B. "Ammersee".
    var water: String = ""
    var released: Bool = false
    var note: String = ""
    /// Köder und Montage als freier Text, z. B. "Gummifisch 12 cm, Jigkopf 10 g".
    var rig: String = ""
    var minSizeCm: Double = 0
    /// Wetter zum Fang (automatisch beim Speichern oder selbst eingetragen).
    var weatherTempC: Double?
    var pressureHPa: Double?
    var skyRaw: String = ""
    var pressureTrendRaw: String = ""
    var weatherAuto: Bool = false
    /// Ungefährer Ort (auf etwa 1 km gerundet), nur auf dem iPhone.
    var latitude: Double?
    var longitude: Double?
    /// Der Ort stammt aus dem Foto selbst und nicht vom Standort beim Speichern.
    var placeFromPhoto: Bool = false
    /// Zeitzone am Wasser, wenn sie nicht schon aus Ort oder Region folgt (`WaterTime`), z. B. „America/Toronto“; sonst leer.
    var zoneID: String = ""
    /// Zeitpunkt, für den Standort und Wetter automatisch geholt wurden; `nil` = nichts automatisch geholt.
    var autoDate: Date?
    var verdictRaw: String = Verdict.notVerified.rawValue
    var analysisData: Data?
    @Attribute(.externalStorage) var photo: Data?
    /// Früher ausgeschnittener Fisch (PNG). Wird nicht mehr gezeigt und nicht mehr gerechnet; vorhandene Bilder bleiben gespeichert.
    @Attribute(.externalStorage) var cutout: Data?
    /// Gehört zu `cutout`, wird nicht mehr benutzt.
    var cutoutTried: Bool = false

    init(analysis: CatchAnalysis, species: FishSpecies? = nil, name: String? = nil, region: FishingRegion,
         lengthCm: Double, measured: Bool, bait: Bait, water: String, released: Bool, photo: Data?, date: Date = .now) {
        let corrected = species != nil
        self.uid = UUID().uuidString
        self.date = date
        self.speciesID = (species ?? analysis.fishSpecies).rawValue
        self.species = (name ?? species?.title ?? analysis.species.commonName).trimmingCharacters(in: .whitespacesAndNewlines)
        self.latinName = corrected ? "" : analysis.species.latinName
        self.confidence = corrected ? "confirmed" : analysis.species.confidence
        self.alternativesRaw = corrected ? "" : analysis.alternativeSpecies.map(\.rawValue).joined(separator: ",")
        self.regionRaw = region.rawValue
        self.lengthCm = lengthCm
        self.measured = measured
        self.weightG = analysis.weightG
        self.baitRaw = bait.rawValue
        self.water = water.trimmingCharacters(in: .whitespacesAndNewlines)
        self.released = released
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
        self.zoneID = WaterTime.zoneID(latitude: nil, longitude: nil, region: region)
        refreshVerdict()
    }

    /// Uhr am Wasser: Alles, was Tag oder Uhrzeit dieses Fangs zeigt oder zählt, rechnet damit.
    var clock: Calendar { WaterTime.calendar(zoneID: zoneID, latitude: latitude, longitude: longitude, region: region) }

    /// Text zum Teilen eines Fangs: ohne Gewässer, ohne Ort, ohne Koordinaten.
    var shareText: String { sharingText(withWater: false) }

    /// Mit Gewässernamen nur, wenn der Nutzer das ausdrücklich wählt. Koordinaten nie.
    func sharingText(withWater: Bool) -> String {
        var parts = [displaySpecies]
        if lengthCm > 0 { parts.append(displayLength) }
        let place = water.trimmingCharacters(in: .whitespacesAndNewlines)
        if withWater, !place.isEmpty { parts.append(place) }
        parts.append(date.formatted(.dateTime.day().month(.abbreviated).year().locale(FangLanguage.locale).local(clock)))
        return parts.joined(separator: ", ") + "\n" + T("share.footer")
    }

    /// Länge im Detail ändern. Ist sie geschätzt, braucht es erst eine Bestätigung (Rückgabe `false`):
    /// Aus einer Schätzung wird nie still ein Messwert, der dann für Urteil und Rekorde zählt.
    @discardableResult
    func changeLength(to value: Double) -> Bool {
        guard measured else { return false }
        // Beim Löschen der Ziffern ist das Feld kurz leer: Der alte Messwert bleibt, bis eine neue Zahl dasteht.
        guard value > 0 else { return true }
        lengthCm = value
        refreshVerdict()
        return true
    }

    /// Nach der Bestätigung „selbst gemessen“.
    func confirmMeasured(_ value: Double) {
        guard value > 0 else { return }
        lengthCm = value
        measured = true
        refreshVerdict()
    }

    /// Zeigt das Foto sicher den Fisch? Ein ausgewertetes immer; ein von Hand hinzugefügtes kann auch das Wasser zeigen.
    var photoShowsFish: Bool {
        guard let analysis else { return false }
        return analysis.ends != nil || !analysis.sizeBasis.isEmpty || !analysis.features.isEmpty
    }

    var hasWeather: Bool { weatherTempC != nil || pressureHPa != nil || !skyRaw.isEmpty }
    var sky: CatchWeather.Sky? { CatchWeather.Sky(rawValue: skyRaw) }
    var pressureTrend: CatchWeather.Trend? { CatchWeather.Trend(rawValue: pressureTrendRaw) }

    func apply(_ snapshot: CatchWeather.Snapshot, coordinate: CLLocationCoordinate2D?) {
        weatherTempC = (snapshot.temperatureC * 10).rounded() / 10
        pressureHPa = snapshot.pressureHPa.rounded()
        skyRaw = snapshot.sky.rawValue
        pressureTrendRaw = snapshot.trend?.rawValue ?? ""
        weatherAuto = true
        if autoDate == nil { autoDate = date }
        if let coordinate { store(place: coordinate) }
    }

    /// Ungefährer Ort (gerundet), nur auf dem iPhone. `zone` ist die Zeitzone dort, sonst die des iPhones, das gerade dort ist.
    func store(place coordinate: CLLocationCoordinate2D, zone: TimeZone? = nil) {
        latitude = coordinate.latitude
        longitude = coordinate.longitude
        zoneID = WaterTime.zoneID(latitude: latitude, longitude: longitude, region: region, there: zone ?? .current)
    }

    var analysis: CatchAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(CatchAnalysis.self, from: $0) }
    }

    var bait: Bait {
        get { Bait(rawValue: baitRaw) ?? .other }
        set { baitRaw = newValue.rawValue }
    }

    var fishSpecies: FishSpecies {
        get { FishNames.species(id: speciesID, name: species) }
        set {
            speciesID = newValue.rawValue
            species = newValue.title
            latinName = ""
            confidence = "confirmed"
            alternativesRaw = ""
        }
    }

    var region: FishingRegion { FishingRegion(rawValue: regionRaw) ?? .other }
    var verdict: Verdict { Verdict(rawValue: verdictRaw) ?? .notVerified }

    var lengthInfo: LengthInfo {
        guard lengthCm > 0 else { return .unknown }
        if measured { return .measured(lengthCm) }
        guard let analysis, analysis.hasReference else { return .unknown }
        return .estimated(low: analysis.lengthLowCm, mid: lengthCm, high: analysis.lengthHighCm)
    }

    /// Länge für die Anzeige, überall dieselbe. Eine Spanne nur, wenn die gespeicherte Länge auch darin liegt.
    var shownLength: LengthInfo {
        guard lengthCm > 0 else { return .unknown }
        if measured { return .measured(lengthCm) }
        if let span = lengthInfo.span, span.contains(lengthCm) { return lengthInfo }
        return .estimated(low: lengthCm, mid: lengthCm, high: lengthCm)
    }

    /// Zahl und Herkunft der Länge in Worten.
    var lengthLabel: LengthLabel { LengthLabel(shownLength) }

    var outcome: RuleOutcome {
        RuleCheck.evaluate(species: fishSpecies, confidence: confidence,
                           alternatives: alternativesRaw.split(separator: ",").compactMap { FishSpecies(rawValue: String($0)) },
                           region: region, date: date, length: lengthInfo, water: water, club: ClubRules.rule(for: fishSpecies))
    }

    /// „Art stimmt“: den Vorschlag bestätigen, auch bei Arten außerhalb unserer Liste (z. B. Dorsch).
    func confirmSpecies() {
        confidence = "confirmed"
        alternativesRaw = ""
        refreshVerdict()
    }

    /// Fangtag oder Bundesland berichtigen: Die Einordnung folgt sofort.
    /// Automatisches Wetter und der Standort beim Speichern gehören zur alten Zeit und fallen weg, sobald der Fang weiter als zwei
    /// Stunden davon entfernt liegt. Selbst Eingetragenes und der Ort aus dem Foto bleiben.
    func correct(date new: Date) {
        // Fänge aus älteren Fassungen: Ihr Ort kam immer vom Standort beim Speichern.
        if autoDate == nil, weatherAuto || (latitude != nil && !placeFromPhoto) { autoDate = date }
        date = new
        if let known = autoDate, abs(new.timeIntervalSince(known)) >= CatchWeather.freshWindow { dropAutomatic() }
        refreshVerdict()
    }

    private func dropAutomatic() {
        if weatherAuto {
            weatherTempC = nil
            pressureHPa = nil
            skyRaw = ""
            pressureTrendRaw = ""
            weatherAuto = false
        }
        if !placeFromPhoto {
            latitude = nil
            longitude = nil
        }
        autoDate = nil
    }

    func correct(region new: FishingRegion) {
        regionRaw = new.rawValue
        // Mit einer Region ist die Uhr bekannt; ein Ort weit außerhalb behält seine eigene.
        if latitude == nil, new != .other { zoneID = "" }
        refreshVerdict()
    }

    /// Nach einer Änderung (Länge, Art) die Einordnung neu berechnen und merken.
    func refreshVerdict() {
        let result = outcome
        let minimum = result.rule?.minSizeCm ?? 0
        if verdictRaw != result.verdict.rawValue { verdictRaw = result.verdict.rawValue }
        if minSizeCm != minimum { minSizeCm = minimum }
    }


    // MARK: Ein Zustand für alle Folgeansichten (Messlatte Nr. 37)

    /// Art vom Nutzer bestätigt (berichtigt, bestätigt oder von Hand eingetragen).
    var speciesConfirmed: Bool { confidence == "confirmed" }
    /// Länge selbst gemessen (nicht aus dem Foto geschätzt).
    var lengthMeasured: Bool { measured && lengthCm > 0 }
    /// Zählt als Rekord: Art bestätigt und Länge gemessen.
    var countsAsRecord: Bool { speciesConfirmed && lengthMeasured }

    /// Art für Liste, Teilen, Export: unbestätigt immer sichtbar markiert.
    var displaySpecies: String { speciesConfirmed ? speciesName : T("species.unconfirmed", speciesName) }

    /// Name der Art in der gewählten App-Sprache (Befund 2c): bekannte Arten immer über ihre Kennung,
    /// sonst der beim Eintragen gespeicherte Text (z. B. eine seltene Art unter „Sonstige“).
    var speciesName: String {
        let known = fishSpecies
        return known == .other ? species : known.title
    }
    /// Länge für Liste, Teilen, Export: geschätzt immer mit „ca.“.
    var displayLength: String {
        guard lengthCm > 0 else { return T("length.unknown") }
        if measured { return CatchInsights.cm(lengthCm) }
        return T("length.approx", shownLength.span == nil ? CatchInsights.cm(lengthCm) : lengthLabel.text)
    }
}

/// Länge und Herkunft in Worten, an einer Stelle für alle Seiten: Selbst gemessen ist eine Zahl und zählt als Rekord, aus dem Foto
/// geschätzt ist eine Spanne und zählt nie (reine Logik, getestet).
struct LengthLabel: Equatable {
    enum Origin: Equatable { case none, measured, estimated }

    let origin: Origin
    /// „52“, geschätzt „49–55“, ohne echte Spanne „≈ 52“; ohne Länge leer.
    let number: String

    init(_ info: LengthInfo) {
        switch info {
        case .measured(let value) where value > 0:
            origin = .measured
            number = CatchTable.cmText(lengthCm: value, measured: true)
        case .estimated(_, let mid, _) where mid > 0:
            origin = .estimated
            number = info.span.map {
                let ends = CatchTable.spanText($0)
                return T("result.range.short", ends.low, ends.high)
            } ?? CatchTable.cmText(lengthCm: mid, measured: false)
        default:
            origin = .none
            number = ""
        }
    }

    /// „52 cm“, „49–55 cm“ oder „ohne Maß“.
    var text: String { origin == .none ? T("length.none") : T("unit.cm", number).glued }

    /// „Selbst gemessen“, „Aus dem Foto geschätzt“ oder „ohne Maß“.
    var word: String {
        switch origin {
        case .measured: return T("result.length.measured")
        case .estimated: return T("measure.fromPhoto")
        case .none: return T("length.none")
        }
    }

    /// Nur Gemessenes kann ein Rekord sein (dazu muss die Art bestätigt sein, `Catch.countsAsRecord`).
    var canBeRecord: Bool { origin == .measured }
}

// MARK: - Auswertungen (reine Rechenlogik, getestet)

struct SpeciesRecord: Identifiable, Equatable {
    var id: String { key }
    let key: String
    let name: String
    let count: Int
    let longestCm: Double
    let longestDate: Date
    let longestMeasured: Bool
    let averageCm: Double
    /// Längster geschätzter Fang (nur „etwa“, kein Rekord), 0 = keiner.
    var estimatedCm: Double = 0
    /// Dessen Länge mit Herkunft.
    var estimate: LengthInfo = .unknown
    /// Gewässer und Art des gezeigten Fangs.
    var water: String = ""
    var species: FishSpecies = .other
    /// Uhr am Wasser des längsten Fangs, für den Tag.
    var clock: Calendar = WaterTime.central
}

struct BaitStat: Identifiable, Equatable {
    var id: String { bait.rawValue }
    let bait: Bait
    let count: Int
    /// Art, die mit diesem Köder am häufigsten gefangen wurde.
    let topSpecies: String?
    let averageCm: Double
}

enum CatchInsights {
    static func speciesKey(_ name: String) -> String {
        name.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    /// Sammelgruppe für Fänge mit unbestätigter Art (in allen Auswertungen gleich).
    static let unconfirmedKey = "~unconfirmed"

    /// Gruppe eines Fangs für alle Auswertungen: bestätigte Art oder "Art nicht bestätigt".
    static func groupKey(_ item: Catch) -> String {
        item.speciesConfirmed ? speciesKey(item.speciesName) : unconfirmedKey
    }

    static func groupName(_ item: Catch) -> String {
        item.speciesConfirmed ? item.speciesName : T("species.unconfirmed.group")
    }

    /// Persönliche Rekorde je Art, häufigste Art zuerst. Rekordlänge nur aus gemessenen Fängen
    /// bestätigter Arten; ohne solche bleibt die Länge 0 (Anzeige „–“). Unbestätigte Arten bilden eine eigene Gruppe.
    static func records(_ catches: [Catch]) -> [SpeciesRecord] {
        let named = catches.filter { !speciesKey($0.speciesName).isEmpty }
        let groups = Dictionary(grouping: named) { groupKey($0) }
        return groups.map { key, group in
            let counted = group.filter(\.countsAsRecord)
            let best = counted.max { $0.lengthCm == $1.lengthCm ? $0.date > $1.date : $0.lengthCm < $1.lengthCm }
            let lengths = counted.map(\.lengthCm)
            let average = lengths.isEmpty ? 0 : lengths.reduce(0, +) / Double(lengths.count)
            let guess = group.filter { !$0.countsAsRecord && $0.lengthCm > 0 }.max { $0.lengthCm < $1.lengthCm }
            let shown = best ?? guess ?? group[0]
            return SpeciesRecord(key: key, name: groupName(group[0]), count: group.count, longestCm: best?.lengthCm ?? 0,
                                 longestDate: best?.date ?? group[0].date, longestMeasured: best != nil, averageCm: average,
                                 estimatedCm: guess?.lengthCm ?? 0, estimate: guess?.shownLength ?? .unknown,
                                 water: shown.water, species: shown.fishSpecies, clock: (best ?? group[0]).clock)
        }
        .sorted { $0.count == $1.count ? $0.longestCm > $1.longestCm : $0.count > $1.count }
    }

    /// Ist diese Länge ein neuer persönlicher Rekord für die Art? (Erster Fang einer Art zählt nicht als Rekord.)
    /// Nur für bestätigte Art und gemessene Länge aufrufen (sonst ist es kein Rekord).
    static func isNewRecord(species: String, lengthCm: Double, among catches: [Catch]) -> Bool {
        let key = speciesKey(species)
        let previous = catches.filter { $0.countsAsRecord && speciesKey($0.speciesName) == key }.map(\.lengthCm)
        guard let best = previous.max() else { return false }
        return lengthCm > best
    }

    /// Rekordfang: zählt als Rekord und ist der längste gemessene dieser Art, mit mindestens einem früheren (kürzeren).
    static func isRecord(_ item: Catch, among catches: [Catch]) -> Bool {
        guard item.countsAsRecord else { return false }
        let earlier = catches.filter { $0.date < item.date }
        return isNewRecord(species: item.speciesName, lengthCm: item.lengthCm, among: earlier)
    }

    /// Köder-Statistik: Fänge je Köder, erfolgreichster zuerst.
    static func baitStats(_ catches: [Catch]) -> [BaitStat] {
        Dictionary(grouping: catches, by: \.bait).map { bait, group in
            let counts = Dictionary(group.filter(\.speciesConfirmed).map { ($0.speciesName, 1) }, uniquingKeysWith: +)
            let top = counts.max { $0.value == $1.value ? $0.key > $1.key : $0.value < $1.value }?.key
            let lengths = group.filter(\.countsAsRecord).map(\.lengthCm)
            let average = lengths.isEmpty ? 0 : lengths.reduce(0, +) / Double(lengths.count)
            return BaitStat(bait: bait, count: group.count, topSpecies: top, averageCm: average)
        }
        .sorted { $0.count == $1.count ? $0.bait.rawValue < $1.bait.rawValue : $0.count > $1.count }
    }

    /// Wer liegt vorn? Einer, bei Gleichstand beide; ab drei Gleichauf niemand, dann sagt die Zahl nichts aus (reine Logik, getestet).
    static func leaders<Item>(_ counts: [(item: Item, count: Int)]) -> [Item] {
        guard let top = counts.map(\.count).max(), top > 0 else { return [] }
        let first = counts.filter { $0.count == top }.map(\.item)
        return first.count <= 2 ? first : []
    }

    /// Fängigste Köder über alle Fänge. „Anderer“ ist kein Köder: Liegt er vorn oder gleichauf, gibt es keinen Satz.
    static func bestBaits(_ catches: [Catch]) -> [Bait] {
        let first = leaders(baitStats(catches).map { ($0.bait, $0.count) })
        return first.contains(.other) ? [] : first
    }

    /// Bester Köder für eine Art (für Tipps), `nil` bei weniger als zwei Fängen, bei Gleichstand und wenn „Anderer“ vorn liegt.
    static func bestBait(for species: String, in catches: [Catch]) -> Bait? {
        let key = speciesKey(species)
        let group = catches.filter { $0.speciesConfirmed && speciesKey($0.speciesName) == key }
        guard group.count >= 2 else { return nil }
        let counts = Dictionary(group.map { ($0.bait, 1) }, uniquingKeysWith: +)
        let first = leaders(counts.map { ($0.key, $0.value) })
        return first.count == 1 && first[0] != .other ? first[0] : nil
    }

    /// Zahl der sicher bestimmten Arten. „Art nicht bestätigt“ ist keine Art und zählt nirgends mit.
    static func speciesCount(_ catches: [Catch]) -> Int {
        records(catches).filter { $0.key != unconfirmedKey }.count
    }

    /// Jahre mit Fängen, neuestes zuerst.
    static func years(_ catches: [Catch], calendar: Calendar? = nil) -> [Int] {
        Set(catches.map { (calendar ?? $0.clock).component(.year, from: $0.date) }).sorted(by: >)
    }

    static func fishingDays(_ catches: [Catch], calendar: Calendar? = nil) -> Int {
        Set(catches.map { (calendar ?? $0.clock).dateComponents([.year, .month, .day], from: $0.date) }).count
    }

    /// Suche im Fangbuch (Entwurf Fangbuch-A1): Art, Gewässer, Köder oder Notiz, ohne Groß-/Kleinschreibung und Akzente.
    static func search(_ catches: [Catch], for text: String) -> [Catch] {
        let query = text.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return catches }
        return catches.filter { item in
            [item.displaySpecies, item.water, item.bait.title, item.rig, item.note].contains {
                $0.range(of: query, options: [.caseInsensitive, .diacriticInsensitive]) != nil
            }
        }
    }

    static func waters(_ catches: [Catch]) -> [String] {
        let names = catches.map { $0.water.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        var seen = Set<String>()
        return names.filter { seen.insert(speciesKey($0)).inserted }
    }

    /// Tageszeit des Fangs, für die Auswertung "Wann es bei dir beißt" (nur aus den eigenen Fängen).
    enum DayPart: String, CaseIterable, Identifiable {
        case morning, midday, evening, night
        var id: String { rawValue }
        var title: String { T("bite.\(rawValue)") }
        static func of(_ date: Date, calendar: Calendar = WaterTime.calendar) -> DayPart {
            switch calendar.component(.hour, from: date) {
            case 5..<10: return .morning
            case 10..<15: return .midday
            case 15..<21: return .evening
            default: return .night
            }
        }
    }

    struct BiteCount: Identifiable, Equatable {
        let part: DayPart
        let count: Int
        var id: String { part.rawValue }
    }

    static func biteTimes(_ catches: [Catch], calendar: Calendar? = nil) -> [BiteCount] {
        DayPart.allCases.map { part in BiteCount(part: part, count: catches.filter { DayPart.of($0.date, calendar: calendar ?? $0.clock) == part }.count) }
    }

    /// Mondphase, rein aus dem Datum berechnet (kein Netz, kein Standort).
    enum MoonPhase: String, CaseIterable, Identifiable {
        case new, waxing, full, waning
        var id: String { rawValue }
        var title: String { T("moon.\(rawValue)") }
        var symbol: String {
            switch self {
            case .new: return "moonphase.new.moon"
            case .waxing: return "moonphase.first.quarter"
            case .full: return "moonphase.full.moon"
            case .waning: return "moonphase.last.quarter"
            }
        }
        /// Bezug: Neumond am 06.01.2000, 18:14 UTC; mittlere Länge eines Mondmonats.
        static func of(_ date: Date) -> MoonPhase {
            let synodic = 29.530588853
            let reference = Date(timeIntervalSince1970: 947_182_440)
            var age = date.timeIntervalSince(reference) / 86_400
            age = age.truncatingRemainder(dividingBy: synodic)
            if age < 0 { age += synodic }
            switch Int((age / synodic * 8).rounded()) % 8 {
            case 0: return .new
            case 4: return .full
            case 1, 2, 3: return .waxing
            default: return .waning
            }
        }
    }

    struct MoonCount: Identifiable, Equatable {
        let phase: MoonPhase
        let count: Int
        var id: String { phase.rawValue }
    }

    static func biteMoons(_ catches: [Catch]) -> [MoonCount] {
        MoonPhase.allCases.map { phase in MoonCount(phase: phase, count: catches.filter { MoonPhase.of($0.date) == phase }.count) }
    }

    struct PressureCount: Identifiable, Equatable {
        let band: CatchWeather.PressureBand
        let count: Int
        var id: String { band.rawValue }
    }

    /// Fänge je Luftdruck-Stufe (nur Fänge mit Luftdruck).
    static func bitePressure(_ catches: [Catch]) -> [PressureCount] {
        let values = catches.compactMap(\.pressureHPa)
        return CatchWeather.PressureBand.allCases.map { band in
            PressureCount(band: band, count: values.filter { CatchWeather.PressureBand.of($0) == band }.count)
        }
    }

    /// Fänge je Monat (1 bis 12).
    static func biteMonths(_ catches: [Catch], calendar: Calendar? = nil) -> [Int] {
        var counts = Array(repeating: 0, count: 12)
        for item in catches { counts[(calendar ?? item.clock).component(.month, from: item.date) - 1] += 1 }
        return counts
    }

    static func releaseShare(_ catches: [Catch]) -> Double {
        guard !catches.isEmpty else { return 0 }
        return Double(catches.filter(\.released).count) / Double(catches.count)
    }

    static func today(_ catches: [Catch], now: Date = FangClock.now, calendar: Calendar? = nil) -> [Catch] {
        catches.filter { (calendar ?? $0.clock).isDate($0.date, inSameDayAs: now) }
    }

    /// Fangliste eines Jahres als Text zum Teilen, z. B. für die Fangmeldung beim Verein.
    /// Je Gewässer und Art: Anzahl, davon entnommen, Längen.
    static func seasonList(_ catches: [Catch], year: Int, calendar: Calendar? = nil) -> String {
        let inYear = catches.filter { (calendar ?? $0.clock).component(.year, from: $0.date) == year }
        var lines = [T("export.title", String(year))]
        guard !inYear.isEmpty else {
            lines.append(T("export.empty"))
            return lines.joined(separator: "\n")
        }
        // Derselbe Schlüssel wie bei den Gewässern: „Ammersee“ und „ammersee“ sind ein Abschnitt, mit dem zuletzt eingetragenen Namen.
        let byWater = Dictionary(grouping: inYear) { speciesKey($0.water) }.map { key, group -> (name: String, items: [Catch]) in
            let newest = group.max { $0.date < $1.date }?.water.trimmingCharacters(in: .whitespaces) ?? ""
            return (key.isEmpty ? T("water.unknown") : newest, group)
        }
        for (water, items) in byWater.sorted(by: { $0.name < $1.name }) {
            lines.append("")
            lines.append(water)
            let bySpecies = Dictionary(grouping: items) { groupName($0) }
            for species in bySpecies.keys.sorted() {
                let group = (bySpecies[species] ?? []).sorted { $0.date < $1.date }
                let kept = group.filter { !$0.released }.count
                let lengths = group.map { $0.displayLength }.joined(separator: ", ")
                lines.append(T("export.line", species, T("export.caught", group.count), T("export.kept", kept), lengths))
            }
        }
        lines.append("")
        lines.append(T("export.footer"))
        return lines.joined(separator: "\n")
    }

    /// Länge als Text, z. B. "64 cm" oder "31,4 cm".
    static func cm(_ value: Double) -> String { T("unit.cm", exact(value)) }

    /// Länge genau so, wie sie eingetragen ist: 49,8 bleibt 49,8. Mehr als zwei Nachkommastellen werden abgeschnitten und nie
    /// aufgerundet, sonst stünde neben „unter dem Schonmaß 50 cm“ eine 50 (reine Logik, getestet).
    static func exact(_ value: Double) -> String {
        let hundredths = value * 100
        let near = hundredths.rounded()
        let cut = (abs(hundredths - near) < 0.000_1 ? near : hundredths.rounded(.down)) / 100
        return cut.formatted(.number.precision(.fractionLength(0...2)).grouping(.never).locale(FangLanguage.locale))
    }

    /// Gewicht als Text, z. B. "1,8 kg" oder "350 g".
    static func weight(_ grams: Double) -> String? {
        guard grams > 0 else { return nil }
        if grams >= 1000 { return T("unit.kg", (grams / 1000).oneDecimal) }
        return T("unit.g", grams.whole)
    }
}

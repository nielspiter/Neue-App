import Foundation
import SwiftData
import PhotoCore

/// Gift-Einstufung je Gruppe (Mensch/Kind, Hund, Katze). Format im Proxy unter recipes/pflanzen.ts.
enum ToxicLevel: String, Codable, CaseIterable {
    case safe, mild, toxic, unknown

    /// Unbekannte Werte aus älteren Antworten gelten als „unbekannt“ (nie als ungiftig).
    init(from decoder: Decoder) throws {
        let raw = (try? decoder.singleValueContainer().decode(String.self)) ?? "unknown"
        self = ToxicLevel(rawValue: raw) ?? .unknown
    }

    /// Für die Gift-Ampel: alles außer „ungiftig“ zählt als Warnung.
    var warns: Bool { self != .safe }
}

struct Toxicity: Codable, Equatable {
    var humans: ToxicLevel
    var dogs: ToxicLevel
    var cats: ToxicLevel
    /// Was passiert, in einem Satz (z. B. „Saft reizt Mund und Rachen“).
    var note: String
    /// Quelle der Einstufung (z. B. ASPCA, Giftinformationszentrum).
    var source: String

    static let unknown = Toxicity(humans: .unknown, dogs: .unknown, cats: .unknown, note: "", source: "")

    init(humans: ToxicLevel, dogs: ToxicLevel, cats: ToxicLevel, note: String, source: String) {
        self.humans = humans
        self.dogs = dogs
        self.cats = cats
        self.note = note
        self.source = source
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        humans = (try? c.decode(ToxicLevel.self, forKey: .humans)) ?? .unknown
        dogs = (try? c.decode(ToxicLevel.self, forKey: .dogs)) ?? .unknown
        cats = (try? c.decode(ToxicLevel.self, forKey: .cats)) ?? .unknown
        note = (try? c.decode(String.self, forKey: .note)) ?? ""
        source = (try? c.decode(String.self, forKey: .source)) ?? ""
    }
}

struct Care: Codable, Equatable {
    /// Gießabstand in Tagen (Durchschnitt; 0 = nicht gießen, z. B. Wildpflanze).
    var waterEveryDays: Int
    var water: String
    var light: String
    var soil: String
    var temperature: String
    var fertilize: String
    /// Düngeabstand in Tagen (0 = nicht düngen / unbekannt), Prüfung 22.12. Blattkunde-P7.
    var fertilizeEveryDays: Int = 0
    /// Lichtbedarf 0–4, dieselbe Skala wie der Lichtmesser (`LightMath.level`) und die Anweisung an die KI: 0 dunkel, 1 Schatten,
    /// 2 hell ohne direkte Sonne, 3 etwas direkte Sonne, 4 volle Sonne; -1 = unbekannt.
    var lightLevel: Int = -1

    enum CodingKeys: String, CodingKey {
        case waterEveryDays = "water_every_days", water, light, soil, temperature, fertilize
        case fertilizeEveryDays = "fertilize_every_days", lightLevel = "light_level"
    }

    static let empty = Care(waterEveryDays: 0, water: "", light: "", soil: "", temperature: "", fertilize: "")

    init(waterEveryDays: Int, water: String, light: String, soil: String, temperature: String, fertilize: String,
         fertilizeEveryDays: Int = 0, lightLevel: Int = -1) {
        self.fertilizeEveryDays = fertilizeEveryDays
        self.lightLevel = lightLevel
        self.waterEveryDays = waterEveryDays
        self.water = water
        self.light = light
        self.soil = soil
        self.temperature = temperature
        self.fertilize = fertilize
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        waterEveryDays = min(max((try? c.decode(Int.self, forKey: .waterEveryDays)) ?? 0, 0), 60)
        water = (try? c.decode(String.self, forKey: .water)) ?? ""
        light = (try? c.decode(String.self, forKey: .light)) ?? ""
        soil = (try? c.decode(String.self, forKey: .soil)) ?? ""
        temperature = (try? c.decode(String.self, forKey: .temperature)) ?? ""
        fertilize = (try? c.decode(String.self, forKey: .fertilize)) ?? ""
        fertilizeEveryDays = min(max((try? c.decode(Int.self, forKey: .fertilizeEveryDays)) ?? 0, 0), 120)
        let level = (try? c.decode(Int.self, forKey: .lightLevel)) ?? -1
        lightLevel = (0...4).contains(level) ? level : -1
    }
}

struct Lookalike: Codable, Equatable, Hashable {
    var commonName: String
    var botanicalName: String
    /// Der eine Unterschied, an dem man sie auseinanderhält.
    var difference: String

    enum CodingKeys: String, CodingKey {
        case commonName = "common_name", botanicalName = "botanical_name", difference
    }
}

/// Antwort der KI beim Bestimmen (Proxy: recipes/pflanzen.ts).
/// Felder fehlertolerant: Die Demo-Datei enthält zugleich die Felder der Diagnose (ein Beispiel für beide Abläufe).
struct PlantID: Codable, Equatable {
    var isPlant: Bool
    var isFungus: Bool
    var commonName: String
    var botanicalName: String
    var family: String
    /// "high", "medium", "low"
    var confidence: String
    /// Welcher Teil die Bestimmung sicherer machen würde: none, flower, leaf_underside, whole_plant, bark, fruit.
    var needMore: String
    /// 2–4 Merkmale, an denen die Pflanze erkannt wurde (nummeriert).
    var features: [String]
    var lookalikes: [Lookalike]
    var toxicity: Toxicity
    var care: Care
    /// houseplant, garden, wild, tree, other
    var kind: String
    var tip: String

    enum CodingKeys: String, CodingKey {
        case isPlant = "is_plant", isFungus = "is_fungus", commonName = "common_name", botanicalName = "botanical_name",
             family, confidence, needMore = "need_more", features, lookalikes, toxicity, care, kind, tip
    }

    init(isPlant: Bool, isFungus: Bool = false, commonName: String, botanicalName: String, family: String = "",
         confidence: String, needMore: String = "none", features: [String] = [], lookalikes: [Lookalike] = [],
         toxicity: Toxicity = .unknown, care: Care = .empty, kind: String = "other", tip: String = "") {
        self.isPlant = isPlant
        self.isFungus = isFungus
        self.commonName = commonName
        self.botanicalName = botanicalName
        self.family = family
        self.confidence = confidence
        self.needMore = needMore
        self.features = features
        self.lookalikes = lookalikes
        self.toxicity = toxicity
        self.care = care
        self.kind = kind
        self.tip = tip
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        isPlant = (try? c.decode(Bool.self, forKey: .isPlant)) ?? false
        isFungus = (try? c.decode(Bool.self, forKey: .isFungus)) ?? false
        commonName = (try? c.decode(String.self, forKey: .commonName)) ?? ""
        botanicalName = (try? c.decode(String.self, forKey: .botanicalName)) ?? ""
        family = (try? c.decode(String.self, forKey: .family)) ?? ""
        let level = (try? c.decode(String.self, forKey: .confidence)) ?? "low"
        confidence = ["high", "medium", "low"].contains(level) ? level : "low"
        needMore = (try? c.decode(String.self, forKey: .needMore)) ?? "none"
        features = Array(((try? c.decode([String].self, forKey: .features)) ?? []).prefix(4))
        lookalikes = Array(((try? c.decode([Lookalike].self, forKey: .lookalikes)) ?? []).prefix(2))
        toxicity = (try? c.decode(Toxicity.self, forKey: .toxicity)) ?? .unknown
        care = (try? c.decode(Care.self, forKey: .care)) ?? .empty
        kind = (try? c.decode(String.self, forKey: .kind)) ?? "other"
        tip = (try? c.decode(String.self, forKey: .tip)) ?? ""
    }

    /// Brauchbar: eine Pflanze (kein Pilz) mit Namen. Nur dann zählt die Bestimmung.
    var isUsable: Bool { isPlant && !isFungus && !commonName.isEmpty && !isArtificial }

    /// Sicherheitsstufe 1–3 (für die drei Balken).
    var confidenceLevel: Int {
        switch confidence {
        case "high": return 3
        case "medium": return 2
        default: return 1
        }
    }

    /// Unter „sicher“ bittet die App immer um ein weiteres Foto (Soll V1), auch wenn die KI keinen Teil nennt.
    var asksForMorePhotos: Bool { confidence != "high" }

    /// Gift-Angabe, wie die App sie zeigt: „ungiftig“ steht nur bei sicherer Bestimmung und ohne Widerspruch zwischen Stufen, Satz und
    /// Quelle. Sonst könnte ein giftiger Doppelgänger als harmlos gelten; dann heißt es „unbekannt“.
    var shownToxicity: Toxicity {
        var shown = toxicity
        if hidesReassurance {
            func careful(_ level: ToxicLevel) -> ToxicLevel { level == .safe ? .unknown : level }
            shown.humans = careful(toxicity.humans)
            shown.dogs = careful(toxicity.dogs)
            shown.cats = careful(toxicity.cats)
        }
        // Unsicher bestimmt: kein freier Satz der KI zur Giftigkeit, nur der feste der App (`cautionKey`).
        shown.note = isCertain ? PlantText.shown(toxicity.note, .note(allSafe: shown.isAllSafe)) : ""
        shown.source = isCertain ? PlantText.shown(toxicity.source, .source(allSafe: shown.isAllSafe)) : ""
        return shown
    }

    /// Wurde ein „ungiftig“ zurückgehalten? Dann erklärt das Ergebnis, warum.
    var withholdsSafe: Bool {
        let shown = shownToxicity
        return shown.humans != toxicity.humans || shown.dogs != toxicity.dogs || shown.cats != toxicity.cats
    }
}

struct Cause: Codable, Equatable, Hashable {
    var title: String
    /// "high", "medium", "low"
    var likelihood: String
    /// Woran man es prüft.
    var check: String

    var level: Int {
        switch likelihood {
        case "high": return 3
        case "medium": return 2
        default: return 1
        }
    }
}

/// Befallene Stelle im ersten Foto: Mitte und Halbmesser als Anteil (0…1), der Halbmesser zählt an der Bildbreite. Ungefähr, wie die KI sie sieht.
struct DamageSpot: Codable, Equatable {
    var x: Double
    var y: Double
    var r: Double

    /// Unbrauchbare Angaben (außerhalb des Fotos, Größe 0) ergeben keine Markierung.
    var checked: DamageSpot? {
        guard (0...1).contains(x), (0...1).contains(y), r > 0, r <= 1 else { return nil }
        return DamageSpot(x: x, y: y, r: min(max(r, 0.06), 0.3))
    }
}

/// Antwort der KI beim Pflanzen-Doktor (Proxy: recipes/pflanzen-doktor.ts).
struct Diagnosis: Codable, Equatable {
    var isPlant: Bool
    var plantName: String
    /// Kurzer Titel des Problems („Gelbe Blätter, braune Ränder“).
    var problem: String
    /// Das eine, das jetzt hilft.
    var quickFix: String
    var causes: [Cause]
    var steps: [String]
    /// Nach wie vielen Tagen ein Kontrollfoto sinnvoll ist (3–30).
    var recheckDays: Int
    /// "healthy", "mild", "serious"
    var severity: String
    var tip: String
    /// Wo der Schaden sitzt; `nil` = keine Markierung (gesund, unklar oder ältere Antwort).
    var spot: DamageSpot?

    enum CodingKeys: String, CodingKey {
        case isPlant = "is_plant", plantName = "plant_name", problem, quickFix = "quick_fix", causes, steps,
             recheckDays = "recheck_days", severity, tip, spot
    }

    init(isPlant: Bool, plantName: String, problem: String, quickFix: String, causes: [Cause], steps: [String],
         recheckDays: Int, severity: String, tip: String = "", spot: DamageSpot? = nil) {
        self.isPlant = isPlant
        self.plantName = plantName
        self.problem = problem
        self.quickFix = quickFix
        self.causes = causes
        self.steps = steps
        self.recheckDays = recheckDays
        self.severity = severity
        self.tip = tip
        self.spot = spot
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        isPlant = (try? c.decode(Bool.self, forKey: .isPlant)) ?? false
        plantName = (try? c.decode(String.self, forKey: .plantName)) ?? ""
        problem = (try? c.decode(String.self, forKey: .problem)) ?? ""
        quickFix = (try? c.decode(String.self, forKey: .quickFix)) ?? ""
        let raw = (try? c.decode([Cause].self, forKey: .causes)) ?? []
        causes = Array(raw.sorted { $0.level > $1.level }.prefix(3))
        steps = Array(((try? c.decode([String].self, forKey: .steps)) ?? []).prefix(6))
        recheckDays = min(max((try? c.decode(Int.self, forKey: .recheckDays)) ?? 7, 3), 30)
        severity = (try? c.decode(String.self, forKey: .severity)) ?? "mild"
        tip = (try? c.decode(String.self, forKey: .tip)) ?? ""
        spot = severity == "healthy" ? nil : (try? c.decode(DamageSpot.self, forKey: .spot))?.checked
    }

    var isUsable: Bool { isPlant && !isArtificial && (!causes.isEmpty || severity == "healthy") }

    /// Name für Überschriften und Mitteilungen; ohne erkannten Namen „Ihre Pflanze“.
    var shownName: String {
        let name = plantName.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? T("plant.generic") : name
    }
}

/// Herbar-Beleg: jede gesicherte Bestimmung mit fortlaufender Nummer (nur auf dem Gerät).
@Model
final class Specimen {
    var number: Int = 0
    var createdAt: Date = Date()
    @Attribute(.externalStorage) var photo: Data?
    var analysisData: Data?
    /// Im Garten (mit Gieß-Plan) oder nur im Herbar.
    var inGarden: Bool = false
    /// Eigener Gießabstand (Tage). 0 = Vorschlag der KI, -1 = bewusst keiner.
    var waterEveryDaysOverride: Int = 0
    var lastWatered: Date?
    /// Eigener Name („Monstera im Flur“), leer = Name aus der Bestimmung.
    var nickname: String = ""
    var place: String = ""
    /// Pflegeverlauf (Blattkunde-P7): Gieß- und Düngetage, als JSON gespeichert, damit ältere Daten ohne Umbau weiterlaufen.
    var careLogData: Data?
    var lastFertilized: Date?
    /// Eigener Düngeabstand (Tage). 0 = Vorschlag der KI, -1 = bewusst keiner.
    var fertilizeEveryDaysOverride: Int = 0
    /// Seit wann im Garten: Ab hier zählt der Gießplan, solange noch nie „gegossen“ abgehakt wurde.
    var gardenSince: Date?
    /// Spätere Fotos derselben Pflanze (`FollowUp`-Liste), nur auf dem Gerät.
    @Attribute(.externalStorage) var laterPhotosData: Data?
    /// Das jüngste davon einzeln, damit Start und Garten nicht die ganze Liste lesen.
    @Attribute(.externalStorage) var latestPhoto: Data?

    init(number: Int, analysis: PlantID, photo: Data?, inGarden: Bool, createdAt: Date = .now) {
        self.number = number
        self.createdAt = createdAt
        self.photo = photo
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.inGarden = inGarden
        // Nicht als „gegossen“ eintragen: Das hat niemand getan. Der Plan zählt ab dem Tag im Garten.
        self.gardenSince = inGarden ? createdAt : nil
    }

    /// Von Hand angelegt, ohne Bestimmung: nur eigenes Foto, eigener Name und eigener Gießabstand. Keine Pflege- und keine Giftangaben und
    /// kein Beleg im Herbar (Nummer 0).
    init(ownName: String, photo: Data?, waterEveryDays: Int, createdAt: Date = .now) {
        self.number = 0
        self.createdAt = createdAt
        self.photo = photo
        self.analysisData = nil
        self.nickname = ownName.trimmingCharacters(in: .whitespacesAndNewlines)
        self.waterEveryDaysOverride = waterEveryDays > 0 ? waterEveryDays : -1
        self.inGarden = true
        self.gardenSince = createdAt
    }

    /// Gibt es eine Bestimmung? Ohne sie weiß die App nichts über Giftigkeit und Pflege und darf auch nichts darüber andeuten.
    var isIdentified: Bool { analysisData != nil }

    /// So sieht die Pflanze jetzt aus: das neueste Foto, sonst das erste. Das Herbar behält immer das erste.
    var currentPhoto: Data? { latestPhoto ?? photo }

    var laterPhotos: [FollowUp] {
        get { laterPhotosData.flatMap { try? PropertyListDecoder().decode([FollowUp].self, from: $0) } ?? [] }
        set {
            let sorted = newValue.sorted { $0.date < $1.date }
            let encoder = PropertyListEncoder()
            encoder.outputFormat = .binary
            laterPhotosData = sorted.isEmpty ? nil : try? encoder.encode(sorted)
            latestPhoto = sorted.last?.photo
        }
    }

    /// Alle Fotos mit Datum, das erste zuerst.
    var photoHistory: [FollowUp] {
        (photo.map { [FollowUp(date: createdAt, photo: $0)] } ?? []) + laterPhotos
    }

    var analysis: PlantID? { analysisData.flatMap { try? JSONDecoder().decode(PlantID.self, from: $0) } }

    var displayName: String {
        let own = nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        return own.isEmpty ? (analysis?.commonName ?? T("plant.generic")) : own
    }

    var waterEveryDays: Int {
        waterEveryDaysOverride == 0 ? (analysis?.care.waterEveryDays ?? 0) : max(waterEveryDaysOverride, 0)
    }

    var fertilizeEveryDays: Int {
        fertilizeEveryDaysOverride == 0 ? (analysis?.care.fertilizeEveryDays ?? 0) : max(fertilizeEveryDaysOverride, 0)
    }

    /// Winterpause gilt nur für den Vorschlag der App; wer selbst einen Abstand wählt, bestimmt auch über den Winter.
    var pausesFeedingInWinter: Bool { fertilizeEveryDaysOverride == 0 }

    /// Auch der Gießabstand der App gilt nur für den Sommer; ein selbst gewählter gilt das ganze Jahr.
    var watersLessInWinter: Bool { waterEveryDaysOverride == 0 }

    /// Beim ersten Sichern angegeben, wann zuletzt gegossen wurde: Der Plan zählt ab diesem Tag, nicht ab heute.
    func begin(lastWatered date: Date) {
        gardenSince = date
        // Steht im Verlauf schon ein jüngeres Gießen, gilt das; gelöscht wird nichts.
        guard date > (lastWatered ?? .distantPast) else { return }
        lastWatered = date
        careLog.append(CareEvent(kind: .water, date: date))
    }

    func begin(wateredDaysAgo days: Int, now: Date = .now) {
        begin(lastWatered: Calendar.current.date(byAdding: .day, value: -days, to: now) ?? now)
    }

    /// Ab wann der Gießabstand zählt: letztes Gießen. War die Pflanze danach lange nicht im Garten, zählt der Tag der Rückkehr.
    var waterAnchor: Date {
        guard let lastWatered else { return gardenSince ?? createdAt }
        if let gardenSince, let due = Watering.wateringDue(anchor: lastWatered, everyDays: waterEveryDays, seasonal: watersLessInWinter), due < gardenSince {
            return gardenSince
        }
        return lastWatered
    }

    var fertilizeAnchor: Date { lastFertilized ?? gardenSince ?? createdAt }

    /// In den Garten nehmen (Plan beginnt heute) oder herausnehmen.
    func setInGarden(_ on: Bool, at date: Date = .now) {
        guard on != inGarden else { return }
        inGarden = on
        if on { gardenSince = date }
    }

    var careLog: [CareEvent] {
        get { careLogData.flatMap { try? JSONDecoder().decode([CareEvent].self, from: $0) } ?? [] }
        set { careLogData = try? JSONEncoder().encode(Array(newValue.sorted { $0.date > $1.date }.prefix(200))) }
    }
}

/// Ein Eintrag im Pflegeverlauf.
struct CareEvent: Codable, Equatable, Identifiable {
    enum Kind: String, Codable { case water, fertilize }
    var kind: Kind
    var date: Date
    var id: String { "\(kind.rawValue)-\(date.timeIntervalSince1970)" }
}

/// Ein späteres Foto mit Datum: Kontrollfoto eines Falls oder neues Foto einer Pflanze.
struct FollowUp: Codable, Equatable {
    var date: Date
    var photo: Data
    /// Was sich seit dem letzten Foto verändert hat, in den Worten des Nutzers; wird zur Überschrift des Falls.
    var note: String?
}

/// Fall des Pflanzen-Doktors mit Nachkontrolle.
@Model
final class DoctorCase {
    var number: Int = 0
    var createdAt: Date = Date()
    @Attribute(.externalStorage) var photo: Data?
    var diagnosisData: Data?
    var recheckAt: Date?
    var closedAt: Date?
    /// Einzelnes Kontrollfoto aus der ersten Fassung (Blattkunde-P5); neue Fotos stehen in `followUpsData`.
    @Attribute(.externalStorage) var followUpPhoto: Data?
    var followUpAt: Date?
    /// Abgehakte Schritte (Nummern, durch Komma getrennt), Blattkunde-D6.
    var doneStepsRaw: String = ""

    /// Alle Kontrollfotos mit Datum (ältestes zuerst); jedes neue kommt dazu, keins überschreibt ein anderes.
    @Attribute(.externalStorage) var followUpsData: Data?

    var followUps: [FollowUp] {
        get {
            if let followUpsData, let list = try? PropertyListDecoder().decode([FollowUp].self, from: followUpsData) { return list }
            if let followUpPhoto { return [FollowUp(date: followUpAt ?? createdAt, photo: followUpPhoto)] }
            return []
        }
        set {
            let encoder = PropertyListEncoder()
            encoder.outputFormat = .binary
            followUpsData = try? encoder.encode(newValue.sorted { $0.date < $1.date })
        }
    }

    /// Kontrollfoto ablegen; die nächste Nachkontrolle rückt um denselben Abstand weiter.
    func addFollowUp(photo: Data, note: String? = nil, at date: Date = .now, calendar: Calendar = TextLanguage.calendar) {
        followUps.append(FollowUp(date: date, photo: photo, note: note))
        recheckAt = calendar.date(byAdding: .day, value: diagnosis?.recheckDays ?? 7, to: date)
    }

    /// Satz zum neuesten Kontrollfoto; leer = keiner.
    func describeLatest(_ text: String) {
        var list = followUps
        guard !list.isEmpty else { return }
        let words = String(text.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        list[list.count - 1].note = words.isEmpty ? nil : words
        followUps = list
    }

    /// Ist die Nachkontrolle heute oder schon länger fällig?
    func isRecheckDue(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Bool {
        guard isOpen, let recheckAt else { return false }
        return calendar.startOfDay(for: recheckAt) <= calendar.startOfDay(for: now)
    }

    /// Kennung der Mitteilung zur Nachkontrolle.
    static func reminderID(_ number: Int) -> String { "pflanzen.recheck.\(number)" }

    var doneSteps: Set<Int> {
        get { Set(doneStepsRaw.split(separator: ",").compactMap { Int($0) }) }
        set { doneStepsRaw = newValue.sorted().map(String.init).joined(separator: ",") }
    }

    init(number: Int, diagnosis: Diagnosis, photo: Data?, createdAt: Date = .now) {
        self.number = number
        self.createdAt = createdAt
        self.photo = photo
        self.diagnosisData = try? JSONEncoder().encode(diagnosis)
        self.recheckAt = Calendar.current.date(byAdding: .day, value: diagnosis.recheckDays, to: createdAt)
    }

    var diagnosis: Diagnosis? { diagnosisData.flatMap { try? JSONDecoder().decode(Diagnosis.self, from: $0) } }
    var isOpen: Bool { closedAt == nil }
}

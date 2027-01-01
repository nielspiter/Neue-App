import Foundation
import SwiftData
import PhotoCore

// MARK: - Antwort der KI (Proxy-Rezept `smile`)

/// Einschätzung eines Lächel-Fotos. Feldnamen wie im JSON-Schema des Proxys (snake_case).
struct SmileAnalysis: Codable, Equatable, Sendable {
    struct PhotoInfo: Codable, Equatable, Sendable {
        var lighting: String
        var whiteReference: String
        var angleOk: Bool
        var tip: String

        enum CodingKeys: String, CodingKey {
            case lighting, tip
            case whiteReference = "white_reference"
            case angleOk = "angle_ok"
        }
    }

    struct ShadeInfo: Codable, Equatable, Sendable {
        var nearest: String
        var lighterBound: String
        var darkerBound: String
        var tone: String
        var even: Bool
        var evenNote: String

        enum CodingKeys: String, CodingKey {
            case nearest, tone, even
            case lighterBound = "lighter_bound"
            case darkerBound = "darker_bound"
            case evenNote = "even_note"
        }
    }

    struct Stain: Codable, Equatable, Sendable, Hashable {
        var kind: String
        var location: String

        enum CodingKeys: String, CodingKey {
            case kind
            case location = "where"
        }
    }

    struct DentistHint: Codable, Equatable, Sendable {
        var suggested: Bool
        var reason: String
    }

    /// Ja/Nein der KI, ob sich die Zahnfarbe beurteilen lässt (für die Testfotos). Fehlt bei älteren Antworten.
    var assessable: Bool?
    var teethVisible: String
    var photo: PhotoInfo
    var shade: ShadeInfo
    var stains: [Stain]
    var careTips: [String]
    var checkWithDentist: DentistHint
    var confidence: String
    var note: String

    enum CodingKeys: String, CodingKey {
        case photo, shade, stains, confidence, note, assessable
        case teethVisible = "teeth_visible"
        case careTips = "care_tips"
        case checkWithDentist = "check_with_dentist"
    }

    /// Unbrauchbar, wenn keine Zähne zu sehen sind: kostet keine Gratis-Auswertung.
    var isUsable: Bool { teethVisible != "none" && assessable != false }

    /// Mit Blitz, zu dunkel oder überbelichtet zählt das Foto nicht und kostet deshalb auch keine Gratis-Auswertung.
    var costsFreeScan: Bool { isUsable && !["flash", "too_dark", "too_bright"].contains(photo.lighting) }

    /// Stufe 1 (hellste) bis 16 (dunkelste), auf dem iPhone aus dem Farbton berechnet.
    var stage: Int { ShadeScale.stage(of: shade.nearest) }

    /// Spanne, sauber sortiert und mindestens die Stufe selbst enthaltend.
    var stageRange: ClosedRange<Int> {
        let low = min(ShadeScale.stage(of: shade.lighterBound), stage)
        let high = max(ShadeScale.stage(of: shade.darkerBound), stage)
        return low...high
    }

    var conditions: PhotoConditions { PhotoConditions(photo: photo, teethVisible: teethVisible) }

    var visibleStains: [Stain] { stains.filter { $0.kind != "none_visible" } }

    /// Sicherheitsstufe, auf dem iPhone gedeckelt: höchstens „mittel“, solange mit Testfotos nicht gemessen ist, wie
    /// stark anderes Licht die Stufe verschiebt (Gegenprüfung 28.11.). Bei Blitz oder halb verdeckten Zähnen „unsicher“.
    var trustLevel: Confidence {
        let ai = Confidence(confidence)
        let c = conditions
        if ["flash", "too_bright"].contains(c.lighting) || !c.fullView { return .low }
        return ai == .high ? .medium : ai
    }
}

// MARK: - Farbskala (auf dem Gerät)

/// Die klassische 16er-Zahnfarbskala, nach Helligkeit geordnet. Gleiche Reihenfolge wie im Proxy-Rezept.
enum ShadeScale {
    static let codes = ["B1", "A1", "B2", "D2", "A2", "C1", "C2", "D4", "A3", "D3", "B3", "A3.5", "B4", "C3", "A4", "C4"]
    static let count = 16

    /// Unbekannte Werte landen in der Mitte der hellen Hälfte (A2), statt einen Fehler zu zeigen.
    static func stage(of code: String) -> Int {
        let clean = code.trimmingCharacters(in: .whitespaces).uppercased()
        return (codes.firstIndex(of: clean) ?? 4) + 1
    }

    /// Grobe Gruppe 1 (sehr hell) bis 4 (dunkler) aus je vier Stufen. Ein Handyfoto trifft die feine Stufe oft nicht
    /// (Studie: nur rund 58 % Treffer bei der Helligkeit), deshalb steht die Gruppe groß und die Stufe klein.
    static func group(of stage: Int) -> Int {
        (min(max(stage, 1), count) - 1) / 4 + 1
    }

    static func code(of stage: Int) -> String {
        codes[min(max(stage, 1), count) - 1]
    }

    /// Ungefähre Farbe der Stufe für die Leiste (nur Darstellung, keine Messung).
    static func color(of stage: Int) -> (red: Double, green: Double, blue: Double) {
        let t = Double(min(max(stage, 1), count) - 1) / Double(count - 1)
        // von fast weiß (1) zu warmem Elfenbein-Braun (16)
        return (red: 0.98 - 0.16 * t, green: 0.97 - 0.27 * t, blue: 0.93 - 0.42 * t)
    }
}

// MARK: - Aufnahmebedingungen und Vergleichbarkeit (auf dem Gerät)

/// Wie gut sich ein Foto mit anderen vergleichen lässt. Nur gut vergleichbare Fotos zeigen echte Veränderungen.
enum Comparability: String, Codable, Sendable, CaseIterable {
    case good, fair, poor

    var level: Int {
        switch self {
        case .good: return 3
        case .fair: return 2
        case .poor: return 1
        }
    }
}

struct PhotoConditions: Equatable, Sendable {
    var daylight: Bool
    var paper: Bool
    var straight: Bool
    var fullView: Bool
    var lighting: String

    init(photo: SmileAnalysis.PhotoInfo, teethVisible: String) {
        daylight = photo.lighting == "daylight"
        paper = photo.whiteReference == "paper_visible"
        straight = photo.angleOk
        fullView = teethVisible == "full"
        lighting = photo.lighting
    }

    /// Was gilt: die Einschätzung der KI und dazu die auf dem iPhone gemessene Lichtfarbe am Blatt.
    /// Gemessener Farbstich oder ein ausgebranntes Blatt: zählt nicht. Nicht gemessen heißt nicht neutral: höchstens „mittel“.
    func adjustedComparability(light: LightCheck.Result?) -> Comparability {
        let base = comparability
        guard base != .poor, paper else { return base }
        guard let light else { return .fair }
        return light.cast == .neutral ? base : .poor
    }

    /// Ohne die Messung am Blatt, nur nach der KI. Gut: Tageslicht, weißes Blatt, gerade, alle Frontzähne. Mittel: Tageslicht
    /// und alle Frontzähne. Alles andere (Farbstich, Blitz, zu dunkel, zu hell, gemischtes Licht, Zähne verdeckt) ist schwach und nie Teil
    /// eines Trends. Der Foto-Test vom 29.11. zeigte, dass dasselbe Foto warm und kalt eingefärbt eine andere Stufe ergibt.
    var comparability: Comparability {
        guard daylight, fullView else { return .poor }
        return paper && straight ? .good : .fair
    }
}

// MARK: - Veränderung zwischen zwei Fotos (auf dem Gerät)

/// Was ein Foto für den Vergleich hergibt.
struct ShadeReading: Equatable, Sendable {
    var stage: Int
    var quality: Comparability
    var date: Date
}

/// Wie weit die geschätzte Stufe eines einzelnen Fotos danebenliegen kann (Standardabweichung in Stufen).
///
/// Annahme, nicht gemessen: Eine Studie fand bei Handyfotos rund 58 % genaue Treffer bei der Helligkeit; das entspricht bei
/// zufälligen Fehlern etwa 0,6 Stufen. Wir nehmen vorsichtig das Doppelte (1,2), weil unsere KI eine andere ist, das Licht zu Hause
/// schwankt und der eigene Versuch vom 29.11. dasselbe Foto verschieden einstufte. Ohne gemessenes Blatt oder schräg fotografiert
/// gibt die KI eine etwa doppelt so breite Spanne an, darum 2,0. Mit Fotos bekannter Zahnfarbe zu ersetzen (SOLL.md, Freigabetest).
enum ShadeUncertainty {
    static func perPhoto(_ quality: Comparability) -> Double { quality == .good ? 1.2 : 2.0 }

    /// Kleinster Unterschied zwischen zwei Mitteln aus je zwei Fotos. Ist eines der vier nur mittel vergleichbar, gilt der größere.
    static func meanThreshold(allGood: Bool) -> Double { allGood ? 3.5 : 5 }
}

/// „Heller“ oder „dunkler“ erst ab vier zählenden Fotos und nur, wenn der Unterschied der Mittel größer ist als die angenommene
/// Unsicherheit. Sonst „kein sicherer Unterschied“, mit weniger Fotos „noch zu früh“. Zwei einzelne Fotos entscheiden nie.
enum ShadeTrend: Equatable, Sendable {
    case brighter(Int)
    case darker(Int)
    case withinNoise(Int)
    case notComparable
    /// So viele zählende Fotos fehlen noch bis zum Vergleich.
    case tooEarly(Int)

    /// Ab so vielen zählenden Fotos stehen je zwei am Anfang und am Ende.
    static let photosForMeans = 4

    /// So lange nach dem ersten zählenden Foto kann der Anfang noch besser werden.
    static let startPeriod: TimeInterval = 28 * 86_400

    /// Ergebnis über eine Reihe: die Aussage, das erste Foto des Anfangs und die beiden Mittel, aus denen sie folgt.
    struct Comparison: Equatable, Sendable {
        var trend: ShadeTrend
        /// Stelle in der Reihe (älteste zuerst).
        var start = 0
        var first = 0.0
        var last = 0.0
    }

    /// Aussage über eine ganze Reihe zählender Fotos, älteste zuerst. Ein einzelnes falsch geschätztes Foto verfälscht das Mittel
    /// aus zweien weniger. Genannt werden nur ganze Stufen, die voll erreicht sind. `nil` ohne Foto.
    ///
    /// Anfang sind die ersten zwei Fotos. Ergibt sich daraus nichts, weil eines nur mittel vergleichbar ist, zählen die ersten zwei
    /// guten der ersten vier Wochen. Dieser zweite Anfang kann nur etwas ergänzen: Er nimmt nie eine Aussage weg und widerspricht nie
    /// der Richtung, die der erste zeigt. So dreht ein späteres Foto das Urteil nicht nur deshalb um, weil der Anfang wechselt.
    /// `keepsStart`: für die Bilanz der Aufhellung, deren Anfang vor der Aufhellung liegen muss.
    static func compare(_ readings: [ShadeReading], keepsStart: Bool = false) -> Comparison? {
        guard !readings.isEmpty else { return nil }
        if readings.contains(where: { $0.quality == .poor }) { return Comparison(trend: .notComparable) }
        guard readings.count >= photosForMeans else { return Comparison(trend: .tooEarly(photosForMeans - readings.count)) }
        let usual = compare(readings, from: [0, 1])
        guard !usual.trend.isChange, !keepsStart, let good = goodStart(readings) else { return usual }
        let other = compare(readings, from: good)
        let isSameDirection = (usual.last - usual.first) * (other.last - other.first) >= 0
        return other.trend.isChange && isSameDirection ? other : usual
    }

    static func overall(_ readings: [ShadeReading], keepsStart: Bool = false) -> ShadeTrend? { compare(readings, keepsStart: keepsStart)?.trend }

    var isChange: Bool {
        switch self {
        case .brighter, .darker: return true
        case .withinNoise, .notComparable, .tooEarly: return false
        }
    }

    /// Die ersten zwei guten Fotos der ersten vier Wochen, wenn es andere als die ersten beiden sind. Nie eines der letzten zwei.
    private static func goodStart(_ readings: [ShadeReading]) -> [Int]? {
        let limit = readings[0].date.addingTimeInterval(startPeriod)
        let good = Array(readings.indices.dropLast(2).filter { (readings[$0].quality == .good) && (readings[$0].date < limit) }.prefix(2))
        return good.count == 2 && good != [0, 1] ? good : nil
    }

    private static func compare(_ readings: [ShadeReading], from start: [Int]) -> Comparison {
        let begin = start.map { readings[$0] }, end = Array(readings.suffix(2))
        func mean(_ pair: [ShadeReading]) -> Double { Double(pair.reduce(0) { $0 + $1.stage }) / Double(pair.count) }
        let first = mean(begin), last = mean(end), delta = last - first
        let trend: ShadeTrend
        if abs(delta) < ShadeUncertainty.meanThreshold(allGood: (begin + end).allSatisfy { $0.quality == .good }) {
            trend = .withinNoise(Int(delta.rounded(.awayFromZero)))
        } else {
            trend = delta < 0 ? .brighter(Int(-delta)) : .darker(Int(delta))
        }
        return Comparison(trend: trend, start: start[0], first: first, last: last)
    }
}

// MARK: - Gespeicherte Daten (nur auf dem iPhone)

@Model
final class SmileCheck {
    var id: UUID = UUID()
    var date: Date = Date.now
    @Attribute(.externalStorage) var photo: Data?
    var analysisData: Data = Data()
    var stage: Int = 5
    var lowStage: Int = 5
    var highStage: Int = 5
    var comparabilityRaw: String = Comparability.fair.rawValue
    /// Laufende Aufhellung zum Zeitpunkt des Fotos (`WhiteningMethod.rawValue`).
    var whiteningRaw: String = WhiteningMethod.none.rawValue
    /// Lichtfarbe, die das iPhone am Blatt gemessen hat (`LightCheck.Cast.rawValue`). `nil` = nicht messbar.
    var castRaw: String?
    var warmth: Double = 0
    /// Aufnahme, aus der das Ergebnis stammt: Neu eingeschätzt ersetzt es den Eintrag, statt ein zweites Mal im Verlauf zu liegen.
    var captureID: UUID?

    init(analysis: SmileAnalysis, photo: Data?, date: Date = .now, whitening: WhiteningMethod = .none,
         light: LightCheck.Result? = nil, captureID: UUID? = nil) {
        self.id = UUID()
        self.date = date
        self.photo = photo
        self.whiteningRaw = whitening.rawValue
        self.captureID = captureID
        apply(analysis, light: light)
    }

    /// Einschätzung eintragen, beim ersten Sichern und nach „Ergänzen und neu einschätzen“.
    func apply(_ analysis: SmileAnalysis, light: LightCheck.Result?) {
        analysisData = (try? JSONEncoder().encode(analysis)) ?? Data()
        stage = analysis.stage
        lowStage = analysis.stageRange.lowerBound
        highStage = analysis.stageRange.upperBound
        comparabilityRaw = analysis.conditions.adjustedComparability(light: light).rawValue
        castRaw = light?.cast.rawValue
        warmth = light?.warmth ?? 0
    }

    /// Die Messung am Blatt, wie sie beim Sichern galt: Der Verlauf nennt denselben Grund wie das Ergebnis.
    var light: LightCheck.Result? {
        castRaw.flatMap(LightCheck.Cast.init(rawValue:)).map { LightCheck.Result(warmth: warmth, cast: $0) }
    }

    /// Ältere Einträge können vertauschte Grenzen haben.
    var shadeRange: ClosedRange<Int> { lowStage...max(lowStage, highStage) }

    var reading: ShadeReading { ShadeReading(stage: stage, quality: comparability, date: date) }

    var analysis: SmileAnalysis? { try? JSONDecoder().decode(SmileAnalysis.self, from: analysisData) }
    var comparability: Comparability { Comparability(rawValue: comparabilityRaw) ?? .fair }
    var shadeCode: String { ShadeScale.code(of: stage) }

    /// Messlatte Nr. 37: Nur vergleichbare Fotos zählen in Kurve, Vergleich, Bilanz und Export als Verlaufswert.
    var countsInTrend: Bool { comparability != .poor }
}

/// Eine Grundmenge für alle Ansichten (Verlauf, Vergleich, Bilanz, Ergebnis, Export): nur Fotos, die nicht „kaum
/// vergleichbar“ sind. Reihenfolge bleibt erhalten.
enum TrendSet {
    static func comparable(_ checks: [SmileCheck]) -> [SmileCheck] { checks.filter(\.countsInTrend) }
}

/// Ein Eintrag im Färbe-Tagebuch (Kaffee, Tee, Rotwein ...).
@Model
final class StainEntry {
    var id: UUID = UUID()
    var date: Date = Date.now
    var kindRaw: String = StainKind.coffee.rawValue

    init(kind: StainKind, date: Date = .now) {
        self.id = UUID()
        self.kindRaw = kind.rawValue
        self.date = date
    }

    var kind: StainKind { StainKind(rawValue: kindRaw) ?? .coffee }
}

/// Lebensmittel und Gewohnheiten, die Zähne verfärben können, mit grober Färbe-Last (Erfahrungswerte, keine Messung).
enum StainKind: String, CaseIterable, Identifiable, Codable, Sendable {
    case coffee, tea, redWine = "red_wine", cola, smoking, berries

    var id: String { rawValue }

    var weight: Int {
        switch self {
        case .coffee, .tea: return 2
        case .redWine: return 3
        case .cola, .berries: return 1
        case .smoking: return 4
        }
    }

    var symbol: String {
        switch self {
        case .coffee: return "cup.and.saucer.fill"
        case .tea: return "mug.fill"
        case .redWine: return "wineglass.fill"
        case .cola: return "takeoutbag.and.cup.and.straw.fill"
        case .smoking: return "smoke.fill"
        case .berries: return "leaf.fill"
        }
    }

    var title: String { T("stain.\(rawValue)") }
    var tip: String { T("stain.\(rawValue).tip") }
}

/// Laufende Aufhellung. Die Erwartung dazu rechnet die App ehrlich auf dem Gerät.
enum WhiteningMethod: String, CaseIterable, Identifiable, Codable, Sendable {
    case none, toothpaste, homeKit = "home_kit", dentistHome = "dentist_home", inOffice = "in_office"

    var id: String { rawValue }
    var title: String { T("whitening.\(rawValue)") }
    var expectation: String { T("whitening.\(rawValue).expect") }
    var symbol: String {
        switch self {
        case .none: return "minus.circle"
        case .toothpaste: return "paintbrush.pointed.fill"
        case .homeKit: return "shippingbox.fill"
        case .dentistHome: return "cross.case.fill"
        case .inOffice: return "stethoscope"
        }
    }

    /// Für die KI: kurze englische Beschreibung.
    var aiName: String {
        switch self {
        case .none: return ""
        case .toothpaste: return "whitening toothpaste"
        case .homeKit: return "over-the-counter strips or gel"
        case .dentistHome: return "home bleaching supervised by a dentist"
        case .inOffice: return "in-office bleaching at the dentist"
        }
    }
}

/// Gelöscht? Nach dem Löschen darf niemand mehr Felder lesen oder schreiben (SwiftData stürzt sonst ab).
/// Ein Eintrag, der noch nie gespeichert war, gilt nicht als gelöscht: Seine Felder lassen sich lesen.
extension PersistentModel {
    var isGone: Bool { isDeleted || (modelContext == nil && persistentModelID.storeIdentifier != nil) }
}

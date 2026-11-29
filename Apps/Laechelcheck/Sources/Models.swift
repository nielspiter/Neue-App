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
        if c.lighting == "flash" || !c.fullView { return .low }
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

    /// Wie `comparability`, zusätzlich mit der auf dem iPhone gemessenen Lichtfarbe am Blatt:
    /// Ein deutlicher Farbstich macht aus „gut“ ein „mittel“.
    func adjustedComparability(light: LightCheck.Result?) -> Comparability {
        let base = comparability
        if base == .good, paper, let light, light.cast != .neutral { return .fair }
        return base
    }

    /// Gut: Tageslicht, weißes Blatt, gerade, alle Frontzähne. Mäßig: Tageslicht oder Blatt. Sonst schwach.
    /// Farbstich (zu warm, zu kalt) oder Blitz: immer schwach, also nie Teil eines Trends. Der Foto-Test vom 29.11.
    /// zeigte, dass dasselbe Foto warm und kalt eingefärbt eine andere Stufe ergibt.
    var comparability: Comparability {
        if ["too_warm", "too_cool", "flash"].contains(lighting) { return .poor }
        if daylight && paper && straight && fullView { return .good }
        if (daylight || paper) && lighting != "flash" && fullView { return .fair }
        return .poor
    }
}

// MARK: - Veränderung zwischen zwei Fotos (auf dem Gerät)

/// Meldet eine Veränderung erst, wenn sie größer ist als die übliche Schwankung zwischen Handyfotos.
enum ShadeTrend: Equatable, Sendable {
    case brighter(Int)
    case darker(Int)
    case withinNoise(Int)
    case notComparable

    /// Schwelle in Stufen: zwei bei zwei gut vergleichbaren Fotos, sonst drei.
    static func threshold(_ a: Comparability, _ b: Comparability) -> Int {
        (a == .good && b == .good) ? 2 : 3
    }

    static func between(previous: Int, previousQuality: Comparability, current: Int, currentQuality: Comparability) -> ShadeTrend {
        if previousQuality == .poor || currentQuality == .poor { return .notComparable }
        let delta = current - previous
        let limit = threshold(previousQuality, currentQuality)
        if abs(delta) < limit { return .withinNoise(delta) }
        return delta < 0 ? .brighter(-delta) : .darker(delta)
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

    init(analysis: SmileAnalysis, photo: Data?, date: Date = .now, whitening: WhiteningMethod = .none,
         comparability: Comparability? = nil) {
        self.id = UUID()
        self.date = date
        self.photo = photo
        self.analysisData = (try? JSONEncoder().encode(analysis)) ?? Data()
        self.stage = analysis.stage
        self.lowStage = analysis.stageRange.lowerBound
        self.highStage = analysis.stageRange.upperBound
        self.comparabilityRaw = (comparability ?? analysis.conditions.comparability).rawValue
        self.whiteningRaw = whitening.rawValue
    }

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

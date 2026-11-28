import Foundation
import SwiftData
import PhotoCore

// MARK: - Antwort der KI (Format im Proxy unter recipes/colortype.ts)

struct ColorAnalysis: Codable, Equatable {
    var kind: String
    var photo: PhotoCheck
    var face: FaceReading
    var garment: GarmentReading
    var tip: String

    /// Für den Farbtyp brauchbar: ein Gesicht mit gültigem Typ bei brauchbarem Licht. Bei schlechtem Licht oder
    /// Farbstich wird nicht geraten, sondern mit Tipp abgelehnt; das Foto kostet dann keine Gratis-Analyse.
    var isUsableFace: Bool { face.found && face.type != nil && !isPoorLight }
    var isPoorLight: Bool { photo.lighting == "poor" }
    /// Für die Anprobe brauchbar: ein Kleidungsstück mit mindestens einer lesbaren Farbe.
    var isUsableGarment: Bool { garment.found && !garment.hexColors.isEmpty }

    /// Aufgeräumt: Werte begrenzt, leere Farben entfernt, Listen gekürzt.
    var cleaned: ColorAnalysis {
        var copy = self
        copy.face.confidence = min(max(face.confidence, 0), 100)
        copy.face.lips = Array(face.lips.filter(\.isValid).prefix(4))
        copy.face.cheeks = Array(face.cheeks.filter(\.isValid).prefix(4))
        copy.face.eyeshadow = Array(face.eyeshadow.filter(\.isValid).prefix(4))
        copy.face.hairColors = Array(face.hairColors.filter { ColorMath.parseHex($0.hex) != nil }.prefix(4))
        copy.garment.score = min(max(garment.score, 0), 100)
        copy.garment.colors = Array(garment.colors.filter(\.isValid).prefix(3))
        copy.garment.pairWith = Array(garment.pairWith.filter(\.isValid).prefix(3))
        copy.photo.issues = Array(photo.issues.filter { !$0.isEmpty }.prefix(3))
        return copy
    }
}

struct PhotoCheck: Codable, Equatable {
    var lighting: String
    var issues: [String]
}

struct Swatch: Codable, Equatable, Hashable {
    var name: String
    var hex: String
    var value: UInt32? { ColorMath.parseHex(hex) }
    var isValid: Bool { value != nil }
}

struct HairColor: Codable, Equatable, Hashable {
    var name: String
    var hex: String
    var note: String
}

struct FaceReading: Codable, Equatable {
    var found: Bool
    var subtype: String
    var runnerUp: String
    var confidence: Int
    var undertone: String
    var depth: String
    var chroma: String
    var contrast: String
    var skin: String
    var eyes: String
    var hair: String
    var why: String
    var metal: String
    var lips: [Swatch]
    var cheeks: [Swatch]
    var eyeshadow: [Swatch]
    var makeupTip: String
    var hairColors: [HairColor]
    var hairTip: String

    enum CodingKeys: String, CodingKey {
        case found, subtype, confidence, undertone, depth, chroma, contrast, skin, eyes, hair, why, metal
        case lips, cheeks, eyeshadow
        case runnerUp = "runner_up", makeupTip = "makeup_tip", hairColors = "hair_colors", hairTip = "hair_tip"
    }

    var type: SeasonType? { SeasonType(rawValue: subtype) }
    var runnerUpType: SeasonType? {
        guard let other = SeasonType(rawValue: runnerUp), other.rawValue != subtype else { return nil }
        return other
    }
}

struct GarmentReading: Codable, Equatable {
    var found: Bool
    var item: String
    var colors: [Swatch]
    var pattern: String
    var verdict: String
    var score: Int
    var why: String
    var wearTip: String
    var pairWith: [Swatch]
    var better: Swatch

    enum CodingKeys: String, CodingKey {
        case found, item, colors, pattern, verdict, score, why, better
        case wearTip = "wear_tip", pairWith = "pair_with"
    }

    var hexColors: [UInt32] { colors.compactMap(\.value) }
    var verdictValue: Verdict { Verdict(rawValue: verdict) ?? .good }
}

/// Urteil zu einem Kleidungsstück.
enum Verdict: String, CaseIterable, Identifiable {
    case great, good, careful, avoid
    var id: String { rawValue }
    var title: String { T("verdict.\(rawValue)") }
    var symbol: String {
        switch self {
        case .great: return "heart.circle.fill"
        case .good: return "checkmark.circle.fill"
        case .careful: return "exclamationmark.circle.fill"
        case .avoid: return "xmark.circle.fill"
        }
    }
    var isMatch: Bool { self == .great || self == .good }
}

/// Was man mit dem geprüften Teil macht.
enum Decision: String, CaseIterable, Identifiable {
    case open, buy, skip, owned
    var id: String { rawValue }
    var title: String { T("decision.\(rawValue)") }
    var symbol: String {
        switch self {
        case .open: return "questionmark.circle"
        case .buy: return "bag.fill"
        case .skip: return "hand.raised.fill"
        case .owned: return "hanger"
        }
    }
}

// MARK: - Angaben aus dem Fragebogen (Hinweise für die KI und erste Einschätzung)

enum HairHint: String, CaseIterable, Identifiable {
    case ash, golden, lightBrown = "light_brown", darkBrown = "dark_brown", black, red, grey
    var id: String { rawValue }
    var title: String { T("hair.\(rawValue)") }
    /// Plus = eher warm, minus = eher kühl.
    var warmth: Int {
        switch self {
        case .ash, .grey, .black: return -1
        case .golden: return 1
        case .red: return 2
        case .lightBrown, .darkBrown: return 0
        }
    }
    var swatch: UInt32 {
        switch self {
        case .ash: return 0xCDBFA6
        case .golden: return 0xE1B866
        case .lightBrown: return 0xA0785A
        case .darkBrown: return 0x4E342E
        case .black: return 0x1B1B1B
        case .red: return 0xB5512B
        case .grey: return 0xB8B8B8
        }
    }
}

enum EyeHint: String, CaseIterable, Identifiable {
    case blueGrey = "blue_grey", green, hazel, lightBrown = "light_brown", darkBrown = "dark_brown"
    var id: String { rawValue }
    var title: String { T("eyes.\(rawValue)") }
    var warmth: Int {
        switch self {
        case .blueGrey: return -1
        case .green, .hazel, .lightBrown: return 1
        case .darkBrown: return 0
        }
    }
    var swatch: UInt32 {
        switch self {
        case .blueGrey: return 0x7E9BB5
        case .green: return 0x6E8B4E
        case .hazel: return 0x8E7340
        case .lightBrown: return 0xA0662F
        case .darkBrown: return 0x3E2A1E
        }
    }
}

enum VeinHint: String, CaseIterable, Identifiable {
    case blue, green, mixed
    var id: String { rawValue }
    var title: String { T("veins.\(rawValue)") }
    var warmth: Int {
        switch self {
        case .blue: return -2
        case .green: return 2
        case .mixed: return 0
        }
    }
}

enum SunHint: String, CaseIterable, Identifiable {
    case burns, burnsThenTans = "burns_then_tans", tans, rarely
    var id: String { rawValue }
    var title: String { T("sun.\(rawValue)") }
    var warmth: Int {
        switch self {
        case .burns: return -1
        case .burnsThenTans, .rarely: return 0
        case .tans: return 1
        }
    }
}

enum JewelryHint: String, CaseIterable, Identifiable {
    case gold, silver, both
    var id: String { rawValue }
    var title: String { T("jewelry.\(rawValue)") }
    var warmth: Int {
        switch self {
        case .gold: return 1
        case .silver: return -1
        case .both: return 0
        }
    }
}

enum Undertone: String {
    case warm, cool, neutral
    var title: String { T("undertone.\(rawValue)") }
}

/// Was die Nutzerin oder der Nutzer im Fragebogen über sich angegeben hat.
struct SelfHints: Equatable {
    var hair: HairHint?
    var eyes: EyeHint?
    var veins: VeinHint?
    var sun: SunHint?
    var jewelry: JewelryHint?

    init(hair: HairHint? = nil, eyes: EyeHint? = nil, veins: VeinHint? = nil, sun: SunHint? = nil, jewelry: JewelryHint? = nil) {
        self.hair = hair
        self.eyes = eyes
        self.veins = veins
        self.sun = sun
        self.jewelry = jewelry
    }

    init(answers: OnboardingAnswers) {
        hair = HairHint(rawValue: answers["hair"] ?? "")
        eyes = EyeHint(rawValue: answers["eyes"] ?? "")
        veins = VeinHint(rawValue: answers["veins"] ?? "")
        sun = SunHint(rawValue: answers["sun"] ?? "")
        jewelry = JewelryHint(rawValue: answers["jewelry"] ?? "")
    }

    /// Summe der Hinweise: positiv = warm, negativ = kühl.
    var warmthScore: Int {
        (hair?.warmth ?? 0) + (eyes?.warmth ?? 0) + (veins?.warmth ?? 0) + (sun?.warmth ?? 0) + (jewelry?.warmth ?? 0)
    }

    /// Erste Einschätzung nur aus den Antworten (das Foto entscheidet).
    var firstGuess: Undertone {
        switch warmthScore {
        case 2...: return .warm
        case ...(-2): return .cool
        default: return .neutral
        }
    }

    var hasAny: Bool { hair != nil || eyes != nil || veins != nil || sun != nil || jewelry != nil }

    /// Kurzer Text für die KI (höchstens 300 Zeichen erlaubt).
    var promptValue: String {
        var parts: [String] = []
        if let hair { parts.append("natural hair \(hair.rawValue.replacingOccurrences(of: "_", with: " "))") }
        if let eyes { parts.append("eyes \(eyes.rawValue.replacingOccurrences(of: "_", with: " "))") }
        if let veins { parts.append("wrist veins look \(veins.rawValue)") }
        if let sun { parts.append("in the sun: \(sun.rawValue.replacingOccurrences(of: "_", with: " "))") }
        if let jewelry { parts.append("prefers \(jewelry.rawValue) jewellery") }
        return parts.joined(separator: "; ")
    }
}

// MARK: - Gespeichert (nur auf dem iPhone). Das Selfie selbst wird nie gespeichert.

@Model
final class TypeReading {
    var date: Date = Date()
    /// Von der KI bestimmter Typ.
    var detectedRaw: String = SeasonType.softSummer.rawValue
    /// Typ, den man selbst gewählt hat (z. B. den zweitbesten); leer = der erkannte.
    var chosenRaw: String = ""
    var confidence: Int = 0
    var analysisData: Data?
    /// Nur wenn man es ausdrücklich will: Selfie für die Tücher-Probe, nur auf diesem iPhone.
    @Attribute(.externalStorage) var photo: Data?

    init(analysis: ColorAnalysis) {
        detectedRaw = analysis.face.subtype
        confidence = analysis.face.confidence
        analysisData = try? JSONEncoder().encode(analysis)
    }

    /// Nur für Nutzer, die ihren Typ schon kennen (ohne Foto).
    init(manual type: SeasonType) {
        detectedRaw = type.rawValue
        chosenRaw = type.rawValue
        confidence = 0
        analysisData = nil
    }

    var analysis: ColorAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(ColorAnalysis.self, from: $0) }
    }

    var type: SeasonType {
        SeasonType(rawValue: chosenRaw) ?? SeasonType(rawValue: detectedRaw) ?? .softSummer
    }

    var isManual: Bool { analysisData == nil }
    var isOverridden: Bool { !chosenRaw.isEmpty && chosenRaw != detectedRaw && !isManual }
}

@Model
final class GarmentCheck {
    var date: Date = Date()
    var item: String = ""
    var typeRaw: String = ""
    var verdictRaw: String = Verdict.good.rawValue
    var score: Int = 0
    var decisionRaw: String = Decision.open.rawValue
    var colorsHex: [String] = []
    var analysisData: Data?
    @Attribute(.externalStorage) var photo: Data?

    init(analysis: ColorAnalysis, type: SeasonType, photo: Data?) {
        item = analysis.garment.item
        typeRaw = type.rawValue
        verdictRaw = analysis.garment.verdictValue.rawValue
        score = analysis.garment.score
        colorsHex = analysis.garment.colors.map(\.hex)
        analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
    }

    var analysis: ColorAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(ColorAnalysis.self, from: $0) }
    }
    var verdict: Verdict { Verdict(rawValue: verdictRaw) ?? .good }
    var decision: Decision { Decision(rawValue: decisionRaw) ?? .open }
    var colors: [UInt32] { colorsHex.compactMap(ColorMath.parseHex) }
    var displayName: String { item.isEmpty ? T("check.unknown") : item }
}

// MARK: - Auswertungen (reine Rechenlogik, getestet)

enum ColorInsights {
    /// Typ festschreiben: Ein neues Selfie ändert den Typ nicht von selbst. Weicht es ab, bleibt der bisherige Typ
    /// gewählt, bis man selbst wechselt. Gibt den Typ zurück, der für die neue Bestimmung gelten soll (`nil` = erkannter Typ).
    static func lockedChoice(previous: SeasonType?, detected: SeasonType) -> SeasonType? {
        guard let previous, previous != detected else { return nil }
        return previous
    }

    /// Wie viele Selfies den Typ bestätigt haben (erkannter Typ gleich dem Typ).
    static func confirmations(_ readings: [TypeReading], for type: SeasonType) -> Int {
        readings.filter { !$0.isManual && $0.detectedRaw == type.rawValue }.count
    }

    /// Aktueller Farbtyp: die neueste Bestimmung.
    static func current(_ readings: [TypeReading]) -> TypeReading? {
        readings.max { $0.date < $1.date }
    }

    /// Anteil passender Teile (0 bis 1).
    static func matchShare(_ checks: [GarmentCheck]) -> Double {
        guard !checks.isEmpty else { return 0 }
        return Double(checks.filter { $0.verdict.isMatch }.count) / Double(checks.count)
    }

    /// Fehlkäufe vermieden: Teile mit "Vorsicht" oder "Lieber nicht", die man liegen gelassen hat.
    static func avoidedMistakes(_ checks: [GarmentCheck]) -> Int {
        checks.filter { !$0.verdict.isMatch && $0.decision == .skip }.count
    }

    /// Passende Funde: gekauft oder schon im Schrank, und das Urteil passt.
    static func goodFinds(_ checks: [GarmentCheck]) -> Int {
        checks.filter { $0.verdict.isMatch && ($0.decision == .buy || $0.decision == .owned) }.count
    }

    static func ownedCount(_ checks: [GarmentCheck]) -> Int {
        checks.filter { $0.decision == .owned }.count
    }

    /// Sicherheit in Worten.
    static func confidenceWord(_ value: Int) -> String {
        switch value {
        case 75...: return T("confidence.high")
        case 50..<75: return T("confidence.medium")
        default: return T("confidence.low")
        }
    }

    /// Liste der Checks nach Filter.
    static func filtered(_ checks: [GarmentCheck], by filter: CheckFilter) -> [GarmentCheck] {
        switch filter {
        case .all: return checks
        case .match: return checks.filter { $0.verdict.isMatch }
        case .careful: return checks.filter { !$0.verdict.isMatch }
        case .wardrobe: return checks.filter { $0.decision == .owned }
        }
    }

    /// Position auf einer Skala 0 bis 1 für die Merkmale.
    static func scale(_ value: String) -> Double {
        switch value {
        case "cool", "light", "soft", "low": return 0.12
        case "warm", "deep", "bright", "high": return 0.88
        default: return 0.5
        }
    }
}

enum CheckFilter: String, CaseIterable, Identifiable {
    case all, match, careful, wardrobe
    var id: String { rawValue }
    var title: String { T("filter.\(rawValue)") }
}

/// Analyse-Art: Selfie (Farbtyp) oder Kleidungsstück (Anprobe).
enum ScanMode: String, Identifiable {
    case face, garment
    var id: String { rawValue }
}

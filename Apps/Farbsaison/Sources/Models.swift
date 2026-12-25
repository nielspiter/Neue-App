import Foundation
import SwiftData
import CryptoKit
import UIKit
import PhotoCore

// MARK: - Antwort der KI (Format im Proxy unter recipes/colortype.ts)

struct ColorAnalysis: Codable, Equatable {
    var faceFound: Bool
    var lighting: String
    var lightingIssue: String
    var subtype: String
    var confidence: String
    var runnerUp: String
    var runnerUpConfidence: String
    var runnerUpDifference: String
    var undertone: String
    var depth: String
    var chroma: String
    var contrast: String
    var skin: String
    var eyes: String
    var hair: String
    var contrastNote: String
    var metal: String
    var why: String
    var tip: String

    enum CodingKeys: String, CodingKey {
        case subtype, confidence, undertone, depth, chroma, contrast, skin, eyes, hair, metal, why, tip, lighting
        case faceFound = "face_found", lightingIssue = "lighting_issue", runnerUp = "runner_up"
        case runnerUpConfidence = "runner_up_confidence", runnerUpDifference = "runner_up_difference"
        case contrastNote = "contrast_note"
    }

    var type: SeasonType? { SeasonType(rawValue: subtype) }
    var runnerUpType: SeasonType? {
        guard let other = SeasonType(rawValue: runnerUp), other.rawValue != subtype else { return nil }
        return other
    }

    /// Bei schlechtem Licht oder Farbstich wird nicht geraten, sondern mit Tipp abgelehnt.
    var isPoorLight: Bool { lighting == "poor" }
    /// Brauchbar: Gesicht, gültiger Typ, brauchbares Licht. Sonst kostet das Foto keine Gratis-Auswertung.
    var isUsable: Bool { faceFound && type != nil && !isPoorLight }
}

/// Sicherheitsstufe in Worten.
enum Certainty: String, Comparable {
    case low, medium, high
    var title: String { T("certainty.\(rawValue)") }
    private var rank: Int { self == .low ? 0 : self == .medium ? 1 : 2 }
    static func < (lhs: Certainty, rhs: Certainty) -> Bool { lhs.rank < rhs.rank }
}

// MARK: - Angaben aus dem Fragebogen (nur was das Ergebnis ändert)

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

enum DyedHint: String, CaseIterable, Identifiable {
    case natural, dyed
    var id: String { rawValue }
    var title: String { T("dyed.\(rawValue)") }
}

/// Augenfarbe: nicht im Fragebogen, nur zum Berichtigen, wenn die KI sie falsch erkannt hat (Messlatte A11).
enum EyeHint: String, CaseIterable, Identifiable {
    case blue, grey, green, hazel, lightBrown = "light_brown", darkBrown = "dark_brown"
    var id: String { rawValue }
    var title: String { T("eyes.\(rawValue)") }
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

enum Undertone: String {
    case warm, cool, neutral
    var title: String { T("undertone.\(rawValue)") }
}

/// Was man im Fragebogen über sich angegeben hat. Jederzeit im Profil berichtigbar.
struct SelfHints: Equatable {
    var hair: HairHint?
    var dyed: DyedHint?
    var sun: SunHint?
    var veins: VeinHint?
    var eyes: EyeHint?

    init(hair: HairHint? = nil, dyed: DyedHint? = nil, sun: SunHint? = nil, veins: VeinHint? = nil, eyes: EyeHint? = nil) {
        self.hair = hair
        self.dyed = dyed
        self.sun = sun
        self.veins = veins
        self.eyes = eyes
    }

    init(answers: OnboardingAnswers) {
        hair = HairHint(rawValue: answers["hair"] ?? "")
        dyed = DyedHint(rawValue: answers["dyed"] ?? "")
        sun = SunHint(rawValue: answers["sun"] ?? "")
        veins = VeinHint(rawValue: answers["veins"] ?? "")
        eyes = EyeHint(rawValue: answers["eyes"] ?? "")
    }

    /// Summe der Hinweise: positiv = warm, negativ = kühl.
    var warmthScore: Int { (hair?.warmth ?? 0) + (sun?.warmth ?? 0) + (veins?.warmth ?? 0) }

    /// Erste Richtung nur aus den Antworten (das Foto entscheidet).
    var firstGuess: Undertone {
        switch warmthScore {
        case 2...: return .warm
        case ...(-2): return .cool
        default: return .neutral
        }
    }

    var hasAny: Bool { hair != nil || dyed != nil || sun != nil || veins != nil || eyes != nil }

    /// Kurzer Text für die KI (höchstens 300 Zeichen erlaubt).
    var promptValue: String {
        var parts: [String] = []
        if let hair { parts.append("natural hair \(hair.rawValue.replacingOccurrences(of: "_", with: " "))") }
        if dyed == .dyed { parts.append("hair is dyed right now, judge with the natural colour") }
        if let sun { parts.append("in the sun: \(sun.rawValue.replacingOccurrences(of: "_", with: " "))") }
        if let veins { parts.append("wrist veins look \(veins.rawValue)") }
        if let eyes { parts.append("eyes are \(eyes.rawValue.replacingOccurrences(of: "_", with: " "))") }
        return parts.joined(separator: "; ")
    }

    func apply(to answers: inout OnboardingAnswers) {
        answers["hair"] = hair?.rawValue
        answers["dyed"] = dyed?.rawValue
        answers["sun"] = sun?.rawValue
        answers["veins"] = veins?.rawValue
        answers["eyes"] = eyes?.rawValue
    }
}

// MARK: - Gespeichert (nur auf dem iPhone). Das Selfie selbst wird nur auf ausdrücklichen Wunsch behalten.

@Model
final class TypeReading {
    var date: Date = Date()
    /// Von der KI bestimmter Typ.
    var detectedRaw: String = SeasonType.softSummer.rawValue
    /// Gültiger Typ, wenn er vom erkannten abweicht (festgeschrieben oder selbst gewählt); leer = der erkannte.
    var chosenRaw: String = ""
    var lighting: String = "good"
    /// Fingerabdruck des Fotos: Dasselbe Foto ergibt immer dasselbe Ergebnis.
    var photoHash: String = ""
    var analysisData: Data?
    @Attribute(.externalStorage) var photo: Data?

    init(analysis: ColorAnalysis, photoHash: String) {
        detectedRaw = analysis.subtype
        lighting = analysis.lighting
        self.photoHash = photoHash
        analysisData = try? JSONEncoder().encode(analysis)
    }

    /// Für Nutzer, die ihren Typ schon kennen (ohne Foto).
    init(manual type: SeasonType) {
        detectedRaw = type.rawValue
        chosenRaw = type.rawValue
        analysisData = nil
    }

    var analysis: ColorAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(ColorAnalysis.self, from: $0) }
    }

    var detected: SeasonType { SeasonType(rawValue: detectedRaw) ?? .softSummer }
    var type: SeasonType { SeasonType(rawValue: chosenRaw) ?? detected }
    var isManual: Bool { analysisData == nil }
    var differs: Bool { !isManual && type != detected }
}

// MARK: - Auswertungen (reine Rechenlogik, getestet)

enum ColorInsights {
    /// Typ festschreiben: Ein neues Selfie ändert den Typ nicht von selbst. Weicht es ab, bleibt der bisherige Typ
    /// gültig, bis man selbst wechselt. Gibt den Typ zurück, der gelten soll (`nil` = erkannter Typ).
    static func lockedChoice(previous: SeasonType?, detected: SeasonType) -> SeasonType? {
        guard let previous, previous != detected else { return nil }
        return previous
    }

    /// Wie viele verschiedene Selfies den Typ bestätigen (erkannter Typ gleich dem Typ, jedes Foto nur einmal).
    static func confirmations(_ readings: [TypeReading], for type: SeasonType) -> Int {
        let matching = readings.filter { !$0.isManual && $0.detectedRaw == type.rawValue }
        let hashed = Set(matching.map(\.photoHash).filter { !$0.isEmpty })
        return hashed.count + matching.filter { $0.photoHash.isEmpty }.count
    }

    /// Sicherheit: "hoch" erst, wenn mindestens zwei Selfies den Typ bestätigen (Messlatte A12).
    static func certainty(ai: String, confirmations: Int) -> Certainty {
        let base = Certainty(rawValue: ai) ?? .low
        if confirmations >= 3 { return .high }
        if confirmations >= 2 { return max(base, .medium) }
        return min(base, .medium)
    }

    /// Ein früheres Ergebnis für genau dasselbe Foto (gleicher Fingerabdruck).
    static func sameImage(_ hash: String, in readings: [TypeReading]) -> TypeReading? {
        guard !hash.isEmpty else { return nil }
        return readings.first { !$0.isManual && $0.photoHash == hash && $0.analysis != nil }
    }

    /// Fingerabdruck eines Bildes aus einer kleinen Fassung, damit dasselbe Foto wiedererkannt wird.
    /// Die eigenen Angaben gehören dazu: Nach einer Berichtigung wird dasselbe Foto neu ausgewertet.
    static func fingerprint(_ image: UIImage, hints: String = "") -> String {
        let small = ImagePrep.resized(image, maxSide: 64)
        guard var data = small.pngData() else { return "" }
        data.append(Data(hints.utf8))
        return SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }

    /// Sicherheit des gültigen Typs aus dem ganzen Verlauf (neueste Lesung zuerst).
    static func currentCertainty(_ readings: [TypeReading]) -> Certainty? {
        guard let current = readings.first?.type else { return nil }
        let ai = readings.first { !$0.isManual && $0.detected == current }?.analysis?.confidence ?? "low"
        return certainty(ai: ai, confirmations: confirmations(readings, for: current))
    }

    /// Letzte KI-Auswertung (für Nachbartyp und Merkmale).
    static func latestAnalysis(_ readings: [TypeReading]) -> ColorAnalysis? {
        readings.lazy.compactMap(\.analysis).first
    }

    /// Ein Satz zum Stand des gültigen Typs. Alle Folgeansichten (Farbpass, Export) nutzen genau diesen Satz,
    /// damit ein unbestätigter Typ nirgends als sicher erscheint (Messlatte Nr. 37).
    static func status(_ readings: [TypeReading]) -> String {
        guard let current = readings.first else { return T("status.none") }
        if current.isManual { return T("status.manual") }
        let count = confirmations(readings, for: current.type)
        let level = (currentCertainty(readings) ?? .low).title
        return count >= 2 ? T("status.confirmed", count, level) : T("status.open", level)
    }

    /// Verlauf als Tabelle zum Teilen (Semikolon getrennt, ohne Fotos).
    static func exportCSV(_ readings: [TypeReading]) -> String {
        var lines = readings.first.map { ["\(T("export.valid")): \($0.type.title) (\(status(readings)))"] } ?? []
        lines.append([T("export.date"), T("export.detected"), T("export.valid"), T("export.light"), T("export.certainty")].joined(separator: ";"))
        for reading in readings {
            let certainty = reading.analysis.map { (Certainty(rawValue: $0.confidence) ?? .low).title } ?? T("history.manual")
            lines.append([
                reading.date.formatted(date: .numeric, time: .omitted),
                reading.isManual ? T("history.manual") : reading.detected.title,
                reading.type.title,
                reading.isManual ? "" : T("lighting.\(reading.lighting)"),
                certainty
            ].joined(separator: ";"))
        }
        return lines.joined(separator: "\n")
    }

    /// Position auf einer Skala 0 bis 1 für die Merkmale.
    static func scale(_ value: String) -> Double {
        switch value {
        case "cool", "light", "soft", "low": return 0.12
        case "warm", "deep", "bright", "high": return 0.88
        default: return 0.5
        }
    }

    /// Nächster Schritt (Messlatte A14).
    static func nextStep(confirmations: Int, hasPhoto: Bool) -> NextStep {
        if confirmations < 2 { return .confirm }
        if !hasPhoto { return .drape }
        return .colors
    }
}

enum NextStep: String {
    case confirm, drape, colors
    var title: String { T("next.\(rawValue)") }
    var detail: String { T("next.\(rawValue).d") }
}

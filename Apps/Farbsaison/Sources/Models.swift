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

    /// Beispiel-Ergebnis (Vorschau ohne eingerichtete Auswertung, Bildschirmfotos) in der Sprache der App.
    static var example: ColorAnalysis {
        ColorAnalysis(
            faceFound: true, lighting: "good", lightingIssue: "", subtype: "soft_autumn", confidence: "medium",
            runnerUp: "soft_summer", runnerUpConfidence: "low", runnerUpDifference: T("demo.difference"),
            undertone: "warm", depth: "medium", chroma: "soft", contrast: "medium",
            skin: T("demo.skin"), eyes: T("demo.eyes"), hair: T("demo.hair"), contrastNote: T("demo.contrast"),
            metal: "gold", why: T("demo.why"), tip: ""
        )
    }
}

extension ColorAnalysis {
    /// Nur für Bildschirmfotos: ein Selfie, das vom Beispiel-Typ abweicht, mit eigener Begründung.
    static var differingExample: ColorAnalysis {
        ColorAnalysis(
            faceFound: true, lighting: "good", lightingIssue: "", subtype: "soft_summer", confidence: "medium",
            runnerUp: "soft_autumn", runnerUpConfidence: "medium", runnerUpDifference: T("demo.cool.difference"),
            undertone: "cool", depth: "medium", chroma: "soft", contrast: "medium",
            skin: T("demo.cool.skin"), eyes: T("demo.eyes"), hair: T("demo.cool.hair"), contrastNote: T("demo.contrast"),
            metal: "silver", why: T("demo.cool.why"), tip: ""
        )
    }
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
    /// Bild einer Strähne in dieser Farbe.
    var picture: String { "straehne-\(rawValue)" }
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
    /// Fingerabdruck aus Foto und eigenen Angaben: Beides gleich ergibt immer dasselbe Ergebnis.
    var photoHash: String = ""
    /// Fingerabdruck nur des Fotos: Dasselbe Foto zählt auch nach berichtigten Angaben nur einmal.
    var imageHash: String = ""
    var analysisData: Data?
    @Attribute(.externalStorage) var photo: Data?

    init(analysis: ColorAnalysis, photoHash: String, imageHash: String = "") {
        detectedRaw = analysis.subtype
        lighting = analysis.lighting
        self.photoHash = photoHash
        self.imageHash = imageHash
        analysisData = try? JSONEncoder().encode(analysis)
    }

    /// Dasselbe Foto wurde mit berichtigten Angaben neu ausgewertet: Das neue Ergebnis ersetzt das alte.
    func replace(with analysis: ColorAnalysis, photoHash: String, previous: SeasonType?) {
        detectedRaw = analysis.subtype
        lighting = analysis.lighting
        self.photoHash = photoHash
        analysisData = try? JSONEncoder().encode(analysis)
        chosenRaw = ColorInsights.lockedChoice(previous: previous, detected: detected)?.rawValue ?? ""
    }

    /// Woran ein Foto wiedererkannt wird (ältere Einträge haben nur den gemeinsamen Fingerabdruck).
    var pictureKey: String { imageHash.isEmpty ? photoHash : imageHash }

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

    /// Der Nutzer legt den gültigen Typ fest. Was erkannt wurde, bleibt bei Selfies stehen.
    func choose(_ type: SeasonType) {
        if isManual {
            detectedRaw = type.rawValue
            chosenRaw = type.rawValue
        } else {
            chosenRaw = type.rawValue == detectedRaw ? "" : type.rawValue
        }
    }
}

/// Ein geprüftes und gemerktes Teil: gemessene Farbe und kleines Vorschaubild, nur auf dem iPhone.
@Model
final class CheckedItem {
    var date: Date = Date()
    var hexValue: Int = 0
    @Attribute(.externalStorage) var thumbnail: Data?

    init(color: UInt32, thumbnail: Data?) {
        hexValue = Int(color)
        self.thumbnail = thumbnail
    }

    var color: UInt32 { UInt32(clamping: hexValue) }
}

/// Alles, was ein gemerktes Teil ausmacht: für „Rückgängig“ nach dem Löschen.
struct CheckedItemBackup: Equatable {
    let date: Date
    let hexValue: Int
    let thumbnail: Data?

    init(_ item: CheckedItem) {
        date = item.date
        hexValue = item.hexValue
        thumbnail = item.thumbnail
    }

    /// Dasselbe Teil noch einmal. Die Liste ist nach Datum sortiert, so steht es wieder an seinem Platz.
    func item() -> CheckedItem {
        let copy = CheckedItem(color: UInt32(clamping: hexValue), thumbnail: thumbnail)
        copy.date = date
        return copy
    }
}

extension ModelContext {
    /// Sichern; geht es nicht, steht alles wieder wie davor: Nichts sieht gesichert aus, das es nicht ist.
    @discardableResult
    func keep(by write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        do {
            if let write { try write(self) } else { try save() }
            return true
        } catch {
            rollback()
            return false
        }
    }
}

// MARK: - Auswertungen (reine Rechenlogik, getestet)

enum ColorInsights {
    /// Typ festschreiben: Ein neues Selfie ändert den Typ nicht von selbst. Weicht es ab, bleibt der bisherige Typ
    /// gültig, bis man selbst wechselt. Gibt den Typ zurück, der gelten soll (`nil` = erkannter Typ).
    static func lockedChoice(previous: SeasonType?, detected: SeasonType) -> SeasonType? {
        guard let previous, previous != detected else { return nil }
        return previous
    }

    /// Wie viele Selfies den Typ bestätigen: Es zählen nur verschiedene Fotos von verschiedenen Tagen, auf denen
    /// derselbe Typ erkannt wurde. Zwei Fotos in einer Minute haben dasselbe Licht und bestätigen nichts.
    static func confirmations(_ readings: [TypeReading], for type: SeasonType, calendar: Calendar = TextLanguage.calendar) -> Int {
        tally(readings, calendar: calendar).count(type)
    }

    /// Alle Selfies nach Tagen gezählt, auch die mit einem anderen Typ. Selbst gewählte Einträge zählen nicht.
    static func tally(_ readings: [TypeReading], calendar: Calendar = TextLanguage.calendar) -> SelfieTally {
        SelfieTally(readings.filter { !$0.isManual }.sorted { $0.date < $1.date }.map {
            SelfieTally.Shot(day: calendar.startOfDay(for: $0.date), picture: $0.pictureKey, type: $0.detected)
        })
    }

    /// Der Eintrag, dessen Typ gilt, während `reading` angesehen wird: immer der neueste. Bei einem alten, wiedererkannten
    /// Foto ist das ein anderer.
    static func validEntry(_ reading: TypeReading, in readings: [TypeReading]) -> TypeReading {
        guard let first = readings.first, first !== reading, first.date > reading.date else { return reading }
        return first
    }

    /// Typ zum Vergleichen, immer passend zum gültigen Typ: Zeigte das neueste Selfie einen anderen Typ, ist es dieser;
    /// sonst der Nachbar aus der neuesten Auswertung, die den gültigen Typ zeigt.
    struct Companion: Equatable {
        let type: SeasonType
        /// Was den Unterschied zum gültigen Typ macht; leer, wenn die KI diese beiden nicht verglichen hat.
        let difference: String
        /// `true`: Das neueste Selfie zeigte diesen Typ.
        let isRecent: Bool
        var title: String { isRecent ? T("neighbour.recent", type.title) : T("reading.neighbour", type.title) }
    }

    static func companion(_ readings: [TypeReading]) -> Companion? {
        guard let current = readings.first?.type else { return nil }
        let analyses = readings.compactMap(\.analysis)
        if let newest = analyses.first, let shown = newest.type, shown != current {
            return Companion(type: shown, difference: newest.runnerUpType == current ? newest.runnerUpDifference : "", isRecent: true)
        }
        guard let fitting = analyses.first(where: { $0.type == current }), let other = fitting.runnerUpType else { return nil }
        return Companion(type: other, difference: fitting.runnerUpDifference, isRecent: false)
    }

    /// Ein anderer Typ zeigte sich klar häufiger als der gültige: den Wechsel anbieten, nie selbst wechseln.
    struct Majority: Equatable {
        let type: SeasonType
        let days: Int
        let total: Int
        var text: String { T("majority.text", type.title, days, total) }
    }

    static func majority(_ readings: [TypeReading]) -> Majority? {
        guard let current = readings.first?.type else { return nil }
        let days = tally(readings)
        guard let other = days.majority(over: current) else { return nil }
        return Majority(type: other, days: days.count(other), total: days.total)
    }

    /// Selfies von verschiedenen Tagen widersprechen dem gültigen Typ zu oft für „bestätigt“.
    static func isContested(_ readings: [TypeReading]) -> Bool {
        guard let current = readings.first?.type else { return false }
        return tally(readings).isContested(current, ai: aiConfidence(readings))
    }

    /// Einschätzung der KI aus dem neuesten Selfie, das den gültigen Typ zeigt.
    private static func aiConfidence(_ readings: [TypeReading]) -> String {
        guard let current = readings.first?.type else { return "low" }
        return readings.first { !$0.isManual && $0.detected == current }?.analysis?.confidence ?? "low"
    }

    /// Vor dem Löschen eines Eintrags: Der gültige Typ und das Tücher-Foto gehen nicht still verloren, sondern
    /// wandern zum nächsten Eintrag. `readings` ist nach Datum sortiert, neueste zuerst.
    static func prepareDeletion(of reading: TypeReading, in readings: [TypeReading]) {
        guard let current = readings.first?.type, let next = readings.first(where: { $0 !== reading }) else { return }
        if let photo = reading.photo {
            reading.photo = nil
            next.photo = photo
        }
        guard readings.first === reading, next.type != current else { return }
        if next.isManual {
            next.detectedRaw = current.rawValue
            next.chosenRaw = current.rawValue
        } else {
            next.chosenRaw = current.rawValue == next.detectedRaw ? "" : current.rawValue
        }
    }

    /// Selbst gewählt und von keinem Selfie gestützt. Zeigt ein Selfie denselben Typ, zählt das Selfie.
    static func isOnlyChosen(_ readings: [TypeReading]) -> Bool {
        guard let current = readings.first else { return false }
        return confirmations(readings, for: current.type) == 0
    }

    /// Sicherheit aus Zustimmung und Widerspruch, in Tagen. „hoch“ erst, wenn mindestens zwei Selfies den Typ bestätigen
    /// (Messlatte A12) und höchstens ein Viertel der Tage dagegen spricht. Mindestens die Hälfte dagegen: „gering“.
    /// `mixed`: Tage mit diesem und einem anderen Typ; sie bestätigen und widersprechen zugleich.
    static func certainty(ai: String, confirmations: Int, against: Int = 0, mixed: Int = 0) -> Certainty {
        let base = Certainty(rawValue: ai) ?? .low
        if against > 0, against >= confirmations { return .low }
        if (against + mixed) * 3 > confirmations { return confirmations >= 2 ? .medium : min(base, .medium) }
        if confirmations >= 3 { return .high }
        if confirmations >= 2 { return max(base, .medium) }
        return min(base, .medium)
    }

    /// Ein früheres Ergebnis für genau dasselbe Foto (gleicher Fingerabdruck).
    static func sameImage(_ hash: String, in readings: [TypeReading]) -> TypeReading? {
        guard !hash.isEmpty else { return nil }
        return readings.first { !$0.isManual && $0.photoHash == hash && $0.analysis != nil }
    }

    /// Ein früherer Eintrag mit demselben Foto, aber anderen Angaben.
    static func samePicture(_ imageHash: String, in readings: [TypeReading]) -> TypeReading? {
        guard !imageHash.isEmpty else { return nil }
        return readings.first { !$0.isManual && $0.imageHash == imageHash }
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
        return tally(readings).certainty(current, ai: aiConfidence(readings))
    }

    /// Letzte KI-Auswertung, auch wenn sie einen anderen Typ zeigt. Für den Vergleichstyp: `companion`.
    static func latestAnalysis(_ readings: [TypeReading]) -> ColorAnalysis? {
        readings.lazy.compactMap(\.analysis).first
    }

    /// Ein Satz zum Stand des gültigen Typs. Alle Folgeansichten (Farbpass, Export) nutzen genau diesen Satz,
    /// damit ein unbestätigter Typ nirgends als sicher erscheint (Messlatte Nr. 37).
    static func status(_ readings: [TypeReading]) -> String {
        guard let current = readings.first else { return T("status.none") }
        if isOnlyChosen(readings) { return T("status.manual") }
        let count = confirmations(readings, for: current.type)
        let level = currentCertainty(readings) ?? .low
        if isContested(readings) { return T("status.mixed", count, tally(readings).total, level.title) }
        if needsOneMoreDay(readings) { return T("line.confirmed", count) + ". " + T("reading.next.sure") }
        return count >= 2 ? T("status.confirmed", count, level.title) : T("status.open", level.title)
    }

    /// Bestätigt, aber die Sicherheit ist noch nicht hoch: Genau ein weiterer passender Tag macht sie hoch (`certainty`).
    static func needsOneMoreDay(_ readings: [TypeReading]) -> Bool {
        guard let current = readings.first?.type else { return false }
        return tally(readings).needsOneMoreDay(current, ai: aiConfidence(readings))
    }

    /// Der erste Satz eines Textes, nie mitten im Satz gekürzt. Sehr kurze Anfänge („z. B.“) gelten nicht als Satz.
    static func firstSentence(_ text: String) -> String {
        var first = ""
        text.enumerateSubstrings(in: text.startIndex..<text.endIndex, options: .bySentences) { sentence, _, _, stop in
            first = (sentence ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            stop = true
        }
        return first.count < 20 ? text : first
    }

    /// Kurzform für die Zeile unter dem Namen: „An 2 Tagen bestätigt“. Die Sicherheit steht nur im ganzen Satz (`status`).
    static func shortStatus(_ readings: [TypeReading]) -> String {
        guard let current = readings.first else { return T("status.none") }
        if isOnlyChosen(readings) { return T("palette.manual") }
        let count = confirmations(readings, for: current.type)
        if isContested(readings) { return T("line.mixed", count, tally(readings).total) }
        return count >= 2 ? T("line.confirmed", count) : T("line.open")
    }

    /// „An 3 von 4 Tagen erkannt“ für einen der beiden Typen, die nebeneinander stehen; selbst gewählt, wenn kein Selfie ihn zeigte.
    static func dayCount(_ readings: [TypeReading], of type: SeasonType) -> String {
        let days = tally(readings)
        let count: Int = days.count(type)
        if count == 0, readings.first?.type == type, readings.first?.isManual == true { return T("palette.manual") }
        return T("line.mixed", count, days.total)
    }

    /// Verlauf als Tabelle zum Teilen (Semikolon getrennt, ohne Fotos).
    static func exportCSV(_ readings: [TypeReading]) -> String {
        var lines = readings.first.map { ["\(T("export.valid")): \($0.type.title) (\(status(readings)))"] } ?? []
        lines.append([T("export.date"), T("export.detected"), T("export.valid"), T("export.light"), T("export.certainty")].joined(separator: ";"))
        for reading in readings {
            let certainty = reading.analysis.map { (Certainty(rawValue: $0.confidence) ?? .low).title } ?? T("palette.manual")
            lines.append([
                reading.date.shown(.dateTime.day(.twoDigits).month(.twoDigits).year()),
                reading.isManual ? T("palette.manual") : reading.detected.title,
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
    static func nextStep(confirmations: Int, hasPhoto: Bool, isContested: Bool = false) -> NextStep {
        if isContested { return .settle }
        if confirmations < 2 { return .confirm }
        if !hasPhoto { return .drape }
        return .colors
    }
}

enum NextStep: String {
    case confirm, settle, drape, colors
    var title: String { T("next.\(rawValue)") }
    var detail: String { T("next.\(rawValue).d") }
}

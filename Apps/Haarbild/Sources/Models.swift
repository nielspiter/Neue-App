import Foundation
import SwiftData
import PhotoCore

/// Die drei Bereiche des Kopfes, die Haarbild beobachtet (Reihenfolge = Reihenfolge der Fotos).
enum HairZone: String, CaseIterable, Codable, Identifiable {
    case hairline, top, crown

    var id: String { rawValue }

    var title: String {
        switch self {
        case .hairline: return T("zone.hairline")
        case .top: return T("zone.top")
        case .crown: return T("zone.crown")
        }
    }

    /// Position des Fotos in einem Check (0 = Hauptfoto).
    var photoIndex: Int {
        switch self {
        case .hairline: return 0
        case .top: return 1
        case .crown: return 2
        }
    }

    static func title(for raw: String) -> String {
        HairZone(rawValue: raw)?.title ?? raw.capitalized
    }
}

/// Grobe Dichte-Stufe in Worten. Eine genaue Zahl aus einem Handyfoto wäre Scheingenauigkeit.
enum DensityLevel: Int, CaseIterable, Comparable {
    case veryThin = 1, thin, medium, dense

    init(_ density: Double) {
        switch density {
        case 7.5...: self = .dense
        case 5.5..<7.5: self = .medium
        case 3.5..<5.5: self = .thin
        default: self = .veryThin
        }
    }

    var title: String {
        switch self {
        case .dense: return T("level.dense")
        case .medium: return T("level.medium")
        case .thin: return T("level.thin")
        case .veryThin: return T("level.veryThin")
        }
    }

    static func < (lhs: DensityLevel, rhs: DensityLevel) -> Bool { lhs.rawValue < rhs.rawValue }

}

/// Skala für das Muster: Norwood (eher männlich, 1–7) oder Ludwig (eher weiblich, 1–3).
enum HairScale: String, Codable {
    case norwood, ludwig, none

    var maxStage: Int {
        switch self {
        case .norwood: return 7
        case .ludwig: return 3
        case .none: return 0
        }
    }

    var title: String {
        switch self {
        case .norwood: return T("scale.norwood")
        case .ludwig: return T("scale.ludwig")
        case .none: return T("scale.none")
        }
    }

    /// Anzeige einer Stufe: Norwood arabisch, Ludwig römisch.
    func label(_ stage: Int) -> String {
        switch self {
        case .ludwig: return ["I", "II", "III"][min(max(stage, 1), 3) - 1]
        default: return "\(stage)"
        }
    }

    /// Kurze Beschreibung der Stufe.
    func describe(_ stage: Int) -> String {
        switch self {
        case .norwood: return T("norwood.\(min(max(stage, 1), 7))")
        case .ludwig: return T("ludwig.\(min(max(stage, 1), 3))")
        case .none: return T("scale.none.d")
        }
    }
}

/// Antwort der KI (Format: proxy/src/recipes/hair.ts).
struct HairAnalysis: Codable, Equatable {
    var usable: Bool
    var issue: String
    var confidence: String
    var scale: String
    var stageLow: Int
    var stageHigh: Int
    var densityIndex: Double
    var zones: [ZoneRating]
    var pattern: String
    var hairType: String
    var scalp: String
    var scalpNote: String
    var carePlan: [CareSuggestion]
    var changeVsPrevious: String
    var comparable: String
    var comparableNote: String
    var seeDoctor: Bool
    var doctorReason: String
    var summary: String
    var note: String
    /// Direkte Antwort auf die Frage oder Ergänzung des Nutzers ("" ohne Frage). Ältere Checks haben das Feld nicht.
    var answer: String?
    /// Zustand der Haare selbst (Glanz, Trockenheit, Bruch, Spliss), ein Satz oder "".
    var hairCondition: String?
    /// Aufnahmebedingungen, auch beim ersten Foto beurteilt: "good", "partly" oder "poor". Ältere Checks haben das Feld nicht.
    var capture: String?
    /// Was an der Aufnahme stört (`CaptureIssue`).
    var captureIssues: [String]?

    enum CodingKeys: String, CodingKey {
        case usable, issue, confidence, scale, zones, pattern, scalp, summary, note
        case stageLow = "stage_low", stageHigh = "stage_high", densityIndex = "density_index"
        case hairType = "hair_type", scalpNote = "scalp_note", carePlan = "care_plan"
        case changeVsPrevious = "change_vs_previous", comparable, comparableNote = "comparable_note", seeDoctor = "see_doctor", doctorReason = "doctor_reason"
        case answer, hairCondition = "hair_condition", capture, captureIssues = "capture_issues"
    }

    /// Brauchbar ist auch eine Nahaufnahme von Kopfhaut oder Längen ohne Zone (Frage zu Schuppen, Spliss ...).
    var isUsable: Bool {
        usable && issue == "none" && (hasZones || scalp != "not_visible" || !(hairCondition ?? "").isEmpty)
    }

    /// Mindestens eine Zone (Ansatz, Oberkopf, Hinterkopf) bewertet: zählt für den Verlauf.
    var hasZones: Bool { !visibleZones.isEmpty }

    /// Auswertung für sich: brauchbar, mit Zonen, vergleichbar (gleiche Regel wie `HairCheck.countsForTrend`).
    var countsForTrend: Bool { isUsable && hasZones && !isIncomparable }

    /// Aufnahme taugt nicht zum Vergleichen (nass, verdeckt, sehr ungleiches Licht, ganz anderer Winkel).
    var isIncomparable: Bool { comparable == "no" || capture == "poor" }

    /// Sicher genug für Startbild und Bestätigung: gute Aufnahme und keine niedrige Sicherheit.
    var isSure: Bool { countsForTrend && !weakComparison && confidence != "low" }

    /// Als Startbild zu unsicher? Gefragt nur, solange es keines gibt oder ein neues beginnen soll. Nahaufnahmen sind nie eines.
    func isTooWeakForStart(hasStart: Bool, restarts: Bool = false) -> Bool {
        isUsable && hasZones && !isSure && (!hasStart || restarts)
    }

    /// Was an der Aufnahme stört, in Worten: „Haare nass, Licht ungleich“. Leer, wenn nichts genannt ist.
    var captureText: String {
        CaptureIssue.allCases.filter { (captureIssues ?? []).contains($0.rawValue) }.map(\.title).joined(separator: ", ")
    }

    /// Warum dieses Ergebnis nichts bestätigen kann, `nil` bei einer sicheren Aufnahme.
    var weakReason: String? {
        guard isUsable, hasZones, !isSure else { return nil }
        let base = isIncomparable ? T("result.compare.no") : weakComparison ? T("result.compare.partly") : T("weak.confidence")
        return captureText.isEmpty ? base : "\(base): \(captureText)"
    }

    /// Fotos sind laut KI nicht gut mit dem letzten Check vergleichbar (Licht, Winkel, nasses Haar).
    var weakComparison: Bool { isIncomparable || comparable == "partly" || capture == "partly" }

    var hairScale: HairScale { HairScale(rawValue: scale) ?? .none }

    /// Spanne der Stufe, immer mindestens zwei Stufen: Eine genaue Stufe gibt ein Foto nicht her. Zeigt das Foto nur den
    /// Ansatz, sind hohe Norwood-Stufen und Ludwig (Oberkopf) nicht zu beurteilen: dann `nil`.
    var stageRange: ClosedRange<Int>? {
        let scale = hairScale
        guard scale != .none, stageLow >= 1 else { return nil }
        let seesTop = density(.top) != nil || density(.crown) != nil
        let limit = seesTop ? scale.maxStage : scale == .norwood ? 3 : 0
        guard stageLow <= limit || seesTop else { return nil }
        let low = min(stageLow, limit), high = min(max(stageHigh, stageLow), limit)
        if low < high { return low...high }
        return high < limit ? low...(high + 1) : max(low - 1, 1)...high
    }

    var hasStage: Bool { stageRange != nil }

    /// Es gibt ein Muster, aber zu wenige Fotos für eine Stufe.
    var needsPhotosForStage: Bool { hairScale != .none && stageLow >= 1 && !hasStage }

    /// Stufe als Text, z. B. "2–3" oder "II–III".
    var stageText: String {
        guard let range = stageRange else { return "–" }
        return "\(hairScale.label(range.lowerBound))–\(hairScale.label(range.upperBound))"
    }

    /// Eine Zeile zur Stufe, in Ergebnis, Einzelansicht, Bericht und Teilen gleich.
    var stageLine: String {
        if hasStage { return T("result.stage.value", hairScale.title, stageText) }
        return needsPhotosForStage ? T("scale.needsPhotos") : T("scale.none")
    }

    /// Beschreibung der beiden Enden der Spanne.
    var stageNotes: [String] {
        guard let range = stageRange else { return needsPhotosForStage ? [] : [T("scale.none.d")] }
        return [range.lowerBound, range.upperBound].map { "\(hairScale.label($0)): \(hairScale.describe($0))" }
    }

    /// Reine Nachfrage zu denselben Fotos: Die Einschätzung bleibt stehen, nur Antwort und ein Hinweis auf die Praxis kommen dazu.
    func answered(by new: HairAnalysis) -> HairAnalysis {
        var result = self
        result.answer = new.answer
        if !seeDoctor, new.seeDoctor {
            result.seeDoctor = true
            result.doctorReason = new.doctorReason
        }
        return result
    }

    /// Nur sichtbare Zonen (Dichte 1 bis 10) in fester Reihenfolge.
    var visibleZones: [ZoneRating] {
        let order = HairZone.allCases.map(\.rawValue)
        return zones
            .filter { $0.density >= 1 }
            .sorted { (order.firstIndex(of: $0.zone) ?? 9) < (order.firstIndex(of: $1.zone) ?? 9) }
    }

    func density(_ zone: HairZone) -> Double? {
        visibleZones.first { $0.zone == zone.rawValue }.map { min($0.density, 10) }
    }

    /// Dichte-Index aus den Zonen (falls die KI keinen sinnvollen Wert geliefert hat).
    var index: Double {
        if densityIndex >= 1 { return min(densityIndex, 10) }
        let visible = visibleZones
        guard !visible.isEmpty else { return 0 }
        return visible.reduce(0) { $0 + min($1.density, 10) } / Double(visible.count)
    }
}

/// Was eine Aufnahme schlecht vergleichbar macht (Werte aus dem Rezept).
enum CaptureIssue: String, CaseIterable {
    case wet, styled, covered, unevenLight = "uneven_light", harshLight = "harsh_light", dark, blurry, angle, distance

    var title: String { T("capture.\(rawValue)") }
}

struct ZoneRating: Codable, Equatable, Identifiable {
    var id: String { zone }
    var zone: String
    var density: Double
    var comment: String
}

struct CareSuggestion: Codable, Equatable, Identifiable {
    var id: String { title }
    var title: String
    var detail: String
    /// Warum dieser Schritt, mit Bezug auf Foto, Fragebogen oder Protokoll.
    var reason: String
    var frequency: String
}

/// Ein gespeicherter Haar-Check. Fotos und Werte liegen nur auf dem iPhone.
@Model
final class HairCheck {
    var id: UUID = UUID()
    var date: Date = Date()
    /// Foto des Haaransatzes (Hauptfoto).
    @Attribute(.externalStorage) var photo: Data?
    /// Weitere Fotos in Zonen-Reihenfolge (Oberkopf, Wirbel), als JSON-Liste.
    @Attribute(.externalStorage) var extraPhotos: Data?
    var densityIndex: Double = 0
    var stageLow: Int = 0
    var stageHigh: Int = 0
    var scale: String = "none"
    var analysisData: Data?
    /// Korrektur durch die Person (`CheckCorrection`), leer = keine. Ein korrigierter Check zählt nicht für Trends.
    var correction: String = ""
    /// Vor dem Check angegeben (`HairChange`, mit Komma getrennt): geschnitten, gefärbt, rasiert. Leer = nichts davon.
    var changes: String = ""
    /// `Role`: neues Startbild oder ein Foto, das als Startbild nicht reicht. Leer = normaler Check.
    var role: String = ""
    /// Beschwerden: angetippt (`Symptom.loss`) oder im getippten Text erkannt und nur als Frage gezeigt, nur als Art (`Symptom`, mit Komma getrennt), nie der Text selbst.
    var symptoms: String = ""
    /// Fragen dazu, die mit „Trifft nicht zu“ beantwortet sind (`Symptom`, mit Komma getrennt). `symptoms` bleibt dabei stehen.
    var declined: String = ""
    /// Eigener Eindruck zum Verlauf, angetippt (`HairFeeling`). Leer = nichts angegeben.
    var feeling: String = ""

    enum Role: String { case newStart, noStart }

    init(date: Date = .now, photo: Data?, extraPhotos: [Data] = [], analysis: HairAnalysis) {
        self.date = date
        self.photo = photo
        self.extraPhotos = extraPhotos.isEmpty ? nil : try? JSONEncoder().encode(extraPhotos)
        self.densityIndex = analysis.index
        self.stageLow = analysis.stageLow
        self.stageHigh = analysis.stageHigh
        self.scale = analysis.scale
        self.analysisData = try? JSONEncoder().encode(analysis)
    }

    /// Älteres Foto aus der Mediathek, ohne KI-Einschätzung: nur zum Ansehen und Vergleichen.
    init(importedOn date: Date, photos: [HairZone: Data]) {
        self.date = date
        self.photo = photos[.hairline]
        let extras = [photos[.top] ?? Data(), photos[.crown] ?? Data()]
        let trimmed = photos[.crown] == nil ? (photos[.top] == nil ? [] : [extras[0]]) : extras
        self.extraPhotos = trimmed.isEmpty ? nil : try? JSONEncoder().encode(trimmed)
    }

    var isImported: Bool { analysisData == nil }

    /// Ein einzelnes Zonen-Foto löschen; die anderen bleiben an ihrem Platz.
    func removePhoto(_ zone: HairZone) {
        if zone == .hairline { photo = nil; return }
        var others = otherPhotos
        let index = zone.photoIndex - 1
        guard index < others.count else { return }
        others[index] = Data()
        extraPhotos = others.allSatisfy(\.isEmpty) ? nil : try? JSONEncoder().encode(others)
    }

    var photoCount: Int { HairZone.allCases.filter { zonePhoto($0) != nil }.count }

    var analysis: HairAnalysis? {
        guard let analysisData, var analysis = try? JSONDecoder().decode(HairAnalysis.self, from: analysisData) else { return nil }
        if let fix = CheckCorrection(rawValue: correction) {
            analysis.comparable = "no"
            analysis.comparableNote = fix.title
        }
        return analysis
    }

    /// Ab diesem Check wird neu verglichen.
    var startsNew: Bool { role == Role.newStart.rawValue && countsForTrend }

    /// Haar anders als auf dem Foto davor: vorher angegeben oder nachträglich markiert.
    var isChanged: Bool { !changes.isEmpty || correction == CheckCorrection.cut.rawValue }

    /// Aus dem Vergleich genommen, weil sich das Haar geändert hat, aber gut genug für ein neues Startbild.
    var canStartNew: Bool {
        guard !startsNew, analysisData != nil else { return false }
        guard correction == CheckCorrection.cut.rawValue || (correction.isEmpty && !changes.isEmpty) else { return false }
        return rawAnalysis?.isSure == true
    }

    /// Ab hier neu vergleichen.
    func startNew() {
        if correction == CheckCorrection.cut.rawValue { correction = "" }
        if changes.isEmpty { changes = HairChange.cut.rawValue }
        role = Role.newStart.rawValue
    }

    /// Auswertung ohne die Markierung der Person.
    private var rawAnalysis: HairAnalysis? { analysisData.flatMap { try? JSONDecoder().decode(HairAnalysis.self, from: $0) } }

    /// Zählt und ist sicher genug, um etwas zu bestätigen.
    var isSure: Bool { countsForTrend && analysis?.isSure == true }

    /// Hinweis neben einem Check, der zählt, aber nichts bestätigen kann.
    var weakReason: String? { countsForTrend ? analysis?.weakReason : nil }

    var typedSymptoms: [Symptom] { Symptom.list(symptoms) }

    var declinedSymptoms: [Symptom] { Symptom.list(declined) }

    /// „Trifft nicht zu“: Die offenen Fragen verschwinden, was erkannt wurde, bleibt gespeichert.
    func declineQuestions() { declined = Symptom.raw(Symptom.declining(typedSymptoms, already: declinedSymptoms)) }

    /// Der Schalter „Haare fallen plötzlich oder stark aus“, die einzige Stelle für diese Angabe. Ausschalten nimmt nur die Angabe zurück;
    /// eine offene Frage steht dann wieder da, bis jemand „Trifft nicht zu“ wählt.
    var hasLoss: Bool {
        get { typedSymptoms.contains(.loss) }
        set {
            let others = typedSymptoms.filter { $0 != .loss }
            symptoms = Symptom.raw(newValue ? others + [.loss] : others)
        }
    }

    /// Der Schalter gehört neben die Frage nach Haarausfall und neben die Angabe selbst.
    var showsLossSwitch: Bool {
        hasLoss || typedSymptoms.contains { ($0 == .lossAsked || $0 == .sudden) && !declinedSymptoms.contains($0) }
    }

    var isCorrected: Bool { CheckCorrection(rawValue: correction) != nil }

    /// Messlatte Nr. 37: die eine Grundmenge für Verlauf, Vergleich, Diagramm, Abzeichen und Bericht.
    /// Nicht dabei: korrigierte, eingelesene (ohne Auswertung), nicht vergleichbare Checks und Nahaufnahmen ohne Zone.
    var countsForTrend: Bool { trendExclusion == nil }

    /// Warum ein Check nicht für den Verlauf zählt (Text für Zeile und Bericht), `nil` = zählt.
    var trendExclusion: String? {
        if isImported { return T("import.row") }
        if let fix = CheckCorrection(rawValue: correction) { return T("exclude.corrected", fix.title) }
        guard let analysis, analysis.isUsable else { return T("exclude.unusable") }
        if !analysis.hasZones { return T("exclude.closeUp") }
        if role == Role.noStart.rawValue { return T("exclude.noStart") }
        if analysis.isIncomparable {
            return analysis.captureText.isEmpty ? T("exclude.notComparable") : T("exclude.notComparable") + " (\(analysis.captureText))"
        }
        if !changes.isEmpty, role != Role.newStart.rawValue { return T("exclude.changed") }
        return nil
    }

    private var otherPhotos: [Data] {
        guard let extraPhotos else { return [] }
        return (try? JSONDecoder().decode([Data].self, from: extraPhotos)) ?? []
    }

    /// Foto einer Zone, falls aufgenommen.
    func zonePhoto(_ zone: HairZone) -> Data? {
        if zone == .hairline { return photo }
        let others = otherPhotos
        let index = zone.photoIndex - 1
        guard index < others.count, !others[index].isEmpty else { return nil }
        return others[index]
    }

    func density(_ zone: HairZone) -> Double? { analysis?.density(zone) }

    func level(_ zone: HairZone) -> DensityLevel? { density(zone).map(DensityLevel.init) }

    var stageText: String { analysis?.stageText ?? "–" }
}

/// Eine Behandlung oder Pflege-Änderung mit Start (und Ende), damit man Wirkung und Zeitraum zusammen sieht.
/// Haarbild bewertet oder empfiehlt keine Behandlung, es hält nur fest.
@Model
final class Treatment {
    var id: UUID = UUID()
    var name: String = ""
    var start: Date = Date()
    var end: Date?

    init(name: String, start: Date, end: Date? = nil) {
        self.name = name
        self.start = start
        self.end = end
    }

    var isActive: Bool { end == nil }
}

/// Ein abgehakter Pflegeschritt.
@Model
final class CareLog {
    var date: Date = Date()
    var itemID: String = ""
    /// Kalendertag beim Abhaken („2026-12-28“). Eine Reise in eine andere Zeitzone verschiebt ihn nicht.
    var day: String = ""

    init(date: Date = .now, itemID: String, calendar: Calendar = TextLanguage.calendar) {
        self.date = date
        self.itemID = itemID
        self.day = Self.key(date, calendar)
    }

    static func key(_ date: Date, _ calendar: Calendar = TextLanguage.calendar) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    /// Mittag des abgehakten Tages in der jetzigen Zeitzone, für Serie und Woche.
    func localDay(_ calendar: Calendar = TextLanguage.calendar) -> Date {
        let parts = day.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return date }
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2], hour: 12)) ?? date
    }

    func isOn(_ moment: Date, _ calendar: Calendar = TextLanguage.calendar) -> Bool { calendar.isDate(localDay(calendar), inSameDayAs: moment) }
}

extension Array where Element == CareLog {
    func inWeek(of day: Date, calendar: Calendar = TextLanguage.calendar) -> [CareLog] {
        guard let week = calendar.dateInterval(of: .weekOfYear, for: day) else { return [] }
        return filter { week.contains($0.localDay(calendar)) }
    }

    func count(for itemID: String, inWeekOf day: Date) -> Int {
        inWeek(of: day).filter { $0.itemID == itemID }.count
    }

    func doneToday(_ itemID: String, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Bool {
        contains { $0.itemID == itemID && $0.isOn(now, calendar) }
    }
}

/// Was sich am Haar selbst geändert hat, bevor ein Check gemacht wird. Danach wäre jeder Vergleich mit früher falsch.
/// Gefragt ist der Unterschied zum letzten Foto, nicht ob gefärbt oder geschnitten wurde: Dieselbe Farbe wie zuletzt stört nicht.
enum HairChange: String, CaseIterable, Identifiable {
    case cut, coloured, shaved

    var id: String { rawValue }
    var title: String { T("change.\(rawValue)") }
}

/// Was die Person an einem Ergebnis korrigiert. Die Einschätzung wird nicht verändert, aber nicht mehr verglichen.
enum CheckCorrection: String, CaseIterable, Identifiable {
    case wet, cut, light, angle, zone

    var id: String { rawValue }
    var title: String { T("correction.\(rawValue)") }
}

extension Array where Element == HairCheck {
    /// Neuester Check, der für Vergleiche taugt (Liste neueste zuerst).
    var latestReliable: HairCheck? { first { $0.countsForTrend } }

    /// Dieselbe Grundmenge für alle Ansichten (Messlatte Nr. 37).
    var forTrend: [HairCheck] { filter(\.countsForTrend) }
}

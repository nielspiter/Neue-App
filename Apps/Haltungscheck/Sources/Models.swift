import Foundation
import SwiftData
import PhotoCore

/// Antwort der KI (Format: proxy/src/recipes/exercise.ts).
struct TechniqueAnalysis: Codable, Equatable {
    var usable: Bool
    var issue: String
    var exercise: String
    var view: String
    var phase: String
    var confidence: String
    var summary: String
    var angles: [AngleReading]
    var faults: [TechniqueFault]
    var strengths: [String]
    var mainCue: String
    var changeVsPrevious: String
    var painFlag: Bool
    var safetyNote: String
    /// Antwort auf eine Rückfrage des Nutzers (leer oder fehlend, wenn keine gestellt wurde).
    var answer: String? = nil

    enum CodingKeys: String, CodingKey {
        case usable, issue, exercise, view, phase, confidence, summary, angles, faults, strengths, answer
        case mainCue = "main_cue", changeVsPrevious = "change_vs_previous", painFlag = "pain_flag", safetyNote = "safety_note"
    }

    /// Nur ein brauchbares Foto zählt als Analyse.
    var isUsable: Bool { usable && issue == "none" }

    /// Gründe, aus denen ein Foto nicht beurteilbar ist und neu gemacht werden sollte.
    static let retakeIssues: Set<String> = ["wrong_angle", "body_cut_off", "loose_clothing", "view_unclear", "too_dark"]

    /// Warum dieses Foto nicht beurteilbar ist (`nil` = beurteilbar). Auch bei unklarer Sicht ohne erkanntes
    /// Fehlerbild: Dann wäre „nichts gesehen“ eine falsche Beruhigung (Urteil Runde 1, Nr. 2).
    var notJudgeableReason: String? {
        if !isUsable { return Self.retakeIssues.contains(issue) ? issue : nil }
        if confidence == "low" && faults.isEmpty { return "view_unclear" }
        return nil
    }

    /// Zählt als Aufnahme (Gratis-Kontingent, Verlauf, Abzeichen): nur, wenn wirklich etwas beurteilt wurde.
    var countsAsCheck: Bool { isUsable && notJudgeableReason == nil }

    /// Gesamtaussage. Bewusst nie „alles sauber“: Ein Foto zeigt nur einen Moment (Urteil Runde 1, Nr. 3).
    var verdict: Verdict {
        if let reason = notJudgeableReason { return .notJudgeable(reason) }
        return sortedFaults.isEmpty ? .nothingSeen : .faults(sortedFaults.count)
    }

    /// Fehler nach Wichtigkeit sortiert (hoch zuerst), höchstens drei: lieber wenige klare Hinweise als eine lange Liste.
    var sortedFaults: [TechniqueFault] {
        Array(faults.enumerated()
            .sorted { lhs, rhs in
                lhs.element.severityRank != rhs.element.severityRank
                    ? lhs.element.severityRank > rhs.element.severityRank
                    : lhs.offset < rhs.offset
            }
            .map(\.element)
            .prefix(3))
    }

    func aiAngle(_ joint: Joint) -> AngleReading? {
        angles.first { $0.joint == joint.rawValue }
    }
}

/// Gesamtaussage eines Fotos.
enum Verdict: Equatable {
    /// Nicht beurteilbar: keine Fehler, keine Haken, sondern Hinweise zum neuen Foto.
    case notJudgeable(String)
    /// So viele Fehlerbilder gesehen (höchstens drei).
    case faults(Int)
    /// In diesem Moment nichts Auffälliges gesehen. Kein grünes Gesamturteil.
    case nothingSeen
}

struct AngleReading: Codable, Equatable {
    var joint: String
    var degrees: Double
    var comment: String
}

struct TechniqueFault: Codable, Equatable, Identifiable {
    var id: String { code }
    var code: String
    var title: String
    var severity: String
    var bodyPart: String
    var why: String
    var cue: String
    var drill: String
    /// Wie sicher die KI bei diesem Fehlerbild ist: "high", "medium" oder "low".
    var confidence: String

    enum CodingKeys: String, CodingKey {
        case code, title, severity, bodyPart = "body_part", why, cue, drill, confidence
    }

    /// Zwei klare Stufen statt drei ähnlicher Wörter: „sicher gesehen“ oder „bitte neu prüfen“.
    var isSure: Bool { confidence == "high" }

    var severityRank: Int {
        switch severity {
        case "high": return 3
        case "medium": return 2
        default: return 1
        }
    }
}

/// Ein Winkel, wie er in der Ergebnis-Ansicht erscheint: gemessen oder geschätzt, mit Zielbereich.
struct AngleResult: Identifiable, Equatable {
    var id: String { joint.rawValue }
    let joint: Joint
    let degrees: Double
    /// `true` = auf dem iPhone aus den erkannten Gelenkpunkten berechnet, `false` = von der KI geschätzt.
    let measured: Bool
    let check: AngleCheck?
    let comment: String

    var status: AngleStatus? { check?.status(for: degrees) }

    /// Gerundeter Bereich statt Scheingenauigkeit, z. B. "85–95°".
    var rangeText: String {
        let range = TechniqueMath.displayRange(degrees)
        return "\(range.low)–\(range.high)°"
    }
}

/// Reine Rechenlogik rund um ein Ergebnis (testbar ohne Ansichten).
enum TechniqueMath {
    /// Winkel für die Anzeige: nur auf dem iPhone gemessene, und nur bei Blick von der Seite,
    /// weil Winkel auf einem Foto von vorn verzerrt sind. Ohne Messung gibt es keine Gradzahl (keine Scheingenauigkeit),
    /// dann stehen nur die Fehlerbilder in Worten da.
    static func combine(analysis: TechniqueAnalysis, measured: [Joint: Double], exercise: Exercise) -> [AngleResult] {
        guard analysis.view == "side" else { return [] }
        return exercise.checks.compactMap { check in
            measured[check.joint].map { value in
                AngleResult(joint: check.joint, degrees: value.rounded(), measured: true, check: check,
                            comment: analysis.aiAngle(check.joint)?.comment ?? "")
            }
        }
    }

    /// Winkel für die Anzeige auf 5 Grad gerundet, als Bereich ±5 Grad (z. B. "80–90°").
    static func displayRange(_ degrees: Double) -> (low: Int, high: Int) {
        let center = Int((degrees / 5).rounded()) * 5
        return (max(center - 5, 0), min(center + 5, 180))
    }

    enum Depth: String { case yes, almost, no }

    /// Kniebeuge: Tiefe erreicht? Aus dem vom iPhone geschätzten Kniewinkel am tiefsten Punkt
    /// (bis 100° ja, bis 115° knapp, sonst nein). Ohne Messung keine Aussage.
    static func squatDepth(knee: Double?) -> Depth? {
        guard let knee else { return nil }
        if knee <= 100 { return .yes }
        if knee <= 115 { return .almost }
        return .no
    }

    /// Wie viele Winkel mit Zielbereich im grünen Bereich liegen.
    static func hits(_ results: [AngleResult]) -> (inside: Int, total: Int) {
        let rated = results.filter { $0.check != nil }
        return (rated.filter { $0.status == .ok }.count, rated.count)
    }

}

/// Eine gespeicherte Technik-Aufnahme. Foto und Werte liegen nur auf dem iPhone.
@Model
final class TechniqueCheck {
    var id: UUID = UUID()
    var date: Date = Date()
    var exercise: String = ""
    var score: Int = 0
    @Attribute(.externalStorage) var photo: Data?
    var analysisData: Data?
    var poseData: Data?
    var poseAspect: Double = 0
    /// Komma-Liste der Fehler-Kennungen (für schnelle Auswertungen).
    var faultCodes: String = ""
    var anglesInside: Int = 0
    var anglesTotal: Int = 0
    /// "photo" = Foto mit KI-Fehlerliste, "video" = nur auf dem iPhone gemessenes Video.
    var source: String = "photo"
    /// Tagebuch: eigene Notiz und Gewicht/Wiederholungen (nur auf dem iPhone, geht nie an die KI).
    var note: String = ""
    var load: String = ""

    init(date: Date = .now, exercise: String, photo: Data?, analysis: TechniqueAnalysis,
         pose: BodyPose? = nil, poseAspect: Double = 0, hits: (inside: Int, total: Int) = (0, 0)) {
        self.date = date
        self.exercise = exercise
        // Anteil der gemessenen Winkel im Ziel in Prozent (0, wenn nichts gemessen wurde).
        self.score = hits.total > 0 ? Int((Double(hits.inside) / Double(hits.total) * 100).rounded()) : 0
        self.photo = photo
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.poseData = pose.flatMap { try? JSONEncoder().encode($0) }
        self.poseAspect = poseAspect
        self.faultCodes = analysis.sortedFaults.map(\.code).joined(separator: ",")
        self.anglesInside = hits.inside
        self.anglesTotal = hits.total
    }

    var analysis: TechniqueAnalysis? {
        guard let analysisData else { return nil }
        return try? JSONDecoder().decode(TechniqueAnalysis.self, from: analysisData)
    }

    var pose: BodyPose? {
        guard let poseData else { return nil }
        return try? JSONDecoder().decode(BodyPose.self, from: poseData)
    }

    /// Zahl der Fehlerbilder in dieser Aufnahme (weniger ist besser).
    var faultCount: Int { codes.count }

    var codes: [String] {
        faultCodes.split(separator: ",").map(String.init).filter { !$0.isEmpty }
    }
}

/// Eine geübte Korrektur (Übung gegen einen Fehler).
@Model
final class DrillLog {
    var date: Date = Date()
    var exercise: String = ""
    var faultCode: String = ""

    init(date: Date = .now, exercise: String, faultCode: String) {
        self.date = date
        self.exercise = exercise
        self.faultCode = faultCode
    }
}

/// Ein offener oder behobener Fehler über alle Aufnahmen einer Übung.
struct FaultStatus: Identifiable, Equatable {
    var id: String { exercise + "/" + fault.code }
    let exercise: String
    let fault: TechniqueFault
    /// In wie vielen Aufnahmen dieser Übung der Fehler vorkam.
    let seen: Int
    /// Quelle der jüngsten Aufnahme dieser Übung ("photo" oder "video"). Video-Ergebnisse sind nur Schätzungen.
    var source: String = "photo"

    var fromVideo: Bool { source == VideoHonesty.videoSource }
}

/// Kennzahlen je Übung, gezählt in Fehlerbildern (weniger ist besser). Bewusst keine Note für die Person.
struct ExerciseStats: Equatable {
    let count: Int
    /// Wenigste Fehlerbilder in einer Aufnahme.
    let fewest: Int
    let last: Int
    let first: Int
    let lastDate: Date?

    /// Wie viele Fehlerbilder weniger als bei der ersten Aufnahme.
    var fewerThanStart: Int { first - last }
}

/// Auswertung des Verlaufs (testbar ohne Ansichten).
enum ProgressMath {
    /// `checks` in beliebiger Reihenfolge.
    static func stats(for exercise: String, in checks: [TechniqueCheck]) -> ExerciseStats? {
        let own = checks.filter { $0.exercise == exercise }.sorted { $0.date < $1.date }
        guard let first = own.first, let last = own.last else { return nil }
        return ExerciseStats(count: own.count, fewest: own.map(\.faultCount).min() ?? 0, last: last.faultCount,
                             first: first.faultCount, lastDate: last.date)
    }

    /// Fehler aus der jüngsten Aufnahme je Übung: daran wird gerade gearbeitet.
    static func openFaults(_ checks: [TechniqueCheck]) -> [FaultStatus] {
        latestPerExercise(checks).flatMap { latest -> [FaultStatus] in
            let own = checks.filter { $0.exercise == latest.exercise }
            return (latest.analysis?.sortedFaults ?? []).map { fault in
                FaultStatus(exercise: latest.exercise, fault: fault, seen: own.filter { $0.codes.contains(fault.code) }.count,
                            source: latest.source)
            }
        }
        .sorted { lhs, rhs in
            lhs.fault.severityRank != rhs.fault.severityRank ? lhs.fault.severityRank > rhs.fault.severityRank : lhs.seen > rhs.seen
        }
    }

    /// Fehler, die in einer früheren Aufnahme vorkamen, in der jüngsten derselben Übung aber nicht mehr.
    static func fixedFaults(_ checks: [TechniqueCheck]) -> [FaultStatus] {
        latestPerExercise(checks).flatMap { latest -> [FaultStatus] in
            // Nur gleiche Quelle vergleichen: Video-Messungen und KI-Fehlerlisten benennen Fehler verschieden.
            let earlier = checks.filter { $0.exercise == latest.exercise && $0.source == latest.source && $0.date < latest.date }
            var seenCodes = Set<String>()
            var result: [FaultStatus] = []
            for check in earlier.sorted(by: { $0.date > $1.date }) {
                for fault in check.analysis?.faults ?? [] where !latest.codes.contains(fault.code) && !seenCodes.contains(fault.code) {
                    seenCodes.insert(fault.code)
                    result.append(FaultStatus(exercise: latest.exercise, fault: fault,
                                              seen: earlier.filter { $0.codes.contains(fault.code) }.count,
                                              source: latest.source))
                }
            }
            return result
        }
    }

    static func latestPerExercise(_ checks: [TechniqueCheck]) -> [TechniqueCheck] {
        var latest: [String: TechniqueCheck] = [:]
        for check in checks where latest[check.exercise].map({ $0.date < check.date }) ?? true {
            latest[check.exercise] = check
        }
        return latest.values.sorted { $0.date > $1.date }
    }

    /// Geübte Korrekturen in der Woche von `day`.
    static func drillsThisWeek(_ drills: [DrillLog], day: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
        guard let week = calendar.dateInterval(of: .weekOfYear, for: day) else { return 0 }
        return drills.filter { week.contains($0.date) }.count
    }

    static func drilledToday(_ drills: [DrillLog], exercise: String, code: String, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Bool {
        drills.contains { $0.exercise == exercise && $0.faultCode == code && calendar.isDate($0.date, inSameDayAs: now) }
    }
}

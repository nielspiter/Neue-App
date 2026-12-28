import Foundation
import SwiftData
import PhotoCore

/// Antwort der KI (Format im Proxy unter recipes/mold.ts).
struct MoldAnalysis: Codable, Equatable {
    var isWallIssue: Bool
    var finding: Finding
    var moldLikely: Bool
    var areaCm2: Double
    var depth: String
    var surface: String
    var causes: [CauseEstimate]
    var urgency: String
    var healthNote: String
    var immediateSteps: [String]
    var removal: Removal
    var professional: Professional
    var tenantNote: String
    var defectDescription: String
    var recheckDays: Int
    var confidence: String
    var note: String
    /// Was es stattdessen sein könnte, mit Unterscheidungsmerkmal (fehlt bei älteren Befunden).
    var alternativesRaw: [Alternative]?
    /// Fläche vom Nutzer nachgemessen (nicht von der KI). Fehlt bei älteren Befunden.
    var measuredRaw: Bool?
    /// Welches Foto noch fehlt, damit die Einschätzung sicherer wird (fehlt bei älteren Befunden).
    var missingPhotoRaw: String?
    /// Befunde aus derselben Prüfung, bevor ein nachgefordertes Foto kam (fehlt sonst). Sie zählen weiter für die Schutzregeln.
    var earlierInScanRaw: [MoldAnalysis]?
    var earlierInScan: [MoldAnalysis] { earlierInScanRaw ?? [] }
    /// Der Nutzer hat nach diesem Befund ausdrücklich angegeben, dass die Ursache behoben ist (fehlt sonst).
    /// Nur das hebt den Wasser-Hinweis dieses Befunds auf.
    var causeFixedRaw: Bool?
    /// Deutet dieser Befund für sich allein, ohne Antworten, auf ein Leck oder Feuchte von unten?
    var pointsToWater: Bool { pointsToWater(with: [:]) }

    /// Antworten können einen Wasser-Hinweis nur dazubringen, keinen aus dem Foto aufheben.
    func pointsToWater(with answers: [String: CauseCheck.Answer]) -> Bool {
        let water = ["leak", "rising_damp"], open = causeFixedRaw == true ? causes.filter { !water.contains($0.cause) } : causes
        if let top = open.max(by: { $0.likelihood < $1.likelihood }), water.contains(top.cause), top.likelihood >= 40 { return true }
        return CauseCheck.pointsToWater(ai: open, answers: [:]) || CauseCheck.pointsToWater(ai: open, answers: answers)
    }

    /// `false` nimmt die Angabe zurück.
    mutating func markCauseFixed(_ fixed: Bool = true) {
        causeFixedRaw = fixed ? true : nil
        earlierInScanRaw = earlierInScanRaw?.map { var old = $0; old.markCauseFixed(fixed); return old }
    }
    /// Sprache, in der die KI geschrieben hat (fehlt bei älteren Befunden).
    var languageRaw: String?
    /// Antwort auf eine Rückfrage zum Befund (fehlt ohne Rückfrage).
    var answerRaw: String?
    var answer: String { answerRaw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "" }
    var missingPhoto: String { missingPhotoRaw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "" }

    enum CodingKeys: String, CodingKey {
        case alternativesRaw = "alternatives", measuredRaw = "measured_by_user", missingPhotoRaw = "missing_photo", answerRaw = "answer"
        case isWallIssue = "is_wall_issue", finding, moldLikely = "mold_likely", areaCm2 = "area_cm2", depth, surface
        case causes, urgency, healthNote = "health_note", immediateSteps = "immediate_steps", removal, professional
        case tenantNote = "tenant_note", defectDescription = "defect_description", recheckDays = "recheck_days"
        case confidence, note, earlierInScanRaw = "earlier_in_scan", causeFixedRaw = "cause_fixed", languageRaw = "language"
    }

    /// Brauchbar heißt: Es ist wirklich eine Stelle an Wand, Decke, Fenster oder Fuge zu sehen.
    var isUsable: Bool { isWallIssue }

    var kind: FindingKind { FindingKind(rawValue: finding.kind) ?? .other }
    var aiUrgency: Urgency { Urgency(rawValue: urgency) ?? .actSoon }
    var isIntoMaterial: Bool { depth == "into_material" }
    /// Fläche mit Zollstock nachgemessen: dann gilt die Zahl, nicht die Spanne.
    var isMeasured: Bool { measuredRaw == true }
    /// Könnte die Fläche über der Grenze liegen? Bei gemessener Fläche zählt nur die Zahl.
    var mayExceedAreaLimit: Bool { !isMeasured && AreaText.mayExceedLimit(areaCm2) }

    /// Nachgemessene Größe übernehmen (Breite mal Höhe in Zentimetern).
    mutating func setMeasured(widthCm: Double, heightCm: Double) {
        areaCm2 = max(0, widthCm) * max(0, heightCm)
        measuredRaw = true
    }
    /// Neuer Befund zu denselben Fotos nach einer Rückfrage: Von beiden Einschätzungen gilt je Angabe die strengere.
    /// `answers`: Angaben im Ursachen-Check der Stelle, falls es sie gibt.
    func stricter(than old: MoldAnalysis, answers: [String: CauseCheck.Answer] = [:]) -> MoldAnalysis {
        var result = self
        func higher(_ order: [String], _ a: String, _ b: String) -> String {
            (order.firstIndex(of: a) ?? 1) >= (order.firstIndex(of: b) ?? 1) ? a : b
        }
        result.moldLikely = moldLikely || old.moldLikely || old.kind == .mold
        result.depth = higher(["surface", "unknown", "into_material"], depth, old.depth)
        result.confidence = higher(["high", "medium", "low"], confidence, old.confidence)
        result.urgency = max(aiUrgency, old.aiUrgency).rawValue
        result.removal.diyOk = removal.diyOk && old.removal.diyOk
        // Ein Hinweis auf Wasser bleibt, auch wenn die KI die Ursachen jetzt anders gewichtet; ein Wasserschaden ebenso.
        if (old.pointsToWater && !pointsToWater) || (old.pointsToWater(with: answers) && !pointsToWater(with: answers)) { result.causes = old.causes }
        if old.kind == .waterDamage { result.finding.kind = old.finding.kind }
        if old.isMeasured {
            result.areaCm2 = old.areaCm2
            result.measuredRaw = true
        } else if !isMeasured {
            result.areaCm2 = max(areaCm2, old.areaCm2)
        }
        if !professional.needed {
            if old.professional.needed {
                result.professional = old.professional
            } else if Rules.needsProfessional(old, sensitive: false), !Rules.needsProfessional(result, sensitive: false) {
                result.professional.needed = true
                result.professional.reason = ""
            }
        }
        return result
    }

    /// Andere mögliche Erklärungen, ohne die Hauptantwort selbst.
    var alternatives: [Alternative] { (alternativesRaw ?? []).filter { $0.kind != finding.kind && !$0.tellApart.isEmpty } }
}

struct Alternative: Codable, Equatable, Hashable {
    var kind: String
    var tellApart: String

    enum CodingKeys: String, CodingKey { case kind, tellApart = "tell_apart" }

    var findingKind: FindingKind { FindingKind(rawValue: kind) ?? .other }
}

struct Finding: Codable, Equatable {
    var kind: String
    var title: String
    var summary: String
    var look: String
}

struct CauseEstimate: Codable, Equatable, Hashable {
    var cause: String
    var likelihood: Int
    var reason: String
}

struct Removal: Codable, Equatable {
    var diyOk: Bool
    var steps: [String]
    var materials: [String]
    var avoid: [String]

    enum CodingKeys: String, CodingKey { case diyOk = "diy_ok", steps, materials, avoid }
}

struct Professional: Codable, Equatable {
    var needed: Bool
    var trade: String
    var reason: String
}

/// Was auf dem Foto zu sehen ist.
enum FindingKind: String, CaseIterable {
    case mold, dampStain = "damp_stain", condensation, efflorescence, waterDamage = "water_damage", crack
    case paintDamage = "paint_damage", other

    var title: String { T("kind.\(rawValue)") }
    /// Mit Vorbehalt, wie es nach außen geht: „Verdacht auf Schimmel“, „Vermutlich Feuchtefleck“ (Nr. 37, kein Gutachten).
    var suspectedTitle: String { T("kind.suspected.\(rawValue)") }

    var symbol: String {
        switch self {
        case .mold: return "allergens.fill"
        case .dampStain: return "drop.circle.fill"
        case .condensation: return "humidity.fill"
        case .efflorescence: return "snowflake"
        case .waterDamage: return "drop.triangle.fill"
        case .crack: return "bolt.horizontal.fill"
        case .paintDamage: return "paintbrush.pointed.fill"
        case .other: return "questionmark.square.dashed"
        }
    }
}

/// Wie dringend: drei Stufen, die die App selbst nachschärft (siehe `Rules`).
enum Urgency: String, CaseIterable, Comparable {
    case observe
    case actSoon = "act_soon"
    case actNow = "act_now"

    var rank: Int { Urgency.allCases.firstIndex(of: self) ?? 1 }
    static func < (lhs: Urgency, rhs: Urgency) -> Bool { lhs.rank < rhs.rank }

    var title: String { T("urg.\(rawValue)") }
    var detail: String { T("urg.\(rawValue).d") }
}

/// Mögliche Ursachen.
enum Cause: String, CaseIterable {
    case ventilation, thermalBridge = "thermal_bridge", leak, risingDamp = "rising_damp", newBuilding = "new_building", other

    var title: String { T("cause.\(rawValue)") }
    var fix: String { T("cause.\(rawValue).fix") }

    var symbol: String {
        switch self {
        case .ventilation: return "wind"
        case .thermalBridge: return "thermometer.snowflake"
        case .leak: return "drop.fill"
        case .risingDamp: return "arrow.up.to.line"
        case .newBuilding: return "building.2.crop.circle"
        case .other: return "questionmark.circle"
        }
    }

    /// Ursachen, bei denen richtiges Lüften und Heizen der wichtigste Hebel ist.
    var airingHelps: Bool { [.ventilation, .thermalBridge, .newBuilding].contains(self) }
}

/// Räume für die Stellen.
enum Room: String, CaseIterable, Identifiable {
    case bedroom, living, kids, bathroom, kitchen, hallway, basement, other
    var id: String { rawValue }
    var title: String { T("room.\(rawValue)") }
    /// Am Satzanfang: „Im Bad“, „In der Küche“, „An einer Stelle“.
    var inRoom: String { T("room.in.\(rawValue)") }

    var symbol: String {
        switch self {
        case .bedroom: return "bed.double.fill"
        case .living: return "sofa.fill"
        case .kids: return "teddybear.fill"
        case .bathroom: return "shower.fill"
        case .kitchen: return "frying.pan.fill"
        case .hallway: return "door.left.hand.open"
        case .basement: return "stairs"
        case .other: return "square.dashed"
        }
    }

    /// Englischer Name für die KI (nichts Persönliches).
    var aiName: String {
        switch self {
        case .bedroom: return "bedroom"
        case .living: return "living room"
        case .kids: return "children's room"
        case .bathroom: return "bathroom"
        case .kitchen: return "kitchen"
        case .hallway: return "hallway"
        case .basement: return "basement"
        case .other: return "other room"
        }
    }
}

/// Eine Stelle in der Wohnung, die man über die Zeit beobachtet. Liegt nur auf dem iPhone.
@Model
final class Spot {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var roomRaw: String = "other"
    /// Eigene Bezeichnung, z. B. "Ecke hinter dem Schrank".
    var label: String = ""
    var kindRaw: String = "other"
    /// Antworten im Ursachen-Check, z. B. "outer_wall:y,laundry:n".
    var causeAnswersRaw: String = ""
    /// Von Hand erledigte Schritte des Fahrplans.
    var doneStepsRaw: String = ""
    var landlordNotifiedAt: Date?
    var nextCheckAt: Date?
    var resolvedAt: Date?
    /// Will der Nutzer für diese Stelle an das Kontrollfoto erinnert werden?
    var remindsMe: Bool = true
    /// Eigene Fassung der Mängelanzeige (leer = Vorlage), mit gewählter Frist und dem Datum, das dafür im Text steht.
    var letterDraft: String = ""
    var letterDays: Int = 14
    var letterDeadline: String = ""
    /// Sprache der Mängelanzeige (leer = Sprache der App).
    var letterLanguage: String = ""
    /// Seit wann die Stelle wieder da ist, nachdem sie erledigt oder nicht mehr zu sehen war.
    var returnedAt: Date?
    /// Stand beim Haken „Fachleute“: bekannte Gründe und das neueste Foto. Fehlt bei älteren Haken.
    var visitReasonsRaw: String?
    var visitCheckID: UUID?
    /// Frühere Antworten, die auf Wasser gedeutet haben und danach geändert wurden, je Stand durch „|“ getrennt.
    /// Sie zählen weiter, bis der Nutzer angibt, dass die Antwort falsch oder die Ursache behoben war.
    var notedAnswersRaw: String = ""
    /// Angaben „Ursache ist behoben“, neueste zuletzt, mit allem, was zum Zurücknehmen nötig ist.
    var causeFixesData: Data?
    @Relationship(deleteRule: .cascade, inverse: \SpotCheck.spot) var checks: [SpotCheck] = []

    init(room: Room, label: String, kind: FindingKind) {
        self.roomRaw = room.rawValue
        self.label = label
        self.kindRaw = kind.rawValue
    }

    var room: Room { Room(rawValue: roomRaw) ?? .other }
    var kind: FindingKind { FindingKind(rawValue: kindRaw) ?? .other }
    var isResolved: Bool { resolvedAt != nil }

    var title: String { label.isEmpty ? room.title : "\(room.title) · \(label)" }
    /// Nur die Stelle, wenn der Raum schon dasteht; ohne eigenen Namen die Art mit Vorbehalt.
    var name: String { label.isEmpty ? kind.suspectedTitle : label }

    /// „Wirkt größer als am 18. Dez.“ für Listen; bei einem Foto „Erst ein Foto“.
    var trendLine: String {
        guard let judged = strictest else { return T("spots.trend.single") }
        if showsReturn, judged.comparison.trend != .growing { return T("spots.trend.returned") }
        return judged.comparison.sentence(judged.base.date.shortDay)
    }

    /// Alle Fotos, ältestes zuerst.
    var timeline: [SpotCheck] { checks.sorted { $0.date < $1.date } }
    var first: SpotCheck? { timeline.first }
    var latest: SpotCheck? { timeline.last }
    /// Neuestes Foto mit Auswertung.
    var latestRated: SpotCheck? { timeline.last { $0.isRated } }
    var latestAnalysis: MoldAnalysis? { latestRated?.analysis }
    /// Fotos, die noch auf ihre Auswertung warten.
    var unrated: [SpotCheck] { timeline.filter { !$0.isRated } }
    /// Befunde aller Fotos vor dem neuesten Befund.
    var earlierAnalyses: [MoldAnalysis] { Array(allAnalyses.dropLast()) }
    var allAnalyses: [MoldAnalysis] { timeline.compactMap(\.analysis) }

    var trend: Growth.Trend {
        strictest?.comparison.trend ?? .unknown
    }

    /// Neuestes Foto gegen das vorige und das erste, das strengere Urteil gilt; dazu das Foto, auf dem es beruht.
    var strictest: (comparison: Growth.Comparison, base: SpotCheck)? {
        let checks = timeline
        return Growth.strictest(checks.map(\.sample), zeroMeansGone: kind != .crack).map { ($0.comparison, checks[$0.base]) }
    }

    /// Dasselbe Urteil für ein gerade aufgenommenes, noch nicht gespeichertes Foto. `replacing`: Foto, dessen Auswertung nachgeholt wird.
    func strictest(with now: Growth.Sample, replacing: SpotCheck? = nil) -> (comparison: Growth.Comparison, base: SpotCheck)? {
        let before = timeline.filter { $0.id != replacing?.id }
        return Growth.strictest(before.map(\.sample) + [now], zeroMeansGone: kind != .crack).map { ($0.comparison, before[$0.base]) }
    }

    /// War die Stelle schon einmal weg (erledigt und wieder geöffnet, oder auf einem Foto nicht mehr zu sehen)?
    /// Risse haben oft gar keine Fläche: Dort heißt 0 nicht „weg“.
    var isReturned: Bool { returnedAt != nil || kind != .crack && Growth.hasReturned(timeline.map(\.sample)) }

    /// „Wieder da“ steht groß da, bis Fachleute da waren; für die Schutzregeln zählt es dauerhaft.
    var showsReturn: Bool { isReturned && !isResolved && !doneSteps.contains("pro") }

    /// Wird die Stelle größer, bietet die App das Abschließen nicht an.
    var mayResolve: Bool { !isResolved && trend != .growing }

    /// Die eine Entscheidung zum Selbst-Entfernen für diese Stelle; `nil`, solange kein Foto ausgewertet ist.
    /// `adding`: gerade ausgewerteter, noch nicht gespeicherter Befund; `replacing`: Foto, dessen Auswertung er nachholt.
    func decision(sensitive: Bool, householdKnown: Bool = true, adding: MoldAnalysis? = nil, outline: Outline? = nil,
                  replacing: SpotCheck? = nil) -> RemovalDecision? {
        let entries = history(adding: adding, outline: outline, replacing: replacing)
        guard let analysis = entries.last(where: { $0.analysis != nil })?.analysis else { return nil }
        let returned = isReturned(entries, adding: adding)
        let visited = doneSteps.contains("pro")
            && visitHolds(entries, known: reasons(entries, returned: returned, sensitive: sensitive), sensitive: sensitive)
        return RemovalDecision(.init(analysis: analysis, earlier: Array(entries.compactMap(\.analysis).dropLast()), answers: causeAnswers,
                                     waterNoted: waterNoted, sensitive: sensitive, householdKnown: householdKnown, returned: returned,
                                     unratedPhoto: entries.last?.analysis == nil,
                                     professionalDone: visited))
    }

    // MARK: Haken „Fachleute waren da“

    private struct Entry {
        var id: UUID?
        var analysis: MoldAnalysis?
        var sample: Growth.Sample
    }

    private func history(adding: MoldAnalysis? = nil, outline: Outline? = nil, replacing: SpotCheck? = nil) -> [Entry] {
        var entries = timeline.filter { adding == nil || $0.id != replacing?.id }.map { Entry(id: $0.id, analysis: $0.analysis, sample: $0.sample) }
        if let adding {
            let outline = outline ?? replacing?.outline
            entries.append(Entry(id: replacing?.id, analysis: adding,
                                 sample: Growth.Sample(areaCm2: max(0, adding.areaCm2), measured: adding.isMeasured, outline: outline)))
        }
        return entries
    }

    private func isReturned(_ entries: [Entry], adding: MoldAnalysis?) -> Bool {
        returnedAt != nil || (adding?.kind ?? kind) != .crack && Growth.hasReturned(entries.map(\.sample))
    }

    /// Alle ernsten Gründe aus Fotos, Antworten und Verlauf.
    private func reasons(_ entries: [Entry], returned: Bool, sensitive: Bool) -> Set<Rules.Reason> {
        guard let analysis = entries.last(where: { $0.analysis != nil })?.analysis else { return [] }
        return RemovalDecision(.init(analysis: analysis, earlier: Array(entries.compactMap(\.analysis).dropLast()), answers: causeAnswers,
                                     waterNoted: waterNoted, sensitive: sensitive, returned: returned)).reasons
    }

    /// Der Haken gilt nur für den Stand, bei dem er gesetzt wurde. Er fällt, wenn ein Grund dazukommt, ein Foto erneut einen Wasserschaden
    /// oder „Jetzt handeln“ zeigt, oder die Stelle seither gewachsen ist.
    private func visitHolds(_ entries: [Entry], known: Set<Rules.Reason>, sensitive: Bool) -> Bool {
        guard doneSteps.contains("pro") else { return false }
        let samples = entries.map(\.sample), zeroMeansGone = kind != .crack
        // Ältere Haken ohne gemerkten Stand: Das neueste Foto zählt vorsichtshalber als neu.
        let since = entries.firstIndex { $0.id != nil && $0.id == visitCheckID } ?? max(0, entries.count - 2)
        let accepted = visitReasonsRaw.map(Self.decodeReasons)
            ?? reasons(Array(entries.prefix(since + 1)), returned: isReturned(Array(entries.prefix(since + 1)), adding: nil), sensitive: sensitive)
        guard known.isSubset(of: accepted) else { return false }

        let rated = entries.suffix(from: min(since, entries.count)).compactMap(\.analysis).map { analysis in
            // Auch das erste Bild einer Prüfung zählt, wenn das Folgefoto danach milder aussieht.
            ([analysis] + analysis.earlierInScan).reduce(into: Set<Rules.Reason>()) { $0.formUnion(Rules.reasons($1, sensitive: sensitive)) }
                .intersection(Rules.Reason.acute)
        }
        for (before, now) in zip(rated, rated.dropFirst()) where !now.isSubset(of: before) { return false }

        func grows(_ part: ArraySlice<Growth.Sample>) -> Bool { Growth.strictest(Array(part), zeroMeansGone: zeroMeansGone)?.comparison.trend == .growing }
        return !grows(samples.suffix(from: min(since, samples.count))) && (grows(samples.prefix(since + 1)) || !grows(samples[...]))
    }

    private static func decodeReasons(_ raw: String) -> Set<Rules.Reason> {
        Set(raw.split(separator: ",").compactMap { Rules.Reason(rawValue: String($0)) })
    }

    /// Haken „Fachleute waren da“ mit dem Stand von jetzt.
    func markProfessionalVisit(sensitive: Bool) {
        var steps = doneSteps
        steps.insert("pro")
        doneStepsRaw = steps.sorted().joined(separator: ",")
        rememberVisit(sensitive: sensitive)
    }

    private func rememberVisit(sensitive: Bool) {
        let entries = history()
        visitReasonsRaw = reasons(entries, returned: isReturned, sensitive: sensitive).map(\.rawValue).sorted().joined(separator: ",")
        visitCheckID = entries.last { $0.sample.rated || $0.sample.outline != nil }?.id
    }

    /// Gilt der Haken nach einer Änderung nicht mehr, steht der Schritt neu an, auch in der Liste der erledigten Schritte.
    func dropOutdatedVisit() {
        guard doneSteps.contains("pro") else { return }
        let entries = history()
        if !visitHolds(entries, known: reasons(entries, returned: isReturned, sensitive: false), sensitive: false) { doneSteps.remove("pro") }
    }

    // MARK: Hinweis auf Wasser

    /// Deuten Foto oder Antworten auf Wasser im Bau, und hat noch niemand angegeben, dass die Ursache behoben ist?
    var hasWaterHint: Bool { reasons(history(), returned: false, sensitive: false).contains(.water) }

    private var notedAnswers: [[String: CauseCheck.Answer]] {
        get { notedAnswersRaw.split(separator: "|").map { CauseCheck.decode(String($0)) } }
        set { notedAnswersRaw = Set(newValue.map(CauseCheck.encode)).subtracting([""]).sorted().joined(separator: "|") }
    }

    /// Bringen diese Antworten einen Hinweis auf Wasser, den kein Foto allein gibt?
    private func pointToWater(_ answers: [String: CauseCheck.Answer]) -> Bool {
        // Auch das erste Bild einer Prüfung mit Folgefoto zählt, wie in `RemovalDecision`.
        CauseCheck.waterSigns.contains { answers[$0] == .yes }
            || allAnalyses.flatMap { [$0] + $0.earlierInScan }.contains { !$0.pointsToWater && $0.pointsToWater(with: answers) }
    }

    /// Haben frühere, inzwischen geänderte Antworten auf Wasser gedeutet?
    private var waterNoted: Bool { notedAnswers.contains(where: pointToWater) }

    /// Kommt der Hinweis (auch) aus Antworten? Dann lässt er sich durch Berichtigen aufheben, soweit kein Foto ihn trägt.
    var hasWaterHintFromAnswers: Bool { waterNoted || pointToWater(causeAnswers) }

    /// Muss die App beim Ändern dieser gespeicherten Antwort fragen, ob sie falsch war oder die Ursache behoben ist?
    func waterHintUses(_ id: String, changingTo new: CauseCheck.Answer?) -> Bool {
        waterHintAnswer(id).map { $0 != new } ?? false
    }

    /// Gezählte Antwort auf diese Frage, die einen Hinweis auf Wasser stützt; sonst `nil`. Sie kann von der angezeigten abweichen,
    /// wenn eine frühere Antwort noch gilt.
    func waterHintAnswer(_ id: String) -> CauseCheck.Answer? {
        (notedAnswers + [causeAnswers]).first { CauseCheck.supportsWater(id, in: $0) && pointToWater($0) }?[id]
    }

    /// Antworten aus dem Ursachen-Check speichern.
    /// `corrected`: Fragen, bei denen der Nutzer angibt, dass die alte Antwort falsch war. Nur deren Hinweis fällt weg; Fotos bleiben unberührt.
    /// `causeFixed`: Der Nutzer gibt an, dass die Ursache behoben ist.
    func saveAnswers(_ answers: [String: CauseCheck.Answer], corrected: Set<String> = [], causeFixed: Bool = false) {
        if !corrected.isEmpty {
            func without(_ old: [String: CauseCheck.Answer]) -> [String: CauseCheck.Answer] { old.filter { !corrected.contains($0.key) } }
            notedAnswers = notedAnswers.map(without).filter(pointToWater)
            causeAnswersRaw = CauseCheck.encode(without(causeAnswers))
            // Der Haken „Fachleute“ deckt ein späteres Wasserzeichen nur, wenn es bei seinem Setzen schon eines gab.
            if !hasWaterHint { setVisit(water: false) }
        }
        if causeFixed { markCauseFixed() }
        causeAnswers = answers
    }

    private func setVisit(water: Bool) {
        guard let raw = visitReasonsRaw else { return }
        var known = Self.decodeReasons(raw)
        if water { known.insert(.water) } else { known.remove(.water) }
        visitReasonsRaw = known.map(\.rawValue).sorted().joined(separator: ",")
    }

    private struct CauseFix: Codable {
        var date: Date
        /// Fotos, deren Wasser-Hinweis mit dieser Angabe endete.
        var checks: [UUID]
        var answers: String
        var noted: String
        /// Der Haken „Fachleute“ kannte den Hinweis; dazu das Foto, an dem er hängt.
        var visitCheck: UUID?
        var visitKnewWater: Bool
    }

    private var causeFixes: [CauseFix] {
        get { causeFixesData.flatMap { try? JSONDecoder().decode([CauseFix].self, from: $0) } ?? [] }
        set { causeFixesData = newValue.isEmpty ? nil : try? JSONEncoder().encode(newValue) }
    }

    /// Wann der Nutzer zuletzt angegeben hat, dass die Ursache behoben ist.
    var causeFixedAt: Date? { causeFixes.last?.date }

    /// Ausdrückliche Angabe des Nutzers: Leck oder Feuchte ist behoben. Alte Antworten zu Wasser gelten dann nicht mehr;
    /// zeigt ein neues Foto oder eine neue Antwort wieder Anzeichen, ist der Hinweis zurück.
    func markCauseFixed(at date: Date = .now) {
        let open = checks.filter { $0.analysis.map { $0.causeFixedRaw != true } ?? false }
        causeFixes.append(CauseFix(date: date, checks: open.map(\.id), answers: causeAnswersRaw, noted: notedAnswersRaw, visitCheck: visitCheckID,
                                   visitKnewWater: visitReasonsRaw.map { Self.decodeReasons($0).contains(.water) } ?? false))
        for check in open { check.markCauseFixed() }
        causeAnswersRaw = CauseCheck.encode(causeAnswers.filter { !CauseCheck.waterQuestions.contains($0.key) })
        notedAnswersRaw = ""
        setVisit(water: false)
    }

    /// Nimmt die letzte Angabe zurück: Hinweise aus Fotos und Antworten von damals gelten wieder. Ein altes „Ja“ zu Wasser
    /// steht dann auch wieder im Ursachen-Check, damit es sich berichtigen lässt; andere neuere Antworten bleiben.
    func undoCauseFixed() {
        guard let fix = causeFixes.popLast() else { return }
        for check in checks where fix.checks.contains(check.id) { check.markCauseFixed(false) }
        let old = CauseCheck.decode(fix.answers), restored = old.filter { CauseCheck.waterQuestions.contains($0.key) }
        notedAnswers += fix.noted.split(separator: "|").map { CauseCheck.decode(String($0)) } + (pointToWater(old) ? [old] : [])
        if fix.visitKnewWater, fix.visitCheck != nil, fix.visitCheck == visitCheckID { setVisit(water: true) }
        causeAnswers = causeAnswers.merging(restored) { now, old in old == .yes ? old : now }
    }

    /// Erstes gegen letztes Foto (für die Mängelanzeige).
    var trendSinceFirst: Growth.Comparison? {
        guard checks.count >= 2, let first, let latest else { return nil }
        return Growth.compare(first.sample, latest.sample)
    }

    var causeAnswers: [String: CauseCheck.Answer] {
        get { CauseCheck.decode(causeAnswersRaw) }
        set {
            // Ein Hinweis bleibt gemerkt, auch wenn die Antworten sich ändern; aufheben geht nur ausdrücklich (`saveAnswers`, `markCauseFixed`).
            let old = causeAnswers
            if old != newValue, pointToWater(old) { notedAnswers.append(old) }
            causeAnswersRaw = CauseCheck.encode(newValue)
            dropOutdatedVisit()
        }
    }

    /// Wieder öffnen. `returned`: Die Stelle ist wieder da, Fachleute und Entfernen stehen neu an.
    /// Sonst war das Abschließen ein Versehen, und alles bleibt, wie es war.
    func reopen(returned: Bool = true) {
        guard isResolved else { return }
        resolvedAt = nil
        if returned { markReturned() }
    }

    /// Die Stelle ist wieder da: Alle Schritte und die Meldung an die Vermietung stehen neu an.
    func markReturned() {
        returnedAt = .now
        doneSteps = []
        landlordNotifiedAt = nil
    }

    /// Ein einzelnes Foto entfernen. Das letzte Foto bleibt immer; dann wird die ganze Stelle gelöscht.
    func remove(_ check: SpotCheck, from context: ModelContext) {
        guard checks.count >= 2 else { return }
        checks.removeAll { $0.id == check.id }
        context.delete(check)
        if let kind = latestAnalysis?.kind { kindRaw = kind.rawValue }
    }

    var doneSteps: Set<String> {
        get { Set(doneStepsRaw.split(separator: ",").map(String.init)) }
        set {
            let had = doneSteps.contains("pro")
            doneStepsRaw = newValue.sorted().joined(separator: ",")
            if !newValue.contains("pro") {
                visitReasonsRaw = nil
                visitCheckID = nil
            } else if !had {
                rememberVisit(sensitive: false)
            }
        }
    }

    /// Ursachen nach KI-Einschätzung und eigenem Check, wahrscheinlichste zuerst.
    var rankedCauses: [CauseCheck.Ranked] {
        CauseCheck.rank(ai: latestAnalysis?.causes ?? [], answers: causeAnswers)
    }

    var isCheckDue: Bool {
        guard !isResolved, let nextCheckAt else { return false }
        return Calendar.current.startOfDay(for: nextCheckAt) <= Calendar.current.startOfDay(for: .now)
    }
}

/// Ein Foto einer Stelle mit Einschätzung.
@Model
final class SpotCheck {
    var id: UUID = UUID()
    var date: Date = Date()
    @Attribute(.externalStorage) var photo: Data?
    var analysisData: Data?
    var areaCm2: Double = 0
    /// Umriss, den der Nutzer selbst um den Fleck gezogen hat (`Outline.encoded`); fehlt bei älteren Fotos.
    var outlineRaw: String?
    /// Herkunft des Datums (`PhotoDate.Source`); fehlt bei älteren Fotos, dann ist `date` nur der Tag des Speicherns.
    var dateSourceRaw: String?
    var spot: Spot?

    init(analysis: MoldAnalysis, photo: Data?, date: Date = .now, outline: Outline? = nil, dateSource: PhotoDate.Source? = nil) {
        self.date = date
        self.photo = photo
        self.dateSourceRaw = dateSource?.rawValue
        self.outlineRaw = outline?.encoded
        rate(analysis)
    }

    /// Foto ohne Auswertung (kein Netz, Dienst pausiert). Die Auswertung lässt sich nachholen.
    init(unrated photo: Data?, date: PhotoDate) {
        self.date = date.date
        self.photo = photo
        self.dateSourceRaw = date.source.rawValue
    }

    /// Auswertung eintragen, auch nachträglich.
    func rate(_ analysis: MoldAnalysis) {
        analysisData = try? JSONEncoder().encode(analysis)
        areaCm2 = max(0, analysis.areaCm2)
    }

    var isRated: Bool { analysisData != nil }

    /// Bestätigtes Aufnahmedatum; `nil`, wenn nur der Tag des Speicherns bekannt ist.
    var photoDate: PhotoDate? {
        get { dateSourceRaw.flatMap(PhotoDate.Source.init(rawValue:)).map { PhotoDate(date: date, source: $0) } }
        set {
            guard let newValue else { return }
            date = newValue.date
            dateSourceRaw = newValue.source.rawValue
        }
    }
    var isDateConfirmed: Bool { photoDate != nil }

    var outline: Outline? {
        get { Outline(encoded: outlineRaw) }
        set { outlineRaw = newValue?.encoded }
    }

    var sample: Growth.Sample { Growth.Sample(areaCm2: areaCm2, measured: isMeasured, outline: outline, rated: isRated) }

    /// Später nachgemessen: Die eigene Messung ersetzt die Schätzung aus dem Foto, auch für die Regeln.
    func setMeasured(widthCm: Double, heightCm: Double) {
        guard var changed = analysis else { return }
        changed.setMeasured(widthCm: widthCm, heightCm: heightCm)
        analysisData = try? JSONEncoder().encode(changed)
        areaCm2 = changed.areaCm2
    }

    func markCauseFixed(_ fixed: Bool = true) {
        guard var changed = analysis else { return }
        changed.markCauseFixed(fixed)
        analysisData = try? JSONEncoder().encode(changed)
    }

    var analysis: MoldAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(MoldAnalysis.self, from: $0) }
    }

    /// Fläche mit dem Zollstock nachgemessen (sonst aus dem Foto geschätzt).
    var isMeasured: Bool { analysis?.isMeasured ?? false }
    /// Herkunft der Fläche: „selbst gemessen“ oder „aus dem Foto geschätzt“.
    var areaSource: String { isMeasured ? T("area.source.self") : T("area.source.photo") }
    /// Fläche mit Herkunft: geschätzt „etwa 900 cm²“, gemessen „900 cm²“.
    var areaText: String { AreaText.label(areaCm2, measured: isMeasured) }
}

/// Ein Messwert vom Hygrometer (Luftfeuchte und Temperatur).
@Model
final class ClimateReading {
    var id: UUID = UUID()
    var date: Date = Date()
    var roomRaw: String = "living"
    var humidity: Double = 50
    var temperature: Double = 20

    init(room: Room, humidity: Double, temperature: Double, date: Date = .now) {
        self.roomRaw = room.rawValue
        self.humidity = humidity
        self.temperature = temperature
        self.date = date
    }

    var room: Room { Room(rawValue: roomRaw) ?? .other }
}

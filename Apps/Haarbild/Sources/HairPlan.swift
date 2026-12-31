import Foundation
import Observation
import PhotoCore

/// Ein Schritt der persönlichen Pflege-Routine, den man abhaken kann.
struct CareItem: Codable, Equatable, Identifiable {
    var id: String
    var title: String
    var detail: String
    /// Wie oft pro Woche (7 = täglich).
    var timesPerWeek: Int
    /// Vorschlag aus einem Haar-Check (statt aus dem Fragebogen).
    var fromCheck: Bool = false

    var isDaily: Bool { timesPerWeek >= 7 }

    /// Schritte der Grund-Routine folgen der gewählten Sprache; übernommene Vorschläge bleiben, wie sie entstanden sind.
    private static let baseIDs: Set<String> = ["massage", "wash", "moisture", "loose", "heat", "doctor"]
    var shownTitle: String { Self.baseIDs.contains(id) ? T("care.\(id)") : title }
    var shownDetail: String {
        guard Self.baseIDs.contains(id) else { return detail }
        let why = id == "wash" ? T("care.wash.why", timesPerWeek) : T("care.\(id).why")
        return T("care.\(id).d") + " " + why
    }
}

/// Persönlicher 6-Monats-Plan aus dem Fragebogen. Wird nur auf dem iPhone gespeichert.
struct HairPlan: Codable, Equatable {
    enum Sex: String, Codable { case male, female, other }
    enum Onset: String, Codable { case sudden, months, years, unsure }

    /// Länge des Beobachtungs-Zeitraums (Haar wächst langsam: Veränderung sieht man erst nach Monaten).
    static let blockWeeks = 24
    /// So viele Schritte füllt ein Check höchstens auf. Was schon übernommen ist, bleibt auch, wenn später ein Grundschritt dazukommt.
    static let maxRoutine = 6

    var sex: Sex
    var age: Int
    var concern: String
    var onset: Onset
    var family: String
    /// Leer = noch nicht angegeben.
    var hairType: String
    var washesPerWeek: Int
    var rhythmWeeks: Int
    /// Leer = noch nicht angegeben („Noch nichts“ ist eine eigene Antwort).
    var currentCare: [String]
    var routine: [CareItem]
    var startDate: Date
    /// Wann „plötzlich“ angegeben wurde. `nil` bei allen anderen Antworten.
    var onsetDate: Date?
    /// `false` = `washesPerWeek` ist nur die Vorgabe. Fehlt in älteren Plänen: Dort wurde immer gefragt.
    var hasWashes: Bool?
    var washesAnswered: Bool { hasWashes ?? true }

    /// Bereich, den „Heute“ zeigt: der aus der Sorge im Fragebogen, sonst der Ansatz.
    var focusZone: HairZone {
        switch concern {
        case "top", "part": return .top
        case "crown": return .crown
        default: return .hairline
        }
    }

    /// Plötzlicher Ausfall gehört ärztlich abgeklärt.
    var suggestsDoctor: Bool { onset == .sudden }

    /// „In den letzten Wochen“ stimmt nur acht Wochen lang. Danach steht der Hinweis in der Vergangenheit da.
    func onsetIsRecent(now: Date = .now) -> Bool {
        onset == .sudden && now.timeIntervalSince(onsetDate ?? startDate) < 56 * 24 * 3600
    }

    /// Hinweis zum plötzlichen Ausfall aus dem Fragebogen, `nil` ohne diese Angabe.
    func onsetNote(now: Date = .now) -> String? {
        guard suggestsDoctor else { return nil }
        return onsetIsRecent(now: now) ? T("doctor.sudden") : T("doctor.sudden.past")
    }

    /// Erwartete Skala aus dem Fragebogen (die KI entscheidet nach dem Foto).
    var expectedScale: HairScale {
        switch sex {
        case .male: return .norwood
        case .female: return .ludwig
        case .other: return .none
        }
    }

    var blockEnd: Date {
        Calendar.current.date(byAdding: .weekOfYear, value: Self.blockWeeks, to: startDate) ?? startDate
    }

    /// Termine im Zeitraum (erster Termin = Startbild).
    var checkDates: [Date] { dates(from: startDate) }

    private func dates(from start: Date) -> [Date] {
        let step = max(rhythmWeeks, 1)
        return stride(from: 0, through: Self.blockWeeks, by: step).compactMap {
            Calendar.current.date(byAdding: .weekOfYear, value: $0, to: start)
        }
    }

    /// Termine des laufenden Halbjahres. Nach 24 Wochen beginnt von selbst das nächste.
    func currentDates(now: Date = .now) -> [Date] {
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: startDate), to: calendar.startOfDay(for: now)).day ?? 0
        let blocks = max(days - 1, 0) / (Self.blockWeeks * 7)
        let start = calendar.date(byAdding: .weekOfYear, value: blocks * Self.blockWeeks, to: startDate) ?? startDate
        return dates(from: start)
    }

    /// Letzter Termin des laufenden Halbjahres, liegt nie in der Vergangenheit.
    func currentEnd(now: Date = .now) -> Date { currentDates(now: now).last ?? blockEnd }

    /// Fragebogen neu beantwortet: Beginn, Rhythmus und übernommene Vorschläge bleiben erhalten.
    func keeping(_ old: HairPlan) -> HairPlan {
        var plan = self
        plan.startDate = old.startDate
        plan.rhythmWeeks = old.rhythmWeeks
        // Der Fragebogen fragt nicht nach Haar und Pflege: Was auf der Pflege-Seite steht, gilt weiter.
        if plan.hairType.isEmpty { plan.hairType = old.hairType }
        if !plan.washesAnswered {
            plan.washesPerWeek = old.washesPerWeek
            plan.hasWashes = old.hasWashes
        }
        if plan.currentCare.isEmpty { plan.currentCare = old.currentCare }
        plan.routine = plan.base + old.routine.filter(\.fromCheck)
        return plan
    }

    /// Nummer des Termins, zu dem ein Check an diesem Tag zählt (0 = Start): ab einer Woche vorher, wie `window(of:in:)`.
    func place(of date: Date, calendar: Calendar = TextLanguage.calendar) -> Int {
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: startDate), to: calendar.startOfDay(for: date)).day ?? 0
        return Int((Double(days + 7) / Double(max(rhythmWeeks, 1) * 7)).rounded(.down))
    }

    /// Der nächste Termin im festen Takt ab dem Startbild: Wer ein paar Tage zu spät ist, verschiebt die übrigen Termine nicht.
    /// Zwischen zwei Checks liegen immer mindestens zwei Wochen.
    func nextCheck(after last: Date?, calendar: Calendar = TextLanguage.calendar) -> Date {
        guard let last else { return startDate }
        let step = max(rhythmWeeks, 1) * 7
        guard last >= calendar.startOfDay(for: startDate) else { return calendar.date(byAdding: .day, value: step, to: last) ?? last }
        let term = calendar.date(byAdding: .day, value: (place(of: last, calendar: calendar) + 1) * step, to: startDate) ?? last
        let earliest = calendar.date(byAdding: .day, value: 14, to: last) ?? last
        return max(term, earliest)
    }

    /// Das erste gültige Startbild legt den Beginn fest, nicht der Tag des Fragebogens.
    func starting(at first: Date) -> HairPlan {
        var plan = self
        plan.startDate = first
        return plan
    }

    /// Grund-Routine nach dem Stand aller Antworten.
    var base: [CareItem] {
        Self.baseRoutine(hairType: hairType, washes: washesPerWeek, concern: concern, currentCare: currentCare, sex: sex)
    }

    /// Antwort auf der Pflege-Seite: Die Grund-Routine richtet sich neu aus. Vorschläge aus Checks bleiben, selbst gelöschte Schritte bleiben weg.
    mutating func answer(_ change: (inout HairPlan) -> Void) {
        let present = Set(routine.map(\.id))
        let deleted = Set(base.map(\.id)).subtracting(present)
        let fromChecks = routine.filter(\.fromCheck)
        change(&self)
        routine = base.filter { !deleted.contains($0.id) } + fromChecks
    }

    /// Wie oft eine Empfehlung der KI pro Woche gemeint ist.
    func timesPerWeek(for frequency: String) -> Int {
        switch frequency {
        case "daily": return 7
        case "weekly": return 1
        default: return min(max(washesPerWeek, 1), 7)
        }
    }

    /// Übernimmt die Vorschläge eines Checks in die Routine. Eigene Schritte aus dem Fragebogen bleiben,
    /// ältere Vorschläge aus Checks werden ersetzt. Höchstens `maxRoutine` Schritte.
    mutating func adopt(_ suggestions: [CareSuggestion]) {
        var kept = routine.filter { !$0.fromCheck }
        let keptTitles = Set(kept.map { $0.title.lowercased() })
        for suggestion in suggestions where !keptTitles.contains(suggestion.title.lowercased()) {
            guard kept.count < Self.maxRoutine else { break }
            kept.append(CareItem(id: "ai." + HairPlan.slug(suggestion.title), title: suggestion.title,
                                 detail: suggestion.reason.isEmpty ? suggestion.detail : "\(suggestion.detail) \(suggestion.reason)", timesPerWeek: timesPerWeek(for: suggestion.frequency), fromCheck: true))
        }
        routine = kept
    }

    static func slug(_ text: String) -> String {
        let allowed = text.lowercased().unicodeScalars.map { CharacterSet.alphanumerics.contains($0) ? Character($0) : "-" }
        return String(allowed).split(separator: "-").joined(separator: "-")
    }

    /// Grund-Routine aus den Antworten: sanfte, alltägliche Schritte.
    static func baseRoutine(hairType: String, washes: Int, concern: String, currentCare: [String], sex: Sex) -> [CareItem] {
        var items: [CareItem] = [
            CareItem(id: "massage", title: T("care.massage"), detail: T("care.massage.d") + " " + T("care.massage.why"), timesPerWeek: 7),
            CareItem(id: "wash", title: T("care.wash"), detail: T("care.wash.d") + " " + T("care.wash.why", min(max(washes, 1), 7)), timesPerWeek: min(max(washes, 1), 7))
        ]
        if hairType == "curly" || hairType == "coily" {
            items.append(CareItem(id: "moisture", title: T("care.moisture"), detail: T("care.moisture.d") + " " + T("care.moisture.why"), timesPerWeek: 2))
        }
        if concern == "part" || sex == .female || hairType == "coily" {
            items.append(CareItem(id: "loose", title: T("care.loose"), detail: T("care.loose.d") + " " + T("care.loose.why"), timesPerWeek: 7))
        } else {
            items.append(CareItem(id: "heat", title: T("care.heat"), detail: T("care.heat.d") + " " + T("care.heat.why"), timesPerWeek: min(max(washes, 1), 7)))
        }
        if currentCare.contains("doctor") {
            // Nur zum Festhalten, was ärztlich besprochen wurde: Haarbild gibt dazu keinen Rat.
            items.append(CareItem(id: "doctor", title: T("care.doctor"), detail: T("care.doctor.d") + " " + T("care.doctor.why"), timesPerWeek: 7))
        }
        return items
    }

    static func make(from answers: OnboardingAnswers, now: Date = .now) -> HairPlan {
        let sex = Sex(rawValue: answers["sex"] ?? "") ?? .other
        let year = answers.int("birthYear") ?? TextLanguage.calendar.component(.year, from: now) - 30
        let washes = min(max(answers.int("washes") ?? 3, 1), 7)
        let rhythm = answers.int("rhythm") ?? 4
        let hairType = answers["hairType"] ?? ""
        let concern = answers["concern"] ?? "general"
        let care = answers.list("care")
        return HairPlan(
            sex: sex,
            age: max(18, AgeGate.age(birthYear: year, now: now)),
            concern: concern,
            onset: Onset(rawValue: answers["onset"] ?? "") ?? .unsure,
            family: answers["family"] ?? "unknown",
            hairType: hairType,
            washesPerWeek: washes,
            rhythmWeeks: [4, 6, 8].contains(rhythm) ? rhythm : 4,
            currentCare: care,
            routine: baseRoutine(hairType: hairType, washes: washes, concern: concern, currentCare: care, sex: sex),
            startDate: now,
            onsetDate: answers["onset"] == Onset.sudden.rawValue ? now : nil,
            hasWashes: answers.int("washes") != nil
        )
    }
}

extension HairPlan {
    /// Sorge in einfachen englischen Worten für die KI.
    var concernPrompt: String {
        switch concern {
        case "temples": return "receding temples"
        case "top": return "thinning on top"
        case "crown": return "thinning crown"
        case "part": return "widening part"
        case "care": return "no hair loss, wants healthy hair and scalp"
        default: return "hair feels thinner overall"
        }
    }

    var onsetPrompt: String { onsetPrompt(now: .now) }

    func onsetPrompt(now: Date) -> String {
        switch onset {
        case .sudden where !onsetIsRecent(now: now): return "started suddenly, but more than two months ago"
        case .sudden: return "suddenly, within the last weeks"
        case .months: return "a few months"
        case .years: return "more than a year"
        case .unsure: return "not sure"
        }
    }
}

/// Lädt und speichert den Plan.
@MainActor
@Observable
final class PlanStore {
    nonisolated static let key = "haarbild.plan"
    /// Ein Plan, der sich nicht lesen ließ, liegt hier beiseite, statt vom nächsten überschrieben zu werden.
    nonisolated static let brokenKey = "haarbild.plan.broken"
    private let defaults: UserDefaults
    var plan: HairPlan? {
        didSet { save() }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        guard let data = defaults.data(forKey: Self.key) else { return }
        if let saved = try? JSONDecoder().decode(HairPlan.self, from: data) {
            plan = saved
        } else {
            defaults.set(data, forKey: Self.brokenKey)
        }
    }

    private func save() {
        guard let plan else {
            defaults.removeObject(forKey: Self.key)
            return
        }
        // Lässt er sich nicht schreiben, bleibt der letzte gute Stand.
        if let data = try? JSONEncoder().encode(plan) { defaults.set(data, forKey: Self.key) }
    }
}

/// Eigener Eindruck zum Verlauf, nur angetippt, nie aus Text gelesen.
enum HairFeeling: String, CaseIterable {
    case thinner, same, denser

    var title: String { T("feel.\(rawValue)") }

    /// Was gerade als Angabe gilt: Der Schalter für starken Ausfall heißt „lichter“ und geht vor.
    static func stated(_ raw: String, hasLoss: Bool) -> HairFeeling? { hasLoss ? .thinner : HairFeeling(rawValue: raw) }

    /// Sagt das Urteil aus den Fotos etwas anderes als die Person? Ohne Vergleich sagen die Fotos nichts, also auch nichts Gegenteiliges.
    /// - Parameter isThinner: In einem Bereich ist „lichter“ schon bestätigt.
    func differs(from verdict: HairMath.Verdict, isThinner: Bool = false) -> Bool {
        if self == .thinner, isThinner { return false }
        switch verdict {
        case .first, .notComparable: return false
        case .unchanged, .pending: return self != .same
        case .thinner: return self != .thinner
        case .denser: return self != .denser
        }
    }
}

/// Reine Rechenlogik rund um Haar-Checks (testbar ohne Ansichten).
enum HairMath {
    /// Veränderung je Zone zwischen zwei Checks (nur Zonen, die beide Male sichtbar waren).
    static func zoneDeltas(from before: HairAnalysis, to after: HairAnalysis) -> [ZoneDelta] {
        HairZone.allCases.compactMap { zone in
            guard let old = before.density(zone), let new = after.density(zone) else { return nil }
            return ZoneDelta(zone: zone, before: old, after: new)
        }
    }

    /// Kleine Unterschiede kommen oft von Licht und Winkel: erst ab 1,5 Punkten auf der internen Skala
    /// wird eine Veränderung gemeldet, sonst "unverändert".
    static func trend(_ delta: Double) -> Trend {
        // Auf Hundertstel gerundet: 6,6 minus 5,1 ist im Rechner etwas weniger als 1,5.
        let rounded = (delta * 100).rounded() / 100
        if rounded >= 1.5 { return .up }
        if rounded <= -1.5 { return .down }
        return .stable
    }

    /// `.unsure`: Dieser Check weicht ab, bestätigt ist noch nichts.
    enum Trend { case up, stable, down, unsure }

    /// Rohe Veränderung zwischen zwei Auswertungen, ohne Bestätigung. Was die App zeigt, kommt aus `states` (HairTrend.swift).
    /// Jeder Bereich zählt für sich: Geht nur der Ansatz deutlich zurück, darf ein
    /// Durchschnitt über alle Bereiche das nicht verdecken.
    struct Change: Equatable {
        let verdict: Verdict
        /// Bereich, den das Urteil nennt. `nil`: nichts verändert oder alle Bereiche in dieselbe Richtung.
        var zone: HairZone?
        /// Richtung je Bereich, der beide Male im Bild war.
        var trends: [HairZone: Trend] = [:]
        /// Bereiche, die um mindestens drei Punkte lichter geworden sind: „deutlich“ statt „etwas“.
        var strong: Set<HairZone> = []
        /// Die genannte Veränderung selbst ist so groß.
        var isStrong = false
    }

    /// Urteil je Bereich, genannt wird die stärkste Veränderung. Bei Gleichstand geht „lichter“ vor.
    static func change(from before: HairAnalysis?, to after: HairAnalysis) -> Change {
        guard let before else { return Change(verdict: .first) }
        if after.comparable == "no" { return Change(verdict: .notComparable) }
        let deltas = zoneDeltas(from: before, to: after)
        guard !deltas.isEmpty else { return Change(verdict: .notComparable) }
        var trends: [HairZone: Trend] = [:]
        for delta in deltas { trends[delta.zone] = trend(delta.change) }
        let changed = deltas.filter { trends[$0.zone] != .stable }
        guard var strongest = changed.first else { return Change(verdict: .unchanged, trends: trends) }
        for delta in changed.dropFirst() {
            let size = abs(delta.change), best = abs(strongest.change)
            if size > best || (size == best && delta.change < 0 && strongest.change > 0) { strongest = delta }
        }
        let isDown = strongest.change < 0
        let everywhere = deltas.count > 1 && changed.count == deltas.count && changed.allSatisfy { ($0.change < 0) == isDown }
        return Change(verdict: isDown ? .thinner : .denser, zone: everywhere ? nil : strongest.zone, trends: trends)
    }

    /// Nur das Urteil, ohne Bereich.
    static func verdict(from before: HairAnalysis?, to after: HairAnalysis) -> Verdict {
        change(from: before, to: after).verdict
    }

    /// `.pending`: ein Unterschied, den erst weitere passende Checks bestätigen müssten, oder zu unsichere Fotos.
    enum Verdict { case first, unchanged, pending, denser, thinner, notComparable }

    /// Ein Punkt im Fahrplan-Diagramm: angezeigte Stufe einer Zone bei einem Check.
    struct ChartPoint: Equatable {
        let date: Date
        let zone: HairZone
        let level: DensityLevel
        /// false = Check zählt nicht für den Verlauf (nicht vergleichbar, korrigiert): grau, ändert keine Stufe.
        let counts: Bool
    }

    /// Ein Eintrag für die Stufen-Rechnung: Datum, Auswertung und ob der Check für den Verlauf zählt.
    struct LevelEntry {
        let date: Date
        let analysis: HairAnalysis
        let counts: Bool
        /// Neues Startbild (nach Schneiden, Färben oder Rasieren): Ab hier beginnt der Vergleich neu.
        var startsNew = false
        /// Das Haar sah anders aus als auf dem Foto davor, ob neues Startbild oder nicht.
        var changed = false
    }

    /// Die eine Quelle für die gezeigte Stufe je Check und Zone (Messlatte Nr. 37/38). Ergebnis, Heute, Liste,
    /// Zeitreise, Arzt-Blatt und Teilen zeigen alle dieses Wort. Eine Zone wechselt die Stufe nur, wenn die
    /// Veränderung bestätigt ist, genau wie beim Urteil. Nicht zählende Checks behalten die bisherige Stufe.
    /// - Parameter entries: in zeitlicher Reihenfolge (älteste zuerst). Rückgabe: eine Zuordnung je Eintrag.
    static func heldLevels(_ entries: [LevelEntry]) -> [[HairZone: DensityLevel]] { states(entries).map(\.levels) }

    static func entries(_ checks: [HairCheck]) -> [LevelEntry] {
        checks.compactMap { check in
            check.analysis.map { LevelEntry(date: check.date, analysis: $0, counts: check.countsForTrend, startsNew: check.startsNew, changed: check.isChanged) }
        }
    }

    /// Gezeigte Stufen eines gespeicherten Checks, gerechnet über alle Checks bis zu ihm.
    static func heldLevels(of check: HairCheck, in checks: [HairCheck]) -> [HairZone: DensityLevel] {
        state(of: check, in: checks)?.levels ?? [:]
    }

    /// Gezeigte Stufen für ein neues, noch nicht gespeichertes Ergebnis.
    static func heldLevels(new analysis: HairAnalysis, date: Date = .now, history checks: [HairCheck]) -> [HairZone: DensityLevel] {
        story(new: analysis, date: date, history: checks).levels
    }

    /// Stufen fürs Diagramm, aus derselben Quelle wie alle anderen Ansichten.
    /// - Parameter checks: in zeitlicher Reihenfolge (älteste zuerst).
    static func chartPoints(_ checks: [HairCheck]) -> [ChartPoint] {
        let list = entries(checks)
        let levels = heldLevels(list)
        var points: [ChartPoint] = []
        for (entry, held) in zip(list, levels) {
            for zone in HairZone.allCases {
                if let level = held[zone] {
                    points.append(ChartPoint(date: entry.date, zone: zone, level: level, counts: entry.counts))
                }
            }
        }
        return points
    }

    /// Letzter belastbarer Check vor `check`: die Grundlage für Urteil und Naht.
    static func previousReliable(before check: HairCheck, in checks: [HairCheck]) -> HairCheck? {
        checks.filter { $0 !== check && $0.date < check.date && $0.countsForTrend }.max { $0.date < $1.date }
    }

    /// Letzter echter Check (ohne eingelesene Fotos): Er bestimmt den nächsten Termin.
    static func lastCheck(_ checks: [HairCheck]) -> HairCheck? {
        checks.filter { !$0.isImported }.max { $0.date < $1.date }
    }

    /// Tag, von dem der nächste Termin zählt. Ein nicht als Startbild angenommenes Foto zählt nicht: Das Startbild steht dann noch aus.
    static func scheduleDate(_ checks: [HairCheck]) -> Date? {
        checks.filter { !$0.isImported && $0.role != HairCheck.Role.noStart.rawValue }.map(\.date).max()
    }

    /// Ganze Wochen zwischen zwei Tagen, gerundet (40 Tage = 6 Wochen, nicht 5).
    static func weeksBetween(_ start: Date, _ end: Date, calendar: Calendar = TextLanguage.calendar) -> Int {
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: start), to: calendar.startOfDay(for: end)).day ?? 0
        return max(Int((Double(days) / 7).rounded()), 0)
    }

    /// Pflege für heute: tägliche Schritte zuerst, dann was diese Woche noch offen ist, zuletzt was schon geschafft ist.
    static func careOrder(_ routine: [CareItem], logs: [CareLog], now: Date = .now) -> [CareItem] {
        func rank(_ item: CareItem) -> Int {
            if item.isDaily { return 0 }
            return logs.count(for: item.id, inWeekOf: now) < item.timesPerWeek ? 1 : 2
        }
        return routine.enumerated().sorted { (rank($0.element), $0.offset) < (rank($1.element), $1.offset) }.map(\.element)
    }

    /// Ein Streifen je Termin: Mehrere Checks zum selben Termin (Gegenprobe) füllen einen Platz, es zählt der neueste.
    /// Dieselbe Einteilung wie `HalfYear`, damit Heute, Vergleich, Ich und Bezahlseite gleich zählen.
    /// - Parameter trend: Checks, die für den Verlauf zählen, älteste zuerst.
    static func perPlace(_ trend: [HairCheck], plan: HairPlan?) -> [HairCheck] {
        guard let plan else { return trend }
        var result: [HairCheck] = []
        for check in trend {
            if let last = result.last, plan.place(of: last.date) == plan.place(of: check.date) { result.removeLast() }
            result.append(check)
        }
        return result
    }

    /// Streifen zum Zeigen. Gibt es erst einen Termin, stehen Startbild und Gegenprobe nebeneinander.
    static func strips(_ trend: [HairCheck], plan: HairPlan?) -> [HairCheck] {
        let places = perPlace(trend, plan: plan)
        return places.count > 1 ? places : trend
    }

    /// Abgehakte Schritte zwischen zwei Fotos (von einschließlich, bis ausschließlich).
    static func careCount(_ logs: [CareLog], from start: Date, to end: Date) -> Int {
        logs.filter { $0.date >= start && $0.date < end }.count
    }

    static func daysUntil(_ date: Date, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: date)).day ?? 0
    }

    /// Ein Check nach weniger als zwei Wochen zeigt kaum etwas (Haar wächst etwa 1 cm im Monat).
    /// Gezählt werden Kalendertage: Die Erinnerung am 14. Tag kommt morgens, der Check davor war vielleicht abends.
    static func isTooSoon(last: Date?, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Bool {
        guard let last else { return false }
        return daysUntil(now, now: last, calendar: calendar) < 14
    }

    /// Anteil der Pflege-Ziele dieser Woche, 0 bis 1.
    static func weekProgress(routine: [CareItem], logs: [CareLog], now: Date = .now) -> Double {
        let goal = routine.reduce(0) { $0 + $1.timesPerWeek }
        guard goal > 0 else { return 0 }
        let done = routine.reduce(0) { $0 + min(logs.count(for: $1.id, inWeekOf: now), $1.timesPerWeek) }
        return Double(done) / Double(goal)
    }
}

struct ZoneDelta: Identifiable, Equatable {
    var id: String { zone.rawValue }
    let zone: HairZone
    let before: Double
    let after: Double
    var change: Double { after - before }
}

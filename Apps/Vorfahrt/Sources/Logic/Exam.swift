import Foundation
import PhotoCore

/// Prüfungsart Klasse B: erster Führerschein oder Erweiterung (z. B. schon AM oder A1). Davon hängen Fragenzahl
/// und erlaubte Fehlerpunkte ab (FeV Anlage 7).
enum ExamKind: String, Codable, CaseIterable, Sendable {
    case first, extended
    var titleKey: String { self == .first ? "exam.kind.first" : "exam.kind.extension" }
}

/// Regeln der Übungsprüfung Klasse B nach FeV Anlage 7:
/// Ersterwerb 30 Fragen (20 Grundstoff, 10 Zusatzstoff), höchstens 10 Fehlerpunkte;
/// Erweiterung 20 Fragen (10 + 10), höchstens 6 Fehlerpunkte.
/// In beiden Fällen nicht bestanden, wenn zwei Fragen mit 5 Fehlerpunkten falsch sind (Anlage 7 Nr. 1.2.3), auch bei genau 10 Punkten.
/// Stand Dezember 2026; ab 1. Juli 2027 sind neue Regeln geplant (BR-Drs. 365/26: 30 Fragen, höchstens 3 Fehler), dann hier ändern.
struct ExamRules: Equatable, Sendable {
    let kind: ExamKind
    init(_ kind: ExamKind = .first) { self.kind = kind }

    var basicCount: Int { kind == .first ? 20 : 10 }
    var classCount: Int { 10 }
    var count: Int { basicCount + classCount }
    var maxPoints: Int { kind == .first ? 10 : 6 }
    /// Eigene Übungszeit dieser App, keine amtliche Prüfungszeit: Die FeV nennt keine Minuten (geprüft am 25.12.2026).
    var minutes: Int { kind == .first ? 45 : 30 }

    /// Ab diesem Tag sind neue Bewertungsregeln geplant (BR-Drs. 365/26).
    static func mayChange(by examDate: Date?, calendar: Calendar = TextLanguage.calendar) -> Bool {
        // Das Stichdatum ist gregorianisch, auch wenn das iPhone anders zählt (z. B. islamisch oder buddhistisch).
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = calendar.timeZone
        guard let examDate, let start = gregorian.date(from: DateComponents(year: 2027, month: 7, day: 1)) else { return false }
        return examDate >= start
    }

    struct Result: Equatable, Sendable {
        let errorPoints: Int
        let wrongFivePointers: Int
        let maxPoints: Int
        var passed: Bool { errorPoints <= maxPoints && wrongFivePointers < 2 }
    }

    /// Ergebnis aus den falsch beantworteten Fragen.
    func evaluate(wrong: [Question]) -> Result {
        Result(errorPoints: wrong.reduce(0) { $0 + $1.points },
               wrongFivePointers: wrong.filter { $0.points == 5 }.count, maxPoints: maxPoints)
    }

    /// Fragen für eine Übungsprüfung ziehen: Grundstoff + Zusatzstoff. Jede Frage eines Teils kommt gleich oft dran, und jedes Thema
    /// so oft, wie es seinem Anteil an den Fragen entspricht. (Früher stand reihum jedes Thema gleich oft drin; darum kamen die drei
    /// Umweltfragen des Zusatzstoffs in jeder Prüfung.) Reicht der Vorrat nicht, wird mit dem vorhandenen aufgefüllt.
    func draw<R: RandomNumberGenerator>(from bank: [Question], using rng: inout R) -> [Question] {
        func pick(_ list: [Question], _ n: Int) -> [Question] {
            guard list.count > n else { return list.shuffled(using: &rng) }
            // Nach Themen aufgereiht (innerhalb des Themas gemischt), dann mit zufälligem Anfang in gleichen Schritten herausgegriffen.
            let byTopic = Dictionary(grouping: list.shuffled(using: &rng), by: \.topic)
            let row = Topic.allCases.flatMap { byTopic[$0] ?? [] }
            let step = Double(row.count) / Double(n), start = Double.random(in: 0..<step, using: &rng)
            return (0..<n).map { row[min(row.count - 1, Int(start + Double($0) * step))] }.shuffled(using: &rng)
        }
        var all = pick(bank.filter { $0.basis == .basic }, basicCount) + pick(bank.filter { $0.basis == .classB }, classCount)
        if all.count < count {
            let taken = Set(all.map(\.id))
            all += bank.filter { !taken.contains($0.id) }.shuffled(using: &rng).prefix(count - all.count)
        }
        return all
    }
}

/// Eigene Treffer je Lernabschnitt: Wie oft war die Antwort richtig, als die Frage in diesem Abschnitt lag?
struct HitTally: Codable, Equatable, Sendable {
    var right = 0
    var total = 0
}

/// Prüfungsreife als Spanne: aus den eigenen Trefferquoten je Lernabschnitt werden Übungsprüfungen simuliert.
/// Die Spanne kommt aus der Unsicherheit dieser Quoten, also aus der Zahl der eigenen Antworten.
enum Readiness {
    struct Estimate: Equatable, Sendable {
        let low: Int
        let high: Int
        /// Sicherheit der Schätzung: 0 gering, 1 mittel, 2 hoch.
        let confidence: Int
        let weakest: Topic?
        let strongest: Topic?
        /// Anzahl eigener Antworten, auf denen die Schätzung beruht.
        let answers: Int
    }

    /// Aussage über der Spanne. „Sieht gut aus“ steht nur da, wenn auch das untere Ende der Spanne dafür spricht.
    enum Level: String, CaseIterable, Sendable { case early, unsure, good }

    static func level(low: Int, high: Int) -> Level { high < 35 ? .early : low >= 60 ? .good : .unsure }

    /// Startannahme, solange es kaum eigene Antworten gibt. Zählt nur wie `priorWeight` Antworten.
    static func prior(_ s: Stage) -> Double {
        switch s { case .new: 0.45; case .shaky: 0.6; case .almost: 0.85; case .solid: 0.95 }
    }
    static let priorWeight = 6.0

    static func rate(_ s: Stage, _ tallies: [Stage: HitTally]) -> (mean: Double, error: Double) {
        let t = tallies[s] ?? HitTally()
        let n = Double(t.total) + priorWeight
        let mean = (Double(t.right) + prior(s) * priorWeight) / n
        return (mean, (mean * (1 - mean) / n).squareRoot())
    }

    static func estimate(bank: [Question], states: [String: CardState], tallies: [Stage: HitTally],
                         rules: ExamRules = ExamRules(), runs: Int = 300) -> Estimate {
        let answers = tallies.values.reduce(0) { $0 + $1.total }
        guard !bank.isEmpty else { return Estimate(low: 0, high: 0, confidence: 0, weakest: nil, strongest: nil, answers: 0) }
        func stage(_ q: Question) -> Stage { states[q.id]?.stage ?? .new }
        var rates: [Stage: (mean: Double, error: Double)] = [:]
        for s in Stage.allCases { rates[s] = rate(s, tallies) }

        /// Anteil bestandener Prüfungen, wenn alle Quoten um `shift` Standardfehler verschoben sind.
        func passShare(shift: Double) -> Double {
            var rng = SeededRNG(seed: 42)
            var passes = 0
            for _ in 0..<runs {
                let wrong = rules.draw(from: bank, using: &rng).filter { q in
                    let r = rates[stage(q)] ?? (0.5, 0)
                    return Double.random(in: 0..<1, using: &rng) > min(0.995, max(0.02, r.mean + shift * r.error))
                }
                if rules.evaluate(wrong: wrong).passed { passes += 1 }
            }
            return Double(passes) / Double(runs) * 100
        }
        let a = passShare(shift: -1), b = passShare(shift: 1)
        // Nie schmaler als 6 Punkte: Eine Schätzung auf den Punkt genau wäre gelogen.
        let mid = (a + b) / 2, half = max(3, abs(b - a) / 2)
        let low = Int(max(0, min(94, mid - half)).rounded()), high = Int(min(100, max(6, mid + half)).rounded())
        let confidence = answers < 100 ? 0 : answers < 300 ? 1 : 2

        // Schwächstes/stärkstes Thema: mittlere erwartete Trefferquote der Fragen dieses Themas.
        var perTopic: [Topic: Double] = [:]
        for t in Topic.allCases {
            let qs = bank.filter { $0.topic == t }
            guard !qs.isEmpty else { continue }
            perTopic[t] = qs.reduce(0) { $0 + (rates[stage($1)]?.mean ?? 0.5) } / Double(qs.count)
        }
        let sorted = perTopic.sorted { $0.value == $1.value ? $0.key.rawValue < $1.key.rawValue : $0.value < $1.value }
        return Estimate(low: low, high: high, confidence: confidence,
                        weakest: answers == 0 ? nil : sorted.first?.key,
                        strongest: answers == 0 ? nil : sorted.last?.key, answers: answers)
    }
}

/// Tagesetappe: wie viele neue Fragen und Wiederholungen heute, damit bis zum Prüfungstermin möglichst alles dran war.
enum DailyPlan {
    struct Leg: Equatable, Sendable {
        let fresh: Int
        let review: Int
        var total: Int { fresh + review }

        /// Gekürzt auf die Tagesgrenze: Wiederholungen zuerst, dann Neues.
        func capped(to limit: Int?) -> Leg {
            guard let limit, total > limit else { return self }
            let r = min(review, max(0, limit))
            return Leg(fresh: min(fresh, max(0, limit) - r), review: r)
        }
    }

    /// Umfang einer Etappe in den letzten 3 Tagen, wenn wenig zu wiederholen ist.
    static let lastDaysTotal = 20

    /// - Parameters:
    ///   - newLeft: Fragen, die noch nie beantwortet wurden.
    ///   - due: heute fällige Wiederholungen.
    ///   - daysLeft: Tage bis zur Prüfung (nil = kein Termin, dann 28 Tage angenommen).
    ///   - goal: selbst gewählte Fragenzahl am Tag (nil = die App rechnet sie aus dem Termin).
    static func today(newLeft: Int, due: Int, daysLeft: Int?, goal: Int? = nil) -> Leg {
        // Am Prüfungstag nichts Neues, auch nicht mit eigener Zahl.
        if let goal, daysLeft.map({ $0 > 0 }) ?? true {
            let review = min(due, goal)
            return Leg(fresh: min(newLeft, goal - review), review: review)
        }
        // Die letzten 3 Tage vor der Prüfung zuerst wiederholen; Neues füllt nur auf 20 Fragen auf. Am Prüfungstag nichts Neues.
        let days = max(1, (daysLeft ?? 28) - 3)
        var fresh = newLeft == 0 ? 0 : Int((Double(newLeft) / Double(days)).rounded(.up))
        fresh = min(max(fresh, min(10, newLeft)), 40)
        let review = min(due, 30)
        if let d = daysLeft, d <= 3 { fresh = d <= 0 ? 0 : min(newLeft, max(0, lastDaysTotal - review)) }
        return Leg(fresh: fresh, review: review)
    }

    /// Rechnet den Plan Tag für Tag bis zur Prüfung durch (jede Antwort richtig, also der günstige Fall) und sagt,
    /// wie viele der heute noch neuen Fragen bis dahin nicht drankommen. Grundlage für den Satz im Plan.
    static func unseenAtExam(newLeft: Int, due: Int, daysLeft: Int?, limit: Int?, goal: Int? = nil) -> Int {
        let days = daysLeft ?? 28
        var left = newLeft
        // Wie im Lernkasten: das erste Mal wiederholt nach einem Tag, dann nach drei, danach alle sieben.
        var first: [Int: Int] = [0: due], later: [Int: Int] = [:]
        for day in 0..<max(0, days) {
            let readyFirst = first.filter { $0.key <= day }.values.reduce(0, +)
            let readyLater = later.filter { $0.key <= day }.values.reduce(0, +)
            let leg = today(newLeft: left, due: readyFirst + readyLater, daysLeft: daysLeft == nil ? nil : days - day, goal: goal)
                .capped(to: limit)
            left -= leg.fresh
            let doneFirst = min(readyFirst, leg.review), doneLater = leg.review - doneFirst
            first = first.filter { $0.key > day }
            later = later.filter { $0.key > day }
            first[day + 1, default: 0] += readyFirst - doneFirst + leg.fresh
            later[day + 1, default: 0] += readyLater - doneLater
            later[day + 3, default: 0] += doneFirst
            later[day + 7, default: 0] += doneLater
        }
        return left
    }
}

/// Wiederholbarer Zufall (für Schätzung und Tests).
struct SeededRNG: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed &+ 0x9E3779B97F4A7C15 }
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

import Foundation

/// Regeln der Übungsprüfung Klasse B (Ersterwerb), nach FeV Anlage 7 (Annahme, vor Freigabe gegengeprüft):
/// 30 Fragen (20 Grundstoff, 10 Zusatzstoff), bestanden bei höchstens 10 Fehlerpunkten,
/// nicht bestanden, wenn zwei Fragen mit 5 Fehlerpunkten falsch sind.
enum ExamRules {
    static let basicCount = 20
    static let classCount = 10
    static let maxPoints = 10
    static let minutes = 45

    struct Result: Equatable, Sendable {
        let errorPoints: Int
        let wrongFivePointers: Int
        var passed: Bool { errorPoints <= ExamRules.maxPoints && wrongFivePointers < 2 }
    }

    /// Ergebnis aus den falsch beantworteten Fragen.
    static func evaluate(wrong: [Question]) -> Result {
        Result(errorPoints: wrong.reduce(0) { $0 + $1.points },
               wrongFivePointers: wrong.filter { $0.points == 5 }.count)
    }

    /// Fragen für eine Übungsprüfung ziehen: 20 Grundstoff + 10 Zusatzstoff, Themen möglichst gestreut.
    /// Reicht der Vorrat nicht, wird mit dem vorhandenen aufgefüllt (Übungsfragen, Fassung 1).
    static func draw<R: RandomNumberGenerator>(from bank: [Question], using rng: inout R) -> [Question] {
        func pick(_ list: [Question], _ n: Int) -> [Question] {
            // Je Thema reihum eine Frage, damit jedes Thema vorkommt.
            var byTopic = Dictionary(grouping: list.shuffled(using: &rng), by: \.topic)
            var out: [Question] = []
            while out.count < n, byTopic.values.contains(where: { !$0.isEmpty }) {
                for t in Topic.allCases where out.count < n {
                    if var l = byTopic[t], !l.isEmpty { out.append(l.removeFirst()); byTopic[t] = l }
                }
            }
            return out
        }
        let basic = pick(bank.filter { $0.basis == .basic }, basicCount)
        let cls = pick(bank.filter { $0.basis == .classB }, classCount)
        var all = basic + cls
        if all.count < basicCount + classCount {
            let rest = bank.filter { q in !all.contains(q) }.shuffled(using: &rng)
            all += rest.prefix(basicCount + classCount - all.count)
        }
        return all
    }
}

/// Ehrliche Prüfungsreife: geschätzte Bestehens-Chance als Spanne (keine Ampel), mit Begründung.
/// Rechnung: Trefferwahrscheinlichkeit je Lernabschnitt × simulierte Prüfungen; die Spanne wird breiter,
/// je weniger Fragen schon beantwortet sind.
enum Readiness {
    struct Estimate: Equatable, Sendable {
        let low: Int
        let high: Int
        /// Sicherheit der Schätzung: 0 gering, 1 mittel, 2 hoch.
        let confidence: Int
        let weakest: Topic?
        let strongest: Topic?
    }

    /// Angenommene Trefferquote je Abschnitt (Schätzung aus Lernkasten-Studien, keine Messung dieser App).
    static func hitRate(_ s: Stage) -> Double {
        switch s { case .new: 0.45; case .shaky: 0.6; case .almost: 0.85; case .solid: 0.97 }
    }

    static func estimate(bank: [Question], states: [String: CardState], runs: Int = 600) -> Estimate {
        guard !bank.isEmpty else { return Estimate(low: 0, high: 0, confidence: 0, weakest: nil, strongest: nil) }
        var rng = SeededRNG(seed: 42)
        var passes = 0
        for _ in 0..<runs {
            let exam = ExamRules.draw(from: bank, using: &rng)
            var wrong: [Question] = []
            for q in exam where Double.random(in: 0..<1, using: &rng) > hitRate(states[q.id]?.stage ?? .new) {
                wrong.append(q)
            }
            if ExamRules.evaluate(wrong: wrong).passed { passes += 1 }
        }
        let p = Double(passes) / Double(runs) * 100
        let answered = bank.filter { (states[$0.id]?.stage ?? .new) != .new }.count
        let share = Double(answered) / Double(bank.count)
        // Wenig beantwortet → breite Spanne.
        let half: Double = share < 0.3 ? 20 : share < 0.7 ? 12 : 7
        let confidence = share < 0.3 ? 0 : share < 0.7 ? 1 : 2
        let low = Int(max(0, (p - half).rounded()))
        let high = Int(min(100, (p + half).rounded()))
        // Schwächstes/stärkstes Thema nach mittlerer Trefferquote.
        var rate: [Topic: Double] = [:]
        for t in Topic.allCases {
            let qs = bank.filter { $0.topic == t }
            guard !qs.isEmpty else { continue }
            rate[t] = qs.map { hitRate(states[$0.id]?.stage ?? .new) }.reduce(0, +) / Double(qs.count)
        }
        let sorted = rate.sorted { $0.value == $1.value ? $0.key.rawValue < $1.key.rawValue : $0.value < $1.value }
        return Estimate(low: low, high: high, confidence: confidence,
                        weakest: answered == 0 ? nil : sorted.first?.key,
                        strongest: answered == 0 ? nil : sorted.last?.key)
    }
}

/// Tagesetappe: wie viele neue Fragen und Wiederholungen heute, damit bis zum Prüfungstermin alles mindestens „fast“ ist.
enum DailyPlan {
    struct Leg: Equatable, Sendable {
        let fresh: Int
        let review: Int
        var total: Int { fresh + review }
    }

    /// - Parameters:
    ///   - newLeft: Fragen, die noch nie beantwortet wurden.
    ///   - due: heute fällige Wiederholungen.
    ///   - daysLeft: Tage bis zur Prüfung (nil = kein Termin, dann 28 Tage angenommen).
    static func today(newLeft: Int, due: Int, daysLeft: Int?) -> Leg {
        // Die letzten 3 Tage vor der Prüfung nur noch wiederholen.
        let days = max(1, (daysLeft ?? 28) - 3)
        var fresh = newLeft == 0 ? 0 : Int((Double(newLeft) / Double(days)).rounded(.up))
        fresh = min(max(fresh, min(10, newLeft)), 40)
        if let d = daysLeft, d <= 3 { fresh = 0 }
        let review = min(due, 30)
        return Leg(fresh: fresh, review: review)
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

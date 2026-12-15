import Foundation
import Observation

/// Lernstand, nur auf dem iPhone (eine JSON-Datei im App-Ordner, kein Konto, kein Netz).
struct LearningData: Codable, Equatable {
    var cards: [String: CardState] = [:]
    var exams: [ExamRecord] = []
    /// Tage, an denen eine Etappe geschafft wurde (für die Serie).
    var doneDays: [Date] = []
    var examDate: Date?
    var signPhotosUsed = 0
    /// Fortschritt der heutigen Etappe (optional, damit ältere Lernstände ohne diese Felder weiter laden).
    var legDay: Date?
    var legTotal: Int?
    var legDone: Int?
}

struct ExamRecord: Codable, Equatable, Identifiable {
    var id = UUID()
    let date: Date
    let errorPoints: Int
    let passed: Bool
    /// Fehlerpunkte je Thema.
    let byTopic: [String: Int]
}

@MainActor @Observable
final class LearningStore {
    private(set) var data: LearningData
    private(set) var bank: [Question]
    private let url: URL?

    init(bank: [Question], url: URL? = LearningStore.defaultURL) {
        self.bank = bank
        self.url = url
        if let url, let raw = try? Data(contentsOf: url), let d = try? JSONDecoder().decode(LearningData.self, from: raw) {
            data = d
        } else {
            data = LearningData()
        }
    }

    nonisolated static var defaultURL: URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent("vorfahrt-lernstand.json")
    }

    /// Sprache gewechselt: gleiche Kennungen, neue Texte.
    func reload(bank: [Question]) { self.bank = bank }

    func state(_ id: String) -> CardState { data.cards[id] ?? CardState() }

    func record(_ q: Question, correct: Bool, leg: Bool = false, now: Date = .now) {
        if leg {
            let day = Calendar.current.startOfDay(for: now)
            if data.legDay != day {
                // Erste Antwort des Tages: Umfang der Etappe festhalten, damit „noch N Fragen“ gleichmäßig sinkt.
                data.legDay = day; data.legTotal = todayPlan.total; data.legDone = 0
            }
            data.legDone = (data.legDone ?? 0) + 1
        }
        data.cards[q.id] = Leitner.answer(state(q.id), correct: correct, now: now)
        save()
    }

    /// Heutige Etappe: beantwortet und Gesamtumfang (vor der ersten Antwort = Plan von heute).
    func legProgress(now: Date = .now) -> (done: Int, total: Int) {
        if let d = data.legDay, Calendar.current.isDate(d, inSameDayAs: now), let t = data.legTotal {
            let done = min(data.legDone ?? 0, t)
            return (done, t)
        }
        return (0, todayPlan.total)
    }

    func toggleFlag(_ q: Question) {
        var s = state(q.id); s.flagged.toggle(); data.cards[q.id] = s; save()
    }

    func finishLeg(now: Date = .now) {
        let day = Calendar.current.startOfDay(for: now)
        if !data.doneDays.contains(day) { data.doneDays.append(day); save() }
    }

    func addExam(questions: [Question], wrong: [Question], now: Date = .now) -> ExamRecord {
        let r = ExamRules.evaluate(wrong: wrong)
        var by: [String: Int] = [:]
        for q in wrong { by[q.topic.rawValue, default: 0] += q.points }
        let rec = ExamRecord(date: now, errorPoints: r.errorPoints, passed: r.passed, byTopic: by)
        data.exams.append(rec)
        for q in questions { record(q, correct: !wrong.contains(q), now: now) }
        save()
        return rec
    }

    /// „Alle Daten löschen“ aus den Einstellungen des Kerns.
    func deleteAll() {
        data = LearningData()
        if let url { try? FileManager.default.removeItem(at: url) }
    }

    func setExamDate(_ d: Date?) { data.examDate = d; save() }
    func useSignPhoto() { data.signPhotosUsed += 1; save() }

    // MARK: Auswertungen

    var counts: [Stage: Int] { Leitner.counts(data.cards, ids: bank.map(\.id)) }

    func counts(topic: Topic) -> [Stage: Int] {
        Leitner.counts(data.cards, ids: bank.filter { $0.topic == topic }.map(\.id))
    }

    var daysLeft: Int? {
        guard let d = data.examDate else { return nil }
        let cal = Calendar.current
        return max(0, cal.dateComponents([.day], from: cal.startOfDay(for: .now), to: cal.startOfDay(for: d)).day ?? 0)
    }

    var dueQuestions: [Question] { bank.filter { Leitner.isDue(state($0.id), now: .now) } }
    var newQuestions: [Question] { bank.filter { state($0.id).stage == .new } }
    var flagged: [Question] { bank.filter { state($0.id).flagged } }

    var todayPlan: DailyPlan.Leg {
        DailyPlan.today(newLeft: newQuestions.count, due: dueQuestions.count, daysLeft: daysLeft)
    }

    /// Fragen der heutigen Etappe: erst Wiederholungen, dann neue (Themen gemischt).
    func todayQuestions() -> [Question] {
        let p = todayPlan
        var rng = SeededRNG(seed: UInt64(Calendar.current.ordinality(of: .day, in: .era, for: .now) ?? 1))
        return Array(dueQuestions.shuffled(using: &rng).prefix(p.review))
            + Array(newQuestions.shuffled(using: &rng).prefix(p.fresh))
    }

    func questions(topic: Topic) -> [Question] { bank.filter { $0.topic == topic } }

    /// Fragen zu einem Verkehrszeichen (Nummer ohne Zusatz, z. B. "274" für "274-30").
    func questions(sign: String) -> [Question] {
        let base = sign.split(separator: "-").first.map(String.init) ?? sign
        return bank.filter { $0.sign == base }
    }

    var readiness: Readiness.Estimate { Readiness.estimate(bank: bank, states: data.cards) }

    var streak: Int {
        let cal = Calendar.current
        let days = Set(data.doneDays.map { cal.startOfDay(for: $0) })
        var d = cal.startOfDay(for: .now)
        if !days.contains(d) { d = cal.date(byAdding: .day, value: -1, to: d)! }
        var n = 0
        while days.contains(d) { n += 1; d = cal.date(byAdding: .day, value: -1, to: d)! }
        return n
    }

    /// Nur für automatische Bildschirmfotos (`-seedDemo YES`): ein glaubwürdiger Lernstand nach knapp zwei Wochen
    /// (Etappe 12, drei Übungsprüfungen, Prüfung in 38 Tagen, 7 Fragen der heutigen Etappe beantwortet). Nur bei leerem Lernstand.
    func seedDemo(now: Date = .now) {
        guard data.cards.isEmpty, data.exams.isEmpty else { return }
        let cal = Calendar.current
        let day = cal.startOfDay(for: now)
        data.examDate = cal.date(byAdding: .day, value: 38, to: day)
        for (i, q) in bank.enumerated() {
            var c = CardState()
            switch i % 10 {
            case 0, 1, 2, 3:
                c.stage = .solid; c.right = 3; c.due = cal.date(byAdding: .day, value: 1 + i % 6, to: day)!
            case 4, 5:
                c.stage = .almost; c.right = 1
                c.due = i % 60 == 4 ? day : cal.date(byAdding: .day, value: 2, to: day)!
            case 6:
                c.stage = .shaky; c.right = 1; c.wrong = 1
                c.due = i % 60 == 6 ? day : cal.date(byAdding: .day, value: 1, to: day)!
            default:
                continue
            }
            data.cards[q.id] = c
        }
        for (n, (points, ok)) in [(14, false), (9, true), (6, true)].enumerated() {
            let d = cal.date(byAdding: .day, value: -6 + n * 2, to: day)!
            data.exams.append(ExamRecord(date: d, errorPoints: points, passed: ok, byTopic: ["priority": ok ? 0 : 5]))
        }
        data.doneDays = (1...11).compactMap { cal.date(byAdding: .day, value: -$0, to: day) }
        data.legDay = day
        data.legTotal = todayPlan.total + 7
        data.legDone = 7
        save()
    }

    private func save() {
        guard let url else { return }
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        if let raw = try? JSONEncoder().encode(data) { try? raw.write(to: url, options: .atomic) }
    }
}

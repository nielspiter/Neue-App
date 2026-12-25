import Foundation
import Observation

/// Lernstand, nur auf dem iPhone (eine JSON-Datei im App-Ordner, kein Konto, kein Netz).
/// Neue Felder immer optional, damit ältere Lernstände weiter laden.
struct LearningData: Codable, Equatable {
    var cards: [String: CardState] = [:]
    var exams: [ExamRecord] = []
    /// Tage, an denen eine Etappe geschafft wurde (für die Serie und die Strecke).
    var doneDays: [Date] = []
    var examDate: Date?
    /// Termin nur ungefähr bekannt (aus dem Fragebogen), wird dann mit „ca.“ gezeigt.
    var examDateIsRough: Bool?
    var examKind: ExamKind?
    /// Fortschritt der heutigen Etappe.
    var legDay: Date?
    var legTotal: Int?
    var legDone: Int?
    /// Etappe wurde auf die Gratis-Grenze gekürzt.
    var legCapped: Bool?
    /// Voller Umfang der Etappe ohne Gratis-Grenze, festgehalten bei der ersten Antwort (für den Kauf mitten am Tag).
    var legFull: Int?
    /// Übungsantworten heute (für die Gratis-Grenze).
    var practiceDay: Date?
    var practiceCount: Int?
    /// Treffer je Lernabschnitt (Schlüssel = `Stage.rawValue`), Grundlage der Prüfungsreife.
    var tallies: [String: HitTally]?
    /// Angefangene Übungsprüfung.
    var openExam: ExamDraft?
    /// Selbst gewählte Fragenzahl am Tag, nil = aus dem Termin gerechnet.
    var dailyGoal: Int?
    /// Tägliche Erinnerung: Minuten seit Mitternacht, nil = aus.
    var reminderMinutes: Int?
}

struct ExamRecord: Codable, Equatable, Identifiable {
    var id = UUID()
    let date: Date
    /// Beginn der Prüfung; zählt für „eine Prüfung am Tag gratis“, auch wenn sie nach Mitternacht endet.
    var started: Date?
    let errorPoints: Int
    let passed: Bool
    /// Fehlerpunkte je Thema.
    let byTopic: [String: Int]
    var kind: ExamKind?
    /// Gestellte Fragen und eigene Antworten, zum Nachlesen im Verlauf.
    var questionIDs: [String]?
    var answers: [String: ExamAnswer]?
    /// Von selbst abgegeben, weil die Übungszeit vorbei war.
    var timeUp: Bool?

    var rules: ExamRules { ExamRules(kind ?? .first) }

    func wrong(in bank: [Question]) -> [Question] {
        guard let ids = questionIDs else { return [] }
        let byID = Dictionary(bank.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        return ids.compactMap { byID[$0] }.filter { !$0.isRight(answers?[$0.id] ?? ExamAnswer()) }
    }
}

/// Wo steht die Prüfung zeitlich?
enum ExamDay: Equatable {
    case none, past, today
    case ahead(Int)
}

@MainActor @Observable
final class LearningStore {
    private(set) var data: LearningData
    private(set) var bank: [Question]
    /// Tagesgrenze ohne Vollversion (`FreeLimits.legQuestions`), nil = ohne Grenze. Setzt die App nach dem Kaufstand.
    var practiceLimit: Int?
    /// Der Lernstand war beim Start nicht lesbar; eine Kopie der Datei liegt daneben.
    private(set) var wasDamaged = false
    private let url: URL?
    /// Datei ist da, aber gerade gesperrt (iPhone nach dem Einschalten noch nicht entsperrt): erst lesen, dann schreiben.
    @ObservationIgnored private var isLocked = false
    @ObservationIgnored private var readinessCache: (key: String, value: Readiness.Estimate)?

    init(bank: [Question], url: URL? = LearningStore.defaultURL) {
        self.bank = bank
        self.url = url
        guard let url, let raw = try? Data(contentsOf: url) else {
            data = LearningData()
            isLocked = url.map { FileManager.default.fileExists(atPath: $0.path) } ?? false
            return
        }
        if let d = try? JSONDecoder().decode(LearningData.self, from: raw) {
            data = d
        } else {
            // Nie einfach überschreiben: Datei zur Seite legen, dann neu beginnen.
            data = LearningData()
            wasDamaged = true
            let copy = Self.damagedURL(for: url)
            try? FileManager.default.removeItem(at: copy)
            try? FileManager.default.moveItem(at: url, to: copy)
        }
    }

    /// Beim Öffnen der App: War die Datei beim Start gesperrt, jetzt lesen. Nie einen leeren Stand darüber schreiben.
    func loadIfLocked() {
        guard isLocked, let url, let raw = try? Data(contentsOf: url) else { return }
        isLocked = false
        if let d = try? JSONDecoder().decode(LearningData.self, from: raw) { data = d }
    }

    nonisolated static var defaultURL: URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent("vorfahrt-lernstand.json")
    }

    nonisolated static func damagedURL(for url: URL) -> URL { url.appendingPathExtension("defekt") }

    /// Sprache gewechselt: gleiche Kennungen, neue Texte.
    func reload(bank: [Question]) { self.bank = bank }

    func state(_ id: String) -> CardState { data.cards[id] ?? CardState() }

    // MARK: Antworten

    /// Eine Übungsantwort (Etappe, Thema, gemerkte Fragen …). Zählt für die Tagesgrenze.
    /// `started` = Beginn der Runde: Eine Etappe, die über Mitternacht geht, zählt für den Tag, an dem sie begann.
    func record(_ q: Question, correct: Bool, leg: Bool = false, started: Date? = nil, now: Date = .now) {
        let day = Calendar.current.startOfDay(for: now)
        let legTime = started ?? now
        if leg {
            let legDay = Calendar.current.startOfDay(for: legTime)
            if data.legDay != legDay {
                // Erste Antwort des Tages: Umfang der Etappe festhalten, damit „noch N Fragen“ gleichmäßig sinkt.
                let plan = todayPlan(now: legTime), full = fullPlan(now: legTime).total
                data.legCapped = plan.total < full ? true : nil
                data.legFull = full
                data.legTotal = plan.total
                data.legDay = legDay; data.legDone = 0
            }
            data.legDone = (data.legDone ?? 0) + 1
        }
        if data.practiceDay != day { data.practiceDay = day; data.practiceCount = 0 }
        data.practiceCount = (data.practiceCount ?? 0) + 1
        apply(q, correct: correct, now: now)
        // Gleich hier und nicht erst auf der Schlussseite: Wer nach der letzten Antwort schließt, hat die Etappe trotzdem geschafft.
        if leg { finishLeg(now: legTime) }
        save()
    }

    /// Lernkasten und Trefferquote fortschreiben.
    private func apply(_ q: Question, correct: Bool, now: Date) {
        let before = state(q.id)
        var all = data.tallies ?? [:]
        var t = all[String(before.stage.rawValue)] ?? HitTally()
        t.total += 1
        if correct { t.right += 1 }
        all[String(before.stage.rawValue)] = t
        data.tallies = all
        data.cards[q.id] = Leitner.answer(before, correct: correct, now: now)
    }

    func practiceCount(now: Date = .now) -> Int {
        guard let d = data.practiceDay, Calendar.current.isDate(d, inSameDayAs: now) else { return 0 }
        return data.practiceCount ?? 0
    }

    /// Übrige Gratis-Fragen heute, nil = ohne Grenze.
    func practiceLeft(now: Date = .now) -> Int? {
        practiceLimit.map { max(0, $0 - practiceCount(now: now)) }
    }

    /// Fragen einer Übungsrunde: Antworten gemischt und auf die Tagesgrenze gekürzt. Leer = Grenze erreicht.
    func round(_ questions: [Question], now: Date = .now) -> [Question] {
        var rng = SystemRandomNumberGenerator()
        let list = practiceLeft(now: now).map { Array(questions.prefix($0)) } ?? questions
        return list.map { $0.shuffled(using: &rng) }
    }

    func toggleFlag(_ q: Question) {
        var s = state(q.id); s.flagged.toggle(); data.cards[q.id] = s; save()
    }

    // MARK: Tagesetappe

    /// Heutige Etappe: beantwortet und Gesamtumfang (vor der ersten Antwort = Plan von heute).
    func legProgress(now: Date = .now) -> (done: Int, total: Int) {
        if let d = data.legDay, Calendar.current.isDate(d, inSameDayAs: now), let t = data.legTotal {
            let done = min(data.legDone ?? 0, t)
            // Gratis-Grenze mit anderen Runden aufgebraucht: Mehr geht heute nicht, die begonnene Etappe gilt als geschafft.
            if done > 0, practiceLeft(now: now) == 0 { return (done, done) }
            // Ist gar keine Frage mehr da (alles beantwortet, nichts fällig), ist die Etappe fertig.
            return done < t && openLegQuestions(now: now).isEmpty ? (t, t) : (done, t)
        }
        return (0, todayPlan(now: now).total)
    }

    /// Etappe von heute abschließen, sobald alle Fragen beantwortet sind.
    func finishLeg(now: Date = .now) {
        let p = legProgress(now: now)
        guard p.total > 0, p.done >= p.total else { return }
        let day = Calendar.current.startOfDay(for: now)
        if !data.doneDays.contains(day) { data.doneDays.append(day); save() }
    }

    func isLegDone(now: Date = .now) -> Bool {
        data.doneDays.contains { Calendar.current.isDate($0, inSameDayAs: now) }
    }

    func todayPlan(now: Date = .now) -> DailyPlan.Leg { fullPlan(now: now).capped(to: practiceLeft(now: now)) }

    /// Plan ohne Gratis-Grenze.
    private func fullPlan(now: Date) -> DailyPlan.Leg {
        DailyPlan.today(newLeft: newQuestions.count, due: dueQuestions(now: now).count, daysLeft: planningDays(now: now), goal: data.dailyGoal)
    }

    /// Was die App ohne eigene Wahl für heute vorschlägt (mit Gratis-Grenze).
    func suggestedTotal(now: Date = .now) -> Int {
        DailyPlan.today(newLeft: newQuestions.count, due: dueQuestions(now: now).count, daysLeft: planningDays(now: now))
            .capped(to: practiceLeft(now: now)).total
    }

    /// Kaufstand hat sich geändert. Nach dem Kauf wächst eine gekürzte Etappe auf den vollen Umfang.
    func setAccess(_ unlimited: Bool, now: Date = .now) {
        practiceLimit = unlimited ? nil : FreeLimits.legQuestions
        guard unlimited, data.legCapped == true, let d = data.legDay, Calendar.current.isDate(d, inSameDayAs: now) else { return }
        data.legTotal = max(data.legTotal ?? 0, data.legFull ?? (data.legDone ?? 0) + fullPlan(now: now).total)
        data.legCapped = nil
        save()
    }

    /// Alle Fragen, die heute als Etappe in Frage kommen: erst Wiederholungen, dann neue (Themen gemischt).
    private func openLegQuestions(now: Date) -> [Question] {
        var rng = SeededRNG(seed: UInt64(Calendar.current.ordinality(of: .day, in: .era, for: now) ?? 1))
        return dueQuestions(now: now).shuffled(using: &rng) + newQuestions.shuffled(using: &rng)
    }

    /// Noch offene Fragen der heutigen Etappe.
    func todayQuestions(now: Date = .now) -> [Question] {
        let p = legProgress(now: now)
        let left = max(0, p.total - p.done)
        if let d = data.legDay, Calendar.current.isDate(d, inSameDayAs: now) {
            return Array(openLegQuestions(now: now).prefix(left))
        }
        let plan = todayPlan(now: now)
        let all = openLegQuestions(now: now)
        let due = dueQuestions(now: now).count
        return Array(all.prefix(due).prefix(plan.review)) + Array(all.dropFirst(due).prefix(plan.fresh))
    }

    /// Fragen, die bis zur Prüfung nach heutigem Plan nicht mehr drankommen.
    func unseenAtExam(now: Date = .now) -> Int {
        DailyPlan.unseenAtExam(newLeft: newQuestions.count, due: dueQuestions(now: now).count,
                               daysLeft: planningDays(now: now), limit: practiceLimit, goal: data.dailyGoal)
    }

    /// So viele Fragen kommen bis zur Prüfung mindestens einmal dran, wenn man täglich `perDay` schafft (günstiger Fall: ohne Fehler).
    func seenAtExam(perDay: Int, now: Date = .now) -> Int {
        bank.count - DailyPlan.unseenAtExam(newLeft: newQuestions.count, due: dueQuestions(now: now).count,
                                            daysLeft: planningDays(now: now), limit: perDay, goal: perDay)
    }

    // MARK: Übungsprüfung

    var examRules: ExamRules { ExamRules(data.examKind ?? .first) }

    func startExam(now: Date = .now) -> ExamDraft {
        var rng = SystemRandomNumberGenerator()
        let questions = examRules.draw(from: bank, using: &rng).map { $0.shuffled(using: &rng) }
        let draft = ExamDraft(kind: examRules.kind, questions: questions, start: now)
        data.openExam = draft
        save()
        return draft
    }

    func saveExam(_ draft: ExamDraft?) { data.openExam = draft; save() }

    /// Abgeben: bewertet, in den Verlauf, jede beantwortete Frage in den Lernkasten.
    @discardableResult
    func submitExam(_ draft: ExamDraft, timeUp: Bool = false, now: Date = .now) -> ExamRecord {
        let questions = draft.questions(from: bank)
        let wrong = draft.wrong(in: questions)
        let r = draft.rules.evaluate(wrong: wrong)
        var by: [String: Int] = [:]
        for q in wrong { by[q.topic.rawValue, default: 0] += q.points }
        let rec = ExamRecord(date: now, started: draft.start, errorPoints: r.errorPoints, passed: r.passed, byTopic: by, kind: draft.kind,
                             questionIDs: draft.questionIDs, answers: draft.answers, timeUp: timeUp ? true : nil)
        data.exams.append(rec)
        let wrongIDs = Set(wrong.map(\.id))
        // Offene Fragen kosten Punkte, sagen aber nichts über das Können: Lernkasten und Trefferquote bleiben.
        for q in questions where !draft.answer(q.id).isEmpty { apply(q, correct: !wrongIDs.contains(q.id), now: now) }
        data.openExam = nil
        save()
        return rec
    }

    /// Eine offene Prüfung, deren Zeit abgelaufen ist, wird beim nächsten Öffnen abgegeben (wie in der echten Prüfung).
    @discardableResult
    func submitExpiredExam(now: Date = .now) -> ExamRecord? {
        guard let d = data.openExam, d.isTimeUp(now: now) else { return nil }
        // Nichts beantwortet: keine Prüfung, also auch kein Eintrag im Verlauf.
        guard d.answeredCount > 0 else { saveExam(nil); return nil }
        // Zeitpunkt der Abgabe ist das Ende der Übungszeit, nicht das Öffnen der App.
        return submitExam(d, timeUp: true, now: d.end)
    }

    func examsToday(now: Date = .now) -> Int {
        data.exams.filter { Calendar.current.isDate($0.started ?? $0.date, inSameDayAs: now) }.count
    }

    // MARK: Einstellungen

    func setExamDate(_ d: Date?, rough: Bool = false) {
        data.examDate = d
        data.examDateIsRough = d != nil && rough ? true : nil
        save()
    }

    func setDailyGoal(_ n: Int?) { data.dailyGoal = n.map { min(60, max(5, $0)) }; save() }
    func setExamKind(_ k: ExamKind) { data.examKind = k; save() }
    func setReminder(minutes: Int?) { data.reminderMinutes = minutes; save() }

    /// „Alle Daten löschen“: Lernstand samt Sicherungskopie einer beschädigten Datei.
    func deleteAll() {
        data = LearningData()
        wasDamaged = false
        if let url {
            try? FileManager.default.removeItem(at: url)
            try? FileManager.default.removeItem(at: Self.damagedURL(for: url))
        }
    }

    // MARK: Auswertungen

    var counts: [Stage: Int] { Leitner.counts(data.cards, ids: bank.map(\.id)) }

    func counts(topic: Topic) -> [Stage: Int] {
        Leitner.counts(data.cards, ids: bank.filter { $0.topic == topic }.map(\.id))
    }

    func examDay(now: Date = .now) -> ExamDay {
        guard let d = data.examDate else { return .none }
        let cal = Calendar.current
        let days = cal.dateComponents([.day], from: cal.startOfDay(for: now), to: cal.startOfDay(for: d)).day ?? 0
        return days < 0 ? .past : days == 0 ? .today : .ahead(days)
    }

    /// Tage für den Plan; ein vergangener Termin zählt wie keiner.
    func planningDays(now: Date = .now) -> Int? {
        switch examDay(now: now) {
        case .none, .past: nil
        case .today: 0
        case .ahead(let n): n
        }
    }

    /// Strecke bis zur Prüfung: geschaffte Etappen, Nummer der jetzigen und Anteil des Wegs (0…1).
    func road(now: Date = .now) -> (stage: Int, total: Int, progress: Double) {
        let done = data.doneDays.count
        let finished = isLegDone(now: now)
        let left = max(1, (planningDays(now: now) ?? 28) - (finished ? 1 : 0))
        let p = legProgress(now: now)
        let part = finished || p.total == 0 ? 0 : Double(p.done) / Double(p.total)
        return (max(1, done + (finished ? 0 : 1)), done + left, min(1, (Double(done) + part) / Double(done + left)))
    }

    func dueQuestions(now: Date = .now) -> [Question] { bank.filter { Leitner.isDue(state($0.id), now: now) } }
    var newQuestions: [Question] { bank.filter { state($0.id).stage == .new } }
    var flagged: [Question] { bank.filter { state($0.id).flagged } }

    func questions(topic: Topic) -> [Question] { bank.filter { $0.topic == topic } }

    /// Fragen zu einem Verkehrszeichen (Nummer ohne Zusatz, z. B. "274" für "274-30").
    func questions(sign: String) -> [Question] {
        let base = SignCatalog.base(sign)
        return bank.filter { $0.sign == base }
    }

    var stageTallies: [Stage: HitTally] {
        var out: [Stage: HitTally] = [:]
        for (k, v) in data.tallies ?? [:] { if let s = Int(k).flatMap(Stage.init(rawValue:)) { out[s] = v } }
        return out
    }

    var readiness: Readiness.Estimate {
        let t = stageTallies
        // Die Simulation kostet etwas Rechenzeit: nur neu rechnen, wenn sich etwas geändert hat.
        let c = counts
        let key = Stage.allCases.map { "\(c[$0] ?? 0)/\(t[$0]?.right ?? 0)/\(t[$0]?.total ?? 0)" }.joined(separator: "|") + examRules.kind.rawValue
        if let cache = readinessCache, cache.key == key { return cache.value }
        let value = Readiness.estimate(bank: bank, states: data.cards, tallies: t, rules: examRules)
        readinessCache = (key, value)
        return value
    }

    func streak(now: Date = .now) -> Int {
        let cal = Calendar.current
        let days = Set(data.doneDays.map { cal.startOfDay(for: $0) })
        var d = cal.startOfDay(for: now)
        if !days.contains(d) { d = cal.date(byAdding: .day, value: -1, to: d)! }
        var n = 0
        while days.contains(d) { n += 1; d = cal.date(byAdding: .day, value: -1, to: d)! }
        return n
    }

    /// Nur für automatische Bildschirmfotos (`-seedDemo YES`): Ein Lernender übt elf Tage lang über dieselben Wege wie in der
    /// App (`record`, `submitExam`), dazu drei Übungsprüfungen nachmittags; heute sind sieben Fragen beantwortet.
    /// So passen Lernkasten, Verlauf und Prüfungsreife zusammen. Nur bei leerem Lernstand.
    func seedDemo(now: Date = .now) {
        guard data.cards.isEmpty, data.exams.isEmpty else { return }
        let cal = Calendar.current
        let today = cal.startOfDay(for: now)
        func at(_ offset: Int, _ hour: Int, _ minute: Int) -> Date {
            cal.date(bySettingHour: hour, minute: minute, second: 0, of: cal.date(byAdding: .day, value: offset, to: today)!)!
        }
        data.examDate = cal.date(byAdding: .day, value: 38, to: today)
        var rng = SeededRNG(seed: 7)
        func knows(_ q: Question) -> Bool {
            let chance: Double = switch state(q.id).stage { case .new: 0.74; case .shaky: 0.84; case .almost: 0.93; case .solid: 0.97 }
            return Double.random(in: 0..<1, using: &rng) < chance
        }
        for offset in -11 ... -1 {
            let time = at(offset, 17, 20)
            for q in todayQuestions(now: time) { record(q, correct: knows(q), leg: true, now: time) }
            finishLeg(now: time)
            if [-7, -4, -1].contains(offset) {
                let questions = examRules.draw(from: bank, using: &rng)
                var draft = ExamDraft(kind: .first, questions: questions, start: at(offset, 18, 5 + offset + 11))
                for q in questions {
                    let right = q.answers.filter(\.correct).compactMap(\.origin)
                    // Mit jeder Prüfung sicherer.
                    let ok = Double.random(in: 0..<1, using: &rng) < 0.96 + Double(offset) * 0.018
                    if q.isNumber { draft.setNumber(ok ? q.number : (q.number ?? 0) + 5, in: q.id) }
                    else if ok { right.forEach { draft.toggle($0, in: q.id) } }
                    else { draft.toggle(q.answers.first { !$0.correct }?.origin ?? 0, in: q.id) }
                }
                submitExam(draft, now: at(offset, 18, 33 + offset + 11))
            }
        }
        for q in todayQuestions(now: now).prefix(7) { record(q, correct: knows(q), leg: true, now: now) }
        save()
    }

    /// Nur für Bildschirmfotos (`-seedPlan YES`): eben ausgefüllter Fragebogen, Prüfung in etwa zwei Wochen.
    func seedPlan(now: Date = .now) { setExamDate(Calendar.current.date(byAdding: .day, value: 14, to: now), rough: true) }

    /// Nur für Bildschirmfotos (`-shotOpen legdone`): den Rest der heutigen Etappe beantworten.
    func seedLegDone(now: Date = .now) {
        for (i, q) in todayQuestions(now: now).enumerated() { record(q, correct: i > 1, leg: true, now: now) }
    }

    /// Nur für Bildschirmfotos: Gratis-Fragen des Tages sind verbraucht (`-shotLimit YES`).
    func seedLimitReached(now: Date = .now) {
        data.practiceDay = Calendar.current.startOfDay(for: now)
        data.practiceCount = FreeLimits.legQuestions
    }

    private func save() {
        guard let url, !isLocked else { return }
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        if let raw = try? JSONEncoder().encode(data) { try? raw.write(to: url, options: .atomic) }
    }
}

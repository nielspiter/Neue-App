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
    /// Davon richtig beantwortet (für „12 von 15 richtig“ am Ende).
    var legRight: Int?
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
    /// Beginn verworfener Übungsprüfungen mit mindestens einer Antwort: Sie zählen für „eine Prüfung am Tag gratis“.
    var discardedExams: [Date]?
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
    /// Nicht bestanden, obwohl die Fehlerpunkte noch erlaubt wären: zwei Fragen mit 5 Punkten waren falsch (FeV Anlage 7).
    var failedByFives: Bool { !passed && errorPoints <= rules.maxPoints }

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
    /// Das letzte Speichern ist gescheitert (zum Beispiel iPhone voll). Die App sagt es einmal.
    private(set) var saveFailed = false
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
        data = LearningData()
        take(raw, from: url)
    }

    /// Gelesene Datei übernehmen. Unlesbar: nie einfach überschreiben, sondern zur Seite legen und neu beginnen.
    /// Geht selbst das nicht, bleibt sie gesperrt, und es wird nichts darüber geschrieben.
    private func take(_ raw: Data, from url: URL) {
        isLocked = false
        if let d = try? JSONDecoder().decode(LearningData.self, from: raw) {
            data = d
            return
        }
        let copy = Self.damagedURL(for: url)
        try? FileManager.default.removeItem(at: copy)
        do {
            try FileManager.default.moveItem(at: url, to: copy)
            wasDamaged = true
        } catch {
            isLocked = true
        }
    }

    /// Beim Öffnen der App: War die Datei beim Start gesperrt, jetzt lesen. Nie einen leeren Stand darüber schreiben.
    func loadIfLocked() {
        guard isLocked, let url, let raw = try? Data(contentsOf: url) else { return }
        take(raw, from: url)
        if !isLocked, saveFailed { saveFailed = false }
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
        let legTime = started ?? now
        if leg {
            let legDay = Calendar.current.startOfDay(for: legTime)
            if data.legDay != legDay {
                // Erste Antwort des Tages: Umfang der Etappe festhalten, damit „noch N Fragen“ gleichmäßig sinkt.
                let plan = todayPlan(now: legTime), full = fullPlan(now: legTime).total
                data.legCapped = plan.total < full ? true : nil
                data.legFull = full
                data.legTotal = plan.total
                data.legDay = legDay; data.legDone = 0; data.legRight = 0
            }
            data.legDone = (data.legDone ?? 0) + 1
            if correct { data.legRight = data.legRight.map { $0 + 1 } }
        }
        countPractice(started: legTime, now: now)
        apply(q, correct: correct, now: now)
        // Gleich hier und nicht erst auf der Schlussseite: Wer nach der letzten Antwort schließt, hat die Etappe trotzdem geschafft.
        // Auch andere Runden können eine begonnene Etappe beenden: Die Gratis-Grenze ist erreicht oder keine Frage mehr offen.
        if leg || isLegStarted(now: legTime) { finishLeg(now: legTime) }
        save()
    }

    /// Gratis-Grenze: Eine Runde verbraucht die Fragen des Tages, an dem sie begann, nicht die von morgen.
    private func countPractice(started: Date, now: Date) {
        let cal = Calendar.current, day = cal.startOfDay(for: started)
        if data.practiceDay != day {
            // Rest einer Runde von gestern, während heute schon gezählt wird: Der heutige Stand bleibt.
            if let counted = data.practiceDay, day < counted, counted == cal.startOfDay(for: now) { return }
            data.practiceDay = day
            data.practiceCount = 0
        }
        data.practiceCount = (data.practiceCount ?? 0) + 1
    }

    /// Lernkasten und Trefferquote fortschreiben. In die Quote geht je Frage und Tag nur die erste Antwort ein:
    /// Wer dieselbe Frage gleich noch einmal beantwortet, hat sie eben erst gelesen.
    private func apply(_ q: Question, correct: Bool, now: Date) {
        let before = state(q.id), day = Calendar.current.startOfDay(for: now)
        if before.tallied != day {
            var all = data.tallies ?? [:]
            var t = all[String(before.stage.rawValue)] ?? HitTally()
            t.total += 1
            if correct { t.right += 1 }
            all[String(before.stage.rawValue)] = t
            data.tallies = all
        }
        var after = Leitner.answer(before, correct: correct, now: now)
        after.tallied = day
        data.cards[q.id] = after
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

    /// Richtige und alle Antworten der heutigen Etappe; nil, solange keine beantwortet ist.
    func legScore(now: Date = .now) -> (right: Int, count: Int)? {
        guard let d = data.legDay, Calendar.current.isDate(d, inSameDayAs: now), let right = data.legRight,
              let count = data.legDone, count > 0 else { return nil }
        return (right, count)
    }

    func isLegDone(now: Date = .now) -> Bool {
        data.doneDays.contains { Calendar.current.isDate($0, inSameDayAs: now) }
    }

    /// Heute wurde schon eine Frage der Etappe beantwortet; ihr Umfang steht damit fest.
    func isLegStarted(now: Date = .now) -> Bool { data.legDay.map { Calendar.current.isDate($0, inSameDayAs: now) } ?? false }

    /// Woraus die offenen Fragen der Etappe bestehen: Wiederholungen, neue Fragen und deren Themen, das häufigste zuerst.
    func legMix(now: Date = .now) -> (review: Int, fresh: Int, topics: [Topic]) {
        let fresh = todayQuestions(now: now).filter { state($0.id).stage == .new }
        let groups = Dictionary(grouping: fresh, by: \.topic)
        let topics = groups.keys.sorted { (a: Topic, b: Topic) -> Bool in
            let x = groups[a]?.count ?? 0, y = groups[b]?.count ?? 0
            return x == y ? a.rawValue < b.rawValue : x > y
        }
        return (todayQuestions(now: now).count - fresh.count, fresh.count, topics)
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

    /// Verwerfen: kein Eintrag im Verlauf. Mit mindestens einer Antwort ist die Gratis-Prüfung des Tages trotzdem verbraucht,
    /// sonst ließe sich die Grenze durch Neubeginnen umgehen.
    func discardExam(_ draft: ExamDraft, now: Date = .now) {
        data.openExam = nil
        if draft.answeredCount > 0 {
            let recent = (data.discardedExams ?? []).filter { now.timeIntervalSince($0) < 3 * 86_400 }
            data.discardedExams = recent + [draft.start]
        }
        save()
    }

    /// Abgeben: bewertet, in den Verlauf, jede beantwortete Frage in den Lernkasten.
    @discardableResult
    func submitExam(_ draft: ExamDraft, timeUp: Bool = false, now: Date = .now) -> ExamRecord {
        let questions = draft.questions(from: bank)
        let rec = evaluate(draft, timeUp: timeUp, now: now)
        data.exams.append(rec)
        let wrongIDs = Set(draft.wrong(in: questions).map(\.id))
        // Offene Fragen kosten Punkte, sagen aber nichts über das Können: Lernkasten und Trefferquote bleiben.
        for q in questions where !draft.answer(q.id).isEmpty { apply(q, correct: !wrongIDs.contains(q.id), now: now) }
        data.openExam = nil
        save()
        return rec
    }

    /// Bewertung einer Prüfung als Eintrag für den Verlauf, ohne etwas zu speichern.
    private func evaluate(_ draft: ExamDraft, timeUp: Bool, now: Date) -> ExamRecord {
        let wrong = draft.wrong(in: draft.questions(from: bank))
        let r = draft.rules.evaluate(wrong: wrong)
        var by: [String: Int] = [:]
        for q in wrong { by[q.topic.rawValue, default: 0] += q.points }
        return ExamRecord(date: now, started: draft.start, errorPoints: r.errorPoints, passed: r.passed, byTopic: by, kind: draft.kind,
                          questionIDs: draft.questionIDs, answers: draft.answers, timeUp: timeUp ? true : nil)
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
        (data.exams.map { $0.started ?? $0.date } + (data.discardedExams ?? []))
            .filter { Calendar.current.isDate($0, inSameDayAs: now) }.count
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
    /// `false`: Eine Datei ließ sich nicht entfernen. Dann bleibt der Lernstand, wie er war.
    @discardableResult
    func deleteAll() -> Bool {
        if let url {
            guard Self.isGone(url) else { return false }
            guard Self.isGone(Self.damagedURL(for: url)) else {
                save()
                return false
            }
        }
        data = LearningData()
        wasDamaged = false
        saveFailed = false
        isLocked = false
        return true
    }

    private static func isGone(_ url: URL) -> Bool {
        try? FileManager.default.removeItem(at: url)
        return !FileManager.default.fileExists(atPath: url.path)
    }

    // MARK: Auswertungen

    var counts: [Stage: Int] { Leitner.counts(data.cards, ids: bank.map(\.id)) }

    func counts(topic: Topic) -> [Stage: Int] {
        Leitner.counts(data.cards, ids: bank.filter { $0.topic == topic }.map(\.id))
    }

    /// Thema mit den meisten unsicheren Fragen, nil = nichts unsicher.
    var mostShaky: Topic? {
        var best: (topic: Topic, count: Int)?
        for t in Topic.allCases {
            let n = counts(topic: t)[.shaky] ?? 0
            if n > (best?.count ?? 0) { best = (t, n) }
        }
        return best?.topic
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

    /// Kurze Runde zu einem Thema: erst Unsicheres, dann noch nie Gesehenes, dann der Rest.
    func topicRound(_ topic: Topic, count: Int = FreeLimits.legQuestions) -> [Question] {
        let all = questions(topic: topic).shuffled()
        let order: [Stage] = [.shaky, .new, .almost, .solid]
        return Array(order.flatMap { stage in all.filter { state($0.id).stage == stage } }.prefix(count))
    }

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

    /// Fragen, die mindestens einmal beantwortet wurden.
    var seenCount: Int { bank.count - newQuestions.count }
    var practisedTopics: Int { Set(bank.filter { state($0.id).stage != .new }.map(\.topic)).count }
    /// Ab so vielen gesehenen Fragen zeigt die App eine Schätzung; vorher wäre sie vor allem geraten. Die Hälfte der Sammlung,
    /// aber höchstens 127 (die Hälfte der 253 Fragen der ersten Fassung): Neue Fragen nehmen niemandem seine Schätzung weg.
    var estimateNeeds: Int { min((bank.count + 1) / 2, 127) }
    var hasEstimate: Bool { !data.exams.isEmpty && !bank.isEmpty && seenCount >= estimateNeeds }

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

    // MARK: Beispieldaten für Bildschirmfotos (ersetzen immer den ganzen Lernstand)

    /// `-seedDemo YES`: Etappe 12 nach elf Lerntagen (ein Tag ausgelassen, davor drei, danach acht in Folge),
    /// sieben von 15 Fragen beantwortet, noch 38 Tage; dazu drei Übungsprüfungen mit
    /// 19, 14 und 9 Fehlerpunkten. Feste Zahlen, damit jedes Foto dasselbe zeigt: 9 unsicher, 118 neu, 84 fast sicher, 42 sicher.
    func seedDemo(days: Int = 11, answered: Int = 7, examIn: Int = 38, now: Date = .now) {
        deleteAll()
        let cal = Calendar.current
        let today = cal.startOfDay(for: now)
        func day(_ n: Int) -> Date { cal.date(byAdding: .day, value: n, to: today) ?? today }
        let plan: [(topic: Topic, shaky: [String], shakyCount: Int, solid: Int, almost: Int)] = [
            (.priority, ["p35"], 3, 7, 12), (.behaviour, ["v08"], 2, 9, 18), (.technique, ["t03", "t15"], 2, 3, 9),
            (.danger, [], 1, 8, 12), (.fitness, ["e01"], 1, 3, 7), (.signs, [], 0, 6, 10), (.environment, [], 0, 2, 6), (.operation, [], 0, 4, 10)
        ]
        for p in plan {
            let all = questions(topic: p.topic).map(\.id)
            var ids = p.shaky + all.filter { !p.shaky.contains($0) }
            for id in ids.prefix(p.shakyCount) { data.cards[id] = CardState(stage: .shaky, due: day(-1), right: 1, wrong: 1) }
            ids.removeFirst(min(p.shakyCount, ids.count))
            for id in ids.prefix(p.solid) { data.cards[id] = CardState(stage: .solid, due: day(4), right: 3) }
            ids.removeFirst(min(p.solid, ids.count))
            for id in ids.prefix(p.almost) { data.cards[id] = CardState(stage: .almost, streak: 1, due: day(2), right: 2) }
        }
        data.tallies = [
            String(Stage.new.rawValue): HitTally(right: 114, total: 135), String(Stage.shaky.rawValue): HitTally(right: 20, total: 24),
            String(Stage.almost.rawValue): HitTally(right: 60, total: 65), String(Stage.solid.rawValue): HitTally(right: 40, total: 42)
        ]
        // `days` geschaffte Tage mit einer Lücke: So stehen Etappe 12 und 9 Tage in Folge nicht mit derselben Zahl da.
        data.doneDays = (1...max(1, days + 1)).filter { $0 != days - 2 }.reversed().map { day(-$0) }
        data.examDate = day(examIn)
        data.legDay = today
        data.legTotal = 15; data.legFull = 15; data.legDone = answered; data.legRight = answered
        data.practiceDay = today; data.practiceCount = answered
        data.reminderMinutes = 18 * 60
        func evening(_ n: Int) -> Date { cal.date(bySettingHour: 18, minute: 30, second: 0, of: day(n)) ?? day(n) }
        data.exams = [
            sampleExam(wrong: ["p10", "e05", "v25", "g01"], date: evening(-7)),
            sampleExam(wrong: ["p13", "e08", "v04"], date: evening(-4)),
            sampleExam(wrong: ["e01", "t15"], date: evening(-1))
        ]
        save()
    }

    /// Eine Übungsprüfung, in der genau diese Fragen falsch beantwortet sind.
    func sampleExam(wrong: [String], date: Date) -> ExamRecord {
        var rng = SeededRNG(seed: 7)
        var list = ExamRules().draw(from: bank, using: &rng)
        for q in bank where wrong.contains(q.id) && !list.contains(where: { $0.id == q.id }) {
            if let i = list.lastIndex(where: { $0.basis == q.basis && !wrong.contains($0.id) }) { list[i] = q }
        }
        var draft = ExamDraft(kind: .first, questions: list, start: date.addingTimeInterval(-1500))
        for q in list {
            let isWrong = wrong.contains(q.id)
            if q.isNumber {
                draft.setNumber(isWrong ? (q.number ?? 0) + 5 : q.number, in: q.id)
            } else {
                let picks = isWrong ? Array(q.answers.filter { !$0.correct }.prefix(1)) : q.answers.filter(\.correct)
                for a in picks { if let origin = a.origin { draft.toggle(origin, in: q.id) } }
            }
        }
        return evaluate(draft, timeUp: false, now: date)
    }

    /// `-seedNext YES`: der Tag danach, Etappe 13 mit vier Antworten.
    func seedNext(now: Date = .now) { seedDemo(days: 12, answered: 4, examIn: 37, now: now) }

    /// `-seedStart YES`: erste Etappe, noch keine Antwort, Prüfung in 49 Tagen.
    func seedStart(now: Date = .now) {
        deleteAll()
        setExamDate(Calendar.current.date(byAdding: .day, value: 49, to: now))
    }

    /// Nur für Bildschirmfotos (`-seedPlan YES`): eben ausgefüllter Fragebogen, Prüfung in etwa zwei Wochen.
    func seedPlan(now: Date = .now) {
        deleteAll()
        setExamDate(Calendar.current.date(byAdding: .day, value: 14, to: now), rough: true)
    }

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
        guard let url else { return }
        guard !isLocked else {
            // Nicht gesichert, also auch nicht so tun.
            if !saveFailed { saveFailed = true }
            return
        }
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        do {
            try JSONEncoder().encode(data).write(to: url, options: .atomic)
            if saveFailed { saveFailed = false }
        } catch {
            if !saveFailed { saveFailed = true }
        }
    }
}

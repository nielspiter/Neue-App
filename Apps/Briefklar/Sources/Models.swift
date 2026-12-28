import Foundation
import SwiftData

/// Antwort der KI (Format im Proxy unter recipes/letter.ts).
struct LetterAnalysis: Codable, Equatable {
    var isLetter: Bool
    var sender: Sender
    var subject: String
    var letterDate: String
    var letterType: String
    var summary: String
    var keyPoints: [String]
    var deadline: Deadline
    var urgency: String
    var amounts: [Amount]
    var references: [Reference]
    var steps: [Step]
    var reply: Reply
    var terms: [Term]
    var help: HelpAdvice
    var note: String
    /// Warnzeichen für einen gefälschten Brief laut KI (fehlt bei älteren Briefen).
    var scamSignsRaw: [String]?
    /// Antwort auf eine Rückfrage zum Brief (fehlt ohne Rückfrage).
    var answerRaw: String?
    var answer: String { answerRaw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "" }
    /// Das Wichtigste in einem Satz, und was passiert, wenn man nichts tut (fehlen bei älteren Briefen).
    var inOneSentenceRaw: String?
    var ifIgnoredRaw: String?
    /// Weitere Fristen im selben Brief (z. B. Einspruch neben der Zahlung), je mit eigener Stelle und Rechnung.
    var otherDeadlinesRaw: [Deadline]?
    var otherDeadlines: [Deadline] { (otherDeadlinesRaw ?? []).filter { $0.kind != "none" } }
    /// Was laut KI unter einem schwarzen Balken liegt: "letter_date", "deadline", "amount" (fehlt bei älteren Briefen).
    var coveredRaw: [String]?
    /// "none", "possible" oder "yes": ob laut KI dem Leser gekündigt wird, auch umschrieben (fehlt bei älteren Briefen).
    var terminationRaw: String?
    /// Antwort auf „Geht es um eine Kündigung?“. Steht nicht in der Antwort der KI, `LetterCase.analysis` setzt sie ein.
    var toldTermination: Bool?
    /// Arbeit oder Wohnung, wenn der Nutzer das dazu gesagt hat.
    var toldKind: Termination.Kind?
    /// Alle Fristen, die wichtigste zuerst.
    var allDeadlines: [Deadline] { [deadline] + otherDeadlines }

    var inOneSentence: String { inOneSentenceRaw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "" }
    var ifIgnored: String { ifIgnoredRaw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "" }

    enum CodingKeys: String, CodingKey {
        case coveredRaw = "covered", terminationRaw = "termination", scamSignsRaw = "scam_signs", inOneSentenceRaw = "in_one_sentence", ifIgnoredRaw = "if_ignored", answerRaw = "answer"
        case otherDeadlinesRaw = "other_deadlines"
        case isLetter = "is_letter", sender, subject, letterDate = "letter_date", letterType = "letter_type"
        case summary, keyPoints = "key_points", deadline, urgency, amounts, references, steps, reply, terms, help, note
    }

    struct Sender: Codable, Equatable {
        var name: String
        var kind: String
    }

    struct Deadline: Codable, Equatable {
        var date: String
        var kind: String
        var description: String
        var isEstimated: Bool
        /// Wovon die Frist abhängt: "fixed_date", "after_receipt", "after_letter_date" oder "none".
        var basis: String = "fixed_date"
        /// Zeitraum, z. B. 1 Monat oder 14 Tage (0, wenn ein festes Datum genannt ist).
        var periodAmount: Double = 0
        /// "days", "weeks", "months" oder "none".
        var periodUnit: String = "none"
        /// Die Stelle im Brief, wörtlich.
        var quote: String = ""
        /// Was zu tun ist, in wenigen Wörtern („412 € zahlen“). Fehlt bei älteren Briefen.
        var action: String = ""
        /// Welcher Weg gilt, vom Nutzer am Brief abgelesen. Steht nicht in der Antwort der KI, `LetterCase.analysis` setzt es ein.
        var chosenRemedy: String?

        enum CodingKeys: String, CodingKey {
            case date, kind, description, isEstimated = "is_estimated"
            case basis, periodAmount = "period_amount", periodUnit = "period_unit", quote, action
        }

        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            date = try c.decodeIfPresent(String.self, forKey: .date) ?? ""
            kind = try c.decodeIfPresent(String.self, forKey: .kind) ?? "none"
            description = try c.decodeIfPresent(String.self, forKey: .description) ?? ""
            isEstimated = try c.decodeIfPresent(Bool.self, forKey: .isEstimated) ?? false
            basis = try c.decodeIfPresent(String.self, forKey: .basis) ?? (kind == "none" ? "none" : "fixed_date")
            periodAmount = try c.decodeIfPresent(Double.self, forKey: .periodAmount) ?? 0
            periodUnit = try c.decodeIfPresent(String.self, forKey: .periodUnit) ?? "none"
            quote = try c.decodeIfPresent(String.self, forKey: .quote) ?? ""
            action = try c.decodeIfPresent(String.self, forKey: .action) ?? ""
        }

        /// Der Zeitraum ist brauchbar, um auf dem Gerät zu rechnen.
        var hasPeriod: Bool { periodAmount >= 1 && periodAmount <= 1000 && ["days", "weeks", "months"].contains(periodUnit) }
        /// Uhrzeit eines Termins, wenn sie eindeutig im Satz steht.
        var time: ClockTime? { kind == "appear" && basis == "fixed_date" ? ClockTime.find(in: quote) : nil }
        /// Die Stelle im Brief fehlt: dann rechnet die App keine Zahl (Messlatte Nr. 38).
        var hasQuote: Bool { !quote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !Covered.isMarked(quote) }
    }

    struct Amount: Codable, Equatable, Hashable {
        var label: String
        var value: Double
        var currency: String
        /// Unsicher gelesen: erst am Brief prüfen (fehlt bei älteren Briefen).
        var uncertain: Bool? = nil
        var isUncertain: Bool { uncertain == true }
    }

    struct Reference: Codable, Equatable, Hashable {
        var label: String
        var value: String
        /// Unsicher gelesen: nicht zum Kopieren anbieten, bis am Brief bestätigt.
        var uncertain: Bool? = nil
        var isUncertain: Bool { uncertain == true }
    }

    struct Step: Codable, Equatable, Hashable {
        var title: String
        var detail: String
    }

    struct Reply: Codable, Equatable {
        var needed: Bool
        var subject: String
        var body: String

        /// Betreff und Text zusammen, zum Kopieren.
        var fullText: String {
            [subject.isEmpty ? "" : "Betreff: \(subject)", body].filter { !$0.isEmpty }.joined(separator: "\n\n")
        }
    }

    struct Term: Codable, Equatable, Hashable {
        var term: String
        var meaning: String
    }

    struct HelpAdvice: Codable, Equatable {
        var level: String
        var topic: String
        var reason: String
    }

    /// Brauchbar heißt: Ein Brief wurde erkannt und erklärt.
    var isUsable: Bool { isLetter && !summary.isEmpty }

    /// Ordnet die Fristen beim Speichern wie später auf Start, Liste und Hauptknopf (`order`). So geht keine frühere Frist unter,
    /// und eine genannte, aber unklare Frist wird nicht als „keine Frist“ gezeigt.
    func earliestDeadlineFirst(receivedAt: Date?, country: String, now: Date = .now) -> LetterAnalysis {
        guard !otherDeadlines.isEmpty else { return self }
        let all = allDeadlines
        let order = Self.order(all.map { deadline in
            (deadline.kind, DeadlineRules.plan(for: deadline, letterDate: dateOfLetter, senderKind: sender.kind, receivedAt: receivedAt, country: country, now: now))
        }, now: now)
        var result = self
        result.deadline = all[order[0]]
        result.otherDeadlinesRaw = order.dropFirst().map { all[$0] }.filter { $0.kind != "none" }
        return result
    }

    /// Welche Frist vorn steht: von heute an die nächste, dann die zuletzt verstrichene, dann eine Zahlung ohne lesbaren Tag,
    /// dann ein verstrichenes Rechtsmittel (freiwillig, deshalb nie vor etwas Offenem), dann andere unklare.
    static func order(_ rows: [(kind: String, plan: DeadlineRules.Plan)], now: Date) -> [Int] {
        func rank(_ row: (kind: String, plan: DeadlineRules.Plan)) -> (Int, TimeInterval) {
            guard let date = row.plan.date else {
                let isUnclear = row.plan.missingQuote || row.plan.noPeriod || row.plan.needsDay
                return (isUnclear ? row.kind == "pay" ? 2 : 4 : 5, 0)
            }
            if Letters.daysLeft(until: date, now: now) >= 0 { return (0, date.timeIntervalSince1970) }
            return (row.kind == "objection" ? 3 : 1, -date.timeIntervalSince1970)
        }
        let ranks = rows.map(rank)
        return rows.indices.sorted { a, b in
            if ranks[a].0 != ranks[b].0 { return ranks[a].0 < ranks[b].0 }
            if ranks[a].1 != ranks[b].1 { return ranks[a].1 < ranks[b].1 }
            return a < b
        }
    }

    var urgencyLevel: Urgency { Urgency(rawValue: urgency) ?? .medium }
    /// Frist laut KI (nur Rückfall, wenn auf dem Gerät nicht gerechnet werden kann).
    var deadlineDate: Date? { Letters.parseDay(deadline.date) }
    /// Liegt ein Balken über dem Briefdatum, zählt auch ein gemeldetes nicht: Es wäre geraten.
    var dateOfLetter: Date? { coveredRaw?.contains("letter_date") == true ? nil : Letters.parseDay(letterDate) }
    /// Briefdatum, wenn es stimmen kann: Ein Tag in der Zukunft ist falsch gelesen.
    func letterDay(now: Date = .now) -> Date? { dateOfLetter.flatMap { Letters.daysLeft(until: $0, now: now) <= 0 ? $0 : nil } }
}

enum Urgency: String, CaseIterable, Comparable {
    case low, medium, high

    private var order: Int {
        switch self {
        case .low: return 0
        case .medium: return 1
        case .high: return 2
        }
    }

    static func < (lhs: Urgency, rhs: Urgency) -> Bool { lhs.order < rhs.order }
}

/// Schwarze Balken im Foto sind gewollt. Liegt einer über Datum, Frist oder Betrag, rät die App nicht, sondern fragt nach.
enum Covered {
    /// Ein Satz mit einer Lücke unter dem Balken ist keine wörtliche Stelle.
    static func isMarked(_ quote: String) -> Bool {
        quote.range(of: #"[█■▇▆]|\[\s*(?:redacted|geschwärzt|schwarz|verdeckt|covered|blacked out|unleserlich)[^\]]*\]"#, options: [.regularExpression, .caseInsensitive]) != nil
    }

    /// Spricht ein Warnzeichen nur von unseren eigenen Balken?
    static func isAboutBars(_ sign: String) -> Bool {
        sign.range(of: #"geschwärzt|schwärzung|schwarze[nrms]? (?:balken|fläche|streifen)|überdeckt|redact|blacked[- ]out|black (?:bar|box|strip)|noirci|caviard|(?:barre|bande|rectangle)s? noire?s?|tachad|(?:barra|franja)s? negra|oscurat|annerit|(?:barra|striscia|barre|strisce) ner[ae]|rasurad|tarja|barras? pretas?|zwartgemaakt|zwarte (?:balk|strook|vlak)|zamazan|zaczernion|zakryt|czarn\p{L}+ (?:pas|prostok)"#,
                   options: [.regularExpression, .caseInsensitive]) != nil
    }

    /// Fragen zu verdeckten Angaben, feste Texte der App.
    static func questions(_ analysis: LetterAnalysis) -> [String] {
        ["letter_date", "deadline", "amount"].filter { analysis.coveredRaw?.contains($0) == true }.map { T("covered.\($0)") }
    }
}

/// Eine Rückfrage mit Antwort, zum Brief gespeichert.
struct AskedQuestion: Codable, Equatable, Hashable {
    var question: String
    var answer: String
}

/// Angefangener Antwortbrief. Bleibt beim Brief gespeichert, bis der Nutzer eine andere Vorlage wählt.
struct ReplyDraft: Codable, Equatable {
    var kind: String
    var recipient: String
    var subject: String
    var body: String
}

/// Eine Frist mit festem Tag, wie sie Start, Liste und Erinnerungen brauchen.
struct DueDate: Equatable {
    var kind: String
    var date: Date
    /// Ankunftstag oder Datum noch nicht bestätigt.
    var isOpen: Bool
    /// Uhrzeit, nur bei Terminen.
    var time: ClockTime?
    /// Der Satz im Brief dazu.
    var quote: String = ""
    /// Ab dem Briefdatum gerechnet: Das wahre Ende liegt an diesem Tag oder später.
    var isSafe: Bool = false
    /// Ende nach der Angabe des Nutzers.
    var stated: Date?
    /// Nur der angegebene Ankunftstag trägt dieses Datum, das Briefdatum fehlt. Das steht auch nach „Datum stimmt“ dabei.
    var isOwnWord: Bool = false
    /// Platz in `LetterAnalysis.allDeadlines`.
    var index = 0

    var isAppointment: Bool { kind == "appear" }

    /// So lange nach dem sicheren Tag kann ein Brief gewöhnlich noch rechtzeitig sein (später Zustellversuch, Abholung).
    static let graceDays = 21

    /// Wirklich vorbei? Nach dem sicheren Tag noch nicht: Bis dahin heißt die Frist „heute klären“. Vor Kommendem steht sie trotzdem nie.
    func isPast(now: Date) -> Bool {
        let days = Letters.daysLeft(until: date, now: now)
        guard days < 0, isSafe else { return days < 0 }
        return days < -Self.graceDays && (stated.map { Letters.daysLeft(until: $0, now: now) < 0 } ?? true)
    }

    /// Der sichere Tag ist vorbei. Nie „zu spät“ sagen: Entscheidend ist, wann der Brief ankam.
    func isSafeDayOver(now: Date) -> Bool { isSafe && Letters.daysLeft(until: date, now: now) < 0 }
}

/// Ein gespeicherter Brief mit Fristen und Schritten. Liegt nur auf dem iPhone.
@Model
final class LetterCase {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var sender: String = ""
    var senderKind: String = "other"
    var subject: String = ""
    var analysisData: Data?
    /// Fotos der Seiten (geschwärzt und verkleinert), nur lokal.
    @Attribute(.externalStorage) var pagesData: Data?
    /// Wichtigste Frist; vom Nutzer änderbar.
    var deadline: Date?
    var deadlineConfirmed: Bool = false
    /// Der Nutzer hat das Datum selbst gesetzt: nicht mehr neu rechnen.
    var deadlineManual: Bool = false
    /// Tag, an dem der Brief angekommen ist (Beginn der Frist), vom Nutzer bestätigt.
    var receivedAt: Date?
    /// Land, dessen Regeln beim Speichern galten (leer bei älteren Briefen).
    var country: String = ""
    /// So viele Schritte sind erledigt.
    var completedSteps: Int = 0
    var closedAt: Date?
    /// Der Nutzer möchte erinnert werden. Ob wirklich etwas geplant ist, sagt `ReminderState`.
    var remindersOn: Bool = true
    /// Eigene Notiz (z. B. "Am 3.12. angerufen, Frau Meier").
    var notes: String = ""
    /// Fundstellen der Fristsätze auf den Fotos ([QuoteSpot?], Reihenfolge wie `allDeadlines`).
    var spotsData: Data?
    var questionsData: Data?
    var draftData: Data?
    /// Unsicher gelesene Werte, die der Nutzer am Brief bestätigt hat.
    var checkedData: Data?

    init(analysis: LetterAnalysis, pages: [Data], receivedAt: Date? = nil, country: String = Letters.country, now: Date = .now) {
        self.createdAt = now
        self.sender = analysis.sender.name
        self.senderKind = analysis.sender.kind
        self.subject = analysis.subject
        // Die nächste Frist mit festem Tag steht vorn, damit Ergebnis, Liste und Erinnerung dieselbe zeigen.
        let ordered = analysis.earliestDeadlineFirst(receivedAt: receivedAt, country: country, now: now)
        self.analysisData = try? JSONEncoder().encode(ordered)
        self.pagesData = try? JSONEncoder().encode(pages)
        self.receivedAt = receivedAt
        self.country = country
        let plan = DeadlineRules.plan(for: ordered, receivedAt: receivedAt, country: country, now: now)
        self.deadline = plan.date
        self.deadlineConfirmed = !plan.isEstimated
    }

    private func decoded<Value: Decodable>(_ type: Value.Type, _ data: Data?) -> Value? {
        data.flatMap { try? JSONDecoder().decode(type, from: $0) }
    }

    var analysis: LetterAnalysis? {
        guard var result = decoded(LetterAnalysis.self, analysisData) else { return nil }
        if let told = checkedValues.first(where: { $0.hasPrefix(Self.terminationKey) })?.dropFirst(Self.terminationKey.count) {
            result.toldTermination = told != "no"
            result.toldKind = told == "job" ? .job : told == "home" ? .home : nil
        }
        // Vom Nutzer am Brief abgelesen: zählt vor dem, was die KI gelesen hat, und auch unter einem Balken.
        if let day = ownLetterDate {
            result.letterDate = Letters.dayString(day)
            result.coveredRaw = result.coveredRaw?.filter { $0 != "letter_date" }
        }
        let answers = checkedValues.filter { $0.hasPrefix(Self.remedyKey) }
        guard !answers.isEmpty else { return result }
        func answered(_ deadline: LetterAnalysis.Deadline) -> LetterAnalysis.Deadline {
            var deadline = deadline
            let key = Self.remedyKey(deadline)
            deadline.chosenRemedy = answers.first { $0.hasPrefix(key) }.map { String($0.dropFirst(key.count)) }
            return deadline
        }
        result.deadline = answered(result.deadline)
        result.otherDeadlinesRaw = result.otherDeadlinesRaw?.map(answered)
        return result
    }

    private static let terminationKey = "termination:"

    /// „Geht es um eine Kündigung?“ Der Nutzer hat am Brief nachgelesen.
    func answer(isTermination: Bool) {
        answerTermination(isTermination ? "yes" : "no")
    }

    /// „Ja, meine Arbeit“ (job), „Ja, meine Wohnung“ (home), „Ja“ (yes) oder „Nein“ (no).
    func answerTermination(_ answer: String) {
        checkedValues = checkedValues.filter { !$0.hasPrefix(Self.terminationKey) }.union([Self.terminationKey + answer])
    }

    private static let letterDateKey = "letterdate:"

    /// Datum, das der Nutzer oben auf dem Brief gelesen hat.
    var ownLetterDate: Date? {
        checkedValues.first { $0.hasPrefix(Self.letterDateKey) }.flatMap { Letters.parseDay(String($0.dropFirst(Self.letterDateKey.count))) }
    }

    /// Mit dem Briefdatum rechnet die App wieder den sicheren Tag, statt sich auf den Ankunftstag zu verlassen.
    func setLetterDate(_ day: Date) {
        checkedValues = checkedValues.filter { !$0.hasPrefix(Self.letterDateKey) }.union([Self.letterDateKey + Letters.dayString(day)])
        guard !deadlineManual, let analysis else { return }
        let plan = rule(for: analysis.deadline, in: analysis)
        deadline = plan.date
        deadlineConfirmed = !plan.isEstimated
    }

    private static let remedyKey = "remedy:"
    private static func remedyKey(_ deadline: LetterAnalysis.Deadline) -> String { "\(remedyKey)\(deadline.quote):" }

    /// „Klage“ oder „Widerspruch“: Der Nutzer hat am Ende des Bescheids nachgelesen.
    func choose(remedy: String, for deadline: LetterAnalysis.Deadline) {
        let key = Self.remedyKey(deadline)
        checkedValues = checkedValues.filter { !$0.hasPrefix(key) }.union([key + remedy])
    }
    var pages: [Data] { decoded([Data].self, pagesData) ?? [] }

    var spots: [QuoteSpot?]? {
        get { decoded([QuoteSpot?].self, spotsData) }
        set { spotsData = newValue.flatMap { try? JSONEncoder().encode($0) } }
    }
    var questions: [AskedQuestion] {
        get { decoded([AskedQuestion].self, questionsData) ?? [] }
        set { questionsData = try? JSONEncoder().encode(newValue) }
    }
    var draft: ReplyDraft? {
        get { decoded(ReplyDraft.self, draftData) }
        set { draftData = newValue.flatMap { try? JSONEncoder().encode($0) } }
    }
    var checkedValues: Set<String> {
        get { decoded(Set<String>.self, checkedData) ?? [] }
        set { checkedData = try? JSONEncoder().encode(newValue) }
    }

    /// Die Schritte der KI. Einen Link oder Code nennt die App nie als Aufgabe.
    var steps: [LetterAnalysis.Step] {
        guard let analysis else { return [] }
        return analysis.steps.map { LinkTask.safe($0, in: analysis) }
    }

    var isClosed: Bool { closedAt != nil }

    /// Land für Regeln: das beim Speichern gültige.
    var rulesCountry: String { country.isEmpty ? Letters.country : country }

    /// Rechnung zu einer Frist dieses Briefs. Als „heute“ gilt der Tag des Speicherns: Ein Briefdatum, das damals in der Zukunft lag, bleibt falsch gelesen.
    func rule(for deadline: LetterAnalysis.Deadline, in analysis: LetterAnalysis) -> DeadlineRules.Plan {
        var plan = DeadlineRules.plan(for: deadline, letterDate: analysis.dateOfLetter, senderKind: analysis.sender.kind,
                                      receivedAt: receivedAt, country: rulesCountry, now: createdAt)
        // „Datum stimmt“ bei einer weiteren Frist: gilt nur für genau diesen Satz und diesen Tag.
        if let date = plan.date, plan.isEstimated, checkedValues.contains(Self.dateKey(deadline, date)) {
            plan.isEstimated = false
            plan.dateDiffers = false
            plan.periodDiffers = false
        }
        // Zählt die Frist ab dem Briefdatum und hat der Nutzer es selbst abgelesen, ist nichts mehr geschätzt.
        if ownLetterDate != nil, plan.date != nil, !plan.asksForReceipt, deadline.basis != "fixed_date", !plan.periodDiffers { plan.isEstimated = false }
        // Selbst eingetragen, als diese Frist noch vorn stand.
        let own = Self.ownKey(deadline)
        if let value = checkedValues.first(where: { $0.hasPrefix(own) }), let date = Letters.parseDay(String(value.dropFirst(own.count))) {
            plan = DeadlineRules.Plan(date: date, isEstimated: false, calculation: "", asksForReceipt: false, isManual: true)
        }
        return plan
    }

    private static func ownKey(_ deadline: LetterAnalysis.Deadline) -> String { "own:\(deadline.kind):\(deadline.quote):" }

    /// Rechnungen aller Fristen in der Reihenfolge von `allDeadlines`; für die erste gilt, was auf der Seite steht.
    private func rows(_ analysis: LetterAnalysis) -> [(kind: String, plan: DeadlineRules.Plan)] {
        analysis.allDeadlines.enumerated().map { index, item in
            var plan = rule(for: item, in: analysis)
            if index == 0, deadline != nil || deadlineManual { plan = DeadlineRules.Plan(date: deadline, isEstimated: !deadlineConfirmed, calculation: "", asksForReceipt: false) }
            return (item.kind, plan)
        }
    }

    /// Die Frist, um die es jetzt geht: für Start, Liste und Hauptknopf dieselbe.
    func leadIndex(now: Date) -> Int {
        guard let analysis, !analysis.otherDeadlines.isEmpty else { return 0 }
        return LetterAnalysis.order(rows(analysis), now: now).first ?? 0
    }

    /// Stellt die Frist nach vorn, um die es jetzt geht, damit Brief, Hauptknopf, Kalender und Start dieselbe nennen.
    /// Die bisherige bleibt als Zeile im Brief, mit allem, was der Nutzer dazu bestätigt oder eingetragen hat.
    @discardableResult
    func arrange(now: Date = .now) -> Bool {
        guard !isClosed, !(deadlineManual && deadline == nil), let analysis, var stored = decoded(LetterAnalysis.self, analysisData) else { return false }
        let lead = leadIndex(now: now)
        guard lead > 0 else { return false }
        var all = stored.allDeadlines
        let old = all[0], next = all.remove(at: lead)
        all.insert(next, at: 0)
        let plan = rule(for: analysis.allDeadlines[lead], in: analysis)
        if let deadline, deadlineManual || deadlineConfirmed {
            checkedValues.insert(deadlineManual ? Self.ownKey(old) + Letters.dayString(deadline) : Self.dateKey(old, deadline))
        }
        if var found = spots, found.count == all.count {
            let spot = found.remove(at: lead)
            found.insert(spot, at: 0)
            spots = found
        }
        stored.deadline = next
        stored.otherDeadlinesRaw = Array(all.dropFirst())
        analysisData = try? JSONEncoder().encode(stored)
        deadline = plan.date
        deadlineConfirmed = !plan.isEstimated
        deadlineManual = plan.isManual
        checkedValues = checkedValues.filter { !$0.hasPrefix(Self.ownKey(next)) }
        return true
    }

    private static func dateKey(_ deadline: LetterAnalysis.Deadline, _ date: Date) -> String {
        "d:\(deadline.kind):\(deadline.quote):\(Letters.dayString(date))"
    }

    /// Ob der Nutzer eine weitere Frist jetzt bestätigen kann.
    func canConfirm(_ plan: DeadlineRules.Plan) -> Bool {
        !isClosed && plan.date != nil && plan.isEstimated
    }

    /// Weitere Frist am Brief verglichen: Das Datum stimmt.
    func confirm(_ deadline: LetterAnalysis.Deadline) {
        guard let analysis, let date = rule(for: deadline, in: analysis).date else { return }
        checkedValues.insert(Self.dateKey(deadline, date))
    }

    /// Die Frist, die am Ankunftstag hängt (die wichtigste zuerst). `nil`, wenn keine davon abhängt oder der Nutzer den Tag selbst gesetzt hat.
    func receiptDeadline(in analysis: LetterAnalysis) -> LetterAnalysis.Deadline? {
        guard !isClosed, !deadlineManual else { return nil }
        return analysis.allDeadlines.first { rule(for: $0, in: analysis).asksForReceipt }
    }

    /// Ändert sich dieser Text, müssen die Mitteilungen neu geplant werden.
    var reminderKey: String { dueDates.map { "\(Letters.dayString($0.date))\($0.isOpen)\($0.isOwnWord ? "o" : "")" }.joined() + (isClosed ? "x" : "") + (isDoubtful ? "?" : hasWarning ? "!" : "") }

    /// Uhrzeit des Haupttermins. Hat der Nutzer den Tag selbst gesetzt, gilt die Uhrzeit aus dem Brief nicht mehr sicher.
    var mainTime: ClockTime? { deadlineManual ? nil : analysis?.deadline.time }

    /// Alle Fristen mit Tag: die wichtigste (vom Nutzer änderbar) und die weiteren aus dem Brief.
    var dueDates: [DueDate] {
        guard let analysis else { return deadline.map { [DueDate(kind: "other", date: $0, isOpen: !deadlineConfirmed)] } ?? [] }
        var result: [DueDate] = []
        if let deadline {
            let plan = rule(for: analysis.deadline, in: analysis)
            result.append(DueDate(kind: analysis.deadline.kind, date: deadline, isOpen: !deadlineConfirmed,
                                  time: deadlineManual ? nil : analysis.deadline.time, quote: analysis.deadline.quote,
                                  isSafe: plan.isSafe && !deadlineManual, stated: deadlineManual ? nil : plan.stated,
                                  isOwnWord: plan.isOwnWord && !deadlineManual))
        }
        for (index, other) in analysis.otherDeadlines.enumerated() {
            let plan = rule(for: other, in: analysis)
            if let date = plan.date { result.append(DueDate(kind: other.kind, date: date, isOpen: plan.isEstimated, time: other.time, quote: other.quote,
                                                                 isSafe: plan.isSafe, stated: plan.stated, isOwnWord: plan.isOwnWord, index: index + 1)) }
        }
        return result
    }

    /// Die nächste Frist von heute an; sind alle vorbei, die zuletzt verstrichene (`LetterAnalysis.order`).
    /// `nil`, wenn vorn eine Zahlung ohne lesbaren Tag steht.
    func nextDue(now: Date = .now) -> DueDate? {
        let lead = leadIndex(now: now)
        return dueDates.first { $0.index == lead }
    }

    /// Vorn steht eine Frist, die der Brief nennt, die App aber nicht rechnen kann, obwohl es andere mit Tag gibt.
    func unclearLead(now: Date) -> LetterAnalysis.Deadline? {
        guard let analysis else { return nil }
        let lead = leadIndex(now: now)
        return lead > 0 && !dueDates.contains { $0.index == lead } ? analysis.allDeadlines[lead] : nil
    }

    func add(question: String, answer: String) {
        let asked = AskedQuestion(question: question, answer: answer)
        if !questions.contains(asked) { questions.append(asked) }
    }

    /// Schritt abhaken; mit dem letzten ist der Brief erledigt.
    func completeStep() {
        completedSteps = min(completedSteps + 1, steps.count)
        if completedSteps >= steps.count { close() }
    }

    func undoStep() { completedSteps = max(0, completedSteps - 1) }

    func close() { closedAt = .now }

    func reopen() {
        closedAt = nil
        completedSteps = min(completedSteps, max(0, steps.count - 1))
    }

    /// Frist von Hand setzen. Bleibt der Tag gleich, ist er damit bestätigt.
    func setDeadline(_ date: Date?) {
        guard let date else {
            deadline = nil
            deadlineConfirmed = true
            deadlineManual = true
            return
        }
        if let old = deadline, Calendar.current.isDate(old, inSameDayAs: date), !deadlineManual {
            deadlineConfirmed = true
            return
        }
        deadline = date
        deadlineConfirmed = true
        deadlineManual = true
    }

    /// Freiwillige Angabe, wann der Brief ankam. Mit Briefdatum entsteht nur die zweite Zeile, Frist und Mitteilungen bleiben.
    /// Nur ohne lesbares Briefdatum rechnet die App ab diesem Tag.
    func confirmReceipt(_ day: Date) {
        receivedAt = day
        recalculate()
    }

    /// Der Nutzer weiß den Tag nicht (mehr): zurück zum sicheren Datum allein.
    func clearReceipt() {
        receivedAt = nil
        recalculate()
    }

    /// Hauptdatum nach der Regel. Bleibt der Tag gleich, bleibt auch die Bestätigung des Nutzers. Auch für Briefe aus früheren Fassungen,
    /// die noch ab dem Ankunftstag gerechnet sind.
    func recalculate() {
        guard !deadlineManual, let analysis else { return }
        let plan = rule(for: analysis.deadline, in: analysis)
        guard plan.asksForReceipt else { return }
        if let old = deadline, let new = plan.date, Calendar.current.isDate(old, inSameDayAs: new), plan.isEstimated { return }
        deadline = plan.date
        deadlineConfirmed = !plan.isEstimated
    }

    /// Was oben auf der Seite steht: ein Tag, „unklar“ (Brief nennt eine Frist, die App kann sie nicht rechnen) oder keine Frist.
    enum MainDeadline: Equatable {
        case dated(Date)
        case missingQuote
        case noPeriod
        /// Briefdatum nicht lesbar: erst nach dem Tag fragen.
        case needsDay
        case none
    }

    var mainDeadline: MainDeadline {
        if let deadline { return .dated(deadline) }
        guard !deadlineManual, let analysis else { return .none }
        let plan = rule(for: analysis.deadline, in: analysis)
        if plan.missingQuote { return .missingQuote }
        if plan.needsDay { return .needsDay }
        return plan.noPeriod ? .noPeriod : .none
    }

    /// Die gezeigte Hauptfrist ist ab dem Briefdatum gerechnet, und dieser Tag ist vorbei.
    func isSafeDayOver(now: Date) -> Bool {
        guard !isClosed, let deadline, let main = dueDates.first else { return false }
        return main.date == deadline && main.isSafeDayOver(now: now)
    }

    /// Der Brief nennt wohl eine Frist, die App kann sie aber nicht rechnen.
    var isUnclear: Bool {
        switch mainDeadline {
        case .missingQuote, .noPeriod, .needsDay: return true
        case .dated, .none: return false
        }
    }

    /// Mehrere unabhängige Warnzeichen, und der Nutzer hat nicht „Stimmt“ getippt.
    var isSuspicious: Bool { analysis.map { ScamCheck.isSuspicious($0, country: rulesCountry, checked: checkedValues) } ?? false }
    /// Zu dieser Art Frist „erst prüfen“ statt der Forderung sagen.
    func hidesDemand(_ kind: String) -> Bool {
        analysis.map { ScamCheck.hidesDemand(kind, in: $0, country: rulesCountry, checked: checkedValues) } ?? false
    }
    /// Der Betreff könnte selbst die Zahlungsaufforderung sein. Ein Bescheid mit Rechtsmittel und eine Kündigung behalten ihren Namen.
    var hidesTitle: Bool { analysis.map { hidesDemand($0.deadline.kind) } ?? false && !isTermination }
    /// Was der Brief sagt, nur als seine Behauptung zeigen.
    var isDoubtful: Bool { isSuspicious || hidesTitle }
    /// Der Nutzer hat den Brief geprüft: „Stimmt, der Brief ist echt.“
    func clearSuspicion() { checkedValues.insert(ScamCheck.clearedKey) }
    /// Doch nicht sicher: Die Warnung kommt zurück.
    func restoreSuspicion() { checkedValues.remove(ScamCheck.clearedKey) }
    /// Mindestens ein Warnzeichen: Vorlesen und Mitteilung nennen es zuerst.
    var hasWarning: Bool { analysis.map { !ScamCheck.warnings(for: $0, country: rulesCountry, checked: checkedValues).isEmpty } ?? false }
    var isTermination: Bool { analysis.map(Termination.applies) ?? false }
    /// Vielleicht eine Kündigung: Die App fragt, statt zu schweigen oder zu behaupten.
    var asksTermination: Bool { analysis.map { Termination.asks($0) != nil } ?? false }
    /// „Kündigung? Bitte prüfen“ steht in der Liste, bis der Nutzer geantwortet hat. Wirkt der Brief verdächtig, geht die Warnung vor.
    var wantsTerminationCheck: Bool {
        guard !isClosed, let analysis, analysis.toldTermination == nil else { return false }
        switch Termination.offer(analysis) {
        case .question: return true
        // Ohne jedes Anzeichen steht die Frage nur im Brief: Wer sie überall wegtippt, tippt sie auch beim echten weg.
        case .notice, .link, nil: return false
        }
    }
    /// Kein Tag, aber trotzdem ansehen: unklare Frist oder (vielleicht) Kündigung.
    var needsLook: Bool { isUnclear || (deadline == nil && (isTermination || wantsTerminationCheck)) }
    /// Warum hier kein Tag steht.
    var noDayText: String {
        switch mainDeadline {
        case .missingQuote: return T("deadline.notFound.body")
        case .noPeriod: return T("deadline.noPeriod.body")
        case .needsDay: return Self.needsDayText(analysis.map { rule(for: $0.deadline, in: $0) })
        case .none, .dated: return T("deadline.none.body")
        }
    }

    static func needsDayText(_ plan: DeadlineRules.Plan?) -> String {
        plan?.asksForReceipt == true ? T("deadline.needsDay.arrival") : T("deadline.needsDay.letter")
    }

    /// Was statt eines Tages in Start und Liste steht.
    var noDayShort: String {
        if let kind = analysis.flatMap(Termination.kind) { return kind == .home ? T("termination.home.short") : T("termination.short") }
        if wantsTerminationCheck, asksTermination || !isUnclear { return T("termination.ask.short") }
        return isUnclear ? T("deadline.unclear.short") : T("deadline.none.short")
    }

    /// Frist ist nur vorgeschlagen (Ankunftstag nicht bestätigt): überall „geschätzt“ und neutral zeigen.
    var deadlineIsOpen: Bool { deadline != nil && !deadlineConfirmed }

    var urgency: Urgency { isTermination ? .high : analysis?.urgencyLevel ?? .medium }

    /// Titel für Listen, Mitteilungen und Kalender, z. B. "Steuerbescheid 2025". Bei Warnzeichen neutral:
    /// Der Betreff könnte selbst die Zahlungsaufforderung sein.
    var title: String {
        if hidesTitle || namesLink { return T("title.check") }
        return subject.isEmpty ? sender : subject
    }

    /// Der Betreff verlangt den Link oder Code: nie als Überschrift wiederholen.
    private var namesLink: Bool { LinkTask.isNamedInSubject(subject) }
    /// Brief vom Amt mit Link oder Code: überall „Seite selbst öffnen, nicht über den Code“.
    var opensYourself: Bool { analysis.map(LinkTask.isOfficial) ?? false }
    /// Statt der Forderung bei Warnzeichen.
    var checkText: String { T(opensYourself ? "action.check.link" : "action.check") }

    /// Name des Briefs in der Mitteilung: bei Warnzeichen der Absender statt des Betreffs.
    var reminderTitle: String {
        guard hidesTitle || namesLink else { return title }
        return sender.isEmpty ? T("notify.letter") : T("notify.letter.sender", sender)
    }
}

import Foundation
import PhotoCore

/// Die Ansage eines Briefs: bis wann, was, von wem. Dieselben Worte auf Start, in der Liste und im Brief.
struct Headline: Equatable {
    /// „Am Freitag“, „Bis 24. Dezember“. `nil` = kein Tag, dann auch kein Marker.
    var when: String?
    /// „um 10:30 Uhr“
    var time: String?
    /// „zum Termin gehen.“, „412 € zahlen.“
    var what: String
    /// „Jobcenter Musterstadt, noch 4 Tage“
    var note: String

    init(_ item: LetterCase, now: Date, short: Bool = false) {
        guard let due = item.nextDue(now: now) else {
            if let lead = item.unclearLead(now: now), let analysis = item.analysis {
                // Eine Zahlung ohne lesbaren Tag geht vor ein verstrichenes Rechtsmittel.
                what = Self.sentence((item.hidesDemand(lead.kind) ? item.checkText : Letters.actionText(lead, in: analysis)).sentenceStart)
                note = item.sender.isEmpty ? T("deadline.unclear.short").sentenceStart : "\(item.sender), \(T("deadline.unclear.short"))"
                return
            }
            // Amt mit Link oder Code: nie „QR-Code scannen“, sondern der sichere Weg. Eine Kündigung behält ihren Namen.
            let text = !item.opensYourself || item.isTermination ? item.title : item.hidesTitle ? item.checkText : T("action.openYourself")
            what = Self.sentence(text.sentenceStart)
            note = item.sender.isEmpty ? item.noDayShort.sentenceStart : "\(item.sender), \(item.noDayShort)"
            return
        }
        when = Self.when(due, now: now, short: short)
        time = due.time.map { T("home.at", $0.text) }
        what = Self.sentence(Self.what(due, item))
        let days = Letters.daysLeft(until: due.date, now: now)
        let left = Letters.countdownText(days, isAppointment: due.isAppointment, isSafe: due.isSafe && !due.isOpen)
        let status = due.isOpen ? T("deadline.estimated.short", left) : due.isOwnWord ? T("own.short", left) : left
        note = item.sender.isEmpty ? status.sentenceStart : "\(item.sender), \(status)"
    }

    /// Was zu tun ist. Bei Warnzeichen steht hier nie „zahlen“, sondern „erst prüfen“; ein Rechtsmittel bleibt genannt.
    private static func what(_ due: DueDate, _ item: LetterCase) -> String {
        guard let analysis = item.analysis else { return item.title }
        if item.hidesDemand(due.kind) { return item.checkText }
        // Die Handlung gehört zu genau der Frist, die gezeigt wird.
        let deadline = analysis.allDeadlines.indices.contains(due.index) ? analysis.allDeadlines[due.index] : analysis.deadline
        return Letters.actionText(deadline, in: analysis)
    }

    static func sentence(_ text: String) -> String {
        guard let last = text.last, !".!?…".contains(last) else { return text }
        return text + "."
    }

    /// Termine in den nächsten sechs Tagen heißen nach dem Wochentag, alles andere nach dem Datum.
    static func when(_ due: DueDate, now: Date, short: Bool = false, calendar: Calendar = TextLanguage.calendar) -> String {
        let days = Letters.daysLeft(until: due.date, now: now, calendar: calendar)
        let day = short ? due.date.dayMonthShort : due.date.dayMonth
        guard due.isAppointment else { return T("hero.by", day) }
        switch days {
        case 0, 1: return Letters.countdownText(days, isAppointment: true).sentenceStart
        case 2...6:
            // Je Tag ein fester Text: „W poniedziałek“, aber „We wtorek“; „Na segunda-feira“, aber „No sábado“.
            let weekday: Int = calendar.component(.weekday, from: due.date)
            return T("hero.weekday.\(weekday)")
        default: return T("hero.on", day)
        }
    }

    /// Kurzform für die Liste: „bis 24. Dez.“, „am 4. Dez.“
    static func tag(_ due: DueDate) -> String {
        T(due.isAppointment ? "list.on" : "list.by", due.date.dayMonthShort)
    }
}

/// Der eine Hauptknopf im Brief. Er bietet nur an, was zu diesem Brief passt und was die App wirklich kann.
enum NextMove: Equatable {
    case remindPayment, remindAppointment, remindDeadline
    /// Betrag, Kontonummer und Verwendungszweck zeigen. Zahlen kann Briefklar nicht.
    case paymentData
    case calendar
    case reply
    case addDeadline
    /// Der sichere Tag ist vorbei: Es zählt, wann der Brief ankam.
    case askArrival
    /// Briefdatum nicht lesbar: zuerst danach fragen, dann gilt wieder das sichere Datum. Der Ankunftstag ist nur der zweite Weg.
    case askLetterDate
    case finish

    /// - Parameters:
    ///   - kind: Art der wichtigsten Frist.
    ///   - asksReminder: Der Nutzer wurde noch nicht nach Mitteilungen gefragt und eine Erinnerung ist noch möglich.
    static func pick(kind: String, hasDate: Bool, isUnclear: Bool, asksReminder: Bool, needsReply: Bool, hasPaymentData: Bool,
                     isSuspicious: Bool, needsLetterDate: Bool = false) -> NextMove {
        // Wirkt der Brief verdächtig, lenkt kein Knopf zum Zahlen oder Antworten.
        if isSuspicious { return .finish }
        if isUnclear { return needsLetterDate ? .askLetterDate : .addDeadline }
        if hasDate, asksReminder {
            switch kind {
            case "pay": return .remindPayment
            case "appear": return .remindAppointment
            default: return .remindDeadline
            }
        }
        switch kind {
        case "pay": return hasPaymentData ? .paymentData : .finish
        case "appear": return hasDate ? .calendar : .finish
        case "respond", "submit_documents": return .reply
        // Ein Einspruch ist freiwillig: kein Drängen über den Hauptknopf.
        case "objection": return .finish
        default: return needsReply ? .reply : .finish
        }
    }

    /// Gilt immer für dieselbe Frist wie Start und Liste (`LetterCase.leadIndex`).
    static func pick(for item: LetterCase, _ analysis: LetterAnalysis, asksReminder: Bool, now: Date = .now) -> NextMove {
        let due = item.nextDue(now: now), index = item.leadIndex(now: now)
        let lead = analysis.allDeadlines.indices.contains(index) ? analysis.allDeadlines[index] : analysis.deadline
        let hides = item.hidesDemand(lead.kind)
        let needsLetterDate = due == nil && !(item.deadlineManual && index == 0) && item.rule(for: lead, in: analysis).needsDay
        // Auch bei Warnzeichen zuerst das Briefdatum: Sonst bleibt die Frist unbekannt.
        if needsLetterDate { return .askLetterDate }
        // Der sichere Tag ist vorbei und nichts Kommendes steht an: Der Weg zur Klärung ist der Ankunftstag.
        if item.receivedAt == nil, !item.isClosed, let due, due.isSafeDayOver(now: now), !hides { return .askArrival }
        return pick(kind: lead.kind, hasDate: due != nil, isUnclear: due == nil && (item.isUnclear || item.unclearLead(now: now) != nil), asksReminder: asksReminder,
             needsReply: ReplyTemplates.aiReply(for: analysis, country: item.rulesCountry) != nil, hasPaymentData: !analysis.amounts.isEmpty || !analysis.references.isEmpty,
             isSuspicious: hides)
    }

    /// Beschriftung; bei `finish` entscheidet die Seite („Fertig“ oder „Brief ist erledigt“).
    var title: String {
        switch self {
        case .remindPayment: return T("move.remind.pay")
        case .remindAppointment: return T("move.remind.appear")
        case .remindDeadline: return T("remind.ask")
        case .paymentData: return T("move.payment")
        case .calendar: return T("move.calendar")
        case .reply: return T("move.reply")
        case .addDeadline: return T("deadline.add")
        case .askArrival: return T("move.arrival")
        case .askLetterDate: return T("letterdate.move")
        case .finish: return T("result.done")
        }
    }
}

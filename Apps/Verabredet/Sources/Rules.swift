import Foundation

/// Wochen-Kontingent (SOLL.md 3.2 und 11): gratis 1 offener Plan + 2 Bewerbungen je Woche, Plus 3 + 5.
/// Foto-Rat gratis 1× im Monat, mit Plus immer. Reine Funktionen, ohne Seiteneffekte (getestet).
enum Quota {
    static let freePlans = 1
    static let plusPlans = 3
    static let freeApplications = 2
    static let plusApplications = 5
    static let freeAdvicePerMonth = 1

    /// Woche beginnt am Montag (wie im Programmheft).
    static var calendar: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.firstWeekday = 2
        cal.minimumDaysInFirstWeek = 4
        cal.timeZone = .current
        return cal
    }

    static func maxPlans(plus: Bool) -> Int { plus ? plusPlans : freePlans }
    static func maxApplications(plus: Bool) -> Int { plus ? plusApplications : freeApplications }

    /// Montag 0:00 bis nächster Montag 0:00.
    static func week(containing date: Date, calendar: Calendar = Quota.calendar) -> DateInterval {
        if let interval = calendar.dateInterval(of: .weekOfYear, for: date) { return interval }
        let start = calendar.startOfDay(for: date)
        return DateInterval(start: start, duration: 7 * 86_400)
    }

    static func sentThisWeek(_ sent: [Date], now: Date, calendar: Calendar = Quota.calendar) -> Int {
        let w = week(containing: now, calendar: calendar)
        return sent.filter { $0 >= w.start && $0 < w.end }.count
    }

    static func applicationsLeft(sent: [Date], now: Date, plus: Bool, calendar: Calendar = Quota.calendar) -> Int {
        max(0, maxApplications(plus: plus) - sentThisWeek(sent, now: now, calendar: calendar))
    }

    static func plansLeft(openPlans: Int, plus: Bool) -> Int {
        max(0, maxPlans(plus: plus) - openPlans)
    }

    /// `nil` = unbegrenzt (Plus).
    static func adviceLeft(used: [Date], now: Date, plus: Bool, calendar: Calendar = Quota.calendar) -> Int? {
        guard !plus else { return nil }
        guard let month = calendar.dateInterval(of: .month, for: now) else { return freeAdvicePerMonth }
        let n = used.filter { $0 >= month.start && $0 < month.end }.count
        return max(0, freeAdvicePerMonth - n)
    }
}

/// Gespräch nur bei angenommenem Treffen; es schließt 48 Std. nach dem Termin, außer beide verlängern (+48 Std.).
enum ChatRule {
    static let window: TimeInterval = 48 * 3_600
    static let extensionLength: TimeInterval = 48 * 3_600

    static func closesAt(_ m: Meeting) -> Date {
        let extra = (m.extensionByMe && m.extensionByPartner) ? extensionLength : 0
        return m.start.addingTimeInterval(window + extra)
    }

    static func isOpen(_ m: Meeting, now: Date) -> Bool {
        m.status == .agreed && now < closesAt(m)
    }

    /// Eine Bewerbung allein öffnet nie ein Gespräch: erst ein zugesagtes Treffen.
    static func isOpen(application: PlanApplication, meeting: Meeting?, now: Date) -> Bool {
        guard application.status == .accepted, let meeting else { return false }
        return isOpen(meeting, now: now)
    }

    static func canExtend(_ m: Meeting, now: Date) -> Bool {
        isOpen(m, now: now) && !(m.extensionByMe && m.extensionByPartner) && !m.extensionByMe
    }
}

/// Altersgrenze 18+ (SOLL.md P9). Der Kern prüft beim Start das Geburtsjahr, der Steckbrief das genaue Geburtsdatum.
enum AgeRule {
    static let minimum = 18

    static func age(birthDate: Date, now: Date, calendar: Calendar = .current) -> Int {
        calendar.dateComponents([.year], from: birthDate, to: now).year ?? 0
    }

    static func isAdult(birthDate: Date, now: Date, calendar: Calendar = .current) -> Bool {
        age(birthDate: birthDate, now: now, calendar: calendar) >= minimum
    }

    /// Startwert der Auswahl nach dem Tipp auf „Geburtsdatum wählen“: Mitte des im Fragebogen genannten Jahres.
    static func suggestedBirthDate(year: Int?, now: Date, calendar: Calendar = .current) -> Date {
        let latest = latestBirthDate(now: now, calendar: calendar)
        guard let year, let middle = calendar.date(from: DateComponents(year: year, month: 7, day: 1)) else { return latest }
        return min(middle, latest)
    }

    /// Spätestes erlaubtes Geburtsdatum (für die Auswahl im Steckbrief).
    static func latestBirthDate(now: Date, calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .year, value: -minimum, to: now) ?? now
    }
}

/// Bewerbung mit genau einem Satz, höchstens 200 Zeichen (SOLL.md P3).
enum ApplicationText {
    static let limit = 200

    /// Zeilenumbrüche werden zu Leerzeichen, Ränder abgeschnitten.
    static func clean(_ text: String) -> String {
        text.replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "\r", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func isValid(_ text: String) -> Bool {
        let c = clean(text)
        return !c.isEmpty && c.count <= limit && !isOnlyStarter(c)
    }

    /// Angebotene Satzanfänge. Ein Anfang allein ist noch kein Satz.
    static let starterKeys = ["apply.start1", "apply.start2", "apply.start3"]

    static func isOnlyStarter(_ text: String) -> Bool {
        starterKeys.contains { clean(T($0)) == clean(text) }
    }

    /// Beim Tippen: mehr als 200 Zeichen werden abgeschnitten, kein zweiter Absatz.
    static func limited(_ text: String) -> String {
        String(text.replacingOccurrences(of: "\n", with: " ").prefix(limit))
    }
}

/// Einfacher Textfilter (Apple 1.2), läuft nur auf dem iPhone: keine Kontaktdaten in Plänen, Bewerbungen und Steckbrief,
/// keine groben Beleidigungen. Bewusst eng, damit Alltagssätze (Uhrzeit, Datum, Hausnummer) nie hängen bleiben.
enum TextGuard {
    enum Problem: String {
        case contact, offensive
        var messageKey: String { "guard.\(rawValue)" }
    }

    /// - Parameter allowsContact: `true` im Gespräch zu einem zugesagten Treffen.
    static func problem(in text: String, allowsContact: Bool = false) -> Problem? {
        if !allowsContact, hasContact(text) { return .contact }
        return isOffensive(text) ? .offensive : nil
    }

    static func hasContact(_ text: String) -> Bool {
        if matches(#"(?i)https?://|\bwww\.|[^\s@]+@[^\s@]+\.[a-z]{2,}"#, text) { return true }
        // Datumsangaben zuerst entfernen („24.12.2026“), dann erst nach Rufnummern suchen (ab 9 Ziffern).
        let rest = text.replacingOccurrences(of: #"(?<![\d./])\d{1,2}[./]\s?\d{1,2}[./]\s?(\d{2,4})?(?![./]?\d)"#, with: " | ", options: .regularExpression)
        guard let regex = try? NSRegularExpression(pattern: #"\+?\d[\d \-/().]{6,}\d"#) else { return false }
        let ns = rest as NSString
        return regex.matches(in: rest, range: NSRange(location: 0, length: ns.length)).contains { match in
            ns.substring(with: match.range).filter(\.isNumber).count >= 9
        }
    }

    private static func matches(_ pattern: String, _ text: String) -> Bool {
        text.range(of: pattern, options: .regularExpression) != nil
    }

    /// Ganze Wörter, ohne Akzente und Großschreibung verglichen.
    static func isOffensive(_ text: String) -> Bool {
        let plain = text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en"))
        return plain.split { !$0.isLetter }.contains { blocked.contains(String($0)) }
    }

    private static let blocked: Set<String> = [
        "hure", "schlampe", "fotze", "wichser", "hurensohn", "arschloch", "nutte", "missgeburt",
        "whore", "slut", "cunt", "bitch", "asshole", "faggot", "nigger",
        "salope", "connard", "connasse", "encule",
        "puta", "gilipollas", "puttana", "stronzo", "stronza", "vadia",
        "kankerhoer", "klootzak", "kurwa", "dziwka", "suka"
    ]
}

/// Satzbaukasten „Vorschlagen“: feste Vorlage je Sprache mit vier Platzhaltern (Prüfer-Vorschlag, damit die Satzstellung
/// in 8 Sprachen stimmt). Teile werden markiert, damit die Ansicht Was/Wann/Stadtteil hervorheben kann.
enum ProposalSentence {
    enum Part: Int { case what = 1, day, time, district }

    struct Segment: Equatable {
        let text: String
        let part: Part?
    }

    /// Zerlegt `template` (z. B. „Mein Plan: %1$@ – am %2$@ um %3$@ in %4$@. Wer kommt mit?“) in Abschnitte.
    static func segments(template: String, what: String, day: String, time: String, district: String) -> [Segment] {
        let values: [Part: String] = [.what: what, .day: day, .time: time, .district: district]
        var out: [Segment] = []
        var rest = Substring(template)
        while let range = rest.range(of: "%") {
            let before = String(rest[rest.startIndex..<range.lowerBound])
            if !before.isEmpty { out.append(Segment(text: before, part: nil)) }
            let after = rest[range.upperBound...]
            // Erwartet „n$@“ mit n = 1…4.
            if after.count >= 3, let n = Int(String(after.prefix(1))), let part = Part(rawValue: n),
               after.dropFirst().hasPrefix("$@") {
                out.append(Segment(text: values[part] ?? "", part: part))
                rest = after.dropFirst(3)
            } else {
                out.append(Segment(text: "%", part: nil))
                rest = after
            }
        }
        if !rest.isEmpty { out.append(Segment(text: String(rest), part: nil)) }
        return out
    }

    static func plain(template: String, what: String, day: String, time: String, district: String) -> String {
        segments(template: template, what: what, day: day, time: time, district: district).map(\.text).joined()
    }
}

/// Treffen-Begleiter (SOLL.md V3): Rückmelde-Erinnerung 2 Std. nach Beginn, nur auf dem iPhone.
enum CheckIn {
    static let after: TimeInterval = 2 * 3_600
    static let prefix = "verabredet.checkin."

    static func date(for meeting: Meeting) -> Date { meeting.start.addingTimeInterval(after) }
    static func id(for meeting: Meeting) -> String { prefix + meeting.id.uuidString }

    /// Nur für künftige, nicht abgesagte Treffen.
    static func shouldSchedule(_ meeting: Meeting, now: Date) -> Bool {
        meeting.status == .agreed && date(for: meeting) > now
    }
}

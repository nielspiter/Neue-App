import Foundation
import PhotoCore

/// Wochen-Kontingent (SOLL.md 3.2 und 11): gratis 1 offener Plan + 2 Anfragen je Woche, Plus 3 + 5.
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

    static func closesAt(_ m: Meeting) -> Date { m.start.addingTimeInterval(length(m)) }

    private static func length(_ m: Meeting) -> TimeInterval {
        window + ((m.extensionByMe && m.extensionByPartner) ? extensionLength : 0)
    }

    /// Stunden nach Beginn, bis das Gespräch schließt (48, verlängert 96): dieselbe Zahl steht in den Texten.
    static func hours(_ m: Meeting) -> Int { Int(length(m) / 3_600) }

    static func isOpen(_ m: Meeting, now: Date) -> Bool {
        m.status == .agreed && now < closesAt(m)
    }

    /// Eine Anfrage allein öffnet nie ein Gespräch: erst ein zugesagtes Treffen.
    static func isOpen(application: PlanApplication, meeting: Meeting?, now: Date) -> Bool {
        guard application.status == .accepted, let meeting else { return false }
        return isOpen(meeting, now: now)
    }

    static func canExtend(_ m: Meeting, now: Date) -> Bool {
        isOpen(m, now: now) && !(m.extensionByMe && m.extensionByPartner) && !m.extensionByMe
    }
}

/// Altersgrenze 18+ (SOLL.md P9). Der Kern prüft beim Start das Geburtsjahr. Reicht das
/// nicht sicher, fragt die App sofort nach dem genauen Datum (`door`), spätestens im Steckbrief vor Plan, Anfrage und Foto-Prüfung.
enum AgeRule {
    static let minimum = 18

    static func age(birthDate: Date, now: Date, calendar: Calendar = TextLanguage.calendar) -> Int {
        // Tag für Tag verglichen, nie nur nach dem Jahr. Wer am 29. Februar geboren ist, wird in Jahren ohne diesen Tag am 1. März
        // älter: `dateComponents([.year], from:to:)` zählt dort schon am 28. Februar ein Jahr dazu.
        let birth = calendar.dateComponents([.year, .month, .day], from: birthDate)
        let today = calendar.dateComponents([.year, .month, .day], from: now)
        guard let bornIn = birth.year, let year = today.year else { return 0 }
        let hadBirthday = (today.month ?? 0, today.day ?? 0) >= (birth.month ?? 0, birth.day ?? 0)
        return year - bornIn - (hadBirthday ? 0 : 1)
    }

    /// Ein Geburtstag ist ein Tag, kein Zeitpunkt. Gespeichert wird 12 Uhr mittags: So bleibt es derselbe Tag, wenn das iPhone
    /// später in einer anderen Zeitzone ist.
    static func fixedDay(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.date(bySettingHour: 12, minute: 0, second: 0, of: date) ?? date
    }

    /// Was vor der App steht. Das Jahr aus dem Fragebogen reicht nur, wenn jemand damit sicher 18 ist. Im Jahr des 18. Geburtstags
    /// zählt allein das genaue Datum.
    enum Door: Equatable {
        case open
        /// Erst nach dem genauen Geburtsdatum fragen.
        case askDate
        /// Noch keine 18: zu bis zum Geburtstag.
        case locked
    }

    static func door(toldYear: Int?, birthDate: Date?, now: Date, calendar: Calendar = TextLanguage.calendar) -> Door {
        if let birthDate { return isAdult(birthDate: birthDate, now: now, calendar: calendar) ? .open : .locked }
        guard let toldYear else { return .open }
        return toldYear >= calendar.component(.year, from: now) - minimum ? .askDate : .open
    }

    static func isAdult(birthDate: Date, now: Date, calendar: Calendar = TextLanguage.calendar) -> Bool {
        age(birthDate: birthDate, now: now, calendar: calendar) >= minimum
    }

    /// Startwert der Auswahl nach dem Tipp auf „Geburtsdatum wählen“: Mitte des im Fragebogen genannten Jahres. Im Jahr, in
    /// dem man gerade erst 18 wird, dessen letzter Tag: Die App schlägt dort nie von sich aus ein erwachsenes Datum vor.
    /// Ohne genanntes Jahr ein Jahr weit weg von der Grenze. Ein Startwert allein gilt nie (`check`, `untouched`).
    static func suggestedBirthDate(year: Int?, now: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        let border = calendar.component(.year, from: now) - minimum
        let year = year ?? border - 17
        let day = year == border ? DateComponents(year: year, month: 12, day: 31) : DateComponents(year: year, month: 7, day: 1)
        return min(calendar.date(from: day) ?? now, now)
    }

    enum BirthCheck: Equatable {
        case ok
        /// Unter 18: wird nicht gesichert.
        case minor
        /// Der Startwert steht noch unverändert da: nachfragen.
        case confirmDate
        /// Weicht vom Jahr aus dem Fragebogen ab: nachfragen.
        case confirmYear(told: Int, now: Int)
    }

    /// Prüfung beim Sichern des Steckbriefs.
    /// - Parameters:
    ///   - untouched: Das Datum ist noch der Startwert der App.
    ///   - toldYear: Geburtsjahr aus dem Fragebogen.
    static func check(birthDate: Date, untouched: Bool, toldYear: Int?, now: Date, calendar: Calendar = TextLanguage.calendar) -> BirthCheck {
        guard isAdult(birthDate: birthDate, now: now, calendar: calendar) else { return .minor }
        let year = calendar.component(.year, from: birthDate)
        if let toldYear, toldYear != year { return .confirmYear(told: toldYear, now: year) }
        return untouched ? .confirmDate : .ok
    }
}

/// Anfrage mit genau einem Satz, höchstens 200 Zeichen (SOLL.md P3).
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
    /// Diese zwei stehen über dem leeren Feld; bei sehr großer Schrift alle, dort rollt die Seite.
    static let shortStarterKeys = Array(starterKeys.suffix(2))

    static func isOnlyStarter(_ text: String) -> Bool {
        starterKeys.contains { clean(T($0)) == clean(text) }
    }

    /// Beim Tippen: mehr als 200 Zeichen werden abgeschnitten, kein zweiter Absatz.
    static func limited(_ text: String) -> String {
        String(text.replacingOccurrences(of: "\n", with: " ").prefix(limit))
    }
}

/// Einfacher Textfilter (Apple 1.2), läuft nur auf dem iPhone: keine Kontaktdaten in Plänen, Anfragen und Steckbrief,
/// keine groben Beleidigungen. Bewusst eng, damit Alltagssätze (Uhrzeit, Datum, Hausnummer) nie hängen bleiben.
enum TextGuard {
    enum Problem: String {
        case contact, address, offensive
        var messageKey: String { "guard.\(rawValue)" }
    }

    /// - Parameter allowsContact: `true` im Gespräch zu einem zugesagten Treffen.
    static func problem(in text: String, allowsContact: Bool = false) -> Problem? {
        if !allowsContact, hasContact(text) { return .contact }
        if !allowsContact, hasStreetAddress(text) { return .address }
        return isOffensive(text) ? .offensive : nil
    }

    /// Internetadressen ohne „www“ („planduo.com“), Kurz-Adressen („t.me/mara“), Benutzernamen („@mara_k“, „Insta: mara_k“).
    /// Endungen, die auch Wörter sind („es“, „it“, „de“ …), zählen nur kleingeschrieben und nach mindestens zwei Zeichen, damit
    /// „Kaffee.Es wird schön“ und „p.es.“ nicht hängen bleiben.
    private static let addressPatterns = [
        #"(?i)https?://|\bwww\.|[^\s@]+@[^\s@]+\.[a-z]{2,}"#,
        #"(?i)(?<![\p{L}\d])[\p{L}\d-]+\.(com|net|org|info|app|dev|online|shop|site|link|page|club|social|xyz|biz|eu)(?![\p{L}\d])"#,
        #"(?<![\p{L}\d])[\p{L}\d-]{2,}\.(de|at|ch|fr|es|it|pt|nl|pl|be|uk|me|io|co|tv|gg)(?![\p{L}\d])"#,
        #"(?i)(?<![\p{L}\d])\p{L}[\p{L}\d-]*\.[a-z]{2,}/\w"#,
        #"(?<![\p{L}\d.])@[\p{L}\d_.]{2,}"#,
        #"(?i)(?<![\p{L}\d])(insta|instagram|ig|telegram|tg|snapchat|whatsapp|tiktok|facebook|fb|threads|discord)\s*:\s*\S"#
    ]

    static func hasContact(_ text: String) -> Bool {
        if addressPatterns.contains(where: { matches($0, text) }) { return true }
        // Datumsangaben zuerst entfernen („24.12.2026“), dann erst nach Rufnummern suchen (ab 9 Ziffern).
        let rest = text.replacingOccurrences(of: #"(?<![\d./])\d{1,2}[./]\s?\d{1,2}[./]\s?(\d{2,4})?(?![./]?\d)"#, with: " | ", options: .regularExpression)
            // Auch „09.30 - 11.00“ ist keine Rufnummer.
            .replacingOccurrences(of: #"(?<![\d./+(-])(?<![\d./+(-] )(?:[01]?\d|2[0-3])\.[0-5]\d\s?-\s?(?:[01]?\d|2[0-3])\.[0-5]\d(?!\s?[\d./(-]\s?\d|\d)"#, with: " | ", options: .regularExpression)
        guard let regex = try? NSRegularExpression(pattern: #"\+?\d[\d \-/().]{6,}\d"#) else { return false }
        let ns = rest as NSString
        return regex.matches(in: rest, range: NSRange(location: 0, length: ns.length)).contains { match in
            let number = ns.substring(with: match.range)
            let digits = number.filter(\.isNumber).count
            // Mit Vorwahl („01 234567“, „+43 1 …“) reichen sieben Ziffern.
            return digits >= 9 || (digits >= 7 && (number.hasPrefix("0") || number.hasPrefix("+")))
        }
    }

    /// Keine Hausnummer, sondern Uhrzeit, Datum, Strecke oder Anzahl: „Rathausplatz 18 Uhr“, „Donauufer 5 km“.
    private static let noHouseNumber = #"(?![\d:]|[.,/]\d|\s*(?i:uhr|h|km|m|min\p{L}*|std|stunden?|euro|eur|€|%|personen|leute|personas|persone|pessoas|personnes|people|minut\p{L}*|godz\p{L}*)(?!\p{L}))"#

    /// Straße mit Hausnummer („Neubaugasse 12“, „12 rue Mouffetard“, „ul. Długa 5“) und Postleitzahl mit Stadt. Ein Ort ohne Nummer
    /// („Café am Karlsplatz“) ist erlaubt. Bewusst eng: Nicht jede Adresse wird erkannt, deshalb verspricht die App das auch nicht.
    private static let streetPatterns: [String] = [
        #"(?i:(?<![\p{L}])[\p{L}-]{2,}(?:straße|strasse|str\.|gasse|allee|weg|gürtel|ufer|damm|kai|straat|laan|gracht|kade|plein))\s*\d{1,4}"# + noHouseNumber,
        #"(?i:(?<![\p{L}])[\p{L}-]{2,}(?<!sitz)(?<!steh)(?<!park)(?<!stell)(?<!tennis)(?<!sport)(?<!spiel)platz)\s+\d{1,4}"# + noHouseNumber,
        #"\p{Lu}\p{L}+er\s+(?:Straße|Strasse|Str\.|Gasse|Allee|Platz|Weg|Ring|Ufer|Damm|Hauptstraße)\s+\d{1,4}"# + noHouseNumber,
        #"(?<!\p{L})(?i:rue|avenue|av\.|boulevard|bd|calle|c/|avenida|avda\.|plaza|paseo|via|viale|piazza|corso|rua|travessa|praça|ul\.|ulica|al\.|aleja|plac|pl\.)\s+(?:(?:de|du|des|del|della|dei|degli|di|da|do|dos|das|la|le|les|los|las|e|y)\s+|l['’])*\p{Lu}[\p{L}.'’-]*(?:\s+(?:de|du|des|del|della|dei|di|da|do|dos|das|la|le|e|y|\p{Lu}[\p{L}.'’-]*))*,?\s+(?:n[.º°]*\s*)?\d{1,4}"# + noHouseNumber,
        #"(?<![\d:.,/])\d{1,4}(?:\s?(?:bis|ter))?,?\s+(?i:rue|avenue|boulevard)\s+\p{L}"#,
        #"(?<![\d:.,/])\d{1,4}[a-z]?\s+(?:\p{Lu}[\p{L}'’]+\s+){1,3}(?:Street|St\.|Road|Rd\.?|Avenue|Ave\.?|Lane|Drive|Square)(?!\p{L})"#,
        #"(?<!\d)(?:1[0-2]\d0\s+(?i:wien|vienna|vienne|viena|wenen|wiedeń)|1\d{4}\s+(?i:berlin|berlino|berlim|berlín|berlijn))(?!\p{L})"#
    ]

    static func hasStreetAddress(_ text: String) -> Bool { streetPatterns.contains { matches($0, text) } }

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

/// Vorname im Steckbrief: Steht dahinter noch ein Wort, das kein üblicher zweiter Vorname ist, fragt die App vor dem Sichern nach.
/// Sicher erkennen lässt sich ein Nachname nicht („Müller“ allein, seltene Vornamen), deshalb entscheidet am Ende die Person.
enum NameGuard {
    static func mayHoldLastName(_ text: String) -> Bool {
        let words = text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en"))
            .split(whereSeparator: \.isWhitespace).map(String.init)
        return words.dropFirst().contains { word in
            // „Anna M.“ nennt keinen Nachnamen.
            if word.filter(\.isLetter).count <= 1 { return false }
            return !word.split(separator: "-").allSatisfy { secondNames.contains(String($0)) }
        }
    }

    /// Häufige zweite Vornamen der acht Sprachen, ohne Akzente.
    private static let secondNames: Set<String> = Set("""
    alex alexander alexandra alice amelie ana andre andrea andreas angel angela angelo anita anja ann anna anne antoine anton antonia
    antonio arthur astrid beatriz ben benjamin bernd birgit camille carla carlo carlos carmen carolina caroline catarina catherine
    cecile cecilia charlotte chiara christian christina christine christoph clara claire claude claudia cristina daniel daniela david
    diana dominik dorothea eduardo elena elisa elisabeth elise elizabeth ella emil emilia emily emma erik erika ernst esther eva eve
    felix fernando filipa filipe florian francesca francesco francisca francisco franz fred frederik friedrich gabriel gabriela
    georg gerd grace greta guillermo hannah hans heinrich helena helene henri henry hermann ignacio ines inga ingrid irene isabel
    isabella isabelle ivan jacques jakob james jan jane jean jeanne jesus joanna joao joaquim joel johann johanna johannes john jonas
    jorge jose josef josefa josefine joseph josephine juan julia julian juliane julie julius jurgen kai karin karl katarina katharina
    katarzyna kim klara klaus konrad krzysztof lara laura lea lena leo leon leonie leonor lilli lily lina lisa lou louis louisa louise
    luca lucas lucia lucie luis luisa luise luiz lukas luke luz madeleine magdalena maja malgorzata manuel manuela marc marcel marco
    margarete margarida margarita marguerite maria marianne marie marina mario marisa mark marlene marta martha martin martina mary
    mateusz matthias max maximilian mercedes mia michael michaela michel miguel mila monika moritz nadine nicolas nicole nina noah
    nora olga oliver olivia oskar otto pablo patricia paul paula pauline paulina paulo pedro peter petra philipp philippe pia pierre
    pilar piotr rafael raquel renate ricardo rita robert roberto rosa rosalie rose rosario ruth sabine samuel sandra sara sarah
    sebastian silvia simon simone sofia sofie sonja sophia sophie stefan stephan susanne sylvie teresa theo theres theresa therese
    theresia thomas tim tobias ulrich ulrike ursula uwe valentin valentina vera veronica veronika victor victoria viktor viktoria
    walter werner wilhelm william wolfgang yvonne zoe zofia
    """.split(whereSeparator: \.isWhitespace).map(String.init))
}

/// Satzbaukasten „Vorschlagen“: feste Vorlage je Sprache mit fünf Platzhaltern, damit die Satzstellung in 8 Sprachen stimmt.
/// Was zwischen zwei „|“ steht, ist gewählt und erscheint in der Akzentfarbe („am Sonntag um 14:00 …“).
enum ProposalSentence {
    enum Part: Int { case what = 1, day, time, district, duration }

    struct Segment: Equatable {
        let text: String
        let part: Part?
        var accent = false
    }

    /// Zerlegt `template` (z. B. „%1$@ – |am %2$@ um %3$@, %5$@, %4$@.| Wer kommt mit?“) in Abschnitte.
    static func segments(template: String, what: String, day: String, time: String, district: String, duration: String = "") -> [Segment] {
        let values: [Part: String] = [.what: what, .day: day, .time: time, .district: district, .duration: duration]
        var out: [Segment] = []
        var accent = false
        for (index, piece) in template.components(separatedBy: "|").enumerated() {
            if index > 0 { accent.toggle() }
            append(piece, values: values, accent: accent, to: &out)
        }
        return out
    }

    private static func append(_ template: String, values: [Part: String], accent: Bool, to out: inout [Segment]) {
        var rest = Substring(template)
        while let range = rest.range(of: "%") {
            let before = String(rest[rest.startIndex..<range.lowerBound])
            if !before.isEmpty { out.append(Segment(text: before, part: nil, accent: accent)) }
            let after = rest[range.upperBound...]
            // Erwartet „n$@“ mit n = 1…5.
            if after.count >= 3, let n = Int(String(after.prefix(1))), let part = Part(rawValue: n),
               after.dropFirst().hasPrefix("$@") {
                out.append(Segment(text: values[part] ?? "", part: part, accent: accent))
                rest = after.dropFirst(3)
            } else {
                out.append(Segment(text: "%", part: nil, accent: accent))
                rest = after
            }
        }
        if !rest.isEmpty { out.append(Segment(text: String(rest), part: nil, accent: accent)) }
    }

    static func plain(template: String, what: String, day: String, time: String, district: String, duration: String = "") -> String {
        segments(template: template, what: what, day: day, time: time, district: district, duration: duration).map(\.text).joined()
    }
}

/// Der Text eines Plans für die Ansichten: Was vor dem ersten Komma steht, ist der Titel („Lesung im Literaturhaus“), der Rest
/// eine graue Zeile darunter („danach ein Glas“).
enum PlanText {
    static func parts(_ what: String) -> (title: String, rest: String?) {
        guard let comma = what.firstIndex(of: ",") else { return (what, nil) }
        let title = what[..<comma].trimmingCharacters(in: .whitespaces)
        let rest = what[what.index(after: comma)...].trimmingCharacters(in: .whitespaces)
        guard !title.isEmpty else { return (what, nil) }
        return (title, rest.isEmpty ? nil : rest)
    }

    static func title(_ what: String) -> String { parts(what).title }

    /// Heute bis in sechs Tagen: Der Wochentag allein ist eindeutig.
    static func isThisWeek(_ date: Date, now: Date, calendar: Calendar) -> Bool {
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: date)).day ?? 0
        return (0...6).contains(days)
    }

    /// „Freitag“ in den nächsten sechs Tagen, danach „Fr., 5. Feb.“
    static func day(_ date: Date, now: Date, calendar: Calendar) -> String {
        let local = date.at(calendar)
        return isThisWeek(date, now: now, calendar: calendar) ? local.weekdayStart : local.shortDay
    }
}

extension PlanText {
    /// „Freitag, 18:00“, in der Zeitzone der Stadt.
    static func when(_ date: Date, now: Date, calendar: Calendar) -> String {
        day(date, now: now, calendar: calendar) + ", " + date.at(calendar).timeText
    }

    /// „Heute 11:00“ am Tag selbst, sonst „Samstag 11:00“, weiter weg oder vorbei „30. Jan. 11:00“: in einem Satz mit der Person.
    static func dayTime(_ date: Date, now: Date, calendar: Calendar) -> String {
        let local = date.at(calendar)
        let day: String
        if calendar.isDate(date, inSameDayAs: now) {
            let today = local.relativeDay(to: now)
            day = today.prefix(1).uppercased() + today.dropFirst()
        } else {
            day = isThisWeek(date, now: now, calendar: calendar) ? local.weekdayStart : local.dayMonth
        }
        return day + " " + local.timeText
    }

    static func when(_ plan: DatePlan, now: Date) -> String { when(plan.start, now: now, calendar: plan.calendar) }
}

/// Eine Woche der Tagesleiste (Montag bis Sonntag).
enum DayStrip {
    static func days(containing date: Date, calendar: Calendar) -> [Date] {
        let start = Quota.week(containing: date, calendar: calendar).start
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    /// Diese Woche, und die nächste, sobald dort ein Plan steht.
    static func weeks(now: Date, plans: [Date], calendar: Calendar) -> [[Date]] {
        let this = days(containing: now, calendar: calendar)
        let end = Quota.week(containing: now, calendar: calendar).end
        guard plans.contains(where: { $0 >= end }) else { return [this] }
        return [this, days(containing: end, calendar: calendar)]
    }

    /// Je Plan ein Kreis im Stand des Plans, bis zu drei. Ab dem vierten stehen zwei da und „+n“ für den Rest.
    static func shown(_ count: Int) -> (circles: Int, more: Int) { count <= 3 ? (max(0, count), 0) : (2, count - 2) }

    /// Neue Gestaltung: was an einem Tag unter dem Datum steht.
    struct Tally: Equatable {
        /// Pläne anderer mit freiem Platz: „2 frei“.
        var free = 0
        /// Je Stand ein Zeichen, dasselbe wie in der Zeile des Plans darunter.
        var marks: [PlanMark] = []
    }

    static func tally(_ plans: [(state: PlanState, mine: Bool)]) -> Tally {
        let free: Int = plans.filter { !$0.mine && $0.state == .free }.count
        let found: [PlanMark] = plans.compactMap { PlanMark.of($0.state, mine: $0.mine) }
        return Tally(free: free, marks: PlanMark.allCases.filter { found.contains($0) })
    }
}

/// Neue Gestaltung: Zeichen für einen Plan, der mich schon betrifft. Es steht in der Tagesleiste und mit Worten in der Zeile des Plans.
enum PlanMark: CaseIterable {
    /// Zugesagt: voller Punkt.
    case agreed
    /// Angefragt: Ring.
    case applied
    /// Mein eigener Plan ohne Zusage: kleine Person.
    case mine

    static func of(_ state: PlanState, mine: Bool) -> PlanMark? {
        if state == .agreed { return .agreed }
        if mine { return .mine }
        return state == .applied ? .applied : nil
    }
}

/// Einstieg vor den Fragen: eine Seite mit Name und Sinn der App. Einmal, danach nur nach „Begrüßung neu starten“ oder „Alle Daten löschen“.
enum Welcome {
    /// - Parameters:
    ///   - stage: Stand des Einstiegs im Kern (0 = Fragen).
    ///   - shotQuestion: Bildschirmfoto einer bestimmten Frage, dann ohne diese Seite.
    static func shows(stage: Int, seen: Bool, shotQuestion: Int = 0) -> Bool { stage == 0 && !seen && shotQuestion == 0 }

    /// Die Seite ist gelesen. Die Fragen beginnen immer bei der ersten, dem Geburtsjahr: Wer die App mitten im Fragebogen
    /// aktualisiert, dessen gemerkte Stelle stammt aus einer Fassung mit einer Seite mehr und könnte es überspringen.
    static func finish(_ defaults: UserDefaults = .standard) {
        defaults.removeObject(forKey: "core.onboarding.index")
        defaults.set(true, forKey: Prefs.welcomeKey)
    }

    static func again(_ defaults: UserDefaults = .standard) { defaults.removeObject(forKey: Prefs.welcomeKey) }
}

/// Die Woche endet am unteren Rand mit einer ganzen Zeile: Das Bild des nächsten Plans wird dafür etwas höher oder flacher.
enum PageFit {
    /// So viel darf das Bild flacher werden, damit eine fast ganz sichtbare Zeile noch passt.
    static let shrink: CGFloat = 24
    /// So viel darf es höchstens wachsen (das Bild ist von sich aus 168 hoch).
    static let grow: CGFloat = 80

    /// - Parameters:
    ///   - bottoms: Unterkanten der Pläne von oben nach unten, gemessen ohne diese Anpassung.
    ///   - viewport: sichtbare Höhe über der Leiste.
    static func stretch(bottoms: [CGFloat], viewport: CGFloat) -> CGFloat {
        guard viewport > 0, let next = bottoms.first(where: { $0 > viewport }),
              let whole = bottoms.last(where: { $0 <= viewport }) else { return 0 }
        let missing = next - viewport
        return missing <= shrink ? -missing : min(viewport - whole, grow)
    }

    /// Auf Sechstelpunkte gerundet: Bildpunkte liegen auf Halben oder Dritteln. So schwankt der Wert beim Messen nie.
    static func snapped(_ value: CGFloat) -> CGFloat { (value * 6).rounded() / 6 }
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

    /// Zeitpunkt der Erinnerung mit der Zeitzone der Stadt. Ohne sie meint das iPhone seine eigene Uhr: In Wien geplant, käme die
    /// Mitteilung in London eine Stunde zu spät.
    static func components(for meeting: Meeting, calendar: Calendar) -> DateComponents {
        var parts = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date(for: meeting))
        parts.calendar = calendar
        parts.timeZone = calendar.timeZone
        return parts
    }
}

/// Zwei zugesagte Treffen zur gleichen Zeit: Davor warnt die App, entscheiden darf man selbst.
enum Overlap {
    static func overlaps(_ a: DateInterval, _ b: DateInterval) -> Bool { a.start < b.end && b.start < a.end }
}

/// „Begrüßung neu starten“ zeigt die heutigen Werte, nicht die Antworten vom ersten Tag: Ändert man Stadt, „Wen“ oder
/// Geburtsdatum in der App, ziehen die gespeicherten Antworten des Fragebogens mit.
enum OnboardingSync {
    struct Values: Equatable {
        let city: String
        let seeking: String
        let birthYear: Int?
    }

    static func values(me: MyProfile, filter: PlanFilter, calendar: Calendar = TextLanguage.calendar) -> Values {
        Values(city: me.cityID, seeking: filter.seeking.rawValue,
               birthYear: me.birthDate.map { calendar.component(.year, from: $0) })
    }

    /// `nil` = nichts zu sichern: Der Fragebogen ist noch nicht fertig beantwortet (oder gerade gelöscht), oder alles stimmt schon.
    static func updated(_ answers: OnboardingAnswers, with values: Values) -> OnboardingAnswers? {
        // „Wen“ ist die letzte Frage.
        guard answers["seeking"] != nil else { return nil }
        var new = answers
        new["city"] = values.city
        // Frühere Fassungen fragten auch nach der Absicht. Sie steht jetzt nur im Steckbrief.
        new["intent"] = nil
        new["seeking"] = values.seeking
        if let year = values.birthYear { new["birthYear"] = String(year) }
        return new == answers ? nil : new
    }

    static func save(_ values: Values) {
        if let new = updated(OnboardingStore.load(), with: values) { OnboardingStore.save(new) }
    }
}

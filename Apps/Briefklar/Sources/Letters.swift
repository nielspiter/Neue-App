import Foundation
import PhotoCore

/// Rechenlogik rund um Briefe: Datum lesen, Fristen, Reihenfolge, Erinnerungen.
enum Letters {
    /// Liest "2026-12-14" als gregorianischen Tag in der Zeitzone des iPhones. Führt das iPhone einen anderen Kalender
    /// (z. B. Region Saudi-Arabien), läge die Frist sonst Jahrhunderte daneben.
    static func parseDay(_ text: String, device: Calendar = .current) -> Date? {
        let calendar = TextLanguage.calendar(device: device)
        let parts = text.trimmingCharacters(in: .whitespaces).split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3, (1900...2200).contains(parts[0]), (1...12).contains(parts[1]), (1...31).contains(parts[2]) else { return nil }
        var components = DateComponents()
        components.year = parts[0]
        components.month = parts[1]
        components.day = parts[2]
        components.hour = 12
        // „31. Februar“ gibt es nicht: kein stilles Weiterzählen auf den 3. März.
        guard let date = calendar.date(from: components) else { return nil }
        let found = calendar.dateComponents([.year, .month, .day], from: date)
        return found.year == parts[0] && found.month == parts[1] && found.day == parts[2] ? date : nil
    }

    static func dayString(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 2000, c.month ?? 1, c.day ?? 1)
    }

    /// Mittag dieses Tages: So bleibt der Tag auch nach einer Reise in eine andere Zeitzone meist derselbe.
    static func noon(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.date(bySettingHour: 12, minute: 0, second: 0, of: date) ?? date
    }

    /// Ganze Tage bis zur Frist (0 = heute, negativ = vorbei).
    static func daysLeft(until deadline: Date, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
        let from = calendar.startOfDay(for: now)
        let to = calendar.startOfDay(for: deadline)
        return calendar.dateComponents([.day], from: from, to: to).day ?? 0
    }

    /// Offene Briefe: zuerst die nächste Frist von heute an, dann verstrichene (die letzte zuerst), dann unklare Fristen, dann Rechtsmittel
    /// nach dem sicheren Tag, dann nach Dringlichkeit und Eingang. Ein endgültig verstrichenes Rechtsmittel steht am Schluss.
    static func sortedOpen(_ cases: [LetterCase], now: Date = .now) -> [LetterCase] {
        func group(_ item: LetterCase, _ due: DueDate?) -> Int {
            guard let due else { return item.needsLook || item.unclearLead(now: now) != nil ? 2 : 4 }
            if daysLeft(until: due.date, now: now) >= 0 { return 0 }
            guard due.kind == "objection" else { return 1 }
            return due.isPast(now: now) ? 5 : 3
        }
        let rows = cases.filter { !$0.isClosed }.map { item in
            let due = item.nextDue(now: now)
            return (item: item, due: due?.date, group: group(item, due))
        }
        return rows.sorted { a, b in
            if a.group != b.group { return a.group < b.group }
            if let x = a.due, let y = b.due, x != y { return a.group == 0 ? x < y : x > y }
            if a.item.urgency != b.item.urgency { return a.item.urgency > b.item.urgency }
            return a.item.createdAt > b.item.createdAt
        }.map { $0.item }
    }

    /// Kurzer Text zur Frist, z. B. "Noch 5 Tage" oder "Heute fällig".
    /// - Parameter isSafe: Der Tag ist ab dem Briefdatum gerechnet. Ist er vorbei, kann es noch rechtzeitig sein: nie „vorbei“ oder „zu spät“.
    static func countdownText(_ days: Int, isAppointment: Bool = false, isSafe: Bool = false) -> String {
        if isSafe, days < 0 { return T("safe.over.short") }
        if isSafe, days == 0 { return T("safe.today") }
        // Ein Termin ist nicht „fällig“.
        if isAppointment, days == 0 { return T("deadline.today.appear") }
        if isAppointment, days == 1 { return T("deadline.tomorrow.appear") }
        switch days {
        case ..<(-1): return T("deadline.overdue.days", -days)
        case -1: return T("deadline.overdue.one")
        case 0: return T("deadline.today")
        case 1: return T("deadline.tomorrow")
        default: return T("deadline.days", days)
        }
    }

    /// Was unter einer Frist steht, die ab dem Briefdatum gerechnet ist: warum man rechtzeitig ist und was die eigene Angabe ändert.
    /// Ist der sichere Tag vorbei, steht hier, dass es noch reichen kann und was jetzt zu tun ist.
    static func safeLines(date: Date, stated: Date?, letterDate: Date?, now: Date) -> [String] {
        guard daysLeft(until: date, now: now) < 0 else {
            let from = letterDate.map { [T("safe.from", $0.dayMonth)] } ?? []
            return [T("safe.act", date.dayMonth)] + from + (stated.map { $0 > date ? [T("safe.stated", $0.dayMonth)] : [] } ?? [])
        }
        guard let stated else { return [T("safe.over.open")] }
        return [T(daysLeft(until: stated, now: now) >= 0 ? "safe.over.stated" : "safe.over.past", stated.dayMonth)]
    }

    /// Art einer Frist als kurzes Wort („Zahlung“, „Einspruch“ …).
    static func deadlineKindLabel(_ kind: String) -> String {
        ["respond", "pay", "appear", "submit_documents", "objection", "other"].contains(kind) ? T("deadline.kind.\(kind)") : T("deadline.kind.other")
    }

    /// Erster Satz eines Erklärtextes, für Zeilen mit wenig Platz.
    static func firstSentence(_ text: String) -> String {
        var first = ""
        text.enumerateSubstrings(in: text.startIndex..., options: .bySentences) { part, _, _, stop in
            first = (part ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            stop = !first.isEmpty
        }
        return first.isEmpty ? text : first
    }

    /// Die ersten zwei, höchstens drei Sätze eines Erklärtextes. Der dritte nur, wenn alles zusammen kurz bleibt.
    static func firstSentences(_ text: String) -> String {
        var found: [String] = []
        text.enumerateSubstrings(in: text.startIndex..., options: .bySentences) { part, _, _, stop in
            let sentence = (part ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            if !sentence.isEmpty { found.append(sentence) }
            stop = found.count == 3
        }
        guard !found.isEmpty else { return text }
        let all = found.joined(separator: " ")
        return all.count <= 220 ? all : found.prefix(2).joined(separator: " ")
    }

    /// Was bis zur Frist zu tun ist, in wenigen Wörtern. Zahlen aus der Auswertung nur, wenn sie auch bei den Beträgen
    /// oder im zitierten Satz stehen, sonst der allgemeine Text zur Art der Frist.
    static func actionText(_ deadline: LetterAnalysis.Deadline, in analysis: LetterAnalysis) -> String {
        if let safe = LinkTask.action(deadline, in: analysis) { return safe }
        // Einen Link oder Code nennt die Überschrift nie, auch nicht bei Firma oder Bank.
        let action = LinkTask.wording(deadline, in: analysis)
        // Beim Rechtsmittel zählt das Wort aus dem Brief: „Klage“ heißt nie „Einspruch einlegen“.
        if deadline.kind == "objection", let remedy = Remedy.find(for: deadline),
           !remedy.hasTemplate || Remedy.words(in: action).contains(where: { $0 != remedy.word }) || action.isEmpty {
            return remedy.actionText
        }
        if !action.isEmpty, action.count <= 48, numbers(in: action).allSatisfy({ number in
            numbers(in: deadline.quote).contains(number) || analysis.amounts.contains { !$0.isUncertain && abs($0.value - number) < 0.005 }
        }) { return action }
        switch deadline.kind {
        case "respond": return T("action.respond")
        case "pay": return T("action.pay")
        case "appear": return T("action.appear")
        case "submit_documents": return T("action.submit_documents")
        case "objection": return T("action.objection")
        default: return T("action.other")
        }
    }

    /// Zahlen im Text, deutsch oder englisch geschrieben („1.234,50“, „1,234.50“, „412“).
    static func numbers(in text: String) -> [Double] {
        guard let expression = try? NSRegularExpression(pattern: #"\d[\d.,\x{00A0}\x{202F}']*"#) else { return [] }
        return expression.matches(in: text, range: NSRange(text.startIndex..., in: text)).compactMap { match in
            guard let range = Range(match.range, in: text) else { return nil }
            var raw = String(text[range]).filter { $0.isNumber || $0 == "." || $0 == "," }
            while let last = raw.last, !last.isNumber { raw.removeLast() }
            // Das letzte Zeichen mit genau ein oder zwei Ziffern dahinter trennt die Cent.
            guard let mark = raw.lastIndex(where: { !$0.isNumber }) else { return Double(raw) }
            let decimals = raw[raw.index(after: mark)...]
            let whole = raw[..<mark].filter(\.isNumber)
            return decimals.count <= 2 ? Double("\(whole).\(decimals)") : Double("\(whole)\(decimals)")
        }
    }

    /// IBAN in Vierergruppen, alles andere wie gedruckt.
    static func readable(_ value: String) -> String {
        guard IBANCheck.looksLikeIBAN(value) else { return value }
        let plain = IBANCheck.plain(value)
        return stride(from: 0, to: plain.count, by: 4).map { start in
            let from = plain.index(plain.startIndex, offsetBy: start)
            let to = plain.index(from, offsetBy: 4, limitedBy: plain.endIndex) ?? plain.endIndex
            return String(plain[from..<to])
        }.joined(separator: " ")
    }

    static func senderLabel(_ kind: String) -> String {
        switch kind {
        case "tax_office": return T("sender.tax_office")
        case "job_center": return T("sender.job_center")
        case "employment_agency": return T("sender.employment_agency")
        case "pension": return T("sender.pension")
        case "health_insurance": return T("sender.health_insurance")
        case "insurer": return T("sender.insurer")
        case "landlord": return T("sender.landlord")
        case "bank": return T("sender.bank")
        case "debt_collector": return T("sender.debt_collector")
        case "court": return T("sender.court")
        case "police": return T("sender.police")
        case "authority": return T("sender.authority")
        case "utility": return T("sender.utility")
        case "employer": return T("sender.employer")
        case "school": return T("sender.school")
        default: return T("sender.other")
        }
    }

    static func letterTypeLabel(_ type: String) -> String {
        switch type {
        case "information": return T("type.information")
        case "request": return T("type.request")
        case "bill": return T("type.bill")
        case "decision": return T("type.decision")
        case "reminder": return T("type.reminder")
        case "warning": return T("type.warning")
        default: return T("type.other")
        }
    }

    static func money(_ amount: LetterAnalysis.Amount) -> String {
        let code = amount.currency.count == 3 ? amount.currency.uppercased() : "EUR"
        return amount.value.formatted(.currency(code: code).locale(AppLang.numbers))
    }

    /// Betrag für Überschriften: „412 €“ ohne Cent, wenn er glatt ist.
    static func shortMoney(_ value: Double, currency: String = "EUR") -> String {
        let digits = value.rounded() == value ? 0 : 2
        return value.formatted(.currency(code: currency).precision(.fractionLength(digits)).locale(AppLang.numbers))
    }

    // MARK: Land und Erklärsprache

    /// Land für Regeln und Beratungsstellen: Antwort im Fragebogen, sonst Einstellung des iPhones.
    static var country: String {
        if let answer = OnboardingStore.load()["country"], ["DE", "AT", "CH"].contains(answer) { return answer }
        let region = Locale.current.region?.identifier ?? "DE"
        return ["DE", "AT", "CH"].contains(region) ? region : "DE"
    }

    static let languageOptions: [LanguageOption] = [
        LanguageOption(id: "app", title: ""),
        LanguageOption(id: "simple_german", title: ""),
        LanguageOption(id: "English", title: "English"),
        LanguageOption(id: "Turkish", title: "Türkçe"),
        LanguageOption(id: "Arabic", title: "العربية"),
        LanguageOption(id: "Ukrainian", title: "Українська"),
        LanguageOption(id: "Russian", title: "Русский"),
        LanguageOption(id: "Polish", title: "Polski"),
        LanguageOption(id: "Romanian", title: "Română"),
        LanguageOption(id: "Persian", title: "فارسی"),
        LanguageOption(id: "Spanish", title: "Español"),
        LanguageOption(id: "French", title: "Français"),
        LanguageOption(id: "Italian", title: "Italiano"),
        LanguageOption(id: "Portuguese", title: "Português"),
        LanguageOption(id: "Dutch", title: "Nederlands"),
        LanguageOption(id: "German", title: "Deutsch")
    ]

    /// Am Start stehen nur die ersten acht, damit die Liste auf eine Seite passt; alle anderen stehen im Profil.
    static var firstLanguageOptions: [LanguageOption] { Array(languageOptions.prefix(8)) }

    static func languageTitle(_ id: String) -> String {
        switch id {
        case "app": return T("lang.app")
        case "simple_german": return T("lang.simple")
        default: return languageOptions.first { $0.id == id }?.title ?? id
        }
    }

    /// Sprache der Erklärung für den Dienst, immer ausgeschrieben („Dutch“), sonst käme sie in Niederländisch und Polnisch auf Englisch.
    static var explainLanguage: String {
        let chosen = OnboardingStore.load()["language"] ?? "app"
        return chosen == "app" ? AppLang.englishName(AppLang.effective) : chosen
    }
}

/// Eine wählbare Sprache für die Erklärung.
struct LanguageOption: Identifiable, Hashable {
    let id: String
    /// Name in der Sprache selbst; leer = übersetzter Name aus der App.
    let title: String
}

/// Eine Stelle, die bei Briefen hilft (Beratung, Anwalt). Nur feste Angaben in der App, keine Daten an Dritte.
struct AdviceCenter: Identifiable, Hashable {
    var id: String { name }
    let name: String
    let detail: String
    let url: URL?
}

enum AdviceCenters {
    /// Wann die Liste zuletzt geprüft wurde.
    static let asOf = "11/2026"

    static func list(topic: String, level: String, country: String) -> [AdviceCenter] {
        var result: [AdviceCenter] = []
        switch country {
        case "AT":
            switch topic {
            case "debt": result.append(center("Schuldenberatung", T("help.at.debt"), "https://www.schuldenberatung.at"))
            case "tenancy": result.append(center("Mietervereinigung Österreich", T("help.at.tenancy"), "https://mietervereinigung.at"))
            default: break
            }
            result.append(center("Arbeiterkammer", T("help.at.ak"), "https://www.arbeiterkammer.at"))
            if level == "lawyer" || topic == "general" {
                result.append(center("Erste anwaltliche Auskunft", T("help.at.lawyer"), "https://www.rechtsanwaelte.at"))
            }
        case "CH":
            switch topic {
            case "debt": result.append(center("Schuldenberatung Schweiz", T("help.ch.debt"), "https://www.schulden.ch"))
            case "tenancy": result.append(center("Mieterinnen- und Mieterverband", T("help.ch.tenancy"), "https://www.mieterverband.ch"))
            case "consumer": result.append(center("Stiftung für Konsumentenschutz", T("help.ch.consumer"), "https://www.konsumentenschutz.ch"))
            default: break
            }
            result.append(center(T("help.ch.lawyer.name"), T("help.ch.lawyer"), "https://www.sav-fsa.ch"))
        default:
            switch topic {
            case "consumer": result.append(center("Verbraucherzentrale", T("help.de.consumer"), "https://www.verbraucherzentrale.de"))
            case "debt": result.append(center(T("help.de.debt.name"), T("help.de.debt"), "https://www.meine-schulden.de"))
            case "tenancy": result.append(center("Deutscher Mieterbund", T("help.de.tenancy"), "https://www.mieterbund.de"))
            case "social": result.append(center("Sozialverband VdK", T("help.de.social"), "https://www.vdk.de"))
            case "tax": result.append(center(T("help.de.tax.name"), T("help.de.tax"), nil))
            case "labour": result.append(center(T("help.de.labour.name"), T("help.de.labour"), "https://www.dgb.de"))
            default: result.append(center("Verbraucherzentrale", T("help.de.consumer"), "https://www.verbraucherzentrale.de"))
            }
            result.append(center(T("help.de.aid.name"), T("help.de.aid"), nil))
            if level == "lawyer" {
                result.append(center("Deutsche Anwaltauskunft", T("help.de.lawyer"), "https://anwaltauskunft.de"))
            }
        }
        return result
    }

    /// Alle Stellen eines Landes für die Hilfe-Seite.
    static func all(country: String) -> [AdviceCenter] {
        var seen = Set<String>()
        return ["consumer", "debt", "tenancy", "social", "tax", "labour", "general"]
            .flatMap { list(topic: $0, level: "lawyer", country: country) }
            .filter { seen.insert($0.name).inserted }
    }

    private static func center(_ name: String, _ detail: String, _ url: String?) -> AdviceCenter {
        AdviceCenter(name: name, detail: detail, url: url.flatMap { URL(string: $0) })
    }
}

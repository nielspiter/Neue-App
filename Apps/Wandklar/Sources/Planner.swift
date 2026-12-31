import Foundation

/// Fahrplan je Stelle: vom ersten Foto bis "erledigt".
enum SpotPlanner {
    struct Facts: Equatable {
        var checkCount: Int
        var causeAnswered: Int
        var topCause: Cause?
        var airingActive: Bool
        var diyAllowed: Bool
        var needsPro: Bool
        var isTenant: Bool
        var landlordNotified: Bool
        var manualDone: Set<String>
        var isResolved: Bool
        /// Kontrollfoto fällig oder die Stelle wirkt größer: Dann ist die Nachkontrolle nicht erledigt.
        var checkDue = false
        var growing = false

        /// Zur Miete, Fachleute nötig und noch nicht gemeldet: Dann ist die Mängelanzeige der nächste Schritt.
        var letterIsNext: Bool {
            isTenant && needsPro && !manualDone.contains("pro") && !landlordNotified && !isResolved
        }
    }

    /// Schritte in Reihenfolge (Kennungen).
    static func steps(_ facts: Facts) -> [String] {
        var ids = ["photo", "cause"]
        if facts.topCause?.airingHelps ?? true { ids.append("air") }
        if facts.needsPro {
            ids.append("pro")
        } else if facts.diyAllowed {
            ids.append("remove")
        }
        if facts.isTenant { ids.append("landlord") }
        ids.append(contentsOf: ["recheck", "resolve"])
        return ids
    }

    static func completed(_ facts: Facts) -> Set<String> {
        var done: Set<String> = []
        for id in steps(facts) {
            switch id {
            case "photo": if facts.checkCount >= 1 { done.insert(id) }
            case "cause": if facts.causeAnswered >= CauseCheck.minimumAnswered { done.insert(id) }
            case "air": if facts.airingActive { done.insert(id) }
            case "landlord": if facts.landlordNotified { done.insert(id) }
            case "recheck": if facts.checkCount >= 2, !facts.checkDue, !facts.growing { done.insert(id) }
            case "resolve": if facts.isResolved { done.insert(id) }
            default: if facts.manualDone.contains(id) { done.insert(id) }
            }
        }
        return done
    }

    /// Der erste offene Schritt.
    static func current(_ facts: Facts) -> String? {
        let done = completed(facts)
        return steps(facts).first { !done.contains($0) }
    }

    static func progress(_ facts: Facts) -> Double {
        let all = steps(facts)
        guard !all.isEmpty else { return 0 }
        return Double(completed(facts).count) / Double(all.count)
    }
}

/// Mängelanzeige an den Vermieter als fertiger Text zum Teilen. Wird nur auf dem Gerät erstellt.
enum DefectLetter {
    struct Input {
        var roomTitle: String
        var label: String
        var description: String
        var firstSeen: Date
        var photoCount: Int
        /// Vergleich des ersten mit dem letzten Foto; nil bei nur einem Foto.
        var comparison: Growth.Comparison?
        var lastSeen: Date = .now
        /// Aufnahmedatum bestätigt; sonst nennt der Brief nur, wann das Foto gespeichert wurde.
        var firstSeenConfirmed: Bool = true
        var lastSeenConfirmed: Bool = true
        /// Die Stelle war zwischendurch weg.
        var returned: Bool = false
        var areaCm2: Double
        /// Fläche selbst gemessen (sonst nur grob aus Fotos).
        var areaMeasured: Bool = false
        var deadlineDays: Int = 14
        var today: Date = .now
        /// Absender für die Unterschrift; leer = Platzhalter.
        var senderName: String = ""
        /// Ohne Schimmelverdacht (Riss, Wasserschaden) nennt der Betreff keinen.
        var moldSuspected: Bool = true
    }

    static func deadline(from today: Date, days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: today) ?? today
    }

    static func text(_ input: Input) -> String {
        let place = input.label.isEmpty ? input.roomTitle : "\(input.roomTitle) (\(input.label))"
        var parts: [String] = [
            input.moldSuspected ? T("letter.subject") : T("letter.subject.other"),
            "",
            T("letter.greeting"),
            "",
            T("letter.intro", place),
            input.description,
            seenLine(firstSeen: input.firstSeen, confirmed: input.firstSeenConfirmed, count: input.photoCount)
        ]
        if input.areaCm2 > 0 {
            parts.append(input.areaMeasured ? T("letter.size.measured", AreaText.value(input.areaCm2))
                                            : T("letter.size", AreaText.sizeWord(input.areaCm2)))
        }
        // Vorbehalt geht immer mit: Einschätzung aus Fotos, kein Gutachten (Messlatte Nr. 37).
        parts.append(T("letter.reservation"))
        if let line = trendLine(input) { parts.append(line) }
        parts.append(contentsOf: [
            "",
            T("letter.request", deadline(from: input.today, days: input.deadlineDays).longDay),
            T("letter.visit"),
            T("letter.photos"),
            "",
            T("letter.closing"),
            signature(input.senderName)
        ])
        return parts.joined(separator: "\n")
    }

    /// Nur was die eigenen Fotos hergeben. Ob gelüftet und geheizt wurde, weiß die App nicht und schreibt es deshalb nicht.
    private static func trendLine(_ input: Input) -> String? {
        if input.returned { return T("letter.trend.returned") }
        // Ein ungeprüftes Datum steht nie als Tatsache im Brief.
        guard input.firstSeenConfirmed, input.lastSeenConfirmed else { return nil }
        guard let comparison = input.comparison, comparison.basis != .none, comparison.trend != .gone, comparison.trend != .returned else { return nil }
        let from = input.firstSeen.longDay, to = input.lastSeen.longDay
        // Aus zwei groben Schätzungen wird im Brief kein Wachstum, nur aus Messungen oder gezogenen Umrissen.
        if comparison.trend == .growing, comparison.basis != .estimate {
            return comparison.basis == .measured ? T("letter.trend.measured", from, to) : T("letter.trend.growing", from, to)
        }
        return input.areaCm2 > 0 ? T("letter.trend.still", to) : nil
    }

    static func seenLine(firstSeen: Date, confirmed: Bool, count: Int) -> String {
        guard count > 1 else { return T(confirmed ? "letter.seen.one" : "letter.seen.one.saved", firstSeen.longDay) }
        return T(confirmed ? "letter.seen" : "letter.seen.saved", firstSeen.longDay, "\(count)")
    }

    /// Gesicherter Entwurf: Der Satz zu Datum und Anzahl der Fotos stammt vom Tag des Entwurfs und wird auf den heutigen Stand gebracht.
    /// Hat jemand den Satz selbst umgeschrieben, bleibt er stehen.
    static func refreshingPhotos(in text: String, firstSeen: Date, confirmed: Bool, count: Int) -> String {
        let patterns = ["letter.seen.one", "letter.seen.one.saved", "letter.seen", "letter.seen.saved"].map { key in
            "^" + NSRegularExpression.escapedPattern(for: T(key))
                .replacingOccurrences(of: "%(1\\\\\\$|2\\\\\\$)?@", with: ".{1,40}", options: .regularExpression) + "$"
        }
        var lines = text.components(separatedBy: "\n")
        guard let index = lines.firstIndex(where: { line in patterns.contains { line.range(of: $0, options: .regularExpression) != nil } }) else { return text }
        lines[index] = seenLine(firstSeen: firstSeen, confirmed: confirmed, count: count)
        return lines.joined(separator: "\n")
    }

    /// Wählbare Fristen; bei Wasserschaden kürzer, weil jeder Tag zählt.
    static func deadlineChoices(water: Bool) -> [Int] { water ? [3, 7, 14] : [7, 14, 21] }
    static func suggestedDays(water: Bool) -> Int { water ? 3 : 14 }

    /// Angaben, die vor dem Verschicken noch fehlen (Schlüssel der Feldnamen).
    static func missingFields(name: String, address: String, recipient: String, text: String) -> [String] {
        func empty(_ value: String) -> Bool { value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        var missing: [String] = []
        if empty(name) || text.contains(T("letter.name")) { missing.append("letter.sender.name") }
        if empty(address) { missing.append("letter.sender.address") }
        if empty(recipient) { missing.append("letter.recipient") }
        return missing
    }

    static func signature(_ name: String) -> String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? T("letter.name") : trimmed
    }

    /// Neuer Name: Nur die Zeile mit der bisherigen Unterschrift wird getauscht.
    static func replacingLine(_ old: String, with new: String, in text: String) -> String {
        var lines = text.components(separatedBy: "\n")
        guard let index = lines.lastIndex(where: { $0.trimmingCharacters(in: .whitespaces) == old }) else { return text }
        lines[index] = new
        return lines.joined(separator: "\n")
    }

    /// Neue Frist, ohne den Text neu zu bauen: eigene Änderungen des Nutzers bleiben stehen.
    static func replacing(_ old: String, with new: String, in text: String) -> String {
        guard !old.isEmpty, old != new, let range = text.range(of: old, options: .backwards) else { return text }
        return text.replacingCharacters(in: range, with: new)
    }
}

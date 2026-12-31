import Foundation

/// Vorlagen für den Umgangsplan. Jede Vorlage ist ein Muster aus Tagen, das sich wiederholt.
enum PlanModel: String, Codable, CaseIterable, Identifiable, Sendable {
    /// Woche um Woche (7/7).
    case weekly
    /// 2-2-3: zwei Tage, zwei Tage, drei Tage, im Wechsel (Zyklus 14 Tage).
    case twoTwoThree
    /// 2-2-5-5: Mo/Di fest bei A, Mi/Do fest bei B, Wochenende im Wechsel (Zyklus 14 Tage).
    case twoTwoFiveFive
    /// 3-4-4-3: drei Tage, vier Tage, vier Tage, drei Tage (Zyklus 14 Tage, je 7 Nächte).
    case threeFourFourThree
    /// Residenzmodell mit jedem zweiten Wochenende (ab Freitag) beim anderen Elternteil.
    case alternateWeekends
    /// Nestmodell (ältere Daten): rechnet wie 7/7, die Kinder bleiben in einer Wohnung. Neu wird das Nest als
    /// Zusatz zu jedem Rhythmus gespeichert (`CarePlan.nestHome`); der Assistent bietet diese Vorlage nicht mehr an.
    case nest
    /// Eigenes Muster.
    case custom

    var id: String { rawValue }

    /// Vorlagen im Plan-Assistenten, in dieser Reihenfolge (sechs Stück; das Nest ist ein Zusatz zu jedem Rhythmus).
    static let templates: [PlanModel] = [.weekly, .twoTwoThree, .twoTwoFiveFive, .threeFourFourThree, .alternateWeekends, .custom]

    /// Muster eines Zyklus: `true` = Tag beim Elternteil, der beginnt (bei `alternateWeekends`: beim Wochenend-Elternteil).
    static func pattern(_ model: PlanModel) -> [Bool] {
        switch model {
        case .weekly, .nest:
            return Array(repeating: true, count: 7) + Array(repeating: false, count: 7)
        case .twoTwoThree:
            // A A B B A A A | B B A A B B B
            return [true, true, false, false, true, true, true, false, false, true, true, false, false, false]
        case .twoTwoFiveFive:
            // A A B B A A A A A B B B B B
            return [true, true, false, false, true, true, true, true, true, false, false, false, false, false]
        case .threeFourFourThree:
            // A A A B B B B A A A A B B B
            return [true, true, true, false, false, false, false, true, true, true, true, false, false, false]
        case .alternateWeekends:
            // Nächte Fr Sa So beim Wochenend-Elternteil (Rückgabe Montag), dann elf beim Elternteil mit Wohnsitz.
            // Mit Rückgabe am Sonntag sind es zwei Nächte, siehe `CarePlan.cyclePattern`.
            return [true, true, true] + Array(repeating: false, count: 11)
        case .custom:
            return []
        }
    }
}

/// Der gespeicherte Plan.
struct CarePlan: Codable, Hashable, Sendable {
    var model: PlanModel
    /// Erster Tag des Musters. Beim Modell „jedes 2. Wochenende“ ein Freitag (erstes Wochenende beim anderen Teil des Plans).
    var start: CivilDay
    /// Wer den ersten Abschnitt hat. Beim Modell „jedes 2. Wochenende“ ohne Bedeutung (dort zählt `residence`).
    var starter: ParentRole
    /// Uhrzeit der Übergabe in Minuten nach Mitternacht (16:30 = 990).
    var handoverMinutes: Int
    /// Nur „jedes 2. Wochenende“: bei wem die Kinder wohnen. Der andere Elternteil hat jedes zweite Wochenende.
    var residence: ParentRole = .me
    /// Nur „eigenes Muster“: `true` = Tag bei mir, `false` = beim anderen Elternteil.
    var customPattern: [Bool] = []
    /// Üblicher Ort der Übergabe (z. B. „Kita Sonnenblume“), frei.
    var handoverPlace: String = ""

    /// Nur Nest: Die Kinder bleiben in einer Wohnung, die Eltern wechseln (zu jedem Rhythmus). Optional, damit ältere
    /// Daten lesbar bleiben.
    var nestHome: Bool?

    /// Nur „jedes 2. Wochenende“: Rückgabe am Sonntag (true) oder am Montag (false, nil bei älteren Plänen).
    var weekendReturnsSunday: Bool?
    /// Nur „jedes 2. Wochenende“: Uhrzeit der Rückgabe; nil = wie `handoverMinutes`.
    var weekendReturnMinutes: Int?
    /// Ab wann der Plan gilt, wie im Assistenten gewählt. Das Muster selbst kann später beginnen (erster Freitag).
    var validFrom: CivilDay?

    /// Erster Tag, für den dieser Plan gilt und gezählt wird.
    var begins: CivilDay { validFrom ?? start }

    /// Muster eines Zyklus, auch für eigenes Muster und Wochenende mit Rückgabe am Sonntag.
    var cyclePattern: [Bool] {
        switch model {
        case .custom:
            return customPattern
        case .alternateWeekends where weekendReturnsSunday == true:
            return [true, true] + Array(repeating: false, count: 12)
        default:
            return PlanModel.pattern(model)
        }
    }

    /// Uhrzeit der Übergabe zu einem Elternteil. Nur beim Wochenendmodell hat die Rückgabe eine eigene Zeit.
    func handoverMinutes(to role: ParentRole) -> Int {
        guard model == .alternateWeekends, role == residence else { return handoverMinutes }
        return weekendReturnMinutes ?? handoverMinutes
    }

    /// Ort beim Nestmodell: Die Kinder bleiben im „Nest“.
    var isNest: Bool { model == .nest || nestHome == true }

    /// Abschnitte eines Zyklus ab dem Start: wer, ab welchem Tag, wie viele Tage (ohne Tausch und Ferien).
    /// Grundlage für den Satz im Assistenten („Mo–Mi bei dir · Do–So bei Jana …“), aus derselben Rechnung wie der Kalender.
    func cycleSegments() -> [PlanSegment] {
        let length = cyclePattern.count
        guard length > 0 else { return [] }
        var result: [PlanSegment] = []
        for offset in 0..<length {
            let day = start.adding(days: offset)
            let role = baseCaretaker(on: day)
            if let last = result.last, last.role == role {
                result[result.count - 1].days += 1
            } else {
                result.append(PlanSegment(role: role, first: day, days: 1))
            }
        }
        return result
    }

    /// Wer an einem Tag des Grundmusters die Kinder hat (ohne Tausch und Ferien).
    func baseCaretaker(on day: CivilDay) -> ParentRole {
        let cycle = cyclePattern
        let first: ParentRole
        switch model {
        case .custom: first = .me
        case .alternateWeekends: first = residence.opposite
        default: first = starter
        }
        guard !cycle.isEmpty else { return starter }
        let offset = start.days(until: day)
        let index = ((offset % cycle.count) + cycle.count) % cycle.count
        return cycle[index] ? first : first.opposite
    }
}

/// Ein früherer Plan: gilt bis zum Tag vor `until`. So bleiben Kalender und Berichte über vergangene Monate richtig,
/// wenn die Eltern ab einem neuen Tag ein anderes Modell leben.
struct PastPlan: Codable, Hashable, Sendable {
    var plan: CarePlan
    /// Erster Tag, an dem der nächste Plan gilt.
    var until: CivilDay

    /// Neue Liste früherer Pläne, wenn `new` den Plan `old` ablöst. Beginnt `new` später, bleibt `old` für die Zeit davor
    /// erhalten. Beginnt er am selben Tag oder früher, ist es eine Korrektur: `old` fällt weg.
    static func archive(_ list: [PastPlan], replacing old: CarePlan?, with new: CarePlan) -> [PastPlan] {
        var result = list
        if let old, old.begins < new.begins { result.append(PastPlan(plan: old, until: new.begins)) }
        return result.filter { $0.plan.begins < new.begins }
            .map { PastPlan(plan: $0.plan, until: min($0.until, new.begins)) }
            .sorted { $0.until < $1.until }
    }
}

/// Zusammenhängende Tage beim selben Elternteil.
struct PlanSegment: Hashable, Sendable {
    var role: ParentRole
    var first: CivilDay
    var days: Int

    var last: CivilDay { first.adding(days: days - 1) }
}

/// Antwort der Gegenseite auf einen Tausch- oder Änderungswunsch.
enum SwapResponse: String, Codable, CaseIterable, Sendable {
    case pending
    case accepted
    case declined
}

/// Ausnahme vom Plan: an diesem Tag hat jemand anderes die Kinder (Tausch, Krankheit, Feier …).
/// Wirkt nur, wenn die Gegenseite zugestimmt hat. Offene und abgelehnte Wünsche bleiben sichtbar, ändern aber nichts.
struct SwapRequest: Codable, Hashable, Identifiable, Sendable {
    var id = UUID()
    var day: CivilDay
    var newCaretaker: ParentRole
    /// Wer gefragt hat.
    var requestedBy: ParentRole = .me
    var note: String = ""
    var response: SwapResponse = .pending
    /// Tag der Antwort der Gegenseite.
    var respondedOn: CivilDay?
    var createdAt = Date()
    /// Letzter Tag, wenn mehrere Tage getauscht werden (z. B. ein Wochenende); nil = nur `day`.
    var endDay: CivilDay?
    /// Erster Tag, der dafür zurückkommt. nil = ohne Ausgleich.
    var returnDay: CivilDay?
    /// So viele Nächte ändert der Tausch laut Plan wirklich (gerechnet beim Sichern). Nächte, in denen die Kinder ohnehin
    /// dort wären, zählen nicht. nil = ältere Einträge: alle Tage von `range`.
    var nights: Int?
    /// Letzter Tag, der zurückkommt; bis dahin wechseln genau `nights` Nächte. nil = `returnDay` und gleich viele Tage wie `range`.
    var returnEnd: CivilDay?
    /// Spätere Änderungen; nil = keine. Optional, damit ältere Daten lesbar bleiben.
    var history: [EntryChange]?

    var isEffective: Bool { response == .accepted }
    var range: DayRange { DayRange(day, max(day, endDay ?? day)) }
    /// Die Tage, die dafür zurückkommen.
    var returnRange: DayRange? {
        returnDay.map { DayRange($0, max($0, returnEnd ?? $0.adding(days: range.count - 1))) }
    }
    /// Nächte, die der Tausch ändert (für die Anzeige).
    var movedNights: Int { nights ?? range.count }
    /// Alle Tage, die sich ändern würden.
    var ranges: [DayRange] { [range] + (returnRange.map { [$0] } ?? []) }

    /// Bei wem die Kinder an diesem Tag wären; nil = der Tausch betrifft ihn nicht.
    func caretaker(on day: CivilDay) -> ParentRole? {
        if range.contains(day) { return newCaretaker }
        if returnRange?.contains(day) == true { return newCaretaker.opposite }
        return nil
    }
}

extension AppData {
    /// Antwort auf eine Anfrage festhalten. Nur eine Zusage ändert den Plan.
    mutating func answerSwap(_ id: UUID, _ response: SwapResponse, on day: CivilDay) {
        guard let index = swaps.firstIndex(where: { $0.id == id }) else { return }
        swaps[index].response = response
        swaps[index].respondedOn = day
    }
}

/// Wie Schulferien geteilt werden: erste und zweite Hälfte, im Wechsel nach geraden und ungeraden Jahren.
struct HolidaySplit: Codable, Hashable, Sendable {
    var enabled: Bool = false
    /// Wer in geraden Jahren die erste Hälfte hat. In ungeraden Jahren ist es umgekehrt.
    var firstHalfInEvenYears: ParentRole = .me

    /// Zuständigkeit an einem Tag einer Ferienzeit. Hälften nach Tagen; bei ungerader Länge ist die erste Hälfte einen Tag kürzer.
    func caretaker(on day: CivilDay, in period: DayRange) -> ParentRole? {
        guard enabled, period.contains(day) else { return nil }
        let firstHalfLength = period.count / 2
        let inFirstHalf = period.start.days(until: day) < firstHalfLength
        let firstHalfParent = period.start.year % 2 == 0 ? firstHalfInEvenYears : firstHalfInEvenYears.opposite
        return inFirstHalf ? firstHalfParent : firstHalfParent.opposite
    }
}

/// Was die Zuständigkeit in Ferien bestimmt: Aufteilung, Bundesland und eigene Ferienzeiten.
struct HolidayRule: Codable, Hashable, Sendable {
    var split = HolidaySplit()
    var state: GermanState?
    var own: [DayRange] = []
}

/// Eine frühere Ferienregel: galt bis zum Tag vor `until`. So ändert eine neue Aufteilung keine vergangene Nacht.
struct PastHolidayRule: Codable, Hashable, Sendable {
    var rule: HolidayRule
    var until: CivilDay
}

/// Dieselbe frühere Regel mit ihren Ferienzeiten, fertig zum Rechnen.
struct PastHolidays: Hashable, Sendable {
    var split: HolidaySplit
    var holidays: [DayRange]
    var until: CivilDay
}

/// Eine Übergabe: an diesem Tag zur Übergabezeit wechseln die Kinder von `from` zu `to`.
struct Changeover: Hashable, Identifiable, Sendable {
    var day: CivilDay
    var minutes: Int
    var from: ParentRole
    var to: ParentRole
    var id: String { "\(day.iso)-\(to.rawValue)" }
}

/// Nächte je Elternteil in einem Zeitraum, mit Prozent (zusammen immer 100).
struct CareShare: Hashable, Sendable {
    var me: Int
    var other: Int

    var total: Int { me + other }

    /// Prozent bei mir, kaufmännisch gerundet.
    var percentMe: Int {
        guard total > 0 else { return 0 }
        return (me * 100 + total / 2) / total
    }

    var percentOther: Int { total > 0 ? 100 - percentMe : 0 }

    func days(_ role: ParentRole) -> Int { role == .me ? me : other }
    func percent(_ role: ParentRole) -> Int { role == .me ? percentMe : percentOther }
}

/// Rechnet den Plan aus: wer hat die Kinder an einem Tag, wann sind Übergaben, wie sind die Tage verteilt.
/// Reihenfolge: zugestimmter Tausch vor Ferienaufteilung vor Grundmuster.
struct PlanCalculator: Sendable {
    var plan: CarePlan
    var swaps: [SwapRequest] = []
    /// Ferienzeiten, die nach `split` aufgeteilt werden.
    var holidays: [DayRange] = []
    var split = HolidaySplit()
    /// Frühere Pläne, nach `until` aufsteigend.
    var past: [PastPlan] = []
    /// Frühere Ferienregeln, nach `until` aufsteigend.
    var pastHolidays: [PastHolidays] = []

    /// Der Plan, der an einem Tag gilt.
    func plan(on day: CivilDay) -> CarePlan { past.first { day < $0.until }?.plan ?? plan }

    /// Erster Tag, für den überhaupt ein Plan eingetragen ist. Davor wird nichts gezählt.
    var firstDay: CivilDay { past.first?.plan.begins ?? plan.begins }

    /// Teil eines Zeitraums, für den es einen Plan gibt.
    func covered(_ range: DayRange) -> DayRange? {
        range.end < firstDay ? nil : DayRange(max(range.start, firstDay), range.end)
    }

    /// Bei wem die Kinder zu einer Uhrzeit sind: Am Übergabetag bis zur Übergabe noch beim vorigen Elternteil.
    func caretaker(on day: CivilDay, minutes: Int) -> ParentRole {
        let after = caretaker(on: day)
        let before = caretaker(on: day.adding(days: -1))
        guard after != before, day > firstDay else { return after }
        return minutes < plan(on: day).handoverMinutes(to: after) ? before : after
    }

    /// Bei wem die Kinder an diesem Tag übernachten.
    func caretaker(on day: CivilDay) -> ParentRole {
        if let swap = swaps.last(where: { $0.isEffective && $0.caretaker(on: day) != nil }), let role = swap.caretaker(on: day) {
            return role
        }
        let earlier = pastHolidays.first { day < $0.until }
        let split = earlier?.split ?? self.split
        if split.enabled, let period = (earlier?.holidays ?? holidays).first(where: { $0.contains(day) }),
           let parent = split.caretaker(on: day, in: period) {
            return parent
        }
        return plan(on: day).baseCaretaker(on: day)
    }

    /// Alle Übergaben im Zeitraum (ein Wechsel gegenüber dem Vortag = eine Übergabe zur Übergabezeit). Der erste Tag des
    /// ersten Plans zählt nicht: Wo die Kinder davor waren, weiß die App nicht.
    func changeovers(in range: DayRange) -> [Changeover] {
        var result: [Changeover] = []
        var previous = caretaker(on: range.start.adding(days: -1))
        for day in range.days {
            let current = caretaker(on: day)
            if current != previous, day > firstDay {
                result.append(Changeover(day: day, minutes: plan(on: day).handoverMinutes(to: current), from: previous, to: current))
            }
            previous = current
        }
        return result
    }

    /// Nächste Übergabe ab einem Tag (höchstens ein Jahr voraus).
    func nextChangeover(after day: CivilDay, nowMinutes: Int? = nil) -> Changeover? {
        let list = changeovers(in: DayRange(day, day.adding(days: 366)))
        return list.first { change in
            if change.day == day, let nowMinutes { return change.minutes > nowMinutes }
            return true
        }
    }

    // MARK: Tausch

    /// Dieselbe Rechnung ohne einen bestimmten Tausch.
    func without(_ swap: SwapRequest) -> PlanCalculator {
        var base = self
        base.swaps.removeAll { $0.id == swap.id }
        return base
    }

    /// Tage des Tauschs, an denen die Kinder ohne ihn beim anderen Elternteil übernachten würden.
    func changingDays(_ swap: SwapRequest) -> [CivilDay] {
        let base = without(swap)
        return swap.range.days.filter { base.caretaker(on: $0) != swap.newCaretaker }
    }

    /// Letzter Tag der Rückgabe: Ab `first` sind bis dahin genau `nights` Nächte beim neuen Elternteil, die also zurückwechseln.
    /// nil = innerhalb eines Jahres nicht möglich.
    private func returnEnd(from first: CivilDay, nights: Int, role: ParentRole) -> CivilDay? {
        var found = 0
        for offset in 0..<366 {
            let day = first.adding(days: offset)
            if caretaker(on: day) == role { found += 1 }
            if found == nights { return day }
        }
        return nil
    }

    /// Der Tausch mit den Nächten, die sich wirklich ändern, und einer Rückgabe über genauso viele. Ändert sich nichts, gibt es
    /// auch nichts zurück. Überschneiden sich beide Zeiträume, rückt die Rückgabe auf den Vorschlag.
    func settled(_ swap: SwapRequest) -> SwapRequest {
        var result = swap
        let nights = changingDays(swap).count
        result.nights = nights
        result.returnEnd = nil
        guard let day = swap.returnDay else { return result }
        guard nights > 0 else {
            result.returnDay = nil
            return result
        }
        let base = without(swap)
        result.returnEnd = base.returnEnd(from: day, nights: nights, role: swap.newCaretaker)
        if let back = result.returnRange, back.intersection(swap.range) != nil {
            let first = returnSuggestion(for: swap)
            result.returnDay = first
            result.returnEnd = base.returnEnd(from: first, nights: nights, role: swap.newCaretaker)
        }
        return result
    }

    /// Vorschlag, welcher Tag für einen Tausch zurückkommt: derselbe Wochentag in einer der nächsten Wochen, an dem die Kinder
    /// laut Plan dort wären, wohin sie jetzt zusätzlich sollen, für so viele Nächte, wie sich ändern. Findet sich in acht Wochen
    /// keine zusammenhängende Zeit, der erste Tag, an dem sie dort sind.
    func returnSuggestion(for swap: SwapRequest) -> CivilDay {
        let base = without(swap)
        let changing = changingDays(swap)
        let nights = max(changing.count, 1)
        func fits(_ first: CivilDay) -> Bool {
            DayRange(first, first.adding(days: nights - 1)).days.allSatisfy { base.caretaker(on: $0) == swap.newCaretaker }
        }
        let origin = changing.first ?? swap.day
        let weekly = (1...8).map { origin.adding(days: $0 * 7) }.filter { $0 > swap.range.end }
        let daily = (1...56).map { swap.range.end.adding(days: $0) }
        return (weekly + daily).first(where: fits) ?? daily.first { base.caretaker(on: $0) == swap.newCaretaker }
            ?? swap.range.end.adding(days: 1)
    }

    // MARK: Vergleich

    /// Nächte vor einem Tag, die nach einer anderen Rechnung anders liegen; auch solche, die nur eine von beiden zählt.
    func changedNights(comparedTo other: PlanCalculator, before day: CivilDay) -> Int {
        let first = min(firstDay, other.firstDay)
        guard first < day else { return 0 }
        return DayRange(first, day.adding(days: -1)).days.filter { night in
            let mine = night < firstDay ? nil : caretaker(on: night)
            return mine != (night < other.firstDay ? nil : other.caretaker(on: night))
        }.count
    }

    /// Anteil nur für die Tage, für die es einen Plan gibt.
    func coveredShare(in range: DayRange) -> CareShare {
        covered(range).map { share(in: $0) } ?? CareShare(me: 0, other: 0)
    }

    func share(in range: DayRange) -> CareShare {
        var share = CareShare(me: 0, other: 0)
        for day in range.days {
            if caretaker(on: day) == .me { share.me += 1 } else { share.other += 1 }
        }
        return share
    }

    func share(year: Int, month: Int) -> CareShare { share(in: .month(year, month)) }
    func share(year: Int) -> CareShare { share(in: .year(year)) }
}

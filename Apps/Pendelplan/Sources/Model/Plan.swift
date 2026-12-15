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
    /// Residenzmodell mit jedem zweiten Wochenende (Fr–So) beim anderen Elternteil.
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
            // Fr Sa So beim Wochenend-Elternteil, dann elf Tage beim Elternteil mit Wohnsitz.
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

    /// Ort beim Nestmodell: Die Kinder bleiben im „Nest“.
    var isNest: Bool { model == .nest || nestHome == true }

    /// Abschnitte eines Zyklus ab dem Start: wer, ab welchem Tag, wie viele Tage (ohne Tausch und Ferien).
    /// Grundlage für den Satz im Assistenten („Mo–Mi bei dir · Do–So bei Jana …“), aus derselben Rechnung wie der Kalender.
    func cycleSegments() -> [PlanSegment] {
        let length = model == .custom ? customPattern.count : PlanModel.pattern(model).count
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
        let cycle: [Bool]
        let first: ParentRole
        switch model {
        case .custom:
            cycle = customPattern
            first = .me
        case .alternateWeekends:
            cycle = PlanModel.pattern(model)
            first = residence.opposite
        default:
            cycle = PlanModel.pattern(model)
            first = starter
        }
        guard !cycle.isEmpty else { return starter }
        let offset = start.days(until: day)
        let index = ((offset % cycle.count) + cycle.count) % cycle.count
        return cycle[index] ? first : first.opposite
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

    var isEffective: Bool { response == .accepted }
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

/// Eine Übergabe: an diesem Tag zur Übergabezeit wechseln die Kinder von `from` zu `to`.
struct Changeover: Hashable, Identifiable, Sendable {
    var day: CivilDay
    var minutes: Int
    var from: ParentRole
    var to: ParentRole
    var id: String { "\(day.iso)-\(to.rawValue)" }
}

/// Tage je Elternteil in einem Zeitraum, mit Prozent (zusammen immer 100).
struct CareShare: Equatable, Sendable {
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

    func caretaker(on day: CivilDay) -> ParentRole {
        if let swap = swaps.last(where: { $0.isEffective && $0.day == day }) { return swap.newCaretaker }
        if split.enabled, let period = holidays.first(where: { $0.contains(day) }),
           let parent = split.caretaker(on: day, in: period) {
            return parent
        }
        return plan.baseCaretaker(on: day)
    }

    /// Alle Übergaben im Zeitraum (ein Wechsel gegenüber dem Vortag = eine Übergabe zur Übergabezeit).
    func changeovers(in range: DayRange) -> [Changeover] {
        var result: [Changeover] = []
        var previous = caretaker(on: range.start.adding(days: -1))
        for day in range.days {
            let current = caretaker(on: day)
            if current != previous {
                result.append(Changeover(day: day, minutes: plan.handoverMinutes, from: previous, to: current))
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

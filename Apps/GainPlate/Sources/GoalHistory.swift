import Foundation

/// Ein Eintrag im Zielverlauf: wann sich was am Plan geändert hat und wie der Plan danach aussah.
struct GoalRecord: Codable, Equatable, Identifiable {
    /// Was sich geändert hat. Als Text gespeichert, damit ein unbekannter Wert späterer Fassungen nichts kaputt macht.
    enum Kind: String, Codable, CaseIterable {
        case newPlan, restart, goal, pace, kcal, weeklyCheck, program, budget, training, phase, lock
    }

    var id: UUID
    var date: Date
    var kindRaw: String
    var targetWeight: Double
    var weeklyGainKg: Double
    var kcalTarget: Double
    var style: String?
    /// Werte davor (nil beim ersten Plan).
    var fromTargetWeight: Double?
    var fromWeeklyGainKg: Double?
    var fromKcalTarget: Double?
    /// Phase und Sperre danach (G-29); fehlt bei älteren Einträgen.
    var phase: String?
    var locked: Bool?
    /// Fokus beim Halten („recomp“ = Körperumbau); fehlt bei älteren Einträgen.
    var focus: String?

    var kind: Kind { Kind(rawValue: kindRaw) ?? .goal }

    init(date: Date, kind: Kind, plan: GainPlan, before: GainPlan?) {
        id = UUID()
        self.date = date
        kindRaw = kind.rawValue
        targetWeight = plan.targetWeight
        weeklyGainKg = plan.weeklyGainKg
        kcalTarget = plan.kcalTarget
        style = plan.programStyle
        fromTargetWeight = before?.targetWeight
        fromWeeklyGainKg = before?.weeklyGainKg
        fromKcalTarget = before?.kcalTarget
        phase = plan.phase
        locked = plan.goalLocked
        focus = plan.goalFocus
    }
}

/// Zielverlauf (Abgleich MacroFactor Nr. 131: frühere Ziele): jede Änderung am Plan mit Datum, nur auf dem iPhone
/// (`UserDefaults`). Schnelle Folgen derselben Änderung (Stepper antippen) werden zu einem Eintrag zusammengefasst.
enum GoalHistory {
    static let storageKey = "gain.goal.history"
    /// Änderungen derselben Art innerhalb dieser Zeit sind ein Eintrag.
    static let mergeSeconds: TimeInterval = 300
    static let maxRecords = 300

    /// Was sich zwischen zwei Ständen geändert hat (wichtigste Änderung zuerst); nil, wenn nichts für den Verlauf.
    static func kind(old: GainPlan?, new: GainPlan?, reason: GoalRecord.Kind? = nil) -> GoalRecord.Kind? {
        guard let new else { return nil }
        guard let old else { return .newPlan }
        guard old != new else { return nil }
        if let reason { return reason }
        if old.startDate != new.startDate || old.startWeight != new.startWeight { return .restart }
        // Halten / weiter zunehmen und Ziel sperren (G-29) stehen mit eigenem Namen im Verlauf.
        if old.phase != new.phase || old.goalFocus != new.goalFocus { return .phase }
        if (old.goalLocked ?? false) != (new.goalLocked ?? false) { return .lock }
        if old.targetWeight != new.targetWeight { return .goal }
        if old.weeklyGainKg != new.weeklyGainKg { return .pace }
        if old.programStyle != new.programStyle || old.dayTargets != new.dayTargets
            || old.sameTargetsEveryDay != new.sameTargetsEveryDay { return .program }
        if old.weekShift != new.weekShift { return .budget }
        if old.trainingWeekdays != new.trainingWeekdays || old.trainingExtraKcal != new.trainingExtraKcal { return .training }
        if old.kcalTarget != new.kcalTarget || old.proteinTarget != new.proteinTarget { return .kcal }
        return nil
    }

    /// Neuer Eintrag an die Liste; dieselbe Art kurz nach dem letzten Eintrag ersetzt ihn (Werte „davor“ bleiben).
    static func appending(_ record: GoalRecord, to list: [GoalRecord]) -> [GoalRecord] {
        var out = list
        if let last = out.last, last.kindRaw == record.kindRaw,
           record.date.timeIntervalSince(last.date) >= 0, record.date.timeIntervalSince(last.date) < mergeSeconds {
            var merged = record
            merged.id = last.id
            merged.fromTargetWeight = last.fromTargetWeight
            merged.fromWeeklyGainKg = last.fromWeeklyGainKg
            merged.fromKcalTarget = last.fromKcalTarget
            out[out.count - 1] = merged
        } else {
            out.append(record)
        }
        if out.count > maxRecords { out.removeFirst(out.count - maxRecords) }
        return out
    }

    static func load(defaults: UserDefaults = .standard) -> [GoalRecord] {
        guard let data = defaults.data(forKey: storageKey) else { return [] }
        return (try? JSONDecoder().decode([GoalRecord].self, from: data)) ?? []
    }

    static func save(_ list: [GoalRecord], defaults: UserDefaults = .standard) {
        if let data = try? JSONEncoder().encode(list) { defaults.set(data, forKey: storageKey) }
    }

    /// Von `PlanStore` bei jeder Änderung aufgerufen. Ein neuer Plan bekommt sein Startdatum als Datum.
    static func note(old: GainPlan?, new: GainPlan?, reason: GoalRecord.Kind?, now: Date = .now,
                     defaults: UserDefaults = .standard) {
        guard let new, let kind = kind(old: old, new: new, reason: reason) else { return }
        let date = kind == .newPlan ? min(new.startDate, now) : now
        save(appending(GoalRecord(date: date, kind: kind, plan: new, before: old), to: load(defaults: defaults)),
             defaults: defaults)
    }

    /// Liste zum Zeigen, neueste zuerst. Ohne gespeicherte Einträge steht der heutige Plan als Start da.
    static func display(_ list: [GoalRecord], plan: GainPlan?) -> [GoalRecord] {
        if list.isEmpty, let plan { return [GoalRecord(date: plan.startDate, kind: .newPlan, plan: plan, before: nil)] }
        return list.sorted { $0.date > $1.date }
    }
}

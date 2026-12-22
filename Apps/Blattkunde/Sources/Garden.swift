import Foundation
import PhotoCore

/// Gieß-Plan und Haushalt (Kinder, Hund, Katze): reine Rechenlogik, getestet in BlattkundeTests.
enum Watering {
    /// Nächster Gießtag (Tagesbeginn). Ohne Gießabstand oder ohne letztes Gießen: nil.
    static func nextDue(lastWatered: Date?, everyDays: Int, calendar: Calendar = .current) -> Date? {
        guard everyDays > 0, let lastWatered else { return nil }
        let start = calendar.startOfDay(for: lastWatered)
        return calendar.date(byAdding: .day, value: everyDays, to: start)
    }

    /// Tage bis zum nächsten Gießen (0 = heute, negativ = überfällig).
    static func daysUntilDue(lastWatered: Date?, everyDays: Int, now: Date = .now, calendar: Calendar = .current) -> Int? {
        guard let due = nextDue(lastWatered: lastWatered, everyDays: everyDays, calendar: calendar) else { return nil }
        return calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: due).day
    }

    /// Gießtage in der Woche ab Montag dieser Woche (7 Einträge, true = gießen).
    static func week(lastWatered: Date?, everyDays: Int, now: Date = .now, calendar: Calendar = .current) -> [Bool] {
        let days = weekDays(now: now, calendar: calendar)
        guard everyDays > 0, let lastWatered else { return days.map { _ in false } }
        let start = calendar.startOfDay(for: lastWatered)
        return days.map { day in
            guard let offset = calendar.dateComponents([.day], from: start, to: day).day else { return false }
            if offset == 0 { return true }
            return offset > 0 && offset % everyDays == 0
        }
    }

    /// Ein Tag im Wochenstreifen (Blattkunde-D7): gegossen (vergangen, Punkt), Gießen fällig (Tropfen), Düngen fällig (Blatt).
    struct DayMark: Equatable {
        var watered = false
        var waterDue = false
        var fertilizeDue = false
    }

    /// Fällige Tage ab heute: der nächste Termin (überfällig = heute), dann alle `everyDays` Tage. Ohne Abstand: keine.
    static func dueDays(anchor: Date?, everyDays: Int, in days: [Date], now: Date, calendar: Calendar) -> Set<Date> {
        guard everyDays > 0, let next = nextDue(lastWatered: anchor, everyDays: everyDays, calendar: calendar) else { return [] }
        let today = calendar.startOfDay(for: now)
        let first = max(calendar.startOfDay(for: next), today)
        var result = Set<Date>()
        for day in days where day >= first {
            guard let offset = calendar.dateComponents([.day], from: first, to: day).day else { continue }
            if offset % everyDays == 0 { result.insert(day) }
        }
        return result
    }

    /// Wochenstreifen mit drei Zuständen (Blattkunde-D7, P7): „gegossen“ nur an echten Gießtagen bis heute (Verlauf),
    /// „fällig“ nur ab heute, Düngetag nur bei Pflanzen mit Düngebedarf.
    static func weekMarks(lastWatered: Date?, everyDays: Int, wateredDates: [Date] = [],
                          fertilizeAnchor: Date?, fertilizeEveryDays: Int,
                          now: Date = .now, calendar: Calendar = .current) -> [DayMark] {
        let days = weekDays(now: now, calendar: calendar)
        let today = calendar.startOfDay(for: now)
        let watered = Set((wateredDates + [lastWatered].compactMap { $0 }).map { calendar.startOfDay(for: $0) })
        let waterDue = dueDays(anchor: lastWatered, everyDays: everyDays, in: days, now: now, calendar: calendar)
        let fertDue = dueDays(anchor: fertilizeAnchor, everyDays: fertilizeEveryDays, in: days, now: now, calendar: calendar)
        return days.map { day in
            DayMark(watered: day <= today && watered.contains(day), waterDue: waterDue.contains(day), fertilizeDue: fertDue.contains(day))
        }
    }

    /// Wochenstreifen einer Pflanze aus ihren gespeicherten Daten.
    static func weekMarks(for specimen: Specimen, now: Date = .now) -> [DayMark] {
        weekMarks(lastWatered: specimen.lastWatered, everyDays: specimen.waterEveryDays,
                  wateredDates: specimen.careLog.filter { $0.kind == .water }.map(\.date),
                  fertilizeAnchor: specimen.lastFertilized ?? specimen.createdAt, fertilizeEveryDays: specimen.fertilizeEveryDays,
                  now: now)
    }

    /// Nächstes Düngen (Blattkunde-P7): Pflanzen ohne Düngebedarf sind nie „fällig“.
    static func fertilizeLabel(lastFertilized: Date?, createdAt: Date, everyDays: Int, now: Date = .now) -> String {
        guard everyDays > 0 else { return T("fertilize.none") }
        return dueLabel(lastWatered: lastFertilized ?? createdAt, everyDays: everyDays, now: now)
    }

    /// Montag bis Sonntag der laufenden Woche (Tagesbeginn).
    static func weekDays(now: Date = .now, calendar: Calendar = .current) -> [Date] {
        var cal = calendar
        cal.firstWeekday = 2
        let today = cal.startOfDay(for: now)
        let weekday = cal.component(.weekday, from: today)
        let back = (weekday + 5) % 7
        let monday = cal.date(byAdding: .day, value: -back, to: today) ?? today
        return (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: monday) }
    }

    /// Kurzer Text für die Spalte „Gießen“: überfällig (seit wann), heute, morgen oder Wochentag.
    static func dueLabel(lastWatered: Date?, everyDays: Int, now: Date = .now) -> String {
        guard let days = daysUntilDue(lastWatered: lastWatered, everyDays: everyDays, now: now) else { return "–" }
        if days == -1 { return T("water.overdue.one") }
        if days < -1 { return T("water.overdue", -days) }
        if days == 0 { return T("water.today") }
        if days == 1 { return T("water.tomorrow") }
        guard let due = nextDue(lastWatered: lastWatered, everyDays: everyDays) else { return "–" }
        if days < 7 { return due.formatted(.dateTime.weekday(.abbreviated).locale(PlantLanguage.locale)) }
        return due.formatted(.dateTime.day().month(.abbreviated).locale(PlantLanguage.locale))
    }

    /// Zeitpunkte der Gieß-Erinnerung (Blattkunde-P4): am Fälligkeitstag zur gewählten Stunde; ist das schon vorbei
    /// (überfällig oder heute zu spät), zum nächsten möglichen Termin. Danach bis zu zwei tägliche Nachfragen, bis „gegossen“.
    static func reminderDates(lastWatered: Date?, everyDays: Int, hour: Int, now: Date = .now, followUps: Int = 2,
                              calendar: Calendar = .current) -> [Date] {
        guard let due = nextDue(lastWatered: lastWatered, everyDays: everyDays, calendar: calendar),
              var first = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: due) else { return [] }
        if first <= now {
            let todayAt = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: now) ?? now
            first = todayAt > now ? todayAt : (calendar.date(byAdding: .day, value: 1, to: todayAt) ?? todayAt)
        }
        return (0...max(followUps, 0)).compactMap { calendar.date(byAdding: .day, value: $0, to: first) }
    }

    static func reminderIDs(_ number: Int) -> [String] {
        ["pflanzen.water.\(number)"] + (1...2).map { "pflanzen.water.\(number).\($0)" } + ["pflanzen.fert.\(number)"]
    }

    /// Gartenpflanzen, die heute (oder überfällig) gegossen werden wollen (Start „Heute“, Blattkunde-P3).
    static func dueToday(_ plants: [Specimen], now: Date = .now) -> [Specimen] {
        plants.filter { $0.inGarden && (daysUntilDue(lastWatered: $0.lastWatered, everyDays: $0.waterEveryDays, now: now) ?? 999) <= 0 }
    }

    /// Gegossen: Datum setzen und im Pflegeverlauf vermerken.
    @MainActor
    static func markWatered(_ specimen: Specimen, at date: Date = .now) {
        specimen.lastWatered = date
        specimen.careLog.append(CareEvent(kind: .water, date: date))
    }

    /// Gedüngt: Datum setzen und im Pflegeverlauf vermerken.
    @MainActor
    static func markFertilized(_ specimen: Specimen, at date: Date = .now) {
        specimen.lastFertilized = date
        specimen.careLog.append(CareEvent(kind: .fertilize, date: date))
    }

    /// Eine geplante Mitteilung (Kennung, Zeitpunkt, Text).
    struct PlannedReminder: Equatable {
        let id: String
        let date: Date
        let body: String
    }

    /// Welche Mitteilungen für diese Pflanze geplant werden (Blattkunde-P4, getestet): Gießen mit zwei Nachfragen, Düngen einmal
    /// (nur mit Düngebedarf). Nicht im Garten oder Erinnerungen aus: keine. Alle Kennungen stammen aus `reminderIDs`,
    /// damit Löschen und Neuplanen jede davon wieder entfernt.
    static func plannedReminders(number: Int, displayName: String, inGarden: Bool, remindersOn: Bool, hour: Int,
                                 lastWatered: Date?, waterEveryDays: Int, fertilizeAnchor: Date?, fertilizeEveryDays: Int,
                                 now: Date = .now, calendar: Calendar = .current) -> [PlannedReminder] {
        guard inGarden, remindersOn else { return [] }
        let ids = reminderIDs(number)
        var result: [PlannedReminder] = []
        let dates = reminderDates(lastWatered: lastWatered, everyDays: waterEveryDays, hour: hour, now: now, calendar: calendar)
        for (index, date) in dates.prefix(3).enumerated() {
            let body = index == 0 ? T("rem.water", displayName) : T("rem.water.again", displayName)
            result.append(PlannedReminder(id: ids[index], date: date, body: body))
        }
        if let fertDate = reminderDates(lastWatered: fertilizeAnchor, everyDays: fertilizeEveryDays, hour: hour, now: now,
                                        followUps: 0, calendar: calendar).first {
            result.append(PlannedReminder(id: ids[3], date: fertDate, body: T("rem.fertilize", displayName)))
        }
        return result
    }

    /// Geplante Mitteilungen einer gespeicherten Pflanze.
    static func plannedReminders(for specimen: Specimen, now: Date = .now) -> [PlannedReminder] {
        let defaults = UserDefaults.standard
        return plannedReminders(number: specimen.number, displayName: specimen.displayName, inGarden: specimen.inGarden,
                                remindersOn: defaults.bool(forKey: Household.remindersKey),
                                hour: defaults.object(forKey: Household.reminderHourKey) as? Int ?? 8,
                                lastWatered: specimen.lastWatered, waterEveryDays: specimen.waterEveryDays,
                                fertilizeAnchor: specimen.lastFertilized ?? specimen.createdAt,
                                fertilizeEveryDays: specimen.fertilizeEveryDays, now: now)
    }

    /// Erinnerungen je Pflanze (lokale Mitteilungen, nichts verlässt das Gerät): alte Kennungen entfernen, dann neu planen.
    @MainActor
    static func schedule(for specimen: Specimen) async {
        Reminders.cancel(reminderIDs(specimen.number))
        for reminder in plannedReminders(for: specimen) {
            await Reminders.scheduleOnce(id: reminder.id, at: reminder.date, title: AppRecipe.displayName, body: reminder.body)
        }
    }

    /// Was beim Speichern in den Garten mit den Mitteilungen passiert (Blattkunde-P4):
    /// noch nie gefragt → fragen; eingeschaltet, aber in iOS verboten → Hinweis mit Weg in die Einstellungen;
    /// selbst ausgeschaltet → nichts (die Wahl gilt).
    static func gardenSaveStep(choice: Bool?, promise: Reminders.Promise) -> (ask: Bool, showsHint: Bool) {
        switch choice {
        case nil: return (true, false)
        case true?: return promise == .none ? (false, true) : (promise == .ifAllowed, false)
        case false?: return (false, false)
        }
    }

    /// Beim Garten-Speichern: Mitteilungen erfragen und die Erinnerungen einschalten (vorher waren sie ab Werk aus).
    /// Abgelehnt oder in iOS verboten → Hinweis mit Knopf „Einstellungen öffnen“ (Garten und Profil).
    @MainActor
    static func offerRemindersIfNeeded() async {
        let defaults = UserDefaults.standard
        let choice = defaults.object(forKey: Household.remindersKey) as? Bool
        let step = gardenSaveStep(choice: choice, promise: await ReminderAccess.promise())
        if step.ask {
            let granted = await Reminders.requestPermission()
            defaults.set(granted, forKey: Household.remindersKey)
            defaults.set(!granted, forKey: Household.blockedKey)
        } else if step.showsHint {
            defaults.set(true, forKey: Household.blockedKey)
        }
    }
}

/// Haushalt aus dem Fragebogen (Kinder, Hund, Katze): bestimmt, welche Gift-Felder hervorgehoben werden.
enum Household {
    static let remindersKey = "pflanzen.reminders"
    static let reminderHourKey = "pflanzen.reminderHour"
    /// Mitteilungen in iOS verboten: Garten zeigt einen Hinweis mit Weg in die Einstellungen, bis er geschlossen wird.
    static let blockedKey = "pflanzen.reminders.blocked"

    static var members: [String] { OnboardingStore.load().list("household") }

    static var hasKids: Bool { members.contains("kids") }
    static var hasDog: Bool { members.contains("dog") }
    static var hasCat: Bool { members.contains("cat") }

    /// Giftig für jemanden im Haushalt? (Nur bestätigt giftig; „unbekannt“ siehe `needsCaution`.)
    static func isRisk(_ tox: Toxicity, members: [String] = members) -> Bool {
        (members.contains("kids") && tox.humans.isHarmful)
            || (members.contains("dog") && tox.dogs.isHarmful)
            || (members.contains("cat") && tox.cats.isHarmful)
    }

    /// Vorsicht für den Haushalt: giftig ODER unbekannt für jemanden, der im Haushalt lebt (Prüfung 22.12., Blattkunde-P1).
    /// „Unbekannt“ heißt nie „harmlos“ – darum zählt es für Filter und Hervorhebung mit.
    static func needsCaution(_ tox: Toxicity, members: [String] = members) -> Bool {
        func flag(_ level: ToxicLevel) -> Bool { level.isHarmful || level == .unknown }
        return (members.contains("kids") && flag(tox.humans))
            || (members.contains("dog") && flag(tox.dogs))
            || (members.contains("cat") && flag(tox.cats))
    }

    /// Kopfzeile des Giftbands: wer betroffen ist; wer im Haushalt lebt, steht zuerst.
    static func warningTitle(_ tox: Toxicity, members: [String] = members) -> String? {
        var entries: [(id: String, name: String, harmful: Bool)] = [
            ("cat", T("tox.cat"), tox.cats.isHarmful),
            ("dog", T("tox.dog"), tox.dogs.isHarmful),
            ("kids", T("tox.humans"), tox.humans.isHarmful)
        ].filter { $0.harmful }
        guard !entries.isEmpty else { return nil }
        entries.sort { members.contains($0.id) && !members.contains($1.id) }
        return T("tox.band.title", ListFormatter.localizedString(byJoining: entries.map { $0.name }))
    }

    /// Zweite Zeile für den Haushalt: wen es betrifft, oder für wen die Einstufung unbekannt ist.
    static func householdLine(_ tox: Toxicity, members: [String] = members) -> String? {
        let pairs: [(id: String, name: String, level: ToxicLevel)] = [
            ("kids", T("tox.kids"), tox.humans), ("cat", T("tox.cat.short"), tox.cats), ("dog", T("tox.dog.short"), tox.dogs)
        ].filter { members.contains($0.id) }
        let harmful = pairs.filter { $0.level.isHarmful }.map { $0.name }
        let unknown = pairs.filter { $0.level == .unknown }.map { $0.name }
        if !harmful.isEmpty { return T("tox.household.harmful", ListFormatter.localizedString(byJoining: harmful)) }
        if !unknown.isEmpty { return T("tox.household.unknown", ListFormatter.localizedString(byJoining: unknown)) }
        return nil
    }
}

extension ToxicLevel {
    /// Leicht giftig oder giftig.
    var isHarmful: Bool { self == .mild || self == .toxic }

    var label: String {
        switch self {
        case .safe: return T("tox.level.safe")
        case .mild: return T("tox.level.mild")
        case .toxic: return T("tox.level.toxic")
        case .unknown: return T("tox.level.unknown")
        }
    }
}

/// Fortlaufende Belegnummern („0042“).
enum Ledger {
    static func format(_ number: Int) -> String { String(format: "%04d", max(number, 0)) }

    static func nextNumber(existing: [Int]) -> Int { (existing.max() ?? 0) + 1 }
}

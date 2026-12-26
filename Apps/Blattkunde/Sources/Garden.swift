import Foundation
import PhotoCore
import SwiftData
import UserNotifications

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

    /// Wasserstand auf dem Foto (0 = ganz grau, 1 = ganz farbig). EINE Regel für alle Seiten: Es zählt nur, wie viele Tage bis zum
    /// nächsten Gießen bleiben, nie der Abstand. Gleiche Resttage = gleiche Höhe. Je Tag 10 Prozent, ab sieben Tagen ganz farbig;
    /// am Gießtag selbst immer ganz farbig. Ohne Gießplan gibt es keinen Stand (`nil`): volles Foto ohne Linie.
    static func waterLevel(daysLeft: Int?, wateredToday: Bool) -> Double? {
        guard let daysLeft else { return nil }
        if wateredToday { return 1 }
        if daysLeft <= 0 { return 0 }
        return min(1, 0.3 + 0.1 * Double(daysLeft))
    }

    static func waterLevel(for specimen: Specimen, now: Date = .now, calendar: Calendar = .current) -> Double? {
        waterLevel(daysLeft: daysUntilDue(specimen, now: now), wateredToday: wateredToday(specimen, now: now, calendar: calendar))
    }

    static func wateredToday(_ specimen: Specimen, now: Date = .now, calendar: Calendar = .current) -> Bool {
        specimen.lastWatered.map { calendar.isDate($0, inSameDayAs: now) } ?? false
    }

    /// Was unter dem Namen auf dem Foto steht: am Gießtag „gegossen“, sonst der nächste Gießtag. `short` = schmale Spalte: „heute“ statt
    /// „seit 3 Tagen fällig“.
    static func dayText(for specimen: Specimen, short: Bool = false, now: Date = .now) -> String {
        guard let days = daysUntilDue(specimen, now: now) else { return T("water.noplan") }
        if wateredToday(specimen, now: now) { return T("water.done") }
        if short, days <= 0 { return T("water.today") }
        return dueLabel(for: specimen, now: now)
    }

    /// „Zuletzt vor 7 Tagen gegossen“; `nil`, solange noch nie oder erst heute gegossen wurde.
    static func lastWateredText(for specimen: Specimen, now: Date = .now, calendar: Calendar = .current) -> String? {
        guard let last = specimen.lastWatered else { return nil }
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: last), to: calendar.startOfDay(for: now)).day ?? 0
        return days > 0 ? TN("water.last", days, days) : nil
    }

    /// Düngen steht nur beim Foto, wenn es heute (oder schon länger) an der Reihe ist; die Winterpause gilt auch hier.
    static func needsFeeding(_ specimen: Specimen, now: Date = .now, calendar: Calendar = .current) -> Bool {
        guard specimen.inGarden, let due = fertilizeDue(anchor: specimen.fertilizeAnchor, everyDays: specimen.fertilizeEveryDays,
                                                        winterPause: specimen.pausesFeedingInWinter, now: now, calendar: calendar) else { return false }
        return calendar.startOfDay(for: due) <= calendar.startOfDay(for: now)
    }

    /// Der nächste Gießtag nach heute mit allen Pflanzen, die dann dran sind.
    static func nextUp(_ plants: [Specimen], now: Date = .now, calendar: Calendar = .current) -> (day: Date, plants: [Specimen])? {
        let upcoming = plants.compactMap { plant in daysUntilDue(plant, now: now).map { (plant, $0) } }.filter { $0.1 > 0 }
        guard let first = upcoming.map({ $0.1 }).min(),
              let day = calendar.date(byAdding: .day, value: first, to: calendar.startOfDay(for: now)) else { return nil }
        return (day, upcoming.filter { $0.1 == first }.map { $0.0 })
    }

    /// Länder der Südhalbkugel, in denen der Winter von Mai bis August dauert.
    static let southernRegions: Set<String> = ["AR", "AU", "BO", "BW", "CL", "LS", "MZ", "NA", "NZ", "PY", "SZ", "UY", "ZA", "ZW"]

    /// Ruhezeit der meisten Pflanzen: November bis Februar, auf der Südhalbkugel Mai bis August. Dann schlägt die App kein Düngen vor
    /// (RHS: düngen von März bis Oktober, im Winter höchstens einmal im Monat).
    static func isWinter(_ date: Date, region: String = AppLanguage.region, calendar: Calendar = .current) -> Bool {
        let month = calendar.component(.month, from: date)
        return southernRegions.contains(region) ? (5...8).contains(month) : (month >= 11 || month <= 2)
    }

    /// Nächster Düngetag. Fällt er (oder heute) in die Winterpause, ist es der erste Tag danach. Lag er davor und der Winter ist
    /// vorbei, zählt der erste Frühlingstag (nicht „seit 140 Tagen fällig“).
    static func fertilizeDue(anchor: Date, everyDays: Int, winterPause: Bool, now: Date = .now,
                             region: String = AppLanguage.region, calendar: Calendar = .current) -> Date? {
        guard let due = nextDue(lastWatered: anchor, everyDays: everyDays, calendar: calendar) else { return nil }
        guard winterPause else { return due }
        func winter(_ date: Date) -> Bool { isWinter(date, region: region, calendar: calendar) }
        let day = max(due, calendar.startOfDay(for: now))
        let month = calendar.date(from: calendar.dateComponents([.year, .month], from: day)) ?? day
        if winter(day) {
            return (1...6).compactMap { calendar.date(byAdding: .month, value: $0, to: month) }.first { !winter($0) } ?? due
        }
        // Beginn der laufenden Düngezeit: der erste Monat nach dem letzten Winter.
        let months = (0...11).compactMap { calendar.date(byAdding: .month, value: -$0, to: month) }
        guard let start = months.first(where: { candidate in
            calendar.date(byAdding: .month, value: -1, to: candidate).map(winter) ?? false
        }) else { return due }
        return max(due, start)
    }

    /// Nächstes Düngen (Blattkunde-P7): Pflanzen ohne Düngebedarf sind nie „fällig“; im Winter steht, ab wann es weitergeht.
    static func fertilizeLabel(anchor: Date, everyDays: Int, winterPause: Bool, now: Date = .now) -> String {
        guard everyDays > 0 else { return T("fertilize.none") }
        guard let due = fertilizeDue(anchor: anchor, everyDays: everyDays, winterPause: winterPause, now: now) else { return "–" }
        if due != nextDue(lastWatered: anchor, everyDays: everyDays), due > now {
            return T("fertilize.pause", due.formatted(.dateTime.day().month(.wide).locale(PlantLanguage.locale)))
        }
        return dayLabel(due, now: now)
    }

    static func fertilizeLabel(for specimen: Specimen, now: Date = .now) -> String {
        fertilizeLabel(anchor: specimen.fertilizeAnchor, everyDays: specimen.fertilizeEveryDays,
                       winterPause: specimen.pausesFeedingInWinter, now: now)
    }

    /// Text für die Spalte „Gießen“ einer Pflanze; ohne Abstand „kein Gießplan“.
    static func dueLabel(for specimen: Specimen, now: Date = .now) -> String {
        guard specimen.waterEveryDays > 0 else { return T("water.noplan") }
        return dueLabel(lastWatered: specimen.waterAnchor, everyDays: specimen.waterEveryDays, now: now)
    }

    static func daysUntilDue(_ specimen: Specimen, now: Date = .now) -> Int? {
        daysUntilDue(lastWatered: specimen.waterAnchor, everyDays: specimen.waterEveryDays, now: now)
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

    /// Kurzer Text für „Gießen“: überfällig (seit wann), heute, morgen, „in 3 Tagen“ oder das Datum.
    static func dueLabel(lastWatered: Date?, everyDays: Int, now: Date = .now) -> String {
        guard let due = nextDue(lastWatered: lastWatered, everyDays: everyDays) else { return "–" }
        return dayLabel(due, now: now)
    }

    private static func dayLabel(_ due: Date, now: Date) -> String {
        let calendar = Calendar.current
        guard let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: due).day else { return "–" }
        if days == -1 { return T("water.overdue.one") }
        if days < -1 { return T("water.overdue", -days) }
        if days == 0 { return T("water.today") }
        if days == 1 { return T("water.tomorrow") }
        if days < 14 { return T("water.in", days) }
        return due.formatted(.dateTime.day().month(.abbreviated).locale(PlantLanguage.locale))
    }

    /// Zeitpunkte der Gieß-Erinnerung (Blattkunde-P4): am Fälligkeitstag zur gewählten Stunde; ist das schon vorbei
    /// (überfällig oder heute zu spät), zum nächsten möglichen Termin. Danach bis zu zwei tägliche Nachfragen, bis „gegossen“.
    static func reminderDates(lastWatered: Date?, everyDays: Int, hour: Int, now: Date = .now, followUps: Int = 2,
                              calendar: Calendar = .current, due fixedDue: Date? = nil) -> [Date] {
        guard let due = fixedDue ?? nextDue(lastWatered: lastWatered, everyDays: everyDays, calendar: calendar),
              var first = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: due) else { return [] }
        if first <= now {
            let todayAt = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: now) ?? now
            first = todayAt > now ? todayAt : (calendar.date(byAdding: .day, value: 1, to: todayAt) ?? todayAt)
        }
        return (0...max(followUps, 0)).compactMap { calendar.date(byAdding: .day, value: $0, to: first) }
    }

    /// Höchstens so viele Tage werden vorgemerkt. iOS behält nur 64 geplante Mitteilungen je App; so bleibt Platz für
    /// Nachkontrollen und den Hinweis zum Gratis-Test. Bei jedem Öffnen der App wird neu geplant.
    static let maxReminderDays = 40
    static let reminderIDs = (0..<maxReminderDays).map { "pflanzen.day.\($0)" }

    /// Gartenpflanzen, die heute (oder überfällig) gegossen werden wollen (Start „Heute“, Blattkunde-P3).
    static func dueToday(_ plants: [Specimen], now: Date = .now) -> [Specimen] {
        plants.filter { $0.inGarden && (daysUntilDue($0, now: now) ?? 999) <= 0 }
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

    /// Eintrag zurücknehmen (versehentlich abgehakt): Der letzte Termin gilt wieder, der Plan stimmt wie vorher.
    @MainActor
    static func remove(_ event: CareEvent, from specimen: Specimen) {
        var log = specimen.careLog
        guard let index = log.firstIndex(of: event) else { return }
        log.remove(at: index)
        specimen.careLog = log
        let latest = log.filter { $0.kind == event.kind }.map(\.date).max()
        switch event.kind {
        case .water: specimen.lastWatered = latest
        case .fertilize: specimen.lastFertilized = latest
        }
    }

    /// Das jüngste Gießen oder Düngen zurücknehmen.
    @MainActor
    static func undoLast(_ kind: CareEvent.Kind, _ specimen: Specimen) {
        if let last = specimen.careLog.first(where: { $0.kind == kind }) { remove(last, from: specimen) }
    }

    /// Was eine Pflanze zum Planen der Mitteilungen braucht.
    struct ReminderPlant: Equatable {
        var name: String
        var waterAnchor: Date
        var waterEveryDays: Int
        var fertilizeAnchor: Date
        var fertilizeEveryDays: Int
        var winterPause = false
    }

    /// Eine geplante Mitteilung (Kennung, Zeitpunkt, Text).
    struct PlannedReminder: Equatable {
        let id: String
        let date: Date
        let body: String
    }

    /// Höchstens EINE Mitteilung am Tag für den ganzen Garten (Blattkunde-P4): Gießen am Fälligkeitstag, danach bis zu zwei tägliche
    /// Nachfragen; Düngen einmal am Düngetag. So klingelt es bei zehn Pflanzen nicht zehnmal.
    static func plannedReminders(_ plants: [ReminderPlant], hour: Int, now: Date = .now, region: String = AppLanguage.region,
                                 calendar: Calendar = .current) -> [PlannedReminder] {
        var water: [Date: [String]] = [:]
        var again: [Date: [String]] = [:]
        var feed: [Date: [String]] = [:]
        for plant in plants {
            let dates = reminderDates(lastWatered: plant.waterAnchor, everyDays: plant.waterEveryDays, hour: hour, now: now, calendar: calendar)
            for (index, date) in dates.enumerated() {
                if index == 0 { water[date, default: []].append(plant.name) } else { again[date, default: []].append(plant.name) }
            }
            if let due = fertilizeDue(anchor: plant.fertilizeAnchor, everyDays: plant.fertilizeEveryDays, winterPause: plant.winterPause,
                                      now: now, region: region, calendar: calendar),
               let date = reminderDates(lastWatered: due, everyDays: 0, hour: hour, now: now, followUps: 0, calendar: calendar, due: due).first {
                feed[date, default: []].append(plant.name)
            }
        }
        let days = Set(water.keys).union(again.keys).union(feed.keys).sorted().prefix(maxReminderDays)
        return days.enumerated().map { index, date in
            PlannedReminder(id: reminderIDs[index], date: date,
                            body: reminderText(water: water[date] ?? [], again: again[date] ?? [], feed: feed[date] ?? []))
        }
    }

    /// Text der Tages-Mitteilung: bei einer Pflanze ein ganzer Satz, bei mehreren kurze Listen.
    static func reminderText(water: [String], again: [String], feed: [String]) -> String {
        if water.count + again.count + feed.count == 1 {
            if let name = water.first { return T("rem.water", name) }
            if let name = again.first { return T("rem.water.again", name) }
            if let name = feed.first { return T("rem.fertilize", name) }
        }
        var lines: [String] = []
        if !water.isEmpty { lines.append(T("rem.day.water", shortList(water))) }
        if !again.isEmpty { lines.append(T("rem.day.again", shortList(again))) }
        if !feed.isEmpty { lines.append(T("rem.day.fertilize", shortList(feed))) }
        return lines.joined(separator: " ")
    }

    /// „Farn, Basilikum, Zitronenbaum +2“: höchstens drei Namen.
    static func shortList(_ names: [String]) -> String {
        guard names.count > 3 else { return PlantLanguage.list(names) }
        return names.prefix(3).joined(separator: ", ") + " +\(names.count - 3)"
    }

    /// Zählt die Planungen: Startet eine neue, hört die ältere auf (sonst blieben veraltete Mitteilungen stehen).
    @MainActor private static var planning = 0

    @MainActor
    static func cancelAllReminders(cases: [DoctorCase] = []) {
        planning += 1
        let ids = reminderIDs + cases.map { DoctorCase.reminderID($0.number) }
        Reminders.cancel(ids)
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: ids)
    }

    /// Alle Gieß- und Düngeerinnerungen aus dem Bestand neu planen (lokale Mitteilungen, nichts verlässt das Gerät).
    @MainActor
    static func scheduleAll(context: ModelContext) async {
        cancelAllReminders()
        let mine = planning
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: Household.remindersKey) else { return }
        let hour = defaults.object(forKey: Household.reminderHourKey) as? Int ?? 8
        let plants = ((try? context.fetch(FetchDescriptor<Specimen>())) ?? []).filter(\.inGarden).map { plant in
            ReminderPlant(name: plant.displayName, waterAnchor: plant.waterAnchor, waterEveryDays: plant.waterEveryDays,
                          fertilizeAnchor: plant.fertilizeAnchor, fertilizeEveryDays: plant.fertilizeEveryDays,
                          winterPause: plant.pausesFeedingInWinter)
        }
        for reminder in plannedReminders(plants, hour: hour) {
            guard mine == planning else { return }
            await Reminders.scheduleOnce(id: reminder.id, at: reminder.date, title: AppRecipe.displayName, body: reminder.body)
        }
    }

    /// Nachkontrolle eines Falls neu vormerken (18 Uhr am Kontrolltag); geschlossen oder schon vorbei: keine.
    @MainActor
    static func scheduleRecheck(_ item: DoctorCase) async {
        let id = DoctorCase.reminderID(item.number)
        Reminders.cancel([id])
        guard item.isOpen, let day = item.recheckAt,
              let date = Calendar.current.date(bySettingHour: 18, minute: 0, second: 0, of: day) else { return }
        let name = item.diagnosis?.shownName ?? T("plant.generic")
        await Reminders.scheduleOnce(id: id, at: date, title: AppRecipe.displayName, body: T("rem.recheck", name))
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
    /// Zählt jede Änderung des Haushalts mit, damit offene Seiten ihre Gift-Hinweise sofort neu zeichnen.
    static let revisionKey = "pflanzen.household.revision"

    /// Alle eigenen Einstellungen löschen („Alle Daten löschen“). Die Sprache bleibt: Sie ist keine Angabe über den Haushalt.
    static func eraseSettings(defaults: UserDefaults = .standard) {
        for key in [remindersKey, reminderHourKey, blockedKey, revisionKey] { defaults.removeObject(forKey: key) }
    }

    /// Lebt jemand im Haushalt, für den Gift-Hinweise zählen?
    static var hasMembers: Bool { hasKids || hasDog || hasCat }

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

    /// Ganze Sätze, je Stufe einer: „giftig für Katze und Hund“, „leicht giftig für Kinder“. Die Stufen werden nie vermischt;
    /// wer im Haushalt lebt, steht zuerst.
    static func statements(_ tox: Toxicity, members: [String] = members) -> [(level: ToxicLevel, text: String)] {
        let entries: [(id: String, name: String, level: ToxicLevel)] = [
            ("cat", T("tox.cat"), tox.cats), ("dog", T("tox.dog"), tox.dogs), ("kids", T("tox.humans"), tox.humans)
        ]
        let sorted = entries.filter { members.contains($0.id) } + entries.filter { !members.contains($0.id) }
        return [(ToxicLevel.toxic, "tox.band.title"), (ToxicLevel.mild, "tox.band.mild")].compactMap { level, key in
            let names = sorted.filter { $0.level == level }.map { $0.name }
            return names.isEmpty ? nil : (level: level, text: T(key, PlantLanguage.list(names)))
        }
    }

    /// Zweite Zeile für den Haushalt: wen es betrifft, oder für wen die Einstufung unbekannt ist.
    static func householdLine(_ tox: Toxicity, members: [String] = members) -> String? {
        let pairs: [(id: String, name: String, level: ToxicLevel)] = [
            ("kids", T("tox.kids"), tox.humans), ("cat", T("tox.cat.short"), tox.cats), ("dog", T("tox.dog.short"), tox.dogs)
        ].filter { members.contains($0.id) }
        let harmful = pairs.filter { $0.level.isHarmful }.map { $0.name }
        let unknown = pairs.filter { $0.level == .unknown }.map { $0.name }
        if !harmful.isEmpty { return T("tox.household.harmful", PlantLanguage.list(harmful)) }
        if !unknown.isEmpty { return T("tox.household.unknown", PlantLanguage.list(unknown)) }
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

extension Toxicity {
    /// Schlimmste Einstufung über alle drei Gruppen, für das kleine Schild auf den Fotos. „Unbekannt“ wiegt schwerer als „ungiftig“;
    /// steht neben einer leichten Einstufung noch etwas Unbekanntes, sagt das Schild beides (`shieldText`).
    var worst: ToxicLevel {
        let all = [humans, dogs, cats]
        return [ToxicLevel.toxic, .mild, .unknown].first { all.contains($0) } ?? .safe
    }

    var shieldText: String {
        worst == .mild && [humans, dogs, cats].contains(.unknown) ? T("tox.level.mild.partly") : worst.label
    }
}

/// Kopf des Profils: was im Garten den eigenen Haushalt betrifft. Gezählt wird nach dem Schild der Pflanze, damit Zahl und Fotos
/// dasselbe sagen; „unbekannt“ wird nie verschwiegen.
struct HouseholdCheck {
    let title: String
    let detail: String?
    /// Betroffene Pflanzen, die schlimmsten zuerst; danach die mit unbekannter Einstufung.
    let plants: [Specimen]

    init(garden: [Specimen], members: [String] = Household.members) {
        guard members.contains(where: { ["kids", "dog", "cat"].contains($0) }) else {
            title = T("q.household.title"); detail = nil; plants = []
            return
        }
        guard !garden.isEmpty else {
            title = T("tab.profile"); detail = nil; plants = []
            return
        }
        func tox(_ plant: Specimen) -> Toxicity { plant.analysis?.shownToxicity ?? .unknown }
        let harmful = garden.filter { Household.isRisk(tox($0), members: members) }
        let toxic = harmful.filter { tox($0).worst == .toxic }
        let mild = harmful.filter { tox($0).worst != .toxic }
        let unknown = garden.filter { !Household.isRisk(tox($0), members: members) && Household.needsCaution(tox($0), members: members) }
        plants = toxic + mild + unknown
        if !toxic.isEmpty {
            title = TN("profile.toxic", toxic.count, toxic.count)
        } else if !mild.isEmpty {
            title = TN("profile.mild", mild.count, mild.count)
        } else if !unknown.isEmpty {
            title = TN("profile.unknown", unknown.count, unknown.count)
        } else {
            title = T("profile.clear")
        }
        let affected = [("cat", "tox.cat.short"), ("dog", "tox.dog.short"), ("kids", "tox.kids")].filter { id, _ in
            members.contains(id) && harmful.contains { Household.isRisk(tox($0), members: [id]) }
        }.map { T($0.1) }
        detail = affected.isEmpty ? nil : T("tox.household.harmful", PlantLanguage.list(affected))
    }
}

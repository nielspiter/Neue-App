import Foundation
import SwiftData
import UserNotifications
import PhotoCore

/// Alle Erinnerungen der App an einer Stelle, nur lokal auf dem iPhone. `refresh` ersetzt jedes Mal die ganze Planung,
/// so passen Namen, Termine und Sprache immer zum heutigen Stand und Gelöschtes meldet sich nicht mehr.
enum CareReminders {
    static let prefix = "pfote."
    static let weeklyKey = "pfote.reminder"
    static let checkupKey = "pfote.reminder.checkup"
    static let monthlyKey = "pfote.reminder.monthly"

    struct PetFacts: Equatable {
        var id: UUID
        var name: String
        var nextCheckup: Date?
        var nextMonthly: Date
        /// Impfungen, Wurmkuren und Termine mit eingeschalteter Erinnerung.
        var dates: [CareDate] = []
    }

    struct FollowUp: Equatable {
        var id: UUID
        var petName: String
        var place: String
        var date: Date
    }

    struct Planned: Equatable {
        var id: String
        var date: Date
        var body: String
    }

    /// Überfälliges wird in festen Abständen wiederholt, gerechnet ab dem Tag der Fälligkeit: So verschiebt sich nichts, wenn die App
    /// zwischendurch geöffnet wird, und niemand bekommt jeden Tag dieselbe Mitteilung. Drei Wiederholungen sind im Voraus geplant.
    private static func overdue(_ due: Date, every days: Int, hour: Int, now: Date, calendar: Calendar) -> [Date] {
        guard let first = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: due), first <= now else { return [] }
        let gone = calendar.dateComponents([.day], from: first, to: now).day ?? 0
        let next = (gone / days + 1) * days
        return (0..<3).compactMap { calendar.date(byAdding: .day, value: next + $0 * days, to: first) }.filter { $0 > now }
    }

    /// Reine Planung ohne iOS: nur Zeitpunkte in der Zukunft.
    static func plan(pets: [PetFacts], followUps: [FollowUp], checkup: Bool, monthly: Bool,
                     now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [Planned] {
        func at(_ hour: Int, _ date: Date) -> Date? {
            calendar.date(bySettingHour: hour, minute: 0, second: 0, of: date).flatMap { $0 > now ? $0 : nil }
        }
        var out: [Planned] = []
        for item in followUps {
            if let date = at(18, item.date) {
                out.append(Planned(id: "\(prefix)followup.\(item.id.uuidString)", date: date, body: T("rem.followup", item.petName, item.place)))
            }
        }
        for pet in pets {
            func add(_ kind: String, due: Date, hour: Int, every days: Int, body: String) {
                let id = "\(prefix)\(kind).\(pet.id.uuidString)"
                if let date = at(hour, due) { return out.append(Planned(id: id, date: date, body: body)) }
                for (index, date) in overdue(due, every: days, hour: hour, now: now, calendar: calendar).enumerated() {
                    out.append(Planned(id: index == 0 ? id : "\(id).\(index + 1)", date: date, body: body))
                }
            }
            if checkup {
                if let next = pet.nextCheckup {
                    add("checkup", due: next, hour: 10, every: 14, body: T("rem.checkup", pet.name))
                } else {
                    // Letzte Vorsorge unbekannt: nach dem Datum fragen, statt still nichts zu tun.
                    add("checkup", due: pet.nextMonthly, hour: 10, every: 30, body: T("rem.checkup.unknown", pet.name))
                }
            }
            if monthly { add("monthly", due: pet.nextMonthly, hour: 18, every: 7, body: T("rem.monthly", pet.name)) }
            for entry in pet.dates where entry.reminds {
                guard let next = entry.next else { continue }
                // Am Tag davor um zehn; ist der schon vorbei, am Tag selbst um acht. Danach kommt nichts mehr, der Termin ist vorbei.
                let before = calendar.date(byAdding: .day, value: -1, to: next).flatMap { at(10, $0) }
                guard let date = before ?? at(8, next) else { continue }
                out.append(Planned(id: "\(prefix)date.\(entry.id.uuidString)", date: date, body: T("rem.date", pet.name, entry.title, Dates.medium(next))))
            }
        }
        return out.sorted { $0.date < $1.date }
    }

    /// Nur lebende Tiere: Für ein verstorbenes kommt nie wieder eine Mitteilung.
    static func facts(_ pets: [Pet]) -> [PetFacts] {
        pets.filter { !$0.hasPassed }.map {
            PetFacts(id: $0.id, name: $0.name, nextCheckup: Triage.nextCheckup(last: $0.lastCheckup, ageGroup: $0.ageGroup),
                     nextMonthly: MonthlyCheck.nextDue($0.checkIns, petCreated: $0.createdAt), dates: $0.careDates)
        }
    }

    @MainActor private static var generation = 0

    /// Plant alles neu. Fragt nie nach Erlaubnis; ohne Erlaubnis zeigt iOS nichts.
    @MainActor
    static func refresh(_ context: ModelContext) {
        generation += 1
        let mine = generation
        let pets = (try? context.fetch(FetchDescriptor<Pet>())) ?? []
        let checks = (try? context.fetch(FetchDescriptor<HealthCheck>())) ?? []
        let defaults = UserDefaults.standard
        let facts = Self.facts(pets)
        let followUps = checks.compactMap { check -> FollowUp? in
            guard check.wantsReminder, !check.followUpDone, !check.superseded, !check.isResting, let date = check.followUpDate else { return nil }
            let owner = pets.first { $0.id == check.petID }
            let place = Spots.areaName(check.area, owner?.species ?? .other)
            return FollowUp(id: check.id, petName: owner?.name ?? check.petName, place: place, date: date)
        }
        let planned = plan(pets: facts, followUps: followUps, checkup: defaults.bool(forKey: checkupKey), monthly: defaults.bool(forKey: monthlyKey))
        let weekly = defaults.bool(forKey: weeklyKey) && !facts.isEmpty
        let weeklyBody = T("rem.weekly")
        Task { @MainActor in
            await clearPending()
            guard mine == generation else { return }
            // iOS hält höchstens 64 geplante Mitteilungen je App.
            for item in planned.prefix(50) {
                await Reminders.scheduleOnce(id: item.id, at: item.date, title: "Pfotencheck", body: item.body)
            }
            // Sonntag, 10 Uhr: kurzer Rundum-Blick.
            if weekly { await Reminders.scheduleWeekly(id: "\(prefix)weekly", weekday: 1, hour: 10, title: "Pfotencheck", body: weeklyBody) }
        }
    }

    private static func clearPending() async {
        let ids = await UNUserNotificationCenter.current().pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(prefix) }
        Reminders.cancel(ids)
    }

    /// Schon zugestellte Mitteilungen zu diesem Tier verschwinden aus der Mitteilungszentrale.
    @MainActor
    static func removeDelivered(for pet: Pet, context: ModelContext) {
        let checks = ((try? context.fetch(FetchDescriptor<HealthCheck>())) ?? []).filter { $0.petID == pet.id }
        let ids = [pet.id.uuidString] + checks.map { $0.id.uuidString } + pet.careDates.map { $0.id.uuidString }
        Task {
            let center = UNUserNotificationCenter.current()
            let shown = await center.deliveredNotifications().map(\.request.identifier).filter { key in ids.contains { key.contains($0) } }
            center.removeDeliveredNotifications(withIdentifiers: shown)
        }
    }

    /// Beim Löschen aller Daten: auch schon zugestellte Mitteilungen mit dem Namen des Tiers verschwinden.
    @MainActor
    static func removeAll() {
        generation += 1
        [weeklyKey, checkupKey, monthlyKey].forEach { UserDefaults.standard.removeObject(forKey: $0) }
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        Task { await clearPending() }
    }
}

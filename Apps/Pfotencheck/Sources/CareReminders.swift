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

    /// Reine Planung ohne iOS: nur Zeitpunkte in der Zukunft.
    static func plan(pets: [PetFacts], followUps: [FollowUp], checkup: Bool, monthly: Bool,
                     now: Date = .now, calendar: Calendar = .current) -> [Planned] {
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
            if checkup, let next = pet.nextCheckup, let date = at(10, next) {
                out.append(Planned(id: "\(prefix)checkup.\(pet.id.uuidString)", date: date, body: T("rem.checkup", pet.name)))
            }
            if monthly, let date = at(18, pet.nextMonthly) {
                out.append(Planned(id: "\(prefix)monthly.\(pet.id.uuidString)", date: date, body: T("rem.monthly", pet.name)))
            }
        }
        return out.sorted { $0.date < $1.date }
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
        let facts = pets.map {
            PetFacts(id: $0.id, name: $0.name, nextCheckup: Triage.nextCheckup(last: $0.lastCheckup, ageGroup: $0.ageGroup),
                     nextMonthly: MonthlyCheck.nextDue($0.checkIns, petCreated: $0.createdAt))
        }
        let followUps = checks.compactMap { check -> FollowUp? in
            guard check.wantsReminder, !check.followUpDone, !check.superseded, let date = check.followUpDate else { return nil }
            let owner = pets.first { $0.id == check.petID }
            let place = Spots.areaName(check.area, owner?.species ?? .other)
            return FollowUp(id: check.id, petName: owner?.name ?? check.petName, place: place, date: date)
        }
        let planned = plan(pets: facts, followUps: followUps, checkup: defaults.bool(forKey: checkupKey), monthly: defaults.bool(forKey: monthlyKey))
        let weekly = defaults.bool(forKey: weeklyKey) && !pets.isEmpty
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

    /// Beim Löschen aller Daten: auch schon zugestellte Mitteilungen mit dem Namen des Tiers verschwinden.
    @MainActor
    static func removeAll() {
        generation += 1
        [weeklyKey, checkupKey, monthlyKey].forEach { UserDefaults.standard.removeObject(forKey: $0) }
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        Task { await clearPending() }
    }
}

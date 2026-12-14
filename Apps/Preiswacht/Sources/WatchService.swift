import Foundation
import SwiftData
import PhotoCore

/// Prüft die Wachen: lädt die gespeicherten Produktseiten (höchstens stündlich je Seite), trägt Preise ein und meldet Treffer.
@MainActor
enum WatchService {
    static let notifyPrefix = "preis."

    /// Alle fälligen Wachen prüfen. `force` ignoriert die Stunden-Grenze (Knopf „Jetzt prüfen“ bei einer einzelnen Wache).
    @discardableResult
    static func checkAll(_ watches: [Watch], force: Bool = false, fetcher: PriceFetcher = PriceFetcher()) async -> Int {
        var found = 0
        for w in watches where !w.archived && w.url != nil && (force || PriceRules.isDue(lastCheck: w.lastCheck)) {
            if await check(w, fetcher: fetcher) { found += 1 }
        }
        return found
    }

    /// Eine Wache prüfen. Gibt `true` zurück, wenn ein Preis gelesen wurde.
    @discardableResult
    static func check(_ watch: Watch, fetcher: PriceFetcher = PriceFetcher()) async -> Bool {
        guard let url = watch.url else { return false }
        watch.lastCheck = Date()
        do {
            let found = try await fetcher.fetch(url)
            watch.lastError = ""
            if let cur = found.currency, cur.count == 3 { watch.currency = cur.uppercased() }
            if watch.title.isEmpty, let t = found.title { watch.title = t }
            // Versand nur übernehmen, wenn der Nutzer keinen eingetragen hat.
            if watch.shipping == nil, let ship = found.shipping { watch.shipping = ship }
            // Gleicher Preis wie zuletzt: kein neuer Messpunkt, damit die Treppe nur echte Stufen zeigt.
            if watch.current.map({ abs($0 - found.price) > 0.004 }) ?? true {
                watch.add(price: found.price, source: .web)
            }
            await notifyIfNeeded(watch, price: found.price)
            return true
        } catch let f as PriceFetcher.Failure {
            watch.lastError = f == .noPrice ? "noPrice" : f == .blocked ? "blocked" : "network"
            return false
        } catch {
            watch.lastError = "network"
            return false
        }
    }

    static func notifyIfNeeded(_ watch: Watch, price: Double) async {
        guard let alert = PriceRules.alert(for: watch, newPrice: price) else { return }
        watch.notifiedPrice = price
        guard UserDefaults.standard.object(forKey: Prefs.alarmsKey) as? Bool ?? true, await Reminders.isAuthorized() else { return }
        let body: String
        switch alert {
        case .reached(let p):
            body = T("alarm.reached", p.money(watch.currency), watch.displayShop)
        case .droppedAfterPurchase(let p, let saving):
            body = T("alarm.after", p.money(watch.currency), saving.money(watch.currency))
        }
        await Reminders.scheduleOnce(id: notifyPrefix + watch.uuid.uuidString + "." + String(Int(price * 100)),
                                     at: Date().addingTimeInterval(2), title: watch.title, body: body)
    }

    /// Erinnerung zwei Tage vor Ende der Nachkauf-Frist (P6).
    static func planDeadlines(_ watches: [Watch]) async {
        let ids = watches.map { notifyPrefix + "frist." + $0.uuid.uuidString }
        Reminders.cancel(ids)
        guard UserDefaults.standard.object(forKey: Prefs.alarmsKey) as? Bool ?? true, await Reminders.isAuthorized() else { return }
        let cal = Calendar.current
        for w in watches where w.isPurchased && !w.archived {
            guard let d = w.deadline, let at = cal.date(byAdding: .day, value: -2, to: cal.startOfDay(for: d)),
                  let when = cal.date(bySettingHour: 10, minute: 0, second: 0, of: at), when > Date() else { continue }
            await Reminders.scheduleOnce(id: notifyPrefix + "frist." + w.uuid.uuidString, at: when,
                                         title: w.title, body: T("alarm.deadline", d.shortDay))
        }
    }

    /// Hintergrundprüfung (BGAppRefresh): eigener Speicher-Zugang, weil sie ohne Oberfläche läuft.
    static func backgroundRefresh(container: ModelContainer) async {
        let context = container.mainContext
        let watches = (try? context.fetch(FetchDescriptor<Watch>())) ?? []
        await checkAll(watches)
        try? context.save()
    }
}

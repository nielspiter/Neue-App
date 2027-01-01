import Foundation
import SwiftData
import UserNotifications
import PhotoCore

/// Mitteilungen des iPhones, hinter einer kleinen Schnittstelle, damit Tests die Zustellung mitzählen können.
protocol AlertCenter: Sendable {
    func isAuthorized() async -> Bool
    /// Sofort zustellen. `true` erst, wenn iOS die Mitteilung angenommen hat.
    func deliver(id: String, title: String, body: String) async -> Bool
    func schedule(id: String, at date: Date, title: String, body: String) async
    /// Alle geplanten Mitteilungen, deren Kennung so beginnt, zurücknehmen.
    func removePending(prefix: String) async
}

struct SystemAlertCenter: AlertCenter {
    func isAuthorized() async -> Bool { await Reminders.isAuthorized() }

    func deliver(id: String, title: String, body: String) async -> Bool {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        do {
            try await UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: id, content: content, trigger: nil))
            return true
        } catch { return false }
    }

    func schedule(id: String, at date: Date, title: String, body: String) async {
        await Reminders.scheduleOnce(id: id, at: date, title: title, body: body)
    }

    func removePending(prefix: String) async {
        let ids = await UNUserNotificationCenter.current().pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(prefix) }
        Reminders.cancel(ids)
    }
}

/// Meldet nichts: für eine Prüfung, deren Ergebnis der Nutzer erst bestätigt. Der Treffer gilt dann nicht als gemeldet, und die nächste
/// übliche Prüfung meldet ihn.
struct StummesCenter: AlertCenter {
    func isAuthorized() async -> Bool { false }
    func deliver(id: String, title: String, body: String) async -> Bool { false }
    func schedule(id: String, at date: Date, title: String, body: String) async {}
    func removePending(prefix: String) async {}
}

/// Zeigt Mitteilungen auch dann, wenn die App gerade offen ist (sonst verschluckt iOS sie).
final class AlertPresenter: NSObject, UNUserNotificationCenterDelegate {
    static let shared = AlertPresenter()

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }
}

/// Prüft die Wachen: lädt die gespeicherten Produktseiten (höchstens stündlich je Seite), trägt Preise ein und meldet Treffer.
@MainActor
enum WatchService {
    nonisolated static let notifyPrefix = "preis."
    nonisolated static let deadlinePrefix = "preis.frist."
    /// So viele Seiten lädt die App gleichzeitig.
    nonisolated static let parallel = 3

    private struct Job: Sendable {
        let watch: Int
        let link: UUID
        let url: URL
        let variantKey: String
    }

    private struct Page: Sendable {
        let job: Job
        let result: Result<PriceParser.Found, PriceFetcher.Failure>
    }

    private static var alarmsOn: Bool { UserDefaults.standard.object(forKey: Prefs.alarmsKey) as? Bool ?? true }

    /// Alle fälligen Wachen prüfen, am längsten ungeprüfte zuerst, drei Seiten gleichzeitig.
    /// `force` ignoriert die Stunden-Grenze (Knopf „Jetzt prüfen“ bei einer einzelnen Wache).
    /// `afterEach` läuft nach jeder Seite (Speichern), damit bei einem Abbruch nichts verloren geht.
    @discardableResult
    static func checkAll(_ watches: [Watch], force: Bool = false, fetcher: PriceFetcher = PriceFetcher(),
                         center: AlertCenter = SystemAlertCenter(), afterEach: () -> Void = {}) async -> Int {
        // `isGone` zuerst: Zwischen Auftrag und Prüfung kann eine Wache gelöscht worden sein.
        let due = watches.filter { !$0.isGone && !$0.archived && $0.url != nil && (force || PriceRules.isDue(lastCheck: $0.lastCheck)) }
            .sorted { ($0.lastCheck ?? .distantPast) < ($1.lastCheck ?? .distantPast) }
        // Eine Wache, die während des Ladens gelöscht wird, darf nicht mehr beschrieben werden.
        let stored = due.map { $0.modelContext != nil }
        var jobs: [Job] = []
        for (i, w) in due.enumerated() {
            w.adoptLegacyLink()
            for l in w.links {
                if let url = l.url { jobs.append(Job(watch: i, link: l.id, url: url, variantKey: l.variantKey)) }
            }
        }
        let ids = due.map(\.uuid)
        Laufend.shared.beginnt(ids)
        defer { Laufend.shared.endet(ids) }
        var found = 0
        var next = 0
        await withTaskGroup(of: Page.self) { group in
            while next < min(parallel, jobs.count) {
                let job = jobs[next]
                next += 1
                group.addTask { Page(job: job, result: await fetcher.result(job.url, variantKey: job.variantKey)) }
            }
            for await done in group {
                let job = done.job, result = done.result
                let w = due[job.watch]
                if !(stored[job.watch] && w.modelContext == nil), !w.isDeleted {
                    if await apply(result, link: job.link, to: w, center: center) { found += 1 }
                    afterEach()
                }
                if next < jobs.count, !Task.isCancelled {
                    let following = jobs[next]
                    next += 1
                    group.addTask { Page(job: following, result: await fetcher.result(following.url, variantKey: following.variantKey)) }
                }
            }
        }
        return found
    }

    private static var refreshing = false

    /// Prüfung beim Öffnen und im Hintergrund: Läuft schon eine, tut eine zweite nichts (sonst doppelte Abrufe und Mitteilungen).
    @discardableResult
    static func refreshAll(_ watches: [Watch], fetcher: PriceFetcher = PriceFetcher(), center: AlertCenter = SystemAlertCenter(),
                           afterEach: () -> Void = {}) async -> Int {
        guard !refreshing else { return 0 }
        refreshing = true
        defer { refreshing = false }
        return await checkAll(watches, fetcher: fetcher, center: center, afterEach: afterEach)
    }

    /// Eine Wache mit allen ihren Shops prüfen. `true`, wenn mindestens ein Preis gelesen wurde.
    @discardableResult
    static func check(_ watch: Watch, fetcher: PriceFetcher = PriceFetcher(), center: AlertCenter = SystemAlertCenter()) async -> Bool {
        await checkAll([watch], force: true, fetcher: fetcher, center: center) > 0
    }

    /// Ergebnis einer Seite übernehmen: Shop-Zeile, Treppe, Alarm.
    static func apply(_ result: Result<PriceParser.Found, PriceFetcher.Failure>, link id: UUID, to watch: Watch,
                      center: AlertCenter, now: Date = Date()) async -> Bool {
        guard !watch.isGone, let i = watch.links.firstIndex(where: { $0.id == id }) else { return false }
        var link = watch.links[i], ohneNetz = false
        switch result {
        case .failure(.cancelled):
            return false
        case .failure(let f):
            ohneNetz = f.code == "network"
            link.gescheitert(f.code)
        case .success(let found) where found.needsChoice:
            link.error = "variants"
            let codes = Set(found.variants.compactMap { Currencies.code($0.currency) })
            if codes.count == 1 { note(codes.first, link: &link, watch: watch) }
        case .success(let found) where found.isFromPrice:
            // „ab 79 €“ sagt nicht, was die gemeinte Ausführung kostet: kein Messpunkt, kein Alarm.
            link.error = "from"
            // Die Währung stimmt trotzdem: Der Preis, den der Nutzer danach einträgt, steht dann richtig.
            note(found.currency, link: &link, watch: watch)
            if watch.title.isEmpty, let t = found.title { watch.title = PriceParser.decodeEntities(t) }
        case .success(let found):
            link.error = ""
            link.price = found.price
            link.shipping = found.shipping
            link.inStock = found.inStock
            link.readAt = now
            if !found.variantKey.isEmpty { link.variantKey = found.variantKey }
            note(found.currency, link: &link, watch: watch)
            if watch.title.isEmpty, let t = found.title { watch.title = PriceParser.decodeEntities(t) }
        }
        link.checkedAt = now
        watch.links[i] = link
        // Ohne Netz wurde nichts geprüft: beim nächsten Öffnen sofort wieder versuchen, nicht erst in einer Stunde.
        if !ohneNetz { watch.lastCheck = now }
        let ok = link.error.isEmpty
        // Nennt die Seite keinen eindeutigen Preis mehr, zählt ihr alter nicht länger: Sofort gilt der nächste Shop, mit Preis und Knopf.
        let faelltWeg = ["variants", "from"].contains(link.error)
        guard ok || faelltWeg, let best = settle(watch, now: now), faelltWeg || best.id == id, let price = best.price else { return ok }
        if best.inStock != false { await notifyIfNeeded(watch, price: price, center: center) }
        return ok
    }

    /// Währung einer Seite merken. Solange weder Preis noch Wunschpreis da ist, übernimmt sie auch die Wache; danach wechselt sie nur der
    /// Nutzer: 100 € sind keine 100 £.
    private static func note(_ raw: String?, link: inout ShopLink, watch: Watch) {
        guard let code = Currencies.code(raw) else { return }
        link.currency = code
        if watch.marks.isEmpty, watch.targetPrice == nil { watch.currency = code }
    }

    /// Der Nutzer stellt die Währung um: Schon gelesene Shop-Preise in dieser Währung zählen sofort, auch für den Alarm.
    static func setCurrency(_ code: String, for watch: Watch, center: AlertCenter = SystemAlertCenter(), now: Date = Date()) async {
        guard !watch.isGone, code != watch.currency, watch.canChangeCurrency else { return }
        watch.changeCurrency(to: code)
        guard let best = settle(watch, now: now), let price = best.price, best.inStock != false else { return }
        await notifyIfNeeded(watch, price: price, center: center)
    }

    /// Aus der Wache wird ein Kauf. Nur der Shop des Kaufs zählt danach; rechnet er in einer anderen Währung, gilt ab jetzt diese.
    static func buy(_ watch: Watch, paid: Double?, date: Date, days: Int, link id: UUID?, now: Date = Date()) {
        let chosen = watch.links.first { $0.id == id }
        // Der letzte bekannte Preis gilt nur, wenn der Shop in derselben Währung rechnet.
        let price = paid ?? chosen?.price ?? (chosen.map(watch.sameCurrency) ?? true ? watch.current : nil)
        if let code = chosen?.currency, code != watch.currency { watch.restart(in: code) }
        watch.purchasedAt = date
        watch.purchasePrice = price
        watch.deadline = Watch.deadline(from: date, days: days)
        watch.purchaseZone = TimeZone.current.identifier
        watch.notifiedPrice = nil
        if let chosen {
            watch.links = [chosen]
            watch.urlString = chosen.urlString
            watch.shop = chosen.displayShop
        }
        guard watch.marks.isEmpty else { return }
        settle(watch, now: now)
        if watch.marks.isEmpty, let price { watch.add(price: price, source: .manual, at: date) }
    }

    /// Günstigsten Shop nach vorn holen und bei neuem Preis eine Stufe eintragen.
    @discardableResult
    static func settle(_ watch: Watch, now: Date = Date()) -> ShopLink? {
        guard let best = watch.rankedLinks.first(where: { watch.zaehlt($0, um: now) }), let price = best.price else { return nil }
        let andererShop = !watch.urlString.isEmpty && watch.urlString != best.urlString, bisher = watch.shipping
        watch.urlString = best.urlString
        if watch.links.count > 1 || watch.shop.isEmpty { watch.shop = best.displayShop }
        // Versand nur übernehmen, wenn der Nutzer keinen eingetragen hat. Vorher bekommt jede frühere Messung fest, was bis jetzt galt.
        if bisher == nil || watch.shippingFromShop {
            if andererShop || (bisher != nil && bisher != best.shipping) {
                for i in watch.marks.indices where watch.marks[i].shipping == nil { watch.marks[i].shipping = bisher ?? 0 }
            }
            watch.shipping = best.shipping
            watch.shippingFromShop = best.shipping != nil
        }
        // Gleicher Preis wie zuletzt: kein neuer Messpunkt, damit die Treppe nur echte Stufen zeigt. Ändert sich nur der Versand, ist das
        // eine echte Stufe, solange er zählt.
        let letzte = watch.sortedMarks.last
        let andererPreis = letzte.map { abs($0.price - price) > 0.004 } ?? true
        let andererVersand = !watch.isPurchased && letzte.map { abs(watch.mitVersand($0) - $0.price - watch.aufschlag) > 0.004 } ?? false
        let isFirst = watch.marks.isEmpty
        if andererPreis || andererVersand { watch.add(price: price, source: .web, at: now) }
        // Geteilter Link ohne Preis: Beim ersten Preis kommt der übliche Vorschlag dazu.
        if isFirst, watch.targetPrice == nil, !watch.isPurchased, let sum = watch.currentTotal {
            watch.targetPrice = PriceRules.suggestedTarget(sum)
        }
        return best
    }

    /// Treffer sofort melden. Der Preis gilt erst als gemeldet, wenn iOS die Mitteilung angenommen hat;
    /// sonst versucht es die nächste Prüfung noch einmal.
    static func notifyIfNeeded(_ watch: Watch, price: Double, center: AlertCenter = SystemAlertCenter()) async {
        guard !watch.isGone else { return }
        guard let alert = PriceRules.alert(for: watch, newPrice: price) else {
            // Wieder teurer als das Ziel: Der nächste Treffer zählt neu.
            if PriceRules.isAboveGoal(watch, price: price) { watch.notifiedPrice = nil }
            return
        }
        // Während des Wartens kann die Wache gelöscht werden.
        guard alarmsOn, await center.isAuthorized(), !watch.isGone else { return }
        let body: String
        switch alert {
        case .reached(let p):
            body = T("alarm.reached", p.money(watch.currency), watch.displayShop)
        case .droppedAfterPurchase(let p, let saving):
            body = T("alarm.after", p.money(watch.currency), saving.money(watch.currency))
        }
        let id = notifyPrefix + watch.uuid.uuidString + "." + String(Int((price * 100).rounded()))
        if await center.deliver(id: id, title: watch.name, body: body), !watch.isGone { watch.notifiedPrice = price }
    }

    /// Wann an die Frist eines Kaufs erinnert wird: zwei Tage vorher um zehn. `nil`, wenn es nichts mehr zu erinnern gibt.
    static func erinnerung(_ w: Watch, now: Date = Date(), calendar cal: Calendar = TextLanguage.calendar) -> Date? {
        guard w.isPurchased, !w.archived, let d = w.deadlineDay(cal), let tag = cal.date(byAdding: .day, value: -2, to: cal.startOfDay(for: d)),
              let wann = cal.date(bySettingHour: 10, minute: 0, second: 0, of: tag), wann > now else { return nil }
        return wann
    }

    /// Erinnerung zwei Tage vor Ende der Nachkauf-Frist (P6). Räumt vorher alle alten Fristen ab, auch die gelöschter Käufe.
    static func planDeadlines(_ watches: [Watch], center: AlertCenter = SystemAlertCenter(), now: Date = Date()) async {
        // Werte vorab lesen: Während des Wartens könnte eine Wache gelöscht werden.
        let plans: [(String, Date, String, String)] = watches.compactMap { w in
            guard !w.isGone, let when = erinnerung(w, now: now), let d = w.deadlineDay() else { return nil }
            return (deadlinePrefix + w.uuid.uuidString, when, w.name, T("alarm.deadline", d.shortDay))
        }
        await center.removePending(prefix: deadlinePrefix)
        guard !plans.isEmpty, alarmsOn, await center.isAuthorized() else { return }
        for p in plans { await center.schedule(id: p.0, at: p.1, title: p.2, body: p.3) }
    }

    /// Nach jedem Speichern oder Löschen eines Kaufs: Fristen neu planen.
    static func replanDeadlines(_ context: ModelContext, center: AlertCenter = SystemAlertCenter()) async {
        await planDeadlines((try? context.fetch(FetchDescriptor<Watch>())) ?? [], center: center)
    }

    /// Aus anderen Apps geteilte Links als Wachen anlegen. Gibt die Links zurück, für die kein Gratis-Platz mehr frei war oder die sich nicht
    /// sichern ließen: Sie bleiben auf der Warteliste. `schreibe` nur für Tests.
    static func adoptShared(_ links: [String], context: ModelContext, hasAccess: Bool,
                            fetcher: PriceFetcher = PriceFetcher(), center: AlertCenter = SystemAlertCenter(),
                            schreibe: ((ModelContext) throws -> Void)? = nil) async -> [String] {
        var waiting: [String] = []
        var added: [Watch] = []
        var angelegt: [String] = []
        for text in links {
            guard let url = PriceRules.normalizedURL(text) else { continue }
            let all = (try? context.fetch(FetchDescriptor<Watch>())) ?? []
            // Ein abgelegter Kauf ist nirgends mehr zu sehen: Sein Link darf wieder eine Wache werden.
            if all.contains(where: { w in !w.archived && w.links.contains { $0.urlString == url.absoluteString } }) { continue }
            let active = all.filter { !$0.archived && !$0.isPurchased }.count
            guard PriceRules.canAdd(activeCount: active, hasAccess: hasAccess) else { waiting.append(text); continue }
            let w = Watch(title: "", shop: url.host().map(PriceRules.shortHost) ?? "", urlString: url.absoluteString,
                          currency: Currencies.device, price: nil, source: .web)
            context.insert(w)
            added.append(w)
            angelegt.append(text)
        }
        if !added.isEmpty, !context.halteFest(schreibe: schreibe) { return waiting + angelegt }
        await checkAll(added, force: true, fetcher: fetcher, center: center) { try? context.save() }
        for w in added where w.modelContext != nil && w.title.isEmpty { w.title = w.displayShop }
        try? context.save()
        return waiting
    }

    /// Nach „Bei anderen Shops suchen“ geteilte Seiten: Sie werden weitere Shops derselben Wache, keine neuen Wachen, und brauchen deshalb
    /// keinen Gratis-Platz. Gemeldet wird dabei nichts, denn es könnte noch das falsche Produkt sein. Zurück kommen die Links, die wirklich neu
    /// dazugekommen sind; keiner, wenn es sich nicht sichern ließ. `schreibe` nur für Tests.
    static func adoptFound(_ links: [String], for watch: Watch, context: ModelContext, fetcher: PriceFetcher = PriceFetcher(),
                           schreibe: ((ModelContext) throws -> Void)? = nil) async -> [String] {
        let neu = links.filter { watch.addLink($0) }
        guard !neu.isEmpty, context.halteFest(schreibe: schreibe) else { return [] }
        await check(watch, fetcher: fetcher, center: StummesCenter())
        try? context.save()
        return neu
    }

    /// Hintergrundprüfung (BGAppRefresh): eigener Speicher-Zugang, weil sie ohne Oberfläche läuft.
    static func backgroundRefresh(container: ModelContainer) async {
        let context = container.mainContext
        let watches = (try? context.fetch(FetchDescriptor<Watch>())) ?? []
        await refreshAll(watches) { try? context.save() }
        try? context.save()
    }
}

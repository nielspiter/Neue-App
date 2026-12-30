import SwiftUI
import SwiftData

/// Etwas ließ sich nicht sichern, meist weil der Speicher des iPhones voll ist. `RootView` sagt es, gleich auf welcher Seite.
@MainActor
@Observable
final class Sicherung {
    static let shared = Sicherung()
    var gescheitert = false
}

extension ModelContext {
    /// Der eine Weg, etwas zu sichern, das der Nutzer gerade getan hat. Geht es nicht, steht alles wieder wie davor, und die App sagt es:
    /// Nichts sieht gesichert aus, das es nicht ist. `sagt`: Blätter über `RootView` melden es selbst und bleiben mit dem Getippten offen.
    /// `schreibe` nur für Tests.
    @MainActor
    @discardableResult
    func halteFest(sagt: Bool = true, schreibe: ((ModelContext) throws -> Void)? = nil) -> Bool {
        do {
            if let schreibe { try schreibe(self) } else { try save() }
            return true
        } catch {
            rollback()
            if sagt { Sicherung.shared.gescheitert = true }
            return false
        }
    }
}

extension View {
    /// „Nicht gesichert“ und was jetzt hilft.
    @MainActor
    func meldetNichtGesichert(_ offen: Binding<Bool>) -> some View {
        alert(T("save.failed.title"), isPresented: offen) {
            Button(role: .cancel) {} label: { Text(verbatim: "OK") }
        } message: {
            Text(T("save.failed.text"))
        }
    }
}

/// Alles, was eine Wache oder einen Kauf ausmacht. So kommt Gelöschtes genau so zurück, wie es war, an seinen alten Platz.
struct WatchKopie {
    let uuid: UUID
    let stand: Watch.Stand
    let createdAt: Date
    let lastError: String
    let purchasedAt: Date?
    let purchasePrice: Double?
    let deadline: Date?
    let purchaseZone: String?
    let archived: Bool

    init(_ w: Watch) {
        uuid = w.uuid
        stand = w.jetzigerStand
        createdAt = w.createdAt
        lastError = w.lastError
        purchasedAt = w.purchasedAt
        purchasePrice = w.purchasePrice
        deadline = w.deadline
        purchaseZone = w.purchaseZone
        archived = w.archived
    }

    func wache() -> Watch {
        let w = Watch(title: stand.title, shop: stand.shop, price: nil, source: .manual, now: createdAt)
        w.uuid = uuid
        w.zurueck(auf: stand)
        w.lastError = lastError
        w.purchasedAt = purchasedAt
        w.purchasePrice = purchasePrice
        w.deadline = deadline
        w.purchaseZone = purchaseZone
        w.archived = archived
        return w
    }
}

/// Löschen und Ablegen ohne Rückfrage, dafür mit „Rückgängig“.
@MainActor
enum Entfernen {
    /// Das Angebot „Rückgängig“ nach einem Handgriff.
    struct Angebot: Identifiable {
        let id = UUID()
        let text: String
        /// `false`, wenn es sich nicht sichern ließ.
        let zurueck: @MainActor () -> Bool
    }

    /// `nil`: Es ließ sich nicht sichern, alles ist wie davor.
    static func loesche(_ w: Watch, aus context: ModelContext) -> Angebot? {
        let kopie = WatchKopie(w), name = w.name
        context.delete(w)
        guard context.halteFest() else { return nil }
        return Angebot(text: T("undo.deleted", name)) {
            let id = kopie.uuid
            let da = (try? context.fetch(FetchDescriptor<Watch>())) ?? []
            guard !da.contains(where: { $0.uuid == id }) else { return true }
            context.insert(kopie.wache())
            return context.halteFest()
        }
    }

    /// Ein Shop einer Wache. Kommt inzwischen eine neue Messung dazu, bleibt sie beim Zurückholen stehen.
    static func loescheShop(_ link: ShopLink, von w: Watch, in context: ModelContext, now: Date = Date()) -> Angebot? {
        let vorher = w.jetzigerStand
        w.removeLink(link.id)
        WatchService.settle(w, now: now)
        guard context.halteFest() else { return nil }
        let danach = w.jetzigerStand
        return Angebot(text: T("undo.deleted", link.displayShop)) {
            guard w.modelContext != nil, !w.isDeleted else { return true }
            if w.jetzigerStand == danach {
                w.zurueck(auf: vorher)
            } else if !w.links.contains(where: { $0.urlString == link.urlString }) {
                w.links.append(link)
                WatchService.settle(w)
            }
            return context.halteFest()
        }
    }

    static func legeAb(_ w: Watch, in context: ModelContext) -> Angebot? {
        w.archived = true
        guard context.halteFest() else { return nil }
        return Angebot(text: T("undo.done", w.name)) {
            guard w.modelContext != nil, !w.isDeleted else { return true }
            w.archived = false
            return context.halteFest()
        }
    }
}

/// Geteilte Links, die noch keine Wache sind. Sie stehen hier, bevor ihre Seiten geladen werden: Beendet iOS die App mittendrin, macht der
/// nächste Start damit weiter. Was schon eine Wache ist, legt `WatchService.adoptShared` nicht noch einmal an.
enum Warteliste {
    static func links(_ defaults: UserDefaults = .standard) -> [String] { defaults.stringArray(forKey: Prefs.waitingLinksKey) ?? [] }

    static func merke(_ neu: [String], _ defaults: UserDefaults = .standard) {
        var liste = links(defaults)
        for link in neu where !liste.contains(link) { liste.append(link) }
        defaults.set(liste, forKey: Prefs.waitingLinksKey)
    }

    /// Diese Links sind erledigt, bis auf die, für die kein Platz frei war. Inzwischen Dazugekommenes bleibt.
    static func erledigt(_ fertig: [String], ohnePlatz: [String] = [], _ defaults: UserDefaults = .standard) {
        let liste = links(defaults).filter { !fertig.contains($0) || ohnePlatz.contains($0) }
        defaults.set(liste, forKey: Prefs.waitingLinksKey)
    }
}

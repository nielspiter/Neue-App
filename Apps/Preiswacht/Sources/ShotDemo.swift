import Foundation
import PhotoCore
import SwiftData
import SwiftUI
import UIKit

/// Nur für automatische Bildschirmfotos (scripts/screenshots.sh, Apps/Preiswacht/screenshots.txt). Im normalen Gebrauch wirkungslos.
/// `-seedDemo YES` legt Beispiel-Wachen an (kein Abruf im Netz), `-shotTab watch|bought|me` wählt den Reiter.
@MainActor
enum ShotDemo {
    nonisolated private static func an(_ key: String) -> Bool { UserDefaults.standard.bool(forKey: key) }
    nonisolated private static func wort(_ key: String) -> String? { UserDefaults.standard.string(forKey: key) }

    static var isOn: Bool { an("seedDemo") }
    /// Irgendein automatisches Foto, auch ohne Beispiele: Bewegungen zeigen sofort ihr Ende.
    nonisolated static var isShot: Bool { UserDefaults.standard.object(forKey: "shotStage") != nil }
    /// Auf Fotos ist immer Donnerstag, der 24. Dezember 2026, 9:41 Uhr.
    nonisolated static var uhr: Date? {
        isShot ? TextLanguage.calendar.date(from: DateComponents(year: 2026, month: 12, day: 24, hour: 9, minute: 41)) : nil
    }

    static var tab: AppNav.Tab? { wort("shotTab").flatMap(AppNav.Tab.init(rawValue:)) }
    /// `-shotAdd YES` öffnet „Preis bewachen“, `-shotForm link|hand|…` in einem bestimmten Zustand (`AddWatchView.zeigeFuersFoto`).
    static var openAdd: Bool { an("shotAdd") }
    static var form: String? { wort("shotForm") }
    /// `-shotPaste https://…`: Dieser Link liegt in der Zwischenablage.
    static var paste: String? { wort("shotPaste") }
    /// `-shotDetail YES` öffnet die oberste Wache oder den obersten Kauf, `-shotDetail w3` die Wache mit diesem Beispielnamen.
    static var detail: String? { wort("shotDetail").map { $0.hasPrefix("w") ? T("demo.\($0)") : "" } }
    /// `-shotScroll YES`: weiter unten. `-shotUndo YES`: dort eine Messung gelöscht, die Zeile „Rückgängig“ bleibt stehen.
    static var scrolled: Bool { an("shotScroll") }
    static var undo: Bool { an("shotUndo") }
    /// `-shotRemoved YES`: Die letzte Wache wurde gerade gelöscht, „Rückgängig“ steht über der Leiste.
    static var geloescht: Bool { an("shotRemoved") }
    /// `-shotSheet preis|kauf|wunsch|name|datenblatt`: ein Blatt oder eine Unterseite.
    static var sheet: String? { wort("shotSheet") }
    /// `-shotWunsch 70`: Das ist im Blatt „Wunschpreis“ schon getippt.
    static var wunsch: String? { wort("shotWunsch") }
    /// `-shotDrag YES`: Goldlinie wie mitten im Ziehen.
    static var dragged: Bool { an("shotDrag") }

    /// `-shotHit YES`: Die Stehleuchte hat ihren Wunschpreis erreicht.
    private static var hit: Bool { an("shotHit") }
    /// `-shotCount 1|3`: nur so viele Wachen (ohne Plus sind es höchstens drei).
    private static var count: Int { UserDefaults.standard.object(forKey: "shotCount") == nil ? 4 : UserDefaults.standard.integer(forKey: "shotCount") }
    /// `-shotProblems YES`: ein Shop sperrt, eine Wache hat keinen Link, Mitteilungen sind aus. `-shotNoLink YES`: nur die Laufschuhe ohne Link.
    static var problems: Bool { an("shotProblems") }
    private static var noLink: Bool { problems || an("shotNoLink") }
    /// `-shotRise YES`: Die Stehleuchte ist seit dem Anlegen teurer geworden.
    private static var steigt: Bool { an("shotRise") }
    /// `-shotLong YES`: lange Namen und große Beträge.
    private static var long: Bool { an("shotLong") }
    /// `-shotLampe eins|viele|ohneziel|ausverkauft|gesperrt|netz|chf`: Stand der Stehleuchte.
    private static var lampe: String { wort("shotLampe") ?? "" }
    /// `-shotPreisbild balken`: neue Wache mit Balken statt der Linie (`Preisbild`).
    /// `-shotBought spaet|mehrere|gleich|vorbei|ohnelink|wahl|waehrung`: Stand der Käufe. `-shotSaved YES`: ein günstiger Kauf für „Gespart“.
    private static var bought: String { wort("shotBought") ?? "" }
    private static var saved: Bool { an("shotSaved") }
    /// `-shotWahl YES`: nur eine aus Safari geteilte Wache, deren Seite mehrere Ausführungen hat.
    private static var wahl: Bool { an("shotWahl") }

    /// Wartet, bis so viele Blätter offen sind und keines sich mehr bewegt, höchstens 15 Sekunden. So entsteht kein Foto davor oder mittendrin.
    static func warteBisRuhig(_ zahl: Int) async {
        var ruhig = 0
        for _ in 0..<150 where ruhig < 4 {
            let blaetter = offeneFenster
            let still = blaetter.allSatisfy { !$0.isBeingPresented && !$0.isBeingDismissed && $0.transitionCoordinator == nil }
            ruhig = blaetter.count >= zahl && still ? ruhig + 1 : 0
            try? await Task.sleep(for: .milliseconds(100))
        }
    }

    /// Alles, was gerade übereinander liegt, von unten nach oben.
    private static var offeneFenster: [UIViewController] {
        let wurzeln = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows).compactMap(\.rootViewController)
        let stapel = wurzeln.map { (wurzel: UIViewController) -> [UIViewController] in
            var liste: [UIViewController] = []
            var oben = wurzel.presentedViewController
            while let v = oben {
                liste.append(v)
                oben = v.presentedViewController
            }
            return liste
        }
        return stapel.max { $0.count < $1.count } ?? []
    }

    /// Ein „Foto“ für das Bild, auf dem gerade gelesen wird: ein Preisschild am Regal, etwas schräg aufgenommen.
    static var preisschild: UIImage {
        let groesse = CGSize(width: 900, height: 600)
        return UIGraphicsImageRenderer(size: groesse).image { bild in
            let c = bild.cgContext
            func flaeche(_ grau: CGFloat, _ r: CGRect) {
                UIColor(white: grau, alpha: 1).setFill()
                c.fill(r)
            }
            func text(_ t: String, _ size: CGFloat, _ weight: UIFont.Weight, _ ort: CGPoint) {
                t.draw(at: ort, withAttributes: [.font: UIFont.systemFont(ofSize: size, weight: weight), .foregroundColor: UIColor(white: 0.1, alpha: 1)])
            }
            flaeche(0.42, CGRect(origin: .zero, size: groesse))
            flaeche(0.30, CGRect(x: 0, y: 0, width: 900, height: 96))
            flaeche(0.62, CGRect(x: 0, y: 96, width: 900, height: 14))
            c.translateBy(x: 450, y: 330)
            c.rotate(by: 0.035)
            c.translateBy(x: -450, y: -330)
            flaeche(0.34, CGRect(x: 158, y: 158, width: 600, height: 360))
            flaeche(0.96, CGRect(x: 150, y: 146, width: 600, height: 360))
            text(T("demo.w1"), 40, .semibold, CGPoint(x: 184, y: 172))
            text(284.0.money("EUR"), 150, .bold, CGPoint(x: 176, y: 232))
            for (i, breit) in [6, 3, 9, 4, 3, 7, 3, 5, 9, 3, 6, 4, 8, 3, 5, 7].enumerated() {
                flaeche(0.15, CGRect(x: 184 + CGFloat(i) * 15, y: 432, width: CGFloat(breit), height: 48))
            }
        }
    }

    /// Legt die Beispiele einmal an (nur wenn noch keine Wache existiert).
    static func seedIfNeeded(_ context: ModelContext) {
        guard isOn else { return }
        let existing = (try? context.fetchCount(FetchDescriptor<Watch>())) ?? 0
        guard existing == 0 else { return }
        let now = uhr ?? Date()
        let wachen = wahl ? [offeneWahl(now)] : long ? langeNamen(now) : Array(alltag(now).prefix(problems ? 3 : count))
        for w in wachen + kaeufe(now) { context.insert(w) }
        try? context.save()
    }

    /// Zu einer festen Uhrzeit, damit im Preisverlauf immer dieselben Zeiten stehen.
    private static func day(_ d: Int, _ hour: Int, _ minute: Int, _ now: Date) -> Date {
        let tag = TextLanguage.calendar.date(byAdding: .day, value: -d, to: now) ?? now
        return TextLanguage.calendar.date(bySettingHour: hour, minute: minute, second: 0, of: tag) ?? tag
    }

    /// Mit Plus zuletzt im Hintergrund geprüft, ohne Plus gerade eben beim Öffnen.
    private static func geprueft(_ now: Date) -> Date { an("core.devUnlock") ? min(now, day(0, 8, 10, now)) : now }

    private static func link(_ shop: String, _ price: Double, shipping: Double? = nil, _ now: Date) -> ShopLink {
        ShopLink(urlString: "https://" + shop + "/p/1", shop: shop, price: price, shipping: shipping, inStock: true, readAt: geprueft(now), checkedAt: geprueft(now))
    }

    private static func verbinde(_ w: Watch, _ links: [ShopLink], _ now: Date) {
        w.links = links
        w.urlString = links[0].urlString
        w.lastCheck = geprueft(now)
    }

    /// Stehleuchte, Kopfhörer, Laufschuhe, Siebträgermaschine: in dieser Reihenfolge fehlt immer mehr bis zum Wunschpreis.
    private static func alltag(_ now: Date) -> [Watch] {
        let lampPrice = hit ? 70.1 : steigt ? 79.0 : 72.0
        let lamp = Watch(title: T("demo.w4"), shop: "shop-c.example", price: steigt ? 74 : 89, source: .manual, targetPrice: 75, shipping: 4.9, now: day(36, 19, 32, now))
        let hoeher = [28: 77.0, 17: 85.0, 9: 82.0, 2: 79.0]
        for (d, h, m, p) in [(28, 8, 20, 85.0), (17, 8, 2, 82.0), (9, 7, 55, 77.0), (2, 8, 10, 72.0)] {
            lamp.add(price: steigt ? hoeher[d] ?? p : p, source: .web, at: day(d, h, m, now))
        }
        // Der Treffer kommt heute dazu, die Messung davor bleibt stehen.
        if hit { lamp.add(price: lampPrice, source: .web, at: now) }
        verbinde(lamp, [link("shop-c.example", lampPrice, shipping: 4.9, now), link("shop-b.example", 79, shipping: 4.9, now)], now)
        stelle(lamp, now)

        let headphones = Watch(title: T("demo.w1"), shop: "shop-a.example", price: 349, source: .manual, targetPrice: 279, now: day(40, 18, 5, now))
        for (d, p) in [(32, 329.0), (21, 319.0), (12, 299.0), (3, 284.0)] { headphones.add(price: p, source: .web, at: day(d, 8, 0, now)) }
        verbinde(headphones, [link("shop-a.example", 284, now), link("shop-d.example", 299, now)], now)
        if problems { for i in headphones.links.indices { headphones.links[i].error = "blocked" } }

        let shoes = Watch(title: T("demo.w3"), shop: T("demo.store"), price: 129.95, source: .photo, targetPrice: 99, now: day(9, 17, 20, now))
        shoes.add(price: 119.95, source: .manual, at: day(2, 8, 10, now))
        if !noLink { verbinde(shoes, [link("shop-d.example", 119.95, now)], now) }

        let coffee = Watch(title: T("demo.w2"), shop: "shop-b.example", price: 529, source: .manual, targetPrice: 449, now: day(30, 20, 10, now))
        for (d, p) in [(18, 499.0), (6, 489.0)] { coffee.add(price: p, source: .web, at: day(d, 8, 5, now)) }
        verbinde(coffee, [link("shop-b.example", 489, now)], now)
        return [lamp, headphones, shoes, coffee]
    }

    private static func stelle(_ lamp: Watch, _ now: Date) {
        switch lampe {
        case "eins": lamp.marks = Array(lamp.sortedMarks.suffix(1))
        case "viele":
            for (d, p) in [(34, 92.0), (31, 86.5), (24, 88.0), (21, 80.0), (14, 84.5), (12, 79.9), (6, 74.5), (4, 76.0)] {
                lamp.add(price: p, source: .web, at: day(d, 8, 10, now))
            }
        case "ohneziel": lamp.targetPrice = nil
        case "ausverkauft": for i in lamp.links.indices { lamp.links[i].inStock = false }
        case "gesperrt", "netz":
            for i in lamp.links.indices {
                lamp.links[i].error = lampe == "netz" ? "network" : "blocked"
                lamp.links[i].readAt = day(1, 8, 10, now)
            }
        case "chf":
            lamp.currency = "CHF"
            for i in lamp.links.indices { lamp.links[i].currency = "CHF" }
        default: break
        }
    }

    private static func offeneWahl(_ now: Date) -> Watch {
        let w = Watch(title: T("demo.w1"), shop: "shop-d.example", price: nil, source: .web, now: now)
        verbinde(w, [ShopLink(urlString: "https://shop-d.example/p/1", shop: "shop-d.example", checkedAt: geprueft(now), error: "variants")], now)
        return w
    }

    private static func langeNamen(_ now: Date) -> [Watch] {
        let machine = Watch(title: "Siebträgermaschine mit Mahlwerk, Edelstahl, 230 V, 128 GB", shop: "edelstahl-kaffeewelt.example", price: 15985.1, source: .manual,
                            targetPrice: 12499, shipping: 4.9, now: day(36, 19, 32, now))
        for (d, p) in [(28, 15240.0), (17, 14690.0), (9, 14245.0), (2, 13614.6)] { machine.add(price: p, source: .web, at: day(d, 8, 10, now)) }
        verbinde(machine, [link("edelstahl-kaffeewelt.example", 13614.6, shipping: 4.9, now), link("shop-b.example", 14245.1, shipping: 4.9, now)], now)
        let headphones = Watch(title: "Kabellose Kopfhörer mit Geräuschunterdrückung und Ladeschale", shop: "shop-a.example", price: 2349, source: .manual,
                               targetPrice: 100, now: day(40, 18, 5, now))
        for (d, p) in [(21, 1900.0), (3, 1284.5)] { headphones.add(price: p, source: .web, at: day(d, 8, 0, now)) }
        verbinde(headphones, [link("shop-a.example", 1284.5, now)], now)
        return [machine, headphones]
    }

    private static func gekauft(_ w: Watch, vor tage: Int, um uhrzeit: (Int, Int), fuer preis: Double, _ now: Date) {
        let tag = day(tage, uhrzeit.0, uhrzeit.1, now)
        w.purchasedAt = tag
        w.purchasePrice = preis
        w.deadline = Watch.deadline(from: tag, days: PriceRules.defaultDeadlineDays)
    }

    private static func kaeufe(_ now: Date) -> [Watch] {
        var out: [Watch] = []
        if ["", "spaet", "mehrere", "waehrung"].contains(bought) {
            // Früh: gestern billiger geworden. Spät: schon am Tag nach dem Kauf, die Frist ist fast um.
            let late = !bought.isEmpty
            let vacuum = Watch(title: T("demo.w5"), shop: "shop-a.example", price: 399, source: .manual, now: day(20, 9, 14, now))
            gekauft(vacuum, vor: late ? 10 : 6, um: (9, 14), fuer: 399, now)
            vacuum.add(price: 369, source: .web, at: day(late ? 9 : 1, 8, 10, now))
            verbinde(vacuum, [link("shop-a.example", 369, now)], now)
            out.append(vacuum)
        }
        if ["mehrere", "gleich", "vorbei"].contains(bought) {
            let vorbei = bought == "vorbei"
            let jacket = Watch(title: T("demo.w6"), shop: "shop-d.example", price: 149, source: .web, now: day(23, 19, 32, now))
            jacket.add(price: 139, source: .web, at: day(vorbei ? 20 : 15, 8, 2, now))
            jacket.add(price: 129, source: .web, at: day(vorbei ? 18 : 2, 8, 10, now))
            gekauft(jacket, vor: vorbei ? 18 : 2, um: (8, 10), fuer: 129, now)
            if vorbei { jacket.add(price: 119, source: .web, at: day(9, 8, 10, now)) }
            verbinde(jacket, [link("shop-d.example", vorbei ? 119 : 129, now)], now)
            out.append(jacket)
        }
        if bought == "waehrung" {
            let schuhe = Watch.purchase(title: T("demo.w3"), shop: "", link: "shop-d.example/p/1", paid: 119.95, currency: "EUR", date: day(2, 17, 20, now),
                                        days: PriceRules.defaultDeadlineDays)
            schuhe.links[0].currency = "CHF"
            schuhe.links[0].price = 109
            schuhe.links[0].checkedAt = geprueft(now)
            schuhe.lastCheck = geprueft(now)
            out.append(schuhe)
        }
        if bought == "ohnelink" {
            out.append(Watch.purchase(title: T("demo.w3"), shop: T("demo.store"), link: "", paid: 119.95, currency: "EUR", date: day(2, 17, 20, now),
                                      days: PriceRules.defaultDeadlineDays))
        }
        if bought == "wahl" {
            let phone = Watch.purchase(title: T("demo.w1"), shop: "", link: "shop-d.example/p/1", paid: 299, currency: "EUR", date: day(2, 17, 20, now),
                                       days: PriceRules.defaultDeadlineDays)
            phone.links[0].error = "variants"
            phone.links[0].checkedAt = geprueft(now)
            phone.lastCheck = geprueft(now)
            out.append(phone)
        }
        if saved {
            let lamp = Watch(title: T("demo.w4"), shop: "shop-c.example", price: 93.9, source: .web, now: day(60, 9, 0, now))
            gekauft(lamp, vor: 40, um: (9, 0), fuer: 75, now)
            lamp.archived = true
            out.append(lamp)
        }
        return out
    }
}

/// Nur für Bildschirmfotos: Ein Blatt bleibt leer, bis es steht. Danach darf auch die Seite dahinter erscheinen.
struct FotoRuhe: ViewModifier {
    let steht: () -> Void
    @State private var ruhig = !ShotDemo.isShot

    func body(content: Content) -> some View {
        content
            .opacity(ruhig ? 1 : 0)
            .task {
                guard !ruhig else { return }
                await ShotDemo.warteBisRuhig(1)
                ruhig = true
                steht()
            }
    }
}

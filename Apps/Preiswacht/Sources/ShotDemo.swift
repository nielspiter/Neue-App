import Foundation
import SwiftData

/// Nur für automatische Bildschirmfotos (scripts/screenshots.sh, Apps/Preiswacht/screenshots.txt):
/// `-seedDemo YES` legt Beispiel-Wachen an (kein Abruf im Netz),
/// `-shotTab watch|bought|me` wählt den Reiter, `-shotAdd YES` öffnet „Preis hinzufügen“,
/// `-shotDetail YES` öffnet die erste Wache. Im normalen Gebrauch wirkungslos.
@MainActor
enum ShotDemo {
    static var isOn: Bool { UserDefaults.standard.bool(forKey: "seedDemo") }
    static var tab: AppNav.Tab? { UserDefaults.standard.string(forKey: "shotTab").flatMap(AppNav.Tab.init(rawValue:)) }
    static var openAdd: Bool { UserDefaults.standard.bool(forKey: "shotAdd") }
    /// Irgendein automatisches Foto, auch ohne Beispiele: Bewegungen zeigen sofort ihr Ende.
    static var isShot: Bool { UserDefaults.standard.object(forKey: "shotStage") != nil }
    /// `-shotScroll verlauf`: Wache beim Preisverlauf. `-shotUndo YES`: dort eine Messung gelöscht, der Streifen bleibt stehen.
    static var scrollToHistory: Bool { UserDefaults.standard.string(forKey: "shotScroll") == "verlauf" }
    static var undo: Bool { UserDefaults.standard.bool(forKey: "shotUndo") }
    /// `-shotLink YES`: „Preis bewachen“ mit dem Reiter Link.
    static var addLink: Bool { UserDefaults.standard.bool(forKey: "shotLink") }
    /// `-shotLinkError YES`: dort der Hinweis, dass kein Link gefunden wurde.
    static var linkError: Bool { UserDefaults.standard.bool(forKey: "shotLinkError") }
    /// `-shotConsentSheet YES`: die Frage vor dem ersten Foto.
    static var consentSheet: Bool { UserDefaults.standard.bool(forKey: "shotConsentSheet") }
    /// `-shotPaste https://…`: Dieser Link liegt in der Zwischenablage.
    static var paste: String? { UserDefaults.standard.string(forKey: "shotPaste") }
    static var openDetail: Bool { UserDefaults.standard.bool(forKey: "shotDetail") }
    /// `-shotDrag YES`: Goldlinie wie mitten im Ziehen. `-shotHand YES`: ausgefülltes Formular „Von Hand“.
    static var dragged: Bool { UserDefaults.standard.bool(forKey: "shotDrag") }
    static var fillHand: Bool { UserDefaults.standard.bool(forKey: "shotHand") }
    /// `-shotHit YES`: Die Stehleuchte hat ihren Wunschpreis erreicht.
    static var hit: Bool { UserDefaults.standard.bool(forKey: "shotHit") }

    /// `-shotLate YES`: Preis schon am Tag nach dem Kauf gefallen, Frist fast um.
    static var late: Bool { UserDefaults.standard.bool(forKey: "shotLate") }

    /// Legt die Beispiele einmal an (nur wenn noch keine Wache existiert).
    static func seedIfNeeded(_ context: ModelContext) {
        guard isOn else { return }
        let existing = (try? context.fetchCount(FetchDescriptor<Watch>())) ?? 0
        guard existing == 0 else { return }
        let now = Date()
        func day(_ d: Int) -> Date { now.addingTimeInterval(TimeInterval(-d) * 86_400) }
        /// Zu einer festen Uhrzeit, damit im Preisverlauf immer dieselben Zeiten stehen.
        func day(_ d: Int, _ hour: Int, _ minute: Int) -> Date {
            Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: day(d)) ?? day(d)
        }

        let headphones = Watch(title: T("demo.w1"), shop: "shop-a.example", price: 349, source: .manual, targetPrice: 279, now: day(40))
        for (d, p) in [(32, 329.0), (21, 319.0), (12, 299.0), (3, 284.0)] { headphones.add(price: p, source: .web, at: day(d)) }

        // Zwei Shops, frisch geprüft (also kein Abruf): zeigt die Shop-Liste im Detail.
        headphones.links = [ShopLink(urlString: "https://shop-a.example/p/1", shop: "shop-a.example", price: 284, inStock: true, readAt: now, checkedAt: now),
                            ShopLink(urlString: "https://shop-d.example/p/7", shop: "shop-d.example", price: 299, inStock: true, readAt: now, checkedAt: now)]
        headphones.urlString = "https://shop-a.example/p/1"
        headphones.lastCheck = now

        let coffee = Watch(title: T("demo.w2"), shop: "shop-b.example", price: 529, source: .manual, targetPrice: 449, now: day(30))
        for (d, p) in [(18, 499.0), (6, 489.0)] { coffee.add(price: p, source: .web, at: day(d)) }

        let shoes = Watch(title: T("demo.w3"), shop: T("demo.store"), price: 129.95, source: .photo, targetPrice: 99, now: day(9))
        shoes.add(price: 119.95, source: .photo, at: day(2))

        let lampPrice = hit ? 70.1 : 72.0
        let lamp = Watch(title: T("demo.w4"), shop: "shop-c.example", price: 89, source: .manual, targetPrice: 75, shipping: 4.9, now: day(36, 19, 32))
        for (d, h, m, p) in [(28, 8, 20, 85.0), (17, 8, 2, 82.0), (9, 7, 55, 77.0), (2, 8, 10, 72.0)] {
            lamp.add(price: p, source: .web, at: day(d, h, m))
        }
        // Der Treffer kommt heute dazu, die Messung davor bleibt stehen.
        if hit { lamp.add(price: lampPrice, source: .web, at: now) }
        lamp.links = [ShopLink(urlString: "https://shop-c.example/p/4", shop: "shop-c.example", price: lampPrice, shipping: 4.9, inStock: true, readAt: now, checkedAt: now),
                      ShopLink(urlString: "https://shop-b.example/p/9", shop: "shop-b.example", price: 79, shipping: 4.9, inStock: true, readAt: now, checkedAt: now)]
        lamp.urlString = "https://shop-c.example/p/4"
        lamp.lastCheck = now

        let vacuum = Watch(title: T("demo.w5"), shop: "shop-a.example", price: 399, source: .manual, now: day(20))
        let boughtDay = late ? 10 : 6
        vacuum.purchasedAt = day(boughtDay)
        vacuum.purchasePrice = 399
        vacuum.deadline = Calendar.current.date(byAdding: .day, value: PriceRules.defaultDeadlineDays, to: day(boughtDay))
        vacuum.add(price: 369, source: .web, at: day(late ? 9 : 1))

        for w in [headphones, coffee, shoes, lamp, vacuum] { context.insert(w) }
        try? context.save()
    }
}

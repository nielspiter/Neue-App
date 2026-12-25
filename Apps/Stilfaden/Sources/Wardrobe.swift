import SwiftUI
import UIKit
import SwiftData
import PhotoCore

/// Alles, was beim Tragen, Zurücknehmen, Zusammenlegen und Löschen im Schrank passiert.
@MainActor
enum Wardrobe {
    /// Teile als „heute getragen“ eintragen. Jedes Teil zählt höchstens einmal am Tag: Kosten pro Tragen rechnen mit
    /// Tragetagen. Gibt `true` zurück, wenn dabei ein lange nicht getragenes Teil dran war.
    @discardableResult
    static func wear(_ garments: [Garment], occasion: Occasion, context: ModelContext, badges: BadgeStore, now: Date = .now) -> Bool {
        guard !garments.isEmpty else { return false }
        var woke = false
        var previous: [UUID: Date?] = [:]
        for garment in garments {
            if WearMath.isSleeper(lastWorn: garment.lastWorn, addedAt: garment.addedAt, now: now) { woke = true }
            if let last = garment.lastWorn, Calendar.current.isDate(last, inSameDayAs: now) { continue }
            previous.updateValue(garment.lastWorn, forKey: garment.uid)
            garment.wearCount += 1
            garment.lastWorn = now
        }
        let event = WearEvent(date: now, occasion: occasion, garmentIDs: garments.map(\.uid))
        event.previous = previous
        context.insert(event)
        try? context.save()
        badges.evaluate("sleeper", when: woke)
        evaluate(context: context, badges: badges)
        Haptics.success()
        return woke
    }

    /// Nimmt einen Eintrag „heute getragen“ zurück. Steht ein Teil am selben Tag noch in einem anderen Eintrag, bleibt
    /// der Tragetag gezählt und gehört ab dann zu jenem Eintrag.
    static func undo(_ event: WearEvent, context: ModelContext) {
        let garments = (try? context.fetch(FetchDescriptor<Garment>())) ?? []
        let events = (try? context.fetch(FetchDescriptor<WearEvent>())) ?? []
        let sameDay = events.filter { $0 !== event && Calendar.current.isDate($0.date, inSameDayAs: event.date) }
        for (id, before) in event.previous {
            if let other = sameDay.first(where: { $0.garmentIDs.contains(id) }) {
                var kept = other.previous
                kept.updateValue(before, forKey: id)
                other.previous = kept
            } else if let garment = garments.first(where: { $0.uid == id }) {
                garment.wearCount = max(garment.wearCount - 1, 0)
                garment.lastWorn = before
            }
        }
        context.delete(event)
        try? context.save()
        Haptics.tick()
    }

    /// Doppelt erkanntes Teil zusammenlegen: Tragetage zählen, gemeinsame Tage nur einmal; Preis und Foto gehen mit,
    /// wo sie fehlen. Pläne, eigene Kombis und Einträge zeigen danach auf das verbleibende Teil.
    static func merge(_ garment: Garment, into target: Garment, context: ModelContext, defaults: UserDefaults = .standard) {
        let events = (try? context.fetch(FetchDescriptor<WearEvent>())) ?? []
        func days(_ id: UUID) -> Set<Date> {
            Set(events.filter { $0.garmentIDs.contains(id) }.map { Calendar.current.startOfDay(for: $0.date) })
        }
        let shared = days(garment.uid).intersection(days(target.uid)).count
        target.wearCount = max(target.wearCount + garment.wearCount - shared, target.wearCount, garment.wearCount)
        if let last = garment.lastWorn, last > (target.lastWorn ?? .distantPast) { target.lastWorn = last }
        if target.price == nil { target.price = garment.price }
        if target.photo == nil { target.photo = garment.photo }
        target.addedAt = min(target.addedAt, garment.addedAt)
        let old = garment.uid, new = target.uid
        for event in events where event.garmentIDs.contains(old) {
            var seen = Set<UUID>()
            let ids = event.garmentIDs.map { $0 == old ? new : $0 }.filter { seen.insert($0).inserted }
            event.garmentIDsRaw = ids.map(\.uuidString).joined(separator: ",")
            var previous = event.previous
            if let before = previous.removeValue(forKey: old), previous[new] == nil { previous.updateValue(before, forKey: new) }
            event.previous = previous
        }
        PlanStore.replace(old, with: new, defaults: defaults)
        OwnOutfits.replace(old, with: new, defaults: defaults)
        context.delete(garment)
        try? context.save()
        Haptics.success()
    }

    /// Teil entfernen, auch aus Plänen und eigenen Kombis, damit nirgends eine Lücke bleibt.
    static func remove(_ garment: Garment, context: ModelContext, defaults: UserDefaults = .standard) {
        PlanStore.replace(garment.uid, with: nil, defaults: defaults)
        OwnOutfits.replace(garment.uid, with: nil, defaults: defaults)
        context.delete(garment)
        try? context.save()
    }

    /// Löscht wirklich alles, was diese App über den Nutzer gespeichert hat. Die gewählte Sprache bleibt.
    static func deleteAll(context: ModelContext, badges: BadgeStore, defaults: UserDefaults = .standard) {
        try? context.delete(model: Garment.self)
        try? context.delete(model: Look.self)
        try? context.delete(model: WearEvent.self)
        try? context.save()
        badges.reset()
        MorningReminder.off()
        clearSettings(defaults)
    }

    static func clearSettings(_ defaults: UserDefaults) {
        for key in defaults.dictionaryRepresentation().keys where key.hasPrefix("stilfaden.") { defaults.removeObject(forKey: key) }
    }

    static func evaluate(context: ModelContext, badges: BadgeStore) {
        let garments = (try? context.fetch(FetchDescriptor<Garment>())) ?? []
        let looks = (try? context.fetchCount(FetchDescriptor<Look>())) ?? 0
        let events = (try? context.fetch(FetchDescriptor<WearEvent>())) ?? []
        badges.evaluate("first_look", when: looks > 0)
        badges.evaluate("first_piece", when: !garments.isEmpty)
        badges.evaluate("closet_10", when: garments.count >= 10)
        badges.evaluate("closet_25", when: garments.count >= 25)
        badges.evaluate("first_wear", when: !events.isEmpty)
        badges.evaluate("streak_7", when: Streaks.compute(dates: events.map(\.date)).current >= 7)
        badges.evaluate("thirty", when: garments.contains { $0.wearCount >= WearMath.wearGoal })
    }

    /// Gibt es ein Teil mit diesem Namen schon?
    static func owned(_ name: String, in garments: [Garment]) -> Garment? {
        let key = name.trimmingCharacters(in: .whitespaces).lowercased()
        guard !key.isEmpty else { return nil }
        return garments.first { $0.name.trimmingCharacters(in: .whitespaces).lowercased() == key }
    }

    /// Schon bekanntes Teil: zuerst über die Wiedererkennung der KI, sonst über den gleichen Namen.
    static func match(_ item: DetectedItem, in garments: [Garment]) -> Garment? {
        if !item.ownedMatch.isEmpty, let found = owned(item.ownedMatch, in: garments) { return found }
        return owned(item.name, in: garments)
    }

    /// Freier Name für ein zweites, gleich benanntes Teil: „Weißes T-Shirt 2“.
    static func freeName(_ name: String, taken: [String]) -> String {
        let used = Set(taken.map { $0.lowercased() })
        guard used.contains(name.lowercased()) else { return name }
        var number = 2
        while used.contains("\(name) \(number)".lowercased()) { number += 1 }
        return "\(name) \(number)"
    }
}

// MARK: - Beispiel-Schrank für Bildschirmfotos (`-seedDemo YES`)

extension Wardrobe {
    static func demoAnalysis() -> Data? {
        let name = AppLang.current == "de" ? "DemoOutfit" : "DemoOutfit-\(AppLang.current)"
        let url = Bundle.main.url(forResource: name, withExtension: "json") ?? Bundle.main.url(forResource: "DemoOutfit", withExtension: "json")
        return url.flatMap { try? Data(contentsOf: $0) }
    }

    #if DEBUG
    /// Legt den Beispiel-Schrank neu an und ersetzt dabei, was von einem früheren Startargument da ist.
    static func seedDemo(context: ModelContext, badges: BadgeStore, now: Date = .now, wornToday: Bool = false,
                         defaults: UserDefaults = .standard) {
        // Einzeln löschen: Die Seiten sind beim Start schon aufgebaut und sollen das sofort mitbekommen.
        for garment in (try? context.fetch(FetchDescriptor<Garment>())) ?? [] { context.delete(garment) }
        for look in (try? context.fetch(FetchDescriptor<Look>())) ?? [] { context.delete(look) }
        for event in (try? context.fetch(FetchDescriptor<WearEvent>())) ?? [] { context.delete(event) }
        try? context.save()
        badges.reset()
        clearSettings(defaults)
        let calendar = Calendar.current
        func ago(_ days: Int) -> Date { calendar.date(byAdding: .day, value: -days, to: now) ?? now }

        struct Piece {
            let key: String
            let category: GarmentCategory
            let shade: String
            let hex: String
            let formality: Int
            let warmth: Warmth
            let occasions: [Occasion]
            let price: Double
            let wears: Int
            let last: Int
            let added: Int
            let photo: String
        }
        // Herkunft der Bilder: Apps/Stilfaden/BILDNACHWEISE.md.
        let pieces: [Piece] = [
            Piece(key: "demo.sneakers", category: .shoes, shade: "shade.white", hex: "#F2F2F0", formality: 2, warmth: .medium,
                  occasions: [.casual, .date, .outdoor], price: 110, wears: 58, last: 3, added: 420, photo: "teil-sneaker"),
            Piece(key: "demo.darkjeans", category: .bottom, shade: "shade.navy", hex: "#1F2A44", formality: 2, warmth: .medium,
                  occasions: [.casual, .date, .outdoor], price: 89, wears: 46, last: 3, added: 400, photo: "teil-jeans"),
            Piece(key: "demo.stripes", category: .top, shade: "shade.white", hex: "#EFEFEC", formality: 2, warmth: .light,
                  occasions: [.casual, .outdoor], price: 60, wears: 24, last: 3, added: 300, photo: "teil-shirt"),
            Piece(key: "demo.pullover", category: .top, shade: "shade.beige", hex: "#D8CEBE", formality: 2, warmth: .warm,
                  occasions: [.casual, .work], price: 49, wears: 18, last: 4, added: 210, photo: "teil-pullover"),
            Piece(key: "demo.bag", category: .bag, shade: "shade.black", hex: "#2A2A2C", formality: 3, warmth: .medium,
                  occasions: [.casual, .work, .date], price: 95, wears: 15, last: 4, added: 260, photo: "teil-tasche"),
            Piece(key: "demo.beanie", category: .accessory, shade: "shade.navy", hex: "#1E273F", formality: 2, warmth: .warm,
                  occasions: [.casual, .outdoor], price: 22, wears: 11, last: 101, added: 340, photo: "teil-muetze"),
            Piece(key: "demo.yellowdress", category: .dress, shade: "shade.yellow", hex: "#E0B24A", formality: 3, warmth: .light,
                  occasions: [.date, .festive], price: 75, wears: 5, last: 223, added: 380, photo: "teil-kleid")
        ]
        var made: [String: Garment] = [:]
        for piece in pieces {
            let url = Bundle.main.url(forResource: piece.photo, withExtension: "png")
            let garment = Garment(name: T(piece.key), category: piece.category, colorName: T(piece.shade), colorHex: piece.hex,
                                  formality: piece.formality, warmth: piece.warmth, occasions: piece.occasions, price: piece.price,
                                  photo: url.flatMap { try? Data(contentsOf: $0) })
            garment.wearCount = piece.wears
            garment.lastWorn = ago(piece.last)
            garment.addedAt = ago(piece.added)
            context.insert(garment)
            made[piece.key] = garment
        }
        func ids(_ keys: [String]) -> [UUID] { keys.compactMap { made[$0]?.uid } }

        // Getragene Tage: abwechselnd Ringelshirt und Pullover, dazu immer dieselbe Hose und dieselben Schuhe.
        for day in [3, 7, 10, 14, 17, 21] {
            context.insert(WearEvent(date: ago(day), occasion: .casual, garmentIDs: ids(["demo.stripes", "demo.darkjeans", "demo.sneakers"])))
        }
        for day in [4, 9, 11, 16, 18, 22] {
            let bag = [4, 11, 18].contains(day) ? ["demo.bag"] : []
            context.insert(WearEvent(date: ago(day), occasion: .casual, garmentIDs: ids(["demo.pullover", "demo.darkjeans", "demo.sneakers"] + bag)))
        }
        let planned = ["demo.stripes", "demo.darkjeans", "demo.sneakers"]
        PlanStore.set(ids(planned), for: now, defaults: defaults)
        if let data = demoAnalysis(), let demo = try? JSONDecoder().decode(OutfitAnalysis.self, from: data) {
            let url = Bundle.main.url(forResource: "demo-scan", withExtension: "jpg")
            let look = Look(analysis: demo, occasion: .casual, isPiece: false, photo: url.flatMap { try? Data(contentsOf: $0) })
            look.date = ago(1)
            context.insert(look)
        }
        try? context.save()
        if wornToday { wear(planned.compactMap { made[$0] }, occasion: .casual, context: context, badges: badges, now: now) }
        evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
        // Nur die Anzeige unter „Ich“: Es wird weder gefragt noch eine Mitteilung geplant.
        defaults.set(7 * 60 + 30, forKey: MorningReminder.key)
        if OnboardingStore.load().values.isEmpty {
            OnboardingStore.save(OnboardingAnswers(values: ["style": "casual", "occasions": "casual,work", "colors": "neutral", "goal": "wear_more"]))
        }
    }
    #endif
}

/// Beispiel für „Vor dem Kauf“, solange kein Dienst antwortet (nur Testfassungen): braune Lederschuhe aus dem Laden.
/// Das Ergebnis trägt immer den Hinweis „Beispiel, keine echte Auswertung“.
enum DemoPurchase {
    static func shown(_ output: OutfitAnalysis) -> (image: UIImage, analysis: OutfitAnalysis)? {
        guard let image = UIImage(named: "teil-lederschuhe"), var item = output.items.first else { return nil }
        item.name = T("demo.leathershoes")
        item.category = GarmentCategory.shoes.rawValue
        item.colorName = T("shade.brown")
        item.colorHex = "#7A5A44"
        item.material = ""
        item.formality = 3
        item.warmth = Warmth.medium.rawValue
        item.occasions = [Occasion.work.rawValue, Occasion.casual.rawValue]
        item.ownedMatch = ""
        var analysis = output
        analysis.items = [item]
        return (image, analysis)
    }
}

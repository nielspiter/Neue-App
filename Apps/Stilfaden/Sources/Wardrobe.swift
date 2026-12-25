import SwiftUI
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

    static func seedDemo(context: ModelContext, badges: BadgeStore, now: Date = .now) {
        let mark = "stilfaden.demo.language", defaults = UserDefaults.standard
        if ((try? context.fetchCount(FetchDescriptor<Garment>())) ?? 0) > 0 {
            // Fotos in einer anderen Sprache: den Beispiel-Schrank mit den Namen dieser Sprache neu anlegen.
            guard let last = defaults.string(forKey: mark), last != AppLang.current else { return }
            deleteAll(context: context, badges: badges)
        }
        defaults.set(AppLang.current, forKey: mark)
        let day: TimeInterval = 86_400
        func ago(_ days: Double) -> Date { now.addingTimeInterval(-days * day) }

        struct Piece {
            let key: String
            let category: GarmentCategory
            let shade: String
            let hex: String
            let formality: Int
            let warmth: Warmth
            let occasions: [Occasion]
            let price: Double?
            let wears: Int
            let last: Double?
            let added: Double
            var photo: String?
            var check = false
        }
        // Freigestellte Bilder aus freien Fotos (CC0, Herkunft in qa/beispielfotos/Stilfaden/LIZENZEN.md).
        let pieces: [Piece] = [
            Piece(key: "demo.blouse", category: .top, shade: "shade.white", hex: "#F4F1EA", formality: 3, warmth: .light,
                  occasions: [.work, .casual, .date], price: 39, wears: 24, last: 3, added: 200),
            Piece(key: "demo.sage", category: .top, shade: "shade.green", hex: "#9CAF88", formality: 3, warmth: .medium,
                  occasions: [.work, .casual], price: 59, wears: 9, last: 6, added: 120),
            Piece(key: "demo.stripes", category: .top, shade: "shade.white", hex: "#F2F2EE", formality: 2, warmth: .light,
                  occasions: [.casual, .outdoor], price: 25, wears: 31, last: 5, added: 300, photo: "demo-shirt-streifen"),
            Piece(key: "demo.silk", category: .top, shade: "shade.red", hex: "#6E1F33", formality: 4, warmth: .light,
                  occasions: [.date, .festive], price: 79, wears: 2, last: 120, added: 160),
            Piece(key: "demo.darkjeans", category: .bottom, shade: "shade.navy", hex: "#1F2A44", formality: 2, warmth: .medium,
                  occasions: [.casual, .date, .outdoor], price: 89, wears: 46, last: 1.5, added: 400),
            Piece(key: "demo.green", category: .bottom, shade: "shade.green", hex: "#1F3A2E", formality: 4, warmth: .medium,
                  occasions: [.work, .date, .casual], price: 69, wears: 11, last: 6, added: 150),
            Piece(key: "demo.dress", category: .dress, shade: "shade.black", hex: "#1B1B1D", formality: 4, warmth: .light,
                  occasions: [.festive, .date, .work], price: 95, wears: 5, last: 95, added: 220),
            Piece(key: "demo.sneakers", category: .shoes, shade: "shade.white", hex: "#F2F2F0", formality: 2, warmth: .medium,
                  occasions: [.casual, .work, .date], price: 110, wears: 58, last: 1.5, added: 380, photo: "demo-sneaker-weiss"),
            Piece(key: "demo.loafers", category: .shoes, shade: "shade.brown", hex: "#5A3A25", formality: 4, warmth: .medium,
                  occasions: [.work, .date, .festive], price: 129, wears: 14, last: 6, added: 210),
            Piece(key: "demo.coat", category: .outerwear, shade: "shade.grey", hex: "#3A3B3F", formality: 4, warmth: .warm,
                  occasions: [.work, .date, .festive], price: 189, wears: 22, last: 6, added: 330),
            Piece(key: "demo.cream", category: .top, shade: "shade.beige", hex: "#E6DCC8", formality: 2, warmth: .warm,
                  occasions: [.casual, .outdoor], price: 49, wears: 12, last: 4, added: 90),
            Piece(key: "demo.lightjeans", category: .bottom, shade: "shade.blue", hex: "#8EAACB", formality: 2, warmth: .medium,
                  occasions: [.casual, .outdoor], price: 49, wears: 19, last: 4, added: 260, photo: "demo-jeans-hell"),
            Piece(key: "demo.houndstooth", category: .bottom, shade: "shade.grey", hex: "#7D7A76", formality: 4, warmth: .medium,
                  occasions: [.work, .date], price: 79, wears: 7, last: 9, added: 140, photo: "demo-stoffhose-grau"),
            Piece(key: "demo.scarf", category: .accessory, shade: "shade.yellow", hex: "#D1A23A", formality: 2, warmth: .warm,
                  occasions: [.casual, .outdoor], price: nil, wears: 0, last: nil, added: 60, check: true)
        ]
        var ids: [String: UUID] = [:]
        for piece in pieces {
            let url = piece.photo.flatMap { Bundle.main.url(forResource: $0, withExtension: "png") }
            let garment = Garment(name: T(piece.key), category: piece.category, colorName: T(piece.shade), colorHex: piece.hex,
                                  formality: piece.formality, warmth: piece.warmth, occasions: piece.occasions, price: piece.price,
                                  photo: url.flatMap { try? Data(contentsOf: $0) })
            garment.needsCheck = piece.check
            garment.wearCount = piece.wears
            garment.lastWorn = piece.last.map(ago)
            garment.addedAt = ago(piece.added)
            context.insert(garment)
            ids[piece.key] = garment.uid
        }
        func set(_ keys: String...) -> [UUID] { keys.compactMap { ids[$0] } }

        // Eine selbst gebaute Kombi steht auf „Heute“ vorn.
        OwnOutfits.add(set("demo.stripes", "demo.green", "demo.sneakers"))
        // Getragene Tage für Kalender und Serie.
        for offset in [1, 2, 3, 4, 6, 7, 9, 10, 11, 14, 15, 17, 18, 20] {
            let work = offset % 2 == 0
            let worn = work ? set("demo.blouse", "demo.houndstooth", "demo.loafers") : set("demo.stripes", "demo.darkjeans", "demo.sneakers")
            context.insert(WearEvent(date: ago(Double(offset)), occasion: work ? .work : .casual, garmentIDs: worn))
        }
        if let data = demoAnalysis(), let demo = try? JSONDecoder().decode(OutfitAnalysis.self, from: data) {
            let url = Bundle.main.url(forResource: "demo-scan", withExtension: "jpg")
            let look = Look(analysis: demo, occasion: .casual, isPiece: false, photo: url.flatMap { try? Data(contentsOf: $0) })
            look.date = ago(1)
            context.insert(look)
        }
        try? context.save()
        evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
    }
}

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
        let day = Calendar.current.startOfDay(for: event.date)
        /// Letzter Tragetag ohne diesen Eintrag. Wurde das Teil danach noch getragen, ändert sich nichts.
        func lastWorn(_ garment: Garment, before: Date?) -> Date? {
            if let last = garment.lastWorn, Calendar.current.startOfDay(for: last) > day { return last }
            let others = events.filter { $0 !== event && $0.garmentIDs.contains(garment.uid) }.map(\.date)
            return ([before].compactMap { $0 } + others).max()
        }
        var counted = event.previous
        // Alte Einträge ohne gemerkten Stand: Sie haben damals jedes Teil einmal gezählt.
        if !Calendar.current.isDateInToday(event.date) {
            for id in event.garmentIDs where counted[id] == nil && !sameDay.contains(where: { $0.garmentIDs.contains(id) }) {
                counted.updateValue(nil, forKey: id)
            }
        }
        for (id, before) in counted {
            if let other = sameDay.first(where: { $0.garmentIDs.contains(id) }) {
                var kept = other.previous
                kept.updateValue(before, forKey: id)
                other.previous = kept
            } else if let garment = garments.first(where: { $0.uid == id }) {
                garment.wearCount = max(garment.wearCount - 1, 0)
                let last = lastWorn(garment, before: before)
                // Kein anderer Tag bekannt, aber noch Tragetage gezählt: „nie getragen“ wäre dann falsch.
                if last != nil || garment.wearCount == 0 || event.previous.keys.contains(id) { garment.lastWorn = last }
                // Spätere Einträge haben sich diesen Tag als „davor getragen“ gemerkt. Den gibt es jetzt nicht mehr.
                for later in events where later !== event {
                    var kept = later.previous
                    guard case let known?? = kept[id], Calendar.current.isDate(known, inSameDayAs: event.date) else { continue }
                    kept.updateValue(before, forKey: id)
                    later.previous = kept
                }
            }
        }
        context.delete(event)
        try? context.save()
        Haptics.tick()
    }

    /// Einen vergangenen Tag nachtragen oder ändern. Jedes Teil zählt auch hier höchstens einmal am Tag; ein früherer Tag
    /// verschiebt „zuletzt getragen“ nicht zurück. Gibt den neuen Eintrag zurück.
    @discardableResult
    static func log(_ garments: [Garment], on day: Date, occasion: Occasion, replacing old: WearEvent? = nil, context: ModelContext,
                    badges: BadgeStore, now: Date = .now) -> WearEvent? {
        let calendar = Calendar.current
        guard !garments.isEmpty, calendar.startOfDay(for: day) <= calendar.startOfDay(for: now) else { return nil }
        let noon = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: day) ?? day
        let date = old?.date ?? (calendar.isDate(day, inSameDayAs: now) ? now : noon)
        let counts = Dictionary(garments.map { ($0.uid, $0.wearCount) }, uniquingKeysWith: { first, _ in first })
        if let old { undo(old, context: context) }
        let events = ((try? context.fetch(FetchDescriptor<WearEvent>())) ?? []).filter { calendar.isDate($0.date, inSameDayAs: date) }
        var previous: [UUID: Date?] = [:]
        for garment in garments {
            if events.contains(where: { $0.garmentIDs.contains(garment.uid) }) { continue }
            // Der Tag zählt schon, außer das Zurücknehmen eben hat ihn abgezogen.
            let released = garment.wearCount < (counts[garment.uid] ?? 0)
            if !released, let last = garment.lastWorn, calendar.isDate(last, inSameDayAs: date) { continue }
            previous.updateValue(garment.lastWorn, forKey: garment.uid)
            garment.wearCount += 1
            garment.lastWorn = max(garment.lastWorn ?? date, date)
        }
        let event = WearEvent(date: date, occasion: occasion, garmentIDs: garments.map(\.uid))
        event.previous = previous
        context.insert(event)
        try? context.save()
        evaluate(context: context, badges: badges)
        return event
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
        try? context.deleteEach(Garment.self)
        try? context.deleteEach(Look.self)
        try? context.deleteEach(WearEvent.self)
        try? context.save()
        badges.reset()
        SeriesQueue.standard.clear()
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

    /// Eigene Teile, nach denen bei einem erkannten Teil gefragt wird („Ist das dein Hellblaues Hemd?“), das ähnlichste zuerst.
    /// Leer, wenn es schon sicher bekannt ist oder nichts Ähnliches im Schrank liegt. Verglichen wird mit allen Teilen.
    static func guesses(_ item: DetectedItem, in garments: [Garment]) -> [Garment] {
        guard match(item, in: garments) == nil else { return [] }
        return OwnedGuess.candidates(for: item.piece, in: garments.map(\.piece)).compactMap { id in garments.first { $0.uid == id } }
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
            Piece(key: "demo.darkjeans", category: .bottom, shade: "shade.blue", hex: "#2F4670", formality: 2, warmth: .medium,
                  occasions: [.casual, .date, .outdoor], price: 89, wears: 46, last: 3, added: 400, photo: "teil-jeans"),
            Piece(key: "demo.blueshirt", category: .top, shade: "shade.blue", hex: "#A4B9DA", formality: 2, warmth: .light,
                  occasions: [.casual, .outdoor], price: 60, wears: 24, last: 3, added: 300, photo: "teil-hemd"),
            Piece(key: "demo.pullover", category: .top, shade: "shade.beige", hex: "#E6DCC8", formality: 2, warmth: .warm,
                  occasions: [.casual, .work], price: 49, wears: 18, last: 4, added: 210, photo: "teil-pullover"),
            Piece(key: "demo.chinos", category: .bottom, shade: "shade.navy", hex: "#252C42", formality: 3, warmth: .medium,
                  occasions: [.casual, .work, .date], price: 79, wears: 15, last: 4, added: 260, photo: "teil-chino"),
            Piece(key: "demo.scarf", category: .accessory, shade: "shade.grey", hex: "#8E8E93", formality: 2, warmth: .warm,
                  occasions: [.casual, .outdoor], price: 22, wears: 10, last: 101, added: 340, photo: "teil-schal"),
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

        // Getragene Tage: abwechselnd Hemd mit dunkler Jeans und Pullover mit Chino.
        for day in [3, 7, 10, 14, 17, 21] {
            context.insert(WearEvent(date: ago(day), occasion: .casual, garmentIDs: ids(["demo.blueshirt", "demo.darkjeans"])))
        }
        for day in [4, 9, 11, 16, 18, 22] {
            context.insert(WearEvent(date: ago(day), occasion: .casual, garmentIDs: ids(["demo.pullover", "demo.chinos"])))
        }
        // Das Wetter gilt im Beispiel als heute gewählt.
        defaults.set(now.timeIntervalSince1970, forKey: DayChoice.weatherDayKey)
        let planned = ["demo.blueshirt", "demo.darkjeans"]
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

    /// Weitere Teile und Zustände für einzelne Fotos, durch Doppelpunkt getrennt (`-seedExtra coat:shoes:own`):
    /// `coat`, `shoes`, `whiteshirt`, `bag` (gleiche Art wie das Kauf-Beispiel), `backpack` (nur gleiche Farbe),
    /// `own` (eigene Kombi ohne Jacke und Schuhe statt der geplanten), `oldweather` (Wetter von vorgestern),
    /// `noweather` (Wetter nie gewählt), `owncoat` (eigene Kombi mit Mantel), `small` (nur ein Oberteil, eine Hose, ein Paar Schuhe).
    static func seedExtras(_ list: String, context: ModelContext, defaults: UserDefaults = .standard, now: Date = .now) {
        let wanted = Set(list.split(separator: ":").map(String.init))
        func add(_ key: String, _ category: GarmentCategory, _ hex: String, _ formality: Int, _ warmth: Warmth) {
            let garment = Garment(name: T(key), category: category, colorName: "", colorHex: hex, formality: formality, warmth: warmth,
                                  occasions: [.casual, .work], price: nil, photo: nil)
            garment.wearCount = 6
            garment.lastWorn = Calendar.current.date(byAdding: .day, value: -9, to: now)
            garment.addedAt = Calendar.current.date(byAdding: .day, value: -60, to: now) ?? now
            context.insert(garment)
        }
        if wanted.contains("coat") { add("starter.coat", .outerwear, "#D8CBB3", 3, .warm) }
        if wanted.contains("shoes") { add("starter.leather.shoes", .shoes, "#6B4428", 3, .medium) }
        if wanted.contains("whiteshirt") { add("demo.whiteshirt", .top, "#F6F4EE", 3, .light) }
        if wanted.contains("bag") { add("demo.blackbag", .bag, "#262628", 3, .medium) }
        if wanted.contains("backpack") { add("demo.backpack", .bag, "#262628", 2, .medium) }
        if wanted.contains("own") {
            let ids = PlanStore.ids(for: now, defaults: defaults)
            PlanStore.set([], for: now, defaults: defaults)
            OwnOutfits.add(ids, defaults: defaults)
        }
        // Eine eigene Kombi mit Mantel: passt bei Wärme nicht und bleibt trotzdem tragbar.
        if wanted.contains("owncoat") {
            let all = (try? context.fetch(FetchDescriptor<Garment>(sortBy: [SortDescriptor(\.name)]))) ?? []
            let ids = [GarmentCategory.top, .bottom, .outerwear].compactMap { kind in all.first { $0.category == kind }?.uid }
            OwnOutfits.add(ids, defaults: defaults)
        }
        // Kleiner Schrank: nur ein Oberteil, eine Hose, ein Paar Schuhe.
        if wanted.contains("small") {
            let all = (try? context.fetch(FetchDescriptor<Garment>(sortBy: [SortDescriptor(\.name)]))) ?? []
            var kept = Set<GarmentCategory>()
            for garment in all {
                let stays = [.top, .bottom, .shoes].contains(garment.category) && kept.insert(garment.category).inserted
                if !stays { context.delete(garment) }
            }
            PlanStore.set([], for: now, defaults: defaults)
        }
        if wanted.contains("noweather") { defaults.removeObject(forKey: DayChoice.weatherDayKey) }
        if wanted.contains("oldweather") { defaults.set(now.timeIntervalSince1970 - 3 * 86_400, forKey: DayChoice.weatherDayKey) }
        try? context.save()
    }
    #endif
}

/// Nur für automatische Bildschirmfotos (`-shotResult several`): das Ergebnis bei mehreren Personen ohne Hauptperson.
enum DemoSeveral {
    static func shown(_ output: OutfitAnalysis, image: UIImage, isDemo: Bool) -> (image: UIImage, analysis: OutfitAnalysis)? {
        guard isDemo, UserDefaults.standard.string(forKey: "shotResult") == "several" else { return nil }
        var analysis = output
        analysis.isClothing = false
        analysis.items = []
        analysis.note = ""
        analysis.severalPeople = true
        return (image, analysis)
    }
}

/// Beispiel für „Vor dem Kauf“, solange kein Dienst antwortet (nur Testfassungen): eine Handtasche aus dem Laden.
/// Das Ergebnis trägt immer den Hinweis „Beispiel, keine echte Auswertung“.
enum DemoPurchase {
    static func shown(_ output: OutfitAnalysis) -> (image: UIImage, analysis: OutfitAnalysis)? {
        guard let image = UIImage(named: "teil-tasche"), var item = output.items.first else { return nil }
        item.name = T("demo.bag")
        item.category = GarmentCategory.bag.rawValue
        item.colorName = T("shade.black")
        item.colorHex = "#2A2A2C"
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

import SwiftUI
import SwiftData
import PhotoCore

@main
struct StilfadenApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)

    init() {
        let demo = Bundle.main.url(forResource: "DemoOutfit", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                plan: { answers, next in
                    StyleThreadView(answers: answers, onContinue: next)
                },
                main: { RootView() }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
        }
        .modelContainer(for: [Garment.self, Look.self, WearEvent.self])
    }
}

/// Alles, was beim Tragen, Speichern und Auswerten im Schrank passiert.
@MainActor
enum Wardrobe {
    /// Teile als "heute getragen" eintragen. Gibt `true` zurück, wenn dabei ein Schläfer geweckt wurde.
    @discardableResult
    static func wear(_ garments: [Garment], occasion: Occasion, context: ModelContext, badges: BadgeStore, now: Date = .now) -> Bool {
        guard !garments.isEmpty else { return false }
        var woke = false
        for garment in garments {
            if WearMath.isSleeper(lastWorn: garment.lastWorn, addedAt: garment.addedAt, now: now) { woke = true }
            garment.wearCount += 1
            garment.lastWorn = now
        }
        context.insert(WearEvent(date: now, occasion: occasion, garmentIDs: garments.map(\.uid)))
        try? context.save()
        badges.evaluate("sleeper", when: woke)
        evaluate(context: context, badges: badges)
        Haptics.success()
        return woke
    }

    static func wornToday(_ events: [WearEvent]) -> Bool {
        events.contains { Calendar.current.isDateInToday($0.date) }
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
        return garments.first { $0.name.lowercased() == key }
    }

    /// Schon bekanntes Teil: zuerst über die Wiedererkennung der KI, sonst über den gleichen Namen.
    static func match(_ item: DetectedItem, in garments: [Garment]) -> Garment? {
        if !item.ownedMatch.isEmpty, let found = owned(item.ownedMatch, in: garments) { return found }
        return owned(item.name, in: garments)
    }

    /// Beispiel-Schrank für Bildschirmfotos (`-seedDemo YES`).
    static func seedDemo(context: ModelContext, badges: BadgeStore) {
        guard ((try? context.fetchCount(FetchDescriptor<Garment>())) ?? 0) == 0 else { return }
        let day: TimeInterval = 86_400
        let now = Date.now
        @discardableResult
        func add(_ name: String, _ cat: GarmentCategory, _ color: String, _ hex: String, _ formality: Int, _ warmth: Warmth,
                 _ occasions: [Occasion], price: Double?, wears: Int, lastDays: Double?, addedDays: Double, photo: String? = nil, check: Bool = false) -> Garment {
            // Freie Fotos (CC0, Herkunft in qa/beispielfotos/Stilfaden/LIZENZEN.md), ohne Gesicht und ohne Marke.
            let data = photo.flatMap { Bundle.main.url(forResource: $0, withExtension: "jpg") }.flatMap { try? Data(contentsOf: $0) }
            let g = Garment(name: name, category: cat, colorName: color, colorHex: hex, formality: formality, warmth: warmth, occasions: occasions, price: price, photo: data)
            g.needsCheck = check
            g.wearCount = wears
            g.lastWorn = lastDays.map { now.addingTimeInterval(-$0 * day) }
            g.addedAt = now.addingTimeInterval(-addedDays * day)
            context.insert(g)
            return g
        }
        let de = Locale.current.language.languageCode?.identifier == "de"
        let blouse = add(de ? "Weiße Oxford-Bluse" : "White oxford shirt", .top, de ? "Weiß" : "White", "#F4F1EA", 3, .light, [.work, .casual, .date], price: 39, wears: 24, lastDays: 3, addedDays: 200)
        add(de ? "Feinstrick-Pullover Salbei" : "Sage fine-knit jumper", .top, de ? "Salbei" : "Sage", "#9CAF88", 3, .medium, [.work, .casual], price: 59, wears: 9, lastDays: 6, addedDays: 120)
        let striped = add(de ? "Gestreiftes Langarmshirt" : "Striped long-sleeve tee", .top, de ? "Schwarz/Weiß" : "Black/white", "#2B2B2B", 2, .light, [.casual, .outdoor], price: 25, wears: 31, lastDays: 1.5, addedDays: 300, photo: "demo-shirt-streifen")
        add(de ? "Bordeaux-Seidentop" : "Burgundy silk top", .top, "Bordeaux", "#6E1F33", 4, .light, [.date, .festive], price: 79, wears: 2, lastDays: 120, addedDays: 160)
        let darkJeans = add(de ? "Dunkle Straight-Jeans" : "Dark straight jeans", .bottom, de ? "Dunkelblau" : "Dark blue", "#1F2A44", 2, .medium, [.casual, .date, .outdoor], price: 89, wears: 46, lastDays: 1.5, addedDays: 400)
        let greenTrousers = add(de ? "Dunkelgrüne Bundfaltenhose" : "Dark green pleated trousers", .bottom, de ? "Dunkelgrün" : "Dark green", "#1F3A2E", 4, .medium, [.work, .date], price: 69, wears: 11, lastDays: 6, addedDays: 150, photo: "demo-hose-dunkelgruen")
        add(de ? "Schwarzes Midikleid" : "Black midi dress", .dress, de ? "Schwarz" : "Black", "#1B1B1D", 4, .light, [.festive, .date, .work], price: 95, wears: 5, lastDays: 95, addedDays: 220, photo: "demo-kleid-schwarz")
        let sneakers = add(de ? "Weiße Sneaker" : "White sneakers", .shoes, de ? "Weiß" : "White", "#F2F2F0", 2, .medium, [.casual, .work, .date], price: 110, wears: 58, lastDays: 1.5, addedDays: 380, photo: "demo-sneaker-weiss")
        let loafers = add(de ? "Braune Loafer" : "Brown loafers", .shoes, de ? "Braun" : "Brown", "#5A3A25", 4, .medium, [.work, .date, .festive], price: 129, wears: 14, lastDays: 6, addedDays: 210)
        add(de ? "Wollmantel Anthrazit" : "Charcoal wool coat", .outerwear, de ? "Anthrazit" : "Charcoal", "#3A3B3F", 4, .warm, [.work, .date, .festive], price: 189, wears: 22, lastDays: 6, addedDays: 330)
        add(de ? "Cremefarbener Grobstrick-Pullover" : "Cream chunky-knit jumper", .top, de ? "Creme" : "Cream", "#E6DCC8", 2, .warm, [.casual, .outdoor], price: 49, wears: 12, lastDays: 4, addedDays: 90, photo: "demo-strickpullover-creme")
        add(de ? "Helle Skinny-Jeans" : "Light skinny jeans", .bottom, de ? "Hellblau" : "Light blue", "#8EAACB", 2, .medium, [.casual, .outdoor], price: 49, wears: 19, lastDays: 4, addedDays: 260, photo: "demo-jeans-hell")
        let trousers = add(de ? "Graue Hahnentritt-Stoffhose" : "Grey houndstooth trousers", .bottom, de ? "Grau" : "Grey", "#7D7A76", 4, .medium, [.work, .date], price: 79, wears: 7, lastDays: 9, addedDays: 140, photo: "demo-stoffhose-grau")
        add(de ? "Senfgelber Schal" : "Mustard scarf", .accessory, de ? "Senf" : "Mustard", "#D1A23A", 2, .warm, [.casual, .outdoor], price: nil, wears: 0, lastDays: nil, addedDays: 60, check: true)

        // Eine selbst gebaute Kombi („Deine Kombi“).
        OwnOutfits.add([striped.uid, greenTrousers.uid, sneakers.uid])

        // Eine Woche "getragen" für Serie und Verlauf.
        for offset in 1...4 {
            context.insert(WearEvent(date: now.addingTimeInterval(-Double(offset) * day), occasion: offset % 2 == 0 ? .work : .casual,
                                     garmentIDs: offset % 2 == 0 ? [blouse.uid, trousers.uid, loafers.uid] : [striped.uid, darkJeans.uid, sneakers.uid]))
        }
        if let url = Bundle.main.url(forResource: "DemoOutfit", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let demo = try? JSONDecoder().decode(OutfitAnalysis.self, from: data) {
            for index in 0..<3 {
                let look = Look(analysis: demo, occasion: index == 1 ? .work : .casual, isPiece: false, photo: nil)
                look.date = now.addingTimeInterval(-Double(index * 2 + 1) * day)
                context.insert(look)
            }
        }
        try? context.save()
        evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
    }
}

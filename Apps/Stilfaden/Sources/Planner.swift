import Foundation
import PhotoCore

/// Ein Teil, wie der Kombi-Planer es sieht (ohne SwiftData, damit es sich gut testen lässt).
struct PlannerPiece: Equatable, Identifiable {
    let id: UUID
    let category: GarmentCategory
    let hex: String
    let formality: Int
    let warmth: Warmth
    let occasions: Set<Occasion>
    let wearCount: Int
    var lastWorn: Date?
    var addedAt: Date
    /// Genaue Art aus dem Namen („Rock“, „Blazer“, „Gürtel“), nil wenn der Name sie nicht verrät (`PieceKind`).
    var kind: String?
    /// Was es dem Namen nach sein kann, nur für die Nachfrage „Ist das dein …?“ (`PieceKind.families`). Leer = der Name verrät es nicht.
    var families: Set<String> = []
}

/// Ein Vorschlag für heute.
struct OutfitSuggestion: Identifiable, Equatable {
    enum Reason: String, Equatable { case colors, occasion, sleeper, rested, weather, formality, fresh, closest, own }

    let pieces: [PlannerPiece]
    /// 0 bis etwa 1.
    let score: Double
    let reasons: [Reason]
    /// Arten, deren Teil nicht zum Anlass gehört, weil im Schrank nichts Passendes ist (leer = alles passt).
    var misfits: [GarmentCategory] = []
    /// Wie oft die Kombi das Wetter verfehlt, etwa leichte Schuhe bei Kälte.
    var strains = 0
    /// Von Hand gebaute und gespeicherte Kombi („Deine Kombi“).
    var isOwn = false

    var id: String { pieces.map(\.id.uuidString).joined(separator: "+") }
    var percent: Int { min(Int((score * 100).rounded()), 100) }
}

/// Kosten pro Tragen und die 30-mal-tragen-Regel.
enum WearMath {
    /// Ziel der bekannten Faustregel: ein Teil mindestens 30-mal tragen.
    static let wearGoal = 30

    static func costPerWear(price: Double?, wears: Int) -> Double? {
        guard let price, price > 0 else { return nil }
        return price / Double(max(wears, 1))
    }

    /// Wie oft noch tragen, bis die Kosten pro Tragen höchstens `target` sind.
    static func wearsUntil(price: Double?, wears: Int, target: Double) -> Int? {
        guard let price, price > 0, target > 0 else { return nil }
        let needed = Int((price / target).rounded(.up))
        return max(needed - wears, 0)
    }

    /// Preis aus einer Eingabe wie "49,90", "120 €", "1.299" oder "1.299,00".
    /// Stehen Punkt und Komma darin, trennt das hintere die Cent. Steht nur eines darin und folgen genau drei Ziffern,
    /// ist es ein Tausenderzeichen.
    static func parsePrice(_ text: String) -> Double? {
        let digits = text.compactMap { character -> Character? in
            if character == "." || character == "," { return character }
            return character.wholeNumberValue.flatMap { (0...9).contains($0) ? Character(String($0)) : nil }
        }
        var clean = String(digits).trimmingCharacters(in: CharacterSet(charactersIn: ".,"))
        let marks = clean.filter { $0 == "." || $0 == "," }
        if let last = clean.lastIndex(where: { $0 == "." || $0 == "," }) {
            let tail = String(clean[clean.index(after: last)...])
            let head = clean[..<last].filter { $0 != "." && $0 != "," }
            let mixed = Set(marks).count == 2
            let isThousands = !mixed && (marks.count > 1 || (tail.count == 3 && head != "0"))
            clean = isThousands ? head + tail : head + "." + tail
        }
        guard let value = Double(clean), value > 0 else { return nil }
        return value
    }

    /// Ein "Schläfer": seit 90 Tagen nicht getragen (oder nie, und schon zwei Wochen im Schrank).
    static func isSleeper(lastWorn: Date?, addedAt: Date, now: Date = .now) -> Bool {
        let day: TimeInterval = 86_400
        if let lastWorn { return now.timeIntervalSince(lastWorn) >= 90 * day }
        return now.timeIntervalSince(addedAt) >= 14 * day
    }
}

/// Farb-Harmonie aus den Hauptfarben der Teile (einfache Regeln, auf dem Gerät).
enum ColorHarmony {
    struct HSB: Equatable { let hue: Double; let saturation: Double; let brightness: Double }

    static func hsb(hex: String) -> HSB? {
        var text = hex.trimmingCharacters(in: .whitespaces)
        if text.hasPrefix("#") { text.removeFirst() }
        guard text.count == 6, let value = UInt32(text, radix: 16) else { return nil }
        let r = Double((value >> 16) & 0xFF) / 255, g = Double((value >> 8) & 0xFF) / 255, b = Double(value & 0xFF) / 255
        let maxV = max(r, g, b), minV = min(r, g, b), delta = maxV - minV
        var hue = 0.0
        if delta > 0 {
            if maxV == r { hue = 60 * (((g - b) / delta).truncatingRemainder(dividingBy: 6)) }
            else if maxV == g { hue = 60 * ((b - r) / delta + 2) }
            else { hue = 60 * ((r - g) / delta + 4) }
        }
        if hue < 0 { hue += 360 }
        return HSB(hue: hue, saturation: maxV == 0 ? 0 : delta / maxV, brightness: maxV)
    }

    /// Wie hell eine Farbe wirkt (0 schwarz bis 1 weiß).
    static func luminance(hex: String) -> Double {
        var text = hex.trimmingCharacters(in: .whitespaces)
        if text.hasPrefix("#") { text.removeFirst() }
        guard text.count == 6, let value = UInt32(text, radix: 16) else { return 0.5 }
        let r = Double((value >> 16) & 0xFF) / 255, g = Double((value >> 8) & 0xFF) / 255, b = Double(value & 0xFF) / 255
        return 0.2126 * r + 0.7152 * g + 0.0722 * b
    }

    /// Schwarz, Weiß, Grau, Marine, Beige, Camel: passen zu fast allem.
    static func isNeutral(_ c: HSB) -> Bool {
        if c.saturation < 0.18 || c.brightness < 0.22 { return true }
        if c.brightness < 0.45 && (200...250).contains(c.hue) { return true }          // Marine
        if (20...50).contains(c.hue) && c.saturation < 0.5 { return true }              // Beige, Camel, Sand
        return false
    }

    static func hueDistance(_ a: Double, _ b: Double) -> Double {
        let d = abs(a - b).truncatingRemainder(dividingBy: 360)
        return min(d, 360 - d)
    }

    /// 0 bis 1.
    static func score(_ hexes: [String]) -> Double {
        let accents = hexes.compactMap(hsb).filter { !isNeutral($0) }
        switch accents.count {
        case 0: return 0.8
        case 1: return 1.0
        case 2:
            let d = hueDistance(accents[0].hue, accents[1].hue)
            if d <= 40 { return 0.9 }                 // Ton in Ton
            if (150...210).contains(d) { return 0.85 } // Gegenfarben
            return 0.45
        default:
            let spread = accents.dropFirst().map { hueDistance(accents[0].hue, $0.hue) }.max() ?? 0
            return spread <= 40 ? 0.7 : 0.35
        }
    }
}

/// Stellt aus vorhandenen Teilen Outfits für einen Anlass und das Wetter zusammen.
enum OutfitPlanner {
    /// Anlass und Wetter sind Bedingungen: Solange passende Teile da sind, besteht ein Vorschlag nur aus ihnen. Farben, Abwechslung
    /// und „lange nicht getragen“ entscheiden erst unter passenden Kombis. Fehlt etwas, nennt `misfits` die Art, die nicht passt.
    /// `strict`: nur die am besten passende Stufe liefern (so benutzt es die App), sonst mit weniger Passendem auffüllen.
    static func suggest(from all: [PlannerPiece], occasion: Occasion, weather: Weather,
                        now: Date = .now, limit: Int = 3, strict: Bool = false, held: UUID? = nil, taste: Taste = Taste()) -> [OutfitSuggestion] {
        // Ein festgehaltenes Teil bleibt auch dann, wenn es nicht zum Wetter passt: Das war Absicht.
        let pieces = all.filter { $0.id == held || allowed($0, weather: weather) }
        // Zuerst nur mit Teilen, die zum Anlass gehören. Gibt es von einer nötigen Art keines, zählt der ganze Schrank.
        let suited = pieces.filter { suits($0, occasion: occasion) }
        func covered(_ category: GarmentCategory) -> Bool {
            suited.contains { $0.category == category } || !pieces.contains { $0.category == category }
        }
        var ranked: [OutfitSuggestion] = []
        if covered(.shoes) && (weather != .cold || covered(.outerwear)) {
            ranked = combos(suited, occasion: occasion, weather: weather, now: now, taste: taste)
        }
        let enough = ranked.first.map { misses($0) == 0 } ?? false
        if !enough || (!strict && ranked.count < limit) {
            ranked = combos(pieces, occasion: occasion, weather: weather, now: now, taste: taste)
        }
        guard let first = ranked.first else { return [] }
        let level = misses(first)
        let fitting = ranked.filter { misses($0) == level }

        // Abwechslung: möglichst kein Oberteil, keine Hose, kein Kleid doppelt. Lieber dieselbe Hose noch einmal als ein
        // unpassendes Teil, und erst ganz zuletzt dieselben Hauptteile mit anderen Schuhen.
        var chosen: [OutfitSuggestion] = []
        var used = Set<UUID>(), usedMains = Set<Set<UUID>>()
        func take(_ list: [OutfitSuggestion], when allowed: (Set<UUID>) -> Bool) {
            for candidate in list where chosen.count < limit {
                let mains = Set(candidate.pieces.filter { isMain($0) }.map(\.id))
                guard allowed(mains), !chosen.contains(candidate) else { continue }
                chosen.append(candidate)
                used.formUnion(mains)
                usedMains.insert(mains)
            }
        }
        take(fitting) { used.isDisjoint(with: $0) }
        take(fitting) { !usedMains.contains($0) }
        if !strict {
            take(ranked) { used.isDisjoint(with: $0) }
            take(ranked) { !usedMains.contains($0) }
        }
        take(fitting) { _ in true }
        return chosen
    }

    /// „Neu mischen“ mit festem Teil: Jeder Vorschlag enthält dieses Teil, der Rest wechselt. Leer = dazu passt nichts.
    static func remix(from all: [PlannerPiece], keeping id: UUID, occasion: Occasion, weather: Weather,
                      now: Date = .now, limit: Int = 12, taste: Taste = Taste()) -> [OutfitSuggestion] {
        guard let held = all.first(where: { $0.id == id }) else { return [] }
        let others = all.filter { $0.id != id && !replaces(held.category, $0.category) }
        let found = suggest(from: others + [held], occasion: occasion, weather: weather, now: now, limit: limit, held: id, taste: taste)
        var out: [OutfitSuggestion] = []
        for item in found {
            // Jacke, Tasche und Zubehör sind kein Muss: Dann wird das feste Teil dazugelegt.
            let has = item.pieces.contains { $0.id == id }
            let next = has ? item : rate(item.pieces + [held], occasion: occasion, weather: weather, now: now)
            if !out.contains(where: { $0.id == next.id }) { out.append(next) }
        }
        return out
    }

    /// Steht `other` an derselben Stelle wie das feste Teil? Ein Kleid ersetzt Oberteil und Hose und umgekehrt.
    private static func replaces(_ held: GarmentCategory, _ other: GarmentCategory) -> Bool {
        if held == other { return true }
        if held == .dress { return other == .top || other == .bottom }
        return (held == .top || held == .bottom) && other == .dress
    }

    /// Alle Kombis aus der besten Auswahl je Art, die passendsten zuerst.
    private static func combos(_ pieces: [PlannerPiece], occasion: Occasion, weather: Weather, now: Date, taste: Taste) -> [OutfitSuggestion] {
        // Bei vollem Schrank zählt je Art nur die beste Auswahl, sonst entstünden Zehntausende Kombis.
        func best(_ category: GarmentCategory, _ count: Int) -> [PlannerPiece] {
            shortlist(pieces.filter { $0.category == category }, count: count, occasion: occasion, weather: weather, now: now)
        }
        let tops = best(.top, 12)
        let bottoms = best(.bottom, 10)
        let dresses = best(.dress, 6)
        let shoes = best(.shoes, 6)
        var bases: [[PlannerPiece]] = dresses.map { [$0] }
        for top in tops { for bottom in bottoms { bases.append([top, bottom]) } }
        guard !bases.isEmpty else { return [] }

        let shoeOptions: [PlannerPiece?] = shoes.isEmpty ? [nil] : shoes
        let outerOptions: [PlannerPiece?]
        switch weather {
        case .cold:
            let outers = best(.outerwear, 4)
            outerOptions = outers.isEmpty ? [nil] : outers
        case .mild:
            // Blazer und leichte Jacken dürfen, müssen aber nicht; nur solche, die zum Anlass gehören.
            outerOptions = [nil] + best(.outerwear, 3).filter { suits($0, occasion: occasion) }
        case .warm:
            outerOptions = [nil]
        }

        var candidates: [OutfitSuggestion] = []
        for base in bases {
            for shoe in shoeOptions {
                for outer in outerOptions {
                    let rated = rate(base + [shoe, outer].compactMap { $0 }, occasion: occasion, weather: weather, now: now)
                    candidates.append(taste.apply(to: rated, now: now))
                }
            }
        }
        return candidates.sorted(by: before)
    }

    /// Passendes zuerst, dann die Punktzahl, bei Gleichstand immer dieselbe Reihenfolge.
    static func before(_ a: OutfitSuggestion, _ b: OutfitSuggestion) -> Bool {
        let left = misses(a), right = misses(b)
        if left != right { return left < right }
        return a.score == b.score ? a.id < b.id : a.score > b.score
    }

    /// Wie weit eine Kombi Anlass und Wetter verfehlt (0 = passt). Das Wetter wiegt mehr als der Anlass.
    static func misses(_ item: OutfitSuggestion) -> Int { item.misfits.count + 2 * item.strains }

    /// Gehört ein Teil zu einem Anlass? Ohne eingetragene Anlässe entscheidet, wie schick es ist.
    static func suits(_ piece: PlannerPiece, occasion: Occasion) -> Bool {
        if piece.occasions.isEmpty { return abs(Double(piece.formality) - occasion.targetFormality) <= 2 }
        return piece.occasions.contains(occasion)
    }

    /// Was zum Wetter nicht passt: leichte Schuhe oder dünne Jacke bei Kälte, Winterschuhe bei mildem Wetter und dicker Strick
    /// mit kurzer Hose.
    static func strains(_ pieces: [PlannerPiece], weather: Weather) -> Int {
        var count = 0
        for piece in pieces {
            switch (weather, piece.category, piece.warmth) {
            case (.cold, .shoes, .light), (.cold, .outerwear, .light), (.mild, .shoes, .warm): count += 1
            default: break
            }
        }
        // Zwei Oberteile übereinander zählen wie das wärmere: Das Hemd über dem T-Shirt ist kein Widerspruch.
        var mains = pieces.filter { isMain($0) && $0.category != .top }.map(\.warmth.value)
        if let top = pieces.filter({ $0.category == .top }).map(\.warmth.value).max() { mains.append(top) }
        if let high = mains.max(), let low = mains.min(), high - low > 0.5 { count += 1 }
        return count
    }

    /// Die `count` Teile, die einzeln am besten zu Anlass, Wetter und Abwechslung passen, dazu das beste jeder Wärme:
    /// So findet dicker Strick auch dann eine lange Hose, wenn der Schrank voller kurzer ist.
    static func shortlist(_ pieces: [PlannerPiece], count: Int, occasion: Occasion, weather: Weather, now: Date) -> [PlannerPiece] {
        let sorted = pieces.map { rate([$0], occasion: occasion, weather: weather, now: now) }.sorted(by: before).compactMap(\.pieces.first)
        guard sorted.count > count else { return sorted }
        var out = Array(sorted.prefix(count))
        for warmth in Warmth.allCases where !out.contains(where: { $0.warmth == warmth }) {
            if let piece = sorted.first(where: { $0.warmth == warmth }) { out.append(piece) }
        }
        return out
    }

    /// Teile, die bei diesem Wetter gar nicht infrage kommen.
    static func allowed(_ piece: PlannerPiece, weather: Weather) -> Bool {
        switch weather {
        case .warm: return piece.category != .outerwear && piece.warmth != .warm
        case .mild: return piece.category != .outerwear || piece.warmth != .warm
        case .cold: return !(piece.warmth == .light && [.bottom, .dress].contains(piece.category))
        }
    }

    static func rate(_ combo: [PlannerPiece], occasion: Occasion, weather: Weather, now: Date) -> OutfitSuggestion {
        let count = Double(combo.count)
        let formality = 1 - combo.map { abs(Double($0.formality) - occasion.targetFormality) }.reduce(0, +) / count / 4
        let tagged = combo.filter { !$0.occasions.isEmpty }
        let occasionFit = tagged.isEmpty ? 0.5 : Double(tagged.filter { $0.occasions.contains(occasion) }.count) / Double(tagged.count)
        let colors = ColorHarmony.score(combo.map(\.hex))
        let freshness = combo.map { piece -> Double in
            guard let last = piece.lastWorn else { return 1 }
            let days = calendarDays(from: last, to: now)
            return days < 1 ? 0 : days < 3 ? 0.5 : 1
        }.reduce(0, +) / count
        // „Nicht schon wieder“: ein Hauptteil, das in den letzten zwei Tagen getragen wurde, rutscht deutlich nach hinten.
        let repeatsMain = combo.contains { isMain($0) && recentlyWorn($0, now: now) }
        // Lange nicht Getragenes (drei Wochen und mehr) kommt nach vorn, aber nur unter ähnlich guten Kombis.
        let rested = combo.filter { restedDays($0, now: now) != nil }.count
        let averageWarmth = combo.map(\.warmth.value).reduce(0, +) / count
        let warmthFit: Double
        switch weather {
        case .cold: warmthFit = averageWarmth
        case .mild: warmthFit = 1 - abs(averageWarmth - 0.5)
        case .warm: warmthFit = 1 - averageWarmth
        }
        let sleepers = combo.filter { WearMath.isSleeper(lastWorn: $0.lastWorn, addedAt: $0.addedAt, now: now) }.count
        let restedBonus = min(Double(max(rested, sleepers)) * 0.02, 0.04)

        // Nach oben nicht abschneiden: Sonst hätten viele Kombis denselben Wert, und der Zufall entschiede.
        let raw = 0.3 * colors + 0.25 * formality + 0.2 * occasionFit + 0.15 * freshness + 0.1 * warmthFit + restedBonus
        let score = max(raw - (repeatsMain ? 0.3 : 0), 0)
        let misfits = combo.filter { !suits($0, occasion: occasion) }.map(\.category)

        var reasons: [OutfitSuggestion.Reason] = []
        if colors >= 0.85 { reasons.append(.colors) }
        if misfits.isEmpty && occasionFit >= 0.75 && formality >= 0.75 { reasons.append(.occasion) }
        // „In den letzten Tagen nicht getragen“ steht nur da, wenn es für jedes Teil stimmt.
        if freshness >= 1 {
            if sleepers > 0 { reasons.append(.sleeper) } else if rested > 0 { reasons.append(.rested) }
        }
        if weather == .cold && combo.contains(where: { $0.category == .outerwear && $0.warmth == .warm }) { reasons.append(.weather) }
        // Jeder Vorschlag nennt mindestens einen ehrlichen Grund.
        if reasons.isEmpty {
            let steps = combo.map(\.formality)
            if formality >= 0.75 && (steps.max() ?? 3) - (steps.min() ?? 3) <= 1 { reasons.append(.formality) }
            else if freshness >= 1 { reasons.append(.fresh) }
            else { reasons.append(.closest) }
        }
        return OutfitSuggestion(pieces: combo, score: score, reasons: reasons, misfits: misfits, strains: strains(combo, weather: weather))
    }

    /// Kalendertage zwischen zwei Zeitpunkten: gestern ist 1, egal zu welcher Uhrzeit.
    static func calendarDays(from date: Date, to now: Date, calendar: Calendar = TextLanguage.calendar) -> Int {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: date), to: calendar.startOfDay(for: now)).day ?? 0
    }

    static func isMain(_ piece: PlannerPiece) -> Bool { [.top, .bottom, .dress].contains(piece.category) }

    /// Heute, gestern oder vorgestern getragen (Kalendertage, damit die Uhrzeit nichts ändert).
    static func recentlyWorn(_ piece: PlannerPiece, now: Date) -> Bool {
        guard let last = piece.lastWorn else { return false }
        return calendarDays(from: last, to: now) <= 2
    }

    /// Tage seit dem letzten Tragen, wenn es mindestens drei Wochen sind (sonst nil). Nie getragen zählt ab dem Hinzufügen.
    static func restedDays(_ piece: PlannerPiece, now: Date) -> Int? {
        let since = piece.lastWorn ?? piece.addedAt
        let days = Int((now.timeIntervalSince(since) / 86_400).rounded())
        return days >= 21 ? days : nil
    }

    /// Ein Teil der Kombi tauschen: passende andere Teile derselben Art, beste zuerst.
    static func swapOptions(in suggestion: OutfitSuggestion, replacing id: UUID, from all: [PlannerPiece], occasion: Occasion,
                            weather: Weather, now: Date = .now, limit: Int = 4) -> [OutfitSuggestion] {
        guard let old = suggestion.pieces.first(where: { $0.id == id }) else { return [] }
        let inCombo = Set(suggestion.pieces.map(\.id))
        let fitting = all.filter { $0.category == old.category && !inCombo.contains($0.id) && allowed($0, weather: weather) }
        let options = shortlist(fitting, count: 40, occasion: occasion, weather: weather, now: now)
        let rated = options.map { piece -> OutfitSuggestion in
            let combo = suggestion.pieces.map { $0.id == id ? piece : $0 }
            var next = rate(combo, occasion: occasion, weather: weather, now: now)
            next.isOwn = false
            return next
        }
        return Array(rated.sorted(by: before).prefix(limit))
    }

    /// Eine eigene, gespeicherte Kombi für heute bewerten (Gründe wie bei den Vorschlägen), nil wenn ein Teil fehlt.
    static func own(_ ids: [UUID], from all: [PlannerPiece], occasion: Occasion, weather: Weather, now: Date = .now) -> OutfitSuggestion? {
        let pieces = ids.compactMap { id in all.first { $0.id == id } }
        guard !pieces.isEmpty, pieces.count == ids.count else { return nil }
        let rated = rate(pieces, occasion: occasion, weather: weather, now: now)
        return OutfitSuggestion(pieces: rated.pieces, score: rated.score, reasons: [.own] + rated.reasons.filter { $0 != .closest },
                                misfits: rated.misfits, strains: rated.strains, isOwn: true)
    }
}

/// Kurze Liste der eigenen Teile für die KI (der Vermittler nimmt höchstens 300 Zeichen je Angabe).
enum WardrobeContext {
    static func summary(_ names: [String], limit: Int = 290) -> String {
        var out = ""
        var seen = Set<String>()
        for raw in names {
            let name = raw.replacingOccurrences(of: ",", with: " ").trimmingCharacters(in: .whitespaces)
            guard !name.isEmpty, seen.insert(name.lowercased()).inserted else { continue }
            let next = out.isEmpty ? name : out + ", " + name
            if next.count > limit { break }
            out = next
        }
        return out
    }
}

/// Reihenfolge und Aufteilung der Namen für die KI: Je Angabe nimmt der Vermittler höchstens 300 Zeichen, darum mehrere Felder.
extension WardrobeContext {
    struct Entry {
        let name: String
        let category: GarmentCategory
        let wears: Int
        /// Zuletzt getragen, sonst der Tag des Eintragens.
        let since: Date
    }

    /// Fünf Felder, zusammen rund 1.450 Zeichen oder etwa 75 Teile. Mehr würde jede Prüfung teurer machen, ohne dass Tipps besser
    /// werden; wiedererkannt werden auch alle übrigen, denn das vergleicht das iPhone selbst (`OwnedGuess`).
    static let keys = ["wardrobe", "wardrobe_b", "wardrobe_c", "wardrobe_d", "wardrobe_e"]

    /// Reihum aus jeder Art, abwechselnd das meistgetragene und das am längsten nicht getragene Teil: So kennt die KI von jeder
    /// Art etwas, und Vergessenes kommt in die Tipps. Taschen und Zubehör stehen hinten.
    static func order(_ entries: [Entry]) -> [String] {
        func mixed(_ category: GarmentCategory) -> [String] {
            var often = entries.filter { $0.category == category }.sorted { $0.wears == $1.wears ? $0.name < $1.name : $0.wears > $1.wears }
            var out: [String] = []
            while !often.isEmpty {
                out.append(often.removeFirst().name)
                if let place = often.indices.min(by: { often[$0].since < often[$1].since }) { out.append(often.remove(at: place).name) }
            }
            return out
        }
        func round(_ categories: [GarmentCategory]) -> [String] {
            let lists = categories.map(mixed)
            return (0..<(lists.map(\.count).max() ?? 0)).flatMap { index in lists.compactMap { $0.indices.contains(index) ? $0[index] : nil } }
        }
        return round([.top, .bottom, .dress, .outerwear, .shoes]) + round([.bag, .accessory])
    }

    static func fields(_ names: [String], limit: Int = 290) -> [String: String] {
        var out: [String: String] = [:]
        var seen = Set<String>()
        var left = names.map { $0.replacingOccurrences(of: ",", with: " ").trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty && seen.insert($0.lowercased()).inserted }
        for key in keys where !left.isEmpty {
            let text = summary(left, limit: limit)
            guard !text.isEmpty else { left.removeFirst(); continue }
            out[key] = text
            left.removeFirst(text.components(separatedBy: ", ").count)
        }
        return out
    }
}

/// Export des Schranks als Tabelle (CSV mit Semikolon, öffnet sich in Numbers und Excel).
enum ClosetExport {
    struct Row {
        let name: String
        let category: String
        let color: String
        let price: Double?
        let wears: Int
        let lastWorn: Date?
        /// Unsicher erkannt und noch nicht bestätigt.
        var needsCheck = false
    }

    /// `decimal`: Kommazeichen des Geräts, damit Excel und Numbers die Beträge als Zahl lesen.
    static func csv(_ rows: [Row], decimal: String = ".", timeZone: TimeZone = .current) -> String {
        func amount(_ value: Double) -> String {
            String(format: "%.2f", value).replacingOccurrences(of: ".", with: decimal)
        }
        func cell(_ text: String) -> String {
            let line = text.components(separatedBy: .newlines).joined(separator: " ")
            // Beginnt ein Name mit = + - @, hielte Excel ihn für eine Formel; das Hochkomma davor macht ihn zu Text.
            let isFormula = line.first.map { "=+-@".contains($0) } ?? false
            let clean = (isFormula ? "'" + line : line).replacingOccurrences(of: "\"", with: "\"\"")
            return clean.contains(";") || clean.contains("\"") ? "\"\(clean)\"" : clean
        }
        // Der Tag gilt am Ort des iPhones: Um 0:30 Uhr eingetragen ist heute, nicht gestern.
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
        formatter.timeZone = timeZone
        var lines = [T("export.header")]
        for row in rows {
            let price = row.price.map(amount) ?? ""
            let cpw = WearMath.costPerWear(price: row.price, wears: row.wears).map(amount) ?? ""
            let last = row.lastWorn.map { formatter.string(from: $0) } ?? ""
            lines.append([cell(row.name), cell(row.category), cell(row.color), price, "\(row.wears)", cpw, last,
                          row.needsCheck ? T("export.check.open") : T("export.check.ok")].joined(separator: ";"))
        }
        return lines.joined(separator: "\n")
    }
}

/// Monatsansicht: Lage der Tage.
enum WearCalendar {
    /// Leere Felder vor dem 1. (Woche beginnt nach Ländereinstellung) und Zahl der Tage.
    static func layout(for month: Date, calendar: Calendar = TextLanguage.calendar) -> (leading: Int, count: Int) {
        guard let interval = calendar.dateInterval(of: .month, for: month),
              let range = calendar.range(of: .day, in: .month, for: month) else { return (0, 30) }
        let weekday = calendar.component(.weekday, from: interval.start)
        return ((weekday - calendar.firstWeekday + 7) % 7, range.count)
    }

    /// Der Tag in diesem Monat, mit demselben Kalender wie `layout`: Sonst zeigte ein iPhone mit islamischem Kalender andere Tage.
    static func date(_ day: Int, in month: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        let start = calendar.dateInterval(of: .month, for: month)?.start ?? month
        return calendar.date(byAdding: .day, value: day - 1, to: start) ?? month
    }
}

/// Start-Auswahl „Das trage ich oft“: typische Grundteile mit einem Tipp in den Schrank, ohne Foto.
struct StarterPiece: Hashable, Identifiable {
    let key: String
    let category: GarmentCategory
    let colorKey: String
    let hex: String
    let formality: Int
    let warmth: Warmth
    let occasions: [Occasion]
    var id: String { key }

    var cut: GarmentCut { GarmentCut.best(category: category, name: T(key), warmth: warmth, formality: formality) }

    var piece: PlannerPiece {
        PlannerPiece(id: UUID(), category: category, hex: hex, formality: formality, warmth: warmth, occasions: Set(occasions), wearCount: 0,
                     lastWorn: nil, addedAt: .now, kind: PieceKind.of(category: category, name: T(key), warmth: warmth, formality: formality))
    }

    /// Wie viele Kombis aus einer Auswahl werden: jedes Oberteil mit jeder Hose, dazu jedes Kleid für sich.
    static func outfits(_ pieces: [StarterPiece]) -> Int {
        func count(_ category: GarmentCategory) -> Int { pieces.filter { $0.category == category }.count }
        return count(.top) * count(.bottom) + count(.dress)
    }

    static let all: [StarterPiece] = [
        StarterPiece(key: "starter.jeans", category: .bottom, colorKey: "shade.navy", hex: "#2F4670", formality: 2, warmth: .medium, occasions: [.casual, .date, .outdoor]),
        StarterPiece(key: "starter.chinos", category: .bottom, colorKey: "shade.beige", hex: "#D8C3A5", formality: 3, warmth: .medium, occasions: [.casual, .work, .date]),
        StarterPiece(key: "starter.black.trousers", category: .bottom, colorKey: "shade.black", hex: "#1B1B1D", formality: 4, warmth: .medium, occasions: [.work, .festive]),
        StarterPiece(key: "starter.white.tee", category: .top, colorKey: "shade.white", hex: "#F4F2EE", formality: 2, warmth: .light, occasions: [.casual, .sport, .outdoor]),
        StarterPiece(key: "starter.shirt", category: .top, colorKey: "shade.blue", hex: "#2F6FD1", formality: 4, warmth: .light, occasions: [.work, .date]),
        StarterPiece(key: "starter.knit", category: .top, colorKey: "shade.grey", hex: "#8E8E93", formality: 3, warmth: .warm, occasions: [.casual, .work]),
        StarterPiece(key: "starter.sneakers", category: .shoes, colorKey: "shade.white", hex: "#F4F2EE", formality: 2, warmth: .medium, occasions: [.casual, .date, .outdoor]),
        StarterPiece(key: "starter.leather.shoes", category: .shoes, colorKey: "shade.brown", hex: "#5A3A25", formality: 4, warmth: .medium, occasions: [.work, .festive]),
        StarterPiece(key: "starter.coat", category: .outerwear, colorKey: "shade.beige", hex: "#D8C3A5", formality: 3, warmth: .warm, occasions: [.casual, .work]),
        StarterPiece(key: "starter.dress", category: .dress, colorKey: "shade.black", hex: "#1B1B1D", formality: 4, warmth: .light, occasions: [.date, .festive])
    ]
}

/// Reise packen: für jeden Tag eine Kombi aus dem eigenen Schrank, mit möglichst wenigen Teilen im Koffer.
enum TripPlanner {
    struct Plan: Equatable {
        let days: [OutfitSuggestion]
        let pieces: [PlannerPiece]
    }

    static func plan(from all: [PlannerPiece], days: Int, occasions: [Occasion], weather: Weather, now: Date = .now,
                     taste: Taste = Taste()) -> Plan {
        let wanted = occasions.isEmpty ? [Occasion.casual] : occasions
        // Für die Reise zählt nicht, was zuletzt oder lange nicht getragen wurde: Jedes Teil gilt als gerade eingetragen.
        let fresh = all.map { piece -> PlannerPiece in
            var copy = piece
            copy.lastWorn = nil
            copy.addedAt = now
            return copy
        }
        var packed: [PlannerPiece] = []
        var chosen: [OutfitSuggestion] = []
        var ready: [Occasion: [OutfitSuggestion]] = [:]
        for day in 0..<max(days, 0) {
            let occasion = wanted[day % wanted.count]
            let options = ready[occasion] ?? OutfitPlanner.suggest(from: fresh, occasion: occasion, weather: weather, now: now, limit: 12,
                                                           strict: true, taste: taste)
            ready[occasion] = options
            guard !options.isEmpty else { break }
            let previousMains = Set((chosen.last?.pieces ?? []).filter { [.top, .dress].contains($0.category) }.map(\.id))
            let packedIDs = Set(packed.map(\.id))
            let best = options.max { value($0, packedIDs, previousMains) < value($1, packedIDs, previousMains) }!
            chosen.append(best)
            for piece in best.pieces where !packed.contains(where: { $0.id == piece.id }) { packed.append(piece) }
        }
        return Plan(days: chosen, pieces: packed)
    }

    private static func value(_ s: OutfitSuggestion, _ packed: Set<UUID>, _ previousMains: Set<UUID>) -> Double {
        let reuse = Double(s.pieces.filter { packed.contains($0.id) }.count) / Double(max(s.pieces.count, 1))
        let repeatsTop = s.pieces.contains { previousMains.contains($0.id) }
        return s.score + 0.2 * reuse - (repeatsTop ? 0.35 : 0)
    }
}

/// Woche füllen: nur offene Tage bekommen eine Kombi, Geplantes bleibt. Dasselbe Hauptteil steht nie an zwei Tagen
/// hintereinander, solange der Schrank etwas anderes hergibt.
enum WeekPlanner {
    /// `taken`: schon geplante Teile je Tag (0 = heute). Ergebnis: neue Kombis für die offenen Tage.
    static func fill(from all: [PlannerPiece], occasions: [Occasion], taken: [Int: [UUID]], weather: Weather,
                     now: Date = .now, taste: Taste = Taste()) -> [Int: [UUID]] {
        var plan = taken.filter { !$0.value.isEmpty }
        var result: [Int: [UUID]] = [:]
        let mains = Set(all.filter { OutfitPlanner.isMain($0) }.map(\.id))
        for (day, occasion) in occasions.enumerated() where plan[day] == nil {
            let options = OutfitPlanner.suggest(from: all, occasion: occasion, weather: weather, now: now, limit: 12, strict: true, taste: taste)
            let neighbours = Set((plan[day - 1] ?? []) + (plan[day + 1] ?? [])).intersection(mains)
            var uses: [UUID: Int] = [:]
            for id in plan.values.joined() where mains.contains(id) { uses[id, default: 0] += 1 }
            func value(_ option: OutfitSuggestion) -> Double {
                let ids = option.pieces.map(\.id)
                let next = Double(ids.filter(neighbours.contains).count)
                let again = Double(ids.reduce(0) { $0 + (uses[$1] ?? 0) })
                return option.score - 0.4 * next - 0.12 * again
            }
            guard let best = options.max(by: { value($0) < value($1) }) else { continue }
            let ids = best.pieces.map(\.id)
            plan[day] = ids
            result[day] = ids
        }
        return result
    }
}

/// Was einer Kombi noch fehlt, ehrlich nach dem Blick in den Schrank.
enum OutfitGap: Equatable {
    /// Es ist kalt, und im Schrank ist keine Jacke.
    case noCoat
    /// Es ist kalt, die Kombi hat keine Jacke, im Schrank ist aber eine.
    case addCoat
    case noShoes
    case addShoes
    /// Für den Anlass gibt es von diesen Arten nichts Passendes.
    case occasion([GarmentCategory])

    /// `chosen`: selbst geplant oder gebaut, dann mahnt nichts zu Schuhen und Anlass.
    static func find(_ item: OutfitSuggestion, closet: [PlannerPiece], occasion: Occasion, weather: Weather, chosen: Bool) -> OutfitGap? {
        let kinds = item.pieces.map(\.category)
        func fitting(_ category: GarmentCategory) -> Bool {
            closet.contains { $0.category == category && OutfitPlanner.allowed($0, weather: weather) }
        }
        if weather == .cold, !kinds.contains(.outerwear) { return fitting(.outerwear) ? .addCoat : .noCoat }
        if chosen { return nil }
        if !kinds.contains(.shoes) { return fitting(.shoes) ? .addShoes : .noShoes }
        guard !item.isOwn else { return nil }
        let missing = item.misfits.filter { category in
            !closet.contains {
                $0.category == category && OutfitPlanner.allowed($0, weather: weather) && OutfitPlanner.suits($0, occasion: occasion)
                    && OutfitPlanner.strains([$0], weather: weather) == 0
            }
        }
        return missing.isEmpty ? nil : .occasion(missing)
    }
}

extension OutfitPlanner {
    /// „Jacke dazu“: dieselbe Kombi mit dem besten passenden Teil dieser Art aus dem Schrank.
    static func adding(_ category: GarmentCategory, to item: OutfitSuggestion, from all: [PlannerPiece], occasion: Occasion,
                       weather: Weather, now: Date = .now) -> OutfitSuggestion? {
        guard !item.pieces.contains(where: { $0.category == category }) else { return nil }
        let options = all.filter { $0.category == category && allowed($0, weather: weather) }
            .map { rate(item.pieces + [$0], occasion: occasion, weather: weather, now: now) }
        return options.sorted(by: before).first
    }
}

/// Liste auf „Heute“: zuerst was heute schon eingetragen ist, dann das Geplante, dann eigene Kombis und Vorschläge.
enum TodayList {
    static func make(from all: [PlannerPiece], worn: [UUID], planned: [UUID], own: [[UUID]], occasion: Occasion,
                     weather: Weather, now: Date = .now, taste: Taste = Taste()) -> [OutfitSuggestion] {
        var list: [OutfitSuggestion] = []
        func append(_ item: OutfitSuggestion?) {
            guard let item else { return }
            let ids = Set(item.pieces.map(\.id))
            guard !list.contains(where: { Set($0.pieces.map(\.id)) == ids }) else { return }
            list.append(item)
        }
        if worn.count >= 2 { append(plain(worn, from: all, occasion: occasion, weather: weather, now: now)) }
        if !planned.isEmpty { append(plain(planned, from: all, occasion: occasion, weather: weather, now: now)) }
        var ownCount = 0
        for ids in own where ownCount < 2 {
            guard let item = OutfitPlanner.own(ids, from: all, occasion: occasion, weather: weather, now: now),
                  fits(item, occasion: occasion, weather: weather, now: now) else { continue }
            append(item)
            ownCount += 1
        }
        for item in OutfitPlanner.suggest(from: all, occasion: occasion, weather: weather, now: now, strict: true, taste: taste) { append(item) }
        return list
    }

    private static func plain(_ ids: [UUID], from all: [PlannerPiece], occasion: Occasion, weather: Weather, now: Date) -> OutfitSuggestion? {
        let pieces = ids.compactMap { id in all.first { $0.id == id } }
        guard !pieces.isEmpty, pieces.count == ids.count else { return nil }
        return OutfitPlanner.rate(pieces, occasion: occasion, weather: weather, now: now)
    }

    /// Welche Kombi nach dem Neuaufbau vorn steht: am selben Tag die gezeigte, an einem neuen Tag immer die erste.
    static func page(showing shown: Set<UUID>, in list: [OutfitSuggestion], sameDay: Bool) -> Int {
        guard sameDay else { return 0 }
        return list.firstIndex { Set($0.pieces.map(\.id)) == shown } ?? 0
    }

    /// Eine eigene Kombi erscheint hier, wenn das Wetter passt, sie nicht gerade erst getragen wurde und mindestens ein Hauptteil zum
    /// Anlass gehört: Sie ist Absicht, strenger sind nur die Vorschläge der App. Alle anderen stehen unter „Deine Kombis“.
    static func fits(_ item: OutfitSuggestion, occasion: Occasion, weather: Weather, now: Date) -> Bool {
        guard item.pieces.allSatisfy({ OutfitPlanner.allowed($0, weather: weather) }) else { return false }
        guard !item.pieces.contains(where: { OutfitPlanner.isMain($0) && OutfitPlanner.recentlyWorn($0, now: now) }) else { return false }
        let mains = item.pieces.filter { OutfitPlanner.isMain($0) }
        return mains.isEmpty || mains.contains { OutfitPlanner.suits($0, occasion: occasion) }
    }
}

/// Hinweis an einer selbst gebauten Kombi, die heute nicht ganz passt. Sie bleibt trotzdem tragbar.
enum OwnFit: Equatable {
    case weather, occasion

    static func hint(_ pieces: [PlannerPiece], occasion: Occasion, weather: Weather) -> OwnFit? {
        if pieces.contains(where: { !OutfitPlanner.allowed($0, weather: weather) }) || OutfitPlanner.strains(pieces, weather: weather) > 0 {
            return .weather
        }
        return pieces.allSatisfy { OutfitPlanner.suits($0, occasion: occasion) } ? nil : .occasion
    }
}

/// Kleiner Schrank: Welches eine Grundteil ergäbe mit den eigenen Teilen am meisten neue Kombis für diesen Anlass und dieses Wetter?
/// Nur Art und Farbe, keine Marke, kein Laden.
enum OneMorePiece {
    struct Idea: Equatable {
        /// Textschlüssel des Grundteils (`StarterPiece.key`).
        let key: String
        let outfits: Int
    }

    /// Nur wenn die App selbst höchstens eine Kombi (dieselben Hauptteile zählen einmal) vorschlagen kann.
    static func idea(for closet: [PlannerPiece], occasion: Occasion, weather: Weather, now: Date = .now) -> Idea? {
        let shown = OutfitPlanner.suggest(from: closet, occasion: occasion, weather: weather, now: now, strict: true)
        guard Set(shown.map { Set($0.pieces.filter { OutfitPlanner.isMain($0) }.map(\.id)) }).count == 1 else { return nil }
        func fits(_ piece: PlannerPiece) -> Bool {
            OutfitPlanner.allowed(piece, weather: weather) && OutfitPlanner.suits(piece, occasion: occasion)
        }
        let mine = closet.filter(fits)
        var best: Idea?
        for starter in StarterPiece.all {
            let piece = starter.piece
            // Was schon da ist, wird nicht noch einmal genannt.
            guard OutfitPlanner.isMain(piece), fits(piece), ClosetMatch.check(piece, closet: closet).similar.isEmpty else { continue }
            let count: Int
            if piece.category == .dress {
                count = 1
            } else {
                let partner: GarmentCategory = piece.category == .top ? .bottom : .top
                count = mine.filter {
                    $0.category == partner && ClosetMatch.goes([piece, $0]) && OutfitPlanner.strains([piece, $0], weather: weather) == 0
                }.count
            }
            if count > (best?.outfits ?? 0) { best = Idea(key: starter.key, outfits: count) }
        }
        return best
    }
}

/// Was im Kopf von „Heute“ unter dem Wetter steht: eine Meldung geht vor, dann die Wetterfrage, sonst der Satz zur Kombi.
enum TodayHead: Equatable {
    case note(String), firstWeather, weather, caption

    /// `stamp`: wann das Wetter zuletzt gewählt wurde, 0 = noch nie. Dann wird offen gefragt, statt eine Wahl zu unterstellen.
    static func choose(note: String?, weatherStamp stamp: Double, isOld: Bool) -> TodayHead {
        if let note { return .note(note) }
        if stamp <= 0 { return .firstWeather }
        return isOld ? .weather : .caption
    }

    /// Neue Gestaltung: Steht im Kopf schon ein Wetter, wird nicht noch einmal gefragt; ein Tipp auf die Zeile ändert es.
    static func quiet(_ head: TodayHead) -> TodayHead { head == .weather ? .caption : head }
}

/// Kauf-Check auf dem iPhone: vergleicht das fotografierte Teil mit jedem Teil im Schrank und zählt die Kombis, die
/// damit neu möglich werden. Das macht keine andere App der Familie: Farbsaison berät zur Farbe, Haarbild zum Haar.
struct ClosetMatch: Equatable {
    enum Verdict: Equatable { case worthIt, similarOwned, fewMatches, tooFewPieces }

    let verdict: Verdict
    /// Sehr ähnliche eigene Teile, das ähnlichste zuerst.
    let similar: [UUID]
    /// Eigene Teile, die dazu passen, das beste zuerst.
    let combines: [UUID]
    /// Neue Kombis aus Oberteil und Unterteil (oder Kleid), bei denen Farben und Schick-Stufe stimmen.
    let newOutfits: Int
    /// Dieselben Kombis als Teile aus dem Schrank, ohne das neue Teil. Leer, wenn das Kleid für sich allein steht.
    var outfits: [[UUID]] = []
    /// Dieselbe grobe Art und Farbe, aber der Name verrät nicht, was es genau ist: höchstens „Farblich ähnlich“.
    var alike: [UUID] = []

    static func check(_ item: PlannerPiece, closet: [PlannerPiece]) -> ClosetMatch {
        let others = closet.filter { $0.id != item.id }
        func near(_ likeness: PieceKind.Likeness) -> [UUID] {
            others.filter { PieceKind.compare(item, $0) == likeness }
                .compactMap { piece -> (UUID, Double)? in
                    guard let distance = colorDistance(piece.hex, item.hex), distance < PieceKind.colorLimit(piece.hex, item.hex),
                          abs(piece.formality - item.formality) <= 1, piece.warmth == item.warmth else { return nil }
                    return (piece.id, distance)
                }
                .sorted { $0.1 < $1.1 }
                .map(\.0)
        }
        let similar = near(.same)
        let fitting = others.filter { partner($0.category, of: item.category) && goes([item, $0]) }
        let list = outfits(with: item, from: fitting)
        // Ein Kleid ist auch ohne passende Schuhe im Schrank eine Kombi.
        let count = item.category == .dress ? max(list.count, 1) : list.count
        let verdict: Verdict
        if others.count < 5 { verdict = .tooFewPieces }
        else if !similar.isEmpty { verdict = .similarOwned }
        else if count >= 3 || (count == 0 && fitting.count >= 5) { verdict = .worthIt }
        else { verdict = .fewMatches }
        return ClosetMatch(verdict: verdict, similar: similar, combines: fitting.map(\.id), newOutfits: count, outfits: list, alike: near(.unknown))
    }

    private static func partner(_ other: GarmentCategory, of category: GarmentCategory) -> Bool {
        if other == category { return false }
        if category == .dress { return other != .top && other != .bottom }
        if category == .top || category == .bottom { return other != .dress }
        return true
    }

    /// Farben passen, die Schick-Stufen liegen höchstens zwei auseinander, und nichts ist zugleich leicht und warm.
    static func goes(_ pieces: [PlannerPiece]) -> Bool {
        let formality = pieces.map(\.formality)
        guard (formality.max() ?? 3) - (formality.min() ?? 3) <= 2 else { return false }
        let mains = pieces.filter { OutfitPlanner.isMain($0) }.map(\.warmth.value)
        if let high = mains.max(), let low = mains.min(), high - low > 0.5 { return false }
        return ColorHarmony.score(pieces.map(\.hex)) >= 0.8
    }

    /// Die neuen Kombis selbst: zuerst Oberteil mit Unterteil, dann Kleider.
    private static func outfits(with item: PlannerPiece, from fitting: [PlannerPiece]) -> [[UUID]] {
        let tops = fitting.filter { $0.category == .top }, bottoms = fitting.filter { $0.category == .bottom }
        let dresses = fitting.filter { $0.category == .dress }
        switch item.category {
        case .top: return bottoms.map { [$0.id] }
        case .bottom: return tops.map { [$0.id] }
        case .dress: return fitting.filter { $0.category == .shoes }.map { [$0.id] }
        default:
            var list: [[UUID]] = []
            for top in tops {
                for bottom in bottoms where goes([item, top, bottom]) { list.append([top.id, bottom.id]) }
            }
            return list + dresses.map { [$0.id] }
        }
    }

    /// Auswahl zum Zeigen: möglichst verschiedene Kombis, bei Gleichstand in der gegebenen Reihenfolge.
    static func varied(_ outfits: [[UUID]], count: Int) -> [[UUID]] {
        var left = outfits, out: [[UUID]] = []
        var seen = Set<UUID>()
        while out.count < count, !left.isEmpty {
            // Anteil der noch nicht gezeigten Teile: So kommt auch ein Kleid vor der zweiten Kombi mit derselben Hose.
            func fresh(_ ids: [UUID]) -> Double { Double(ids.filter { !seen.contains($0) }.count) / Double(max(ids.count, 1)) }
            var best = 0
            for index in left.indices where fresh(left[index]) > fresh(left[best]) { best = index }
            let next = left.remove(at: best)
            seen.formUnion(next)
            out.append(next)
        }
        return out
    }

    /// Abstand zweier Farben (0 gleich, etwa 1,7 schwarz zu weiß).
    static func colorDistance(_ a: String, _ b: String) -> Double? {
        guard let x = SeriesColor.rgb(a), let y = SeriesColor.rgb(b) else { return nil }
        let red = x.0 - y.0, green = x.1 - y.1, blue = x.2 - y.2
        return (red * red + green * green + blue * blue).squareRoot()
    }
}

import Foundation

/// Ein Teil, wie der Kombi-Planer es sieht (ohne SwiftData, damit es sich gut testen lässt).
struct PlannerPiece: Equatable, Identifiable {
    let id: UUID
    let category: GarmentCategory
    let hex: String
    let formality: Int
    let warmth: Warmth
    let occasions: Set<Occasion>
    let wearCount: Int
    let lastWorn: Date?
    let addedAt: Date
}

/// Ein Vorschlag für heute.
struct OutfitSuggestion: Identifiable, Equatable {
    enum Reason: String, Equatable { case colors, occasion, sleeper, rested, weather, formality, fresh, closest, own }

    let pieces: [PlannerPiece]
    /// 0 bis 1.
    let score: Double
    let reasons: [Reason]
    /// Von Hand gebaute und gespeicherte Kombi („Deine Kombi“).
    var isOwn = false

    var id: String { pieces.map(\.id.uuidString).joined(separator: "+") }
    var percent: Int { Int((score * 100).rounded()) }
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
    static func suggest(from all: [PlannerPiece], occasion: Occasion, weather: Weather,
                        now: Date = .now, limit: Int = 3) -> [OutfitSuggestion] {
        let pieces = all.filter { allowed($0, weather: weather) }
        // Bei vollem Schrank zählt je Art nur die beste Auswahl, sonst entstünden Zehntausende Kombis.
        func best(_ category: GarmentCategory, _ count: Int) -> [PlannerPiece] {
            shortlist(pieces.filter { $0.category == category }, count: count, occasion: occasion, weather: weather, now: now)
        }
        let tops = best(.top, 12)
        let bottoms = best(.bottom, 10)
        let dresses = best(.dress, 6)
        let shoes = best(.shoes, 6)
        let outers = weather == .cold ? best(.outerwear, 4) : []

        var bases: [[PlannerPiece]] = dresses.map { [$0] }
        for top in tops { for bottom in bottoms { bases.append([top, bottom]) } }
        guard !bases.isEmpty else { return [] }

        let shoeOptions: [PlannerPiece?] = shoes.isEmpty ? [nil] : shoes
        let outerOptions: [PlannerPiece?] = outers.isEmpty ? [nil] : outers

        var candidates: [OutfitSuggestion] = []
        for base in bases {
            for shoe in shoeOptions {
                for outer in outerOptions {
                    let combo = base + [shoe, outer].compactMap { $0 }
                    candidates.append(rate(combo, occasion: occasion, weather: weather, now: now))
                }
            }
        }
        candidates.sort { $0.score == $1.score ? $0.id < $1.id : $0.score > $1.score }

        // Abwechslung: möglichst kein Oberteil, keine Hose, kein Kleid doppelt.
        var chosen: [OutfitSuggestion] = []
        var used = Set<UUID>()
        for candidate in candidates where chosen.count < limit {
            let mains = candidate.pieces.filter { [.top, .bottom, .dress].contains($0.category) }.map(\.id)
            if mains.contains(where: used.contains) { continue }
            chosen.append(candidate)
            used.formUnion(mains)
        }
        for candidate in candidates where chosen.count < limit && !chosen.contains(candidate) {
            chosen.append(candidate)
        }
        return chosen
    }

    /// Die `count` Teile, die einzeln am besten zu Anlass, Wetter und Abwechslung passen.
    static func shortlist(_ pieces: [PlannerPiece], count: Int, occasion: Occasion, weather: Weather, now: Date) -> [PlannerPiece] {
        guard pieces.count > count else { return pieces }
        let rated = pieces.map { ($0, rate([$0], occasion: occasion, weather: weather, now: now).score) }
        return rated.sorted { $0.1 == $1.1 ? $0.0.id.uuidString < $1.0.id.uuidString : $0.1 > $1.1 }.prefix(count).map(\.0)
    }

    static func allowed(_ piece: PlannerPiece, weather: Weather) -> Bool {
        switch weather {
        case .warm: return piece.category != .outerwear && piece.warmth != .warm
        case .mild: return piece.category != .outerwear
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
            let days = now.timeIntervalSince(last) / 86_400
            return days < 1 ? 0 : days < 3 ? 0.5 : 1
        }.reduce(0, +) / count
        // „Nicht schon wieder“: ein Hauptteil, das in den letzten zwei Tagen getragen wurde, rutscht deutlich nach hinten.
        let repeatsMain = combo.contains { isMain($0) && recentlyWorn($0, now: now) }
        // Lange nicht Getragenes (drei Wochen und mehr) kommt nach vorn.
        let rested = combo.filter { restedDays($0, now: now) != nil }.count
        let averageWarmth = combo.map(\.warmth.value).reduce(0, +) / count
        let warmthFit: Double
        switch weather {
        case .cold: warmthFit = averageWarmth
        case .mild: warmthFit = 1 - abs(averageWarmth - 0.5)
        case .warm: warmthFit = 1 - averageWarmth
        }
        let sleepers = combo.filter { WearMath.isSleeper(lastWorn: $0.lastWorn, addedAt: $0.addedAt, now: now) }.count
        let sleeperBonus = min(Double(sleepers) * 0.05, 0.1)
        let restedBonus = min(Double(rested) * 0.04, 0.08)

        let raw = 0.3 * colors + 0.25 * formality + 0.2 * occasionFit + 0.15 * freshness + 0.1 * warmthFit + sleeperBonus + restedBonus
        let score = max(min(raw - (repeatsMain ? 0.3 : 0), 1), 0)

        var reasons: [OutfitSuggestion.Reason] = []
        if colors >= 0.85 { reasons.append(.colors) }
        if occasionFit >= 0.75 && formality >= 0.75 { reasons.append(.occasion) }
        if sleepers > 0 { reasons.append(.sleeper) } else if rested > 0 { reasons.append(.rested) }
        if weather == .cold && combo.contains(where: { $0.category == .outerwear && $0.warmth == .warm }) { reasons.append(.weather) }
        // Jeder Vorschlag nennt mindestens einen ehrlichen Grund.
        if reasons.isEmpty {
            if formality >= 0.75 { reasons.append(.formality) }
            else if freshness >= 1 { reasons.append(.fresh) }
            else { reasons.append(.closest) }
        }
        return OutfitSuggestion(pieces: combo, score: score, reasons: reasons)
    }

    static func isMain(_ piece: PlannerPiece) -> Bool { [.top, .bottom, .dress].contains(piece.category) }

    /// In den letzten zwei Tagen getragen.
    static func recentlyWorn(_ piece: PlannerPiece, now: Date) -> Bool {
        guard let last = piece.lastWorn else { return false }
        return now.timeIntervalSince(last) < 2 * 86_400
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
        return Array(rated.sorted { $0.score == $1.score ? $0.id < $1.id : $0.score > $1.score }.prefix(limit))
    }

    /// Eine eigene, gespeicherte Kombi für heute bewerten (Gründe wie bei den Vorschlägen), nil wenn ein Teil fehlt.
    static func own(_ ids: [UUID], from all: [PlannerPiece], occasion: Occasion, weather: Weather, now: Date = .now) -> OutfitSuggestion? {
        let pieces = ids.compactMap { id in all.first { $0.id == id } }
        guard !pieces.isEmpty, pieces.count == ids.count else { return nil }
        let rated = rate(pieces, occasion: occasion, weather: weather, now: now)
        return OutfitSuggestion(pieces: rated.pieces, score: rated.score, reasons: [.own] + rated.reasons.filter { $0 != .closest },
                                isOwn: true)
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
    static func csv(_ rows: [Row], decimal: String = ".") -> String {
        func amount(_ value: Double) -> String {
            String(format: "%.2f", value).replacingOccurrences(of: ".", with: decimal)
        }
        func cell(_ text: String) -> String {
            let line = text.components(separatedBy: .newlines).joined(separator: " ")
            let clean = line.replacingOccurrences(of: "\"", with: "\"\"")
            return clean.contains(";") || clean.contains("\"") ? "\"\(clean)\"" : clean
        }
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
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
    static func layout(for month: Date, calendar: Calendar = .current) -> (leading: Int, count: Int) {
        guard let interval = calendar.dateInterval(of: .month, for: month),
              let range = calendar.range(of: .day, in: .month, for: month) else { return (0, 30) }
        let weekday = calendar.component(.weekday, from: interval.start)
        return ((weekday - calendar.firstWeekday + 7) % 7, range.count)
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

    static func plan(from all: [PlannerPiece], days: Int, occasions: [Occasion], weather: Weather) -> Plan {
        let wanted = occasions.isEmpty ? [Occasion.casual] : occasions
        // Für die Reise zählt nicht, was zuletzt getragen wurde.
        let fresh = all.map {
            PlannerPiece(id: $0.id, category: $0.category, hex: $0.hex, formality: $0.formality, warmth: $0.warmth,
                         occasions: $0.occasions, wearCount: $0.wearCount, lastWorn: nil, addedAt: $0.addedAt)
        }
        var packed: [PlannerPiece] = []
        var chosen: [OutfitSuggestion] = []
        var ready: [Occasion: [OutfitSuggestion]] = [:]
        for day in 0..<max(days, 0) {
            let occasion = wanted[day % wanted.count]
            let options = ready[occasion] ?? OutfitPlanner.suggest(from: fresh, occasion: occasion, weather: weather, limit: 12)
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
                     now: Date = .now) -> [Int: [UUID]] {
        var plan = taken.filter { !$0.value.isEmpty }
        var result: [Int: [UUID]] = [:]
        let mains = Set(all.filter { OutfitPlanner.isMain($0) }.map(\.id))
        for (day, occasion) in occasions.enumerated() where plan[day] == nil {
            let options = OutfitPlanner.suggest(from: all, occasion: occasion, weather: weather, now: now, limit: 12)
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

/// Liste auf „Heute“: zuerst was heute schon eingetragen ist, dann das Geplante, dann eigene Kombis und Vorschläge.
enum TodayList {
    static func make(from all: [PlannerPiece], worn: [UUID], planned: [UUID], own: [[UUID]], occasion: Occasion,
                     weather: Weather, now: Date = .now) -> [OutfitSuggestion] {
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
        for item in OutfitPlanner.suggest(from: all, occasion: occasion, weather: weather, now: now) { append(item) }
        return list
    }

    private static func plain(_ ids: [UUID], from all: [PlannerPiece], occasion: Occasion, weather: Weather, now: Date) -> OutfitSuggestion? {
        let pieces = ids.compactMap { id in all.first { $0.id == id } }
        guard !pieces.isEmpty, pieces.count == ids.count else { return nil }
        return OutfitPlanner.rate(pieces, occasion: occasion, weather: weather, now: now)
    }

    /// Eine eigene Kombi erscheint nur, wenn sie zum Wetter und zum Anlass passt und nicht gerade erst getragen wurde.
    static func fits(_ item: OutfitSuggestion, occasion: Occasion, weather: Weather, now: Date) -> Bool {
        guard item.pieces.allSatisfy({ OutfitPlanner.allowed($0, weather: weather) }) else { return false }
        guard !item.pieces.contains(where: { OutfitPlanner.isMain($0) && OutfitPlanner.recentlyWorn($0, now: now) }) else { return false }
        let tagged = item.pieces.filter { !$0.occasions.isEmpty }
        return tagged.isEmpty || tagged.contains { $0.occasions.contains(occasion) }
    }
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

    static func check(_ item: PlannerPiece, closet: [PlannerPiece]) -> ClosetMatch {
        let others = closet.filter { $0.id != item.id }
        let similar = others
            .filter { $0.category == item.category }
            .compactMap { piece -> (UUID, Double)? in
                guard let distance = colorDistance(piece.hex, item.hex), distance < 0.2,
                      abs(piece.formality - item.formality) <= 1, piece.warmth == item.warmth else { return nil }
                return (piece.id, distance)
            }
            .sorted { $0.1 < $1.1 }
            .map(\.0)
        let fitting = others.filter { partner($0.category, of: item.category) && goes([item, $0]) }
        let list = outfits(with: item, from: fitting)
        // Ein Kleid ist auch ohne passende Schuhe im Schrank eine Kombi.
        let count = item.category == .dress ? max(list.count, 1) : list.count
        let verdict: Verdict
        if others.count < 5 { verdict = .tooFewPieces }
        else if !similar.isEmpty { verdict = .similarOwned }
        else if count >= 3 || (count == 0 && fitting.count >= 5) { verdict = .worthIt }
        else { verdict = .fewMatches }
        return ClosetMatch(verdict: verdict, similar: similar, combines: fitting.map(\.id), newOutfits: count, outfits: list)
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

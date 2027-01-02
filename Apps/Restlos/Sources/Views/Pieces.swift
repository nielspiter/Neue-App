import SwiftUI
import UIKit
import PhotoCore

// Lauf 5, Design „Küchentisch“: kleine Bausteine, die mehrere Bildschirme teilen.

/// D20: Namen höchstens zwei Zeilen, getrennt nur an Leerzeichen, nie mitten im Wort („Cherrytoma-ten“).
enum NameSplit {
    static let maxLines = 2

    /// Ein Wort bleibt eine Zeile; sonst die Trennstelle, bei der die längere Zeile am kürzesten ist
    /// („Reis vom Vortag“ → „Reis vom“ / „Vortag“).
    static func lines(_ name: String) -> [String] {
        let words: [String] = name.split(separator: " ").map { String($0) }
        guard words.count > 1 else { return [name] }
        var best: [String] = [name]
        var bestLength = Int.max
        for cut in 1..<words.count {
            let first: String = words[0..<cut].joined(separator: " ")
            let second: String = words[cut...].joined(separator: " ")
            let length = max(first.count, second.count)
            if length < bestLength {
                best = [first, second]
                bestLength = length
            }
        }
        return best
    }
}

/// Name ohne Silbentrennung: eine Zeile, wenn sie passt; sonst zwei an der besten Stelle; passt ein Wort nicht in die
/// Breite, wird es leicht verkleinert statt getrennt.
struct BalancedName: View {
    let name: String
    var font: Font
    var alignment: TextAlignment = .leading

    private var stack: HorizontalAlignment {
        switch alignment {
        case .center: return .center
        case .trailing: return .trailing
        default: return .leading
        }
    }

    private var lines: [String] { NameSplit.lines(name) }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            Text(name).font(font).lineLimit(1).fixedSize(horizontal: true, vertical: false)
            VStack(alignment: stack, spacing: 0) {
                ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                    Text(line).font(font).lineLimit(1).fixedSize(horizontal: true, vertical: false)
                }
            }
            VStack(alignment: stack, spacing: 0) {
                ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                    Text(line).font(font).lineLimit(1).minimumScaleFactor(0.6)
                }
            }
        }
        .multilineTextAlignment(alignment)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(name)
    }
}

/// Warme, flache Zeichnung eines Lebensmittels (`warm_art.py`, Vektor), sonst das Symbol der Gruppe in Warmgrau.
struct FoodPicture: View {
    let name: String
    var category: String = "other"
    var size: CGFloat = 40
    /// Neue Gestaltung: Foto statt Zeichnung.
    var isPhoto: Bool = false

    @MainActor private var asset: String? {
        if isPhoto { return FoodPick.match(name).flatMap { FoodPhoto.image($0) }?.name }
        return FoodArt.match(name)?.warmAssetName
    }

    var body: some View {
        Group {
            if let asset {
                Image(asset)
                    .resizable()
                    .scaledToFit()
            } else {
                GroupCrate(category: category, width: size * 0.9)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Kiste für Sachen ohne eigene Zeichnung, warm und flach wie die anderen Bilder. Das Zeichen vorn steht für die Gruppe, nie
/// für ein bestimmtes Lebensmittel (vorher stand bei Champignons eine graue Karotte).
struct GroupCrate: View {
    let category: String
    let width: CGFloat

    /// Höhe je Breite.
    static let ratio: CGFloat = 0.72

    static func tint(_ category: String) -> Color {
        switch category {
        case "produce": return Color(hex: 0x3F8F3A)
        case "dairy": return Color(hex: 0x3D7BC8)
        case "meat_fish": return Color(hex: 0xC8452F)
        case "grains": return Color(hex: 0xB07A1E)
        default: return Color(hex: 0x7A5634)
        }
    }

    var body: some View {
        let height: CGFloat = width * Self.ratio
        ZStack(alignment: .top) {
            RoundedRectangle(cornerRadius: width * 0.07, style: .continuous)
                .fill(Color(hex: 0xCF9560))
                .overlay(alignment: .trailing) {
                    Rectangle().fill(Color(hex: 0xA8713F).opacity(0.55)).frame(width: width * 0.16)
                }
                .clipShape(RoundedRectangle(cornerRadius: width * 0.07, style: .continuous))
                .frame(width: width * 0.88, height: height * 0.88)
                .padding(.top, height * 0.12)
            RoundedRectangle(cornerRadius: width * 0.05, style: .continuous)
                .fill(Color(hex: 0xE3B07C))
                .frame(width: width, height: height * 0.24)
            Circle()
                .fill(Color(hex: 0xFFF6E6))
                .frame(width: width * 0.4, height: width * 0.4)
                .overlay {
                    Image(systemName: Pantry.symbol(for: category))
                        .font(.system(size: width * 0.2, weight: .bold))
                        .foregroundStyle(Self.tint(category))
                }
                .padding(.top, height * 0.36)
        }
        .frame(width: width, height: height, alignment: .top)
        .accessibilityHidden(true)
    }
}

/// D18: ein gezeichnetes Gericht je Rezept, gewählt nach Wörtern im Titel (alle 8 Sprachen, getestet).
enum DishArt: String, CaseIterable {
    case pan, bowl, bake, pasta, salad
    /// Lauf 19 (X8): Reis in der Pfanne („Reispfanne mit Spinat“) bekam die Suppenschale (`bowl`, wegen „reis“). Jetzt eine
    /// eigene Pfanne mit Reis, Spinat und Feta (`dish_ricepan`, `warm_art.py`).
    case ricePan = "ricepan"

    var assetName: String { "dish_\(rawValue)" }

    /// Lauf 19 (X8): Wörter für „Pfanne“ (Titel mit Reis-Wort und Pfannen-Wort → `ricePan`).
    static let panKeys: [String] = ["pfanne", "pan", "skillet", "wok", "padella", "sarten", "poele", "frigideira", "patelni",
                                    "koekenpan", "stirfry"]
    /// Lauf 19 (X8): Reis-Wörter aus `bowl`.
    static let riceKeys: [String] = ["reis", "rice", "arroz", "riz", "rijst", "ryz", "ryzu", "riso", "pilaf"]

    /// Wortanfang oder Wortende; unter 4 Buchstaben nur ganzes Wort (wie `match`).
    static func hits(_ keys: [String], in words: [String]) -> Bool {
        for key in keys {
            let whole = key.count < 4
            for word in words {
                if word == key { return true }
                if !whole && (word.hasPrefix(key) || word.hasSuffix(key)) { return true }
            }
        }
        return false
    }

    /// Reihenfolge der Prüfung: Nudeln vor Ofen vor Salat vor Schale; sonst die Pfanne.
    static let order: [DishArt] = [.pasta, .bake, .salad, .bowl]

    /// Wortanfang oder Wortende (deutsche Zusammensetzungen wie „Tomatensuppe“); unter 4 Buchstaben nur ganzes Wort.
    var keys: [String] {
        switch self {
        case .pasta:
            return ["nudel", "pasta", "spaghetti", "penne", "noodle", "fusilli", "tagliatelle", "lasagne", "lasagna",
                    "gnocchi", "makkaroni", "macaroni", "pates", "fideo", "macarr", "makaron", "maccheroni", "ramen", "udon"]
        case .bake:
            return ["ofen", "auflauf", "gratin", "oven", "baked", "roast", "four", "horno", "forno", "assado", "zapiek",
                    "pieczon", "frittata", "quiche", "tarte", "lasagnette", "ovenschotel", "bake"]
        case .salad:
            return ["salat", "salad", "salade", "insalata", "ensalada", "salada", "sla", "salatka", "salatk", "bowl"]
        case .bowl:
            return ["reis", "rice", "risotto", "suppe", "soup", "soupe", "sopa", "zuppa", "minestrone", "soep", "zupa",
                    "curry", "eintopf", "porridge", "brei", "chili", "arroz", "riz", "rijst", "ryz", "ryzu", "riso", "dal",
                    "stew", "ragout", "ragu", "eintopf", "congee", "pilaf"]
        case .pan, .ricePan:
            return []
        }
    }

    static func match(_ title: String) -> DishArt {
        let words: [String] = FoodArt.normalized(title).split(separator: " ").map { String($0) }
        // Lauf 19 (X8): Reis und Pfanne im Titel → Reispfanne (vor der Schale, die „reis“ sonst fängt).
        if hits(riceKeys, in: words) && hits(panKeys, in: words) { return .ricePan }
        for art in order {
            for key in art.keys {
                let whole = key.count < 4
                for word in words {
                    if word == key { return art }
                    if !whole && (word.hasPrefix(key) || word.hasSuffix(key)) { return art }
                }
            }
        }
        return .pan
    }
}

/// Gericht auf cremiger Bildfläche (Rezeptkarten, Ergebnis), oder das echte Foto des Kühlschranks.
struct DishThumbnail: View {
    let title: String
    var photo: Data?
    var size: CGFloat = 84

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        Group {
            if let photo, let image = UIImage(data: photo) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                Image(DishArt.match(title).assetName)
                    .resizable()
                    .scaledToFit()
                    .padding(size * 0.06)
            }
        }
        .frame(width: size, height: size)
        .background(Kitchen.pictureGround, in: shape)
        .clipShape(shape)
        .accessibilityHidden(true)
    }
}

/// Kapsel 24 pt mit einer Bedeutung: grün „Rettet 3“, blau „Fehlt: Sojasauce“, neutral „Alles da“.
struct KitchenPill: View {
    enum Kind { case saved, missing, neutral }

    let text: String
    var systemImage: String?
    let kind: Kind

    private var textColor: Color {
        switch kind {
        case .saved: return Kitchen.savedText
        case .missing: return Kitchen.missing
        case .neutral: return Kitchen.secondary
        }
    }

    private var fill: Color {
        switch kind {
        case .saved: return Kitchen.savedFill
        case .missing: return Kitchen.missingFill
        case .neutral: return Kitchen.neutralFill
        }
    }

    var body: some View {
        HStack(spacing: 5) {
            if let systemImage {
                Image(systemName: systemImage).font(.caption2.weight(.bold))
            }
            Text(text).font(.footnote.weight(.semibold)).lineLimit(1)
        }
        .foregroundStyle(textColor)
        .padding(.horizontal, 10)
        .frame(minHeight: 24)
        .background(fill, in: Capsule())
    }
}

/// Hinweis zu Allergie oder Ernährung: eigene Zeile mit Warnsymbol, auf neutraler Fläche (kein Rot, das bleibt „heute“).
struct KitchenNotice: View {
    let text: String
    var systemImage: String = "exclamationmark.triangle.fill"

    var body: some View {
        Label {
            Text(text).foregroundStyle(Kitchen.ink)
        } icon: {
            Image(systemName: systemImage).foregroundStyle(Kitchen.ink)
        }
        .font(.footnote.weight(.semibold))
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Kitchen.neutralFill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

/// Lauf 8 (G10): Text, der nur zwischen ganzen Wörtern umbricht. iOS trennt deutsche Wörter sonst mit Bindestrich
/// („Cherry-/tomaten“). Jedes Wort steht für sich im Fließ-Layout; VoiceOver liest den ganzen Satz.
struct UnbrokenText: View {
    let text: String

    /// Wörter mit ihren Satzzeichen („Verwendet:“, „Eier,“), getestet.
    static func words(_ text: String) -> [String] {
        var out: [String] = []
        for piece: Substring in text.split(separator: Character(" ")) where !piece.isEmpty { out.append(String(piece)) }
        return out
    }

    var body: some View {
        FlowLayout(spacing: 4) {
            ForEach(Array(Self.words(text).enumerated()), id: \.offset) { _, word in
                Text(word).fixedSize()
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
    }
}

/// Breite des weichen Auslaufs am rechten Rand (Lauf 7, E11; getestet: schmaler als der Rand plus eine halbe Kapsel).
enum KitchenFade {
    static let width: CGFloat = 36
}

/// Karte mit 16 pt Innenrand in voller Breite (statt `Card` des Kerns, der den Kern-Grund und keinen Schatten hat).
struct KitchenBox<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .kitchenCard()
    }
}

extension View {
    /// Lauf 7 (E11): Waagerechte Reihen („Hat Zeit“, Abzeichen) laufen am rechten Rand weich aus, statt ein Wort hart
    /// abzuschneiden; so ist trotzdem zu sehen, dass es weitergeht.
    func trailingFade(width: CGFloat = KitchenFade.width) -> some View {
        mask {
            HStack(spacing: 0) {
                Rectangle().fill(Color.black)
                LinearGradient(colors: [Color.black, Color.black.opacity(0)], startPoint: .leading, endPoint: .trailing)
                    .frame(width: width)
            }
        }
    }

    /// Weiße Karte, Radius 18 continuous. Lauf 20: zwei leichte Schatten in Tinte #142033 (0/1/2 5 % und 0/4/14 5 %, E.md).
    func kitchenCard(radius: CGFloat = Kitchen.cardRadius) -> some View {
        background {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(Kitchen.surface)
                .shadow(color: Color(hex: 0x142033).opacity(0.05), radius: 1, x: 0, y: 1)
                .shadow(color: Color(hex: 0x142033).opacity(0.05), radius: 7, x: 0, y: 4)
        }
    }
}

/// Überschrift einer Hauptseite: Oberzeile in Versalien, Titel in New York fett 34 (Serifen nur hier und bei Rezepten).
struct KitchenHeader<Trailing: View>: View {
    let overline: String?
    let title: String
    let trailing: Trailing
    /// Lauf 14 (N7): gesetzt über `oneLine(short:)`.
    private var shortTitle: String?

    init(overline: String? = nil, title: String, @ViewBuilder trailing: () -> Trailing) {
        self.overline = overline
        self.title = title
        self.trailing = trailing()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center, spacing: 10) {
                // Lauf 20 „Zeitleiste“: Oberzeile in normaler Schreibweise, 15 mittel, Text 2 („Dezember“).
                if let overline {
                    Text(overline)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Kitchen.secondary)
                }
                Spacer(minLength: 8)
                trailing
            }
            if let shortTitle {
                // Lauf 14 (N7): eine Zeile: erst `title`, sonst `shortTitle`; erst bei sehr großer Schrift umbrechen.
                ViewThatFits(in: .horizontal) {
                    Text(title).lineLimit(1)
                    Text(shortTitle).lineLimit(1)
                    Text(shortTitle).fixedSize(horizontal: false, vertical: true)
                }
                .font(Kitchen.titleLarge)
                .foregroundStyle(Kitchen.ink)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(title)
                .accessibilityAddTraits(.isHeader)
            } else {
                Text(title)
                    .font(Kitchen.titleLarge)
                    .foregroundStyle(Kitchen.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
        }
    }

    /// Lauf 14 (N7): kürzere Fassung, falls `title` nicht in eine Zeile passt (nur der Start nutzt das).
    func oneLine(short: String) -> Self {
        var copy = self
        copy.shortTitle = short
        return copy
    }
}

extension KitchenHeader where Trailing == EmptyView {
    init(overline: String? = nil, title: String) {
        self.init(overline: overline, title: title) { EmptyView() }
    }
}

/// Umriss des Glases (wie `art_glass`, 120 × 150): als kleines Symbol im Hinweis „23 gerettet“.
struct JarShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        var path = Path()
        path.addRoundedRect(in: CGRect(x: rect.minX + w * 0.22, y: rect.minY, width: w * 0.56, height: h * 0.14),
                            cornerSize: CGSize(width: w * 0.06, height: w * 0.06))
        path.addRoundedRect(in: CGRect(x: rect.minX + w * 0.12, y: rect.minY + h * 0.2, width: w * 0.76, height: h * 0.8),
                            cornerSize: CGSize(width: w * 0.2, height: w * 0.2), style: .continuous)
        return path
    }
}

/// Lauf 25 (AJ1): ein Feld der Wochenleiste auf „Gerettet“: Wochentag oben oder Tag mit Zahl darunter. Die Kennung ist
/// über beide Arten eindeutig (`RescueGoal.calendarCells`).
enum CalendarCell: Identifiable, Equatable {
    case letter(index: Int, text: String)
    case day(index: Int, day: Int, count: Int, isToday: Bool, inMonth: Bool)

    var id: String {
        switch self {
        case .letter(let index, _): return "letter-\(index)"
        case .day(let index, _, _, _, _): return "day-\(index)"
        }
    }

    /// Gerettetes an diesem Tag (Wochentage: 0).
    var count: Int {
        switch self {
        case .letter: return 0
        case .day(_, _, let count, _, _): return count
        }
    }
}

/// Monatsziel „23 von 30“ und das Glas (Übernahme 1 und 2 aus Entwurf C; getestet).
enum RescueGoal {
    /// Ziel im Monat: zehn Lebensmittel je Reste-Gericht im Wochenziel (2 → 20, 3 → 30, 5 → 50).
    static func monthlyGoal(weekly: Int) -> Int { max(weekly, 1) * 10 }

    /// Was in diesem Monat verbraucht wurde.
    static func monthItems(_ items: [PantryItem], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [PantryItem] {
        items.filter { item in
            guard let used = item.usedAt else { return false }
            return calendar.isDate(used, equalTo: now, toGranularity: .month)
        }
    }

    /// Füllstand 0…1.
    static func fraction(count: Int, goal: Int) -> Double {
        guard goal > 0 else { return 0 }
        return min(max(Double(count) / Double(goal), 0), 1)
    }

    /// „Noch 7 bis zu deinem Monatsziel“, bei 1 eigene Form, erreicht „Monatsziel geschafft“.
    static func remainingText(count: Int, goal: Int) -> String {
        let left = goal - count
        if left <= 0 { return T("progress.goal.done") }
        return left == 1 ? T("progress.goal.left.one") : T("progress.goal.left", left)
    }

    /// Wie viele Bildchen im Glas liegen (je Viertel Füllung eins, höchstens `limit`).
    static func visiblePictures(fraction: Double, limit: Int = 4) -> Int {
        let clamped = min(max(fraction, 0), 1)
        return min(limit, Int((clamped * Double(limit)).rounded(.up)))
    }

    /// Lauf 7 (E5): Das Glas zeigt jedes Gerettete als eigene Figur, in sechs Reihen bis zum Monatsziel (30 → 5 je
    /// Reihe). Ergebnis: Figuren je Reihe von unten nach oben. Mehr als das Ziel passt nicht hinein.
    static let glassRows = 6

    static func glassLayout(count: Int, goal: Int) -> (perRow: Int, rows: [Int]) {
        let perRow: Int = max(1, Int((Double(max(goal, 1)) / Double(glassRows)).rounded(.up)))
        var left: Int = min(max(count, 0), perRow * glassRows)
        var rows: [Int] = []
        while left > 0 {
            let take: Int = min(perRow, left)
            rows.append(take)
            left -= take
        }
        return (perRow, rows)
    }

    // Lauf 21 (Aufräumen): Die Wochenfunktionen der alten Wochenreihe (`barHeight`, `emptyDot`, `dayDot`,
    // `dayRowHeight`, `weekSpoken`, `weekCounts`, `todayIndex`) entfallen; seit Lauf 20 zeigt der Monatskalender die Tage
    // (`monthCounts`, `monthLeadingBlanks`).

    /// Kurze Namen der Wochentage in derselben Reihenfolge. Lauf 18 (V9): zwei Buchstaben („Mo Di Mi Do Fr Sa So“)
    /// statt einem („M D M D …“ war doppeldeutig); reichen zwei in einer Sprache nicht zum Unterscheiden (pt „qua“/„qui“),
    /// so viele wie nötig. Aus den Kurznamen des Kalenders, also in jeder Sprache lokalisiert. Getestet.
    static func weekdayLetters(calendar: Calendar = TextLanguage.calendar) -> [String] {
        let start = calendar.firstWeekday - 1
        let ordered: [String] = (0..<7).map { calendar.shortStandaloneWeekdaySymbols[(start + $0) % 7] }
        return uniqueShortNames(ordered, locale: calendar.locale ?? .current)
    }

    /// Lauf 18 (V9): kürzeste eindeutige Fassung ab zwei Buchstaben, ohne Punkt, erster Buchstabe groß.
    static func uniqueShortNames(_ names: [String], locale: Locale = .current) -> [String] {
        let cleaned: [String] = names.map { $0.trimmingCharacters(in: CharacterSet(charactersIn: ". ")) }
        let longest: Int = cleaned.map(\.count).max() ?? 2
        for length in 2...max(longest, 2) {
            let short: [String] = cleaned.map { name in
                let part: String = String(name.prefix(length))
                return part.prefix(1).uppercased(with: locale) + part.dropFirst()
            }
            if Set(short).count == short.count { return short }
        }
        return cleaned
    }

    /// Lauf 20 „Zeitleiste“: Gerettetes je Tag des laufenden Monats (Stelle 0 = der 1.). Summe = `monthItems`. Getestet.
    static func monthCounts(_ items: [PantryItem], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [Int] {
        guard let days = calendar.range(of: .day, in: .month, for: now) else { return [] }
        var counts: [Int] = Array(repeating: 0, count: days.count)
        for item in items {
            guard let used = item.usedAt, calendar.isDate(used, equalTo: now, toGranularity: .month) else { continue }
            let day: Int = calendar.component(.day, from: used)
            if (1...days.count).contains(day) { counts[day - 1] += 1 }
        }
        return counts
    }

    /// Lauf 22 (AD4): nur die Reihe des Monatskalenders mit dem heutigen Tag (7 Felder, `nil` = Tag aus dem Vor- oder
    /// Folgemonat). Vorher der ganze Monat (5–6 Reihen), bei 2 belegten von 31 Tagen ein Drittel leerer Bildschirm; die
    /// Summe des Monats steht im Ring darüber. Getestet.
    /// Lauf 24 (AI9): „Gerettet“ nutzt `weekDays` (sieben Tage mit Datum auch über die Monatsgrenze); `weekRow` bleibt
    /// als Rechnung der Monatsreihe.
    static func weekRow(blanks: Int, days: Int, today: Int) -> [Int?] {
        let blankCells: [Int?] = Array(repeating: nil, count: max(blanks, 0))
        let dayCells: [Int?] = (0..<max(days, 0)).map { index in Optional(index + 1) }
        let cells: [Int?] = blankCells + dayCells
        let day: Int = min(max(today, 1), max(days, 1))
        let row: Int = max(max(blanks, 0) + day - 1, 0) / 7
        let start: Int = row * 7
        var out: [Int?] = start < cells.count ? Array(cells[start..<min(start + 7, cells.count)]) : []
        while out.count < 7 { out.append(nil) }
        return out
    }

    /// Lauf 24 (AI9): die sieben Tage der laufenden Woche (erster Tag = erster Wochentag des Kalenders, wie
    /// `weekdayLetters`), auch über die Monatsgrenze („28. 29. 30. 31. 1. 2. 3.“). `weekRow` ließ Tage aus dem anderen
    /// Monat leer. Getestet.
    static func weekDays(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [Date] {
        let today: Date = calendar.startOfDay(for: now)
        let weekday: Int = calendar.component(.weekday, from: today)
        let back: Int = (weekday - calendar.firstWeekday + 7) % 7
        let start: Date = calendar.date(byAdding: .day, value: -back, to: today) ?? today
        return (0..<7).map { offset in calendar.date(byAdding: .day, value: offset, to: start) ?? start }
    }

    /// Lauf 24 (AI9): Gerettetes (verbraucht) je Tag in `days`, gleiche Zählung wie `monthCounts`, aber monatsübergreifend.
    static func dayCounts(_ items: [PantryItem], days: [Date], calendar: Calendar = TextLanguage.calendar) -> [Int] {
        days.map { day in
            items.filter { item in
                guard let used = item.usedAt else { return false }
                return calendar.isDate(used, inSameDayAs: day)
            }.count
        }
    }

    /// Lauf 25 (AJ1): alle Felder der Wochenleiste in EINER Liste mit eindeutiger Kennung („letter-0“ … „day-6“).
    /// Ursache des leeren Streifens in Lauf 24 („5-fortschritt“: Mo–So ohne Datum und ohne Zahl, obwohl `dayCounts`
    /// Mo 2 / Di 2 lieferte und darum die Legende stand): Im `LazyVGrid` liefen zwei `ForEach` mit `id: \.offset`, die
    /// Wochentage und die Tage hatten also beide die Kennungen 0…6. Ein Lazy-Raster legt Zellen gleicher Kennung
    /// zusammen und zeichnete die Tage nicht (in Lauf 22/23 machte die `if/else`-Verzweigung der Zellen die Kennung
    /// zufällig verschieden, mit `weekDays` in Lauf 24 fiel sie weg). Jetzt eine Liste, jede Kennung einmal. Getestet.
    static func calendarCells(_ items: [PantryItem], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [CalendarCell] {
        let letters: [String] = weekdayLetters(calendar: calendar)
        let week: [Date] = weekDays(now: now, calendar: calendar)
        let counts: [Int] = dayCounts(items, days: week, calendar: calendar)
        var out: [CalendarCell] = letters.enumerated().map { index, letter in CalendarCell.letter(index: index, text: letter) }
        for (index, date) in week.enumerated() {
            out.append(CalendarCell.day(index: index, day: calendar.component(.day, from: date),
                                        count: index < counts.count ? counts[index] : 0,
                                        isToday: calendar.isDate(date, inSameDayAs: now),
                                        inMonth: calendar.isDate(date, equalTo: now, toGranularity: .month)))
        }
        return out
    }

    /// Lauf 20: leere Felder vor dem 1. im Kalender (erste Spalte = erster Wochentag des Kalenders, wie `weekdayLetters`).
    static func monthLeadingBlanks(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
        guard let start = calendar.dateInterval(of: .month, for: now)?.start else { return 0 }
        let weekday: Int = calendar.component(.weekday, from: start)
        return (weekday - calendar.firstWeekday + 7) % 7
    }
}

/// Das Glas im Gerettet-Block: Vektor-Bild `art_glass`, Füllstand als grüne Form mit Maske, darin Zutaten-Bildchen.
struct RescueGlass: View {
    let fraction: Double
    let names: [String]
    /// Lauf 7 (E5): Monatsziel; mit Ziel liegt jedes Gerettete als eigene Figur im Glas (`RescueGoal.glassLayout`).
    var goal: Int = 0

    /// Lauf 10 (K13): Deckkraft der grünen Füllung (vorher 0,22, hellgrün auf Mint kaum zu sehen).
    static let fillOpacity: Double = 0.4

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let inner = CGRect(x: w * 16 / 120, y: h * 30 / 150, width: w * 88 / 120, height: h * 116 / 150)
            let layout: (perRow: Int, rows: [Int]) = RescueGoal.glassLayout(count: names.count, goal: goal)
            let rowHeight: CGFloat = inner.height / CGFloat(RescueGoal.glassRows)
            let byFraction: CGFloat = inner.height * CGFloat(min(max(fraction, 0), 1))
            let byRows: CGFloat = goal > 0 ? rowHeight * CGFloat(layout.rows.count) : 0
            let level: CGFloat = max(byFraction, byRows)
            let shown = Array(names.prefix(RescueGoal.visiblePictures(fraction: fraction)))
            ZStack {
                ZStack(alignment: .bottom) {
                    Color.clear
                    // Lauf 10 (K13): Füllung kräftiger (40 statt 22 %) mit klarer Oberkante: „4 von 30“ ist im Glas sichtbar.
                    Kitchen.saved.opacity(RescueGlass.fillOpacity)
                        .frame(height: level)
                        .overlay(alignment: .top) {
                            if level > 0 { Rectangle().fill(Kitchen.saved).frame(height: 2) }
                        }
                    if goal > 0 {
                        figures(layout, width: inner.width, rowHeight: rowHeight)
                    } else {
                        pictures(shown, width: inner.width, level: level)
                    }
                }
                .frame(width: inner.width, height: inner.height)
                .clipShape(RoundedRectangle(cornerRadius: inner.width * 0.2, style: .continuous))
                .position(x: inner.midX, y: inner.midY)
                Image("art_glass")
                    .resizable()
                    .frame(width: w, height: h)
                    .position(x: w / 2, y: h / 2)
            }
        }
        .aspectRatio(120.0 / 150.0, contentMode: .fit)
        .accessibilityHidden(true)
    }

    /// Lauf 7 (E5): je Gerettetem eine Figur, Reihe für Reihe von unten; die Namen bestimmen die Zeichnung.
    private func figures(_ layout: (perRow: Int, rows: [Int]), width: CGFloat, rowHeight: CGFloat) -> some View {
        let size: CGFloat = min(width / CGFloat(layout.perRow), rowHeight) * 0.92
        var starts: [Int] = []
        var running = 0
        for count in layout.rows {
            starts.append(running)
            running += count
        }
        let rowStarts: [Int] = starts
        let rows: [Int] = layout.rows
        let all: [String] = names
        return VStack(spacing: 0) {
            ForEach(Array(rows.indices.reversed()), id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(0..<rows[row], id: \.self) { column in
                        FoodPicture(name: all[rowStarts[row] + column], size: size)
                    }
                }
                .frame(height: rowHeight)
            }
        }
    }

    /// Bis zu vier Bildchen, unten zwei, darüber zwei, nur so weit die Füllung reicht.
    private func pictures(_ shown: [String], width: CGFloat, level: CGFloat) -> some View {
        let size = width * 0.44
        // Lauf 21: zu zweit je Reihe (vorher über `FridgeShelf.rows`, das mit dem alten Kühlschrank entfällt).
        let rows: [[String]] = stride(from: 0, to: shown.count, by: 2).map { Array(shown[$0..<min($0 + 2, shown.count)]) }
        return VStack(spacing: -size * 0.2) {
            ForEach(Array(rows.reversed().enumerated()), id: \.offset) { _, row in
                HStack(spacing: -size * 0.1) {
                    ForEach(Array(row.enumerated()), id: \.offset) { _, name in
                        FoodPicture(name: name, size: size)
                    }
                }
            }
        }
        .padding(.bottom, 4)
        .frame(maxHeight: max(level, 0), alignment: .bottom)
        .clipped()
    }
}

/// Lauf 7 (E10, E2 soweit App-Mittel): Titel der Navigationsleiste in der Titelschrift der App und in Tinte, auch im
/// Profil (`CoreSettingsView` des Kerns) und in Blättern. Grund und Glas der Leiste bleiben die von iOS.
/// Lauf 20 „Zeitleiste“: gerundet (`.rounded`) statt Serifen, wie die Titel der Seiten.
enum KitchenNavBar {
    /// Titelschrift in der Größe des Textstils (beim Start, mit Dynamic Type skaliert).
    @MainActor
    static func titleFont(_ style: UIFont.TextStyle, weight: UIFont.Weight) -> UIFont {
        let size: CGFloat = UIFont.preferredFont(forTextStyle: style).pointSize
        let system: UIFont = UIFont.systemFont(ofSize: size, weight: weight)
        guard let descriptor = system.fontDescriptor.withDesign(.rounded) else { return system }
        return UIFont(descriptor: descriptor, size: size)
    }

    @MainActor
    static func apply() {
        let large: [NSAttributedString.Key: Any] = [.font: titleFont(.largeTitle, weight: .bold), .foregroundColor: Kitchen.uiInk]
        let inline: [NSAttributedString.Key: Any] = [.font: titleFont(.headline, weight: .semibold), .foregroundColor: Kitchen.uiInk]
        let standard = UINavigationBarAppearance()
        standard.configureWithDefaultBackground()
        standard.largeTitleTextAttributes = large
        standard.titleTextAttributes = inline
        let edge = UINavigationBarAppearance()
        edge.configureWithTransparentBackground()
        edge.largeTitleTextAttributes = large
        edge.titleTextAttributes = inline
        UINavigationBar.appearance().standardAppearance = standard
        UINavigationBar.appearance().compactAppearance = standard
        UINavigationBar.appearance().scrollEdgeAppearance = edge
    }
}

/// Menüleiste im Ton des Grundes (D23): undurchsichtig Creme, oben eine feine Linie, aktiv Espresso, sonst Warmgrau.
enum KitchenTabBar {
    @MainActor
    static func apply() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = Kitchen.uiBackground
        appearance.shadowColor = Kitchen.uiLine
        for layout in [appearance.stackedLayoutAppearance, appearance.inlineLayoutAppearance, appearance.compactInlineLayoutAppearance] {
            layout.normal.iconColor = Kitchen.uiSecondary
            layout.normal.titleTextAttributes = [.foregroundColor: Kitchen.uiSecondary]
            layout.selected.iconColor = Kitchen.uiInk
            layout.selected.titleTextAttributes = [.foregroundColor: Kitchen.uiInk]
        }
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}

import SwiftUI
import SwiftData
import UIKit
import PhotoCore

// Neue Gestaltung von „Start“ (`LookVariant.bold`): der Vorrat steht auf Glasböden, „Heute“ oben und am größten, darunter Morgen,
// In 2 Tagen und Später, jeweils kleiner. Der Tag steht links neben seinem Boden. Gleiche Daten und gleiches Menü wie die Zeitleiste.

/// Maße der Böden (Entwurf 420 × 912: Bildhöhe, Tiefe, Einzug nach hinten) und was auf einen Boden passt.
enum BoldFridgeMath {
    /// Bildhöhe je Boden, von oben nach unten.
    static let pictures: [CGFloat] = [110, 78, 62, 54]
    static let depths: [CGFloat] = [99, 62, 49, 38]
    /// Je Boden rückt die Vorderkante um dieses Stück ein: weiter weg vom Auge.
    static let insetStep: CGFloat = 6
    /// So viel schmaler ist die Hinterkante auf jeder Seite.
    static let taper: CGFloat = 16
    /// Der Fuß der Bilder steht so weit hinter der Vorderkante (Anteil der Bildhöhe).
    static let lift: CGFloat = 0.127
    /// Heller Rand (3) und Linie (1,5) unter der Vorderkante.
    static let edge: CGFloat = 4.5

    static let dayWidth: CGFloat = 84
    static let dayGap: CGFloat = 4
    static let rowGap: CGFloat = 10
    static let recipeHeight: CGFloat = 52
    /// Niedrige iPhones (SE): engere Reihen, damit alle Böden und „Etwas hinzufügen“ über der Leiste stehen.
    static let shortRowGap: CGFloat = 8
    static let shortRecipeHeight: CGFloat = 44
    /// Abstand der Teile der Seite (Kopf, Böden, Fuß) auf niedrigen iPhones.
    static let shortPageGap: CGFloat = 10
    /// Zusätzliche Luft über „Etwas hinzufügen“, damit es nicht am untersten Boden klebt.
    static let footerGap: CGFloat = 8
    static let slotWidth: CGFloat = 72
    static let moreWidth: CGFloat = 48
    /// Höhe des Bodens „Heute“, wenn nichts fällig ist.
    static let emptyHeight: CGFloat = 40

    /// Ab so vielen Sachen ist die Liste übersichtlicher.
    static let listFrom: Int = 21

    static func showsShelves(count: Int, isAccessibilitySize: Bool) -> Bool {
        count > 0 && count < listFrom && !isAccessibilitySize
    }

    /// iPhone SE. Höhe 0 = noch nicht vermessen.
    static func isShort(_ height: CGFloat) -> Bool { height > 0 && height < 620 }

    private static func pick(_ values: [CGFloat], _ rank: Int) -> CGFloat {
        values[min(max(rank, 0), values.count - 1)]
    }

    static func picture(_ rank: Int, scale: CGFloat) -> CGFloat { pick(pictures, rank) * scale }
    static func depth(_ rank: Int, scale: CGFloat) -> CGFloat { pick(depths, rank) * scale }
    static func inset(_ rank: Int) -> CGFloat { CGFloat(max(rank, 0)) * insetStep }

    /// Die Böden enden rechts genau am Textrand.
    static func shelfWidth(page: CGFloat, dayWidth: CGFloat = BoldFridgeMath.dayWidth) -> CGFloat {
        max(page - dayWidth - dayGap, 120)
    }

    /// Wie viele Sachen nebeneinander stehen und wie viele hinter „+3“ warten.
    static func plan(count: Int, width: CGFloat, textScale: CGFloat = 1) -> (shown: Int, hidden: Int) {
        let slot: CGFloat = slotWidth * max(textScale, 1)
        let fits: Int = min(4, max(1, Int(width / slot)))
        if count <= fits { return (max(count, 0), 0) }
        let left: CGFloat = width - moreWidth
        let less: Int = min(3, max(1, Int(left / (slot - 4))))
        return (less, count - less)
    }

    /// „noch ca. 10 Tage“ je Sache nur bei höchstens zwei Sachen. Bei mehr stießen die Zeilen winzig aneinander; das Datum steht
    /// links am Boden („ab ca. 10.1.“), die Tage je Sache stehen im Blatt zum Ändern und in der Vorlesehilfe.
    static func showsDays(count: Int) -> Bool { count <= 2 }

    /// Mehr Sachen auf einem Boden: alle eine Stufe kleiner.
    static func crowd(_ shown: Int) -> CGFloat {
        if shown <= 2 { return 1 }
        return shown == 3 ? 0.8 : 0.68
    }

    /// Verkleinert die Bilder, bis alle Böden auf den Bildschirm passen, aber nie unter `least`.
    /// - Parameters:
    ///   - rest: Höhe von allem, was nicht mitschrumpft (Kopf, Namen, Rezept).
    static func scale(available: CGFloat, ranks: [Int], rest: CGFloat, least: CGFloat = 0.62) -> CGFloat {
        var high: CGFloat = 0
        for rank in ranks { high += pick(pictures, rank) * (1 + lift) }
        guard available > 0, high > 0 else { return 1 }
        return min(1, max(least, (available - rest) / high))
    }

    /// Namen, Kanten und Abstände der Böden. Die Menge steht immer unter dem Namen, auch bei einer einzelnen Sache.
    /// - Parameters:
    ///   - hasDays: Unten stehen Menge und „noch ca. 10 Tage“ in zwei Zeilen.
    ///   - broken: So viele Böden haben einen Namen, der mit Trennstrich in eine zweite Zeile umbricht.
    static func rest(counts: [Int], hasEmptyToday: Bool, hasRecipe: Bool, isShort: Bool = false, hasDays: Bool = false,
                     broken: Int = 0) -> CGFloat {
        let gap: CGFloat = isShort ? shortRowGap : rowGap
        var sum: CGFloat = 0
        for (rank, count) in counts.enumerated() {
            let lines: CGFloat
            if isShort {
                // Ab drei Sachen steht der Name in kleinerer Schrift.
                lines = count > 2 ? 34 : 38
            } else {
                lines = rank == 0 ? 41 : 39
            }
            sum += edge + lines
        }
        if hasDays { sum += 18 }
        sum += CGFloat(broken) * 16
        let rows: Int = counts.count + (hasEmptyToday ? 1 : 0)
        sum += CGFloat(max(rows - 1, 0)) * gap
        if hasEmptyToday { sum += emptyHeight + edge }
        if hasRecipe { sum += (isShort ? shortRecipeHeight : recipeHeight) + gap }
        return sum
    }

    /// Kopf und Fuß der Seite um die Böden herum.
    /// Niedrig: Kopf 82, darunter 10, über „Etwas hinzufügen“ 18, der Knopf 20 und 24 Luft bis zur Leiste. Sonst Kopf 108, 14, 22, 20 und 16.
    /// Der Beispielhinweis steht in derselben Zeile wie „Tage geschätzt“ und braucht keinen eigenen Platz.
    static func frame(hasNote: Bool, isShort: Bool = false) -> CGFloat {
        isShort ? 154 : 180
    }
}

extension FoodArt {
    /// Wo die Zeichnung in ihrem quadratischen Bild wirklich steht (Anteile, aus den PDF-Dateien gemessen). So stehen alle Sachen
    /// mit dem Fuß auf dem Boden und sind so hoch wie gewollt.
    var box: CGRect {
        switch self {
        case .apple: return Self.span(0.177, 0.113, 0.823, 0.840)
        case .bread: return Self.span(0.140, 0.240, 0.860, 0.820)
        case .broccoli: return Self.span(0.160, 0.150, 0.840, 0.930)
        case .carrot: return Self.span(0.193, 0.090, 0.955, 0.757)
        case .cheese: return Self.span(0.087, 0.247, 0.932, 0.900)
        case .feta: return Self.span(0.069, 0.249, 0.931, 0.889)
        case .chicken: return Self.span(0.080, 0.172, 0.907, 0.880)
        case .egg: return Self.span(0.128, 0.198, 0.868, 0.870)
        case .fish: return Self.span(0.120, 0.253, 0.940, 0.705)
        case .garlic: return Self.span(0.230, 0.150, 0.770, 0.890)
        case .greens: return Self.span(0.158, 0.215, 0.882, 0.868)
        case .herbs: return Self.span(0.158, 0.120, 0.750, 0.932)
        case .jar: return Self.span(0.240, 0.140, 0.760, 0.890)
        case .lemon: return Self.span(0.140, 0.200, 0.860, 0.740)
        case .milk: return Self.span(0.260, 0.060, 0.740, 0.920)
        case .oats: return Self.span(0.240, 0.160, 0.760, 0.900)
        case .onion: return Self.span(0.200, 0.085, 0.800, 0.960)
        case .pasta: return Self.span(0.068, 0.177, 0.900, 0.935)
        case .pepper: return Self.span(0.207, 0.095, 0.792, 0.900)
        case .potato: return Self.span(0.177, 0.260, 0.840, 0.800)
        case .rice: return Self.span(0.120, 0.270, 0.880, 0.900)
        case .sausage: return Self.span(0.100, 0.350, 0.900, 0.840)
        case .tomato: return Self.span(0.130, 0.145, 0.853, 0.850)
        case .yogurt: return Self.span(0.200, 0.220, 0.800, 0.897)
        case .zucchini: return Self.span(0.128, 0.207, 0.900, 0.792)
        }
    }

    private static func span(_ left: CGFloat, _ top: CGFloat, _ right: CGFloat, _ bottom: CGFloat) -> CGRect {
        CGRect(x: left, y: top, width: right - left, height: bottom - top)
    }

    /// Seitenlänge des ganzen Bildes, damit die Zeichnung in `size` passt.
    func side(fitting size: CGSize) -> CGFloat {
        let byHeight: CGFloat = size.height / box.height
        let byWidth: CGFloat = size.width / box.width
        return max(min(byHeight, byWidth), 1)
    }
}

/// Eine Sache auf einem Boden.
struct BoldThing {
    let name: String
    var category: String = "other"
    var art: FoodArt?
    var note: String?
    /// Abgelaufen: Name und „drüber“ rot.
    var isAlert: Bool = false

    init(name: String, art: FoodArt?) {
        self.name = name
        self.art = art
    }

    init(_ item: PantryItem, kind: TimelineKind, withDays: Bool) {
        name = item.name
        category = item.category
        art = FoodArt.match(item.name)
        let line: (text: String, isAlert: Bool)? = TimelineNote.item(item, kind: kind, withDays: withDays)
        note = line?.text
        isAlert = line?.isAlert ?? false
    }
}

/// Alle Namen eines Bodens haben dieselbe Größe. Fehlt einem langen Wort nur wenig, wird der ganze Boden etwas kleiner; sonst
/// bricht das Wort mit Trennstrich um. Nie wird ein einzelner Name kleiner als seine Nachbarn.
enum BoldName {
    /// So weit dürfen die Namen eines Bodens gemeinsam schrumpfen, bevor lange Wörter umbrechen.
    static let least: CGFloat = 0.9
    /// Ohne Trennwörterbuch für die Sprache: lieber alle gemeinsam kleiner als ein Umbruch mitten im Wort.
    static let leastUnbroken: CGFloat = 0.72

    /// Gemeinsame Größe aller Namen eines Bodens (1 = volle Schrift).
    /// - Parameter widest: Breite des längsten Wortes auf dem ganzen Boden in voller Größe.
    static func scale(widest: CGFloat, width: CGFloat, canHyphenate: Bool) -> CGFloat {
        guard widest > width, widest > 0 else { return 1 }
        // Ein Hauch Luft, damit gerundete Breiten nicht doch umbrechen.
        let needed: CGFloat = width / widest * 0.99
        if needed >= least { return needed }
        return canHyphenate ? 1 : max(needed, leastUnbroken)
    }

    /// - Parameter widest: Breite des längsten Wortes in der Größe, in der es steht.
    static func breaks(widest: CGFloat, width: CGFloat) -> Bool { widest > width }

    static func canHyphenate(_ locale: Locale) -> Bool { CFStringIsHyphenationAvailableForLocale(locale as CFLocale) }

    /// Schriftart der Namen eines Bodens: ab drei Sachen kleiner, „Heute“ am größten.
    static func style(rank: Int, shown: Int, isShort: Bool, isCrowded: Bool) -> UIFont.TextStyle {
        if shown > 2 || (isShort && isCrowded) { return .footnote }
        return rank == 0 && !isShort ? .body : .subheadline
    }

    static func font(_ style: UIFont.TextStyle) -> UIFont {
        UIFont.systemFont(ofSize: UIFont.preferredFont(forTextStyle: style).pointSize, weight: .semibold)
    }

    /// Breite für den Namen: Zu dritt darf er fast den ganzen Platz nutzen.
    static func room(slot: CGFloat, shown: Int, isShort: Bool) -> CGFloat {
        max(slot - (shown > 2 || isShort ? 2 : 6), 20)
    }

    static func widest(_ name: String, font: UIFont) -> CGFloat {
        let words: [String] = name.split(separator: " ").map { String($0) }
        return words.map { ($0 as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
    }

    /// Setzt an den Trennstellen unsichtbare weiche Trennstriche. Ohne Wörterbuch für die Sprache bleibt der Name, wie er ist.
    static func hyphenated(_ name: String, locale: Locale) -> String {
        let language: CFLocale = locale as CFLocale
        guard canHyphenate(locale) else { return name }
        let words: [String] = name.split(separator: " ").map { hyphenated(word: String($0), language: language) }
        return words.joined(separator: " ")
    }

    private static func hyphenated(word: String, language: CFLocale) -> String {
        let text = NSMutableString(string: word)
        let all: CFRange = CFRangeMake(0, text.length)
        var places: [Int] = []
        var end: Int = text.length
        while end > 0 {
            let place: Int = CFStringGetHyphenationLocationBeforeIndex(word as CFString, end, all, 0, language, nil)
            if place == kCFNotFound || place <= 0 || place >= end { break }
            places.append(place)
            end = place
        }
        // Von hinten nach vorn, damit die früheren Stellen gültig bleiben.
        for place in places { text.insert("\u{00AD}", at: place) }
        return text as String
    }
}

/// Unterzeile einer Sache auf dem Boden.
enum BoldNote {
    /// „5 Stück · noch ca. 10 Tage“ steht in zwei Zeilen, damit nichts gekürzt wird. Alles andere bleibt eine Zeile.
    static func lines(_ note: String?) -> [String] {
        guard let note, !note.isEmpty else { return [] }
        return note.components(separatedBy: " · ").filter { !$0.isEmpty }
    }
}

/// Bild einer Sache, Fuß genau auf der Unterkante.
private struct BoldFood: View {
    let thing: BoldThing
    let size: CGSize

    var body: some View {
        Group {
            if let art = thing.art {
                let side: CGFloat = art.side(fitting: size)
                let box: CGRect = art.box
                Image(art.warmAssetName)
                    .resizable()
                    .frame(width: side, height: side)
                    .offset(x: (0.5 - box.midX) * side, y: (1 - box.maxY) * side)
            } else {
                // Etwas niedriger als die Zeichnungen: Die Kiste ist breit und soll nicht lauter sein als die Sachen daneben.
                let side: CGFloat = min(size.width, size.height)
                GroupCrate(category: thing.category, width: side * 0.95)
            }
        }
        .frame(width: size.width, height: size.height, alignment: .bottom)
        .accessibilityHidden(true)
    }
}

/// Bild mit Schatten auf dem Boden, darunter Name und Menge.
private struct BoldSlot: View {
    let thing: BoldThing
    let rank: Int
    let scale: CGFloat
    /// Sachen nebeneinander auf diesem Boden.
    let shown: Int
    let width: CGFloat
    var isShort: Bool = false
    /// Mehr als zwei Sachen auf diesem Boden, auch wenn einige hinter „+3“ warten: auf dem kleinen iPhone kleinere Namen.
    var isCrowded: Bool = false
    /// Gemeinsame Größe aller Namen dieses Bodens (`BoldName.scale`).
    var nameScale: CGFloat = 1
    @Environment(\.colorScheme) private var colorScheme

    /// Schrift der Namen, auch zum Messen.
    private var nameFont: UIFont {
        BoldName.font(BoldName.style(rank: rank, shown: shown, isShort: isShort, isCrowded: isCrowded))
    }

    var body: some View {
        let full: CGFloat = BoldFridgeMath.picture(rank, scale: scale)
        let high: CGFloat = full * BoldFridgeMath.crowd(shown)
        let lift: CGFloat = full * BoldFridgeMath.lift
        let wide: CGFloat = min(high * 1.24, max(width - 6, 20))
        VStack(spacing: 0) {
            ZStack(alignment: .bottom) {
                Ellipse()
                    .fill(shadow)
                    .frame(width: wide * 0.65, height: high * 0.11)
                    .blur(radius: 4)
                    .offset(y: high * 0.055)
                BoldFood(thing: thing, size: CGSize(width: wide, height: high))
            }
            .frame(width: width, height: full, alignment: .bottom)
            .padding(.bottom, lift)
            text
                .padding(.top, BoldFridgeMath.edge + (isShort ? 2 : 4))
        }
        .frame(width: width)
        .contentShape(Rectangle())
    }

    private var shadow: Color {
        colorScheme == .dark ? Color.black.opacity(0.55) : Color(hex: 0x5F6E85).opacity(0.45)
    }

    private var nameColor: Color { thing.isAlert ? Kitchen.today : Kitchen.ink }
    private var noteColor: Color { thing.isAlert ? Kitchen.today : Kitchen.secondary }

    /// Oben der Name, darunter immer die Menge, auf jedem Boden an derselben Stelle.
    private var text: some View {
        let room: CGFloat = BoldName.room(slot: width, shown: shown, isShort: isShort)
        let font: UIFont = nameFont
        let widest: CGFloat = BoldName.widest(thing.name, font: font) * nameScale
        let breaks: Bool = BoldName.breaks(widest: widest, width: room)
        return VStack(spacing: 0) {
            // Alle Namen des Bodens gleich groß; ein langes Wort bricht mit Trennstrich um.
            Text(breaks ? BoldName.hyphenated(thing.name, locale: TextLanguage.dates) : thing.name)
                .font(.system(size: font.pointSize * nameScale, weight: .semibold))
                .foregroundStyle(nameColor)
                .lineLimit(4)
            // Menge und Tage je in einer Zeile: „5 Stück“, darunter „noch ca. 10 Tage“, etwas kleiner statt gekürzt.
            ForEach(Array(BoldNote.lines(thing.note).enumerated()), id: \.offset) { _, line in
                Text(line)
                    .font(thing.isAlert ? Font.footnote.weight(.semibold) : Font.footnote)
                    .foregroundStyle(noteColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .allowsTightening(true)
            }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(width: room)
    }
}

/// Glasboden von schräg oben: hinten schmaler als vorne.
private struct PlankShape: Shape {
    let taper: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + taper, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - taper, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

private struct BoldPlank: View {
    let isToday: Bool
    let depth: CGFloat

    private static let back = Kitchen.dynamic(0xDCE5EF, 0x26324A)
    private static let front = Kitchen.dynamic(0xFBFCFE, 0x172133)
    private static let todayBack = Kitchen.dynamic(0xFBD9D1, 0x4A2526)
    private static let todayFront = Kitchen.dynamic(0xFFF4F1, 0x2A1A20)
    private static let rim = Kitchen.dynamic(0xFFFFFF, 0x3B4A66)
    private static let line = Kitchen.dynamic(0xB4C0CF, 0x5A6B8A)

    var body: some View {
        let colors: [Color] = isToday ? [Self.todayBack, Self.todayFront] : [Self.back, Self.front]
        VStack(spacing: 0) {
            PlankShape(taper: BoldFridgeMath.taper)
                .fill(LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom))
                .frame(height: depth)
            Rectangle().fill(Self.rim).frame(height: 3)
            Rectangle().fill(Self.line).frame(height: 1.5)
        }
        .accessibilityHidden(true)
    }
}

/// Ein Boden: links der Tag, rechts die Sachen.
private struct BoldShelf<Content: View>: View {
    let title: String
    let sub: String
    let kind: TimelineKind
    let rank: Int
    /// Höhe vom höchsten Bild bis zur Vorderkante.
    let zone: CGFloat
    let depth: CGFloat
    let dayWidth: CGFloat
    let width: CGFloat
    @ViewBuilder let content: () -> Content

    var body: some View {
        let inset: CGFloat = BoldFridgeMath.inset(rank)
        HStack(alignment: .top, spacing: BoldFridgeMath.dayGap) {
            label
                .padding(.bottom, max(depth / 2 - 19, 0))
                .frame(width: dayWidth, alignment: .leading)
                .frame(minHeight: zone, alignment: .bottomLeading)
            ZStack(alignment: .top) {
                BoldPlank(isToday: kind == .today, depth: depth)
                    .padding(.horizontal, inset)
                    .padding(.top, zone - depth)
                content()
            }
            .frame(width: width)
        }
    }

    private var label: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.callout.weight(.bold))
                .foregroundStyle(kind.color)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(sub)
                .font(.footnote.weight(.medium))
                .foregroundStyle(Kitchen.tertiary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title + ", " + sub)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Reihenfolge auf einem Boden: Abgelaufenes zuerst, dann, was das gezeigte Rezept verbraucht, dann der Rest. Sonst steckten „Reis“ und
/// „Spinat“ hinter „+2“, während darunter „Reispfanne mit Spinat“ steht.
enum BoldOrder {
    static func usedFirst(_ day: TimelineDay<PantryItem>, uses: [String], language: String, now: Date = .now) -> TimelineDay<PantryItem> {
        guard !uses.isEmpty else { return day }
        var groups: [[PantryItem]] = [[], [], []]
        for item in day.items {
            if item.daysLeft(now: now, calendar: TextLanguage.calendar) < 0 {
                groups[0].append(item)
            } else if uses.contains(where: { Pantry.usesItem($0, item.name, language: language) }) {
                groups[1].append(item)
            } else {
                groups[2].append(item)
            }
        }
        let items: [PantryItem] = groups[0] + groups[1] + groups[2]
        return TimelineDay(id: day.id, kind: day.kind, title: day.title, sub: day.sub, items: items, showsItemDays: day.showsItemDays)
    }
}

/// Der Vorrat auf Böden. Das Rezept steht direkt unter dem Tag, dessen Sachen es verbraucht.
struct BoldFridge: View {
    let items: [PantryItem]
    /// Offene, zu Ernährung und Allergien passende Rezepte (meiste Rettung zuerst).
    let recipes: [SavedRecipe]
    /// Sichtbare Fläche zwischen Statusleiste und Menüleiste.
    let viewport: CGSize
    var onAll: () -> Void = {}
    var onMove: (PantryItem, TimelineMove) -> Void = { _, _ in }
    var onUsed: (PantryItem) -> Void = { _ in }
    var onWasted: (PantryItem) -> Void = { _ in }
    var onEdit: (PantryItem) -> Void = { _ in }

    @ScaledMetric(relativeTo: .callout) private var textScale: CGFloat = 1

    init(items: [PantryItem], recipes: [SavedRecipe], viewport: CGSize, onAll: @escaping () -> Void,
         onMove: @escaping (PantryItem, TimelineMove) -> Void, onUsed: @escaping (PantryItem) -> Void,
         onWasted: @escaping (PantryItem) -> Void, onEdit: @escaping (PantryItem) -> Void) {
        self.items = items
        self.recipes = recipes
        self.viewport = viewport
        self.onAll = onAll
        self.onMove = onMove
        self.onUsed = onUsed
        self.onWasted = onWasted
        self.onEdit = onEdit
    }

    var body: some View {
        let sorted: [TimelineDay<PantryItem>] = TimelineDays.pantry(items)
        let attached: [TimelineAttachment?] = TimelineRecipes.attach(
            days: sorted.map { $0.items.map(\.name) },
            recipes: recipes.map { (uses: $0.idea?.uses ?? [], language: $0.recipeLanguage) })
        // Nur ein Rezept: das zum frühesten Tag. Alle anderen stehen unter „Rezepte“.
        let recipeDay: Int? = attached.firstIndex { $0 != nil }
        let days: [TimelineDay<PantryItem>] = usedFirst(sorted, recipe: recipeDay.flatMap { attached[$0]?.recipe })
        let isTodayEmpty: Bool = days.first?.kind != .today
        let counts: [Int] = days.map { $0.items.count }
        let page: CGFloat = BoldFridgeMath.frame(hasNote: SampleDataNote.isShown, isShort: isShort)
        let broken: Int = days.enumerated().filter { hasBrokenName($0.element, rank: $0.offset) }.count
        let rows: CGFloat = BoldFridgeMath.rest(counts: counts, hasEmptyToday: isTodayEmpty, hasRecipe: recipeDay != nil, isShort: isShort,
                                                hasDays: days.contains { showsDays($0) }, broken: broken)
        // Brechen auf dem SE mehrere Namen um, dürfen die Bilder etwas kleiner werden, damit „Etwas hinzufügen“ sichtbar bleibt.
        let least: CGFloat = isShort ? (broken > 1 ? 0.44 : 0.5) : 0.62
        let scale: CGFloat = BoldFridgeMath.scale(available: viewport.height, ranks: Array(days.indices), rest: page + rows, least: least)
        VStack(alignment: .leading, spacing: isShort ? BoldFridgeMath.shortRowGap : BoldFridgeMath.rowGap) {
            if isTodayEmpty { emptyToday }
            ForEach(Array(days.enumerated()), id: \.element.id) { rank, day in
                shelf(day, rank: rank, scale: scale)
                if rank == recipeDay, let attachment = attached[rank], attachment.recipe < recipes.count {
                    recipeLink(recipes[attachment.recipe])
                }
            }
        }
    }

    /// Was das gezeigte Rezept verbraucht, steht auf jedem Boden vorn.
    private func usedFirst(_ days: [TimelineDay<PantryItem>], recipe: Int?) -> [TimelineDay<PantryItem>] {
        guard let recipe, recipes.indices.contains(recipe) else { return days }
        let shown: SavedRecipe = recipes[recipe]
        let uses: [String] = shown.idea?.uses ?? []
        return days.map { BoldOrder.usedFirst($0, uses: uses, language: shown.recipeLanguage) }
    }

    private var isShort: Bool { BoldFridgeMath.isShort(viewport.height) }

    private var dayWidth: CGFloat { BoldFridgeMath.dayWidth * min(max(textScale, 1), 1.25) }

    private var width: CGFloat {
        let page: CGFloat = max(viewport.width - 2 * Kitchen.edge, 280)
        return BoldFridgeMath.shelfWidth(page: page, dayWidth: dayWidth)
    }

    /// Heute ist nichts fällig: ein schmaler, ruhiger Boden mit „Alles hält noch“.
    private var emptyToday: some View {
        BoldShelf(title: T("timeline.today"), sub: TimelineDays.approx(TimelineDays.dateLabel(.now)), kind: .later, rank: 0,
                  zone: BoldFridgeMath.emptyHeight, depth: BoldFridgeMath.emptyHeight, dayWidth: dayWidth, width: width) {
            Text(T("home.title.fine"))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Kitchen.ink)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, BoldFridgeMath.taper + 6)
                .frame(width: width, height: BoldFridgeMath.emptyHeight)
        }
    }

    private func showsDays(_ day: TimelineDay<PantryItem>) -> Bool {
        day.showsItemDays && BoldFridgeMath.showsDays(count: day.items.count)
    }

    /// Aufteilung eines Bodens und die gemeinsame Größe seiner Namen.
    private struct Row {
        let plan: (shown: Int, hidden: Int)
        let slot: CGFloat
        /// Sachen nebeneinander für Bild- und Schriftgröße.
        let shown: Int
        let nameScale: CGFloat
        let isBroken: Bool
    }

    private func row(_ day: TimelineDay<PantryItem>, rank: Int) -> Row {
        let free: CGFloat = width - 2 * BoldFridgeMath.inset(rank)
        let count: Int = day.items.count
        let plan: (shown: Int, hidden: Int) = BoldFridgeMath.plan(count: count, width: free, textScale: textScale)
        let more: CGFloat = plan.hidden > 0 ? BoldFridgeMath.moreWidth : 0
        let slot: CGFloat = (free - more) / CGFloat(max(plan.shown, 1))
        let shown: Int = count == 1 ? 1 : max(plan.shown, 2)
        let font: UIFont = BoldName.font(BoldName.style(rank: rank, shown: shown, isShort: isShort, isCrowded: count > 2))
        let room: CGFloat = BoldName.room(slot: slot, shown: shown, isShort: isShort)
        let widths: [CGFloat] = day.items.prefix(plan.shown).map { BoldName.widest($0.name, font: font) }
        let widest: CGFloat = widths.max() ?? 0
        let nameScale: CGFloat = BoldName.scale(widest: widest, width: room, canHyphenate: BoldName.canHyphenate(TextLanguage.dates))
        return Row(plan: plan, slot: slot, shown: shown, nameScale: nameScale,
                   isBroken: BoldName.breaks(widest: widest * nameScale, width: room))
    }

    private func hasBrokenName(_ day: TimelineDay<PantryItem>, rank: Int) -> Bool { row(day, rank: rank).isBroken }

    private func shelf(_ day: TimelineDay<PantryItem>, rank: Int, scale: CGFloat) -> some View {
        let inset: CGFloat = BoldFridgeMath.inset(rank)
        let row: Row = self.row(day, rank: rank)
        let plan: (shown: Int, hidden: Int) = row.plan
        let zone: CGFloat = BoldFridgeMath.picture(rank, scale: scale) * (1 + BoldFridgeMath.lift)
        let shown: [PantryItem] = Array(day.items.prefix(plan.shown))
        let hidden: [PantryItem] = Array(day.items.dropFirst(plan.shown))
        return BoldShelf(title: day.title, sub: day.sub, kind: day.kind, rank: rank, zone: zone,
                         depth: BoldFridgeMath.depth(rank, scale: scale), dayWidth: dayWidth, width: width) {
            HStack(alignment: .top, spacing: 0) {
                ForEach(shown, id: \.shelfID) { item in
                    itemMenu(item) {
                        BoldSlot(thing: BoldThing(item, kind: day.kind, withDays: showsDays(day)), rank: rank, scale: scale,
                                 shown: row.shown, width: row.slot, isShort: isShort,
                                 isCrowded: day.items.count > 2, nameScale: row.nameScale)
                    }
                }
                if !hidden.isEmpty { moreButton(hidden, zone: zone) }
            }
            .padding(.horizontal, inset)
        }
    }

    /// „+3“: führt zur ganzen Liste.
    private func moreButton(_ hidden: [PantryItem], zone: CGFloat) -> some View {
        Button(action: onAll) {
            Text("+\(hidden.count)")
                .font(.callout.weight(.bold))
                .foregroundStyle(Kitchen.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(width: 44, height: 44)
                .background(Kitchen.surface, in: Circle())
                .overlay { Circle().strokeBorder(Kitchen.timeline, lineWidth: 1) }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .frame(width: BoldFridgeMath.moreWidth)
        .frame(height: max(zone - 4, 44), alignment: .bottom)
        .accessibilityLabel(hidden.map { FridgeNote.spoken($0) }.joined(separator: ", "))
        .accessibilityHint(T("timeline.title"))
    }

    private func recipeLink(_ recipe: SavedRecipe) -> some View {
        NavigationLink {
            RecipeDetailView(saved: recipe)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "book")
                    .font(.system(size: 19, weight: .medium))
                    .accessibilityHidden(true)
                Text(recipe.title)
                    .font(isShort ? Font.subheadline.weight(.semibold) : Font.body.weight(.semibold))
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
                Spacer(minLength: 4)
                Text(TimelineRecipes.meta(minutes: recipe.idea?.minutes ?? 0))
                    .font(.subheadline)
                    .lineLimit(1)
                    .fixedSize()
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.bold))
                    .accessibilityHidden(true)
            }
            .foregroundStyle(Kitchen.buttonText)
            .padding(.horizontal, 20)
            .padding(.vertical, isShort ? 3 : 8)
            .frame(maxWidth: .infinity, minHeight: isShort ? BoldFridgeMath.shortRecipeHeight : BoldFridgeMath.recipeHeight)
            .background(Kitchen.buttonFill, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    /// Dasselbe Menü wie in der Zeitleiste (`PantryTimeline`), auch für VoiceOver.
    private func itemMenu<Slot: View>(_ item: PantryItem, @ViewBuilder label: () -> Slot) -> some View {
        Menu {
            Section(T("timeline.move.title")) {
                ForEach(TimelineMove.allCases, id: \.self) { move in
                    Button(move.title) { onMove(item, move) }
                }
            }
            Button { onUsed(item) } label: { Label(T("pantry.used"), systemImage: "checkmark") }
            Button { onEdit(item) } label: { Label(T("pantry.edit"), systemImage: "pencil") }
            Button(role: .destructive) { onWasted(item) } label: { Label(T("pantry.wasted"), systemImage: "trash") }
        } label: {
            label()
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(FridgeNote.spoken(item))
        .accessibilityHint(T("timeline.item.hint"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(named: TimelineMove.today.title) { onMove(item, .today) }
        .accessibilityAction(named: TimelineMove.tomorrow.title) { onMove(item, .tomorrow) }
        .accessibilityAction(named: TimelineMove.inTwo.title) { onMove(item, .inTwo) }
        .accessibilityAction(named: TimelineMove.later.title) { onMove(item, .later) }
        .accessibilityAction(named: T("pantry.used")) { onUsed(item) }
        .accessibilityAction(named: T("pantry.edit")) { onEdit(item) }
        .accessibilityAction(named: T("pantry.wasted")) { onWasted(item) }
    }
}

extension PantryItem {
    /// Dieselbe Sache bleibt beim Umräumen dieselbe Kachel, auch wenn sie (Bildschirmfotos) nicht gespeichert ist.
    var shelfID: ObjectIdentifier { ObjectIdentifier(self) }
}

/// Zeile unter dem Titel: „Tage geschätzt · antippen zum Ändern“ mit ⓘ, mit Beispieldaten davor „Beispieldaten“.
struct BoldFridgeHint: View {
    let hasNote: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let hint: String = T("timeline.hint")
        HStack(alignment: .center, spacing: 2) {
            Text(hasNote ? T("demo.note") + " · " + hint : hint)
                .font(hasNote ? Font.footnote : Font.subheadline)
                .foregroundStyle(Kitchen.secondary)
                .lineLimit(typeSize > .xLarge ? 2 : 1)
                .minimumScaleFactor(0.75)
            InfoButton(text: HomeInfo.text)
        }
    }
}

/// Kleines iPhone: Datum und Titel je in einer Zeile neben Kamera und Profil, bei langen Sprachen etwas kleiner statt gekürzt.
struct ShortHeadline<DateLine: View, TitleLine: View>: View {
    let date: DateLine
    let title: TitleLine

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            date.lineLimit(1).minimumScaleFactor(0.8)
            title.lineLimit(1).minimumScaleFactor(0.7)
        }
    }
}

/// Leerer Start: dieselben Böden mit den Beispielen der bisherigen Vorschau (`EmptyStartPreview`), als „Beispiel“ gekennzeichnet.
struct BoldStartPreview: View {
    let viewport: CGSize

    /// Kopf, Rahmen, „Schnell eintragen“ und Foto-Knopf rund um die Böden.
    static let rest: CGFloat = 532
    /// Auf dem kleinen iPhone beginnt „Schnell eintragen“ erst unter dem Foto-Knopf (`EmptyStartLayout.firstScreen`).
    static let shortRest: CGFloat = 440
    /// Innenrand des gestrichelten Rahmens, wie bei der bisherigen Vorschau.
    static let inset: CGFloat = 16

    var body: some View {
        let days: [TimelineDay<EmptyStartPreview.Sample>] = TimelineDays.days(EmptyStartPreview.samples, name: { $0.name },
                                                                              daysLeft: { $0.days })
        // „Später“ steht zwei Stufen tiefer als „Heute“.
        let ranks: [Int] = days.indices.map { $0 * 2 }
        let rest: CGFloat = BoldFridgeMath.isShort(viewport.height) ? Self.shortRest : Self.rest
        let scale: CGFloat = BoldFridgeMath.scale(available: viewport.height, ranks: ranks, rest: rest, least: 0.5)
        VStack(alignment: .leading, spacing: BoldFridgeMath.rowGap) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(T("home.preview.title"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Kitchen.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Text(T("home.preview.badge"))
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Kitchen.secondary)
                    .padding(.horizontal, 10)
                    .frame(minHeight: 24)
                    .background(Kitchen.neutralFill, in: Capsule())
            }
            ForEach(Array(days.enumerated()), id: \.element.id) { index, day in
                shelf(day, rank: ranks[index], scale: scale)
            }
        }
        .padding(Self.inset)
        .frame(maxWidth: .infinity, alignment: .leading)
        // Gestrichelt wie die bisherige Vorschau: ein Beispiel, kein echter Vorrat.
        .background {
            RoundedRectangle(cornerRadius: Kitchen.cardRadius, style: .continuous)
                .strokeBorder(Kitchen.secondary.opacity(0.45), style: StrokeStyle(lineWidth: 1.5, dash: EmptyStartPreview.dash))
        }
        .accessibilityElement(children: .combine)
    }

    private func shelf(_ day: TimelineDay<EmptyStartPreview.Sample>, rank: Int, scale: CGFloat) -> some View {
        let page: CGFloat = max(viewport.width - 2 * Kitchen.edge - 2 * Self.inset, 240)
        let width: CGFloat = BoldFridgeMath.shelfWidth(page: page)
        let inset: CGFloat = BoldFridgeMath.inset(rank)
        let count: Int = day.items.count
        let slot: CGFloat = (width - 2 * inset) / CGFloat(max(count, 1))
        let zone: CGFloat = BoldFridgeMath.picture(rank, scale: scale) * (1 + BoldFridgeMath.lift)
        return BoldShelf(title: day.title, sub: day.sub, kind: day.kind, rank: rank, zone: zone,
                         depth: BoldFridgeMath.depth(rank, scale: scale), dayWidth: BoldFridgeMath.dayWidth, width: width) {
            HStack(alignment: .top, spacing: 0) {
                ForEach(Array(day.items.enumerated()), id: \.offset) { _, sample in
                    BoldSlot(thing: BoldThing(name: sample.name, art: sample.art), rank: rank, scale: scale, shown: count, width: slot)
                }
            }
            .padding(.horizontal, inset)
        }
    }
}

/// Die ganze Liste hinter „+3“: die bisherige Zeitleiste auf eigener Seite.
struct BoldPantryPage: View {
    @Query(filter: #Predicate<PantryItem> { $0.usedAt == nil && $0.discardedAt == nil }, sort: \PantryItem.useBy)
    private var items: [PantryItem]
    @Environment(\.dismiss) private var dismiss
    @State private var editing: PantryItem?
    let recipes: [SavedRecipe]
    let onMove: (PantryItem, TimelineMove) -> Void
    let onMark: (PantryItem, Bool) -> Void

    init(recipes: [SavedRecipe], onMove: @escaping (PantryItem, TimelineMove) -> Void, onMark: @escaping (PantryItem, Bool) -> Void) {
        self.recipes = recipes
        self.onMove = onMove
        self.onMark = onMark
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                PantryTimeline(items: items, recipes: recipes, onMove: onMove, onUsed: { onMark($0, true) },
                               onWasted: { onMark($0, false) }, onEdit: { editing = $0 })
                TimelineFootnote(text: T("timeline.hint"), info: HomeInfo.text)
            }
            .padding(.horizontal, Kitchen.edge)
            .padding(.top, 8)
            .padding(.bottom, Kitchen.endPadding)
        }
        .background(Kitchen.background.ignoresSafeArea())
        .undoBar()
        .navigationTitle(T("timeline.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .sheet(item: $editing) { item in
            EditPantryItemSheet(item: item, onUsed: { onMark($0, true) }, onWasted: { onMark($0, false) })
        }
        .onChange(of: items.isEmpty) { _, isEmpty in
            if isEmpty { dismiss() }
        }
    }
}

/// Nur für Bildschirmfotos (`-seedDemo YES -shotShelves full`): andere Vorräte auf den Böden, ohne etwas zu speichern.
enum BoldFridgeShot {
    static let key: String = "shotShelves"

    static func items(_ real: [PantryItem], defaults: UserDefaults = .standard, now: Date = .now) -> [PantryItem] {
        guard defaults.bool(forKey: "seedDemo"), let story = defaults.string(forKey: key) else { return real }
        return items(real, story: story, now: now)
    }

    /// `later`: heute nichts fällig. `over`: etwas ist drüber. `full`: volle Böden mit „+3“.
    static func items(_ real: [PantryItem], story: String, now: Date) -> [PantryItem] {
        switch story {
        case "later":
            return real.filter { $0.daysLeft(now: now) > 0 }
        case "over":
            return real + make([("Joghurt", "1 Becher", "dairy", -2)], now: now)
        case "full":
            return real + make(extra, now: now)
        default:
            return real
        }
    }

    private static let extra: [(String, String, String, Int)] = [
        ("Joghurt", "1 Becher", "dairy", -1), ("Champignons", "200 g", "produce", 0), ("Paprika", "2", "produce", 1),
        ("Brokkoli", "1", "produce", 1), ("Hähnchen", "300 g", "meat_fish", 1), ("Milch", "1 Liter", "dairy", 2), ("Brot", "½ Laib", "grains", 2),
        ("Kartoffeln", "1 kg", "produce", 12), ("Karotten", "5", "produce", 10), ("Äpfel", "4", "produce", 14), ("Zwiebeln", "3", "produce", 20)
    ]

    private static func make(_ rows: [(String, String, String, Int)], now: Date) -> [PantryItem] {
        rows.map { row in
            let useBy: Date = TextLanguage.calendar.date(byAdding: .day, value: row.3, to: now) ?? now
            return PantryItem(name: row.0, amount: row.1, category: row.2, useBy: useBy, estValue: 1, addedAt: now)
        }
    }
}

import SwiftUI
import SwiftData
import PhotoCore

// Lauf 20 „Zeitleiste“ (Richtung E, blind gewählt, Entwurf `entwuerfe3/E.md`): Der Vorrat ist eine senkrechte Zeitleiste
// Heute → Morgen → in 2 Tagen → Später, jeder Tag mit Punkt auf einer Linie und einer Karte. Dieselbe Ordnung tragen
// Start (Karten mit Rezept-Streifen), Ergebnis nach dem Foto (Kapseln) und Rezept (Schritte als Minuten-Leiste).
// Bau-Hinweise aus der Wahl (`entwurf-wahl3.md`): 1 LazyVStack mit fester Tagesspalte, bei Accessibility-Größen der Tag
// über der Karte; 2 Schätzung in jeder Tageszeile; 3 Rezept nur bei ≥ 2 Sachen des Tages, Text aus den Daten;
// 4 Tippen öffnet ein Menü (Heute/Morgen/+2 Tage/Später), gleiche Aktionen für VoiceOver, kein Ziehen;
// 5 eigenes „Gerettet“-Zeichen, Monatskalender als LazyVGrid (`ProgressScreen`). Getestet (`testLauf20Zeitleiste…`).

/// Art eines Tages: bestimmt Farbe von Punkt und Tagname und die Fläche des Rezept-Streifens.
enum TimelineKind: Equatable {
    case today, soon, later

    var color: Color {
        switch self {
        case .today: return Kitchen.today
        case .soon: return Kitchen.soon
        case .later: return Kitchen.later
        }
    }

    var ground: Color {
        switch self {
        case .today: return Kitchen.todayGround
        case .soon: return Kitchen.soonGround
        case .later: return Kitchen.neutralFill
        }
    }
}

/// Ein Tag der Zeitleiste mit seinen Sachen (Vorrat auf dem Start, erkannte Zutaten auf der Ergebnis-Seite).
struct TimelineDay<Item>: Identifiable {
    /// „today“, „tomorrow“, „inTwo“, „later“.
    let id: String
    let kind: TimelineKind
    /// „Heute“, „Morgen“, „ca. Do 31.“, „Später“.
    let title: String
    /// Schätz-Hinweis unter dem Tag: „geschätzt“, „ca. Mi 30.“, „in 2 Tagen“, „ca. 11. Jan.“.
    let sub: String
    let items: [Item]

    /// Für VoiceOver: „Morgen, ca. Mi 30.“.
    var spoken: String { title + ", " + sub }
}

enum TimelineDays {
    /// Reihenfolge der Tage; leere Tage erscheinen nicht.
    static let ids: [String] = ["today", "tomorrow", "inTwo", "later"]

    /// Stelle eines Tages: drüber und heute → 0, morgen → 1, in 2 Tagen → 2, danach → 3 (dieselben Grenzen wie
    /// `Pantry.urgency`: heute, bald = 1–2 Tage, Zeit = ab 3).
    static func index(daysLeft: Int) -> Int {
        min(max(daysLeft, 0), 3)
    }

    /// „Mi 30.“ (Wochentag kurz und Tag, in der Sprache des iPhones).
    static func dayLabel(_ date: Date) -> String {
        date.formatted(.dateTime.weekday(.abbreviated).day())
    }

    /// „11. Jan.“.
    static func dateLabel(_ date: Date) -> String {
        date.formatted(.dateTime.day().month(.abbreviated))
    }

    /// „ca. Mi 30.“: ein Datum steht nie ohne Schätz-Hinweis da (Bau-Hinweis 2).
    static func approx(_ text: String) -> String {
        T("timeline.approx", text)
    }

    /// Sachen nach Tagen, in der Reihenfolge Heute, Morgen, in 2 Tagen, Später; je Tag erst der frühere Tag, dann der Name.
    static func days<Item>(_ items: [Item], name: (Item) -> String, daysLeft: (Item) -> Int, now: Date = .now,
                           calendar: Calendar = .current) -> [TimelineDay<Item>] {
        var buckets: [[Item]] = [[], [], [], []]
        for item in items {
            buckets[index(daysLeft: daysLeft(item))].append(item)
        }
        func day(_ offset: Int) -> Date {
            calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: now)) ?? now
        }
        var out: [TimelineDay<Item>] = []
        for slot in 0..<buckets.count {
            let sorted: [Item] = buckets[slot].sorted { a, b in
                let da: Int = daysLeft(a)
                let db: Int = daysLeft(b)
                if da != db { return da < db }
                return name(a).localizedStandardCompare(name(b)) == .orderedAscending
            }
            guard let first = sorted.first else { continue }
            switch slot {
            case 0:
                out.append(TimelineDay(id: ids[0], kind: .today, title: T("timeline.today"), sub: T("timeline.estimated"),
                                       items: sorted))
            case 1:
                out.append(TimelineDay(id: ids[1], kind: .soon, title: T("timeline.tomorrow"), sub: approx(dayLabel(day(1))),
                                       items: sorted))
            case 2:
                out.append(TimelineDay(id: ids[2], kind: .soon, title: approx(dayLabel(day(2))), sub: T("timeline.inDays", 2),
                                       items: sorted))
            default:
                let earliest: Int = daysLeft(first)
                let sameDay: Bool = sorted.allSatisfy { daysLeft($0) == earliest }
                let date: String = dateLabel(day(earliest))
                out.append(TimelineDay(id: ids[3], kind: .later, title: T("timeline.later"),
                                       sub: sameDay ? approx(date) : T("timeline.from", date), items: sorted))
            }
        }
        return out
    }

    /// Vorrat auf dem Start.
    static func pantry(_ items: [PantryItem], now: Date = .now, calendar: Calendar = .current) -> [TimelineDay<PantryItem>] {
        days(items.filter(\.isOpen), name: { $0.name }, daysLeft: { $0.daysLeft(now: now, calendar: calendar) }, now: now,
             calendar: calendar)
    }
}

/// Bau-Hinweis 3: Ein Rezept hängt nur an einem Tag, von dem es mindestens zwei Sachen verbraucht. Je Tag höchstens ein
/// Rezept (das mit den meisten Sachen dieses Tages, bei Gleichstand das frühere in der Liste), jedes Rezept nur einmal.
/// Der Text „verbraucht …“ entsteht aus `used` (Namen aus dem Vorrat), nie von Hand. So hängt das Zucchini-Omelett nie
/// unter „Morgen“ (es nutzt dort nur die Tomaten; Zucchini liegen erst in 2 Tagen, Feta nutzt es gar nicht).
struct TimelineAttachment: Equatable {
    /// Stelle in der Liste der Rezepte.
    let recipe: Int
    /// Sachen dieses Tages, die das Rezept verbraucht (Namen wie im Vorrat).
    let used: [String]
}

enum TimelineRecipes {
    static let minimumUses: Int = 2

    static func attach(days: [[String]], recipes: [(uses: [String], language: String)]) -> [TimelineAttachment?] {
        var taken: Set<Int> = []
        var out: [TimelineAttachment?] = []
        for names in days {
            var best: TimelineAttachment?
            for (index, recipe) in recipes.enumerated() where !taken.contains(index) {
                let used: [String] = names.filter { name in
                    recipe.uses.contains { Pantry.usesItem($0, name, language: recipe.language) }
                }
                if used.count >= minimumUses && used.count > (best?.used.count ?? 0) {
                    best = TimelineAttachment(recipe: index, used: used)
                }
            }
            if let best { taken.insert(best.recipe) }
            out.append(best)
        }
        return out
    }

    /// „15 Min. · verbraucht Reis vom Vortag und Spinat“ (aus den Daten, `RecipeCardLayout.meta`).
    static func meta(minutes: Int, used: [String]) -> String {
        RecipeCardLayout.meta(minutes: minutes, uses: used)
    }
}

/// Bau-Hinweis 4: Tag ändern ohne Ziehen. Tippen auf eine Sache öffnet ein Menü mit diesen vier Zielen; VoiceOver bekommt
/// dieselben Aktionen (`accessibilityAction`).
enum TimelineMove: CaseIterable, Hashable {
    case today, tomorrow, inTwo, later

    /// Tage ab heute. „Später“ = in einer Woche (danach änderbar im Blatt „Bearbeiten“).
    var offset: Int {
        switch self {
        case .today: return 0
        case .tomorrow: return 1
        case .inTwo: return 2
        case .later: return 7
        }
    }

    var title: String {
        switch self {
        case .today: return T("timeline.move.today")
        case .tomorrow: return T("timeline.move.tomorrow")
        case .inTwo: return T("timeline.move.inTwo")
        case .later: return T("timeline.move.later")
        }
    }

    /// Neues Datum „zu verbrauchen bis“ (Uhrzeit wie jetzt, Tag verschoben).
    func useBy(now: Date = .now, calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .day, value: offset, to: now) ?? now
    }
}

/// Maße der Zeitleiste (E.md: Tagesspalte 82, Linie 2 pt, Punkt 12 mit 2,5 pt Rand, Abstand zwischen Tagen 12).
enum TimelineLayout {
    /// Feste linke Spalte für Tagname und Datum (Bau-Hinweis 1: rund 88 pt mit dem Punkt).
    static let dayColumn: CGFloat = 82
    /// Spur für Linie und Punkt zwischen Spalte und Karte.
    static let lane: CGFloat = 22
    static let lineWidth: CGFloat = 2
    static let dot: CGFloat = 12
    static let dotBorder: CGFloat = 2.5
    /// Abstand von der Oberkante bis zum Punkt (Mitte des Punkts auf Höhe der ersten Zeile des Tagnamens).
    static let dotTop: CGFloat = 2
    static let dayGap: CGFloat = 12
    static let picture: CGFloat = 36
    static let pictureArt: CGFloat = 28
    static let pictureRadius: CGFloat = 11
    static let rowMinHeight: CGFloat = 52
    static let cardRadius: CGFloat = Kitchen.cardRadius
    /// Einrückung der Trennlinie in der Karte (Innenrand + Bildfeld + Abstand).
    static var separatorInset: CGFloat { 14 + picture + 14 }

    /// Bau-Hinweis 1: ab den Accessibility-Größen steht der Tag über der Karte (statt in der festen Spalte daneben).
    static func stacksDayAboveCard(_ size: DynamicTypeSize) -> Bool { size.isAccessibilitySize }
}

/// Eine Zeile der Zeitleiste: links der Tag, dazwischen Linie und Punkt (als `overlay`), rechts der Inhalt.
struct TimelineRow<Label: View, Content: View>: View {
    let kind: TimelineKind
    let isFirst: Bool
    let isLast: Bool
    let label: Label
    let content: Content
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(kind: TimelineKind, isFirst: Bool, isLast: Bool, @ViewBuilder label: () -> Label, @ViewBuilder content: () -> Content) {
        self.kind = kind
        self.isFirst = isFirst
        self.isLast = isLast
        self.label = label()
        self.content = content()
    }

    var body: some View {
        if TimelineLayout.stacksDayAboveCard(dynamicTypeSize) {
            VStack(alignment: .leading, spacing: 8) {
                label
                content
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, isLast ? 0 : TimelineLayout.dayGap)
        } else {
            HStack(alignment: .top, spacing: 0) {
                label
                    .frame(width: TimelineLayout.dayColumn, alignment: .topLeading)
                Color.clear
                    .frame(width: TimelineLayout.lane, height: 1)
                content
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.bottom, isLast ? 0 : TimelineLayout.dayGap)
            .overlay(alignment: .topLeading) {
                TimelineLane(kind: kind, isFirst: isFirst, isLast: isLast)
                    .frame(width: TimelineLayout.lane)
                    .frame(maxHeight: .infinity, alignment: .top)
                    .padding(.leading, TimelineLayout.dayColumn)
            }
        }
    }
}

/// Linie und Punkt eines Tages. Die Linie läuft durch den Abstand bis zum nächsten Tag weiter; über dem ersten und
/// unter dem letzten Punkt bleibt sie weg.
struct TimelineLane: View {
    let kind: TimelineKind
    let isFirst: Bool
    let isLast: Bool

    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(isFirst ? Color.clear : Kitchen.timeline)
                .frame(width: TimelineLayout.lineWidth, height: TimelineLayout.dotTop)
            Circle()
                .fill(kind.color)
                .frame(width: TimelineLayout.dot, height: TimelineLayout.dot)
                .padding(TimelineLayout.dotBorder)
                .background(Kitchen.background, in: Circle())
            Rectangle()
                .fill(isLast ? Color.clear : Kitchen.timeline)
                .frame(width: TimelineLayout.lineWidth)
                .frame(maxHeight: .infinity)
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .accessibilityHidden(true)
    }
}

/// Tagname (15 fett gerundet, Farbe des Tages) und Schätz-Hinweis (12,5 mittel, Text 3). Gestapelt (große Schrift) in
/// einer Zeile mit Punkt.
struct TimelineDayLabel: View {
    let title: String
    let sub: String
    let kind: TimelineKind
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Group {
            if TimelineLayout.stacksDayAboveCard(dynamicTypeSize) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Circle().fill(kind.color).frame(width: 10, height: 10)
                    Text(title)
                        .font(Kitchen.dayName)
                        .foregroundStyle(kind.color)
                    Text(sub)
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(Kitchen.tertiary)
                }
                .fixedSize(horizontal: false, vertical: true)
            } else {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(Kitchen.dayName)
                        .foregroundStyle(kind.color)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(sub)
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(Kitchen.tertiary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.85)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title + ", " + sub)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Unterzeile einer Sache auf dem Start: drüber rot, später „noch ca. 13 Tage“, sonst die Menge („1 Schale“).
enum TimelineNote {
    static func item(_ item: PantryItem, kind: TimelineKind, now: Date = .now,
                     calendar: Calendar = .current) -> (text: String, isAlert: Bool)? {
        let days: Int = item.daysLeft(now: now, calendar: calendar)
        if days < 0 { return (text: T("days.over"), isAlert: true) }
        if kind == .later { return (text: FridgeNote.days(days), isAlert: false) }
        if item.amount.isEmpty { return nil }
        return (text: item.amount, isAlert: false)
    }
}

/// Bildfeld 36 pt (Radius 11) mit der Zeichnung des Lebensmittels.
struct TimelinePicture: View {
    let name: String
    var category: String = "other"

    var body: some View {
        FoodPicture(name: name, category: category, size: TimelineLayout.pictureArt)
            .frame(width: TimelineLayout.picture, height: TimelineLayout.picture)
            .background(Kitchen.pictureGround,
                        in: RoundedRectangle(cornerRadius: TimelineLayout.pictureRadius, style: .continuous))
    }
}

/// Rezept-Streifen unten in der Tageskarte: Buch, Titel fett, „15 Min. · verbraucht …“, Pfeil; Fläche des Tages.
struct TimelineRecipeStripe: View {
    let title: String
    let meta: String
    let kind: TimelineKind

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "book")
                .font(.body.weight(.medium))
                .foregroundStyle(kind.color)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Kitchen.ink)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                Text(meta)
                    .font(.subheadline)
                    .foregroundStyle(Kitchen.ink)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(kind.color)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(kind.ground)
        .accessibilityElement(children: .combine)
    }
}

/// Der Vorrat auf dem Start als Zeitleiste. Je Tag eine Karte (gleiches Format für alle Tage), darunter das Rezept, das
/// mindestens zwei Sachen dieses Tages verbraucht.
struct PantryTimeline: View {
    let items: [PantryItem]
    /// Offene, zu Ernährung und Allergien passende Rezepte (meiste Rettung zuerst).
    let recipes: [SavedRecipe]
    var onMove: (PantryItem, TimelineMove) -> Void = { _, _ in }
    var onUsed: (PantryItem) -> Void = { _ in }
    var onWasted: (PantryItem) -> Void = { _ in }
    var onEdit: (PantryItem) -> Void = { _ in }

    var body: some View {
        let days: [TimelineDay<PantryItem>] = TimelineDays.pantry(items)
        let attached: [TimelineAttachment?] = TimelineRecipes.attach(
            days: days.map { $0.items.map(\.name) },
            recipes: recipes.map { (uses: $0.idea?.uses ?? [], language: $0.recipeLanguage) })
        LazyVStack(alignment: .leading, spacing: 0) {
            ForEach(Array(days.enumerated()), id: \.element.id) { index, day in
                TimelineRow(kind: day.kind, isFirst: index == 0, isLast: index == days.count - 1) {
                    TimelineDayLabel(title: day.title, sub: day.sub, kind: day.kind)
                } content: {
                    card(day, attachment: index < attached.count ? attached[index] : nil)
                }
            }
        }
    }

    private func card(_ day: TimelineDay<PantryItem>, attachment: TimelineAttachment?) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(day.items.enumerated()), id: \.element.id) { index, item in
                if index > 0 {
                    Rectangle()
                        .fill(Kitchen.line)
                        .frame(height: 1)
                        .padding(.leading, TimelineLayout.separatorInset)
                }
                itemMenu(item, kind: day.kind)
            }
            if let attachment, attachment.recipe < recipes.count {
                let recipe: SavedRecipe = recipes[attachment.recipe]
                NavigationLink {
                    RecipeDetailView(saved: recipe)
                } label: {
                    TimelineRecipeStripe(title: recipe.title,
                                         meta: TimelineRecipes.meta(minutes: recipe.idea?.minutes ?? 0, used: attachment.used),
                                         kind: day.kind)
                }
                .buttonStyle(.plain)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: TimelineLayout.cardRadius, style: .continuous))
        .kitchenCard(radius: TimelineLayout.cardRadius)
    }

    private func itemMenu(_ item: PantryItem, kind: TimelineKind) -> some View {
        Menu {
            Section(T("timeline.move.title")) {
                ForEach(TimelineMove.allCases, id: \.self) { move in
                    Button(move.title) { onMove(item, move) }
                }
            }
            Button { onUsed(item) } label: { SwiftUI.Label(T("pantry.used"), systemImage: "checkmark") }
            Button { onEdit(item) } label: { SwiftUI.Label(T("pantry.edit"), systemImage: "pencil") }
            Button(role: .destructive) { onWasted(item) } label: { SwiftUI.Label(T("pantry.wasted"), systemImage: "trash") }
        } label: {
            itemRow(item, kind: kind)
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

    private func itemRow(_ item: PantryItem, kind: TimelineKind) -> some View {
        HStack(spacing: 14) {
            TimelinePicture(name: item.name, category: item.category)
            VStack(alignment: .leading, spacing: 1) {
                Text(item.name)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(Kitchen.ink)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                if let note = TimelineNote.item(item, kind: kind) {
                    Text(note.text)
                        .font(note.isAlert ? Font.footnote.weight(.semibold) : Font.footnote.weight(.medium))
                        .foregroundStyle(note.isAlert ? Kitchen.today : Kitchen.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: TimelineLayout.rowMinHeight, alignment: .leading)
        .contentShape(Rectangle())
    }
}

/// Lauf 20: Ergebnis nach dem Foto (E-2): die erkannten Zutaten sofort auf der Zeitleiste, je Tag als Kapseln (Bildfeld
/// und Name). Tippen öffnet dasselbe Menü wie auf dem Start (Tag ändern) und „Nicht da“; VoiceOver hat dieselben Aktionen.
struct IngredientTimeline: View {
    let ingredients: [Ingredient]
    var onMove: (Ingredient, TimelineMove) -> Void = { _, _ in }
    var onRemove: (Ingredient) -> Void = { _ in }

    var body: some View {
        let days: [TimelineDay<Ingredient>] = TimelineDays.days(ingredients, name: { $0.name }, daysLeft: { $0.useWithinDays })
        LazyVStack(alignment: .leading, spacing: 0) {
            ForEach(Array(days.enumerated()), id: \.element.id) { index, day in
                TimelineRow(kind: day.kind, isFirst: index == 0, isLast: index == days.count - 1) {
                    TimelineDayLabel(title: day.title, sub: day.sub, kind: day.kind)
                } content: {
                    FlowLayout(spacing: 8) {
                        ForEach(day.items, id: \.self) { item in
                            chip(item)
                        }
                    }
                }
            }
        }
    }

    private func chip(_ item: Ingredient) -> some View {
        Menu {
            Section(T("timeline.move.title")) {
                ForEach(TimelineMove.allCases, id: \.self) { move in
                    Button(move.title) { onMove(item, move) }
                }
            }
            Button(role: .destructive) { onRemove(item) } label: {
                SwiftUI.Label(T("timeline.result.notThere"), systemImage: "minus.circle")
            }
        } label: {
            HStack(spacing: 10) {
                TimelinePicture(name: item.name, category: item.category)
                Text(item.name)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Kitchen.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding(.leading, 6)
            .padding(.trailing, 14)
            .padding(.vertical, 6)
            .frame(minHeight: 48)
            .kitchenCard(radius: TimelineLayout.cardRadius)
            .contentShape(RoundedRectangle(cornerRadius: TimelineLayout.cardRadius, style: .continuous))
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(item.name)
        .accessibilityHint(T("timeline.item.hint"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(named: TimelineMove.today.title) { onMove(item, .today) }
        .accessibilityAction(named: TimelineMove.tomorrow.title) { onMove(item, .tomorrow) }
        .accessibilityAction(named: TimelineMove.inTwo.title) { onMove(item, .inTwo) }
        .accessibilityAction(named: TimelineMove.later.title) { onMove(item, .later) }
        .accessibilityAction(named: T("timeline.result.notThere")) { onRemove(item) }
    }
}

/// Lauf 20: Hinweis unter der Zeitleiste „Tage geschätzt · antippen zum Ändern“ mit ⓘ (Text `HomeInfo`), eingerückt bis
/// zur Kartenkante (gestapelt ohne Einrückung).
struct TimelineFootnote: View {
    let text: String
    var info: String?
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        HStack(alignment: .center, spacing: 2) {
            if let info {
                InfoButton(text: info)
            }
            Text(text)
                .font(.footnote.weight(.medium))
                .foregroundStyle(Kitchen.tertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.leading, TimelineLayout.stacksDayAboveCard(dynamicTypeSize) ? 0
                 : TimelineLayout.dayColumn + TimelineLayout.lane - 8)
    }
}

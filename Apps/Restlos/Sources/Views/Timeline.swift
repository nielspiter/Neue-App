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
// Lauf 21 (Feinschliff, vereinfachen statt hinzufügen): ein Schema überall (Heute · Morgen · In 2 Tagen · Später,
// `TimelineDays.groupTitles`), Tagname immer relativ, darunter „ca. 30.12.“; eine Zeile für alle Lebensmittel-Listen
// (`TimelineItemRow`: Start, Ergebnis, Beispiel, Einkauf); keine schrumpfenden Namen. Getestet (`testLauf21Design…`).

/// Art eines Tages: bestimmt Farbe von Punkt und Tagname und die Fläche des Rezept-Streifens.
/// Lauf 22 (AD8): „Morgen“ (`soon`) und „In 2 Tagen“ (`inTwo`) sind zwei Stufen mit eigener Farbe (vorher beide `soon`).
enum TimelineKind: Equatable {
    case today, soon, inTwo, later

    var color: Color {
        switch self {
        case .today: return Kitchen.today
        case .soon: return Kitchen.soon
        case .inTwo: return Kitchen.inTwo
        case .later: return Kitchen.later
        }
    }

    var ground: Color {
        switch self {
        case .today: return Kitchen.todayGround
        case .soon: return Kitchen.soonGround
        case .inTwo: return Kitchen.inTwoGround
        case .later: return Kitchen.neutralFill
        }
    }
}

/// Ein Tag der Zeitleiste mit seinen Sachen (Vorrat auf dem Start, erkannte Zutaten auf der Ergebnis-Seite).
struct TimelineDay<Item>: Identifiable {
    /// „today“, „tomorrow“, „inTwo“, „later“.
    let id: String
    let kind: TimelineKind
    /// Lauf 21 (AC2): immer relativ: „Heute“, „Morgen“, „In 2 Tagen“, „Später“.
    let title: String
    /// Schätz-Hinweis unter dem Tag: „ca. 29.12.“, „ca. 30.12.“, „ca. 31.12.“, „ca. 11.1.“ (Lauf 21: Datum ohne Wochentag,
    /// „ca. Mi. 30.“ las sich, als sei der Wochentag unsicher). Lauf 23 (AF2): auch unter „Heute“ das Datum mit „ca.“
    /// (vorher „geschätzt“): eine Form für alle Gruppen. Lauf 24 (AI2): unter „Heute“ wieder nur „geschätzt“.
    /// Lauf 25 (AJ10): wieder „ca. <Datum>“ in allen Stufen (eine Form je Spalte).
    let sub: String
    let items: [Item]
    /// Lauf 23 (AF2): Tage je Sache nur, wenn die Gruppe kein gemeinsames Datum hat („Später“ mit „ab ca. 11.1.“). Sonst
    /// stünde die Zeit doppelt da („ca. 11.1.“ am Tag und „noch ca. 13 Tage“ bei den Eiern).
    var showsItemDays: Bool = false

    /// Für VoiceOver: „Morgen, ca. 30.12.“.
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

    /// Lauf 21 (AC2): „30.12.“ (Tag und Monat als Zahl, in der Schreibweise des iPhones, ohne Wochentag). Vorher
    /// „Mi 30.“ unter „Morgen“ und „11. Jan.“ unter „Später“: zwei Schreibweisen.
    static func dateLabel(_ date: Date) -> String {
        date.formatted(.appDateTime.day().month(.defaultDigits).locale(TextLanguage.dates))
    }

    /// Lauf 25 (AJ10): alle Stufen der Zeitleiste tragen dieselbe Unterzeile „ca. <Datum>“ (auch „Heute“). Getestet.
    static let sameSubForAllDays: Bool = true

    /// „ca. 30.12.“: ein Datum steht nie ohne Schätz-Hinweis da (Bau-Hinweis 2).
    static func approx(_ text: String) -> String {
        T("timeline.approx", text)
    }

    /// Lauf 21 (AC1): die vier Gruppen in einer Reihenfolge, für alle Bildschirme (Plan-Text, Start, Ergebnis, Beispiel,
    /// Einkauf, Rezept). Dieselben Wörter wie die Tagnamen der Zeitleiste.
    static var groupTitles: [String] {
        [T("timeline.today"), T("timeline.tomorrow"), T("timeline.inTwo"), T("timeline.later")]
    }

    /// Lauf 21 (AC1, AC13, AC14): Gruppe einer Sache in Listen außerhalb der Zeitleiste (Einkauf, Rezept) mit der
    /// Schätzung wie in der Zeitleiste: „Heute · geschätzt“, „Morgen · geschätzt“, „In 2 Tagen · geschätzt“,
    /// „Später · noch ca. 13 Tage“; Abgelaufenes rot „drüber“. Farbe wie der Tag der Zeitleiste.
    /// `withDays: false` (enge Kacheln der Rezeptseite): auch später nur „Später · geschätzt“.
    static func groupNote(daysLeft: Int, withDays: Bool = true) -> (text: String, kind: TimelineKind) {
        if daysLeft < 0 { return (text: T("days.over"), kind: .today) }
        let titles: [String] = groupTitles
        let slot: Int = index(daysLeft: daysLeft)
        switch slot {
        case 0: return (text: titles[0] + " · " + T("timeline.estimated"), kind: .today)
        // Lauf 22 (AD8): Morgen und In 2 Tagen mit eigener Stufe.
        case 1: return (text: titles[1] + " · " + T("timeline.estimated"), kind: .soon)
        case 2: return (text: titles[2] + " · " + T("timeline.estimated"), kind: .inTwo)
        default:
            let tail: String = withDays ? FridgeNote.days(daysLeft) : T("timeline.estimated")
            return (text: titles[3] + " · " + tail, kind: .later)
        }
    }

    /// Sachen nach Tagen, in der Reihenfolge Heute, Morgen, in 2 Tagen, Später; je Tag erst der frühere Tag, dann der Name.
    static func days<Item>(_ items: [Item], name: (Item) -> String, daysLeft: (Item) -> Int, now: Date = .now,
                           calendar: Calendar = TextLanguage.calendar) -> [TimelineDay<Item>] {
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
            // Lauf 21 (AC2): oben immer der relative Name, darunter klein das Datum mit „ca.“ (vorher stand bei „in 2
            // Tagen“ das Datum oben und der Name unten).
            let titles: [String] = groupTitles
            switch slot {
            case 0:
                // Lauf 23 (AF2): „ca. 29.12.“ wie die anderen Tage (vorher „geschätzt“).
                // Lauf 24 (AI2): wieder nur „geschätzt“. „Heute · ca. 29.12.“ widersprach sich (heute ist sicher, nur der
                // Tag des Verbrauchens geschätzt); das Datum mit „ca.“ steht ab „Morgen“.
                // Lauf 25 (AJ10): bewusst wieder „ca. 29.12.“, eine Form in der ganzen Spalte (`sameSubForAllDays`).
                // Zwei Muster nebeneinander („geschätzt“ unter Heute, „ca. 30.12.“ darunter) las der Prüfer als
                // Uneinheitlichkeit; die Zeile unter dem Tag ist in jeder Stufe das geschätzte Verbrauchsdatum, das
                // „ca.“ gehört zum Datum, nicht zum Wort „Heute“. Sie knüpft an die Datumszeile oben an
                // („Dienstag, 29. Dezember“) und hält Bau-Hinweis 2 (jede Tageszeile mit Schätzung) in jeder Stufe gleich.
                out.append(TimelineDay(id: ids[0], kind: .today, title: titles[0], sub: approx(dateLabel(day(0))),
                                       items: sorted))
            case 1:
                out.append(TimelineDay(id: ids[1], kind: .soon, title: titles[1], sub: approx(dateLabel(day(1))),
                                       items: sorted))
            case 2:
                out.append(TimelineDay(id: ids[2], kind: .inTwo, title: titles[2], sub: approx(dateLabel(day(2))),
                                       items: sorted))
            default:
                let earliest: Int = daysLeft(first)
                let sameDay: Bool = sorted.allSatisfy { daysLeft($0) == earliest }
                let date: String = dateLabel(day(earliest))
                out.append(TimelineDay(id: ids[3], kind: .later, title: titles[3],
                                       sub: sameDay ? approx(date) : T("timeline.from", date), items: sorted,
                                       showsItemDays: !sameDay))
            }
        }
        return out
    }

    /// Vorrat auf dem Start.
    static func pantry(_ items: [PantryItem], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [TimelineDay<PantryItem>] {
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

    /// Lauf 21 (AC3): „15 Min. · Rettet 2“ (Zahl aus den Daten, Wort wie die Kapsel der Rezeptliste). Vorher
    /// „15 Min. · verbraucht Reis vom Vortag und…“: abgeschnitten und doppelt zu den Zeilen direkt darüber.
    /// Lauf 22 (AD1): die Zahl ist `Pantry.rescueCount` des Rezepts (wie Rezeptliste und Rezeptseite), nicht mehr nur die
    /// Sachen dieses Tages („Rettet 2“ auf dem Start, „Rettet 3“ in der Liste für dieselbe Reispfanne).
    /// Lauf 23 (AF1): nur noch „15 Min.“. „Rettet 3“ unter dem Heute-Block mit zwei Sachen las sich wie ein Rechenfehler
    /// (die dritte, Feta, liegt unter „Morgen“). Die Zahl steht jetzt nur dort, wo alle Zutaten zu sehen sind: Rezeptkarte
    /// und Rezeptseite. Welche Sachen der Streifen verbraucht, zeigt die Karte direkt darüber.
    static func meta(minutes: Int) -> String {
        T("recipe.minutes", minutes)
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
    func useBy(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Date {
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
    /// Lauf 21 (AC10): 14 statt 12. Nachgemessen im Bild „9-ergebnis“ (Lauf 20, 414 × 900 px für 414 × 896 pt, also
    /// ≈ 1 px je pt): Dock-Linie bei y = 783, erster Tag ab 479. Mit gleichen Zeilen wie auf dem Start (≈ 54 pt je
    /// Sache) endet „In 2 Tagen“ bei 777 (über der Linie), „Später“ beginnt bei 791 (ganz darunter). `ResultFold`.
    static let dayGap: CGFloat = 14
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
                // Lauf 21 (AC5): ohne Verkleinern; lange Wörter brechen in die zweite Zeile.
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(Kitchen.dayName)
                        .foregroundStyle(kind.color)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(sub)
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(Kitchen.tertiary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title + ", " + sub)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Unterzeile einer Sache auf dem Start: drüber rot, sonst die Menge („1 Schale“); später dazu die Tage.
/// Lauf 21 (AC4, AC12): dieselbe Unterzeile für die erkannten Zutaten auf der Ergebnis-Seite; später mit Menge
/// („4 Stück · noch ca. 13 Tage“, vorher fehlte bei den Eiern die Menge).
/// Lauf 23 (AF2): Tage nur mit `withDays` (Gruppe ohne gemeinsames Datum, `TimelineDay.showsItemDays`); sonst steht das
/// Datum schon unter dem Tag („ca. 11.1.“) und die Zeile nennt nur die Menge („4 Stück“).
enum TimelineNote {
    static func item(_ item: PantryItem, kind: TimelineKind, withDays: Bool = false, now: Date = .now,
                     calendar: Calendar = TextLanguage.calendar) -> (text: String, isAlert: Bool)? {
        note(daysLeft: item.daysLeft(now: now, calendar: calendar), amount: item.amount, kind: kind, withDays: withDays)
    }

    static func note(daysLeft: Int, amount: String, kind: TimelineKind, withDays: Bool = false) -> (text: String, isAlert: Bool)? {
        if daysLeft < 0 { return (text: T("days.over"), isAlert: true) }
        let shown: String = AmountText.display(amount)
        if kind == .later && withDays {
            let days: String = FridgeNote.days(daysLeft)
            return (text: shown.isEmpty ? days : shown + " · " + days, isAlert: false)
        }
        if shown.isEmpty { return nil }
        return (text: shown, isAlert: false)
    }
}

/// Lauf 21 (AC4): Menge so, wie man sie liest: eine bloße Zahl mit Einheit („4“ → „4 Stück“), Bruch als Zeichen
/// („1/2 Packung“ → „½ Packung“). Sonst unverändert (Freitext der KI oder des Nutzers). Getestet.
enum AmountText {
    static let fractions: [(String, String)] = [("1/2", "½"), ("1/4", "¼"), ("3/4", "¾")]

    static func display(_ amount: String) -> String {
        let trimmed: String = amount.trimmingCharacters(in: .whitespaces)
        if !trimmed.isEmpty, trimmed.allSatisfy({ $0.isASCII && $0.isNumber }), let count = Int(trimmed) {
            return T("amount.pieces", count)
        }
        for (plain, sign) in fractions where trimmed.hasPrefix(plain + " ") || trimmed == plain {
            return sign + String(trimmed.dropFirst(plain.count))
        }
        return trimmed
    }
}

/// Lauf 21 (AC1, AC6, AC12): eine Zeile für alle Lebensmittel-Listen (Start, Ergebnis, Beispiel, Einkauf): Bildfeld 36,
/// Name 16 halbfett (bis zwei Zeilen, nie kleiner), darunter die Unterzeile (Menge, Tage oder „drüber“ in Rot).
struct TimelineItemRow<Picture: View>: View {
    let name: String
    let note: String?
    let isAlert: Bool
    let picture: Picture

    init(name: String, note: String?, isAlert: Bool = false, @ViewBuilder picture: () -> Picture) {
        self.name = name
        self.note = note
        self.isAlert = isAlert
        self.picture = picture()
    }

    var body: some View {
        HStack(spacing: 14) {
            picture
            VStack(alignment: .leading, spacing: 1) {
                Text(name)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(Kitchen.ink)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                if let note, !note.isEmpty {
                    Text(note)
                        .font(isAlert ? Font.footnote.weight(.semibold) : Font.footnote.weight(.medium))
                        .foregroundStyle(isAlert ? Kitchen.today : Kitchen.secondary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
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

extension TimelineItemRow where Picture == TimelinePicture {
    init(name: String, category: String, note: String?, isAlert: Bool = false) {
        self.init(name: name, note: note, isAlert: isAlert) {
            TimelinePicture(name: name, category: category)
        }
    }
}

/// Lauf 21 (AC6): weiße Karte der Zeitleiste (Radius 18, Schatten wie die Start-Karten), Inhalt untereinander.
struct TimelineCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) { content }
            .clipShape(RoundedRectangle(cornerRadius: TimelineLayout.cardRadius, style: .continuous))
            .kitchenCard(radius: TimelineLayout.cardRadius)
    }
}

/// Trennlinie zwischen zwei Zeilen einer Karte, eingerückt bis zum Namen.
struct TimelineSeparator: View {
    var body: some View {
        Rectangle()
            .fill(Kitchen.line)
            .frame(height: 1)
            .padding(.leading, TimelineLayout.separatorInset)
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
        TimelineCard {
            ForEach(Array(day.items.enumerated()), id: \.element.id) { index, item in
                if index > 0 { TimelineSeparator() }
                itemMenu(item, kind: day.kind, withDays: day.showsItemDays)
            }
            if let attachment, attachment.recipe < recipes.count {
                let recipe: SavedRecipe = recipes[attachment.recipe]
                NavigationLink {
                    RecipeDetailView(saved: recipe)
                } label: {
                    // Lauf 23 (AF1): ohne „Rettet n“ (Zahl nur auf Rezeptkarte und Rezeptseite).
                    TimelineRecipeStripe(title: recipe.title,
                                         meta: TimelineRecipes.meta(minutes: recipe.idea?.minutes ?? 0),
                                         kind: day.kind)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func itemMenu(_ item: PantryItem, kind: TimelineKind, withDays: Bool) -> some View {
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
            itemRow(item, kind: kind, withDays: withDays)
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

    private func itemRow(_ item: PantryItem, kind: TimelineKind, withDays: Bool) -> some View {
        let note: (text: String, isAlert: Bool)? = TimelineNote.item(item, kind: kind, withDays: withDays)
        return TimelineItemRow(name: item.name, category: item.category, note: note?.text, isAlert: note?.isAlert ?? false)
    }
}

/// Lauf 20: Ergebnis nach dem Foto (E-2): die erkannten Zutaten sofort auf der Zeitleiste. Tippen öffnet dasselbe Menü
/// wie auf dem Start (Tag ändern) und „Nicht da“; VoiceOver hat dieselben Aktionen.
/// Lauf 21 (AC12): je Tag dieselbe Karte mit denselben Zeilen wie auf dem Start (mit Menge), statt unterschiedlich
/// breiter Kapseln ohne Menge. Eine Sicherheitsstufe steht nur, wo die KI eine meldet („unsicher“); sonst genügt die
/// Zeile „KI-Schätzung · bitte prüfen“ oben.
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
                    TimelineCard {
                        ForEach(Array(day.items.enumerated()), id: \.element) { position, item in
                            if position > 0 { TimelineSeparator() }
                            chip(item, kind: day.kind, withDays: day.showsItemDays)
                        }
                    }
                }
            }
        }
    }

    /// Unterzeile wie auf dem Start; „unsicher“ nur, wenn die KI es meldet (`Ingredient.isUnsure`).
    static func note(_ item: Ingredient, kind: TimelineKind, withDays: Bool = false) -> (text: String, isAlert: Bool)? {
        let base: (text: String, isAlert: Bool)? = TimelineNote.note(daysLeft: item.useWithinDays, amount: item.amount, kind: kind,
                                                                     withDays: withDays)
        guard item.isUnsure else { return base }
        guard let base else { return (text: T("result.unsure"), isAlert: false) }
        return (text: base.text + " · " + T("result.unsure"), isAlert: base.isAlert)
    }

    private func chip(_ item: Ingredient, kind: TimelineKind, withDays: Bool) -> some View {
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
            let note: (text: String, isAlert: Bool)? = Self.note(item, kind: kind, withDays: withDays)
            TimelineItemRow(name: item.name, category: item.category, note: note?.text, isAlert: note?.isAlert ?? false)
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([item.name, Self.note(item, kind: kind, withDays: withDays)?.text ?? ""].filter { !$0.isEmpty }.joined(separator: ", "))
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

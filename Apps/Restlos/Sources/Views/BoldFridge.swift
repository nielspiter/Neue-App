import SwiftUI
import SwiftData
import UIKit
import PhotoCore

// Neue Gestaltung von „Start“ (`LookVariant.bold`): Was als Nächstes weg muss, ist die Seite: ein einziges großes Bild, die Überschrift
// sagt es als Satz. Das Spätere ist eine Zeile darunter („Morgen: Cherrytomaten und Feta“), Abgelaufenes steht getrennt darüber.
// Gleiche Daten und gleiches Menü wie die Zeitleiste; die ganze Liste steht hinter „Alle 6“, „+3“ und im Menü jeder Sache.

/// Maße der Böden (Entwurf 420 × 912) und was auf einen Boden passt.
enum BoldFridgeMath {
    /// So viel schmaler ist die Hinterkante auf jeder Seite.
    static let taper: CGFloat = 16
    /// Der Fuß der Bilder steht so weit hinter der Vorderkante (Anteil der Bildhöhe).
    static let lift: CGFloat = 0.13
    /// Tiefe des Bodens als Anteil der Höhe bis zur Vorderkante.
    static let depthShare: CGFloat = 0.69
    /// Heller Rand (3) und Linie (1,5) unter der Vorderkante.
    static let edge: CGFloat = 4.5
    /// Höchstens so viele Plätze für das, was als Nächstes weg muss; der letzte wird bei mehr zu „+3“.
    static let stageMost: Int = 6
    /// Innenrand und Ecken der Fläche hinter dem großen Bild.
    static let stageInset: CGFloat = 16
    static let stageRadius: CGFloat = 28
    /// Zwei Sachen ohne Namen darunter rücken um diesen Anteil ineinander und sind so ein Bild statt zwei.
    static let overlapShare: CGFloat = 0.1

    /// iPhone SE. Höhe 0 = noch nicht vermessen.
    static func isShort(_ height: CGFloat) -> Bool { height > 0 && height < 620 }

    /// Höhe der großen Reihe: wächst mit dem freien Platz zwischen diesen beiden Werten.
    static func stageHeight(viewport: CGFloat, rows: Int) -> (low: CGFloat, high: CGFloat) {
        let height: CGFloat = viewport > 0 ? viewport : 700
        let share: CGFloat = rows > 1 ? 0.62 : 1
        let low: CGFloat = min(max(height * 0.14, 80), 120) * share
        let high: CGFloat = min(max(height * 0.41, 170), 320) * share
        return (low, high)
    }

    static func smallPicture(isShort: Bool) -> CGFloat { isShort ? 42 : 52 }

    /// Höhe einer Reihe für Bilder dieser Höhe.
    static func rowHeight(picture: CGFloat) -> CGFloat { picture * (1 + lift) + edge }

    /// Wie viele Sachen je Reihe groß stehen und wie viele hinter „+3“ warten.
    static func stage(count: Int, perRow: Int) -> (rows: [Int], hidden: Int) {
        guard count > 0 else { return ([], 0) }
        let shown: Int = count > stageMost ? stageMost - 1 : count
        let cells: Int = min(count, stageMost)
        if cells == 4 { return ([2, 2], 0) }
        var rows: [Int] = []
        var left: Int = cells
        while left > 0 {
            rows.append(min(left, max(perRow, 1)))
            left -= max(perRow, 1)
        }
        // „+3“ nimmt den letzten Platz der letzten Reihe.
        if count > shown { rows[rows.count - 1] -= 1 }
        return (rows, count - shown)
    }

    /// Breite des Bildbereichs in der Fläche.
    static func stageWidth(page: CGFloat) -> CGFloat { max(page - 2 * Kitchen.edge - 2 * stageInset, 1) }

    /// Breite eines Platzes; zusammengerückt sind die Plätze breiter.
    static func slot(width: CGFloat, count: Int, overlap: CGFloat) -> CGFloat {
        let slots: CGFloat = CGFloat(max(count, 1))
        return (width + overlap * (slots - 1)) / slots
    }
}

/// Was die Seite zeigt: was als Nächstes weg muss, was abgelaufen ist und was noch Zeit hat (getestet).
struct BoldStory {
    /// Groß auf dem Boden: heute, sonst der nächste Tag. Ist nur Abgelaufenes dringend, steht das hier.
    var lead: [PantryItem] = []
    var kind: TimelineKind = .today
    var leadIsExpired: Bool = false
    /// Abgelaufenes neben etwas Fälligem: eigene Karte, nie auf dem Boden von „Heute“.
    var expired: [PantryItem] = []
    /// Alles Spätere, das Frühere zuerst.
    var rest: [(item: PantryItem, kind: TimelineKind, day: String)] = []

    var fresh: [PantryItem] { (leadIsExpired ? [] : lead) + rest.map { $0.item } }
    var allExpired: [PantryItem] { leadIsExpired ? lead : expired }

    /// Der nächste Tag nach dem großen Bild mit allem, was dann dran ist.
    var next: (kind: TimelineKind, day: String, items: [PantryItem])? {
        guard let first = rest.first else { return nil }
        return (kind: first.kind, day: first.day, items: rest.filter { $0.day == first.day }.map { $0.item })
    }

    /// „Alle 6“: alles, was auf der ganzen Liste steht.
    var total: Int { lead.count + expired.count + rest.count }

    static func make(_ items: [PantryItem], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> BoldStory {
        let open: [PantryItem] = items.filter(\.isOpen)
        let over: [PantryItem] = open.filter { $0.daysLeft(now: now, calendar: calendar) < 0 }
        let good: [PantryItem] = open.filter { $0.daysLeft(now: now, calendar: calendar) >= 0 }
        let days: [TimelineDay<PantryItem>] = TimelineDays.pantry(good, now: now, calendar: calendar)
        var story = BoldStory()
        story.expired = TimelineDays.pantry(over, now: now, calendar: calendar).first?.items ?? []
        var later: [TimelineDay<PantryItem>] = days
        let nothingSoon: Bool = days.first.map { $0.kind == .later } ?? true
        if nothingSoon && !story.expired.isEmpty {
            story.lead = story.expired
            story.expired = []
            story.leadIsExpired = true
        } else if let first = days.first {
            later.removeFirst()
            story.kind = first.kind
            let earliest: Int = first.items.first?.daysLeft(now: now, calendar: calendar) ?? 0
            story.lead = first.items.filter { $0.daysLeft(now: now, calendar: calendar) == earliest }
            let after: [PantryItem] = first.items.filter { $0.daysLeft(now: now, calendar: calendar) != earliest }
            story.rest = after.map { (item: $0, kind: first.kind, day: first.title) }
        }
        for day in later {
            story.rest += day.items.map { (item: $0, kind: day.kind, day: day.title) }
        }
        return story
    }
}

/// Das Rezept auf dem Knopf (getestet): das meiste von dem, was als Nächstes weg muss, dann das wenigste, was nicht im Vorrat ist.
enum BoldRecipe {
    /// Mindestens zwei Sachen aus dem Vorrat (außer das Rezept braucht nur eine) und mindestens eine, um die es gerade geht. Nie ein
    /// Rezept, das etwas Abgelaufenes verbrauchen würde.
    static func pick(lead: [String], stock: [String], expired: [String], recipes: [(uses: [String], language: String)]) -> Int? {
        var best: (index: Int, hits: Int, gone: Int)?
        for (index, recipe) in recipes.enumerated() {
            func has(_ use: String, _ names: [String]) -> Bool {
                names.contains { Pantry.usesItem(use, $0, language: recipe.language) }
            }
            let there: Int = recipe.uses.filter { has($0, stock) }.count
            guard there > 0, there >= min(2, recipe.uses.count) else { continue }
            if recipe.uses.contains(where: { has($0, expired) && !has($0, stock) }) { continue }
            let hits: Int = lead.filter { name in recipe.uses.contains { has($0, [name]) } }.count
            if hits == 0 && !lead.isEmpty { continue }
            let gone: Int = recipe.uses.count - there
            if let now = best {
                let isBetter: Bool = hits > now.hits || (hits == now.hits && gone < now.gone)
                if !isBetter { continue }
            }
            best = (index: index, hits: hits, gone: gone)
        }
        return best?.index
    }

    /// „Reispfanne mit Spinat kochen“. „Gebratener Reis kochen“ wäre falsch gebeugt: dann „Kochen: Gebratener Reis“.
    static func label(_ title: String, language: String = TextLanguage.code) -> String {
        let words: [String] = title.split(separator: " ").map { String($0) }
        if language == "de", words.count > 1, words[0].hasSuffix("er"), words[1].first?.isUppercase == true {
            return T("fridge.cook.plain", title)
        }
        return T("fridge.cook", title)
    }
}

/// Die Überschrift als Satz: „Reis und Spinat müssen heute weg“, das Tageswort in der Farbe des Tages (getestet).
struct BoldTitle: Equatable {
    var before: String
    var day: String = ""
    var after: String = ""

    var text: String { before + day + after }

    /// Längere Namen stehen nur auf dem Boden, die Überschrift nennt dann die Zahl.
    static let longest: Int = 34

    /// „Reis (gekocht)“ heißt in der Überschrift „Reis“; der volle Name steht unter dem Bild.
    static func short(_ name: String) -> String {
        guard name.hasSuffix(")"), let open = name.firstIndex(of: "("), open != name.startIndex else { return name }
        let start: String = name[..<open].trimmingCharacters(in: .whitespaces)
        return start.isEmpty ? name : start
    }

    /// Nennt die Überschrift jede Sache beim Namen? Sonst die Zahl.
    private static func isNamed(_ names: [String]) -> Bool {
        names.count == 1 || (names.count == 2 && NameList.joined(names, limit: 2).count <= longest)
    }

    /// Namen stehen nur dann auch unter den Bildern, wenn die Überschrift sie nicht schon nennt oder ein Bild nicht eindeutig ist
    /// (Kiste statt Zeichnung, zweimal dieselbe Zeichnung). Abgelaufenes trägt immer Namen und „drüber“.
    static func needsCaptions(_ story: BoldStory) -> Bool {
        if story.leadIsExpired || story.kind == .later { return true }
        if !isNamed(story.lead.map { short($0.name) }) { return true }
        let arts: [FoodArt] = story.lead.compactMap { FoodArt.match($0.name) }
        return arts.count < story.lead.count || Set(arts).count < arts.count
    }

    static func make(_ story: BoldStory) -> BoldTitle {
        let names: [String] = story.lead.map { short($0.name) }
        let joined: String = NameList.joined(names, limit: 2)
        let isNamed: Bool = Self.isNamed(names)
        if story.leadIsExpired {
            return BoldTitle(before: isNamed ? T("home.title.expired", joined) : T("home.headline.expired.n", names.count))
        }
        let day: String
        switch story.kind {
        case .today: day = T("days.today")
        case .soon: day = T("timeline.word.tomorrow")
        case .inTwo: day = T("timeline.inDays", 2)
        case .later: return BoldTitle(before: T("home.title.fine"))
        }
        // Der Stern in den Texten ist der Platz des Tagesworts.
        if !isNamed { return split(T("fridge.title.count"), names.count, day: day) }
        return split(names.count == 1 ? T("fridge.title.one") : T("fridge.title.two"), joined, day: day)
    }

    private static func split(_ template: String, _ value: CVarArg, day: String) -> BoldTitle {
        let parts: [String] = template.components(separatedBy: "*").map { String(format: $0, value) }
        return BoldTitle(before: parts[0], day: day, after: parts.count > 1 ? parts[1] : "")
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

/// Alle Namen eines Bodens haben dieselbe Größe: Ist ein Wort zu lang, wird der ganze Boden etwas kleiner. Nur ein Wort, das auch dann
/// nicht passt, bricht mit Trennstrich um. Nie wird ein einzelner Name kleiner als seine Nachbarn.
enum BoldName {
    /// Luft beim Messen: gerundete Breiten sollen nie mitten im Wort umbrechen.
    static let air: CGFloat = 1.06
    /// Zeile des nächsten Tages: so weit dürfen die Namen schrumpfen, bevor ein Wort mit Trennstrich umbricht.
    static let least: CGFloat = 0.88
    /// Großer Boden: größere Schrift, darum mehr Spielraum.
    static let leastStage: CGFloat = 0.72

    /// Gemeinsame Größe aller Namen eines Bodens (1 = volle Schrift).
    /// - Parameter widest: Breite des längsten Wortes auf dem ganzen Boden in voller Größe.
    static func scale(widest: CGFloat, width: CGFloat, least: CGFloat, canHyphenate: Bool) -> CGFloat {
        guard widest > 0, widest * air > width else { return 1 }
        let needed: CGFloat = width / (widest * air)
        // Ohne Trennwörterbuch für die Sprache: lieber alle gemeinsam kleiner als ein Umbruch mitten im Wort.
        return needed >= least || !canHyphenate ? max(needed, 0.5) : least
    }

    /// - Parameter widest: Breite des längsten Wortes in der Größe, in der es steht.
    static func breaks(widest: CGFloat, width: CGFloat) -> Bool { widest > width }

    static func canHyphenate(_ locale: Locale) -> Bool { CFStringIsHyphenationAvailableForLocale(locale as CFLocale) }

    static func font(_ style: UIFont.TextStyle) -> UIFont {
        UIFont.systemFont(ofSize: UIFont.preferredFont(forTextStyle: style).pointSize, weight: .semibold)
    }

    static func widest(_ name: String, font: UIFont) -> CGFloat {
        let words: [String] = name.split(separator: " ").map { String($0) }
        return words.map { ($0 as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
    }

    static func widest(_ names: [String], font: UIFont) -> CGFloat {
        names.map { widest($0, font: font) }.max() ?? 0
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

/// Bild einer Sache mit Schatten, Fuß genau auf der Unterkante.
struct BoldPicture: View {
    let thing: BoldThing
    /// Breite des Platzes und Höhe der Bilder dieser Reihe.
    let width: CGFloat
    let high: CGFloat
    @Environment(\.colorScheme) private var colorScheme

    init(thing: BoldThing, width: CGFloat, high: CGFloat) {
        self.thing = thing
        self.width = width
        self.high = high
    }

    /// Kiste etwas kleiner als die Zeichnungen: Sie ist breit und soll nicht lauter sein als die Sachen daneben.
    private static let crate: CGFloat = 0.86

    private static func side(_ thing: BoldThing, width: CGFloat, high: CGFloat) -> CGFloat {
        let size = CGSize(width: max(width - 10, 1), height: max(high, 1))
        return thing.art?.side(fitting: size) ?? min(size.width, size.height) * crate
    }

    private static func box(_ thing: BoldThing) -> CGRect {
        thing.art?.box ?? CGRect(x: 0, y: 0, width: 1, height: GroupCrate.ratio)
    }

    /// So hoch wird die Zeichnung auf diesem Platz wirklich (breite Sachen füllen die Höhe nicht).
    static func drawnHeight(_ thing: BoldThing, width: CGFloat, high: CGFloat) -> CGFloat {
        box(thing).height * side(thing, width: width, high: high)
    }

    var body: some View {
        let side: CGFloat = Self.side(thing, width: width, high: high)
        let box: CGRect = Self.box(thing)
        ZStack(alignment: .bottom) {
            Ellipse()
                .fill(shadow)
                .frame(width: box.width * side * 0.72, height: box.height * side * 0.12)
                .blur(radius: high > 80 ? 5 : 3)
                .offset(y: box.height * side * 0.05)
            if let art = thing.art {
                Image(art.warmAssetName)
                    .resizable()
                    .frame(width: side, height: side)
                    .offset(x: (0.5 - box.midX) * side, y: (1 - box.maxY) * side)
            } else {
                GroupCrate(category: thing.category, width: side)
            }
        }
        .frame(width: width, height: high, alignment: .bottom)
        .contentShape(Rectangle())
        .accessibilityHidden(true)
    }

    private var shadow: Color {
        colorScheme == .dark ? Color.black.opacity(0.55) : Color(hex: 0x5F6E85).opacity(0.45)
    }
}

/// Ein Boden über die ganze Breite mit seinen Bildern. Die Höhe gibt der Rahmen von außen vor.
struct BoldShelfRow<Slot: View>: View {
    let things: [BoldThing]
    let isToday: Bool
    let taper: CGFloat
    let slot: (Int, BoldPicture) -> Slot

    init(things: [BoldThing], isToday: Bool, taper: CGFloat, @ViewBuilder slot: @escaping (Int, BoldPicture) -> Slot) {
        self.things = things
        self.isToday = isToday
        self.taper = taper
        self.slot = slot
    }

    var body: some View {
        GeometryReader { geo in
            row(geo.size)
        }
    }

    private func row(_ size: CGSize) -> some View {
        let front: CGFloat = max(size.height - BoldFridgeMath.edge, 1)
        let high: CGFloat = front / (1 + BoldFridgeMath.lift)
        let width: CGFloat = size.width / CGFloat(max(things.count, 1))
        return ZStack(alignment: .bottomLeading) {
            BoldPlank(isToday: isToday, depth: front * BoldFridgeMath.depthShare, taper: taper)
            HStack(alignment: .bottom, spacing: 0) {
                ForEach(Array(things.enumerated()), id: \.offset) { index, thing in
                    slot(index, BoldPicture(thing: thing, width: width, high: high))
                }
            }
            .padding(.bottom, front - high + BoldFridgeMath.edge)
        }
        .frame(width: size.width, height: size.height, alignment: .bottomLeading)
    }
}

/// Das große Bild: alle Sachen stehen auf einer gemeinsamen Linie, ohne Namen darunter mittig in der Fläche.
struct BoldStill<Slot: View>: View {
    let things: [BoldThing]
    let width: CGFloat
    let overlap: CGFloat
    /// Mit Namen stehen die Bilder direkt über ihnen.
    let isCaptioned: Bool
    let slot: (Int, BoldPicture) -> Slot

    init(things: [BoldThing], width: CGFloat, overlap: CGFloat, isCaptioned: Bool,
         @ViewBuilder slot: @escaping (Int, BoldPicture) -> Slot) {
        self.things = things
        self.width = width
        self.overlap = overlap
        self.isCaptioned = isCaptioned
        self.slot = slot
    }

    var body: some View {
        GeometryReader { geo in
            still(geo.size)
        }
    }

    private func still(_ size: CGSize) -> some View {
        let drawn: [CGFloat] = things.map { BoldPicture.drawnHeight($0, width: width, high: size.height) }
        let high: CGFloat = max(min(drawn.max() ?? size.height, size.height), 1)
        return HStack(alignment: .bottom, spacing: -overlap) {
            ForEach(Array(things.enumerated()), id: \.offset) { index, thing in
                slot(index, BoldPicture(thing: thing, width: width, high: high))
            }
        }
        .frame(width: size.width, height: size.height, alignment: isCaptioned ? .bottomLeading : .leading)
    }
}

/// Name unter dem Bild, darunter die Menge oder der Tag.
struct BoldCaption: View {
    let name: String
    let lines: [String]
    let font: UIFont
    let scale: CGFloat
    /// Breite des Platzes; der Name bleibt etwas schmaler.
    let width: CGFloat
    var nameColor: Color = Kitchen.ink
    var lineColor: Color = Kitchen.secondary
    var lineFont: Font = .footnote

    var body: some View {
        let widest: CGFloat = BoldName.widest(name, font: font) * scale
        let breaks: Bool = BoldName.breaks(widest: widest, width: width - 2)
        VStack(spacing: 1) {
            Text(breaks ? BoldName.hyphenated(name, locale: TextLanguage.dates) : name)
                .font(.system(size: font.pointSize * scale, weight: .semibold))
                .foregroundStyle(nameColor)
            ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                Text(line)
                    .font(lineFont)
                    .foregroundStyle(lineColor)
            }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(width: max(width - 2, 1))
        .frame(width: width)
        .contentShape(Rectangle())
    }
}

/// Überschrift der Seite, so groß, dass kein Wort bricht.
struct BoldHeadline: View {
    let title: BoldTitle
    let kind: TimelineKind
    let isExpired: Bool
    let width: CGFloat
    let isShort: Bool
    @ScaledMetric(relativeTo: .title) private var textScale: CGFloat = 1
    @Environment(\.dynamicTypeSize) private var typeSize

    init(title: BoldTitle, kind: TimelineKind, isExpired: Bool, width: CGFloat, isShort: Bool) {
        self.title = title
        self.kind = kind
        self.isExpired = isExpired
        self.width = width
        self.isShort = isShort
    }

    static func size(base: CGFloat, text: String, width: CGFloat) -> CGFloat {
        let widest: CGFloat = BoldName.widest(text, font: UIFont.systemFont(ofSize: base, weight: .bold)) * BoldName.air
        guard widest > width, widest > 0 else { return base }
        return max(base * width / widest, 17)
    }

    var body: some View {
        // In den Bedienungshilfen-Größen wächst die Schrift schon genug; dort zählt, dass der Knopf im ersten Bild bleibt.
        let normal: CGFloat = isShort ? 28 : (typeSize.isAccessibilitySize ? 34 : 38)
        let base: CGFloat = normal * min(max(textScale, 0.9), 1.5)
        let size: CGFloat = Self.size(base: base, text: title.text, width: width)
        let before: Text = Text(title.before).foregroundStyle(isExpired ? Kitchen.today : Kitchen.ink)
        let day: Text = Text(title.day).foregroundStyle(kind.color)
        let after: Text = Text(title.after).foregroundStyle(Kitchen.ink)
        return (before + day + after)
            .font(.system(size: size, weight: .bold))
            .tracking(-0.8)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Hauptknopf: das Rezept mit Minuten, in einer Zeile, wenn es passt; lange Titel untereinander statt gekürzt.
struct BoldCookButton: View {
    let title: String
    let minutes: Int
    let isShort: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ViewThatFits(in: .horizontal) {
                line(.body)
                line(.subheadline)
                VStack(spacing: 2) {
                    Text(BoldRecipe.label(title))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    time(.subheadline)
                }
                .padding(.vertical, 8)
            }
        }
        .buttonStyle(KitchenPrimaryButtonStyle(compact: isShort))
        .accessibilityIdentifier("fridge.cook")
    }

    private func line(_ style: Font.TextStyle) -> some View {
        HStack(spacing: 10) {
            Text(BoldRecipe.label(title)).font(.system(style, weight: .semibold))
            time(style)
        }
        .lineLimit(1)
        .fixedSize()
    }

    @ViewBuilder
    private func time(_ style: Font.TextStyle) -> some View {
        if minutes > 0 {
            Text(TimelineRecipes.meta(minutes: minutes))
                .font(.system(style, weight: .medium))
                .opacity(0.8)
        }
    }
}

/// „Tage geschätzt …“ und der Allergie-Hinweis, immer beide, mit ⓘ zu „Mindestens haltbar“ und „Zu verbrauchen“.
struct BoldFridgeHint: View {
    let isShort: Bool

    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("fridge.hint.days"))
                Text(T("fridge.hint.allergy"))
            }
            .font(isShort ? Font.footnote : Font.subheadline)
            .foregroundStyle(Kitchen.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            InfoButton(text: HomeInfo.text)
        }
    }
}

/// Das Datum im Kopf in drei Längen: „Donnerstag, 31. Dezember“, „Do., 31. Dezember“, „Do., 31. Dez.“ (getestet).
enum BoldDate {
    static func texts(_ date: Date, locale: Locale = TextLanguage.dates) -> [String] {
        [
            date.formatted(.appDateTime.weekday(.wide).day().month(.wide).locale(locale)),
            date.formatted(.appDateTime.weekday(.abbreviated).day().month(.wide).locale(locale)),
            date.formatted(.appDateTime.weekday(.abbreviated).day().month(.abbreviated).locale(locale))
        ]
    }
}

/// Die ganze Seite mit Vorrat.
struct BoldFridge: View {
    let items: [PantryItem]
    /// Offene, zu Ernährung und Allergien passende Rezepte (meiste Rettung zuerst).
    let recipes: [SavedRecipe]
    /// Sichtbare Fläche zwischen Statusleiste und Menüleiste.
    let viewport: CGSize
    let date: Date
    let onAdd: () -> Void
    let onScan: () -> Void
    let onOpenProfile: () -> Void
    let onCook: (SavedRecipe) -> Void
    let onAll: () -> Void
    let onMove: (PantryItem, TimelineMove) -> Void
    let onUsed: (PantryItem) -> Void
    let onWasted: (PantryItem) -> Void
    let onEdit: (PantryItem) -> Void

    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .subheadline) private var textScale: CGFloat = 1

    init(items: [PantryItem], recipes: [SavedRecipe], viewport: CGSize, date: Date, onAdd: @escaping () -> Void,
         onScan: @escaping () -> Void, onOpenProfile: @escaping () -> Void, onCook: @escaping (SavedRecipe) -> Void,
         onAll: @escaping () -> Void, onMove: @escaping (PantryItem, TimelineMove) -> Void, onUsed: @escaping (PantryItem) -> Void,
         onWasted: @escaping (PantryItem) -> Void, onEdit: @escaping (PantryItem) -> Void) {
        self.items = items
        self.recipes = recipes
        self.viewport = viewport
        self.date = date
        self.onAdd = onAdd
        self.onScan = onScan
        self.onOpenProfile = onOpenProfile
        self.onCook = onCook
        self.onAll = onAll
        self.onMove = onMove
        self.onUsed = onUsed
        self.onWasted = onWasted
        self.onEdit = onEdit
    }

    private var isShort: Bool { BoldFridgeMath.isShort(viewport.height) }
    private var pageWidth: CGFloat { viewport.width > 0 ? viewport.width : 375 }

    var body: some View {
        let story: BoldStory = BoldStory.make(items)
        let recipe: SavedRecipe? = pick(story)
        if typeSize.isAccessibilitySize {
            list(story, recipe: recipe)
        } else {
            // Passt alles, steht die Seite still und die Bilder nehmen den freien Platz. Sonst rollt sie, der Knopf bleibt unten stehen.
            ViewThatFits(in: .vertical) {
                fixedPage(story, recipe: recipe)
                scrollPage(story, recipe: recipe)
            }
        }
    }

    private func pick(_ story: BoldStory) -> SavedRecipe? {
        let lead: [String] = story.leadIsExpired ? [] : story.lead.map(\.name)
        let index: Int? = BoldRecipe.pick(lead: lead, stock: story.fresh.map(\.name), expired: story.allExpired.map(\.name),
                                          recipes: recipes.map { (uses: $0.idea?.uses ?? [], language: $0.recipeLanguage) })
        return index.map { recipes[$0] }
    }

    // MARK: Aufbau

    private func fixedPage(_ story: BoldStory, recipe: SavedRecipe?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            top(story)
            space(12, 24)
            stage(story)
            if !story.rest.isEmpty {
                space(12, 20)
                nextDay(story).padding(.horizontal, Kitchen.edge)
            }
            space(14, .infinity)
            BoldFridgeHint(isShort: isShort).padding(.horizontal, Kitchen.edge)
            space(14, 24)
            cookButton(recipe).padding(.horizontal, Kitchen.edge)
        }
        .padding(.bottom, Kitchen.endPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    /// Dieselben Teile; die Hinweise stehen vor den späteren Sachen, damit sie ohne Rollen zu sehen sind.
    private func scrollPage(_ story: BoldStory, recipe: SavedRecipe?) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                top(story)
                stage(story)
                BoldFridgeHint(isShort: isShort).padding(.horizontal, Kitchen.edge)
                if !story.rest.isEmpty { nextDay(story).padding(.horizontal, Kitchen.edge) }
            }
            .padding(.bottom, Kitchen.endPadding)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            cookButton(recipe)
                .padding(.horizontal, Kitchen.edge)
                .padding(.top, 10)
                .padding(.bottom, EmptyStartLayout.buttonGap)
                .background { KitchenButtonDock() }
        }
    }

    /// Größte Schrift: Überschrift, Abgelaufenes, Rezept und Hinweise zuerst, dann der Vorrat als Liste.
    private func list(_ story: BoldStory, recipe: SavedRecipe?) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                headline(story)
                if !story.allExpired.isEmpty { expiredCard(story.allExpired, most: story.allExpired.count) }
                cookButton(recipe).dynamicTypeSize(...DynamicTypeSize.accessibility3)
                BoldFridgeHint(isShort: isShort)
                if !story.fresh.isEmpty {
                    PantryTimeline(items: story.fresh, recipes: [], onMove: onMove, onUsed: onUsed, onWasted: onWasted, onEdit: onEdit)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                }
            }
            .padding(.horizontal, Kitchen.edge)
            .padding(.bottom, Kitchen.endPadding)
        }
    }

    private func space(_ least: CGFloat, _ most: CGFloat) -> some View {
        Spacer(minLength: least)
            .frame(maxHeight: most)
            .layoutPriority(-1)
    }

    private func top(_ story: BoldStory) -> some View {
        VStack(alignment: .leading, spacing: isShort ? 4 : 8) {
            header
            headline(story)
            if !story.expired.isEmpty { expiredCard(story.expired, most: 3).padding(.top, 4) }
        }
        .padding(.horizontal, Kitchen.edge)
    }

    private func headline(_ story: BoldStory) -> some View {
        BoldHeadline(title: BoldTitle.make(story), kind: story.kind, isExpired: story.leadIsExpired, width: pageWidth - 2 * Kitchen.edge,
                     isShort: isShort)
    }

    // MARK: Kopf

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: HomeHeadline.headerGap) {
                if typeSize.isAccessibilitySize { Spacer(minLength: 4) } else { dateLines.frame(maxWidth: .infinity, alignment: .leading) }
                round("plus", label: T("pantry.add"), action: onAdd)
                round(HomeHeadline.cameraSymbol, label: T("scan.title"), action: onScan)
                    .accessibilityHint(T("home.cook.hint"))
                round(ProfileButton.symbol, label: T("tab.profile"), action: onOpenProfile)
            }
            if typeSize.isAccessibilitySize { dateLines.dynamicTypeSize(...DynamicTypeSize.accessibility2) }
        }
        .padding(.top, 2)
    }

    private var dateLines: some View {
        VStack(alignment: .leading, spacing: 0) {
            dateLine
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Kitchen.secondary)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(BoldDate.texts(date)[0])
            if SampleDataNote.isShown {
                Text(T("demo.note"))
                    .font(SampleDataNote.font)
                    .foregroundStyle(Kitchen.sampleNote)
            }
        }
    }

    /// Neben den Knöpfen eine Zeile, so ausführlich wie Platz ist; in größter Schrift steht das Datum darunter und darf umbrechen.
    @ViewBuilder
    private var dateLine: some View {
        let texts: [String] = BoldDate.texts(date)
        if typeSize.isAccessibilitySize {
            Text(texts[0]).fixedSize(horizontal: false, vertical: true)
        } else {
            ViewThatFits(in: .horizontal) {
                Text(texts[0]).lineLimit(1)
                Text(texts[1]).lineLimit(1)
                Text(texts[2]).lineLimit(1).minimumScaleFactor(0.8)
            }
        }
    }

    private func round(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 19, weight: .medium))
                .foregroundStyle(Kitchen.ink)
                .frame(width: 44, height: 44)
                .background(Kitchen.surface, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    // MARK: Abgelaufenes

    private var expiredAdvice: some View {
        Label(T("fridge.expired.hint"), systemImage: "exclamationmark.triangle")
            .font(isShort ? Font.footnote : Font.subheadline)
            .foregroundStyle(Kitchen.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Eigene rote Karte: Abgelaufenes steht nie neben dem, was heute gegessen werden soll.
    private func expiredCard(_ expired: [PantryItem], most: Int) -> some View {
        let shown: [PantryItem] = Array(expired.prefix(most))
        let hidden: [PantryItem] = Array(expired.dropFirst(most))
        return VStack(alignment: .leading, spacing: 8) {
            FlowLayout(spacing: 8) {
                ForEach(shown, id: \.shelfID) { item in
                    itemMenu(item) { expiredChip(item) }
                }
                if !hidden.isEmpty { moreButton(hidden) }
            }
            expiredAdvice
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Kitchen.todayGround, in: RoundedRectangle(cornerRadius: Kitchen.cardRadius, style: .continuous))
    }

    private func expiredChip(_ item: PantryItem) -> some View {
        HStack(spacing: 8) {
            FoodPicture(name: item.name, category: item.category, size: 26)
            Text(item.name + " · " + T("days.over"))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Kitchen.today)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .frame(minHeight: 44)
        .background(Kitchen.surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    // MARK: Was als Nächstes weg muss

    private func stage(_ story: BoldStory) -> some View {
        let perRow: Int = textScale > 1.25 ? 2 : 3
        let plan: (rows: [Int], hidden: Int) = BoldFridgeMath.stage(count: story.lead.count, perRow: perRow)
        let hidden: [PantryItem] = Array(story.lead.suffix(plan.hidden))
        return VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(Array(plan.rows.enumerated()), id: \.offset) { index, count in
                    let start: Int = plan.rows.prefix(index).reduce(0, +)
                    let row: [PantryItem] = Array(story.lead[start..<(start + count)])
                    stageRow(row, hidden: index == plan.rows.count - 1 ? hidden : [], rows: plan.rows.count, story: story)
                }
            }
            .padding(BoldFridgeMath.stageInset)
            .background(Self.stageGround, in: RoundedRectangle(cornerRadius: BoldFridgeMath.stageRadius, style: .continuous))
            if story.leadIsExpired {
                expiredAdvice
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Kitchen.todayGround, in: RoundedRectangle(cornerRadius: Kitchen.cardRadius, style: .continuous))
            }
        }
        .padding(.horizontal, Kitchen.edge)
    }

    /// Ruhige, kühle Fläche an jedem Tag: Rot gehört dem Wort „heute“ und dem Abgelaufenen.
    private static let stageGround = Kitchen.dynamic(0xDCE5EF, 0x172133)

    private func stageRow(_ row: [PantryItem], hidden: [PantryItem], rows: Int, story: BoldStory) -> some View {
        let isCaptioned: Bool = BoldTitle.needsCaptions(story)
        let slots: Int = row.count + (hidden.isEmpty ? 0 : 1)
        let inner: CGFloat = BoldFridgeMath.stageWidth(page: pageWidth)
        let overlap: CGFloat = isCaptioned || slots < 2 ? 0 : inner * BoldFridgeMath.overlapShare
        let slot: CGFloat = BoldFridgeMath.slot(width: inner, count: slots, overlap: overlap)
        let height: (low: CGFloat, high: CGFloat) = BoldFridgeMath.stageHeight(viewport: viewport.height, rows: rows)
        let things: [BoldThing] = row.map { BoldThing($0, kind: story.kind, withDays: true) }
        return VStack(spacing: 10) {
            BoldStill(things: things, width: slot, overlap: overlap, isCaptioned: isCaptioned) { index, picture in
                itemMenu(row[index]) { picture }
            }
            .frame(minHeight: height.low, idealHeight: height.low, maxHeight: height.high)
            .overlay(alignment: .trailing) {
                if !hidden.isEmpty { moreButton(hidden).frame(width: slot) }
            }
            if isCaptioned { captions(row, things: things, slot: slot, isSmallText: rows > 1 || slots > 2) }
        }
    }

    private func captions(_ row: [PantryItem], things: [BoldThing], slot: CGFloat, isSmallText: Bool) -> some View {
        let font: UIFont = BoldName.font(isSmallText ? .subheadline : (isShort ? .body : .title3))
        let widest: CGFloat = BoldName.widest(row.map(\.name), font: font)
        let scale: CGFloat = BoldName.scale(widest: widest, width: slot - 2, least: BoldName.leastStage,
                                            canHyphenate: BoldName.canHyphenate(TextLanguage.dates))
        return HStack(alignment: .top, spacing: 0) {
            ForEach(Array(row.enumerated()), id: \.element.shelfID) { index, item in
                // Das Bild trägt die Ansage für VoiceOver; der Text ist nur eine zweite Tippfläche.
                itemMenu(item) {
                    BoldCaption(name: item.name, lines: BoldNote.lines(things[index].note), font: font, scale: scale, width: slot,
                                nameColor: things[index].isAlert ? Kitchen.today : Kitchen.ink,
                                lineColor: things[index].isAlert ? Kitchen.today : Kitchen.secondary,
                                lineFont: isSmallText || isShort ? .footnote : .subheadline)
                }
                .accessibilityHidden(true)
            }
            Spacer(minLength: 0)
        }
    }

    // MARK: Später

    /// Eine Zeile statt eines zweiten Regals: der nächste Tag mit Namen, „Alle 6“ führt zur ganzen Liste.
    @ViewBuilder
    private func nextDay(_ story: BoldStory) -> some View {
        if let next = story.next {
            Button(action: onAll) {
                nextDayLabel(next.items, day: next.day, color: next.kind.color, total: story.total)
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(story.rest.map { FridgeNote.spoken($0.item) }.joined(separator: ", "))
            .accessibilityHint(T("fridge.all"))
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { onAll() }
            .accessibilityIdentifier("fridge.next")
        }
    }

    private func nextDayLabel(_ items: [PantryItem], day: String, color: Color, total: Int) -> some View {
        let font: UIFont = BoldName.font(.body)
        let names: String = NameList.joined(items.map(\.name), limit: 2)
        let pictures: [PantryItem] = Array(items.prefix(2))
        let picture: CGFloat = 36
        let free: CGFloat = pageWidth - 2 * Kitchen.edge - 2 * 14
        let taken: CGFloat = CGFloat(pictures.count) * (picture + 6) + 6
        let widest: CGFloat = BoldName.widest(names, font: font)
        // Große Schrift oder ein sehr langes Wort: lieber ohne Bilder als ein Umbruch mitten im Wort.
        let showsPictures: Bool = widest * BoldName.air <= free - taken
        let width: CGFloat = showsPictures ? free - taken : free
        let scale: CGFloat = BoldName.scale(widest: widest, width: width, least: BoldName.least,
                                            canHyphenate: BoldName.canHyphenate(TextLanguage.dates))
        let breaks: Bool = BoldName.breaks(widest: widest * scale, width: width)
        return HStack(spacing: 12) {
            if showsPictures {
                HStack(spacing: 6) {
                    ForEach(pictures, id: \.shelfID) { item in
                        FoodPicture(name: item.name, category: item.category, size: picture)
                    }
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(day).foregroundStyle(color)
                    Spacer(minLength: 4)
                    Text(T("fridge.all.n", total)).foregroundStyle(Kitchen.ink)
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Kitchen.secondary)
                }
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                Text(breaks ? BoldName.hyphenated(names, locale: TextLanguage.dates) : names)
                    .font(.system(size: font.pointSize * scale, weight: .semibold))
                    .foregroundStyle(Kitchen.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Kitchen.surface, in: RoundedRectangle(cornerRadius: Kitchen.cardRadius, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: Kitchen.cardRadius, style: .continuous))
    }

    /// „+3“: führt zur ganzen Liste.
    private func moreButton(_ hidden: [PantryItem]) -> some View {
        Button(action: onAll) {
            Text("+\(hidden.count)")
                .font(.callout.weight(.bold))
                .foregroundStyle(Kitchen.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(width: 44, height: 44)
                .background(Kitchen.surface, in: Circle())
                .overlay { Circle().strokeBorder(Kitchen.timeline, lineWidth: 1) }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(hidden.map { FridgeNote.spoken($0) }.joined(separator: ", "))
        .accessibilityHint(T("fridge.all"))
    }

    // MARK: Knopf

    /// Ohne passendes Rezept führt der Knopf zur Kamera und sagt das auch.
    @ViewBuilder
    private func cookButton(_ recipe: SavedRecipe?) -> some View {
        if let recipe {
            BoldCookButton(title: recipe.title, minutes: recipe.idea?.minutes ?? 0, isShort: isShort) { onCook(recipe) }
        } else {
            Button(action: onScan) {
                Label(T("fridge.photoRecipes"), systemImage: "camera")
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 8)
            }
            .buttonStyle(KitchenPrimaryButtonStyle(compact: isShort))
            .accessibilityHint(T("home.cook.hint"))
            .accessibilityIdentifier("fridge.photoRecipes")
        }
    }

    // MARK: Menü

    /// „½ Packung · noch ca. 1 Tag“: Was unter dem Bild nicht steht, steht mit dem vollen Namen oben im Menü.
    private func details(_ item: PantryItem) -> String {
        [AmountText.display(item.amount), FridgeNote.days(item.daysLeft())].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    /// Dasselbe Menü wie in der Zeitleiste (`PantryTimeline`), auch für VoiceOver, dazu Menge, Tage und der Weg zur ganzen Liste.
    private func itemMenu<Content: View>(_ item: PantryItem, @ViewBuilder label: () -> Content) -> some View {
        Menu {
            Section(item.name + " · " + details(item)) {
                Button { onUsed(item) } label: { Label(T("pantry.used"), systemImage: "checkmark") }
                Button { onEdit(item) } label: { Label(T("pantry.edit"), systemImage: "pencil") }
                Button(role: .destructive) { onWasted(item) } label: { Label(T("pantry.wasted"), systemImage: "trash") }
            }
            Section(T("timeline.move.title")) {
                ForEach(TimelineMove.allCases, id: \.self) { move in
                    Button(move.title) { onMove(item, move) }
                }
            }
            Button(action: onAll) { Label(T("fridge.all"), systemImage: "list.bullet") }
        } label: {
            label()
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(item.name + ", " + details(item))
        .accessibilityHint(T("timeline.item.hint"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(named: TimelineMove.today.title) { onMove(item, .today) }
        .accessibilityAction(named: TimelineMove.tomorrow.title) { onMove(item, .tomorrow) }
        .accessibilityAction(named: TimelineMove.inTwo.title) { onMove(item, .inTwo) }
        .accessibilityAction(named: TimelineMove.later.title) { onMove(item, .later) }
        .accessibilityAction(named: T("pantry.used")) { onUsed(item) }
        .accessibilityAction(named: T("pantry.edit")) { onEdit(item) }
        .accessibilityAction(named: T("pantry.wasted")) { onWasted(item) }
        .accessibilityAction(named: T("fridge.all")) { onAll() }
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

struct BoldPlank: View {
    let isToday: Bool
    let depth: CGFloat
    var taper: CGFloat = BoldFridgeMath.taper

    private static let back = Kitchen.dynamic(0xDCE5EF, 0x26324A)
    private static let front = Kitchen.dynamic(0xFBFCFE, 0x172133)
    private static let todayBack = Kitchen.dynamic(0xFBD9D1, 0x4A2526)
    private static let todayFront = Kitchen.dynamic(0xFFF4F1, 0x2A1A20)
    private static let rim = Kitchen.dynamic(0xFFFFFF, 0x3B4A66)
    private static let line = Kitchen.dynamic(0xB4C0CF, 0x5A6B8A)

    var body: some View {
        let colors: [Color] = isToday ? [Self.todayBack, Self.todayFront] : [Self.back, Self.front]
        VStack(spacing: 0) {
            PlankShape(taper: taper)
                .fill(LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom))
                .frame(height: depth)
            Rectangle().fill(Self.rim).frame(height: 3)
            Rectangle().fill(Self.line).frame(height: 1.5)
        }
        .accessibilityHidden(true)
    }
}

extension PantryItem {
    /// Dieselbe Sache bleibt beim Umräumen dieselbe Kachel, auch wenn sie (Bildschirmfotos) nicht gespeichert ist.
    var shelfID: ObjectIdentifier { ObjectIdentifier(self) }
}

/// Leerer Start: derselbe Aufbau mit den Beispielen der bisherigen Vorschau (`EmptyStartPreview`), als „Beispiel“ gekennzeichnet.
struct BoldStartPreview: View {
    let viewport: CGSize

    /// Kopf, Texte, Rahmen, „Schnell eintragen“ und Foto-Knopf rund um die Bilder.
    static let rest: CGFloat = 540
    /// Auf dem kleinen iPhone beginnt „Schnell eintragen“ erst unter dem Foto-Knopf (`EmptyStartLayout.firstScreen`).
    static let shortRest: CGFloat = 446
    /// Innenrand des gestrichelten Rahmens, wie bei der bisherigen Vorschau.
    static let inset: CGFloat = 16

    /// Höhe der großen Reihe: was neben der kleinen übrig bleibt.
    static func stageHeight(viewport: CGFloat, small: CGFloat) -> CGFloat {
        let around: CGFloat = BoldFridgeMath.isShort(viewport) ? shortRest : rest
        return min(max(viewport - around - small, 76), 140)
    }

    var body: some View {
        let days: [TimelineDay<EmptyStartPreview.Sample>] = TimelineDays.days(EmptyStartPreview.samples, name: { $0.name },
                                                                              daysLeft: { $0.days })
        let isShort: Bool = BoldFridgeMath.isShort(viewport.height)
        let small: CGFloat = BoldFridgeMath.rowHeight(picture: BoldFridgeMath.smallPicture(isShort: isShort))
        let large: CGFloat = Self.stageHeight(viewport: viewport.height, small: small)
        VStack(alignment: .leading, spacing: 12) {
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
                shelf(day, isStage: index == 0, height: index == 0 ? large : small)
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

    private func shelf(_ day: TimelineDay<EmptyStartPreview.Sample>, isStage: Bool, height: CGFloat) -> some View {
        let page: CGFloat = max(viewport.width, 320) - 2 * Kitchen.edge - 2 * Self.inset
        let slot: CGFloat = page / CGFloat(max(day.items.count, 1))
        let font: UIFont = BoldName.font(isStage ? .subheadline : .footnote)
        let widest: CGFloat = BoldName.widest(day.items.map(\.name), font: font)
        let scale: CGFloat = BoldName.scale(widest: widest, width: slot - 2, least: BoldName.leastStage,
                                            canHyphenate: BoldName.canHyphenate(TextLanguage.dates))
        let things: [BoldThing] = day.items.map { BoldThing(name: $0.name, art: $0.art) }
        return VStack(alignment: .leading, spacing: 6) {
            BoldShelfRow(things: things, isToday: day.kind == .today, taper: BoldFridgeMath.taper) { _, picture in picture }
                .frame(height: height)
            HStack(alignment: .top, spacing: 0) {
                ForEach(Array(day.items.enumerated()), id: \.offset) { _, sample in
                    BoldCaption(name: sample.name, lines: [day.title], font: font, scale: scale, width: slot, lineColor: day.kind.color,
                                lineFont: .footnote.weight(.semibold))
                }
            }
        }
    }
}

/// Die ganze Liste hinter „Alle 6“, „+3“ und „Ganze Liste“: die bisherige Zeitleiste auf eigener Seite.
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

    private static func story(_ defaults: UserDefaults) -> String? {
        defaults.bool(forKey: "seedDemo") ? defaults.string(forKey: key) : nil
    }

    static func items(_ real: [PantryItem], defaults: UserDefaults = .standard, now: Date = .now) -> [PantryItem] {
        guard let chosen = story(defaults) else { return real }
        return items(real, story: chosen, now: now)
    }

    /// `norecipe`: kein Rezept passt. `long`: ein sehr langer Rezeptname.
    static func recipes(_ real: [SavedRecipe], defaults: UserDefaults = .standard) -> [SavedRecipe] {
        switch story(defaults) {
        case "norecipe": return []
        case "long": return [SavedRecipe(idea: longRecipe, photo: nil, language: "de")]
        default: return real
        }
    }

    /// `later`: heute nichts fällig. `calm`: alles hält noch. `over`: etwas ist drüber. `overonly`: nur Abgelaufenes drängt. `many`: fünf
    /// Sachen heute. `full`: voller Vorrat mit „+3“. `long`: lange Namen.
    static func items(_ real: [PantryItem], story: String, now: Date) -> [PantryItem] {
        switch story {
        case "later":
            return real.filter { $0.daysLeft(now: now) > 0 }
        case "calm":
            return real.filter { $0.daysLeft(now: now) > 2 } + make([("Kartoffeln", "1 kg", "produce", 6)], now: now)
        case "over":
            return real + make(over, now: now)
        case "overonly":
            return real.filter { $0.daysLeft(now: now) > 2 } + make(over, now: now)
        case "many":
            return real + make([("Champignons", "200 g", "produce", 0), ("Milch", "1 Liter", "dairy", 0), ("Brot", "½ Laib", "grains", 0)], now: now)
        case "full":
            return real + make(extra, now: now)
        case "long":
            return make([("Frühlingszwiebeln", "1 Bund", "produce", 0), ("Süßkartoffelpüree", "1 Schale", "produce", 0),
                         ("Kirschtomaten vom Markt", "1 Handvoll", "produce", 1), ("Hähnchenbrustfilet", "300 g", "meat_fish", 1),
                         ("Vollkornhaferflocken", "1 Packung", "grains", 20)], now: now)
        default:
            return real
        }
    }

    private static let longRecipe = RecipeIdea(title: "Süßkartoffelpüree mit gebratenen Frühlingszwiebeln und Kirschtomaten", minutes: 25,
                                               difficulty: "easy", servings: 2,
                                               uses: ["Süßkartoffelpüree", "Frühlingszwiebeln", "Kirschtomaten"], missing: [],
                                               steps: ["Frühlingszwiebeln in Ringe schneiden und in Öl 5 Minuten braten."], kcalPerServing: 380)

    private static let over: [(String, String, String, Int)] = [("Joghurt", "1 Becher", "dairy", -2)]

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

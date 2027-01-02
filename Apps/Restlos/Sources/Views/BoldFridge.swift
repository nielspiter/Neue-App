import SwiftUI
import SwiftData
import UIKit
import PhotoCore

// Neue Gestaltung von „Start“ (`LookVariant.bold`): Was als Nächstes weg muss, steht je Sache auf einer Kachel (Foto, Name, Menge, Tag),
// zwei nebeneinander; die Überschrift sagt es als Satz. Abgelaufenes geht vor: ein ruhiger Block mit Bild, Name und Warnsatz über der
// Überschrift. Alles Spätere steht kleiner auf ein oder zwei Böden darunter.
// Gleiche Daten und gleiches Menü wie die Zeitleiste; die ganze Liste steht hinter „+3 weitere“ und im Menü jeder Sache.

/// Maße der Böden (Entwurf 420 × 912) und was auf einen Boden passt.
enum BoldFridgeMath {
    /// Der Fuß der Bilder steht so weit über der Linie (Anteil der Bildhöhe).
    static let lift: CGFloat = 0.03
    /// Der Boden ist eine feine Linie.
    static let edge: CGFloat = 1
    /// Kleine Bilder sind höchstens so viel breiter als hoch, sonst wirken Feta und Zucchini größer als der Rest.
    static let smallAspect: CGFloat = 1.16
    /// Höchstens so viele Plätze für das, was als Nächstes weg muss; der letzte wird bei mehr zu „+3 weitere“.
    static let stageMost: Int = 6
    static let smallMost: Int = 4
    /// Luft links und rechts von der kleinen Reihe.
    static let smallInset: CGFloat = 4

    /// iPhone SE. Höhe 0 = noch nicht vermessen.
    static func isShort(_ height: CGFloat) -> Bool { height > 0 && height < 620 }

    /// Höhe der Fotos auf den Kacheln: deutlich größer als auf dem Boden, aber nie mehr als ein Siebtel der Seite.
    /// - Parameter isAlone: Darunter folgt nichts mehr; dann nimmt eine einzelne Reihe mehr vom freien Platz.
    static func tilePicture(viewport: CGFloat, rows: Int, isAlone: Bool = false) -> CGFloat {
        let height: CGFloat = viewport > 0 ? viewport : 700
        if isAlone && rows == 1 { return min(max(height * 0.2, 84), 170) }
        let full: CGFloat = min(max(height * 0.13, 72), 104)
        return rows > 1 ? max(full * 0.7, 56) : full
    }

    /// Steht außer ein paar Kacheln nichts auf der Seite, füllen sie die Fläche: eine groß, zwei untereinander über die ganze Breite,
    /// drei und vier zu zweit mit höheren Fotos. Passt das nicht (große Schrift), gilt wieder `tilePicture`.
    static func fillPicture(viewport: CGFloat, count: Int) -> CGFloat {
        let height: CGFloat = viewport > 0 ? viewport : 700
        let short: Bool = isShort(viewport)
        switch count {
        case 1: return min(height * (short ? 0.32 : 0.4), 320)
        case 2: return min(height * (short ? 0.22 : 0.25), 210)
        case 3 where !short, 4 where !short: return min(height * 0.17, 140)
        default: return tilePicture(viewport: viewport, rows: count > 2 ? 2 : 1, isAlone: true)
        }
    }

    /// Kacheln je Reihe, wenn sie die Fläche füllen.
    static func fillPerRow(_ count: Int) -> Int { count <= 2 ? 1 : 2 }

    static let tileGap: CGFloat = 10

    static func smallPicture(isShort: Bool) -> CGFloat { isShort ? 42 : 52 }

    /// Höhe der Fotos auf den Böden: so groß wie möglich, aber immer kleiner als auf den Kacheln darüber.
    /// - Parameter isLarge: Die Seite nimmt die kleinere Stufe erst, wenn die größere nicht ohne Rollen passt.
    static func shelfPicture(viewport: CGFloat, stageRows: Int, isLarge: Bool) -> CGFloat {
        max(tilePicture(viewport: viewport, rows: stageRows) * (isLarge ? 0.85 : 0.7), 40)
    }

    /// Ab vier späteren Sachen zwei Böden, wenn die Seite den Platz hat: wie viele auf jedem stehen und wie viele hinter „+3 weitere“ warten.
    /// - Parameter widest: Breite des längsten Wortes unter diesen Sachen.
    static func later(count: Int, rows: Int, width: CGFloat, widest: (Range<Int>) -> CGFloat) -> (rows: [Int], hidden: Int) {
        guard count > 0 else { return ([], 0) }
        guard rows > 1, count > 3 else {
            let one: (shown: Int, hidden: Int) = small(count: count, width: width) { widest(0..<$0) }
            return ([one.shown], one.hidden)
        }
        let wanted: Int = min((count + 1) / 2, smallMost)
        // Was nicht mehr auf den ersten Boden passt, steht auf dem zweiten; hier wartet noch nichts.
        var first: Int = wanted
        while first > 1, widest(0..<first) * BoldName.air * BoldName.least > smallSlot(shown: first, hidden: 0, width: width) - 2 { first -= 1 }
        let second: (shown: Int, hidden: Int) = small(count: count - first, width: width) { widest(first..<(first + $0)) }
        return ([first, second.shown], second.hidden)
    }

    /// Höhe einer Reihe für Bilder dieser Höhe.
    static func rowHeight(picture: CGFloat) -> CGFloat { picture * (1 + lift) + edge }

    /// Wie viele Sachen je Reihe groß stehen und wie viele hinter „+3 weitere“ warten.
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
        // „+3 weitere“ nimmt den letzten Platz der letzten Reihe.
        if count > shown { rows[rows.count - 1] -= 1 }
        return (rows, count - shown)
    }

    /// Wie viele Sachen auf dem kleinen Boden nebeneinander stehen: so viele, dass kein Wort im Namen bricht. „+3 weitere“ bekommt einen
    /// eigenen Platz, so breit wie die anderen.
    /// - Parameter widest: Breite des längsten Wortes unter den ersten n Sachen.
    static func small(count: Int, width: CGFloat, widest: (Int) -> CGFloat) -> (shown: Int, hidden: Int) {
        var shown: Int = count > smallMost ? smallMost - 1 : count
        while shown > 1 {
            let room: CGFloat = smallSlot(shown: shown, hidden: count - shown, width: width) - 2
            if widest(shown) * BoldName.air * BoldName.least <= room { break }
            shown -= 1
        }
        return (max(shown, 0), count - max(shown, 0))
    }

    static func smallSlot(shown: Int, hidden: Int, width: CGFloat) -> CGFloat {
        (width - 2 * smallInset) / CGFloat(max(shown + (hidden > 0 ? 1 : 0), 1))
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
    static let calmTiles: Int = 4
    /// Alles Spätere, das Frühere zuerst.
    var rest: [(item: PantryItem, kind: TimelineKind, day: String)] = []

    var fresh: [PantryItem] { (leadIsExpired ? [] : lead) + rest.map { $0.item } }
    var allExpired: [PantryItem] { leadIsExpired ? lead : expired }
    /// Außer den Kacheln steht nichts auf der Seite.
    var isAlone: Bool { !lead.isEmpty && rest.isEmpty && allExpired.isEmpty }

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
            // „Alles hält noch“: Die nächsten bis zu vier Sachen stehen auf Kacheln, jede mit ihren eigenen Tagen.
            if first.kind == .later {
                let soonest: [PantryItem] = first.items.sorted { $0.daysLeft(now: now, calendar: calendar) < $1.daysLeft(now: now, calendar: calendar) }
                let shown: Int = max(min(soonest.count, calmTiles), min(story.lead.count, soonest.count))
                story.lead = Array(soonest.prefix(shown))
                story.rest = soonest.dropFirst(shown).map { (item: $0, kind: first.kind, day: first.title) }
            }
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

    /// Der Satz zu dem, was auf den Kacheln steht. Abgelaufenes daneben hat seinen eigenen Block über der Überschrift.
    static func make(_ story: BoldStory) -> BoldTitle {
        let names: [String] = story.lead.map { short($0.name) }
        let joined: String = NameList.joined(names, limit: 2)
        let isNamed: Bool = names.count == 1 || (names.count == 2 && joined.count <= longest)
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
    func side(fitting size: CGSize) -> CGFloat { drawing.side(fitting: size) }

    var drawing: FoodImage { FoodImage(name: warmAssetName, box: box, ratio: 1) }
}

/// Ein Bild und wo darin die Sache steht.
struct FoodImage: Equatable {
    let name: String
    /// Anteile von Breite und Höhe des ganzen Bildes.
    let box: CGRect
    /// Breite je Höhe des ganzen Bildes.
    let ratio: CGFloat

    /// Höhe des ganzen Bildes, damit die Sache in `size` passt.
    func side(fitting size: CGSize) -> CGFloat {
        let byHeight: CGFloat = size.height / box.height
        let byWidth: CGFloat = size.width / (box.width * ratio)
        return max(min(byHeight, byWidth), 1)
    }
}

/// Foto eines Lebensmittels. Der durchsichtige Rand wird einmal je Foto gemessen, damit jede Sache mit dem Fuß auf ihrem Boden steht.
@MainActor
enum FoodPhoto {
    private static var known: [String: FoodImage] = [:]

    static func image(_ art: FoodArt) -> FoodImage { photo(art.photoAssetName) ?? art.drawing }

    /// `nil`: Für diese Sache gibt es (noch) kein Foto; dann steht dort die Kiste ihrer Gruppe.
    static func image(_ pick: FoodPick) -> FoodImage? {
        switch pick {
        case .art(let art): return image(art)
        case .extra(let extra): return photo(extra.photoAssetName)
        }
    }

    private static func photo(_ name: String) -> FoodImage? {
        if let done = known[name] { return done }
        guard let photo = UIImage(named: name)?.cgImage, let box = opaqueBox(photo) else { return nil }
        let result = FoodImage(name: name, box: box, ratio: CGFloat(photo.width) / CGFloat(max(photo.height, 1)))
        known[name] = result
        return result
    }

    /// Bereich, in dem das Bild nicht durchsichtig ist; `nil` bei einem leeren Bild.
    static func opaqueBox(_ image: CGImage, grid: Int = 128) -> CGRect? {
        var pixels = [UInt8](repeating: 0, count: grid * grid * 4)
        let isDrawn: Bool = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(data: buffer.baseAddress, width: grid, height: grid, bitsPerComponent: 8, bytesPerRow: grid * 4,
                                          space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: grid, height: grid))
            return true
        }
        guard isDrawn else { return nil }
        var left: Int = grid, right: Int = -1, top: Int = grid, bottom: Int = -1
        for y in 0..<grid {
            for x in 0..<grid where pixels[(y * grid + x) * 4 + 3] > 40 {
                left = min(left, x)
                right = max(right, x)
                top = min(top, y)
                bottom = max(bottom, y)
            }
        }
        guard right >= left, bottom >= top else { return nil }
        let unit: CGFloat = 1 / CGFloat(grid)
        return CGRect(x: CGFloat(left) * unit, y: CGFloat(top) * unit, width: CGFloat(right - left + 1) * unit,
                      height: CGFloat(bottom - top + 1) * unit)
    }
}

/// Eine Sache auf einem Boden.
struct BoldThing {
    let name: String
    var category: String = "other"
    var art: FoodPick?

    init(name: String, art: FoodArt?) {
        self.name = name
        // „Spinat“ zeigt auch im Beispiel des leeren Starts Spinat, keinen gemischten Salat.
        self.art = FoodPick.match(name) ?? art.map { .art($0) }
    }

    init(_ item: PantryItem) {
        name = item.name
        category = item.category
        art = FoodPick.match(item.name)
    }
}

/// Alle Namen eines Bodens haben dieselbe Größe: Ist ein Wort zu lang, wird der ganze Boden etwas kleiner. Nur ein Wort, das auch dann
/// nicht passt, bricht mit Trennstrich um. Nie wird ein einzelner Name kleiner als seine Nachbarn.
enum BoldName {
    /// Luft beim Messen: gerundete Breiten sollen nie mitten im Wort umbrechen.
    static let air: CGFloat = 1.06
    /// Kleiner Boden: so weit dürfen die Namen gemeinsam schrumpfen, sonst stehen weniger Sachen nebeneinander.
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

/// Unterzeile einer Sache auf ihrer Kachel.
enum BoldNote {
    /// „heute“, „noch ca. 6 Tage“; „abgelaufen“ statt „drüber“.
    static func days(_ days: Int) -> String { days < 0 ? T("fridge.expired.word") : FridgeNote.days(days) }

    static func text(_ item: PantryItem, now: Date = .now) -> String {
        [AmountText.display(item.amount), days(item.daysLeft(now: now))].filter { !$0.isEmpty }.joined(separator: " · ")
    }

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
    /// Höchstens so breit im Verhältnis zur Höhe.
    var aspect: CGFloat?
    @Environment(\.colorScheme) private var colorScheme

    init(thing: BoldThing, width: CGFloat, high: CGFloat, aspect: CGFloat? = nil) {
        self.thing = thing
        self.width = width
        self.high = high
        self.aspect = aspect
    }

    /// Kiste etwas kleiner als die Zeichnungen: Sie ist breit und soll nicht lauter sein als die Sachen daneben.
    private static let crate: CGFloat = 0.86

    var body: some View {
        let free: CGFloat = max(width - 10, 1)
        let size = CGSize(width: aspect.map { min(free, high * $0) } ?? free, height: high)
        let image: FoodImage? = thing.art.flatMap { FoodPhoto.image($0) }
        let side: CGFloat = image?.side(fitting: size) ?? min(size.width, size.height) * Self.crate
        let wide: CGFloat = side * (image?.ratio ?? 1)
        let box: CGRect = image?.box ?? CGRect(x: 0, y: 0, width: 1, height: GroupCrate.ratio)
        ZStack(alignment: .bottom) {
            Ellipse()
                .fill(shadow)
                .frame(width: box.width * wide * 0.72, height: box.height * side * 0.12)
                .blur(radius: high > 80 ? 5 : 3)
                .offset(y: box.height * side * 0.05)
            if let image {
                Image(image.name)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: wide, height: side)
                    .offset(x: (0.5 - box.midX) * wide, y: (1 - box.maxY) * side)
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

/// Ein Boden mit seinen Bildern: eine feine Linie, so breit wie die Karten darüber. Die Höhe gibt der Rahmen von außen vor.
struct BoldShelfRow<Slot: View>: View {
    let things: [BoldThing]
    /// Platz links und rechts neben den Bildern; rechts steht bei Bedarf „+3 weitere“.
    let inset: CGFloat
    let trailing: CGFloat
    let aspect: CGFloat?
    /// So weit ist die Linie links und rechts eingerückt.
    let lineInset: CGFloat
    let slot: (Int, BoldPicture) -> Slot

    init(things: [BoldThing], inset: CGFloat = 0, trailing: CGFloat = 0, aspect: CGFloat? = nil, lineInset: CGFloat = 0,
         @ViewBuilder slot: @escaping (Int, BoldPicture) -> Slot) {
        self.things = things
        self.inset = inset
        self.trailing = trailing
        self.aspect = aspect
        self.lineInset = lineInset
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
        let free: CGFloat = max(size.width - 2 * inset - trailing, 1)
        let width: CGFloat = free / CGFloat(max(things.count, 1))
        return ZStack(alignment: .bottomLeading) {
            BoldPlank().padding(.horizontal, lineInset)
            HStack(alignment: .bottom, spacing: 0) {
                ForEach(Array(things.enumerated()), id: \.offset) { index, thing in
                    slot(index, BoldPicture(thing: thing, width: width, high: high, aspect: aspect))
                }
            }
            .padding(.leading, inset)
            .padding(.bottom, front - high + BoldFridgeMath.edge)
        }
        .frame(width: size.width, height: size.height, alignment: .bottomLeading)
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

/// Kachel für etwas, das als Nächstes weg muss: Foto, Name, Menge, Tag. Allein in der Reihe steht der Text rechts neben dem Foto.
struct BoldTile: View {
    let thing: BoldThing
    /// Menge und Tag; der Tag ist die letzte Zeile.
    let lines: [String]
    let dayColor: Color
    let isWide: Bool
    let width: CGFloat
    let high: CGFloat
    let font: UIFont
    let scale: CGFloat
    /// Anteil des Fotos an der Breite, wenn der Text daneben steht.
    var share: CGFloat = BoldTile.share
    /// Die Kachel ist höher als ihr Inhalt: Er steht dann in der Mitte.
    var isCentered: Bool = false

    static let inset: CGFloat = 12
    static let share: CGFloat = 0.4
    /// Auf der sonst leeren Seite gehört dem Foto etwas mehr als die Hälfte.
    static let largeShare: CGFloat = 0.58
    private static let gap: CGFloat = 14

    static func pictureWidth(_ width: CGFloat, isWide: Bool, share: CGFloat = BoldTile.share) -> CGFloat {
        let inner: CGFloat = max(width - 2 * inset, 1)
        return isWide ? inner * share : inner
    }

    /// Platz für den Namen.
    static func textWidth(_ width: CGFloat, isWide: Bool, share: CGFloat = BoldTile.share) -> CGFloat {
        let inner: CGFloat = max(width - 2 * inset, 1)
        return isWide ? max(inner - pictureWidth(width, isWide: true, share: share) - gap, 1) : inner
    }

    var body: some View {
        let picture = BoldPicture(thing: thing, width: Self.pictureWidth(width, isWide: isWide, share: share), high: high)
        Group {
            if isWide {
                HStack(alignment: .center, spacing: Self.gap) {
                    picture
                    texts(.leading)
                }
            } else {
                VStack(spacing: 8) {
                    picture
                    texts(.center)
                }
            }
        }
        .padding(Self.inset)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: isCentered ? .center : .top)
        .contentShape(Rectangle())
    }

    private func texts(_ side: HorizontalAlignment) -> some View {
        let room: CGFloat = Self.textWidth(width, isWide: isWide, share: share)
        let breaks: Bool = BoldName.breaks(widest: BoldName.widest(thing.name, font: font) * scale, width: room)
        return VStack(alignment: side, spacing: 1) {
            Text(breaks ? BoldName.hyphenated(thing.name, locale: TextLanguage.dates) : thing.name)
                .font(.system(size: font.pointSize * scale, weight: .semibold))
                .foregroundStyle(Kitchen.ink)
            ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                let isDay: Bool = index == lines.count - 1
                Text(line)
                    .font(isDay ? Font.subheadline.weight(.semibold) : Font.subheadline)
                    .foregroundStyle(isDay ? dayColor : Kitchen.secondary)
            }
        }
        .multilineTextAlignment(side == .leading ? .leading : .center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(width: room, alignment: side == .leading ? .leading : .center)
    }
}

/// Überschrift der Seite, so groß, dass kein Wort bricht.
struct BoldHeadline: View {
    let title: BoldTitle
    let kind: TimelineKind
    /// Darüber steht schon der Block mit Abgelaufenem: dann eine Stufe kleiner.
    let isSecond: Bool
    let width: CGFloat
    let isShort: Bool
    @ScaledMetric(relativeTo: .title) private var textScale: CGFloat = 1

    init(title: BoldTitle, kind: TimelineKind, isSecond: Bool, width: CGFloat, isShort: Bool) {
        self.title = title
        self.kind = kind
        self.isSecond = isSecond
        self.width = width
        self.isShort = isShort
    }

    static func size(base: CGFloat, text: String, width: CGFloat) -> CGFloat {
        let widest: CGFloat = BoldName.widest(text, font: UIFont.systemFont(ofSize: base, weight: .bold)) * BoldName.air
        guard widest > width, widest > 0 else { return base }
        return max(base * width / widest, 17)
    }

    var body: some View {
        let full: CGFloat = isSecond ? (isShort ? 23 : 28) : (isShort ? 27 : 34)
        let base: CGFloat = full * min(max(textScale, 0.9), 1.5)
        let size: CGFloat = Self.size(base: base, text: title.text, width: width)
        let before: Text = Text(title.before).foregroundStyle(Kitchen.ink)
        let day: Text = Text(title.day).foregroundStyle(kind.color)
        let after: Text = Text(title.after).foregroundStyle(Kitchen.ink)
        return (before + day + after)
            .font(.system(size: size, weight: .bold))
            .tracking(-0.6)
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

/// „Tage geschätzt, das Datum auf der Packung gilt.“ und der Allergie-Hinweis: klein und ruhig, immer beide ganz zu sehen, jeder Satz auf
/// seiner eigenen Zeile. Nur wenn das zu breit ist (große Schrift), brechen sie um. Hinter ⓘ steht „Mindestens haltbar“ und „Zu verbrauchen“.
struct BoldFridgeHint: View {
    static var full: String { T("fridge.hint.days") + " " + T("fridge.hint.allergy") }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            twoLines(.footnote)
            twoLines(.caption)
            wrapped
        }
        .foregroundStyle(Kitchen.sampleNote)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func twoLines(_ style: Font.TextStyle) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 2) {
                Text(T("fridge.hint.days")).lineLimit(1).fixedSize()
                // Nimmt nur eine Textzeile Höhe ein, die Tippfläche bleibt 44 x 44.
                InfoButton(text: HomeInfo.text).frame(height: 16)
            }
            Text(T("fridge.hint.allergy")).lineLimit(1).fixedSize()
        }
        .font(.system(style, weight: .medium))
    }

    private var wrapped: some View {
        HStack(alignment: .center, spacing: 8) {
            Text(Self.full)
                .font(.footnote.weight(.medium))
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
            // Passt alles, steht die Seite still, mit so viel vom Späteren und so großen Fotos, wie Platz ist. Sonst rollt sie, der Knopf
            // bleibt unten stehen.
            ViewThatFits(in: .vertical) {
                fixedPage(story, recipe: recipe, rows: 2, fills: story.isAlone)
                fixedPage(story, recipe: recipe, rows: 2)
                fixedPage(story, recipe: recipe, rows: 2, isLarge: false)
                fixedPage(story, recipe: recipe, rows: 1)
                fixedPage(story, recipe: recipe, rows: 1, isLarge: false)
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

    private func fixedPage(_ story: BoldStory, recipe: SavedRecipe?, rows: Int, isLarge: Bool = true, fills: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            top(story)
            space(12, 20)
            stage(story, fills: fills)
            if !story.rest.isEmpty {
                space(14, 32)
                small(story, rows: rows, isLarge: isLarge)
            }
            // Was übrig bleibt, trennt den Vorrat von Hinweis und Knopf. Füllen die Kacheln die Seite, nehmen sie es selbst.
            space(fills ? 14 : 8, .infinity)
            BoldFridgeHint().padding(.horizontal, Kitchen.edge)
            space(6, 10)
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
                BoldFridgeHint().padding(.horizontal, Kitchen.edge)
                if !story.rest.isEmpty { small(story, rows: 2, isLarge: true) }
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

    /// Größte Schrift: Abgelaufenes, Überschrift, Rezept und Hinweise zuerst, dann der Vorrat als Liste.
    private func list(_ story: BoldStory, recipe: SavedRecipe?) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                if !story.expired.isEmpty { expiredCard(story.expired, most: story.expired.count) }
                headline(story)
                if story.leadIsExpired { expiredCard(story.lead, most: story.lead.count) }
                cookButton(recipe).dynamicTypeSize(...DynamicTypeSize.accessibility3)
                BoldFridgeHint()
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
            if !story.expired.isEmpty { expiredCard(story.expired, most: 3).padding(.bottom, isShort ? 4 : 8) }
            headline(story)
        }
        .padding(.horizontal, Kitchen.edge)
    }

    private func headline(_ story: BoldStory) -> some View {
        BoldHeadline(title: BoldTitle.make(story), kind: story.kind, isSecond: !story.expired.isEmpty,
                     width: pageWidth - 2 * Kitchen.edge, isShort: isShort)
    }

    // MARK: Kopf

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: HomeHeadline.headerGap) {
                if typeSize.isAccessibilitySize { Spacer(minLength: 4) } else { dateLines.frame(maxWidth: .infinity, alignment: .leading) }
                addMenu
                round(ProfileButton.symbol, label: T("tab.profile"), action: onOpenProfile)
            }
            if typeSize.isAccessibilitySize { dateLines.dynamicTypeSize(...DynamicTypeSize.accessibility2) }
        }
        .padding(.top, 2)
    }

    /// Ein beschrifteter Knopf für beide Wege statt zweier Zeichen.
    private var addMenu: some View {
        Menu {
            Button(action: onScan) { Label(T("scan.title"), systemImage: HomeHeadline.cameraSymbol) }
            Button(action: onAdd) { Label(T("pantry.add"), systemImage: "square.and.pencil") }
        } label: {
            Label(T("fridge.enter"), systemImage: "plus")
                .labelStyle(.titleAndIcon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Kitchen.ink)
                .lineLimit(1)
                .fixedSize()
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .background(Kitchen.surface, in: Capsule())
                .contentShape(Capsule())
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityIdentifier("fridge.enter")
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
        Label { expiredText } icon: {
            Image(systemName: "exclamationmark.triangle")
                .font(isShort ? Font.footnote : Font.subheadline)
                .foregroundStyle(Kitchen.ink)
        }
    }

    private var expiredText: some View {
        Text(T("fridge.expired.hint"))
            .font(isShort ? Font.footnote : Font.subheadline)
            .foregroundStyle(Kitchen.ink)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Ein ruhiger Block vor allem anderen: Bild, Name, „abgelaufen“ und der Warnsatz. Abgelaufenes steht nie neben dem, was heute gegessen
    /// werden soll.
    private func expiredCard(_ expired: [PantryItem], most: Int) -> some View {
        Group {
            if expired.count == 1, let only = expired.first, !typeSize.isAccessibilitySize {
                expiredSingle(only)
            } else {
                expiredGroup(expired, most: most)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Kitchen.todayGround, in: RoundedRectangle(cornerRadius: Kitchen.cardRadius, style: .continuous))
    }

    /// Eine Sache: Foto links, rechts Name und darunter gleich der Warnsatz.
    private func expiredSingle(_ item: PantryItem) -> some View {
        HStack(alignment: .center, spacing: 12) {
            itemMenu(item) {
                FoodPicture(name: item.name, category: item.category, size: isShort ? 52 : 64, isPhoto: true)
                    .contentShape(Rectangle())
            }
            VStack(alignment: .leading, spacing: 2) {
                // Das Bild trägt die Ansage für VoiceOver; der Name ist nur eine zweite Tippfläche.
                itemMenu(item) { expiredName(item).contentShape(Rectangle()) }
                    .accessibilityHidden(true)
                expiredText
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// Mehrere Sachen nebeneinander, darunter einmal der Warnsatz.
    private func expiredGroup(_ expired: [PantryItem], most: Int) -> some View {
        let shown: [PantryItem] = Array(expired.prefix(most))
        let hidden: [PantryItem] = Array(expired.dropFirst(most))
        return VStack(alignment: .leading, spacing: 8) {
            FlowLayout(spacing: 12) {
                ForEach(shown, id: \.shelfID) { item in
                    itemMenu(item) {
                        HStack(spacing: 8) {
                            FoodPicture(name: item.name, category: item.category, size: 40, isPhoto: true)
                            expiredName(item)
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                }
                if !hidden.isEmpty { moreButton(hidden) }
            }
            expiredAdvice
        }
    }

    /// „Joghurt · abgelaufen“: nur das eine Wort ist rot.
    private func expiredName(_ item: PantryItem) -> some View {
        let name: Text = Text(item.name).font(.body.weight(.semibold)).foregroundStyle(Kitchen.ink)
        let word: Text = Text(" · " + T("fridge.expired.word")).font(.subheadline.weight(.semibold)).foregroundStyle(Kitchen.today)
        return (name + word)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Was als Nächstes weg muss

    private func stage(_ story: BoldStory, fills: Bool = false) -> some View {
        let perRow: Int = fills ? BoldFridgeMath.fillPerRow(story.lead.count) : 2
        let plan: (rows: [Int], hidden: Int) = BoldFridgeMath.stage(count: story.lead.count, perRow: perRow)
        let hidden: [PantryItem] = Array(story.lead.suffix(plan.hidden))
        return VStack(alignment: .leading, spacing: BoldFridgeMath.tileGap) {
            // Ist nur Abgelaufenes dringend, stehen Warnsatz und Kacheln zusammen in einem Block, der Warnsatz zuerst.
            if story.leadIsExpired { expiredAdvice.padding(.horizontal, 12).padding(.top, 12) }
            ForEach(Array(plan.rows.enumerated()), id: \.offset) { index, count in
                let start: Int = plan.rows.prefix(index).reduce(0, +)
                let row: [PantryItem] = Array(story.lead[start..<(start + count)])
                tileRow(row, hidden: index == plan.rows.count - 1 ? hidden : [], rows: plan.rows.count, story: story, fills: fills)
            }
        }
        .background {
            if story.leadIsExpired {
                RoundedRectangle(cornerRadius: Kitchen.cardRadius, style: .continuous).fill(Kitchen.todayGround)
            }
        }
        .padding(.horizontal, Kitchen.edge)
    }

    private func tileRow(_ row: [PantryItem], hidden: [PantryItem], rows: Int, story: BoldStory, fills: Bool) -> some View {
        let page: CGFloat = pageWidth - 2 * Kitchen.edge
        let isSingle: Bool = row.count == 1 && hidden.isEmpty
        // Eine einzige Sache füllt die Fläche: Foto groß, Text darunter.
        let isWide: Bool = isSingle && !(fills && story.lead.count == 1)
        let isLarge: Bool = fills && story.lead.count <= 2
        let share: CGFloat = isLarge ? BoldTile.largeShare : BoldTile.share
        let width: CGFloat = isSingle ? page : (page - BoldFridgeMath.tileGap) / 2
        let high: CGFloat = fills ? BoldFridgeMath.fillPicture(viewport: viewport.height, count: story.lead.count)
            : BoldFridgeMath.tilePicture(viewport: viewport.height, rows: rows, isAlone: story.isAlone)
        let style: UIFont.TextStyle = isLarge ? (isShort ? .title3 : .title2) : (rows > 1 || isShort ? .body : .title3)
        let font: UIFont = BoldName.font(style)
        let scale: CGFloat = BoldName.scale(widest: BoldName.widest(row.map(\.name), font: font),
                                            width: BoldTile.textWidth(width, isWide: isWide, share: share), least: BoldName.leastStage,
                                            canHyphenate: BoldName.canHyphenate(TextLanguage.dates))
        return HStack(alignment: .top, spacing: BoldFridgeMath.tileGap) {
            ForEach(row, id: \.shelfID) { item in
                itemMenu(item) {
                    // Mehrere Reihen: Menge und Tag in einer Zeile, damit die Kacheln niedrig bleiben.
                    BoldTile(thing: BoldThing(item), lines: rows > 1 && story.kind != .later && !isLarge ? [BoldNote.text(item)] : BoldNote.lines(BoldNote.text(item)),
                             dayColor: story.leadIsExpired ? Kitchen.today : story.kind.color, isWide: isWide, width: width, high: high,
                             font: font, scale: scale, share: share, isCentered: fills)
                }
                .frame(width: width)
                .frame(maxHeight: .infinity)
                .background(story.leadIsExpired ? Color.clear : Kitchen.surface,
                            in: RoundedRectangle(cornerRadius: Kitchen.cardRadius, style: .continuous))
            }
            if !hidden.isEmpty {
                moreButton(hidden).frame(width: width).frame(maxHeight: .infinity)
            }
        }
        // Füllen die Kacheln die Seite, teilen sich die Reihen die Höhe gleichmäßig.
        .fixedSize(horizontal: false, vertical: !fills)
    }

    // MARK: Später

    private func small(_ story: BoldStory, rows: Int, isLarge: Bool) -> some View {
        let names: [String] = story.rest.map { $0.item.name }
        let font: UIFont = shelfFont(names, rows: rows)
        let plan: (rows: [Int], hidden: Int) = shelfPlan(names, rows: rows, font: font)
        let hidden: [PantryItem] = story.rest.suffix(plan.hidden).map { $0.item }
        let stageRows: Int = BoldFridgeMath.stage(count: story.lead.count, perRow: 2).rows.count
        let picture: CGFloat = BoldFridgeMath.shelfPicture(viewport: viewport.height, stageRows: stageRows, isLarge: isLarge)
        return VStack(alignment: .leading, spacing: 12) {
            ForEach(Array(plan.rows.enumerated()), id: \.offset) { index, count in
                let start: Int = plan.rows.prefix(index).reduce(0, +)
                let row: [(item: PantryItem, kind: TimelineKind, day: String)] = Array(story.rest[start..<(start + count)])
                smallRow(row, hidden: index == plan.rows.count - 1 ? hidden : [], picture: picture, font: font)
            }
        }
    }

    private func shelfPlan(_ names: [String], rows: Int, font: UIFont) -> (rows: [Int], hidden: Int) {
        BoldFridgeMath.later(count: names.count, rows: rows, width: pageWidth) { range in
            BoldName.widest(Array(names[range]), font: font)
        }
    }

    /// Namen so groß wie auf den Kacheln die Mengen. Nur wenn in kleinerer Schrift mehr Sachen zu sehen sind, gilt diese.
    private func shelfFont(_ names: [String], rows: Int) -> UIFont {
        let large: UIFont = BoldName.font(.subheadline)
        let small: UIFont = BoldName.font(.footnote)
        let isCrowded: Bool = shelfPlan(names, rows: rows, font: small).hidden < shelfPlan(names, rows: rows, font: large).hidden
        return isCrowded ? small : large
    }

    private func smallRow(_ shown: [(item: PantryItem, kind: TimelineKind, day: String)], hidden: [PantryItem], picture: CGFloat,
                          font: UIFont) -> some View {
        let slot: CGFloat = BoldFridgeMath.smallSlot(shown: shown.count, hidden: hidden.count, width: pageWidth)
        let widest: CGFloat = BoldName.widest(shown.map { $0.item.name }, font: font)
        let scale: CGFloat = BoldName.scale(widest: widest, width: slot - 2, least: BoldName.least,
                                            canHyphenate: BoldName.canHyphenate(TextLanguage.dates))
        let things: [BoldThing] = shown.map { BoldThing($0.item) }
        return VStack(alignment: .leading, spacing: 6) {
            BoldShelfRow(things: things, inset: BoldFridgeMath.smallInset, trailing: hidden.isEmpty ? 0 : slot,
                         aspect: BoldFridgeMath.smallAspect, lineInset: Kitchen.edge) { index, picture in
                itemMenu(shown[index].item) { picture }
            }
            .frame(height: BoldFridgeMath.rowHeight(picture: picture))
            .overlay(alignment: .bottomTrailing) {
                if !hidden.isEmpty { moreCount(hidden, width: slot, height: picture).padding(.trailing, BoldFridgeMath.smallInset) }
            }
            HStack(alignment: .top, spacing: 0) {
                ForEach(Array(shown.enumerated()), id: \.element.item.shelfID) { _, entry in
                    // Das Bild trägt die Ansage für VoiceOver; der Text ist nur eine zweite Tippfläche.
                    itemMenu(entry.item) {
                        BoldCaption(name: entry.item.name, lines: [entry.day], font: font, scale: scale, width: slot,
                                    lineColor: entry.kind.color, lineFont: .footnote.weight(.semibold))
                    }
                    .accessibilityHidden(true)
                }
                if !hidden.isEmpty {
                    Button(action: onAll) {
                        BoldCaption(name: T("fridge.more"), lines: [], font: font, scale: scale, width: slot)
                    }
                    .buttonStyle(.plain)
                    .accessibilityHidden(true)
                }
            }
            .padding(.leading, BoldFridgeMath.smallInset)
        }
    }

    /// „+10“ an der Stelle eines Fotos, „weitere“ darunter an der Stelle des Namens: führt zur ganzen Liste.
    private func moreCount(_ hidden: [PantryItem], width: CGFloat, height: CGFloat) -> some View {
        Button(action: onAll) {
            Text("+\(hidden.count)")
                .font(.title2.weight(.bold))
                .foregroundStyle(Kitchen.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(width: width, height: height)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(names(hidden))
        .accessibilityHint(T("fridge.all"))
    }

    /// „+3 weitere“ in einer Zeile, auf dem Platz einer Kachel und im Block mit Abgelaufenem.
    private func moreButton(_ hidden: [PantryItem]) -> some View {
        Button(action: onAll) {
            Text("+\(hidden.count) " + T("fridge.more"))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Kitchen.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .background(Kitchen.surface, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(names(hidden))
        .accessibilityHint(T("fridge.all"))
    }

    private func names(_ hidden: [PantryItem]) -> String {
        hidden.map { $0.name + ", " + BoldNote.days($0.daysLeft()) }.joined(separator: ", ")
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

    /// „½ Packung · noch ca. 1 Tag“: Was auf dem kleinen Boden nicht steht, steht oben im Menü.
    private func details(_ item: PantryItem) -> String {
        BoldNote.text(item)
    }

    /// Dasselbe Menü wie in der Zeitleiste (`PantryTimeline`), auch für VoiceOver, dazu Menge, Tage und der Weg zur ganzen Liste.
    private func itemMenu<Content: View>(_ item: PantryItem, @ViewBuilder label: () -> Content) -> some View {
        Menu {
            Section(details(item)) {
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

/// Boden: eine feine Linie.
struct BoldPlank: View {
    var body: some View {
        Rectangle()
            .fill(Kitchen.timeline)
            .frame(height: BoldFridgeMath.edge)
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
            BoldShelfRow(things: things) { _, picture in picture }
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

/// Die ganze Liste hinter „+3 weitere“ und „Ganze Liste“: die bisherige Zeitleiste auf eigener Seite.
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

    /// `later`: heute nichts fällig. `calm`: alles hält noch. `over`: etwas ist abgelaufen. `overonly`: nur Abgelaufenes drängt. `many`: fünf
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

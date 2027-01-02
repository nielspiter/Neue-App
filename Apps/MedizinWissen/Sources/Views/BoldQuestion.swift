import PhotoCore
import SwiftUI
import UIKit

/// Neue Gestaltung: Die Startseite ist schon die erste Frage. Hier steht, was Start und Lernen dafür gemeinsam brauchen.

/// Wie es nach dem Start im Lernen weitergeht.
enum LearnEntry: Equatable {
    /// Die Runde beginnt mit der verdeckten Frage.
    case plain
    /// „Aufdecken“ wurde schon gedrückt; der Streifen war so weit abgezogen (0…1).
    case uncover(CGFloat)
    /// Diese Antwort einer Fallfrage wurde schon angetippt.
    case pick(Int)
    /// „Ausschließen“ ist schon an.
    case strike
}

/// Was heute dran ist, in fester Reihenfolge, und wie weit man ist.
enum TodayQueue {
    /// Das Älteste zuerst. Gleich alte Fragen eines Skripts stehen wie auf der Seite von oben nach unten, seine Fallfragen danach.
    static func order(_ due: [StudyCard]) -> [StudyCard] { due.sorted(by: comesFirst) }

    private static func comesFirst(_ a: StudyCard, _ b: StudyCard) -> Bool {
        if a.due != b.due { return a.due < b.due }
        let left: Date = a.deck?.created ?? .distantPast
        let right: Date = b.deck?.created ?? .distantPast
        if left != right { return left > right }
        if a.isQuestion != b.isQuestion { return !a.isQuestion }
        if a.sourcePhoto != b.sourcePhoto { return a.sourcePhoto < b.sourcePhoto }
        let upper: CGFloat = a.place?.line.minY ?? 2
        let lower: CGFloat = b.place?.line.minY ?? 2
        if upper != lower { return upper < lower }
        return a.id.uuidString < b.id.uuidString
    }

    /// Heute schon beantwortet und für heute erledigt: So geht eine halb fertige Runde mit „Frage 3 von 5“ weiter.
    static func answered(_ cards: [StudyCard], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
        let start = Repetition.opens(Repetition.studyDay(now, calendar: calendar), calendar: calendar)
        return cards.filter { card in
            guard let seen = card.lastSeen, seen >= start else { return false }
            return !card.isDue(now, calendar: calendar)
        }.count
    }

    /// Alles fertig: die Stelle, die dann gezeigt wird. Am liebsten die zuletzt geübte von heute, sonst die, die als Nächstes wiederkommt.
    static func finished(_ cards: [StudyCard], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> (card: StudyCard, isToday: Bool)? {
        let start = Repetition.opens(Repetition.studyDay(now, calendar: calendar), calendar: calendar)
        let found: [StudyCard] = cards.filter { !$0.isQuestion && $0.place != nil && $0.page != nil && $0.deck != nil }
        let seen: [StudyCard] = found.filter { card in
            guard let date = card.lastSeen else { return false }
            return date >= start && !card.isDue(now, calendar: calendar)
        }
        if let latest = seen.compactMap(\.lastSeen).max() {
            // Gleichzeitig geübt: die oberste auf der Seite.
            let last: [StudyCard] = seen.filter { $0.lastSeen == latest }
            if let card = last.min(by: { ($0.place?.line.minY ?? 2) < ($1.place?.line.minY ?? 2) }) { return (card, true) }
        }
        return found.min { $0.dueStart(calendar) < $1.dueStart(calendar) }.map { ($0, false) }
    }
}

extension PageMark {
    /// Neue Gestaltung: Nur die gefragte Stelle fällt auf, alles andere Verdeckte ist eine stille Lücke.
    var quiet: PageMark {
        guard look == .resting else { return self }
        var copy = self
        copy.look = .blank
        return copy
    }
}

extension Deck {
    /// Streifen um die gefragte Stelle: sie selbst grün, was noch drankommt als stille Lücke, Gewusstes mit hellem Marker.
    func asking(_ card: StudyCard, look: PageMark.Look, coming: [StudyCard], now: Date = .now) -> [PageMark] {
        guard let place = card.place else { return [] }
        let grey = resting(around: place, of: card, coming: coming, now: now).map(\.quiet)
        let covered: [CGRect] = place.answer + grey.flatMap(\.rects)
        let ids = Set(coming.map(\.id))
        let open = cards.filter { other in
            let isHere = other.sourcePhoto == card.sourcePhoto && other.fromMaterial && !other.isOwn
            return isHere && other.id != card.id && !other.isDue(now) && !ids.contains(other.id)
        }
        let known = Spot.group(open).compactMap { spot -> PageMark? in
            let rects = spot.place.answer.flatMap { Place.outside($0, of: covered) }
            return rects.isEmpty ? nil : PageMark(id: spot.id, rects: rects, look: .known)
        }
        return known + grey + [PageMark(id: card.id.uuidString, rects: place.answer, look: look)]
    }
}

/// Maße der Seite „Frage oben, Skript darunter“: Titel ohne Bruch im Wort, und so viel Skript, wie darunter Platz hat.
@MainActor
enum QuestionFit {
    /// Auch ein langer Abschnitt wird keine Textwand.
    static let mostHeight: CGFloat = 340
    static let leastHeight: CGFloat = 180
    /// Größte Schrift: wenige Zeilen, damit Frage und Seite zusammen zu sehen sind.
    static let largeHeight: CGFloat = 160

    /// Größe vor der Schriftgröße des iPhones. `screen` ist die ganze Breite.
    static func size(_ text: String, screen: CGFloat, scale: CGFloat, isCase: Bool = false) -> CGFloat {
        let base: CGFloat
        if isCase {
            base = text.count > 90 ? 23 : 28
        } else if text.count > 90 {
            base = text.count > 160 ? 22 : 26
        } else {
            // iPhone SE: Eine kurze Frage steht allein im Bild und darf größer sein.
            let narrow: CGFloat = text.count <= 45 ? 34 : 29
            base = screen >= 410 ? 36 : (screen >= 385 ? 33 : narrow)
        }
        // Das längste Wort passt mit etwas Luft in eine Zeile.
        let room = screen - 2 * Palette.margin
        let font = titleFont(base, scale)
        // Am Bindestrich darf die Zeile wechseln („Nüchtern-Plasmaglukose“).
        let words = text.glued.replacingOccurrences(of: "-", with: "- ").split(separator: " ")
        let widest: CGFloat = words.map { (String($0) as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
        guard widest * 1.06 > room, room > 0 else { return base }
        return max(14, base * room / (widest * 1.06))
    }

    /// Größte Höhe des Skriptausschnitts: der Platz unter der Frage. `room` ist die sichtbare Höhe ohne Knöpfe, `used` was sonst noch
    /// im ersten Bild steht, `after` die sichtbare Höhe nach dem Aufdecken: Dann rückt die Frage nach oben weg, und Seite und Antwort passen zusammen ins Bild.
    static func target(_ card: StudyCard, room: CGFloat, after: CGFloat, used: CGFloat, screen: CGFloat, scale: CGFloat) -> CGFloat {
        let width = screen - 2 * Palette.margin
        let title = height(card.front, font: titleFont(size(card.front, screen: screen, scale: scale), scale), width: width)
        let left = room - used - title - 20 - 12
        let answer = min(max(60, answerHeight(card, width: width, scale: scale)), after * 0.45)
        return min(mostHeight, max(leastHeight, min(left, after - answer)))
    }

    /// Platz unter dem Ausschnitt für die Antwort: Abstand, Text, die Zeile „Aus deinem Foto“ und der Rand unten, samt „bitte prüfen“.
    private static func answerHeight(_ card: StudyCard, width: CGFloat, scale: CGFloat) -> CGFloat {
        var sum: CGFloat = 86 + height(LearnView.headline(card.back), font: titleFont(LearnView.answerSize(card.back), scale), width: width)
        if let rest = LearnView.remainder(card.back) { sum += 12 + height(rest, font: UIFont.preferredFont(forTextStyle: .body), width: width) }
        if card.needsCheck { sum += 60 }
        return sum
    }

    /// Höhe des Bereichs unten, wenn dort nur der Knopf steht.
    static let barHeight: CGFloat = 82

    /// Abstand vom Ausschnitt zum Text darunter, und zwischen Nebenzeile und Hinweis.
    static let textGap: CGFloat = 12
    static let noteGap: CGFloat = 3

    /// Was unter dem Ausschnitt steht, samt Abständen: die Nebenzeile (falls es eine gibt) und der Hinweis „keine Diagnose“.
    static func textsHeight(_ line: String?, width: CGFloat) -> CGFloat {
        let note: CGFloat = textGap + height(T("disclaimer.short"), font: .preferredFont(forTextStyle: .footnote), width: width)
        guard let line else { return note }
        return note + noteGap + height(line, font: .preferredFont(forTextStyle: .subheadline), width: width)
    }

    /// So hoch ist das Bild ohne Leiste auf einem hohen iPhone mindestens. Dort stehen die Skripte mit im ersten Bild, auf dem SE steht die Frage allein.
    static let tallScreen: CGFloat = 620

    /// Platz für „Deine Skripte“ mit der ersten Reihe, samt Abständen.
    static var shelfHeight: CGFloat {
        DeckShelf.top + UIFont.preferredFont(forTextStyle: .headline).lineHeight + DeckShelf.gap + DeckShelf.side + 20
    }

    /// Passt der Hinweis mit Frage und Ausschnitt sicher ins erste Bild? Sonst bleibt er über dem Knopf. `room` ist die Höhe über dem Knopf.
    static func showsTexts(_ card: StudyCard, line: String, room: CGFloat, used: CGFloat, screen: CGFloat, scale: CGFloat) -> Bool {
        let width = screen - 2 * Palette.margin
        let title = height(card.front, font: titleFont(size(card.front, screen: screen, scale: scale), scale), width: width)
        return used + title + 20 + leastHeight + textsHeight(line, width: width) + 12 <= room
    }

    /// Nichts mehr offen: Höhe unter Titel und Nebenzeile bis zum Knopf.
    static func doneRoom(_ title: String, _ line: String, size: CGSize, scale: CGFloat) -> CGFloat {
        let width = size.width - 2 * Palette.margin
        let head = height(title, font: titleFont(34, scale), width: width) + height(line, font: UIFont.preferredFont(forTextStyle: .body), width: width)
        return size.height - head - 12 - 6 - 20 - 12
    }

    /// Zeile über dem Ausschnitt, die sagt, woher er kommt, samt Abstand; höchstens zwei Zeilen.
    static func captionHeight(_ caption: String?, width: CGFloat) -> CGFloat {
        guard let caption else { return 0 }
        let font = UIFont.preferredFont(forTextStyle: .subheadline)
        return min(height(caption, font: font, width: width), (2 * font.lineHeight).rounded(.up)) + captionGap
    }

    static let captionGap: CGFloat = 10

    static func height(_ text: String, font: UIFont, width: CGFloat) -> CGFloat {
        let box = (text.glued as NSString).boundingRect(with: CGSize(width: max(width, 1), height: .greatestFiniteMagnitude),
                                                        options: [.usesLineFragmentOrigin, .usesFontLeading], attributes: [.font: font], context: nil)
        return box.height.rounded(.up)
    }

    private static func titleFont(_ size: CGFloat, _ scale: CGFloat) -> UIFont {
        UIFont.systemFont(ofSize: size * min(scale, 1.45), weight: .semibold)
    }
}

/// Freie Höhe in gleichen Teilen: So verteilt sich, was übrig bleibt, auf mehrere Stellen der Seite statt auf eine leere Fläche.
struct FreeSpace: View {
    let parts: Int

    init(_ parts: Int) { self.parts = parts }

    var body: some View {
        ForEach(0..<parts, id: \.self) { _ in Spacer(minLength: 0) }
    }
}

/// Maße des Regals „Deine Skripte“ auf dem Start: zwei Skripte je Reihe.
enum DeckShelf {
    static let top: CGFloat = 18
    static let gap: CGFloat = 8
    /// Höhe des kleinen Bilds.
    static let side: CGFloat = 54
    static let thumb: CGFloat = 48
    static let column: CGFloat = 16
    /// So breit wäre die ganze Seite im kleinen Bild: nah genug, dass Überschrift und Markierung zu erkennen sind.
    static let page: CGFloat = 124

    /// Linke obere Ecke des Ausschnitts auf der Seite: Die erste gefragte Zeile steht im unteren Teil, darüber ihre Überschrift. Nie über den Rand hinaus.
    static func corner(line: CGRect?) -> CGPoint {
        let height: CGFloat = page * PageTile.ratio
        // Ohne Fundstelle: der Anfang der Seite ohne den Rand des Tischs.
        guard let line else { return CGPoint(x: page * 0.08, y: page * 0.08) }
        let x: CGFloat = line.minX * page - 3
        let y: CGFloat = line.midY * height - side * 0.68
        return CGPoint(x: min(max(x, 0), page - thumb), y: min(max(y, 0), height - side))
    }
}

/// Das Skript als kleines Bild: ein naher Ausschnitt seiner ersten Seite um die erste gefragte Zeile, damit man Überschrift, Markierung und Schrift erkennt.
struct DeckThumb: View {
    let deck: Deck

    private func firstLine(_ number: Int) -> CGRect? {
        let own = deck.cards.filter { $0.sourcePhoto == number && $0.fromMaterial && !$0.isOwn }
        return own.compactMap { $0.place?.line }.min { $0.minY < $1.minY }
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 5, style: .continuous)
        Group {
            if let number = deck.pageNumbers.first {
                let corner: CGPoint = DeckShelf.corner(line: firstLine(number))
                PageTile(page: deck.page(number), marks: deck.marks(page: number))
                    .frame(width: DeckShelf.page, height: DeckShelf.page * PageTile.ratio)
                    .offset(x: -corner.x, y: -corner.y)
            } else {
                DeckPreview(deck: deck, textSize: 6)
            }
        }
        .frame(width: DeckShelf.thumb, height: DeckShelf.side, alignment: .topLeading)
        .clipShape(shape)
        .overlay(shape.stroke(Palette.line, lineWidth: 1))
        .accessibilityHidden(true)
    }
}

/// Großer Ausschnitt als Blatt mit klaren Kanten: der Abschnitt mit der gefragten Zeile, höchstens `target` hoch. Das Blatt ragt links und rechts
/// etwas über den Seitenrand hinaus; so stehen seine Zeilen genau unter der Frage.
struct QuestionWindow: View {
    let page: PageRef
    let marks: [PageMark]
    let place: Place
    let target: CGFloat
    var reach: CGFloat = 0
    /// Nach dem Aufdecken bleibt der Ausschnitt, wie er war, auch wenn die Knöpfe unten höher werden.
    var isFrozen = false
    var pullID: String?
    var onPull: (CGFloat) -> Void = { _ in }
    var onPullEnd: (CGFloat) -> Void = { _ in }
    var onPullTap: () -> Void = {}
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var found: PageRows?
    @State private var hasLooked = false
    @State private var kept: CGFloat?

    /// Abstand des Blatts zum Rand des iPhones.
    private static let side: CGFloat = 8

    private var rows: PageRows? { found ?? PageRows.known(page.key) }
    private var height: CGFloat { isFrozen ? (kept ?? target) : target }
    /// Ein Abschnitt mit kurzen Zeilen darf größer werden als die Seite sonst; ohne erkannte Zeilen bleiben die Nachbarzeilen ganz.
    private var zoom: CGFloat {
        if rows != nil { return 1.6 }
        return typeSize.isAccessibilitySize ? 1.3 : 1.27
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 6, style: .continuous)
        // Ohne erkannte Zeilen der kleinere Ausschnitt um die Stelle, auch solange die Seite noch gelesen wird: nie eine leere Fläche.
        // Bis dahin bleibt der Platz frei, damit darunter nichts springt.
        PageWindow(page: page, marks: marks, place: place, target: rows == nil ? min(height, 215) : height,
                   zoom: zoom, reach: reach, rows: rows, inset: Palette.margin - Self.side, placeholder: min(height, 190), pullID: pullID,
                   onPull: onPull, onPullEnd: onPullEnd, onPullTap: onPullTap)
        .clipShape(shape)
        .overlay { shape.stroke(Palette.line, lineWidth: 1).allowsHitTesting(false) }
        .background { shape.fill(Palette.card).shadow(color: Color(hex: 0x141822, opacity: 0.10), radius: 9, y: 4) }
        .padding(.horizontal, Self.side)
        .frame(minHeight: rows == nil && !hasLooked ? min(height, 190) : nil, alignment: .top)
        .frame(maxWidth: .infinity)
        .onChange(of: target, initial: true) { _, new in if !isFrozen { kept = new } }
        .task(id: page.key) {
            let rows = await PageRows.find(page)
            guard !Task.isCancelled else { return }
            found = rows
            hasLooked = true
        }
    }
}

/// Die zwei gleich breiten Knöpfe unter einer Fallfrage.
struct CaseButtons: View {
    let onStrike: () -> Void
    let onReveal: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Button(action: onStrike) {
                HStack(spacing: 8) {
                    Image(systemName: "strikethrough").accessibilityHidden(true)
                    Text(T("strike.short")).lineLimit(1).minimumScaleFactor(0.7)
                }
            }
            .accessibilityLabel(T("strike.mode"))
            Button(action: onReveal) {
                HStack(spacing: 8) {
                    MiniStrip(mark: .covered)
                    Text(T("learn.reveal")).lineLimit(1).minimumScaleFactor(0.7)
                }
            }
            .accessibilityLabel(T("learn.reveal"))
        }
        .buttonStyle(.pill)
        // So groß, dass beide Wörter ganz dastehen und die Leiste die Antworten nicht verdeckt.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }
}

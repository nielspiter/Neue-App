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
        cards.filter { isAnswered($0, now: now, calendar: calendar) }.count
    }

    static func isAnswered(_ card: StudyCard, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Bool {
        let start = Repetition.opens(Repetition.studyDay(now, calendar: calendar), calendar: calendar)
        guard let seen = card.lastSeen, seen >= start else { return false }
        return !card.isDue(now, calendar: calendar)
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
    /// Streifen um die gefragte Stelle: sie selbst grün, heute Beantwortetes mit hellem Marker, alles andere eine stille Lücke.
    /// `answered`: in dieser Runde schon beantwortet (beim freien Üben merkt sich die Karte den Tag nicht).
    func asking(_ card: StudyCard, look: PageMark.Look, coming: [StudyCard], answered: Set<UUID> = [], now: Date = .now) -> [PageMark] {
        guard let place = card.place else { return [] }
        let parts = others(around: place, of: card, coming: coming, answered: answered, now: now)
        return parts.open + parts.hidden + [PageMark(id: card.id.uuidString, rects: place.answer, look: look)]
    }

    /// Neue Gestaltung: Aufdecken zeigt nur die gefragte Antwort. Was heute noch nicht gefragt und beantwortet wurde, bleibt verdeckt,
    /// auch wenn es an einem früheren Tag schon saß.
    func unasked(around place: Place?, of card: StudyCard, coming: [StudyCard], answered: Set<UUID> = [], now: Date = .now) -> [PageMark] {
        others(around: place, of: card, coming: coming, answered: answered, now: now).hidden
    }

    private func others(around place: Place?, of card: StudyCard, coming: [StudyCard], answered: Set<UUID>,
                        now: Date) -> (open: [PageMark], hidden: [PageMark]) {
        let grey: [PageMark] = resting(around: place, of: card, coming: coming, now: now).map(\.quiet)
        let ids: Set<UUID> = Set(coming.map(\.id))
        let rest: [StudyCard] = cards.filter { other in
            let isHere = other.sourcePhoto == card.sourcePhoto && other.fromMaterial && !other.isOwn
            return isHere && other.id != card.id && !other.isDue(now) && !ids.contains(other.id)
        }
        let done: [StudyCard] = rest.filter { answered.contains($0.id) || TodayQueue.isAnswered($0, now: now) }
        let doneIDs: Set<UUID> = Set(done.map(\.id))
        var covered: [CGRect] = (place?.answer ?? []) + grey.flatMap(\.rects)
        let open: [PageMark] = Self.marks(done, look: .known, besides: covered)
        covered += open.flatMap(\.rects)
        let blank: [PageMark] = Self.marks(rest.filter { !doneIDs.contains($0.id) }, look: .blank, besides: covered)
        return (open, grey + blank)
    }

    private static func marks(_ cards: [StudyCard], look: PageMark.Look, besides covered: [CGRect]) -> [PageMark] {
        Spot.group(cards).compactMap { spot -> PageMark? in
            let rects: [CGRect] = spot.place.answer.flatMap { Place.outside($0, of: covered) }
            return rects.isEmpty ? nil : PageMark(id: spot.id, rects: rects, look: look)
        }
    }
}

/// Maße der Texte in der Karte unter dem Foto: Titel ohne Bruch im Wort, und wie hoch die Karte wird.
@MainActor
enum QuestionFit {
    static let cardTop: CGFloat = 20
    static let cardBottom: CGFloat = 14
    static let buttonHeight: CGFloat = 58
    /// Abstand über dem Knopf und über der Zeile mit dem Skript.
    static let gap: CGFloat = 18
    /// Höhe der Zeile „Skript und Seite“.
    static let rowHeight: CGFloat = 44
    /// Abstand von der Zeile mit dem Skript zum Text darunter, und zwischen Nebenzeile und Hinweis.
    static let textGap: CGFloat = 12
    static let noteGap: CGFloat = 4
    /// Titel, wenn nichts mehr offen ist oder noch kein Skript da ist.
    static let plainTitle: CGFloat = 31

    /// Größe vor der Schriftgröße des iPhones. `screen` ist die ganze Breite.
    static func size(_ text: String, screen: CGFloat, scale: CGFloat, isCase: Bool = false) -> CGFloat {
        let base: CGFloat
        if isCase {
            base = text.count > 90 ? 23 : 28
        } else if text.count > 90 {
            base = text.count > 160 ? 22 : 26
        } else {
            base = screen >= 410 ? 33 : 31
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

    /// Höhe der Karte auf dem Start: Zählung, Frage, Knopf, Skript, Nebenzeile und Hinweis.
    static func startHeight(_ question: String, line: String, screen: CGFloat, scale: CGFloat) -> CGFloat {
        let width: CGFloat = screen - 2 * Palette.margin
        let count: CGFloat = lineHeight(.subheadline) + 4
        let title: CGFloat = height(question, font: titleFont(size(question, screen: screen, scale: scale), scale), width: width)
        let texts: CGFloat = count + title + textsHeight(line, width: width)
        return texts + frame + rowHeight + gap
    }

    /// Ränder der Karte, der Knopf und der Abstand darüber.
    private static let frame: CGFloat = cardTop + gap + buttonHeight + cardBottom

    /// Höhe der Karte, wenn nichts mehr offen ist.
    static func doneHeight(caption: String?, line: String, screen: CGFloat, scale: CGFloat) -> CGFloat {
        let width: CGFloat = screen - 2 * Palette.margin
        var texts: CGFloat = 6 + height(line, font: .preferredFont(forTextStyle: .body), width: width)
        if let caption {
            let most: CGFloat = 2 * lineHeight(.subheadline)
            texts += 4 + min(height(caption, font: .preferredFont(forTextStyle: .subheadline), width: width), most)
        }
        let title: CGFloat = height(T("today.done"), font: titleFont(plainTitle, scale), width: width)
        texts += title + textsHeight(nil, width: width)
        return texts + frame + rowHeight + gap
    }

    /// Höhe der Karte ohne eigenes Skript, mit zwei Knöpfen.
    static func emptyHeight(screen: CGFloat, scale: CGFloat) -> CGFloat {
        let width: CGFloat = screen - 2 * Palette.margin
        let label: CGFloat = height(T("sample.label"), font: .preferredFont(forTextStyle: .subheadline), width: width) + 4
        let title: CGFloat = height(T("start.empty.title"), font: titleFont(plainTitle, scale), width: width)
        let text: CGFloat = 8 + height(T("start.empty.body"), font: .preferredFont(forTextStyle: .body), width: width)
        // Zweiter Knopf „Beispiel“ samt Abstand: 48.
        let second: CGFloat = 48 + textsHeight(nil, width: width)
        return label + title + text + second + frame
    }

    /// Höhe der Karte beim Lernen, solange die Antwort verdeckt ist.
    static func closedHeight(_ question: String, screen: CGFloat, scale: CGFloat) -> CGFloat {
        let title: CGFloat = height(question, font: titleFont(size(question, screen: screen, scale: scale), scale), width: screen - 2 * Palette.margin)
        return title + frame
    }

    /// Höhe der Karte mit Antwort und Fundstelle, samt den drei Knöpfen darunter.
    static func openHeight(_ card: StudyCard, screen: CGFloat, scale: CGFloat) -> CGFloat {
        let width: CGFloat = screen - 2 * Palette.margin
        let question: CGFloat = height(card.front, font: .preferredFont(forTextStyle: .subheadline), width: width)
        var sum: CGFloat = cardTop + question + 10 + cardBottom + ratingHeight(screen: screen)
        sum += height(LearnView.headline(card.back), font: titleFont(LearnView.answerSize(card.back), scale), width: width)
        if let rest = LearnView.remainder(card.back) { sum += 12 + height(rest, font: .preferredFont(forTextStyle: .body), width: width) }
        // Zeile „Aus deinem Foto“, und „bitte prüfen“ darüber.
        sum += 12 + SourceNote.height(card, width: width)
        if card.needsCheck { sum += 60 }
        return sum
    }

    /// „Wie gut wusstest du es?“ und die drei Knöpfe.
    static func ratingHeight(screen: CGFloat) -> CGFloat {
        // Innen bleibt je Knopf die Breite ohne Rand; ein längeres „in dieser Runde“ braucht dort zwei Zeilen.
        let slot: CGFloat = max(1, (screen - 2 * Palette.margin - 16) / 3 - 24)
        let texts: [String] = [T("learn.next.soon"), T("learn.next.tomorrow"), T("learn.next.days", 30)]
        let note: CGFloat = texts.map { height($0, font: .preferredFont(forTextStyle: .subheadline), width: slot) }.max() ?? 0
        return 110 + min(note, 2 * lineHeight(.subheadline))
    }

    /// Unter der Zeile mit dem Skript, samt Abständen: die Nebenzeile (falls es eine gibt) und der Hinweis „keine Diagnose“.
    static func textsHeight(_ line: String?, width: CGFloat) -> CGFloat {
        let note: CGFloat = textGap + height(T("disclaimer.short"), font: .preferredFont(forTextStyle: .subheadline), width: width)
        guard let line, !line.isEmpty else { return note }
        return note + noteGap + height(line, font: .preferredFont(forTextStyle: .callout), width: width)
    }

    private static func lineHeight(_ style: UIFont.TextStyle) -> CGFloat { UIFont.preferredFont(forTextStyle: style).lineHeight.rounded(.up) }

    static func height(_ text: String, font: UIFont, width: CGFloat) -> CGFloat {
        let box = (text.glued as NSString).boundingRect(with: CGSize(width: max(width, 1), height: .greatestFiniteMagnitude),
                                                        options: [.usesLineFragmentOrigin, .usesFontLeading], attributes: [.font: font], context: nil)
        return box.height.rounded(.up)
    }

    private static func titleFont(_ size: CGFloat, _ scale: CGFloat) -> UIFont {
        UIFont.systemFont(ofSize: size * min(scale, 1.45), weight: .semibold)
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

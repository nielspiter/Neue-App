import CoreGraphics
import Foundation

// Neue Gestaltung des Pults (`LookVariant.bold`): wie breit und hoch die Säulen sind und wo Zahl, Note und Namen liegen. Ohne
// Ansicht, damit es prüfbar ist.

enum PultHint {
    /// Eine andere Säule wurde schon einmal angetippt: „Tippen“ steht dann nicht mehr da.
    static let tappedKey = "pult.columnTapped"
}

/// Bis vier Säulen teilen sich die Breite, die gewählte ist breiter. Mehr rollen seitlich, und die fünfte ist angeschnitten: So sieht
/// man, dass es weitergeht. Keine wird schmaler als ihr längstes Wort; passen sie so nicht nebeneinander, rollen auch weniger.
struct PultColumns: Equatable {
    static let fixed = 4
    /// So viel ist von der fünften Säule zu sehen.
    static let cut: CGFloat = 0.45
    /// So viel breiter ist die gewählte.
    static let wide: CGFloat = 1.45

    let widths: [CGFloat]
    let scrolls: Bool

    /// `needs`: so breit muss jede mindestens sein. `screen`: Breite des Bildschirms. Rollen die Säulen, reichen sie rechts bis an seinen Rand.
    init(needs: [CGFloat], selected: Int?, screen: CGFloat, margin: CGFloat, gap: CGFloat) {
        let weights: [CGFloat] = needs.indices.map { $0 == selected ? Self.wide : 1 }
        let total: CGFloat = needs.reduce(0, +)
        let free: CGFloat = screen - 2 * margin - CGFloat(max(0, needs.count - 1)) * gap
        if needs.count <= Self.fixed, total <= free {
            scrolls = false
            widths = Self.share(free, weights, needs)
            return
        }
        scrolls = true
        let extra: CGFloat = selected == nil ? 0 : Self.wide - 1
        let room: CGFloat = screen - margin - CGFloat(Self.fixed) * gap
        let unit: CGFloat = max(1, room / (CGFloat(Self.fixed) + Self.cut + extra))
        widths = needs.indices.map { max(needs[$0], unit * weights[$0]) }
    }

    /// Teilt `free` nach Gewicht; wer mehr braucht, bekommt es, und die übrigen teilen sich den Rest.
    private static func share(_ free: CGFloat, _ weights: [CGFloat], _ needs: [CGFloat]) -> [CGFloat] {
        var raised: Set<Int> = []
        while true {
            var rest: CGFloat = free
            var weight: CGFloat = 0
            for i in needs.indices {
                if raised.contains(i) { rest -= needs[i] } else { weight += weights[i] }
            }
            guard weight > 0 else { return needs }
            let unit: CGFloat = rest / weight
            if let tight = needs.indices.first(where: { !raised.contains($0) && unit * weights[$0] < needs[$0] - 0.01 }) {
                raised.insert(tight)
            } else {
                return needs.indices.map { raised.contains($0) ? needs[$0] : unit * weights[$0] }
            }
        }
    }
}

/// Eine Säule: so hoch wie ihr Tempo, die Oberkante der Fläche ist das Zieltempo. Zahl, Haken und Name stehen immer darin. Alle Lagen von oben.
struct ColumnPlan: Equatable {
    /// Oberkante der Säule.
    let top: CGFloat
    /// Oberkante der Zahl.
    let figureY: CGFloat
    let figureHeight: CGFloat
    /// Nur beim gewählten Abschnitt. Sie steht auf der Säule; ist darüber kein Platz mehr, darin. Ein sauberer trägt dann nur den Haken.
    let note: CGRect?
    let isNoteInside: Bool
    /// Unter der Zahl: der Haken oder das Wort „Tippen“.
    let markY: CGFloat
    /// Zwischen Zahl und Name ist Platz für „Tippen“.
    let hasHintRoom: Bool

    /// Kleiner wird die Note auf der Säule nicht.
    static let leastNote: CGFloat = 36
    static let markHeight: CGFloat = 26
    static let hintHeight: CGFloat = 42

    static func share(_ bpm: Int, of target: Int) -> CGFloat { min(1, max(0, CGFloat(bpm) / CGFloat(max(1, target)))) }

    static func box(_ figure: CGFloat) -> CGFloat { (figure * 1.05).rounded(.up) }

    /// So hoch muss eine Säule sein, damit ihre Zahl, der Haken und der Name darin stehen.
    static func need(figure: CGFloat, names: CGFloat, isClean: Bool) -> CGFloat {
        8 + box(figure) + 4 + (isClean ? markHeight : 0) + names
    }

    /// Sockel, auf dem alle Säulen gleich stehen. Er ist 0, solange auch die niedrigste ihren Inhalt fasst; sonst wächst er für alle, und
    /// Reihenfolge und Ziellinie stimmen weiter.
    static func base(height: CGFloat, columns: [(share: CGFloat, need: CGFloat)]) -> CGFloat {
        var most: CGFloat = 0
        for column in columns where column.share < 1 {
            let wanted: CGFloat = (column.need - column.share * height) / (1 - column.share)
            most = max(most, wanted)
        }
        return min(most, height)
    }

    init(share: CGFloat, base: CGFloat, size: CGSize, figure: CGFloat, names: CGFloat, note wanted: CGFloat, isSelected: Bool, isClean: Bool) {
        let high: CGFloat = base + share * (size.height - base)
        let edge: CGFloat = max(0, size.height - high)
        let box: CGFloat = Self.box(figure)
        top = edge
        figureHeight = box

        var place: CGRect?
        var isInside = false
        var y: CGFloat = edge + 8
        let fitted: CGFloat = min(wanted, edge - 6)
        if isSelected, fitted >= Self.leastNote {
            let wide: CGFloat = fitted * 20 / 42
            place = CGRect(x: (size.width - wide) / 2, y: edge - fitted, width: wide, height: fitted)
        } else if isSelected, !isClean {
            let tall: CGFloat = Self.leastNote, wide: CGFloat = tall * 20 / 42
            place = CGRect(x: (size.width - wide) / 2, y: edge + 10, width: wide, height: tall)
            isInside = true
            y = edge + 10 + tall + 4
        }
        note = place
        isNoteInside = isInside
        figureY = y
        markY = y + box + 2
        hasHintRoom = markY + Self.hintHeight + names <= size.height
    }
}

/// Name und Takte unten in jeder Säule.
struct ColumnNames: Equatable {
    struct Entry: Equatable {
        let name: String
        /// Leer, wenn der Abschnitt keinen Namen hat: Dann stehen die Takte an seiner Stelle.
        let bars: String
    }

    let entries: [Entry]
    /// Für alle dieselbe Größe, so klein, dass kein Wort bricht.
    let size: CGFloat
    let lines: Int
    /// Mit der Luft darunter.
    let height: CGFloat

    /// Kleiner wird kein Name und keine Taktzahl.
    static let least: CGFloat = 13
    static let barsSize: CGFloat = 13
    /// Breiter wird eine Säule auch für ein sehr langes Wort nicht.
    private static let most: CGFloat = 190

    init(_ sections: [PieceSection], widths: [CGFloat], size wanted: CGFloat = 14) {
        let all: [Entry] = sections.map { Self.entry($0) }
        entries = all
        var fits = true
        for (entry, width) in zip(all, widths) where Self.need(entry, wanted) > width + 0.01 { fits = false }
        let chosen: CGFloat = fits ? wanted : Self.least
        size = chosen
        var rows = 1
        for (entry, width) in zip(all, widths) {
            rows = max(rows, TextFit.lines(entry.name, chosen, width: Self.usable(width)))
        }
        lines = min(3, rows)
        let names: CGFloat = (chosen * 1.27).rounded(.up) * CGFloat(min(3, rows))
        height = names + (all.contains { !$0.bars.isEmpty } ? 17 : 0) + 8
    }

    /// So breit muss die Säule eines Abschnitts sein, damit in Größe `least` kein Wort bricht.
    static func need(_ section: PieceSection) -> CGFloat { min(most, need(entry(section), least)) }

    private static func need(_ entry: Entry, _ size: CGFloat) -> CGFloat {
        var widest: CGFloat = TextFit.width(entry.bars, barsSize, weight: .regular)
        for word in words(entry.name) { widest = max(widest, TextFit.width(word, size)) }
        return widest / 0.94 + 4
    }

    /// Etwas Luft: Ohne sie bricht SwiftUI bei genau gemessener Breite noch im Wort.
    private static func usable(_ width: CGFloat) -> CGFloat { max(1, (width - 4) * 0.94) }

    private static func words(_ name: String) -> [String] {
        name.split(whereSeparator: { $0 == " " || $0 == "-" }).map(String.init)
    }

    static func entry(_ section: PieceSection) -> Entry {
        let bars = section.fromBar == section.toBar ? "\(section.fromBar)" : "\(section.fromBar)–\(section.toBar)"
        let name = section.label.trimmingCharacters(in: .whitespacesAndNewlines)
        // Dieselbe Regel wie in `PieceSection.title`.
        if name.isEmpty || name == section.barsText { return Entry(name: bars, bars: "") }
        return Entry(name: name, bars: bars)
    }
}

/// Die erste Reihe der Noten eines Abschnitts unter den Säulen, groß genug zum Lesen. Nur, wenn die Zeilen sicher erkannt sind und der
/// Ausschnitt wirklich die Takte des Abschnitts zeigt; sonst gibt es keine.
struct NoteStart: Equatable {
    let row: NoteRow
    let caption: String

    /// Kleiner stehen die Linien nicht auseinander; meist sind es zwei Takte in voller Breite.
    static let pitch: CGFloat = 7.5

    init?(_ section: PieceSection, staves: SheetStaves, size: CGSize, hasPage: Bool, width: CGFloat) {
        guard hasPage, section.showsItsBars, staves.isSure else { return nil }
        guard let first = NoteRows.rows([(staves: staves, size: size)], width: width, least: Self.pitch).first else { return nil }
        row = first
        // „Anfang“ nur, wenn alle Takte gezählt sind: Sonst könnte die Zeile früher beginnen.
        let isStart = section.bars > 1 && SheetStaves.knowsBars([staves], expected: section.bars)
        caption = isStart ? T("pult.start.bars", section.fromBar, section.toBar) : section.barsText
    }
}

/// Wie weit es noch ist, in einem Satz aus den echten Zahlen.
enum TempoGap {
    static func text(_ state: SectionState, target: Int) -> String {
        let gap = target - state.currentBpm
        // Das Zieltempo kann nach „sauber“ höher gestellt sein, dann fehlt wieder etwas.
        if gap > 1 { return T("pult.gap", gap, target) }
        if gap == 1 { return T("pult.gap.one", target) }
        return state.status == .clean ? T("practice.fb.clean", target) : T("pult.gap.goal", target)
    }

    /// Die Überschrift des Pults: „Läufe: noch 44 Schläge bis zum Zieltempo“. Ohne Namen stehen die Takte davor.
    static func headline(_ section: PieceSection, target: Int) -> String {
        let label = section.label.trimmingCharacters(in: .whitespacesAndNewlines)
        let name = label.isEmpty ? section.barsText.replacingOccurrences(of: " ", with: "\u{00A0}") : label
        let gap = target - section.state.currentBpm
        if gap > 1 { return T("pult.head.gap", name, gap) }
        if gap == 1 { return T("pult.head.gap.one", name) }
        return section.state.status == .clean ? T("pult.head.clean", name) : T("pult.head.goal", name)
    }

    /// Eine Säule für VoiceOver: „Läufe · Takte 9–16, 76 Schläge pro Minute. Noch 44 Schläge bis zum Zieltempo 120.“
    static func spoken(_ section: PieceSection, target: Int) -> String {
        var parts: [String] = [section.title]
        switch section.state.status {
        case .open: parts.append(T("status.open"))
        case .shaky: break
        case .clean: if section.state.currentBpm < target { parts.append(T("status.clean")) }
        }
        parts.append(T("a11y.bpm", section.state.currentBpm))
        return parts.joined(separator: ", ") + ". " + text(section.state, target: target)
    }
}

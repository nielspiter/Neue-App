import CoreGraphics
import Foundation

// Neue Gestaltung des Pults (`LookVariant.bold`): wie breit und hoch die Säulen sind und wo Zahl, Note und Striche liegen. Ohne
// Ansicht, damit es prüfbar ist.

/// Bis fünf Säulen teilen sich die Breite, mit lesbaren Namen. Mehr rollen seitlich: Zu sehen sind immer vier ganze, keine angeschnitten;
/// dass es weitergeht, sagt „+2“ mit Pfeil rechts daneben (`PultPages`).
struct PultColumns: Equatable {
    static let fixed = 5
    /// Rollen sie, sind so viele zu sehen.
    static let whole = 4
    /// Dann bleibt rechts neben den Säulen so viel frei: mit dem Seitenrand zusammen Platz für „+2“ und den Pfeil in der Größe der Namen.
    static let rail: CGFloat = 24

    let width: CGFloat
    let scrolls: Bool

    /// Fünf Säulen stehen etwas dichter.
    static func gap(_ count: Int, wanted: CGFloat) -> CGFloat { count == fixed ? min(wanted, 8) : wanted }

    /// `screen`: Breite des Bildschirms.
    init(count: Int, screen: CGFloat, margin: CGFloat, gap: CGFloat) {
        scrolls = count > Self.fixed
        let shown = CGFloat(scrolls ? Self.whole : max(1, count))
        let room: CGFloat = screen - 2 * margin - (scrolls ? Self.rail : 0) - (shown - 1) * gap
        width = max(1, room / shown)
    }

    /// Breite der vier sichtbaren Säulen mit ihren Lücken, wenn sie rollen.
    func visible(gap: CGFloat) -> CGFloat { width * CGFloat(Self.whole) + gap * CGFloat(Self.whole - 1) }

    /// Größe der Tempozahlen, für alle gleich: so groß wie gewünscht, in schmalen Säulen so klein, dass die breiteste ganz hineinpasst.
    static func figure(_ bpms: [Int], width: CGFloat, wanted: CGFloat) -> CGFloat {
        let widest: CGFloat = bpms.map { TextFit.width("\($0)", wanted, weight: .regular) }.max() ?? 0
        let usable: CGFloat = width - 4
        return widest > usable ? (wanted * usable / widest).rounded(.down) : wanted
    }
}

/// Welche Säulen zu sehen sind, wenn sie rollen. `start`: die erste sichtbare.
enum PultPages {
    static func last(_ count: Int) -> Int { max(0, count - PultColumns.whole) }
    static func after(_ start: Int, count: Int) -> Int { max(0, count - start - PultColumns.whole) }
    static func next(_ start: Int, count: Int) -> Int { min(last(count), start + PultColumns.whole) }
    static func previous(_ start: Int) -> Int { max(0, start - PultColumns.whole) }

    /// Bleibt stehen, wenn die gewählte schon zu sehen ist, sonst steht eine davor noch mit im Bild.
    static func start(showing index: Int, from start: Int, count: Int) -> Int {
        if index >= start, index < start + PultColumns.whole { return min(start, last(count)) }
        return min(last(count), max(0, index - 1))
    }
}

/// Eine Säule: die Bahn reicht bis zum Zieltempo, gefüllt ist sie so hoch wie ihr Tempo. Alle Lagen von oben.
struct ColumnPlan: Equatable {
    /// Oberkante der Säule.
    let top: CGFloat
    /// Oberkante der Zahl.
    let figureY: CGFloat
    let figureHeight: CGFloat
    /// Oberkante des Hakens, dicht unter der Zahl; nur bei einem sauberen Abschnitt.
    let markY: CGFloat?
    /// Nur beim gewählten Abschnitt. Sie steht auf der Säule; ist darüber kein Platz mehr, darin.
    let note: CGRect?
    let isNoteInside: Bool
    /// Zarte Striche für die Tempostufen, die noch fehlen; nur beim gewählten Abschnitt.
    let lines: [CGFloat]

    /// Kleiner wird die Note auf der Säule nicht.
    static let leastNote: CGFloat = 36
    /// Höhe des Hakens.
    static let mark: CGFloat = 20
    /// Dichter stehen die Striche nicht, sonst wäre es ein Raster.
    static let lineGap: CGFloat = 18

    init(bpm: Int, ladder: TempoLadder, size: CGSize, figure: CGFloat, note wanted: CGFloat, isSelected: Bool, isClean: Bool = false) {
        let target = CGFloat(max(1, ladder.targetBpm))
        let share: CGFloat = min(1, max(0, CGFloat(bpm) / target))
        let high: CGFloat = max(8, size.height * share)
        let edge: CGFloat = max(0, size.height - high)
        let number: CGFloat = figure * 1.05
        // Zahl und Haken gehören zusammen und wandern gemeinsam.
        let box: CGFloat = isClean ? number + Self.mark : number
        // Eine sehr niedrige Säule trägt ihre Zahl obenauf.
        let isFigureInside = high >= box + (isClean ? 12 : 16)
        let foot: CGFloat = isFigureInside ? edge : edge - box - 4
        top = edge
        figureHeight = number

        guard isSelected else {
            let y: CGFloat = isFigureInside ? edge + 8 : foot
            figureY = y
            markY = isClean ? y + number : nil
            note = nil
            isNoteInside = false
            lines = []
            return
        }
        let fitted: CGFloat = min(wanted, foot - 6)
        let isAbove = fitted >= Self.leastNote
        let tall: CGFloat = isAbove ? fitted : min(wanted, 48)
        let wide: CGFloat = tall * 20 / 42
        let noteY: CGFloat = isAbove ? foot - tall : edge + 10
        note = CGRect(x: (size.width - wide) / 2, y: noteY, width: wide, height: tall)
        isNoteInside = !isAbove
        let above: CGFloat = isFigureInside ? edge + 8 : foot
        let y: CGFloat = isAbove ? above : noteY + tall + 4
        figureY = y
        markY = isClean ? y + number : nil

        var shown: [CGFloat] = []
        var last: CGFloat = edge
        for step in ladder.steps where step > bpm && step < ladder.targetBpm {
            let y: CGFloat = size.height * (1 - CGFloat(step) / target)
            guard last - y >= Self.lineGap, y >= Self.lineGap / 2 else { continue }
            shown.append(y)
            last = y
        }
        lines = shown
    }

    /// Stücke eines Strichs, von links nach rechts: Note und Zahl bleiben frei.
    func parts(of line: CGFloat, width: CGFloat) -> [ClosedRange<CGFloat>] {
        guard let note, !isNoteInside, line > note.minY - 5 else { return [0...width] }
        let left: CGFloat = note.minX - 6, right: CGFloat = note.maxX + 6
        // Steht auch die Zahl über der Säule, braucht sie die ganze Breite.
        if figureY < top, line > figureY - 5 { return [] }
        guard left > 8, width - right > 8 else { return [] }
        return [0...left, right...width]
    }
}

/// Was unter einer Säule steht.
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
    let height: CGFloat

    static let least: CGFloat = 11

    init(_ sections: [PieceSection], width: CGFloat, size wanted: CGFloat = 15) {
        // Etwas Luft: Ohne sie bricht SwiftUI bei genau gemessener Breite noch im Wort.
        let usable: CGFloat = width * 0.94
        let full: [Entry] = sections.map { Self.entry($0) }
        // Passt ein Wort auch ganz klein nicht, stehen unter allen Säulen nur die Takte. Den Namen nennt die Zeile darüber.
        let isTooLong: Bool = full.flatMap { Self.words($0.name) }.contains { TextFit.width($0, Self.least) > width + 1 }
        entries = isTooLong ? sections.map { Entry(name: Self.bars($0), bars: "") } : full
        let widest: CGFloat = entries.flatMap { Self.words($0.name) }.map { TextFit.width($0, wanted) }.max() ?? 0
        let fitted: CGFloat = widest > usable ? (wanted * usable / widest * 2).rounded(.down) / 2 : wanted
        let chosen: CGFloat = max(Self.least, fitted)
        size = chosen
        let most: Int = entries.map { TextFit.lines($0.name, chosen, width: usable) }.max() ?? 1
        lines = min(3, most)
        let names: CGFloat = (chosen * 1.27).rounded(.up) * CGFloat(min(3, most))
        height = 5 + names + (entries.contains { !$0.bars.isEmpty } ? 18 : 0)
    }

    private static func words(_ name: String) -> [String] {
        name.split(whereSeparator: { $0 == " " || $0 == "-" }).map(String.init)
    }

    private static func bars(_ section: PieceSection) -> String {
        section.fromBar == section.toBar ? "\(section.fromBar)" : "\(section.fromBar)–\(section.toBar)"
    }

    static func entry(_ section: PieceSection) -> Entry {
        let bars: String = Self.bars(section)
        let name = section.label.trimmingCharacters(in: .whitespacesAndNewlines)
        // Dieselbe Regel wie in `PieceSection.title`.
        if name.isEmpty || name == section.barsText { return Entry(name: bars, bars: "") }
        return Entry(name: name, bars: bars)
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

    /// Der große Satz auf dem Pult. Die Zahl des Ziels steht nur an der Linie über den Säulen.
    static func headline(_ state: SectionState, target: Int) -> String {
        let gap = target - state.currentBpm
        if gap > 1 { return T("pult.short", gap) }
        if gap == 1 { return T("pult.short.one") }
        return state.status == .clean ? T("pult.short.clean") : T("pult.short.goal")
    }

    /// Eine Säule für VoiceOver: „Läufe · Takte 9–16, 76 Schläge pro Minute. Noch 44 Schläge pro Minute bis zum Zieltempo 120.“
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

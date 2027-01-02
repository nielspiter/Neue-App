import PhotoCore
import SwiftUI
import UIKit

// Die Lesung in der neuen Gestaltung (`LookVariant.bold`): Wort unter Wort. Die Handschrift läuft groß über die Seite, unter jedem Wort steht
// das heutige. Hier stehen die Rechnung und die Bausteine; zusammengesetzt wird die Seite in `ReadingView`.

/// Verteilt die Briefzeilen auf Reihen. Reine Rechnung (getestet).
enum WordFlow {
    struct Column: Identifiable {
        let id: String
        let line: ReadLine
        let text: String
        let marks: [WordMark]
        let isOpen: Bool
        let piece: InkPiece
        /// Unterkante der Briefzeile in Bildpunkten des Stücks.
        let base: CGFloat
        /// Mit diesem Wort beginnt die Briefzeile.
        let startsLine: Bool
        /// Punkte je Bildpunkt.
        var scale: CGFloat = 1
        /// Breite des heutigen Worts samt Zeilennummer davor.
        var textWidth: CGFloat = 0
        /// Platz für die Nummer der Briefzeile, die hier beginnt.
        var numberRoom: CGFloat = 0
        /// Linker Rand in der Reihe.
        var x: CGFloat = 0

        var width: CGFloat { piece.width * scale }
        /// Lage zur Unterkante der Zeile, in Punkten.
        var top: CGFloat { (piece.top - base) * scale }
        var bottom: CGFloat { top + piece.height * scale }
    }

    struct Row: Identifiable {
        let id: String
        let columns: [Column]
        /// Vorgelesen wird der ganze Satz bei seiner ersten Reihe; leer bei den übrigen.
        var spoken = ""
        /// Briefzeilen dieses Satzes.
        var lines: [ReadLine] = []
    }

    enum Item: Identifiable {
        case page(Int), row(Row), strip(ReadLine)

        var id: String {
            switch self {
            case .page(let number): return "seite-\(number)"
            case .row(let row): return "reihe-\(row.id)"
            case .strip(let line): return "zeile-\(line.id)"
            }
        }
    }

    /// Kleinster Abstand zweier Schriftzüge und zweier heutiger Wörter.
    static let inkGap: CGFloat = 14
    static let textGap: CGFloat = 12
    /// Mehr Briefzeilen hängen nie in einem Satz zusammen.
    static let maxLines = 4

    /// Die Nummer ist kleiner als das Wort daneben.
    static let numberShare: CGFloat = 0.6
    static let numberGap: CGFloat = 5

    static func numberRoom(_ number: Int, width: (String) -> CGFloat) -> CGFloat { width(String(number)) * numberShare + numberGap }

    /// Alle Teile der Seite in der Reihenfolge des Briefs. `width`: Breite eines heutigen Worts.
    static func items(_ page: PageText, pairs: [String: InkWordStore.Entry], zoom: CGFloat, limit: CGFloat, width: (String) -> CGFloat) -> [Item] {
        var out: [Item] = []
        var run: [Column] = []
        func flush() {
            for sentence in sentences(run) {
                for row in rows(sentence, limit: limit) { out.append(.row(row)) }
            }
            run = []
        }
        var number = 0
        for line in page.reading.lines {
            if line.page != number {
                flush()
                number = line.page
                if page.reading.pageCount > 1 { out.append(.page(number)) }
            }
            if let entry = pairs[line.id], let row = WordPairs.whole(line, in: page), let own = columns(row, entry, zoom: zoom, limit: limit, width: width) {
                run += own
            } else {
                flush()
                out.append(.strip(line))
            }
        }
        flush()
        return out
    }

    private static func columns(_ row: WordRow, _ entry: InkWordStore.Entry, zoom: CGFloat, limit: CGFloat, width: (String) -> CGFloat) -> [Column]? {
        guard let pieces = entry.pieces, pieces.count == entry.groups.count, entry.groups.last?.upperBound == row.words.count else { return nil }
        var out: [Column] = []
        for (index, group) in entry.groups.enumerated() {
            let words = WordPairs.joined(Array(row.words[group]))
            let piece = pieces[index]
            var column = Column(id: "\(row.line.id)-\(index)", line: row.line, text: words.text, marks: words.marks, isOpen: words.isOpen, piece: piece,
                                base: entry.base, startsLine: index == 0)
            // Eine sehr breite Gruppe wird kleiner, bis sie ganz hinpasst.
            let usual: CGFloat = zoom * limit / max(1, piece.full)
            column.scale = min(usual, limit / max(1, piece.width))
            column.numberRoom = index == 0 ? numberRoom(row.line.line, width: width) : 0
            column.textWidth = width(words.text) + column.numberRoom
            out.append(column)
        }
        return out
    }

    /// Nach einem Satzende beginnt eine neue Reihe, ebenso nach vier Briefzeilen ohne Satzende.
    static func sentences(_ columns: [Column]) -> [[Column]] {
        var out: [[Column]] = []
        var lines = 0
        for column in columns {
            let last = out.last?.last
            if column.startsLine { lines += 1 }
            let isNew = last.map { endsSentence($0.text) } ?? true
            if isNew || (column.startsLine && lines > maxLines) {
                out.append([column])
                lines = 1
            } else {
                out[out.count - 1].append(column)
            }
        }
        return out
    }

    /// Kürzel („Dr.“, „F.“) und Zahlen („6.“) beenden keinen Satz.
    static func endsSentence(_ text: String) -> Bool {
        guard let word = Words.tokens(text.replacingOccurrences(of: " " + DoubtSign.sign, with: "")).last, let end = word.last else { return false }
        if "!?".contains(end) { return true }
        let bare = Words.bare(word)
        return end == "." && bare.count > 2 && !bare.allSatisfy(\.isNumber)
    }

    private static func rows(_ sentence: [Column], limit: CGFloat) -> [Row] {
        guard let first = sentence.first else { return [] }
        let ink: [CGFloat] = sentence.map(\.width), text: [CGFloat] = sentence.map { min($0.textWidth, limit) }
        var out: [Row] = flow(ink: ink, text: text, limit: limit).map { slots in
            let own: [Column] = slots.map { slot in
                var column = sentence[slot.index]
                column.x = slot.x
                return column
            }
            return Row(id: own.first?.id ?? first.id, columns: own)
        }
        guard !out.isEmpty else { return [] }
        out[0].spoken = sentence.map { $0.text.replacingOccurrences(of: " " + DoubtSign.sign, with: "") }.joined(separator: " ")
        for column in sentence where !out[0].lines.contains(where: { $0.id == column.line.id }) { out[0].lines.append(column.line) }
        return out
    }

    /// Verteilt Spalten auf Reihen. Handschrift und heutiges Wort beginnen am selben Rand.
    static func flow(ink: [CGFloat], text: [CGFloat], limit: CGFloat) -> [[(index: Int, x: CGFloat)]] {
        var out: [[(index: Int, x: CGFloat)]] = []
        var inkEnd: CGFloat = 0, textEnd: CGFloat = 0
        for index in ink.indices where index < text.count {
            let start: CGFloat = max(inkEnd + inkGap, textEnd + textGap)
            let wide: CGFloat = max(ink[index], text[index])
            let fits = !out.isEmpty && start + wide <= limit + 0.5
            let x: CGFloat = fits ? start : 0
            if fits { out[out.count - 1].append((index: index, x: x)) } else { out.append([(index: index, x: x)]) }
            inkEnd = x + ink[index]
            textEnd = x + text[index]
        }
        return out
    }

    /// Vergrößerung der Handschrift gegenüber der ganzen Zeile auf dem Bildschirm: etwas breiter als der Text darunter, aber nie unscharf groß.
    static func zoom(_ entry: InkWordStore.Entry, row: WordRow, limit: CGFloat, width: (String) -> CGFloat) -> CGFloat {
        let pieces = entry.pieces ?? []
        let ink: CGFloat = pieces.reduce(0) { $0 + $1.width / max(1, $1.full) } * limit
        let text: CGFloat = row.words.reduce(0) { $0 + width($1.text) }
        return zoom(ink: ink, text: text, limit: limit)
    }

    static func zoom(ink: CGFloat, text: CGFloat, limit: CGFloat) -> CGFloat {
        guard ink > 0 else { return 2 }
        let ratio: CGFloat = limit < 350 ? 1.5 : 1.65
        return min(2.4, max(1.2, ratio * text / ink))
    }
}

/// Eine Reihe: Handschrift, darunter dieselben Wörter heute. Unsichere sind oben und unten gepunktet, ein Tipp zeigt ihre Lesarten.
struct WordUnder: View {
    let row: WordFlow.Row
    let font: UIFont
    let limit: CGFloat
    let onWord: (UncertainWord, ReadLine) -> Void
    let onEdit: (ReadLine) -> Void

    var body: some View {
        let top: CGFloat = row.columns.map(\.top).min() ?? 0
        let bottom: CGFloat = row.columns.map(\.bottom).max() ?? 1
        ZStack(alignment: .topLeading) {
            ForEach(row.columns) { column in
                word(column, top: top, band: max(1, bottom - top)).padding(.leading, column.x)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, StyleMetrics.margin)
    }

    private func word(_ column: WordFlow.Column, top: CGFloat, band: CGFloat) -> some View {
        let width: CGFloat = max(1, column.width), height: CGFloat = max(1, column.piece.height * column.scale)
        return VStack(alignment: .leading, spacing: 4) {
            Image(uiImage: column.piece.image).renderingMode(.template).resizable().interpolation(.high)
                .foregroundStyle(Ink.text)
                .frame(width: width, height: height)
                .offset(y: column.top - top)
                .frame(width: width, height: band, alignment: .topLeading)
                .background { if column.isOpen { Ink.unsure.opacity(0.16) } }
                .overlay(alignment: .bottom) {
                    if column.isOpen { DotLine().stroke(Ink.unsure, style: DotLine.style).frame(height: 2) }
                }
            label(column)
        }
        .contentShape(Rectangle())
        .onTapGesture { if let word = doubt(column) { onWord(word, column.line) } }
        .onLongPressGesture(minimumDuration: 0.45) { onEdit(column.line) }
    }

    /// Das unsichere oder schon entschiedene Wort dieser Spalte.
    private func doubt(_ column: WordFlow.Column) -> UncertainWord? {
        if let mark = column.marks.first(where: \.isOpen) ?? column.marks.first { return mark.word }
        return column.isOpen ? column.line.uncertainWords.first : nil
    }

    /// Beginnt hier eine Briefzeile, steht klein ihre Nummer davor: Eine Briefzeile läuft oft über zwei Reihen oder beginnt mitten in einer.
    private func label(_ column: WordFlow.Column) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: WordFlow.numberGap) {
            if column.startsLine { LineNumber(line: column.line, font: font) }
            words(column)
        }
    }

    @ViewBuilder private func words(_ column: WordFlow.Column) -> some View {
        if column.textWidth <= limit {
            MarkedLineText(text: column.text, marks: column.marks, font: Font(font), isSingle: true)
        } else {
            let room: CGFloat = limit - column.numberRoom
            MarkedLineText(text: column.text, marks: column.marks, font: Font(Self.fitting(column.text, limit: room))).frame(width: room, alignment: .leading)
        }
    }

    // MARK: Schrift

    private static let size: CGFloat = 23

    static func font() -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: .medium)
        return UIFontMetrics(forTextStyle: .title2).scaledFont(for: base, maximumPointSize: Typo.largest(size))
    }

    /// Breite mit etwas Luft, damit nie ein Wort im Wort bricht.
    static func width(_ text: String, _ font: UIFont) -> CGFloat {
        let shown = Words.shown(text) as NSString
        let own: CGFloat = shown.size(withAttributes: [.font: font]).width
        return (own * 1.06).rounded(.up)
    }

    /// Kleiner, wenn das längste Wort sonst nicht in eine Reihe passt.
    static func fitting(_ text: String, limit: CGFloat) -> UIFont {
        let font = Self.font()
        let most: CGFloat = Words.tokens(Words.shown(text)).map { width($0, font) }.max() ?? 0
        return most > limit ? font.withSize(font.pointSize * limit / most) : font
    }
}

/// Kleine Nummer vor dem ersten Wort einer Briefzeile. Sie zählt wie „Zeile 1 bis 2 von 14“ oben.
struct LineNumber: View {
    let line: ReadLine
    let font: UIFont

    var body: some View {
        Text(verbatim: "\(line.line)")
            .font(Font(font.withSize(font.pointSize * WordFlow.numberShare))).monospacedDigit()
            .foregroundStyle(Ink.muted)
            .lineLimit(1).fixedSize()
    }
}

/// „Zeile 1 bis 2 von 14“: was beim Lesen gerade dasteht. Eigenes Objekt, damit beim Rollen nur diese Angabe neu gezeichnet wird.
@MainActor
@Observable
final class WordSight {
    private(set) var text = ""

    /// Nur solange die Angabe selbst zu sehen ist.
    func update(_ snapshot: ScrollSnapshot, fold: CGFloat, lines: [ReadLine]) {
        guard snapshot.offset < 160, let place = Self.place(snapshot.frames, fold: fold, lines: lines) else { return }
        let new = HomeView.place(from: place.first, to: place.last, in: lines)
        if new != text { text = new }
    }

    /// Erste und letzte Briefzeile derselben Seite, die in ganz sichtbaren Reihen beginnen.
    static func place(_ frames: [LineFrame], fold: CGFloat, lines: [ReadLine]) -> (first: ReadLine, last: ReadLine)? {
        let seen = Set(frames.filter { $0.top >= -1 && $0.bottom <= fold + 1 }.map(\.id))
        let own = lines.filter { seen.contains($0.id) }
        guard let first = own.first, let last = own.last(where: { $0.page == first.page }) else { return nil }
        return (first, last)
    }
}

/// Name des Briefs und, bei Wort unter Wort, die Zeilen, die gerade dastehen.
struct WordCaption: View {
    let title: String
    let sight: WordSight?

    var body: some View {
        let place: String = sight?.text ?? ""
        Group {
            if place.isEmpty {
                name
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) { Text(title).fixedSize(); Spacer(minLength: 0); Text(place).fixedSize() }
                    VStack(alignment: .leading, spacing: 2) { name; Text(place).fixedSize(horizontal: false, vertical: true) }
                }
            }
        }
        .font(Typo.small.monospacedDigit()).foregroundStyle(Ink.muted)
    }

    private var name: some View { Text(title).fixedSize(horizontal: false, vertical: true) }
}

/// Eine Stelle, die der Nutzer noch prüfen soll.
struct PageCheck: Identifiable {
    let id: String
    let line: ReadLine
    /// Unsicheres Wort; `nil`: Lücke oder eine Zeile, die als Ganzes unsicher ist.
    var word: UncertainWord?
    let title: String

    /// Zuerst die Wörter, dann die Lücken, dann ganze Zeilen.
    static func all(in page: PageText) -> [PageCheck] {
        let lines = page.reading.lines
        var out: [PageCheck] = []
        for line in lines {
            for word in page.openWords(line) {
                let title = page.name(of: word, in: line, .modern).map { T("check.word", $0) } ?? PageText.doubtNote(line)
                out.append(PageCheck(id: "wort-\(PageText.key(line, word))", line: line, word: word, title: title))
            }
        }
        for line in lines where Words.gaps(in: page.original(line)) > 0 {
            out.append(PageCheck(id: "stelle-\(line.id)", line: line, title: T("check.gap")))
        }
        for line in page.doubtfulLines { out.append(PageCheck(id: "zeile-\(line.id)", line: line, title: PageText.doubtNote(line))) }
        return out
    }
}

/// „Heister“ prüfen, Zeile 8. Gibt es mehr, stehen alle in einer Auswahl daneben.
struct CheckCard<Clip: View>: View {
    let checks: [PageCheck]
    let place: (ReadLine) -> String
    let onOpen: (PageCheck) -> Void
    @ViewBuilder let clip: () -> Clip

    var body: some View {
        if let next = checks.first {
            HStack(spacing: 0) {
                Button { onOpen(next) } label: { label(next).contentShape(Rectangle()) }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(next.title), \(place(next.line))")
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAction { onOpen(next) }
                if checks.count > 1 { more }
            }
            .foregroundStyle(Ink.unsureText)
            .background(Ink.unsure.opacity(0.12), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private func label(_ next: PageCheck) -> some View {
        let title = Text(next.title).font(Typo.bold(17, .headline))
        let line = Text(place(next.line)).font(Typo.small)
        return HStack(spacing: 8) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) { clip(); title.fixedSize(); Spacer(minLength: 0); line.fixedSize() }
                HStack(spacing: 12) {
                    clip()
                    VStack(alignment: .leading, spacing: 0) { title.fixedSize(); line.fixedSize() }
                    Spacer(minLength: 0)
                }
                VStack(alignment: .leading, spacing: 0) { title; line }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            Image(systemName: "chevron.right").font(Typo.bold(13, .headline))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
        .frame(minHeight: 52)
    }

    private var more: some View {
        Menu {
            ForEach(checks) { item in
                Button("\(item.title), \(place(item.line))") { onOpen(item) }
            }
        } label: {
            HStack(spacing: 6) {
                Text(T("check.more", checks.count - 1)).font(Typo.bold(15, .subheadline)).fixedSize()
                Image(systemName: "chevron.up.chevron.down").font(Typo.bold(11, .callout))
            }
            .padding(.horizontal, 14)
            .frame(minHeight: 52)
            .overlay(alignment: .leading) { Ink.unsure.opacity(0.3).frame(width: 1).padding(.vertical, 12) }
            .contentShape(Rectangle())
        }
        .accessibilityLabel("\(T("check.all")), \(T("check.more", checks.count - 1))")
    }
}

/// Teil unter den Wörtern: ein eigener Block mit Seitenrand.
struct ExtraBlock: ViewModifier {
    func body(content: Content) -> some View {
        content.padding(.horizontal, StyleMetrics.margin)
            .frame(maxWidth: .infinity, alignment: .leading)
            .layoutValue(key: FoldGap.self, value: FoldGap(usual: 28))
    }
}

/// Ein frisches Ergebnis legt seine Zeilen nacheinander hin.
struct LaidOut: ViewModifier {
    let isDown: Bool
    func body(content: Content) -> some View { content.opacity(isDown ? 1 : 0).offset(y: isDown ? 0 : 14) }
}

/// Vorgelesen wird der ganze Satz bei seiner ersten Reihe, nicht Wort für Wort.
struct SpokenRow: ViewModifier {
    let row: WordFlow.Row
    let page: PageText
    let onWord: (UncertainWord, ReadLine) -> Void
    let onEdit: (ReadLine) -> Void

    func body(content: Content) -> some View {
        if row.spoken.isEmpty {
            content.accessibilityHidden(true)
        } else {
            content.modifier(SpokenLines(lines: row.lines, text: Words.shown(row.spoken), page: page, onWord: onWord, onEdit: onEdit))
        }
    }
}

struct SpokenLines: ViewModifier {
    let lines: [ReadLine]
    let text: String
    let page: PageText
    let onWord: (UncertainWord, ReadLine) -> Void
    let onEdit: (ReadLine) -> Void

    func body(content: Content) -> some View {
        content.accessibilityElement(children: .ignore)
            .accessibilityLabel(spoken)
            .accessibilityActions {
                ForEach(lines) { line in Button("\(T("line.edit")) \(line.line)") { onEdit(line) } }
                ForEach(words) { item in Button(T("word.a11y.open", item.word.text)) { onWord(item.word, item.line) } }
            }
    }

    private var words: [WordFocus] {
        lines.flatMap { line in (page.openWords(line) + page.decidedWords(line)).map { WordFocus(line: line, word: $0) } }
    }

    private var spoken: String {
        var parts = [T("reading.a11y.line", lines.first?.line ?? 1, text)]
        let open: [String] = lines.flatMap { page.openWords($0).map(\.text) }
        if !open.isEmpty { parts.append(T("reading.a11y.unsure", open.joined(separator: ", "))) }
        parts += page.doubtNotes(for: lines.filter(page.isDoubtful), language: nil)
        return parts.joined(separator: " ")
    }
}

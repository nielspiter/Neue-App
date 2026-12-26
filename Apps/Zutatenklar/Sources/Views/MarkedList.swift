import SwiftUI
import UIKit

/// Der Leuchtstift: gelesene Zutaten als Fließtext, Auffälliges mit EINEM Strich je Zutat und Zeile angestrichen. Am Ende des
/// Strichs steht, was offen ist („woher?“, „strittig“). Dieselbe Ansicht in groß (Ergebnis) und klein (Start, Verlauf, Lexikon).
struct MarkedText<Detail: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let words: [MarkedWord]
    var size: CGFloat = 23
    var line: CGFloat = 39
    /// Farbe des nicht angestrichenen Textes.
    var tint = ZKStyle.ink
    /// Ende der Liste fehlt: Der Text läuft unscharf aus.
    var fades = false
    /// Nicht gezeigte Zutaten der Kurzform.
    var rest = 0
    /// Ergebnisseite: „strittig“ ohne eigenen Strich, als graues Feld oder als weißes Feld im Strich der Zutat.
    var quietDisputed = false
    var selected: Int?
    /// `nil` = nur zum Lesen.
    var onTap: ((Int) -> Void)?
    @ViewBuilder let detail: (Int) -> Detail

    @State private var drawn = false

    private var em: CGFloat { ZKStyle.scaled(size) }
    private var lineHeight: CGFloat { ZKStyle.scaled(line) }
    private var visible: Bool { drawn || reduceMotion }

    var body: some View {
        if onTap == nil {
            text
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(spoken)
        } else {
            text
        }
    }

    private var spoken: String {
        var parts = words.filter(\.isFirst).map(\.spoken)
        if rest > 0 { parts.append(T("mark.more", rest)) }
        if fades { parts.append(T("result.word.incomplete")) }
        return parts.joined(separator: ", ")
    }

    private var text: some View {
        MarkedListLayout(lineHeight: lineHeight, space: em * 0.25) {
            ForEach(words) { word in
                piece(word)
                    .layoutValue(key: MarkedSlot.self, value: MarkedSlot.Value(owner: word.owner, sticks: word.sticks))
                if let field = word.field {
                    fieldPiece(word, field)
                        .layoutValue(key: MarkedSlot.self, value: MarkedSlot.Value(owner: word.owner, sticks: true, gap: em * 0.3))
                }
            }
            if fades { cut }
            if rest > 0 {
                Text(T("mark.more", rest)).font(.system(size: em)).foregroundStyle(ZKStyle.mute).frame(minHeight: lineHeight)
            }
            if let selected, words.contains(where: { $0.owner == selected }) {
                detail(selected)
                    .transition(.opacity)
                    .layoutValue(key: MarkedSlot.self, value: MarkedSlot.Value(owner: selected, isDetail: true))
            }
        }
        .backgroundPreferenceValue(StrokeAnchorKey.self) { anchors in
            GeometryReader { geo in strokes(StrokeRow.rows(anchors.map { (run: $0.run, verdict: $0.verdict, rect: geo[$0.bounds]) }, em: em)) }
        }
        .onAppear { drawn = true }
    }

    private func strokes(_ rows: [StrokeRow]) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach(rows) { row in
                MarkerBand(verdict: row.verdict, progress: visible ? 1 : 0)
                    .animation(reduceMotion ? nil : .easeOut(duration: 0.2).delay(0.2 * Double(min(row.id, 10))), value: drawn)
                    .frame(width: row.rect.width, height: row.rect.height)
                    .offset(x: row.rect.minX, y: row.rect.minY)
            }
        }
        .accessibilityHidden(true)
    }

    // MARK: Stücke

    private func piece(_ word: MarkedWord) -> some View {
        tappable(word, hidden: !word.isFirst) {
            HStack(spacing: 0) {
                if !word.lead.isEmpty { Text(word.lead).padding(.trailing, word.marked ? em * 0.12 : 0) }
                Text(word.text)
                    .fontWeight(word.marked ? .semibold : .regular)
                    .foregroundStyle(word.marked ? ZKStyle.onMark : tint)
                    .lineLimit(1).minimumScaleFactor(0.4)
                    .underline(selected == word.owner && !word.marked, color: ZKStyle.mute)
                    .anchorPreference(key: StrokeAnchorKey.self, value: .bounds) {
                        word.marked ? [StrokeAnchor(run: word.run, verdict: word.verdict, bounds: $0)] : []
                    }
                if word.field == nil, !word.tail.isEmpty { tail(word) }
            }
        }
    }

    /// In kleiner Schrift endet der Strich vor dem Zusatz: Rund um ein weißes Feld bliebe dort nur ein haarfeiner Farbrand.
    private var hasGap: Bool { size > 20 }

    /// „strittig“ steht außer auf der Ergebnisseite (`quietDisputed`) gelb angestrichen da, auch hinter einer Zutat ohne Strich (Aroma). Ist die Zutat rot, beginnt
    /// für das Wort ein eigener Strich. Ein weißes Feld hat nur, was noch fehlt („woher?“).
    private func disputedPiece(_ word: MarkedWord, _ field: String) -> some View {
        let joins = word.marked && word.verdict == .unclear
        let run = joins ? word.run : word.run + 500
        return tappable(word, hidden: true) {
            HStack(spacing: 0) {
                Text(field)
                    .font(.system(size: em * 0.82, weight: .medium))
                    .foregroundStyle(ZKStyle.onMark)
                    .lineLimit(1).minimumScaleFactor(0.5)
                    .anchorPreference(key: StrokeAnchorKey.self, value: .bounds) {
                        [StrokeAnchor(run: run, verdict: .unclear, bounds: $0)]
                    }
                if !word.tail.isEmpty { Text(word.tail).padding(.leading, em * 0.13) }
            }
        }
    }

    @ViewBuilder
    private func fieldPiece(_ word: MarkedWord, _ field: String) -> some View {
        if !quietDisputed, field == T("mark.disputed") {
            disputedPiece(word, field)
        } else {
            gapPiece(word, field)
        }
    }

    private func gapPiece(_ word: MarkedWord, _ field: String) -> some View {
        let plain = word.marked && !hasGap
        return tappable(word, hidden: true) {
            HStack(spacing: 0) {
                Text(field)
                    .font(.system(size: em * 0.82, weight: .medium))
                    .foregroundStyle(ZKStyle.ink)
                    .lineLimit(1).minimumScaleFactor(0.5)
                    .padding(.horizontal, plain ? 0 : em * 0.26)
                    .background(plain ? Color.clear : (word.marked ? ZKStyle.page : ZKStyle.soft), in: RoundedRectangle(cornerRadius: em * 0.2, style: .continuous))
                    .opacity(visible ? 1 : 0)
                    .animation(reduceMotion ? nil : .easeOut(duration: 0.15).delay(0.2), value: drawn)
                    .anchorPreference(key: StrokeAnchorKey.self, value: .bounds) {
                        word.marked && hasGap ? [StrokeAnchor(run: word.run, verdict: word.verdict, bounds: $0)] : []
                    }
                // Der Strich endet unten schräg: Das Satzzeichen steht dort dicht am Zusatz.
                if !word.tail.isEmpty { Text(word.tail).padding(.leading, word.marked ? em * 0.05 : 0) }
            }
        }
    }

    private func tail(_ word: MarkedWord) -> some View {
        Text(word.tail).padding(.leading, word.marked ? em * 0.13 : 0)
    }

    @ViewBuilder
    private func tappable<Label: View>(_ word: MarkedWord, hidden: Bool, @ViewBuilder label: () -> Label) -> some View {
        let content = label().font(.system(size: em)).foregroundStyle(tint).frame(minHeight: lineHeight).contentShape(Rectangle())
        if let onTap {
            Button { onTap(word.owner) } label: { content }
                .buttonStyle(.plain)
                // Für VoiceOver ist jede Zutat ein Element: Das erste Wort spricht für alle.
                .accessibilityHidden(hidden)
                .accessibilityLabel(word.spoken)
                .accessibilityHint(T("result.tap.hint"))
                .accessibilityAddTraits(selected == word.owner ? .isSelected : [])
        } else {
            content
        }
    }

    private var cut: some View {
        HStack(spacing: em * 0.3) {
            Capsule().fill(ZKStyle.quiet).frame(width: em * 3, height: em * 0.5)
            Capsule().fill(ZKStyle.quiet).frame(width: em * 2, height: em * 0.5).opacity(0.45)
        }
        .blur(radius: em * 0.16)
        .frame(minHeight: lineHeight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("result.word.incomplete"))
    }
}

extension MarkedText where Detail == EmptyView {
    /// Nur zum Lesen, ohne Erklärung.
    init(words: [MarkedWord], size: CGFloat = 23, line: CGFloat = 39, tint: Color = ZKStyle.ink, fades: Bool = false, rest: Int = 0) {
        self.init(words: words, size: size, line: line, tint: tint, fades: fades, rest: rest, selected: nil, onTap: nil,
                  detail: { _ in EmptyView() })
    }

    /// Kurzform für Start und Verlauf: Auffälliges zuerst, dann, was in zwei Zeilen passt, der Rest als Zahl.
    init(short results: [IngredientResult], incomplete: Bool, size: CGFloat = 15, line: CGFloat = 24, tint: Color = ZKStyle.mute,
         budget: Int = 58) {
        let pick = MarkedShort.pick(results, budget: budget)
        self.init(words: MarkedWord.split(pick.items, closing: ""), size: size, line: line, tint: tint,
                  fades: incomplete, rest: incomplete ? 0 : pick.rest)
    }
}

extension Verdict {
    /// Farbe des Leuchtstifts und seines dichteren Endes.
    var stroke: Color {
        switch self {
        case .fits: return ZKStyle.calm
        case .unclear: return ZKStyle.unclear
        case .conflicts: return ZKStyle.conflicts
        }
    }

    var strokeEnd: Color {
        switch self {
        case .fits: return ZKStyle.calmEnd
        case .unclear: return ZKStyle.unclearEnd
        case .conflicts: return ZKStyle.conflictsEnd
        }
    }
}

/// Ein Wort der gelesenen Liste mit der Zutat, zu der es gehört.
struct MarkedWord: Identifiable, Equatable {
    let id: Int
    let owner: Int
    /// Klammer oder Anführungszeichen vor dem Strich.
    var lead = ""
    let text: String
    /// Satzzeichen hinter dem Strich.
    var tail = ""
    var isFirst = false
    var isLast = false
    var verdict = Verdict.fits
    var marked = false
    /// Zusammenhängender Strich: Wörter mit gleicher Nummer teilen sich je Zeile eine Form.
    var run = 0
    var field: String?
    /// Bleibt möglichst in der Zeile des vorigen Wortes.
    var sticks = false
    var spoken = ""

    static func split(_ results: [IngredientResult], closing: String = ".") -> [MarkedWord] {
        var words: [MarkedWord] = []
        for (position, item) in results.enumerated() {
            let printed = item.ingredient.printed.isEmpty ? item.ingredient.name : item.ingredient.printed
            let end = position == results.count - 1 ? closing : ","
            let flagged = item.worst == .fits ? nil : item.flagged
            let parts: [PrintedWord]
            if flagged != nil {
                parts = PrintedWord.split(printed)
            } else {
                parts = printed.split(whereSeparator: \.isWhitespace).map { PrintedWord(text: String($0), segment: 0) }
            }
            func isMarked(_ part: PrintedWord) -> Bool {
                item.worst != .fits && (flagged?.contains(part.segment) ?? true)
            }
            // Das Wort in der Lücke steht hinter dem letzten Strich der Zutat, ohne Strich hinter dem letzten Wort.
            let fieldAt = parts.lastIndex(where: isMarked) ?? parts.count - 1
            let spoken = "\(item.displayName): \(item.worst.word)" + (item.field.map { ", \($0)" } ?? "")
            for (n, part) in parts.enumerated() {
                let last = n == parts.count - 1
                words.append(MarkedWord(
                    id: words.count, owner: item.index, lead: part.lead, text: part.text,
                    tail: part.trail + (last ? end : ""), isFirst: n == 0, isLast: last,
                    verdict: item.worst, marked: isMarked(part), run: position * 1000 + part.segment,
                    field: n == fieldAt ? item.field : nil,
                    sticks: n > 0 && (printed.count < 16 || parts[n - 1].text.hasSuffix("-")),
                    spoken: spoken))
            }
        }
        return words
    }

    /// Ein Satz mit einem angestrichenen Ausdruck (Frage an den Hersteller).
    static func sentence(_ text: String, mark: String?) -> [MarkedWord] {
        let range = mark.flatMap { text.range(of: $0, options: .caseInsensitive) }
        var words: [MarkedWord] = []
        func add(_ part: Substring, marked: Bool) {
            for token in part.split(whereSeparator: \.isWhitespace) {
                words.append(MarkedWord(id: words.count, owner: 0, text: String(token), verdict: marked ? .unclear : .fits, marked: marked, run: 1))
            }
        }
        guard let range else {
            add(text[...], marked: false)
            return finish(words, spoken: text)
        }
        // Zeichen, die ohne Leerzeichen am Ausdruck hängen („, ?), stehen außerhalb des Strichs direkt daran.
        var before = text[..<range.lowerBound]
        var after = text[range.upperBound...]
        let lead = PrintedWord.ending(before) { !$0.isWhitespace }
        let tail = String(after.prefix(while: { !$0.isWhitespace }))
        before = before.dropLast(lead.count)
        after = after.dropFirst(tail.count)
        add(before, marked: false)
        let first = words.count
        add(text[range], marked: true)
        if first < words.count {
            words[first].lead = lead
            words[words.count - 1].tail = tail
        }
        add(after, marked: false)
        return finish(words, spoken: text)
    }

    private static func finish(_ words: [MarkedWord], spoken: String) -> [MarkedWord] {
        var words = words
        guard !words.isEmpty else { return words }
        words[0].isFirst = true
        words[0].spoken = spoken
        words[words.count - 1].isLast = true
        return words
    }

    /// Ein einzelner Name (Lexikon, Beispiele), angestrichen je nach Stufe.
    static func name(_ text: String, verdict: Verdict, field: String?, owner: Int = 0, tail: String = "") -> [MarkedWord] {
        let parts = text.split(whereSeparator: \.isWhitespace).map(String.init)
        return parts.enumerated().map { n, part in
            let last = n == parts.count - 1
            return MarkedWord(id: owner * 1000 + n, owner: owner, text: part, tail: last ? tail : "", isFirst: n == 0, isLast: last,
                              verdict: verdict, marked: verdict != .fits, run: owner, field: last ? field : nil,
                              sticks: n > 0 && (text.count < 16 || parts[n - 1].hasSuffix("-")),
                              spoken: "\(text): \(verdict.word)" + (field.map { ", \($0)" } ?? ""))
        }
    }

    /// Der wievielte Strich eine auffällige Zutat ist (Schlüssel: `IngredientResult.index`).
    static func strokeOrder(_ results: [IngredientResult]) -> [Int: Int] {
        var order: [Int: Int] = [:]
        for item in results where item.worst != .fits { order[item.index] = order.count }
        return order
    }
}

/// Auswahl für die Kurzform. Reine Rechenlogik, getestet.
enum MarkedShort {
    /// Auffälliges zuerst (Schlimmstes vorn, höchstens drei), dann Übriges, solange es in etwa zwei Zeilen passt.
    static func pick(_ results: [IngredientResult], marks: Int = 3, budget: Int = 58) -> (items: [IngredientResult], rest: Int) {
        let flagged = results.filter { $0.worst != .fits }
        let sorted = flagged.filter { $0.worst == .conflicts } + flagged.filter { $0.worst == .unclear }
        var items = Array(sorted.prefix(marks))
        var length = items.reduce(0) { $0 + $1.ingredient.printed.count + 9 }
        if sorted.count <= marks {
            for item in results where item.worst == .fits {
                let more = item.ingredient.printed.count + (item.field?.count ?? 0) + 2
                if length + more > budget { break }
                length += more
                items.append(item)
            }
        }
        // Eine einzelne sehr lange Zutat: lieber zeigen als eine leere Zeile.
        if items.isEmpty, let first = results.first { items = [first] }
        return (items, results.count - items.count)
    }
}

// MARK: - Strich

struct StrokeAnchor {
    let run: Int
    let verdict: Verdict
    let bounds: Anchor<CGRect>
}

struct StrokeAnchorKey: PreferenceKey {
    static let defaultValue: [StrokeAnchor] = []
    static func reduce(value: inout [StrokeAnchor], nextValue: () -> [StrokeAnchor]) { value += nextValue() }
}

/// Ein Strich: eine Zutat (oder ein Teil davon) in einer Zeile.
struct StrokeRow: Identifiable, Equatable {
    let id: Int
    let run: Int
    let verdict: Verdict
    var rect: CGRect

    /// Fasst die Wörter eines Strichs je Zeile zu einer Form zusammen, mit etwas Überstand an beiden Enden.
    static func rows(_ words: [(run: Int, verdict: Verdict, rect: CGRect)], em: CGFloat) -> [StrokeRow] {
        var rows: [StrokeRow] = []
        for word in words {
            if let index = rows.lastIndex(where: { $0.run == word.run && abs($0.rect.midY - word.rect.midY) < em * 0.5 }) {
                rows[index].rect = rows[index].rect.union(word.rect)
            } else {
                rows.append(StrokeRow(id: rows.count, run: word.run, verdict: word.verdict, rect: word.rect))
            }
        }
        for index in rows.indices {
            let rect = rows[index].rect
            let height = em * 1.22
            rows[index].rect = CGRect(x: rect.minX - em * 0.12, y: rect.midY - height / 2, width: rect.width + em * 0.24, height: height)
        }
        return rows
    }
}

/// Strich mit schrägen Enden und dichterem Ende, wo der Stift abgesetzt wurde.
struct MarkerBand: View {
    let verdict: Verdict
    var progress: CGFloat = 1

    var body: some View {
        ZStack {
            MarkerStroke(progress: progress).fill(verdict.stroke)
            MarkerStroke(progress: 1, onlyEnd: true).fill(verdict.strokeEnd).opacity(progress < 1 ? 0 : 0.6)
        }
        .accessibilityHidden(true)
    }
}

/// Form des Strichs; `progress` lässt ihn von links nach rechts entstehen.
struct MarkerStroke: Shape {
    var progress: CGFloat
    /// Nur das letzte Stück (die dichtere Stelle).
    var onlyEnd = false
    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        guard progress > 0, rect.width > 0 else { return Path() }
        let em = rect.height / 1.22
        let lean = em * 0.13
        let bend = min(em * 0.045, 2)
        let right = rect.minX + rect.width * progress
        let left = onlyEnd ? max(rect.minX, right - min(em * 0.24, rect.width / 4)) : rect.minX
        let top = rect.minY + 1
        let bottom = rect.maxY - 1
        var path = Path()
        path.move(to: CGPoint(x: left + lean, y: top + bend * 0.5))
        if onlyEnd {
            path.addLine(to: CGPoint(x: right, y: top + bend * 0.3))
            path.addLine(to: CGPoint(x: right - lean, y: bottom))
            path.addLine(to: CGPoint(x: left, y: bottom))
        } else {
            path.addQuadCurve(to: CGPoint(x: right, y: top + bend * 0.3), control: CGPoint(x: (left * 2 + right) / 3, y: top - bend * 0.5))
            path.addLine(to: CGPoint(x: right - lean, y: bottom - bend * 0.3))
            path.addQuadCurve(to: CGPoint(x: left, y: bottom - bend * 0.2), control: CGPoint(x: (left + right * 2) / 3, y: bottom + bend * 0.5))
        }
        path.closeSubpath()
        return path
    }
}

// MARK: - Großes Wort

/// Eine Zutat riesig, der Strich beginnt am Bildschirmrand, darunter die offene Frage in der Lücke.
struct MarkerHero: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let title: String
    let field: String?
    let verdict: Verdict
    var size: CGFloat = 62
    var largest: CGFloat = 84

    @State private var drawn = false

    var body: some View {
        let width = ZKStyle.contentWidth - 16
        let font = ZKStyle.fitting([title, field ?? ""].joined(separator: " "), size: title.count > 18 ? size * 0.62 : size, largest: largest, width: width)
        let lines = HeroLines.wrap(title, size: font, width: width)
        VStack(alignment: .leading, spacing: font * 0.05) {
            ForEach(Array(lines.enumerated()), id: \.offset) { number, line in
                Text(line)
                    .foregroundStyle(ZKStyle.onMark)
                    .modifier(HeroStroke(verdict: verdict, font: font, progress: progress, animation: animation(number)))
            }
            if let field, field == T("mark.disputed") {
                // „strittig“ gelb, wie in Verlauf und Einkaufsliste.
                Text(field)
                    .foregroundStyle(ZKStyle.onMark)
                    .modifier(HeroStroke(verdict: .unclear, font: font, progress: progress, animation: animation(lines.count)))
            } else if let field {
                Text(field)
                    .foregroundStyle(ZKStyle.ink)
                    .padding(.horizontal, font * 0.12)
                    .background(ZKStyle.page, in: RoundedRectangle(cornerRadius: font * 0.12, style: .continuous))
                    .padding(.leading, -font * 0.12)
                    .modifier(HeroStroke(verdict: verdict, font: font, progress: progress, animation: animation(lines.count)))
            }
        }
        .font(.system(size: font, weight: .semibold))
        .tracking(-font * 0.035)
        .lineLimit(1)
        .onAppear { drawn = true }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([title, verdict.word, field ?? ""].filter { !$0.isEmpty }.joined(separator: ", "))
    }

    private var progress: CGFloat { drawn || reduceMotion ? 1 : 0 }
    private func animation(_ number: Int) -> Animation? {
        reduceMotion ? nil : .easeOut(duration: 0.2).delay(0.2 * Double(number))
    }
}

private struct HeroStroke: ViewModifier {
    let verdict: Verdict
    let font: CGFloat
    let progress: CGFloat
    let animation: Animation?

    func body(content: Content) -> some View {
        content
            .padding(.trailing, font * 0.2)
            .frame(height: font * 1.28)
            .background {
                MarkerBand(verdict: verdict, progress: progress)
                    .padding(.leading, -(ZKStyle.margin + 12))
                    .animation(animation, value: progress)
            }
    }
}

/// Zeilen für große Wörter: so viele Wörter je Zeile, wie hineinpassen.
enum HeroLines {
    static func wrap(_ text: String, size: CGFloat, width: CGFloat) -> [String] {
        let font = UIFont.systemFont(ofSize: size, weight: .semibold)
        var lines: [String] = []
        for word in text.split(whereSeparator: \.isWhitespace).map(String.init) {
            if let last = lines.last {
                let longer = "\(last) \(word)"
                if (longer as NSString).size(withAttributes: [.font: font]).width <= width {
                    lines[lines.count - 1] = longer
                    continue
                }
            }
            lines.append(word)
        }
        return lines
    }
}

/// Das Urteil als großes Wort im Strich mit eigenem Zeichen; der Strich ist grau, wenn nichts Fragliches gefunden wurde.
struct VerdictHeadline: View {
    let verdict: Verdict
    let text: String

    var body: some View {
        let width = ZKStyle.contentWidth
        let long = text.count > 22
        let size = ZKStyle.fitting(text, size: long ? 34 : 46, largest: long ? 48 : 64, width: width * 0.8)
        let ink = verdict == .fits ? ZKStyle.ink : ZKStyle.onMark
        let lines = HeroLines.wrap(text, size: size, width: width * 0.8)
        let symbol = Image(systemName: verdict.symbol)
            .symbolRenderingMode(.palette)
            .foregroundStyle(verdict == .fits ? ZKStyle.page : verdict.stroke, verdict == .fits ? ZKStyle.ink : ZKStyle.onMark)
            .font(.system(size: size * 0.8))
        VStack(alignment: .leading, spacing: 2) {
            ForEach(Array(lines.enumerated()), id: \.offset) { number, line in
                HStack(spacing: size * 0.22) {
                    if number == 0 { symbol }
                    Text(line).foregroundStyle(ink)
                }
                .modifier(HeroStroke(verdict: verdict, font: size, progress: 1, animation: nil))
            }
        }
        .lineLimit(1)
        .font(.system(size: size, weight: .semibold))
        .tracking(-size * 0.03)
        .accessibilityElement(children: .ignore)
    }
}

// MARK: - Umbruch

struct MarkedSlot: LayoutValueKey {
    struct Value: Equatable {
        var owner: Int
        var isDetail = false
        /// Bleibt möglichst in der Zeile des vorigen Stücks.
        var sticks = false
        /// Eigener Abstand zum vorigen Stück; `nil` = ein Leerzeichen.
        var gap: CGFloat?
    }
    static let defaultValue = Value(owner: -1)
}

/// Fließtext aus einzelnen Wörtern. Die Erklärung (`isDetail`) steht in voller Breite unter der letzten Zeile ihrer Zutat.
struct MarkedListLayout: Layout {
    let lineHeight: CGFloat
    let space: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions(by: CGSize(width: 350, height: 0)).width
        let result = arrange(width: width, subviews: subviews)
        return CGSize(width: proposal.width == nil || width.isInfinite ? result.used : width, height: result.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let frames = arrange(width: bounds.width, subviews: subviews).frames
        for (index, frame) in frames.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY), anchor: .topLeading,
                                  proposal: ProposedViewSize(width: frame.width, height: frame.height))
        }
    }

    private func arrange(width: CGFloat, subviews: Subviews) -> (frames: [CGRect], height: CGFloat, used: CGFloat) {
        var frames = [CGRect](repeating: .zero, count: subviews.count)
        let slots = subviews.map { $0[MarkedSlot.self] }
        let flow = subviews.indices.filter { !slots[$0].isDetail }
        let sizes = subviews.indices.map { index -> CGSize in
            slots[index].isDetail ? .zero : subviews[index].sizeThatFits(ProposedViewSize(width: width, height: nil))
        }
        var rows: [[Int]] = [[]]
        var lastRow: [Int: Int] = [:]
        var x: CGFloat = 0
        var used: CGFloat = 0
        for (position, index) in flow.enumerated() {
            let gap = x > 0 ? (slots[index].gap ?? space) : 0
            var need = gap + sizes[index].width
            if !slots[index].sticks {
                // Was zusammengehört, kommt gemeinsam in die nächste Zeile, wenn es dort hineinpasst.
                var chain = sizes[index].width
                for next in flow[(position + 1)...] {
                    guard slots[next].sticks else { break }
                    chain += (slots[next].gap ?? space) + sizes[next].width
                }
                if chain <= width { need = gap + chain }
            }
            var start = x + gap
            if x > 0, x + need > width + 0.5 {
                rows.append([])
                start = 0
            }
            frames[index] = CGRect(x: start, y: 0, width: min(sizes[index].width, width), height: max(sizes[index].height, lineHeight))
            x = start + frames[index].width
            used = max(used, x)
            rows[rows.count - 1].append(index)
            lastRow[slots[index].owner] = rows.count - 1
        }
        let detail = subviews.indices.first { slots[$0].isDetail }
        var y: CGFloat = 0
        for (number, row) in rows.enumerated() {
            for index in row { frames[index].origin.y = y }
            y += row.map { frames[$0].height }.max() ?? 0
            if let detail, lastRow[slots[detail].owner] == number {
                let size = subviews[detail].sizeThatFits(ProposedViewSize(width: width, height: nil))
                frames[detail] = CGRect(x: 0, y: y + 8, width: width, height: size.height)
                y += size.height + 20
            }
        }
        return (frames, y, used)
    }
}

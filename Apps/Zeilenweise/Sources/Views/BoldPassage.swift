import SwiftUI
import UIKit
import PhotoCore

/// Der Satz, an dem es weitergeht, in der neuen Gestaltung (`LookVariant.bold`): die Handschrift groß als dunkle Tinte, unter jedem Wort das
/// heutige. Ein Tipp zeigt dazu die Zeilen aus dem Foto. Lassen sich die Wörter nicht sicher zuordnen, steht `classic` da.
struct BoldPassage<Classic: View>: View {
    let source: PageSource
    let passage: Passage
    let rows: [WordRow]
    /// Höhe des sichtbaren Teils der Seite; die Seite selbst hat den Koordinatenraum `space`.
    let fold: CGFloat
    /// Kleines iPhone: Der Satz steht enger, damit unter „Weiterlesen“ Luft bis zum Knopf bleibt.
    var isTight = false
    let onOpen: () -> Void
    @ViewBuilder let classic: () -> Classic
    @State private var loaded: (key: String, rows: [InkRow]?)?
    /// Es dauert länger: Bis die Wörter da sind, steht der bisherige Aufbau, nie ein leerer Platz.
    @State private var isSlow = false
    @State private var showsPaper = false
    /// Oberkante dieses Teils auf der Seite.
    @State private var top: CGFloat = 0

    static var space: String { "lesen" }

    private var key: String {
        let parts: [String] = rows.map { row in
            let words: String = row.words.map(\.text).joined(separator: " ")
            return "\(CutStore.key(source, [row.line]))|\(row.shown.lowerBound)-\(row.shown.upperBound)|\(words)"
        }
        return parts.joined(separator: "\n")
    }

    var body: some View {
        let ready = loaded?.key == key ? loaded : nil
        VStack(alignment: .leading, spacing: 0) {
            if let found = ready?.rows {
                page(found)
            } else if ready != nil || isSlow {
                classic()
            } else {
                Color.clear.frame(height: 420).accessibilityHidden(true)
            }
        }
        .background {
            GeometryReader { geo in
                let now: CGFloat = geo.frame(in: .named(Self.space)).minY
                Color.clear
                    .onAppear { top = now }
                    .onChange(of: now) { _, new in top = new }
            }
        }
        .task(id: key) { await load(key) }
    }

    private func load(_ key: String) async {
        if ScreenshotSupport.showsPaper { showsPaper = true }
        guard loaded?.key != key else { return }
        isSlow = false
        let clock = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(600))
            if !Task.isCancelled { isSlow = true }
        }
        defer { clock.cancel() }
        let made = await InkWordStore.load(rows, of: source)
        guard !Task.isCancelled else { return }
        loaded = (key, made)
    }

    private func page(_ found: [InkRow]) -> some View {
        let shown = source.page.preview(passage.text, of: passage.window, language: nil)
        let lines = following
        return FoldBlocks(fold: fold - top) {
            VStack(alignment: .leading, spacing: 0) {
                InkWords(source: source, rows: found, showsPaper: showsPaper, isTight: isTight)
                    .contentShape(Rectangle())
                    .onTapGesture { toggle() }
                    // Vorgelesen wird der ganze Satz, nicht Wort für Wort.
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(shown.text)
                    .overlay(alignment: .topTrailing) { photoButton }
                if !shown.note.isEmpty { note(shown.note).padding(.horizontal, StyleMetrics.margin).padding(.top, 8) }
            }
            bar.padding(.horizontal, StyleMetrics.margin)
                .layoutValue(key: FoldGap.self, value: FoldGap(usual: 10, least: 2, most: 26))
            // Die zwei Zeilen danach, ganz und kleiner.
            ForEach(lines) { line in
                VStack(alignment: .leading, spacing: 0) {
                    if line.id == lines.first?.id { Hairline().padding(.horizontal, StyleMetrics.margin) }
                    nextRow(line).padding(.top, line.id == lines.first?.id ? 22 : 0)
                }
                .layoutValue(key: FoldGap.self, value: line.id == lines.first?.id ? Self.firstGap : Self.nextGap)
            }
        }
    }

    private static var firstGap: FoldGap { FoldGap(usual: 14, least: 8, most: 48) }
    private static var nextGap: FoldGap { FoldGap(usual: 30, least: 16, most: 64) }

    private func toggle() {
        Haptics.tick()
        withAnimation(.easeInOut(duration: 0.2)) { showsPaper.toggle() }
    }

    private func note(_ text: String) -> some View {
        Text(text).font(Typo.tiny).foregroundStyle(Ink.unsureText).fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Unter dem Satz

    private var bar: some View {
        let place = Text(HomeView.place(of: passage, in: source.page.reading.lines)).font(Typo.small).foregroundStyle(Ink.muted)
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) {
                place.fixedSize()
                Spacer(minLength: 4)
                forward.fixedSize()
            }
            VStack(alignment: .leading, spacing: 4) {
                place.fixedSize(horizontal: false, vertical: true)
                forward
            }
        }
    }

    private var forward: some View {
        Button(action: onOpen) { ForwardLabel(title: T("home.continue")) }.buttonStyle(.plain)
    }

    /// Dasselbe wie der Tipp auf die Handschrift, mit Worten: rechts neben der ersten Zeilennummer.
    private var photoButton: some View {
        Button { toggle() } label: {
            HStack(spacing: 6) {
                Image(systemName: "photo").font(Typo.medium(14, .subheadline)).accessibilityHidden(true)
                Text(showsPaper ? T("home.photo.hide") : T("home.photo.show")).font(Typo.medium(15, .subheadline))
            }
            .foregroundStyle(Ink.accentText)
            .lineLimit(1)
            .padding(.horizontal, StyleMetrics.margin)
            .frame(height: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // Die Schrift steht auf der Höhe der Zeilennummer, die Tippfläche reicht darüber hinaus.
        .alignmentGuide(.top) { $0[VerticalAlignment.center] - 8 }
    }

    private var following: [ReadLine] {
        let own = source.page.reading.lines.filter { $0.page == passage.line.page }
        guard let last = own.firstIndex(where: { $0.id == passage.window.last?.id }) else { return [] }
        return Array(own.dropFirst(last + 1).prefix(2))
    }

    private func nextRow(_ line: ReadLine) -> some View {
        let shown = source.page.preview(source.page.modern(line), of: [line], language: nil)
        return VStack(alignment: .leading, spacing: 6) {
            Text(T("line.number", line.line)).font(Typo.tiny).foregroundStyle(Ink.muted).padding(.horizontal, StyleMetrics.margin)
            InkStrip(source: source, line: line, showsPaper: showsPaper)
            VStack(alignment: .leading, spacing: 2) {
                FittedLine(text: shown.text)
                if !shown.note.isEmpty { note(shown.note) }
            }
            .padding(.horizontal, StyleMetrics.margin)
        }
    }
}

/// Handschrift und heutige Wörter in gemeinsamen Spalten, je Briefzeile mit ihrer Nummer.
/// Passt eine Briefzeile auch etwas kleiner nicht nebeneinander, läuft sie in einer zweiten Reihe weiter.
private struct InkWords: View {
    /// Neu messen, wenn sich die Schriftgröße ändert.
    @Environment(\.dynamicTypeSize) private var typeSize
    let source: PageSource
    let rows: [InkRow]
    let showsPaper: Bool
    let isTight: Bool

    private static let size: CGFloat = 24
    /// Etwas kleinerer Text, wenn eine Briefzeile sonst in eine zweite Reihe liefe.
    private static let steps: [CGFloat] = [1, 0.92, 0.85]

    private struct Fit {
        let font: UIFont
        let zoom: CGFloat
        let limit: CGFloat
    }

    private func fitted() -> Fit {
        let limit: CGFloat = StyleMetrics.contentWidth
        let base = Self.font()
        let fonts: [UIFont] = Self.steps.map { base.withSize(base.pointSize * $0) }
        let ink: [[CGFloat]] = rows.map { row in row.columns.map { limit * $0.piece.width / max(1, $0.piece.full) } }
        let texts: [[[CGFloat]]] = fonts.map { font in
            rows.map { row in row.columns.map { Self.width($0.text, font) } }
        }
        let found = WordPairs.fit(ink: ink, texts: texts, limit: limit)
        return Fit(font: fonts[found.size], zoom: found.zoom, limit: limit)
    }

    var body: some View {
        let _ = typeSize
        let fit = fitted()
        VStack(alignment: .leading, spacing: isTight ? 10 : 18) {
            ForEach(rows) { row in
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("line.number", row.line.line)).font(Typo.tiny).foregroundStyle(Ink.muted).padding(.horizontal, StyleMetrics.margin)
                    if showsPaper { SourceBand(source: source, lines: [row.line]).padding(.vertical, 6) }
                    words(row, fit).padding(.horizontal, StyleMetrics.margin)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    static func font() -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: .medium)
        return UIFontMetrics(forTextStyle: .title1).scaledFont(for: base, maximumPointSize: Typo.largest(size))
    }

    static func width(_ text: String, _ font: UIFont) -> CGFloat {
        let shown = Words.shown(text) as NSString
        return shown.size(withAttributes: [.font: font]).width.rounded(.up) + 1
    }

    /// Alle Spalten einer Briefzeile stehen auf derselben Linie.
    private func words(_ row: InkRow, _ fit: Fit) -> some View {
        let columns: [WordColumn] = row.columns
        let top: CGFloat = columns.map(\.piece.top).min() ?? 0
        let bottom: CGFloat = columns.map { $0.piece.top + $0.piece.height }.max() ?? 1
        let text: [CGFloat] = columns.map { Self.width($0.text, fit.font) }
        let scales: [CGFloat] = columns.map { fit.zoom * fit.limit / max(1, $0.piece.full) }
        let ink: [CGFloat] = columns.indices.map { index in
            let wide: CGFloat = columns[index].piece.width * scales[index]
            return wide * WordPairs.squeeze(ink: wide, text: text[index])
        }
        let stops: [Int] = columns.indices.dropFirst().filter { Self.endsSentence(columns[$0 - 1].text) }
        let lines = WordPairs.lines(ink: ink, text: text.map { min($0, fit.limit) }, limit: fit.limit, stops: stops)
        return VStack(alignment: .leading, spacing: isTight ? 10 : 14) {
            ForEach(lines.indices, id: \.self) { line in
                ZStack(alignment: .topLeading) {
                    ForEach(lines[line], id: \.index) { slot in
                        InkColumn(column: columns[slot.index], slot: slot, scale: scales[slot.index], top: top, bottom: bottom,
                                  limit: fit.limit, font: fit.font, textWidth: text[slot.index])
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private static func endsSentence(_ text: String) -> Bool { text.last.map { ".!?".contains($0) } ?? false }
}

private struct InkColumn: View {
    let column: WordColumn
    let slot: WordPairs.Slot
    /// Punkte je Bildpunkt.
    let scale: CGFloat
    /// Oberste und unterste Tinte der ganzen Reihe, in Bildpunkten.
    let top: CGFloat
    let bottom: CGFloat
    let limit: CGFloat
    let font: UIFont
    let textWidth: CGFloat

    var body: some View {
        let squeeze = WordPairs.squeeze(ink: column.piece.width * scale, text: textWidth)
        let own: CGFloat = scale * squeeze
        let band: CGFloat = max(1, (bottom - top) * scale)
        let width: CGFloat = max(1, column.piece.width * own), height: CGFloat = max(1, column.piece.height * own)
        let shift: CGFloat = band * (1 - squeeze) + (column.piece.top - top) * own
        VStack(alignment: .leading, spacing: 4) {
            Image(uiImage: column.piece.image).renderingMode(.template).resizable().interpolation(.high)
                .foregroundStyle(Ink.text)
                .frame(width: width, height: height)
                .offset(y: shift)
                .frame(width: width, height: band, alignment: .topLeading)
                .background { if column.isOpen { Ink.unsure.opacity(0.16) } }
                .overlay(alignment: .bottom) {
                    if column.isOpen { DotLine().stroke(Ink.unsure, style: DotLine.style).frame(height: 2) }
                }
                .padding(.leading, slot.ink)
            label.padding(.leading, slot.text)
        }
        .fixedSize(horizontal: true, vertical: true)
    }

    /// Ein einzelnes langes Wort wird kleiner, bis es ganz passt; mehrere Wörter brechen um.
    @ViewBuilder private var label: some View {
        if textWidth <= limit {
            MarkedLineText(text: column.text, marks: column.marks, font: Font(font), isSingle: true)
        } else if column.text.contains(" ") {
            MarkedLineText(text: column.text, marks: column.marks, font: Font(font)).frame(width: limit, alignment: .leading)
        } else {
            let fitted = font.withSize(font.pointSize * limit / textWidth)
            MarkedLineText(text: column.text, marks: column.marks, font: Font(fitted), isSingle: true)
        }
    }
}

/// Abstand über einem Block von „Lesen“: üblich, mindestens und höchstens.
struct FoldGap: Equatable, LayoutValueKey {
    static let defaultValue = FoldGap(usual: 0)

    let usual: CGFloat
    let least: CGFloat
    let most: CGFloat

    init(usual: CGFloat, least: CGFloat? = nil, most: CGFloat? = nil) {
        self.usual = usual
        self.least = least ?? usual
        self.most = most ?? usual
    }
}

/// Blöcke untereinander. Was der feste Knopf unten anschneiden würde, beginnt erst darunter: Keine Zeile steht halb da. Fehlt für eine Zeile
/// nur wenig, rücken die Blöcke enger zusammen; bleibt darüber Platz, verteilt er sich auf die Abstände statt als Leere über dem Knopf.
struct FoldBlocks: Layout {
    /// Unterkante des sichtbaren Teils, ab der Oberkante dieser Blöcke.
    let fold: CGFloat
    /// Luft bis zur festen Leiste, in der Lesung etwas weniger als über einem einzelnen Knopf.
    var luft: CGFloat = FoldBlocks.edge

    /// So viel Luft bleibt mindestens bis zum Knopf.
    static let edge: CGFloat = 16
    /// Der Satz und „Weiterlesen“ gehören zusammen und stehen immer oben.
    static let head = 2

    /// Obere Kanten der Blöcke und die ganze Höhe. Reine Rechnung (getestet).
    static func arranged(_ heights: [CGFloat], gaps: [FoldGap], fold: CGFloat, luft: CGFloat = FoldBlocks.edge) -> (tops: [CGFloat], height: CGFloat) {
        let room: CGFloat = fold - luft
        // So viele Blöcke stehen ganz im ersten Bild, notfalls enger.
        var count = min(head, heights.count)
        var tight: CGFloat = 0
        for index in 0..<count { tight += gaps[index].least + heights[index] }
        while count < heights.count, tight + gaps[count].least + heights[count] <= room {
            tight += gaps[count].least + heights[count]
            count += 1
        }
        let shown = shownGaps(Array(gaps.prefix(count)), blocks: heights.prefix(count).reduce(0, +), room: room)
        var tops: [CGFloat] = []
        var bottom: CGFloat = 0
        for (index, height) in heights.enumerated() {
            if index < count {
                bottom += shown[index]
            } else if index == count {
                bottom = max(bottom, fold) + gaps[index].usual
            } else {
                bottom += gaps[index].usual
            }
            tops.append(bottom)
            bottom += height
        }
        return (tops, bottom)
    }

    /// Verteilt, was gegenüber den üblichen Abständen fehlt oder übrig ist, nach dem Spielraum jedes Abstands.
    private static func shownGaps(_ gaps: [FoldGap], blocks: CGFloat, room: CGFloat) -> [CGFloat] {
        let usual: CGFloat = gaps.map(\.usual).reduce(0, +)
        let free: CGFloat = room - blocks - usual
        if free < 0 {
            let give: CGFloat = usual - gaps.map(\.least).reduce(0, +)
            let share: CGFloat = give > 0 ? min(1, -free / give) : 0
            return gaps.map { $0.usual - ($0.usual - $0.least) * share }
        }
        // Ohne weitere Zeile rückt „Weiterlesen“ nicht an den Knopf heran: Dann bleibt der Platz darunter.
        guard gaps.count > head else { return gaps.map(\.usual) }
        let take: CGFloat = gaps.map(\.most).reduce(0, +) - usual
        let share: CGFloat = take > 0 ? min(1, free / take) : 0
        return gaps.map { $0.usual + ($0.most - $0.usual) * share }
    }

    private func arranged(_ width: CGFloat, _ subviews: Subviews) -> (tops: [CGFloat], height: CGFloat) {
        let heights: [CGFloat] = subviews.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
        let gaps: [FoldGap] = subviews.map { $0[FoldGap.self] }
        return Self.arranged(heights, gaps: gaps, fold: fold, luft: luft)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width: CGFloat = proposal.width ?? 375
        return CGSize(width: width, height: arranged(width, subviews).height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let tops = arranged(bounds.width, subviews).tops
        for (index, subview) in subviews.enumerated() {
            let corner = CGPoint(x: bounds.minX, y: bounds.minY + tops[index])
            subview.place(at: corner, anchor: .topLeading, proposal: ProposedViewSize(width: bounds.width, height: nil))
        }
    }
}

/// Eine ganze Briefzeile als Tinte, wie in der Lesung; auf Wunsch und wenn sie sich nicht sauber abhebt, als Ausschnitt aus dem Foto.
private struct InkStrip: View {
    let source: PageSource
    let line: ReadLine
    let showsPaper: Bool
    @State private var cut: LineCut?
    @State private var ink: InkLine?
    @State private var isReady = false

    var body: some View {
        LineStrip(cut: cut, aspect: cut?.aspect ?? 11, ink: showsPaper ? nil : ink, isWaiting: !isReady, isActive: true, spots: [], onSpot: { _ in })
            .task(id: CutStore.key(source, [line])) {
                let made = await CutStore.cut(source, [line])
                let clean = await CutStore.clean(source, line)
                guard !Task.isCancelled else { return }
                cut = made
                ink = clean
                isReady = true
            }
    }
}

import SwiftUI
import UIKit
import PhotoCore

/// Der Satz, an dem es weitergeht, in der neuen Gestaltung (`LookVariant.bold`): die Handschrift groß als dunkle Tinte, unter jedem Wort das
/// heutige. Ein Tipp zeigt dazu die Zeilen aus dem Foto. Lassen sich die Wörter nicht sicher zuordnen, steht `classic` da.
struct BoldPassage<Classic: View>: View {
    let source: PageSource
    let passage: Passage
    let rows: [WordRow]
    let onOpen: () -> Void
    @ViewBuilder let classic: () -> Classic
    @State private var loaded: (key: String, rows: [InkRow]?)?
    /// Es dauert länger: Bis die Wörter da sind, steht der bisherige Aufbau, nie ein leerer Platz.
    @State private var isSlow = false
    @State private var showsPaper = false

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
        return VStack(alignment: .leading, spacing: 0) {
            InkWords(source: source, rows: found, showsPaper: showsPaper)
                .contentShape(Rectangle())
                .onTapGesture { toggle() }
                // Vorgelesen wird der ganze Satz, nicht Wort für Wort.
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(shown.text)
                .accessibilityAction(named: T("photo.strips.on")) { toggle() }
            if !shown.note.isEmpty { note(shown.note).padding(.horizontal, StyleMetrics.margin).padding(.top, 8) }
            bar.padding(.horizontal, StyleMetrics.margin).padding(.top, 10)
            next
        }
    }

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
                photoButton
                forward.fixedSize()
            }
            VStack(alignment: .leading, spacing: 4) {
                place.fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 10) {
                    forward
                    Spacer(minLength: 4)
                    photoButton
                }
            }
        }
    }

    private var forward: some View {
        Button(action: onOpen) { ForwardLabel(title: T("home.continue")) }.buttonStyle(.plain)
    }

    /// Dasselbe wie der Tipp auf die Handschrift, sichtbar.
    private var photoButton: some View {
        Button { toggle() } label: { RoundSymbol(symbol: showsPaper ? "photo.fill" : "photo") }
            .buttonStyle(.plain)
            .accessibilityLabel(T("photo.strips.on"))
            .accessibilityAddTraits(showsPaper ? .isSelected : [])
    }

    /// Die zwei Zeilen danach, ganz und kleiner.
    @ViewBuilder private var next: some View {
        let lines = following
        if !lines.isEmpty {
            Hairline().padding(.horizontal, StyleMetrics.margin).padding(.top, 14)
            VStack(alignment: .leading, spacing: 30) {
                ForEach(lines) { line in nextRow(line) }
            }
            .padding(.top, 22)
        }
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
/// Passt eine Briefzeile nicht nebeneinander, läuft sie in einer zweiten Reihe weiter.
private struct InkWords: View {
    /// Neu messen, wenn sich die Schriftgröße ändert.
    @Environment(\.dynamicTypeSize) private var typeSize
    let source: PageSource
    let rows: [InkRow]
    let showsPaper: Bool

    private static let size: CGFloat = 24

    var body: some View {
        let _ = typeSize
        let limit = StyleMetrics.contentWidth
        let font = Self.font()
        let columns: [WordColumn] = rows.flatMap(\.columns)
        let ink: [CGFloat] = columns.map { limit * $0.piece.width / max(1, $0.piece.full) }
        let text: [CGFloat] = columns.map { Self.width($0.text, font) }
        let zoom = WordPairs.zoom(ink: ink, text: text, limit: limit)
        VStack(alignment: .leading, spacing: 18) {
            ForEach(rows) { row in
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("line.number", row.line.line)).font(Typo.tiny).foregroundStyle(Ink.muted).padding(.horizontal, StyleMetrics.margin)
                    if showsPaper { SourceBand(source: source, lines: [row.line]).padding(.vertical, 6) }
                    words(row, limit: limit, zoom: zoom, font: font).padding(.horizontal, StyleMetrics.margin)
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
    private func words(_ row: InkRow, limit: CGFloat, zoom: CGFloat, font: UIFont) -> some View {
        let top: CGFloat = row.columns.map(\.piece.top).min() ?? 0
        let bottom: CGFloat = row.columns.map { $0.piece.top + $0.piece.height }.max() ?? 1
        return WordFlow(gap: 14, rowGap: 14) {
            ForEach(row.columns.indices, id: \.self) { index in
                let column = row.columns[index]
                let scale: CGFloat = zoom * limit / max(1, column.piece.full)
                InkColumn(column: column, scale: scale, top: top, bottom: bottom, limit: limit, font: font, textWidth: Self.width(column.text, font))
            }
        }
    }
}

private struct InkColumn: View {
    let column: WordColumn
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
            label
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

/// Spalten nebeneinander mit festem Abstand; was nicht mehr ganz passt, beginnt in der nächsten Reihe.
private struct WordFlow: Layout {
    let gap: CGFloat
    let rowGap: CGFloat

    private func arranged(_ limit: CGFloat, _ subviews: Subviews) -> (sizes: [CGSize], rows: [Range<Int>]) {
        let sizes: [CGSize] = subviews.map { $0.sizeThatFits(.unspecified) }
        return (sizes, WordPairs.flow(sizes.map(\.width), limit: limit, gap: gap))
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let limit: CGFloat = proposal.width ?? 335
        let found = arranged(limit, subviews)
        var height: CGFloat = 0
        for row in found.rows { height += found.sizes[row].map(\.height).max() ?? 0 }
        height += rowGap * CGFloat(max(0, found.rows.count - 1))
        return CGSize(width: limit, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let found = arranged(bounds.width, subviews)
        var y: CGFloat = bounds.minY
        for row in found.rows {
            var x: CGFloat = bounds.minX
            for index in row {
                subviews[index].place(at: CGPoint(x: x, y: y), anchor: .topLeading, proposal: .unspecified)
                x += found.sizes[index].width + gap
            }
            y += (found.sizes[row].map(\.height).max() ?? 0) + rowGap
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

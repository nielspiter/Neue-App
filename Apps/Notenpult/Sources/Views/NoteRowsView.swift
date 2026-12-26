import SwiftUI

/// Fragt den Ton zwanzigmal in der Sekunde, welcher Takt klingt. Der Inhalt hängt nur an der Antwort, nicht daran, dass die Uhr
/// weiterläuft: Schon das erste Bild stimmt.
struct BarWatch<Content: View>: View {
    @Environment(Metronome.self) private var metronome
    /// Volle Takte seit „Start“; `nil`, wenn nichts klickt.
    @ViewBuilder let content: (Int?) -> Content

    var body: some View {
        if metronome.isRunning {
            TimelineView(.periodic(from: .now, by: 0.05)) { _ in content(metronome.moment?.bar ?? 0) }
        } else {
            content(nil)
        }
    }
}

/// Die Noten beim Üben im Hochformat: wenige Takte je Reihe, groß genug für das Pult. Läuft der Klick und ist jeder Takt sicher
/// erkannt, liegt ein blauer Strich unter dem, der gerade dran ist, und die Reihen rücken von selbst weiter; sonst mit einem Wisch.
struct NoteRowsView: View {
    let pictures: [SheetPicture]
    let rows: [NoteRow]
    let width: CGFloat
    /// So hoch darf es werden, samt den Punkten für weitere Seiten.
    let limit: CGFloat
    /// Der laufende Takt; `nil` = nichts läuft oder die Stelle ist nicht sicher.
    let position: PlayPosition?
    @Binding var page: Int
    /// Was ein Tipp auf die Noten tut; `nil` = weiter zur nächsten Seite.
    let onTap: (() -> Void)?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let dots: CGFloat = 20

    var body: some View {
        let heights = rows.map(\.height)
        let all = NoteRows.windows(heights, limit: limit)
        let windows = all.count > 1 ? NoteRows.windows(heights, limit: limit - Self.dots) : all
        let turned: Int = min(max(page, 0), max(0, windows.count - 1))
        let index: Int = position.map { NoteRows.window(ofBar: $0.bar, windows, rows) } ?? turned
        if windows.indices.contains(index) {
            let shown = windows[index]
            let used: CGFloat = heights[shown].reduce(0, +) + (windows.count > 1 ? Self.dots : 0)
            // Bleibt Platz, stehen die Reihen lockerer.
            let free: CGFloat = (limit - used) / CGFloat(max(1, shown.count))
            let gap: CGFloat = min(24, max(NoteRows.gap, free))
            let name: String = windows.count > 1 ? T("a11y.photo") + ", " + T("a11y.page", index + 1, windows.count) : T("a11y.photo")
            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: gap) {
                    ForEach(shown, id: \.self) { row in
                        NoteRowView(picture: pictures[rows[row].picture], row: rows[row], width: width, position: position)
                    }
                }
                .id(index)
                .transition(.opacity)
                if windows.count > 1 { indicator(index, windows.count) }
            }
            .animation(.easeInOut(duration: reduceMotion ? 0.1 : 0.2), value: index)
            .contentShape(Rectangle())
            .onTapGesture { if let onTap { onTap() } else { turn(1, index, windows.count) } }
            .gesture(DragGesture(minimumDistance: 24).onEnded { if let step = $0.turn { turn(step, index, windows.count) } })
            .accessibilityElement()
            .accessibilityLabel(name)
            .accessibilityAddTraits(onTap == nil ? [] : .isButton)
            .accessibilityAdjustableAction { direction in turn(direction == .increment ? 1 : -1, index, windows.count) }
            .accessibilityIdentifier("notes")
        }
    }

    private func turn(_ step: Int, _ index: Int, _ count: Int) {
        guard position == nil, count > 1 else { return }
        // Nach der letzten Seite beginnt ein weiterer Tipp wieder vorn.
        page = index + step >= count ? 0 : max(0, index + step)
    }

    private func indicator(_ index: Int, _ count: Int) -> some View {
        HStack(spacing: 7) {
            ForEach(0..<count, id: \.self) { i in Circle().fill(i == index ? Stil.ink : Stil.staff).frame(width: 6, height: 6) }
        }
        .frame(maxWidth: .infinity)
        .frame(height: Self.dots, alignment: .bottom)
    }
}

/// Eine Reihe: der Ausschnitt des Blatts und der Strich unter dem laufenden Takt.
private struct NoteRowView: View {
    let picture: SheetPicture
    let row: NoteRow
    let width: CGFloat
    let position: PlayPosition?

    /// Bildschirmstelle einer Spalte des Blatts.
    private func x(_ share: Double) -> CGFloat { NoteRows.margin + CGFloat(share - row.from) * row.image.width }

    var body: some View {
        // Der Strich am Ende gehört dazu; Schlüssel und Taktzahl dürfen links in den Rand.
        let left = row.isStart ? 0 : NoteRows.margin - 1, right = min(width, x(row.to) + 0.15 * row.pitch)
        Color.clear
            .frame(width: width, height: row.height)
            .overlay(alignment: .topLeading) {
                SheetImage(picture: picture)
                    .frame(width: row.image.width, height: row.image.height)
                    .offset(x: x(0), y: -CGFloat(row.range.lowerBound) * row.image.height)
            }
            .mask(alignment: .topLeading) { Rectangle().frame(width: max(0, right - left)).offset(x: left) }
            .overlay(alignment: .topLeading) { mark }
    }

    @ViewBuilder
    private var mark: some View {
        if let position {
            ForEach(Array(row.pieces.enumerated()), id: \.offset) { _, piece in
                if piece.bar == position.bar {
                    Capsule().fill(position == .countIn ? Stil.staff : Stil.accent)
                        .frame(width: max(4, x(piece.to) - x(piece.from) - 6), height: 4)
                        .offset(x: x(piece.from) + 3, y: row.height + 1)
                }
            }
        }
    }
}

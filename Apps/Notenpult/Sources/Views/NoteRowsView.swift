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

/// Die Noten beim Üben im Hochformat: wenige Takte je Reihe, groß genug für das Pult. Steht fest, welcher Takt gerade gespielt wird, liegt
/// ein blauer Strich darunter, und die Reihen rücken von selbst weiter. Ein Tipp oder Wisch blättert trotzdem immer; danach blättert nur
/// noch der Spieler.
struct NoteRowsView: View {
    let pictures: [SheetPicture]
    let pages: NotePages
    let width: CGFloat
    /// So hoch darf es werden, samt der Zeile darunter.
    let limit: CGFloat
    /// Der laufende Takt; `nil` = nichts läuft, oder der Spieler blättert selbst.
    let position: PlayPosition?
    /// Es wird gespielt, ohne dass die Noten mitlaufen: Das steht dann darunter.
    var isByHand = false
    /// Beim Spielen verteilen sich die Reihen auf die ganze Höhe.
    var isPlaying = false
    /// Fester Abstand der Reihen: vor dem Start und beim Spielen derselbe, damit beim Start keine springt.
    var gap: CGFloat?
    @Binding var place: NotePlace
    /// Was ein Tipp auf die Noten tut; `nil` = weiter zur nächsten Seite.
    var onTap: (() -> Void)?
    /// Beim Mitlaufen hat der Spieler selbst geblättert.
    var onTurn: () -> Void = {}
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let windows = pages.windows
        let turned = place.index(count: windows.count) { pages.window(ofBar: $0) }
        let index: Int = position.map { pages.window(ofBar: $0.bar) } ?? turned
        if windows.indices.contains(index) {
            let shown = windows[index]
            let used: CGFloat = pages.rows[shown].map(\.height).reduce(0, +) + (windows.count > 1 ? NotePages.footer : 0)
            let air = gap.map { (gap: $0, above: CGFloat(0)) } ?? Self.spread(limit - used, rows: shown.count, isPlaying: isPlaying, isWhole: windows.count == 1)
            let name: String = windows.count > 1 ? T("a11y.photo") + ", " + T("a11y.page", index + 1, windows.count) : T("a11y.photo")
            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: air.gap) {
                    ForEach(shown, id: \.self) { row in
                        NoteRowView(picture: pictures[pages.rows[row].picture], row: pages.rows[row], width: width, position: position)
                    }
                }
                .padding(.top, air.above)
                .id(index)
                .transition(.opacity)
                if windows.count > 1 {
                    if onTap == nil {
                        PageLine(index: index, count: windows.count, isByHand: isByHand)
                    } else {
                        // Im Stehen steht in Worten da, dass unten noch Zeilen fehlen; ein Tipp darauf zeigt sie.
                        RowsLine(rows: shown, count: pages.rows.count) { turn(1, index) }
                    }
                }
            }
            .animation(.easeInOut(duration: reduceMotion ? 0.1 : 0.2), value: index)
            .contentShape(Rectangle())
            .onTapGesture { if let onTap { onTap() } else { turn(1, index) } }
            .gesture(DragGesture(minimumDistance: 24).onEnded { if let step = $0.turn { turn(step, index) } })
            .accessibilityElement()
            .accessibilityLabel(name)
            .accessibilityAddTraits(onTap == nil ? [] : .isButton)
            .accessibilityAdjustableAction { direction in turn(direction == .increment ? 1 : -1, index) }
            .accessibilityIdentifier("notes")
        }
    }

    /// Ohne festen Abstand: Bleibt Platz, stehen die Reihen lockerer, beim Spielen bis 56 auseinander. Sind es dafür zu wenige, rücken sie
    /// in die Mitte; bei mehreren Seiten (`isWhole` = `false`) nicht, sonst begänne jede auf einer anderen Höhe.
    static func spread(_ free: CGFloat, rows: Int, isPlaying: Bool, isWhole: Bool) -> (gap: CGFloat, above: CGFloat) {
        let count = CGFloat(max(1, rows)), gap: CGFloat = min(isPlaying ? 56 : 24, max(NoteRows.gap, free / count))
        return (gap, isPlaying && isWhole ? max(0, (free - gap * (count - 1)) / 2 - gap / 2) : 0)
    }

    private func turn(_ step: Int, _ index: Int) {
        guard let next = PageLine.turned(index, by: step, count: pages.windows.count) else { return }
        place.show(next, bar: pages.firstBar(ofWindow: next))
        if position != nil { onTurn() }
    }
}

/// Unter den Noten: auf welcher Seite man ist. Bis zwölf Seiten als Punkte, darüber und beim Blättern von Hand in Worten.
struct PageLine: View {
    let index: Int
    let count: Int
    var isByHand = false

    /// Die nächste Seite; nach der letzten geht es wieder vorn weiter. `nil` = es gibt nur eine.
    static func turned(_ index: Int, by step: Int, count: Int) -> Int? {
        guard count > 1 else { return nil }
        return index + step >= count ? 0 : max(0, index + step)
    }

    /// Eine Seite, die es gibt.
    static func valid(_ index: Int, count: Int) -> Int { min(max(index, 0), max(0, count - 1)) }

    /// `nil` = Punkte.
    static func text(_ index: Int, _ count: Int, isByHand: Bool) -> String? {
        if isByHand { return "\(index + 1)/\(count) · " + T("practice.byHand") }
        return count > NotePages.mostDots ? T("sheet.page.number", index + 1, count) : nil
    }

    var body: some View {
        Group {
            if let text = Self.text(index, count, isByHand: isByHand) {
                Text(text).font(.custom(NotenpultStyle.face(.regular), fixedSize: 15)).foregroundStyle(Stil.muted).lineLimit(1).accessibilityIdentifier("byHand")
            } else {
                HStack(spacing: 7) {
                    ForEach(0..<count, id: \.self) { i in Circle().fill(i == index ? Stil.ink : Stil.staff).frame(width: 6, height: 6) }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: NotePages.footer, alignment: .bottom)
    }
}

/// „Zeile 1–3 von 4 ›“ unter den Noten, solange nicht gespielt wird.
struct RowsLine: View {
    let rows: Range<Int>
    let count: Int
    let action: () -> Void

    static func text(_ rows: Range<Int>, _ count: Int) -> String {
        rows.count > 1 ? T("quer.lines", rows.lowerBound + 1, rows.upperBound, count) : T("quer.line", rows.lowerBound + 1, count)
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 2) {
                Text(Self.text(rows, count)).font(.custom(NotenpultStyle.face(.regular), fixedSize: 15)).lineLimit(1)
                Pfeil(art: .next, color: Stil.accent)
            }
            .foregroundStyle(Stil.accent)
            .frame(height: NotePages.footer)
            .padding(.horizontal, 16)
            // Tippfläche 44 hoch, ohne den Noten Platz zu nehmen.
            .contentShape(Rectangle().inset(by: (NotePages.footer - 44) / 2))
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
        .accessibilityIdentifier("rowsLine")
    }
}

/// Eine Reihe: der Ausschnitt des Blatts und der Strich unter dem laufenden Takt.
private struct NoteRowView: View {
    let picture: SheetPicture
    let row: NoteRow
    let width: CGFloat
    let position: PlayPosition?

    /// Bildschirmstelle einer Spalte des Blatts.
    private func x(_ share: Double) -> CGFloat { NoteRows.margin + row.inset + CGFloat(share - row.start) * row.image.width }
    /// Bildschirmstelle einer Zeile des Blatts.
    private func y(_ share: Double) -> CGFloat { CGFloat(share - row.range.lowerBound) * row.image.height }

    var body: some View {
        // Der Strich am Ende gehört dazu.
        let left = x(row.start) - 1, right = min(width, x(row.to) + 0.15 * row.pitch)
        Color.clear
            .frame(width: width, height: row.height)
            .overlay(alignment: .topLeading) { page(dx: x(0), dy: y(0)) }
            .mask(alignment: .topLeading) {
                // Ohne die Taktzahl an ihrer alten Stelle.
                Path { path in
                    let all = CGRect(x: left, y: 0, width: max(0, right - left), height: row.height)
                    path.addRect(all)
                    if let hole = row.number.map({ box($0).intersection(all) }), !hole.isNull { path.addRect(hole) }
                }
                .fill(style: FillStyle(eoFill: true))
            }
            .overlay(alignment: .topLeading) {
                if let number = row.number {
                    let old = box(number), new = CGRect(x: x(row.from), y: old.minY - CGFloat(number.lift) * row.image.height, width: old.width, height: old.height)
                    page(dx: x(0) + new.minX - old.minX, dy: y(0) + new.minY - old.minY)
                        .mask(alignment: .topLeading) { Path(new).fill() }
                }
            }
            .overlay(alignment: .topLeading) { mark }
    }

    /// Wo die Taktzahl auf dem Blatt steht.
    private func box(_ number: BarNumber) -> CGRect {
        CGRect(x: x(number.left), y: y(number.top), width: x(number.right) - x(number.left), height: y(number.bottom) - y(number.top))
    }

    /// Das ganze Blatt, verschoben; zu sehen ist davon nur, was die Maske lässt.
    private func page(dx: CGFloat, dy: CGFloat) -> some View {
        Color.clear
            .frame(width: width, height: row.height)
            .overlay(alignment: .topLeading) {
                SheetImage(picture: picture).frame(width: row.image.width, height: row.image.height).offset(x: dx, y: dy)
            }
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

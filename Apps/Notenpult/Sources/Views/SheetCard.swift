import SwiftUI
import PhotoCore

/// Was die Klammern zeigen: nach der Auswertung nur, wo etwas steht; beim Stück, wie weit das Tempo schon ist.
enum BracketMode {
    case marks
    /// `today` = der Abschnitt, der heute dran ist.
    case progress(today: UUID?)
}

/// Das eigene Notenblatt mit einer Klammer je Abschnitt im linken Rand. Gezeigt werden immer ganze Notensysteme: von der ersten
/// bis zur letzten Klammer der Seite, notfalls etwas kleiner. Mehrere Seiten zum Wischen.
struct SheetCard: View {
    let images: [UIImage]
    let piece: Piece
    var mode: BracketMode = .marks
    /// Höchstens so hoch.
    let limit: CGFloat
    var onSelect: ((PieceSection) -> Void)?
    @State private var width: CGFloat = UIScreen.main.bounds.width
    @State private var page = 0

    var body: some View {
        let layouts = images.indices.map { SheetCardLayout(image: images[$0].size, sections: piece.sections, page: $0, width: width, limit: limit) }
        let height = layouts.map(\.height).max() ?? 0
        VStack(spacing: 6) {
            pager(layouts, height: height)
            if images.count > 1 { dots }
        }
    }

    private func pager(_ layouts: [SheetCardLayout], height: CGFloat) -> some View {
        Group {
            if images.count > 1 {
                TabView(selection: $page) {
                    ForEach(images.indices, id: \.self) { i in
                        pageView(i, layouts[i]).frame(maxHeight: .infinity, alignment: .top).tag(i)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            } else if let layout = layouts.first {
                pageView(0, layout)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .background(GeometryReader { geo in
            Color.clear.onAppear { width = geo.size.width }.onChange(of: geo.size.width) { _, new in width = new }
        })
    }

    private var dots: some View {
        HStack(spacing: 7) {
            ForEach(images.indices, id: \.self) { i in
                Circle().fill(i == page ? Stil.ink : Stil.staff).frame(width: 7, height: 7)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 24)
        .accessibilityElement()
        .accessibilityLabel(T("a11y.page", page + 1, images.count))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: page = min(images.count - 1, page + 1)
            case .decrement: page = max(0, page - 1)
            @unknown default: break
            }
        }
    }

    private func pageView(_ index: Int, _ layout: SheetCardLayout) -> some View {
        HStack(alignment: .top, spacing: 0) {
            ZStack(alignment: .topLeading) {
                ForEach(layout.marks) { mark in
                    if let section = piece.section(mark.id) { SheetBracket(section: section, piece: piece, mark: mark, mode: mode) }
                }
            }
            .frame(width: SheetCardLayout.gutter, height: layout.height, alignment: .topLeading)
            Color.clear
                .frame(width: layout.imageWidth, height: layout.height)
                .overlay(alignment: .top) {
                    Image(uiImage: images[index]).resizable()
                        .frame(width: layout.imageWidth, height: layout.fullHeight)
                        .offset(y: -layout.top)
                }
                .clipped()
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .topLeading) { targets(layout) }
    }

    /// Die ganze Zeile einer Klammer ist die Tippfläche, nicht nur der feine Strich.
    @ViewBuilder
    private func targets(_ layout: SheetCardLayout) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach(layout.marks) { mark in
                if let section = piece.section(mark.id) { target(section, mark) }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    @ViewBuilder
    private func target(_ section: PieceSection, _ mark: SheetCardLayout.Mark) -> some View {
        let area = Color.clear.frame(maxWidth: .infinity).frame(height: max(44, mark.height)).contentShape(Rectangle())
        if let onSelect {
            Button { onSelect(section) } label: { area }
                .buttonStyle(.plain)
                .accessibilityLabel(SectionBand.accessibility(section, piece))
                .accessibilityHint(T("piece.section.practice"))
                .offset(y: mark.top)
        } else {
            area.accessibilityElement().accessibilityLabel(section.title).offset(y: mark.top)
        }
    }
}

/// Maße einer Seite der Karte. Ohne Ansicht, damit sie prüfbar sind.
struct SheetCardLayout {
    struct Mark: Identifiable, Equatable {
        let id: UUID
        let top: CGFloat
        let height: CGFloat
        /// Überschneiden sich zwei Abschnitte (Wechsel mitten im System), rückt der zweite eine Spur nach links.
        let lane: Int
    }

    /// Rand links für Klammern und Taktzahlen.
    static let gutter: CGFloat = 78

    let imageWidth: CGFloat
    /// Höhe des ganzen Blatts bei dieser Breite.
    let fullHeight: CGFloat
    /// Oberer Rand des Ausschnitts auf dem Blatt.
    let top: CGFloat
    let height: CGFloat
    let marks: [Mark]

    init(image: CGSize, sections: [PieceSection], page: Int, width: CGFloat, limit: CGFloat) {
        let ratio = image.height / max(image.width, 1)
        let here = sections.compactMap { section in section.area.map { (id: section.id, area: $0) } }.filter { $0.area.pageIndex == page }
        let first = here.map(\.area.top).min() ?? 0
        let last = here.map(\.area.bottom).max() ?? 1
        // Nur ein Hauch Luft: Die Klammern sitzen schon knapp im Weiß, weiter außen beginnt fremder Druck.
        let from = max(0, first - 0.003), to = min(1, last + 0.003)
        let available = max(1, width - Self.gutter)
        let wanted = available * ratio * CGFloat(to - from)
        let scale = wanted > limit ? limit / wanted : 1
        imageWidth = available * scale
        fullHeight = imageWidth * ratio
        let start = fullHeight * CGFloat(from)
        top = start
        height = fullHeight * CGFloat(to - from)
        var out: [Mark] = []
        for item in here.sorted(by: { $0.area.top < $1.area.top }) {
            let y = fullHeight * CGFloat(item.area.top) - start
            let size = fullHeight * CGFloat(item.area.bottom - item.area.top)
            let taken = Set(out.filter { $0.top + $0.height > y + 6 }.map(\.lane))
            let lane = (0...2).first { !taken.contains($0) } ?? 2
            out.append(Mark(id: item.id, top: y, height: size, lane: lane))
        }
        marks = out
    }
}

/// Eine Klammer mit ihren Takten. Beim Stück füllt sie sich von unten mit dem Tempo; der heutige Abschnitt ist blau und trägt
/// die kleine Note der Tempo-Leiter an der erreichten Höhe.
struct SheetBracket: View {
    let section: PieceSection
    let piece: Piece
    let mark: SheetCardLayout.Mark
    let mode: BracketMode

    private var isToday: Bool {
        if case .progress(let today) = mode { return today == section.id }
        return false
    }

    private var share: CGFloat {
        guard case .progress = mode else { return 1 }
        return CGFloat(piece.ladder(for: section).progress(section.state))
    }

    private var isBlue: Bool {
        if case .progress = mode { return isToday }
        return section.difficulty >= SheetMarks.hardLevel
    }

    private var color: Color { isBlue ? Stil.accent : Stil.ink }

    private static let line = StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round)

    var body: some View {
        let height = max(12, mark.height - 8)
        let x = SheetCardLayout.gutter - 12 - CGFloat(mark.lane) * 11
        ZStack(alignment: .topLeading) {
            BracketShape().stroke(Stil.staff, style: Self.line).frame(width: 7, height: height).offset(x: x)
            BracketShape().stroke(color, style: Self.line).frame(width: 7, height: height)
                .mask(alignment: .bottom) { Rectangle().frame(width: 40, height: share <= 0 ? 0 : height * share + (share >= 1 ? 8 : 4)).offset(y: 4) }
                .offset(x: x)
            if isToday, section.state.status != .clean {
                NoteHead().scaleEffect(0.62).frame(width: 14, height: 10)
                    .position(x: x - 2, y: height * (1 - share))
            }
            label(room: x - Stil.margin - 5)
        }
        .frame(width: SheetCardLayout.gutter, height: height, alignment: .topLeading)
        .offset(y: mark.top + 4)
        .accessibilityHidden(true)
    }

    /// `room`: Platz bis zur Klammer; große Taktzahlen werden etwas kleiner statt umzubrechen.
    private func label(room: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(verbatim: section.fromBar == section.toBar ? "\(section.fromBar)" : "\(section.fromBar)–\(section.toBar)")
                .lineLimit(1).minimumScaleFactor(0.6)
            if case .progress = mode, section.state.status == .clean {
                Image(systemName: "checkmark").font(.system(size: 12, weight: .semibold)).padding(.top, 2)
            }
        }
        .font(.custom(NotenpultStyle.face(.medium), fixedSize: 12))
        .monospacedDigit()
        .foregroundStyle(color)
        .frame(width: max(14, room), alignment: .leading)
        .padding(.leading, Stil.margin)
        .offset(y: CGFloat(mark.lane) * 18)
    }
}

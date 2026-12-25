import SwiftUI

// GP-0374: Bausteine, die auf allen Hauptseiten gleich aussehen (Entwurf „Dein Tag auf einem Teller“). Farben nur aus
// `SurfaceStyle` und `Z2PlateTone`.

/// Titel jeder Hauptseite: 32 Semibold, linksbündig, 44 hoch.
struct Z2PageTitle: View {
    let text: String
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 32

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(.system(size: min(size, 56), weight: .semibold))
            .foregroundColor(SurfaceStyle.current.primaryText.color)
            .fixedSize(horizontal: false, vertical: true)
            .frame(minHeight: 44, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Die eine große Zahl einer Seite mit ihrem Wort daneben; passt beides nicht in eine Zeile, steht das Wort darunter.
struct Z2BigNumber: View {
    let number: String
    let words: String
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 64
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: style.spacing.s) {
                figure.fixedSize()
                Text(words).fixedSize()
            }
            HStack(alignment: .lastTextBaseline, spacing: style.spacing.s) {
                figure.fixedSize()
                Text(words).lineLimit(2).frame(minWidth: 120, alignment: .leading)
            }
            VStack(alignment: .leading, spacing: 0) {
                figure
                Text(words).fixedSize(horizontal: false, vertical: true)
            }
        }
        .font(.body)
        .foregroundColor(style.secondaryText.color)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var figure: some View {
        Text(number)
            .font(.system(size: min(size, 96), weight: .light))
            .tracking(-2)
            .foregroundColor(style.primaryText.color)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .contentTransition(.numericText())
    }
}

/// Umschalter als Kapsel, 44 hoch. Bei Bedienungshilfen-Schriftgrößen stehen die Möglichkeiten als Zeilen untereinander.
struct Z2Segments<Value: Hashable>: View {
    struct Item: Identifiable {
        let value: Value
        let title: String
        var spoken: String? = nil
        var id: Value { value }
    }

    let items: [Item]
    let selection: Value?
    let onSelect: (Value) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(spacing: style.spacing.xs) { ForEach(items) { option($0) } }
                    .padding(style.spacing.xs)
                    .background(Z2PlateTone.track.color, in: RoundedRectangle(cornerRadius: style.cardRadius, style: .continuous))
            } else {
                HStack(spacing: 0) { ForEach(items) { option($0) } }
                    .padding(2)
                    .background(Z2PlateTone.track.color, in: Capsule())
            }
        }
        .accessibilityElement(children: .contain)
    }

    /// Form des gewählten Felds: Kapsel wie der Umschalter; untereinander gleichlaufend mit der Ecke des Umschalters.
    private var chosenShape: AnyShape {
        typeSize.isAccessibilitySize
            ? AnyShape(RoundedRectangle(cornerRadius: style.cardRadius - style.spacing.xs, style: .continuous))
            : AnyShape(Capsule())
    }

    private func option(_ item: Item) -> some View {
        let chosen: Bool = item.value == selection
        return Button { onSelect(item.value) } label: {
            Text(item.title)
                .font(.subheadline.weight(chosen ? .semibold : .regular))
                .foregroundColor(chosen ? style.primaryText.color : style.secondaryText.color)
                .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                .minimumScaleFactor(0.75)
                .padding(.horizontal, style.spacing.xs)
                .frame(maxWidth: .infinity, minHeight: typeSize.isAccessibilitySize ? 60 : 40)
                .background {
                    if chosen {
                        chosenShape
                            .fill(style.card.color)
                            .shadow(color: Z2PlateTone.shade.color.opacity(0.08), radius: 2, x: 0, y: 1)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(item.spoken ?? item.title)
        .accessibilityAddTraits(chosen ? .isSelected : [])
    }
}

/// Runder Knopf 44 pt im Kopf einer Seite, überall gleich groß.
struct Z2RoundIcon: View {
    let symbol: String

    var body: some View {
        Image(systemName: symbol)
            .font(.body.weight(.semibold))
            .dynamicTypeSize(.large) // 17 pt, der Kreis bleibt 44
            .foregroundColor(SurfaceStyle.current.primaryText.color)
            .frame(width: 44, height: 44)
            .background(SurfaceStyle.current.card.color, in: Circle())
            .contentShape(Circle())
    }
}

/// Farben der Tage, einmal erklärt: ein Punkt im Bereich, ein Ring darunter, Bernstein mit Strich darüber, je mit Anzahl.
struct Z2LevelLegend: View {
    struct Counts: Equatable {
        var inside: Int = 0
        var below: Int = 0
        var over: Int = 0

        /// Zählt gewertete Tage, die vorbei sind; der laufende Tag zählt noch nicht.
        static func make(_ days: [(date: Date, level: Z2PlateDay.Level?)], today: Date = .now,
                         calendar: Calendar = .current) -> Counts {
            var out = Counts()
            let start: Date = calendar.startOfDay(for: today)
            for day in days where calendar.startOfDay(for: day.date) < start {
                switch day.level {
                case .inside: out.inside += 1
                case .below: out.below += 1
                case .over: out.over += 1
                case nil: break
                }
            }
            return out
        }
    }

    let counts: Counts
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) {
                item(.inside, T("gp374.level.inside", counts.inside)).fixedSize()
                Spacer(minLength: 12)
                item(.below, T("gp374.level.below", counts.below)).fixedSize()
                Spacer(minLength: 12)
                item(.over, T("gp374.level.over", counts.over)).fixedSize()
            }
            VStack(alignment: .leading, spacing: style.spacing.s) {
                item(.inside, T("gp374.level.inside", counts.inside))
                item(.below, T("gp374.level.below", counts.below))
                item(.over, T("gp374.level.over", counts.over))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func item(_ level: Z2PlateDay.Level, _ text: String) -> some View {
        HStack(spacing: style.spacing.s) {
            Z2LevelDot(level: level, side: 12)
            Text(text)
                .font(.subheadline)
                .foregroundColor(style.primaryText.color)
        }
    }
}

/// Ein Tag als Punkt (Jahr, Legende). Form und Farbe zusammen: voll, Ring, voll mit Strich.
struct Z2LevelDot: View {
    let level: Z2PlateDay.Level?
    let side: CGFloat

    var body: some View {
        ZStack {
            switch level {
            case .inside:
                Circle().fill(Z2PlateTone.range.color)
            case .below:
                Circle().strokeBorder(Z2PlateTone.dash.color, lineWidth: max(1.5, side * 0.15))
            case .over:
                Circle().fill(Z2PlateTone.over.color)
                Capsule().fill(SurfaceStyle.current.card.color).frame(width: side * 0.5, height: max(1.5, side * 0.15))
            case nil:
                Circle().fill(Z2PlateTone.ring.color).frame(width: 4, height: 4)
            }
        }
        .frame(width: side, height: side)
    }
}

/// Ein Tag im Kalender: ob etwas eingetragen ist, wie er gezählt wird und sein kleiner Teller.
struct Z2DayMark {
    var has: Bool
    var level: Z2PlateDay.Level?
    var plate: Z2PlateDay?
    var photos: [UUID: UIImage] = [:]
}

/// Zeile einer Speisenliste ohne Karte: mindestens 76 hoch, eine feine Linie nur zwischen den Zeilen.
struct SurfaceListSegment: ViewModifier {
    let isFirst: Bool
    let isLast: Bool

    func body(content: Content) -> some View {
        content
            .padding(.vertical, SurfaceStyle.current.spacing.s)
            .frame(maxWidth: .infinity, minHeight: 76, alignment: .leading)
            .overlay(alignment: .bottom) {
                if !isLast {
                    Rectangle().fill(SurfaceStyle.current.cardBorder.color).frame(height: 1)
                }
            }
            .contentShape(Rectangle())
    }
}

extension View {
    func surfaceListSegment(isFirst: Bool, isLast: Bool) -> some View {
        modifier(SurfaceListSegment(isFirst: isFirst, isLast: isLast))
    }

    /// Meldet die Höhe dieser Ansicht, anfangs und bei jeder Änderung.
    func z2OnHeight(_ report: @escaping (CGFloat) -> Void) -> some View {
        background {
            GeometryReader { geo in
                Color.clear
                    .onAppear { report(geo.size.height) }
                    .onChange(of: geo.size.height) { _, new in report(new) }
            }
        }
    }

    /// Fester Fuß einer Seite: deckender Grund mit klarer Oberkante, nie ein Verlauf über Text.
    /// `showsLine`: nur, solange Inhalt darunter durchrollt.
    func surfaceFooter(showsLine: Bool = true) -> some View {
        padding(.horizontal, SurfaceStyle.current.pageMargin)
            .padding(.vertical, SurfaceStyle.current.footerPadding)
            .frame(maxWidth: .infinity)
            .background(alignment: .top) {
                SurfaceStyle.current.background.color
                    .ignoresSafeArea(edges: .bottom)
                    .overlay(alignment: .top) {
                        if showsLine { Rectangle().fill(SurfaceStyle.current.cardBorder.color).frame(height: 1) }
                    }
            }
    }
}

/// Kleiner Teller eines Tages (Woche, Monat). Ohne Zahlen (Schutzfall) nur ein Punkt für „eingetragen“, keine Wertung.
struct Z2DayPlate: View {
    let mark: Z2DayMark?
    var side: CGFloat = 42
    var isFuture: Bool = false

    var body: some View {
        if let plate = mark?.plate {
            Z2PlateRing(plate: plate, side: side, photos: mark?.photos ?? [:])
        } else {
            ZStack {
                Z2PlateRing(plate: Z2PlateDay(segments: []), side: side, isFuture: true)
                if mark?.has == true, !isFuture {
                    Circle().fill(SurfaceStyle.current.accentTint.color).frame(width: side * 0.2, height: side * 0.2)
                }
            }
        }
    }
}

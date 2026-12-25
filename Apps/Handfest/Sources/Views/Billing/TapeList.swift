import SwiftUI
import PhotoCore

/// Maße des Maßbands, normal und bei sehr großer Schrift.
enum Tape {
    static func band(_ isLarge: Bool) -> CGFloat { isLarge ? 28 : 70 }
    /// Linke Kante der Schrift neben dem Band.
    static func text(_ isLarge: Bool) -> CGFloat { isLarge ? 44 : 84 }
    static let late: CGFloat = 10
    static let margin: CGFloat = 20
}

/// Das Maßband ist die Liste: links ein Strich je Tag, an jedem Fälligkeitstag eine Linie mit den Einträgen darunter,
/// dazwischen „Heute“. Überfälliges hängt am roten Rückstand. Wie dichte, gleichzeitige und lange
/// überfällige Einträge stehen, regelt `TapeModel`.
struct TapeList<Row: View, Now: View>: View {
    let model: TapeModel
    let today: Date
    /// Vergangenes ist Rückstand (Rechnungen, rot). Abgelaufene Angebote sind nur grau.
    var showsLate = true
    /// Setzt das Band eine andere Zeichnung fort (Seite „… hat bezahlt.“), fehlen das Stück davor und die Linie „Heute“.
    var continuesBlock = false
    @ViewBuilder let row: (TapeModel.Entry) -> Row
    /// Steht direkt unter der Linie „Heute“.
    @ViewBuilder let now: () -> Now
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isGrown = false

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var hasNow: Bool { Now.self != EmptyView.self }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !continuesBlock { lead }
            TapeColumn(model: model, isEven: !isLarge, startsFree: startsFree) {
                ForEach(Array(model.stops.enumerated()), id: \.element.id) { index, item in
                    stop(item).anchorPreference(key: TapeStopBounds.self, value: .bounds) { [index: $0] }
                }
            }
            .backgroundPreferenceValue(TapeStopBounds.self) { bounds in
                GeometryReader { proxy in
                    TapeBand(model: model, today: today, heights: model.stops.indices.map { index in bounds[index].map { proxy[$0].height } ?? 0 },
                             isLarge: isLarge, startsFree: startsFree, showsLate: showsLate)
                        .frame(width: Tape.band(isLarge))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear {
            guard !isGrown else { return }
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.3).delay(0.15)) { isGrown = true }
        }
    }

    /// Das Band beginnt ein Stück über dem ersten Eintrag, damit nichts am Rand klebt.
    private var lead: some View {
        Palette.band
            .frame(width: Tape.band(isLarge), height: isLarge ? 18 : 20)
            .accessibilityHidden(true)
    }

    private func stop(_ stop: TapeModel.Stop) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if stop.isToday { underToday(stop) }
            ForEach(stop.entries) { entry($0, at: stop, isFirst: $0.id == stop.entries.first?.id) }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .overlay(alignment: .topLeading) { mark(stop) }
    }

    /// Das erste Stück unter dem bezahlten Block beginnt nicht genau am Zahltag und trägt darum kein Maß.
    private var startsFree: Bool { continuesBlock && model.stops.first?.isToday == true }

    private func date(_ day: Int) -> Date { Calendar.current.date(byAdding: .day, value: day, to: today) ?? today }

    /// Platz für die Kapsel, dann, was heute gilt.
    @ViewBuilder
    private func underToday(_ stop: TapeModel.Stop) -> some View {
        if hasNow {
            now()
                .padding(.leading, Tape.text(isLarge))
                .padding(.trailing, Tape.margin)
                .padding(.top, continuesBlock ? 22 : (isLarge ? 44 : 13))
                .padding(.bottom, continuesBlock ? 23 : 16)
        } else if !stop.entries.isEmpty || isLarge {
            Color.clear.frame(height: isLarge ? 44 : 32)
        }
    }

    // MARK: Datum und Heute

    @ViewBuilder
    private func mark(_ stop: TapeModel.Stop) -> some View {
        if stop.isToday, continuesBlock {
            EmptyView()
        } else if stop.isToday {
            Rectangle()
                .fill(Palette.ink)
                .frame(height: 1.5)
                .overlay(alignment: .leading) { capsule.fixedSize().padding(.leading, 10) }
                .offset(y: -0.75)
        } else if !isLarge {
            Text(ScalePen.shortDate(date(stop.day)))
                .font(.appFixed(15, .semibold))
                .monospacedDigit()
                .foregroundStyle(dateColor(stop))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(width: 38, height: 20, alignment: .leading)
                .offset(x: Tape.margin, y: -10)
                .accessibilityHidden(true)  // steht bei jedem Eintrag
        }
    }

    private var capsule: some View { TapeCapsule(text: T("scale.today")) }

    private func dateColor(_ stop: TapeModel.Stop) -> Color {
        guard stop.isLate else { return Palette.ink }
        return showsLate ? Palette.alert : Palette.muted
    }

    // MARK: Eintrag

    private func entry(_ entry: TapeModel.Entry, at stop: TapeModel.Stop, isFirst: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if isLarge, !stop.isToday {
                Text(ScalePen.shortDate(date(stop.day)))
                    .font(.app(.body, .semibold))
                    .monospacedDigit()
                    .foregroundStyle(dateColor(stop))
                    .accessibilityHidden(true)
            }
            row(entry)
        }
        .padding(.top, isLarge ? 8 : 11)
        .padding(.leading, Tape.text(isLarge) - Tape.band(isLarge))
        .padding(.trailing, Tape.margin)
        // Groß ragt die Kapsel „Heute“ 26 Punkt in den Eintrag darüber.
        .padding(.bottom, isLarge ? 34 : 11)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .topLeading) {
            if isFirst { line(entry, at: stop) } else { divider }
        }
        .padding(.leading, Tape.band(isLarge))
    }

    /// Vom Band bis kurz vor den Rand: der Fälligkeitstag. Rot ist überfällig, gestrichelt noch nicht gesendet.
    private func line(_ entry: TapeModel.Entry, at stop: TapeModel.Stop) -> some View {
        let color = stop.isLate && showsLate ? Palette.alert : (entry.isPlanned ? Palette.bandTick : Palette.tick)
        return TapeLine()
            .trim(from: 0, to: isGrown ? 1 : 0)
            .stroke(color, style: StrokeStyle(lineWidth: 1.5, dash: entry.isPlanned ? [4, 3] : []))
            .frame(height: 1.5)
            .padding(.trailing, Tape.margin)
            .offset(y: -0.75)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    /// Weitere Einträge am selben Tag trennt nur eine feine Linie ab der Schrift.
    private var divider: some View {
        Hairline()
            .padding(.leading, Tape.text(isLarge) - Tape.band(isLarge))
            .padding(.trailing, Tape.margin)
    }
}

extension TapeList where Now == EmptyView {
    init(model: TapeModel, today: Date, showsLate: Bool = true, @ViewBuilder row: @escaping (TapeModel.Entry) -> Row) {
        self.init(model: model, today: today, showsLate: showsLate, row: row, now: { EmptyView() })
    }
}

private struct TapeLine: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

/// „Heute“ auf der Linie, in Knopffarbe.
struct TapeCapsule: View {
    let text: String
    /// Auf Limette immer schwarz mit weißer Schrift, auch dunkel.
    var isOnLime = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        Text(text)
            .font(.appFixed(isLarge ? 36 : 14.5, .semibold))
            .foregroundStyle(isOnLime ? Color.white : Palette.onButton)
            .padding(.horizontal, isLarge ? 18 : 10)
            .frame(minWidth: 62, minHeight: isLarge ? 52 : 26)
            .background(isOnLime ? Palette.onLime : Palette.button, in: Capsule())
    }
}

/// Stellt die Haltestellen untereinander. Zuerst wird gemessen, was jede braucht, daraus wird das Maß der ganzen Leiste.
private struct TapeColumn: Layout {
    let model: TapeModel
    let isEven: Bool
    let startsFree: Bool

    private func heights(_ width: CGFloat, _ subviews: Subviews) -> [CGFloat] {
        let contents = subviews.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
        return model.scale(contents: contents, isEven: isEven, startsFree: startsFree).heights
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions().width
        return CGSize(width: width, height: heights(width, subviews).reduce(0, +))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for (subview, height) in zip(subviews, heights(bounds.width, subviews)) {
            subview.place(at: CGPoint(x: bounds.minX, y: y), proposal: ProposedViewSize(width: bounds.width, height: height))
            y += height
        }
    }
}

/// Wo jede Haltestelle steht, damit das Band genau dieselben Höhen zeichnet.
private struct TapeStopBounds: PreferenceKey {
    static var defaultValue: [Int: Anchor<CGRect>] { [:] }

    static func reduce(value: inout [Int: Anchor<CGRect>], nextValue: () -> [Int: Anchor<CGRect>]) {
        value.merge(nextValue()) { $1 }
    }
}

/// Das Band unter allen Haltestellen: je Tag ein Strich, Montage länger. Wo ein Stück nicht ins Maß passt, ist es durchtrennt
/// und nennt seine Tage.
private struct TapeBand: View {
    let model: TapeModel
    let today: Date
    let heights: [CGFloat]
    let isLarge: Bool
    let startsFree: Bool
    let showsLate: Bool

    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Palette.band))
            let scale = model.scale(contents: heights, isEven: !isLarge, startsFree: startsFree)
            var top: CGFloat = 0
            for (index, stop) in model.stops.enumerated() {
                let height = scale.heights[index]
                var piece = context
                piece.translateBy(x: 0, y: top)
                draw(piece, stop: stop, size: CGSize(width: size.width, height: height), pace: scale.pace, isCut: scale.isCut[index],
                     isPlain: startsFree && index == 0)
                top += height
            }
        }
        .accessibilityHidden(true)
    }

    private func draw(_ context: GraphicsContext, stop: TapeModel.Stop, size: CGSize, pace: CGFloat, isCut: Bool, isPlain: Bool) {
        let isLate = showsLate && stop.isLate
        if isLate {
            let strip = CGRect(x: size.width - Tape.late, y: 0, width: Tape.late, height: size.height)
            context.fill(Path(strip), with: .color(Palette.alert))
        }
        guard !isPlain else { return }
        // Ein einziger Tag ist keine Lücke: Das Band läuft durch.
        let isCut = isCut && stop.daysToNext != 1
        // Große Schrift: Jedes Stück teilt seine Höhe gleichmäßig unter seine Tage.
        let step = isLarge ? stop.daysToNext.map { size.height / CGFloat($0) } ?? pace : pace
        if !(isLarge && isCut) {
            let start = Calendar.current.date(byAdding: .day, value: stop.day, to: today) ?? today
            for tick in TapeModel.ticks(height: size.height, days: stop.daysToNext, pace: step, isCut: isCut) {
                TapePen.day(context, y: tick.y, width: size.width, isMonday: TapePen.isMonday(start, plus: tick.day),
                            color: isLate ? Color.white.opacity(0.85) : Palette.bandTick, longest: isLate ? Tape.late : 15)
            }
        }
        if isCut { cut(context, days: stop.daysToNext ?? 0, size: size) }
    }

    /// Durchtrennt das Band; neben sehr großer Schrift ist es zu schmal für Worte, der Verzug steht dort beim Eintrag.
    private func cut(_ context: GraphicsContext, days: Int, size: CGSize) {
        let middle = size.height / 2
        let hole = CGRect(x: 0, y: middle - TapeModel.hole, width: size.width, height: 2 * TapeModel.hole)
        context.fill(Path(hole), with: .color(Palette.canvas))
        if isLarge {
            TapePen.gap(context, x: size.width / 2, y: middle)
        } else {
            let text = context.resolve(Text(T("more.grid.days", days)).font(.appFixed(13, .medium)).foregroundColor(Palette.muted))
            let width = text.measure(in: CGSize(width: 200, height: 40)).width
            context.draw(text, at: CGPoint(x: max(3, min(Tape.margin, size.width - 3 - width)), y: middle), anchor: .leading)
        }
    }
}

/// Zeichnet die Striche des Bands; auch für den bezahlten Block.
enum TapePen {
    static func day(_ context: GraphicsContext, y: CGFloat, width: CGFloat, isMonday: Bool, color: Color, longest: CGFloat = 15) {
        let length = isMonday ? longest : longest * 0.6
        context.fill(Path(CGRect(x: width - length, y: y - 0.5, width: length, height: 1)), with: .color(color))
    }

    static func gap(_ context: GraphicsContext, x: CGFloat, y: CGFloat, color: Color = Palette.muted) {
        for offset in [CGFloat(-6), 0, 6] {
            context.fill(Path(ellipseIn: CGRect(x: x + offset - 1.5, y: y - 1.5, width: 3, height: 3)), with: .color(color))
        }
    }

    static func isMonday(_ start: Date, plus days: Int) -> Bool {
        let date = Calendar.current.date(byAdding: .day, value: days, to: start) ?? start
        return Calendar.current.component(.weekday, from: date) == 2
    }
}

/// Name, Betrag und Zustand eines Eintrags am Band.
struct TapeText: View {
    let title: String
    var amount: String = ""
    var details: [Detail] = []
    var isMuted = false

    struct Detail: Hashable {
        let text: String
        var tone = Tone.quiet
        enum Tone { case quiet, strong, alert }
    }

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if typeSize.isAccessibilitySize {
                name
                if !amount.isEmpty { sum.minimumScaleFactor(0.6) }
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    name.lineLimit(2)
                    Spacer(minLength: 0)
                    if !amount.isEmpty { sum.fixedSize() }
                }
            }
            ForEach(details, id: \.self) { detail in
                Text(detail.text)
                    .font(.app(.subheadline, weight(detail.tone)))
                    .monospacedDigit()
                    .foregroundStyle(color(detail.tone))
            }
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var name: some View { Text(title).font(.app(.body, .medium)).foregroundStyle(Palette.ink) }

    private var sum: some View {
        Text(amount).font(.app(.body)).monospacedDigit().lineLimit(1).foregroundStyle(isMuted ? Palette.muted : Palette.ink)
    }

    private func weight(_ tone: Detail.Tone) -> Font.Weight {
        switch tone {
        case .quiet: .regular
        case .strong: .semibold
        case .alert: .medium
        }
    }

    private func color(_ tone: Detail.Tone) -> Color {
        switch tone {
        case .quiet: Palette.muted
        case .strong: Palette.ink
        case .alert: Palette.alert
        }
    }
}

/// Unterzeile der großen Zahl; sehr große Schrift nur begrenzt, damit der erste Eintrag mit seinem Knopf ins Bild passt.
struct TapeCaption: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.app(.body))
            .foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
}

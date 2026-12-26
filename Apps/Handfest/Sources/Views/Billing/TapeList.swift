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

/// Das Maßband ist die Liste: links ein Strich je Tag (montags länger), an jedem Fälligkeitstag eine Linie mit den Einträgen darunter,
/// dazwischen „Heute“. Überfälliges hängt am roten Rückstand. Wie dichte, gleichzeitige und lange
/// überfällige Einträge stehen, regelt `TapeModel`.
struct TapeList<Row: View, Now: View>: View {
    let model: TapeModel
    let today: Date
    /// Vergangenes ist Rückstand (Rechnungen, rot). Abgelaufene Angebote sind nur grau.
    var showsLate = true
    /// Setzt das Band eine andere Zeichnung fort (Seite „… hat bezahlt.“), fehlen das Stück davor und die Linie „Heute“. So viele
    /// Punkte seit „Heute“ stehen schon dort; das Maß läuft von da an weiter.
    var above: CGFloat?
    /// Mit Namen stehen mehrere Rechnungen eines Tages in einer Zeile, die sich aufklappen lässt; ohne steht jede für sich.
    var names: ((TapeModel.Entry) -> String)?
    @ViewBuilder let row: (TapeModel.Entry) -> Row
    /// Steht direkt unter der Linie „Heute“.
    @ViewBuilder let now: () -> Now
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isGrown = false
    /// Tage, deren Bündel aufgeklappt ist.
    @State private var openDays: Set<Int> = []

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var continuesBlock: Bool { above != nil }
    /// Bei sehr großer Schrift steht links kein Band: Neben den hohen Zeilen wäre es nur ein leerer Streifen. Es bleibt der rote
    /// Rand am Überfälligen, und die Schrift beginnt am Seitenrand.
    private var band: CGFloat { isLarge ? Tape.margin : Tape.band(false) }
    private var textX: CGFloat { isLarge ? Tape.margin : Tape.text(false) }
    private var hasNow: Bool { Now.self != EmptyView.self }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !continuesBlock { lead }
            TapeColumn(model: model, isEven: !isLarge, above: above) {
                ForEach(Array(model.stops.enumerated()), id: \.element.id) { index, item in
                    stop(item).anchorPreference(key: TapeStopBounds.self, value: .bounds) { [index: $0] }
                }
            }
            .backgroundPreferenceValue(TapeStopBounds.self) { bounds in
                GeometryReader { proxy in
                    TapeBand(model: model, today: today, heights: model.stops.indices.map { index in bounds[index].map { proxy[$0].height } ?? 0 },
                             band: band, isLarge: isLarge, above: above, showsLate: showsLate)
                        .frame(width: isLarge ? band : textX)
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
        (isLarge ? Color.clear : Palette.band)
            .frame(width: band, height: isLarge ? 18 : 20)
            .accessibilityHidden(true)
    }

    private func stop(_ stop: TapeModel.Stop) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if stop.isToday { underToday(stop) }
            let lines = names == nil ? stop.entries.map { TapeModel.Line.single($0) } : model.lines(of: stop)
            ForEach(lines) { line in
                let isFirst = line.id == lines.first?.id
                switch line {
                case .single(let single):
                    entry(at: stop, line: isFirst ? single : nil) { row(single) }
                case .bundle(let entries):
                    entry(at: stop, line: isFirst ? entries.first : nil) { bundle(entries, at: stop) }
                    if openDays.contains(stop.day) {
                        ForEach(entries) { single in entry(at: stop, line: nil) { row(single) } }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .overlay(alignment: .topLeading) { mark(stop) }
    }

    private func date(_ day: Int) -> Date { Calendar.current.date(byAdding: .day, value: day, to: today) ?? today }

    /// Platz für die Kapsel, dann, was heute gilt.
    @ViewBuilder
    private func underToday(_ stop: TapeModel.Stop) -> some View {
        if hasNow {
            now()
                .padding(.leading, textX)
                .padding(.trailing, Tape.margin)
                // Unter dem bezahlten Block braucht „Noch offen“ Luft zur grünen Kante.
                .padding(.top, continuesBlock ? 20 : (isLarge ? 44 : 13))
                .padding(.bottom, continuesBlock ? 11 : 16)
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
                .overlay(alignment: .leading) { capsule.fixedSize().padding(.leading, isLarge ? Tape.margin : 10) }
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

    /// `line`: der erste Eintrag des Tages, an dem die Linie des Datums hängt; `nil` bei weiteren.
    private func entry<Content: View>(at stop: TapeModel.Stop, line first: TapeModel.Entry?, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if isLarge, !stop.isToday {
                Text(ScalePen.shortDate(date(stop.day)))
                    .font(.app(.body, .semibold))
                    .monospacedDigit()
                    .foregroundStyle(dateColor(stop))
                    .accessibilityHidden(true)
            }
            content()
        }
        .padding(.top, isLarge ? 8 : 11)
        .padding(.leading, textX - band)
        .padding(.trailing, Tape.margin)
        // Groß ragt die Kapsel „Heute“ 26 Punkt in den Eintrag darüber.
        .padding(.bottom, isLarge ? 34 : 11)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .topLeading) {
            if let first { line(first, at: stop) } else { divider }
        }
        .padding(.leading, band)
    }

    /// Mehrere Rechnungen eines Tages: Anzahl, Summe und Namen; ein Tipp zeigt sie einzeln.
    private func bundle(_ entries: [TapeModel.Entry], at stop: TapeModel.Stop) -> some View {
        let isOpen = openDays.contains(stop.day)
        let isAlert = stop.isLate && showsLate
        let due = TapeModel.dueText(stop.day)
        return Button {
            withAnimation(reduceMotion ? nil : .snappy) {
                if isOpen { openDays.remove(stop.day) } else { openDays.insert(stop.day) }
            }
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                TapeText(title: T("tape.bundle", entries.count), amount: entries.reduce(0) { $0 + $1.cents }.euro,
                         details: isAlert ? [TapeText.Detail(text: due, tone: .alert)] : [])
                HStack(spacing: 8) {
                    nameLine(entries.map { names?($0) ?? "" })
                    Spacer(minLength: 0)
                    RowArrow(symbol: isOpen ? "chevron.up" : "chevron.down")
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityValue(due)
        .accessibilityHint(isOpen ? T("offers.collapse") : T("offers.expand"))
    }

    /// So viele Namen, wie in eine Zeile passen; der Rest als Zahl. Bei sehr großer Schrift alle untereinander.
    @ViewBuilder
    private func nameLine(_ all: [String]) -> some View {
        Group {
            if isLarge {
                Text(all.joined(separator: "\n"))
            } else {
                ViewThatFits(in: .horizontal) {
                    Text(all.joined(separator: ", "))
                    if all.count > 2 { Text(verbatim: all.prefix(2).joined(separator: ", ") + " +\(all.count - 2)") }
                    Text(verbatim: (all.first ?? "") + " +\(all.count - 1)")
                }
                .lineLimit(1)
            }
        }
        .font(.app(.subheadline))
        .foregroundStyle(Palette.muted)
        .multilineTextAlignment(.leading)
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
            .padding(.leading, textX - band)
            .padding(.trailing, Tape.margin)
    }
}

extension TapeList where Now == EmptyView {
    init(model: TapeModel, today: Date, showsLate: Bool = true, names: ((TapeModel.Entry) -> String)? = nil,
         @ViewBuilder row: @escaping (TapeModel.Entry) -> Row) {
        self.init(model: model, today: today, showsLate: showsLate, above: nil, names: names, row: row, now: { EmptyView() })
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
    let above: CGFloat?

    private func heights(_ width: CGFloat, _ subviews: Subviews) -> [CGFloat] {
        let contents = subviews.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
        return model.scale(contents: contents, isEven: isEven, above: above).heights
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

/// Das Band unter allen Haltestellen: ein Strich je Tag, montags länger. Wo ein Stück nicht ins Maß passt, ist es durchtrennt und
/// nennt seine Tage samt Ende („59 Tage bis 22.12.“), damit niemand sie für den Verzug in der Zeile daneben hält.
private struct TapeBand: View {
    let model: TapeModel
    let today: Date
    let heights: [CGFloat]
    /// Breite des Bands. Die Zeichenfläche reicht weiter bis zur Schrift, damit die Worte an der Lücke am Seitenrand beginnen und ganz hinpassen.
    let band: CGFloat
    let isLarge: Bool
    let above: CGFloat?
    let showsLate: Bool

    var body: some View {
        Canvas { context, canvas in
            let size = CGSize(width: band, height: canvas.height)
            if !isLarge { context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Palette.band)) }
            let scale = model.scale(contents: heights, isEven: !isLarge, above: above)
            var top: CGFloat = 0
            for (index, stop) in model.stops.enumerated() {
                let height = scale.heights[index]
                var piece = context
                piece.translateBy(x: 0, y: top)
                draw(piece, stop: stop, size: CGSize(width: size.width, height: height), pace: scale.pace, isCut: scale.isCut[index],
                     above: index == 0 ? above ?? 0 : 0)
                top += height
            }
        }
        .accessibilityHidden(true)
    }

    private func draw(_ context: GraphicsContext, stop: TapeModel.Stop, size: CGSize, pace: CGFloat, isCut: Bool, above: CGFloat) {
        let isLate = showsLate && stop.isLate
        if isLate {
            let strip = isLarge ? CGRect(x: 0, y: 0, width: 6, height: size.height)
                : CGRect(x: size.width - Tape.late, y: 0, width: Tape.late, height: size.height)
            context.fill(Path(strip), with: .color(Palette.alert))
        }
        if !isLarge {
            let start = Calendar.current.date(byAdding: .day, value: stop.day, to: today) ?? today
            let own = TapeModel.pace(height: size.height, days: stop.daysToNext, pace: pace, isCut: isCut, above: above)
            for tick in TapeModel.ticks(height: size.height, days: stop.daysToNext, pace: own, isCut: isCut, above: above) {
                let isMonday = TapePen.isMonday(start, plus: tick.day)
                TapePen.day(context, y: tick.y, width: size.width, isMonday: isMonday,
                            color: isLate ? Color.white.opacity(0.85) : Palette.bandTick, longest: isLate ? Tape.late : 15)
            }
        }
        if isCut { cut(context, days: stop.daysToNext ?? 0, from: stop.day, size: size) }
    }

    /// Durchtrennt das Band und sagt, wie viele Tage bis zu welchem Datum fehlen.
    private func cut(_ context: GraphicsContext, days: Int, from day: Int, size: CGSize) {
        let middle = size.height / 2
        let hole = CGRect(x: 0, y: middle - TapeModel.hole, width: size.width, height: 2 * TapeModel.hole)
        context.fill(Path(hole), with: .color(Palette.canvas))
        guard !isLarge else { return }
        let end = Calendar.current.date(byAdding: .day, value: day + days, to: today) ?? today
        let lines = TapeModel.gapLines(days, until: end)
        // Beide Zeilen gleich groß und bis zur Kante des Bands; unter 11 Punkt wird es nicht kleiner.
        let widest = lines.map { ScalePen.width($0, size: 13, weight: .medium) }.max() ?? 1
        let room = size.width - Tape.margin
        let fit = min(1, max(room / max(1, widest), 11 / 13))
        for (index, line) in lines.enumerated() {
            let text = Text(verbatim: line).font(.appFixed(13 * fit, .medium)).foregroundColor(Palette.muted)
            context.draw(text, at: CGPoint(x: Tape.margin, y: middle + (index == 0 ? -8 : 8)), anchor: .leading)
        }
    }
}

/// Zeichnet die Striche des Bands; auch für den bezahlten Block.
enum TapePen {
    static func day(_ context: GraphicsContext, y: CGFloat, width: CGFloat, isMonday: Bool, color: Color, longest: CGFloat = 15) {
        let length = isMonday ? longest : longest * 0.6
        context.fill(Path(CGRect(x: width - length, y: y - 0.5, width: length, height: 1)), with: .color(color))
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
    /// Seite „… hat bezahlt.“: Dort trägt der bezahlte Betrag, die übrigen stehen leicht.
    var isLight = false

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
        // So hoch wie nötig: Sonst drückt eine volle Seite in größter Schrift den Betrag klein und kürzt die Zeilen.
        .fixedSize(horizontal: false, vertical: true)
    }

    private var name: some View { Text(title).font(.app(.body, .medium)).foregroundStyle(Palette.ink) }

    private var sum: some View {
        Text(amount).font(.app(.body, isMuted || isLight ? .regular : .medium)).monospacedDigit().lineLimit(1).foregroundStyle(isMuted ? Palette.muted : Palette.ink)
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

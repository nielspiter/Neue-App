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

/// Das Maßband ist die Liste: links ein Strich je Tag, an jedem Fälligkeitstag die Einträge mit einem Balken, dessen Länge
/// der Betrag ist, dazwischen „Heute“. Überfälliges hängt am roten Rückstand. Wie dichte, gleichzeitige und lange
/// überfällige Einträge stehen, regelt `TapeModel`.
struct TapeList<Row: View, Now: View>: View {
    let model: TapeModel
    let today: Date
    /// Vergangenes ist Rückstand (Rechnungen, rot). Abgelaufene Angebote sind nur grau.
    var showsLate = true
    /// Setzt das Band eine andere Zeichnung fort (Seite „… hat bezahlt.“), fehlt das Stück davor.
    var showsLead = true
    /// Anderes Wort in der Kapsel als „Heute“ (Zahltag).
    var nowText: String?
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
            if showsLead { lead }
            ForEach(model.stops) { stop($0) }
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
            .frame(width: Tape.band(isLarge), height: isLarge ? 34 : 20)
            .accessibilityHidden(true)
    }

    private func stop(_ stop: TapeModel.Stop) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if stop.isToday { underToday(stop) }
            ForEach(stop.entries) { entry($0, at: stop) }
        }
        .frame(maxWidth: .infinity, minHeight: stop.minHeight, alignment: .topLeading)
        .background(alignment: .topLeading) {
            TapeSegment(stop: stop, start: date(stop.day), pace: model.pace, isLate: showsLate && stop.isLate)
                .frame(width: Tape.band(isLarge))
        }
        .overlay(alignment: .topLeading) { mark(stop) }
    }

    private func date(_ day: Int) -> Date { Calendar.current.date(byAdding: .day, value: day, to: today) ?? today }

    /// Platz für die Kapsel, dann, was heute gilt.
    @ViewBuilder
    private func underToday(_ stop: TapeModel.Stop) -> some View {
        if hasNow {
            now()
                .padding(.leading, Tape.text(isLarge))
                .padding(.trailing, Tape.margin)
                .padding(.top, isLarge ? 44 : 13)
                .padding(.bottom, 16)
        } else if !stop.entries.isEmpty || isLarge {
            Color.clear.frame(height: isLarge ? 56 : 32)
        }
    }

    // MARK: Datum und Heute

    @ViewBuilder
    private func mark(_ stop: TapeModel.Stop) -> some View {
        if stop.isToday {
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

    private var capsule: some View { TapeCapsule(text: nowText ?? T("scale.today")) }

    private func dateColor(_ stop: TapeModel.Stop) -> Color {
        guard stop.isLate else { return Palette.ink }
        return showsLate ? Palette.alert : Palette.muted
    }

    // MARK: Eintrag

    private func entry(_ entry: TapeModel.Entry, at stop: TapeModel.Stop) -> some View {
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
        .padding(.top, isLarge ? 16 : 11)
        .padding(.leading, Tape.text(isLarge) - Tape.band(isLarge))
        .padding(.trailing, Tape.margin)
        // Groß ragt die Kapsel „Heute“ 28 Punkt in den Eintrag darüber.
        .padding(.bottom, isLarge ? 46 : 19)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .topLeading) { bar(entry, at: stop) }
        .padding(.leading, Tape.band(isLarge))
    }

    private func bar(_ entry: TapeModel.Entry, at stop: TapeModel.Stop) -> some View {
        // Große Schrift: volle Länge, der Balken trennt dann nur die Einträge.
        let share = isLarge ? 1 : model.share(of: entry)
        let color = stop.isLate ? (showsLate ? Palette.alert : Palette.faint) : Palette.ink
        return GeometryReader { proxy in
            let width = max(0, proxy.size.width - Tape.margin) * share * (isGrown ? 1 : 0)
            Group {
                if entry.isPlanned {
                    TapeEnd().stroke(Palette.bandTick, style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
                } else {
                    TapeEnd().fill(color)
                }
            }
            .frame(width: width, height: 6)
        }
        .frame(height: 6)
        .offset(y: -3)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

extension TapeList where Now == EmptyView {
    init(model: TapeModel, today: Date, showsLate: Bool = true, @ViewBuilder row: @escaping (TapeModel.Entry) -> Row) {
        self.init(model: model, today: today, showsLate: showsLate, row: row, now: { EmptyView() })
    }
}

/// Balken: links am Band gerade, rechts rund.
private struct TapeEnd: Shape {
    func path(in rect: CGRect) -> Path {
        UnevenRoundedRectangle(bottomTrailingRadius: 3, topTrailingRadius: 3).path(in: rect)
    }
}

/// „Heute“ auf der Linie, in Knopffarbe.
struct TapeCapsule: View {
    let text: String
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        Text(text)
            .font(.appFixed(isLarge ? 36 : 14.5, .semibold))
            .foregroundStyle(Palette.onButton)
            .padding(.horizontal, isLarge ? 18 : 10)
            .frame(minWidth: 62, minHeight: isLarge ? 52 : 26)
            .background(Palette.button, in: Capsule())
    }
}

/// Ein Stück Band von einer Haltestelle bis zur nächsten: je Tag ein Strich, Montage länger. Gestaucht steht „⋯“.
private struct TapeSegment: View {
    let stop: TapeModel.Stop
    let start: Date
    let pace: CGFloat
    let isLate: Bool

    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Palette.band))
            if isLate {
                let strip = CGRect(x: size.width - Tape.late, y: 0, width: Tape.late, height: size.height)
                context.fill(Path(strip), with: .color(Palette.alert))
            }
            if stop.isSqueezed {
                TapePen.gap(context, x: (size.width - (isLate ? Tape.late : 0)) / 2, y: size.height / 2)
            } else {
                drawDays(context, size: size)
            }
        }
        .accessibilityHidden(true)
    }

    private func drawDays(_ context: GraphicsContext, size: CGSize) {
        // Nach der letzten Haltestelle läuft das Band im Maßstab weiter.
        let step = stop.daysToNext.map { size.height / CGFloat($0) } ?? pace
        let count = stop.daysToNext ?? Int(size.height / pace) + 1
        for day in 1..<max(1, count) {
            TapePen.day(context, y: CGFloat(day) * step, width: size.width, isMonday: TapePen.isMonday(start, plus: day),
                        color: isLate ? Color.white.opacity(0.85) : Palette.bandTick, longest: isLate ? Tape.late : 15)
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

/// Unterzeile der großen Zahl; rechts erklärt ein kleiner Balken einmal, was die Länge bedeutet.
struct TapeCaption: View {
    let text: String
    var showsLegend: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if showsLegend, !typeSize.isAccessibilitySize {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    words.fixedSize()
                    Spacer(minLength: 0)
                    legend
                }
                VStack(alignment: .leading, spacing: 6) {
                    words
                    legend
                }
            }
        } else {
            words
        }
    }

    private var words: some View { Text(text).font(.app(.body)).foregroundStyle(Palette.muted) }

    private var legend: some View {
        HStack(spacing: 7) {
            TapeEnd().fill(Palette.ink).frame(width: 22, height: 6)
            Text(T("tape.legend")).font(.app(.footnote)).foregroundStyle(Palette.muted).lineLimit(1)
        }
        .fixedSize()
        .accessibilityHidden(true)
    }
}

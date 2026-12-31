import SwiftUI
import PhotoCore

/// Neue Gestaltung des Starts (`LookVariant.bold`): das Dringendste groß, darunter der Kalender mit allen datierten Briefen, dann die Liste.
struct KalenderStart: View {
    @Environment(\.today) private var today
    /// Nach Dringlichkeit; der erste steht in der Überschrift.
    let items: [LetterCase]
    let board: FristKalender
    /// „Gratis-Briefe übrig: 2“; `nil` mit Abo.
    let freeText: String?
    let onOpen: ([Stop]) -> Void
    let onShowAll: () -> Void

    private static let limit = 5
    /// iPhone SE: kleinere Überschrift, flachere Wochen.
    private var isTight: Bool { UIScreen.main.bounds.height < 700 }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let first = items.first {
                DringendLetter(item: first, isTight: isTight) { onOpen([.letter(first)]) }
                if asksArrival(first) {
                    Button { onOpen([.letter(first), .part(.receipt)]) } label: { ArrivalLabel() }
                        .buttonStyle(.plain)
                        .padding(.top, 12)
                }
            }
            FristKalenderView(board: board, isTight: isTight) { id in
                if let item = items.first(where: { $0.id == id }) { onOpen([.letter(item)]) }
            }
            .padding(.top, isTight ? 12 : 18)
            others.padding(.top, 10)
            footer.padding(.top, 24)
        }
    }

    private func asksArrival(_ item: LetterCase) -> Bool {
        guard let analysis = item.analysis else { return false }
        return NextMove.pick(for: item, analysis, asksReminder: false, now: today) == .askArrival
    }

    private var others: some View {
        let rest: [LetterCase] = Array(items.dropFirst())
        return VStack(alignment: .leading, spacing: 4) {
            ForEach(rest.prefix(Self.limit)) { item in
                LaterLetter(item: item) { onOpen([.letter(item)]) }
            }
            if rest.count > Self.limit {
                Button(T("home.all"), action: onShowAll).buttonStyle(.textLink)
            }
        }
    }

    private var footer: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                if let freeText {
                    Text(freeText).fixedSize()
                    Spacer(minLength: 0)
                }
                Text(T("home.noAdvice")).fixedSize()
            }
            VStack(alignment: .leading, spacing: 4) {
                if let freeText { Text(freeText) }
                Text(T("home.noAdvice"))
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .font(.post(.subheadline))
        .foregroundStyle(Palette.soft)
    }
}

/// „Ankunftstag angeben“ direkt unter der Überschrift, wenn der sichere Tag vorbei ist.
private struct ArrivalLabel: View {
    var body: some View {
        Text(NextMove.askArrival.title)
            .font(.post(.body, strong: true))
            .foregroundStyle(Palette.ink)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 20)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 48)
            .background(Palette.field, in: Capsule())
            .contentShape(Capsule())
    }
}

/// Überschrift der neuen Gestaltung: wie `NextLetter`, dazu fett, wenn der sichere Tag vorbei ist.
private struct DringendLetter: View {
    @Environment(\.today) private var today
    @ScaledMetric(relativeTo: .largeTitle) private var bigSize: CGFloat = 40
    let item: LetterCase
    let isTight: Bool
    let onOpen: () -> Void

    var body: some View {
        let headline = Headline(item, now: today)
        let size: CGFloat = min(bigSize, 50) * (isTight ? 0.85 : 1)
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: isTight ? 2 : 4) {
                    if let when = headline.when {
                        Text(when).lineLimit(1).minimumScaleFactor(0.5).marked(tail: 26).padding(.bottom, 2)
                    }
                    if let time = headline.time { Text(time) }
                    Text(headline.what).lineLimit(3).minimumScaleFactor(0.7)
                }
                .font(.post(fixed: size))
                .foregroundStyle(Palette.ink)
                HStack(spacing: 10) {
                    note(headline)
                    Spacer(minLength: 0)
                    Chevron()
                }
                .padding(.top, 6)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(item.title)
    }

    /// Der sichere Tag ist vorbei, und das Datum ist nicht nur geschätzt.
    private var isOver: Bool {
        guard let due = item.nextDue(now: today) else { return false }
        return due.isSafeDayOver(now: today) && !due.isOpen
    }

    @ViewBuilder
    private func note(_ headline: Headline) -> some View {
        if isOver {
            VStack(alignment: .leading, spacing: 2) {
                if !item.sender.isEmpty { Text(item.sender).foregroundStyle(Palette.soft) }
                Text(T("safe.over.short").sentenceStart).font(.post(.body, strong: true)).foregroundStyle(Palette.ink)
            }
            .font(.post(.body))
        } else {
            Text(headline.note).font(.post(.body)).foregroundStyle(Palette.soft)
        }
    }
}

/// Wochen mit den Tagen der Briefe. Tage mit Brief lassen sich antippen, die übrigen überspringt VoiceOver.
private struct FristKalenderView: View {
    @ScaledMetric(relativeTo: .body) private var numberSize: CGFloat = 20
    @ScaledMetric(relativeTo: .caption) private var wordSize: CGFloat = 12.5
    let board: FristKalender
    let isTight: Bool
    let onOpen: (UUID) -> Void

    /// Bis vier Wochen wie im Entwurf 50 Punkt je Woche, darüber und auf dem SE 44.
    private var rowHeight: CGFloat {
        let base: CGFloat = isTight || board.weeks.count > 4 ? 44 : 50
        let growth: CGFloat = max(0, min(numberSize, 26) - 20) + max(0, min(wordSize, 17) - 12.5)
        return base + growth * 1.2
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(Array(board.weekdayNames(locale: AppLang.locale).enumerated()), id: \.offset) { _, name in
                    Text(name).lineLimit(1).minimumScaleFactor(0.7).frame(maxWidth: .infinity)
                }
            }
            .font(.post(fixed: min(wordSize, 17) + 0.5, strong: false))
            .foregroundStyle(Palette.soft)
            .padding(.bottom, 4)
            .accessibilityHidden(true)
            ForEach(board.weeks.indices, id: \.self) { index in row(index) }
        }
        .accessibilityElement(children: .contain)
    }

    private func row(_ index: Int) -> some View {
        HStack(spacing: 0) {
            ForEach(board.weeks[index].indices, id: \.self) { column in
                cell(board.weeks[index][column], board.mark(week: index, column: column))
            }
        }
        .background {
            if let band = board.band(inWeek: index) {
                GeometryReader { geo in bandShape(band, geo.size) }
            }
        }
    }

    /// Beginnt die Woche mit heute, kommt der Strich vom Rand des iPhones.
    private func bandShape(_ band: ClosedRange<Int>, _ size: CGSize) -> some View {
        let column: CGFloat = size.width / 7
        let overhang: CGFloat = band.lowerBound == 0 ? Post.margin + 8 : 0
        let from: CGFloat = CGFloat(band.lowerBound) * column - overhang
        let to: CGFloat = CGFloat(band.upperBound + 1) * column
        return MarkerBand(seed: 2).fill(Palette.marker)
            .frame(width: max(to - from, 1), height: max(size.height - 8, 1))
            .offset(x: from, y: 4)
    }

    @ViewBuilder
    private func cell(_ day: Date, _ mark: FristKalender.Mark) -> some View {
        let here: [KalenderBrief] = board.letters(on: day)
        if here.isEmpty {
            face(day, mark, here).accessibilityHidden(true)
        } else if here.count == 1, let only = here.first {
            Button { onOpen(only.id) } label: { face(day, mark, here) }
                .buttonStyle(.plain)
                .accessibilityLabel(spoken(day, here))
        } else {
            Menu {
                ForEach(here) { letter in
                    Button(letter.spoken) { onOpen(letter.id) }
                }
            } label: { face(day, mark, here) }
                .accessibilityLabel(spoken(day, here))
        }
    }

    private func spoken(_ day: Date, _ here: [KalenderBrief]) -> String {
        let date: String = "\(day.weekdayName), \(day.dayMonth)"
        let parts: [String] = [date] + here.map { $0.spoken }
        return parts.joined(separator: ". ")
    }

    /// Das kleine Wort unter der Zahl: Betrag oder Uhrzeit, sonst „heute“, am Ersten der Monat.
    private func word(_ day: Date, _ here: [KalenderBrief]) -> String? {
        if here.count > 1 { return T("day.count", here.count) }
        if let only = here.first { return only.text }
        if board.isToday(day) { return T("deadline.today.appear") }
        return TextLanguage.calendar.component(.day, from: day) == 1 ? day.formatted(AppLang.dateStyle().month(.abbreviated)) : nil
    }

    private func color(_ day: Date, _ mark: FristKalender.Mark) -> Color {
        switch mark {
        case .band, .block: return Palette.markerInk
        case .line, .dashed: return Palette.ink
        case .none: return board.isBeforeLead(day) ? Palette.ink : Palette.soft
        }
    }

    private func face(_ day: Date, _ mark: FristKalender.Mark, _ here: [KalenderBrief]) -> some View {
        let isStrong: Bool = !here.isEmpty || board.isToday(day)
        return VStack(spacing: -2) {
            Text(String(TextLanguage.calendar.component(.day, from: day)))
                .font(.post(fixed: min(numberSize, 26), strong: isStrong))
                .lineLimit(1)
            if let small = word(day, here) {
                Text(small).font(.post(fixed: min(wordSize, 17), strong: !here.isEmpty))
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                    .padding(.horizontal, 3)
            }
        }
        .foregroundStyle(color(day, mark))
        .frame(maxWidth: .infinity, minHeight: rowHeight, maxHeight: rowHeight)
        .background {
            if mark == .block { MarkerBand(seed: 5).fill(Palette.marker).padding(.horizontal, 2).padding(.vertical, 4) }
        }
        .overlay(alignment: .bottom) { underline(mark) }
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private func underline(_ mark: FristKalender.Mark) -> some View {
        switch mark {
        case .line:
            MarkerBand(seed: 5).fill(Palette.marker).frame(width: 41, height: 4)
        case .dashed:
            DashedMark().stroke(Palette.marker, style: StrokeStyle(lineWidth: 4, dash: [8, 5])).frame(width: 41, height: 4)
        case .none, .band, .block:
            EmptyView()
        }
    }
}

/// Gestrichelter Marker für eine geschätzte Frist.
private struct DashedMark: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

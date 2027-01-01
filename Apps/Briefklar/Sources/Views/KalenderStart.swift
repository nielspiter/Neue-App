import SwiftUI
import PhotoCore

/// Neue Gestaltung des Starts (`LookVariant.bold`): das Dringendste groß, darunter der Kalender mit allen datierten Briefen, dann die Liste.
struct KalenderStart: View {
    @Environment(\.today) private var today
    /// Unterkante des ersten Bilds, vom Anfang des Inhalts gezählt (`HomeView` misst sie).
    @Environment(\.postFold) private var fold
    @ScaledMetric(relativeTo: .subheadline) private var cueHeight: CGFloat = MoreLettersCue.height
    /// Wo die Liste im Inhalt beginnt.
    @State private var listTop: CGFloat?
    /// Nach Dringlichkeit; der erste steht in der Überschrift.
    let items: [LetterCase]
    let board: FristKalender
    let onOpen: ([Stop]) -> Void
    let onShowAll: () -> Void

    private static let limit = 5
    /// Koordinaten des rollenden Inhalts auf dem Start.
    static let contentSpace = "startInhalt"
    /// iPhone SE: kleinere Überschrift, flachere Wochen.
    static var isTight: Bool { UIScreen.main.bounds.height < 700 }
    /// Auf großen iPhones (Air, Plus, Pro Max) bleibt unter zwei Wochen Platz für größere Listeneinträge.
    /// Steht oben „Heute klären“, sind die übrigen Briefe kleiner.
    private static func letterSize(isCrowded: Bool) -> LaterLetter.Size {
        let screen: CGSize = UIScreen.main.bounds.size
        if isCrowded { return screen.width < 390 ? .calmCompact : .calm }
        if screen.width < 390 { return .compact }
        return screen.height >= 900 ? .roomy : .standard
    }

    var body: some View {
        let isTight: Bool = Self.isTight
        let asks: Bool = items.first.map { asksArrival($0) } ?? false
        let calendarGap: CGFloat = isTight ? (asks ? 14 : 10) : 18
        let listGap: CGFloat = isTight ? 2 : (asks ? 8 : 14)
        VStack(alignment: .leading, spacing: 0) {
            if let first = items.first {
                DringendLetter(item: first, isTight: isTight) { onOpen([.letter(first)]) }
                if asks {
                    // Der eine Schritt, der jetzt zählt, als dieselbe Frage wie auf der Seite dahinter („Ankunftstag angeben“ war unklar).
                    Button(T("receipt.title")) { onOpen([.letter(first), .part(.receipt)]) }
                        .buttonStyle(.ink)
                        .padding(.top, isTight ? 12 : 16)
                }
            }
            FristKalenderView(board: board, isTight: isTight, isQuiet: asks) { id in
                if let item = items.first(where: { $0.id == id }) { onOpen([.letter(item)]) }
            }
            .padding(.top, calendarGap)
            others(isCrowded: asks).padding(.top, listGap)
        }
    }

    private func asksArrival(_ item: LetterCase) -> Bool {
        guard let analysis = item.analysis else { return false }
        return NextMove.pick(for: item, analysis, asksReminder: false, now: today) == .askArrival
    }

    /// Kein Brief steht beim Öffnen halb unter der Fußzeile: Er beginnt ganz darunter, und `MoreLettersCue` sagt, dass noch etwas kommt.
    private func others(isCrowded: Bool) -> some View {
        let rest: [LetterCase] = Array(items.dropFirst())
        let shown: [LetterCase] = Array(rest.prefix(Self.limit))
        let size: LaterLetter.Size = Self.letterSize(isCrowded: isCrowded)
        let gap: CGFloat = Self.isTight ? 4 : (size == .roomy ? 20 : 8)
        return FoldStack(fold: listFold, gap: .greatestFiniteMagnitude, cue: cueHeight) {
            ForEach(shown) { item in
                LaterLetter(item: item, size: size) { onOpen([.letter(item)]) }
                    .padding(.top, item.id == shown.first?.id ? 0 : gap)
            }
            if rest.count > Self.limit {
                Button(T("home.all"), action: onShowAll).buttonStyle(.textLink).padding(.top, gap)
            }
        }
        .background {
            GeometryReader { geo in
                let top: CGFloat = geo.frame(in: .named(Self.contentSpace)).minY
                Color.clear
                    .onAppear { listTop = top }
                    .onChange(of: top) { _, new in listTop = new }
            }
        }
    }

    private var listFold: PostFold? {
        guard let fold, let listTop else { return nil }
        return PostFold(limit: fold.limit - listTop, next: fold.next - listTop)
    }
}

/// Steht über der Fußzeile, solange darunter noch Briefe kommen. Ohne diesen Hinweis sähe die Liste fertig aus.
struct MoreLettersCue: View {
    static let height: CGFloat = 24
    @ScaledMetric(relativeTo: .subheadline) private var scaledHeight: CGFloat = MoreLettersCue.height

    var body: some View {
        HStack(spacing: 6) {
            Text(T("home.more")).font(.post(.subheadline, strong: true)).lineLimit(1)
            Image(systemName: "chevron.down").font(.system(size: 12, weight: .bold))
        }
        .foregroundStyle(Palette.ink)
        .frame(maxWidth: .infinity, minHeight: scaledHeight, maxHeight: scaledHeight)
        .background(Palette.surface)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// „Gratis-Briefe übrig“ und „Keine Rechtsberatung“, nebeneinander oder untereinander.
struct KalenderFooter: View {
    let freeText: String?
    /// Fest über der Leiste: größer und in Tinte statt grau.
    var isFixed = false

    var body: some View {
        ViewThatFits(in: .horizontal) {
            if isFixed { line.font(.post(size: 16, like: .subheadline)) }
            line
            VStack(alignment: .leading, spacing: 4) {
                if let freeText { Text(freeText) }
                Text(T("home.noAdvice"))
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .font(.post(.subheadline))
        .foregroundStyle(isFixed ? Palette.ink : Palette.soft)
    }

    private var line: some View {
        HStack(spacing: 12) {
            if let freeText {
                Text(freeText).fixedSize()
                Spacer(minLength: 0)
            }
            Text(T("home.noAdvice")).fixedSize()
        }
    }
}

/// Überschrift der neuen Gestaltung: wie `NextLetter`. Ist der sichere Tag vorbei, steht „Heute klären“ vorn statt „Bis 24. Dezember“.
private struct DringendLetter: View {
    @Environment(\.today) private var today
    @ScaledMetric(relativeTo: .largeTitle) private var bigSize: CGFloat = 40
    let item: LetterCase
    let isTight: Bool
    let onOpen: () -> Void

    var body: some View {
        let headline = Headline(item, now: today)
        let over: SafeDayOver? = SafeDayOver(item, now: today)
        let size: CGFloat = min(bigSize, 50) * (isTight ? 0.85 : 1)
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: lineGap(isOver: over != nil)) {
                    if let when = over?.today ?? headline.when {
                        Text(when).lineLimit(1).minimumScaleFactor(0.5).marked(tail: 26).padding(.bottom, 2)
                    }
                    if let over {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(over.day).font(.post(fixed: size * 0.6)).lineLimit(3).minimumScaleFactor(0.8)
                            if let why = over.why { Text(why).font(.post(size: isTight ? 16 : 17, like: .body)) }
                        }
                    } else {
                        if let time = headline.time { Text(time) }
                        Text(headline.what).lineLimit(3).minimumScaleFactor(0.7)
                    }
                }
                .font(.post(fixed: size))
                .foregroundStyle(Palette.ink)
                HStack(spacing: 10) {
                    note(headline, over)
                    Spacer(minLength: 0)
                    Chevron()
                }
                .padding(.top, over == nil ? 6 : 10)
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

    /// Unter „Heute klären“ steht ein kleinerer Satz: Er braucht Abstand zum gelben Strich.
    private func lineGap(isOver: Bool) -> CGFloat {
        if isOver { return isTight ? 8 : 10 }
        return isTight ? 2 : 4
    }

    @ViewBuilder
    private func note(_ headline: Headline, _ over: SafeDayOver?) -> some View {
        if let over {
            ViewThatFits(in: .horizontal) {
                // iPhone SE: Passt beides in eine Zeile, gewinnt die Seite Luft.
                if isTight, !item.sender.isEmpty {
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Text(over.what).font(.post(.body, strong: true)).foregroundStyle(Palette.ink).fixedSize()
                        Text(item.sender).foregroundStyle(Palette.soft).fixedSize()
                    }
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(over.what).font(.post(.body, strong: true)).foregroundStyle(Palette.ink)
                    if !item.sender.isEmpty { Text(item.sender).foregroundStyle(Palette.soft) }
                }
            }
            .font(.post(.body))
        } else {
            Text(headline.note).font(.post(.body)).foregroundStyle(Palette.soft)
        }
    }
}

/// Wochen mit den Tagen der Briefe. Tage mit Brief lassen sich antippen, die übrigen überspringt VoiceOver.
private struct FristKalenderView: View {
    @ScaledMetric(relativeTo: .body) private var numberSize: CGFloat = 22
    @ScaledMetric(relativeTo: .caption) private var wordSize: CGFloat = 13.5
    @ScaledMetric(relativeTo: .caption) private var weekdaySize: CGFloat = 16
    let board: FristKalender
    let isTight: Bool
    /// Unter „Heute klären“: flacher und mit grauen Wochentagen, damit Warnung und Knopf allein zählen.
    let isQuiet: Bool
    let onOpen: (UUID) -> Void

    private var number: CGFloat { min(numberSize, 28) }
    private var small: CGFloat { min(wordSize, 18) }
    /// Feste Zeilen für Wort, Zahl und Wort: So stehen alle Zahlen einer Woche auf einer Linie, auch neben „heute“ und „Dez“.
    private var numberLine: CGFloat { number * 1.12 }
    private var wordLine: CGFloat { small * 1.15 }

    /// 52 Punkt je Woche, unter „Heute klären“ 46, auf dem SE 44. Steht irgendwo ein Wort über der Zahl, werden beide Wochen gleich höher.
    private var rowHeight: CGFloat {
        let base: CGFloat = isTight ? 44 : (isQuiet ? 46 : 52)
        let growth: CGFloat = max(0, number - 22) + max(0, small - 13.5)
        let plain: CGFloat = base + growth * 1.2
        guard board.weeks.indices.contains(where: { board.hasWordAbove(inWeek: $0) }) else { return plain }
        return max(plain, numberLine + 2 * wordLine + (isTight ? 1 : 4))
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(Array(board.weekdayNames(locale: AppLang.locale).enumerated()), id: \.offset) { _, name in
                    Text(name).lineLimit(1).minimumScaleFactor(0.7).frame(maxWidth: .infinity)
                }
            }
            .font(.post(fixed: min(weekdaySize, 20), strong: false))
            .foregroundStyle(isQuiet ? Palette.soft : Palette.ink)
            .padding(.bottom, 4)
            .accessibilityHidden(true)
            ForEach(board.weeks.indices, id: \.self) { index in
                if index == 1, board.hasGap { gap }
                row(index)
            }
        }
        .accessibilityElement(children: .contain)
    }

    /// Hier fehlen Wochen: eine Linie und der Beginn der nächsten gezeigten Woche, damit beide nicht wie aufeinanderfolgend aussehen.
    private var gap: some View {
        let start: Date = board.weeks[1].first ?? board.today
        let calendar = TextLanguage.calendar
        let sameYear: Bool = calendar.component(.year, from: start) == calendar.component(.year, from: board.today)
        return HStack(spacing: 10) {
            Text(T("day.weekFrom", sameYear ? start.dayMonth : start.dayMonthYear))
                .font(.post(fixed: min(wordSize, 18) + 1.5, strong: true))
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .layoutPriority(1)
            Rectangle().fill(Palette.ring).frame(height: 1).accessibilityHidden(true)
        }
        .padding(.top, isTight ? 6 : 12)
        .padding(.bottom, 4)
    }

    private func row(_ index: Int) -> some View {
        let isTall: Bool = board.hasWordAbove(inWeek: index)
        return HStack(spacing: 0) {
            ForEach(board.weeks[index].indices, id: \.self) { column in
                cell(board.weeks[index][column], board.style(week: index, column: column), isTall: isTall)
            }
        }
        .background {
            if let band = board.band(inWeek: index) {
                GeometryReader { geo in bandShape(band, geo.size, inset: Self.markerInset(isTall)) }
            }
        }
    }

    /// Mit einem Wort über der Zahl füllt der Inhalt die Zeile: Dann reicht auch das Gelb über die ganze Höhe.
    private static func markerInset(_ isTall: Bool) -> CGFloat { isTall ? 0 : 4 }

    /// Beginnt die Woche mit heute, kommt der Strich vom Rand des iPhones.
    private func bandShape(_ band: ClosedRange<Int>, _ size: CGSize, inset: CGFloat) -> some View {
        let column: CGFloat = size.width / 7
        let overhang: CGFloat = band.lowerBound == 0 ? Post.margin + 8 : 0
        let from: CGFloat = CGFloat(band.lowerBound) * column - overhang
        let to: CGFloat = CGFloat(band.upperBound + 1) * column
        return MarkerBand(seed: 2).fill(Palette.marker)
            .frame(width: max(to - from, 1), height: max(size.height - 2 * inset, 1))
            .offset(x: from, y: inset)
    }

    @ViewBuilder
    private func cell(_ day: Date, _ style: FristKalender.DayStyle, isTall: Bool) -> some View {
        let here: [KalenderBrief] = board.letters(on: day)
        if here.isEmpty {
            face(day, style, here, isTall: isTall).accessibilityHidden(true)
        } else if here.count == 1, let only = here.first {
            Button { onOpen(only.id) } label: { face(day, style, here, isTall: isTall) }
                .buttonStyle(.plain)
                .accessibilityLabel(spoken(day, here))
        } else {
            Menu {
                ForEach(here) { letter in
                    Button(letter.spoken) { onOpen(letter.id) }
                }
            } label: { face(day, style, here, isTall: isTall) }
                .accessibilityLabel(spoken(day, here))
        }
    }

    private func spoken(_ day: Date, _ here: [KalenderBrief]) -> String {
        let date: String = "\(day.weekdayName), \(day.dayMonth)"
        let parts: [String] = [date] + here.map { $0.spoken }
        return parts.joined(separator: ". ")
    }

    /// Das kleine Wort am Tag: Betrag oder Uhrzeit, sonst „heute“. Es steht unter der Zahl, am ersten Tag eines Monats darüber.
    private func word(_ day: Date, _ here: [KalenderBrief]) -> String? {
        if here.count > 1 { return T("day.count", here.count) }
        if let only = here.first { return only.text }
        return board.isToday(day) ? T("deadline.today.appear") : nil
    }

    /// Kräftig sind nur heute und Tage mit Brief. Kommende Tage sind grau, vergangene ohne Brief blasser.
    private func color(_ style: FristKalender.DayStyle, hasLetter: Bool) -> Color {
        if style.isFilled || style.isOnBand { return Palette.markerInk }
        if style.isPast { return hasLetter ? Palette.soft : Palette.ring }
        return hasLetter || style.hasRing ? Palette.ink : Palette.soft
    }

    private func face(_ day: Date, _ style: FristKalender.DayStyle, _ here: [KalenderBrief], isTall: Bool) -> some View {
        let isStrong: Bool = style.hasRing || (!here.isEmpty && !style.isPast)
        let note: String? = word(day, here)
        let isAbove: Bool = board.putsWordAbove(day)
        // Heute: Der Ring umschließt nur die Zahl, das Wort steht frei daran. Um beides herum stieß „dzisiaj“ an den Rand.
        return VStack(spacing: 0) {
            if isTall { wordText(isAbove ? note : nil, style, here) }
            Text(String(TextLanguage.calendar.component(.day, from: day)))
                .font(.post(fixed: number, strong: isStrong))
                .lineLimit(1)
                .frame(height: numberLine)
                .padding(.horizontal, style.hasRing ? 7 : 0)
                .overlay { if style.hasRing { ring(style) } }
            if board.namesMonth(day) { monthText(day, style) } else { wordText(note, style, here) }
        }
        .foregroundStyle(color(style, hasLetter: !here.isEmpty))
        .frame(maxWidth: .infinity, minHeight: rowHeight, maxHeight: rowHeight)
        .background {
            if style.isFilled {
                MarkerBand(seed: 5).fill(Palette.marker).padding(.horizontal, 2).padding(.vertical, Self.markerInset(isTall))
            }
        }
        .overlay(alignment: .bottom) { underline(style.line) }
        .contentShape(Rectangle())
    }

    /// Ohne Wort bleibt die Zeile leer stehen, damit die Zahlen auf einer Linie bleiben.
    private func wordText(_ text: String?, _ style: FristKalender.DayStyle, _ here: [KalenderBrief]) -> some View {
        let isStrong: Bool = style.hasRing || (!here.isEmpty && !style.isPast)
        return Text(text ?? " ")
            .font(.post(fixed: small, strong: isStrong))
            .lineLimit(1)
            .minimumScaleFactor(0.65)
            // Der Betrag bleibt auch an einem vergangenen Tag gut lesbar.
            .foregroundStyle(style.isPast ? Palette.soft : color(style, hasLetter: !here.isEmpty))
            .padding(.horizontal, style.hasRing ? 1 : 4)
            .fixedSize(horizontal: false, vertical: true)
            .frame(height: wordLine)
    }

    /// „Jan“ direkt unter der Zahl seines ersten gezeigten Tages, auf gleicher Höhe wie „Dez“.
    private func monthText(_ day: Date, _ style: FristKalender.DayStyle) -> some View {
        Text(day.formatted(AppLang.dateStyle().month(.abbreviated)))
            .font(.post(fixed: small, strong: false))
            .lineLimit(1)
            .minimumScaleFactor(0.65)
            .foregroundStyle(style.isFilled || style.isOnBand ? Palette.markerInk : Palette.soft)
            .fixedSize(horizontal: false, vertical: true)
            .frame(height: wordLine)
    }

    private func ring(_ style: FristKalender.DayStyle) -> some View {
        RoundedRectangle(cornerRadius: 9, style: .continuous)
            .strokeBorder(style.isFilled || style.isOnBand ? Palette.markerInk : Palette.ink, lineWidth: 2)
    }

    @ViewBuilder
    private func underline(_ line: FristKalender.DayStyle.Line) -> some View {
        switch line {
        case .marker:
            MarkerBand(seed: 5).fill(Palette.marker).frame(width: 41, height: 4)
        case .dashed:
            DashedMark().stroke(Palette.marker, style: StrokeStyle(lineWidth: 4, dash: [8, 5])).frame(width: 41, height: 4)
        case .past:
            Capsule().fill(Palette.ring).frame(width: 28, height: 2).padding(.bottom, 2)
        case .none:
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

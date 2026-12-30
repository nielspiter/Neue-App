import SwiftUI
import PhotoCore

/// Der beste Moment: „… hat bezahlt.“ Der Rückstand am Maßband wird Limette und öffnet sich zum Block mit dem Betrag, vom
/// Fälligkeitstag bis zum Zahltag. Darunter steht ehrlich, was noch offen ist und wann es kommt. „Rückgängig“ nimmt die eben
/// erfasste Zahlung zurück.
struct PaidView: View {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    @Environment(\.dynamicTypeSize) private var typeSize
    let moment: PaidMoment

    /// So viele der nächsten Rechnungen stehen darunter; alle stehen auf der Startseite.
    private static let shown = 3

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let doc = store.document(moment.id)
        Group {
            if isLarge { largePage(doc) } else { page(doc) }
        }
        // Hart: Der Block rollt unter die Uhr, und ein weicher Rand läge als heller Schleier auf Limette.
        .coversStatusBar(isSoft: false)
    }

    private func page(_ doc: BillingDocument?) -> some View {
        FooterPage {
            VStack(alignment: .leading, spacing: 0) {
                headline(doc, font: .appSize(46, .light, relativeTo: .largeTitle))
                block(doc).padding(.top, 44)
                stillOpen(PaidSpan(due: doc?.dueDate, paid: moment.date).dayPace)
            }
            .padding(.top, 16)
        } footer: {
            VStack(spacing: 2) {
                Button(T("common.done")) { close() }.buttonStyle(InkPillStyle())
                HStack(spacing: 8) {
                    undoButton
                    if let doc { Button(T("paid.show")) { show(doc) }.buttonStyle(QuietButtonStyle()) }
                }
            }
        }
    }

    /// Sehr große Schrift: Fest steht nur „Fertig“, alles andere rollt, die nächsten Rechnungen ohne Band.
    private func largePage(_ doc: BillingDocument?) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                headline(doc, font: .appFixed(50, .light))
                block(doc).padding(.top, 20)
                VStack(alignment: .leading, spacing: 0) {
                    if let doc { largeShow(doc) }
                    undoButton
                    Hairline()
                    largeOpen
                }
                .padding(.horizontal, 20)
            }
            .padding(.top, 8)
            .padding(.bottom, 56)
        }
        .background(Palette.canvas.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button(T("common.done")) { close() }
                .buttonStyle(InkPillStyle())
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .background { Palette.canvas.ignoresSafeArea(edges: .bottom) }
                .overlay(alignment: .top) {
                    fade(from: .bottom).offset(y: -Self.fadeHeight)
                }
        }
    }

    private static let fadeHeight: CGFloat = 44

    /// Weich auslaufend über fast eine Zeile, damit am Rand kein Buchstabe hart abgeschnitten ist.
    private func fade(from edge: UnitPoint) -> some View {
        LinearGradient(colors: [Palette.canvas, Palette.canvas.opacity(0)], startPoint: edge, endPoint: edge == .top ? .bottom : .top)
            .frame(height: Self.fadeHeight)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private func headline(_ doc: BillingDocument?, font: Font) -> some View {
        Text(title(doc))
            .font(font)
            .tracking(-1)
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
            .padding(.horizontal, 20)
    }

    private func block(_ doc: BillingDocument?) -> some View {
        PaidBlock(due: doc?.dueDate, moment: moment, number: doc.map { $0.kind.title + " " + $0.number } ?? "",
                  isToday: store.today.days(to: moment.date) == 0)
    }

    private var undoButton: some View {
        Button {
            Haptics.tap()
            navigator.undoPaid(in: store)
        } label: {
            Text(T("paid.undo"))
                .font(isLarge ? .app(.body, .medium) : .app(.subheadline, .semibold))
                .frame(maxWidth: .infinity, alignment: isLarge ? .leading : .center)
                .padding(.vertical, isLarge ? 14 : 0)
        }
        .buttonStyle(QuietButtonStyle())
        .accessibilityHint(T("paid.undo.hint"))
    }

    private func largeShow(_ doc: BillingDocument) -> some View {
        Button { show(doc) } label: {
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(T("paid.show")).font(.app(.body, .medium)).foregroundStyle(Palette.ink)
                        Text(doc.number).font(.app(.subheadline)).monospacedDigit().foregroundStyle(Palette.muted)
                            .lineLimit(1).minimumScaleFactor(0.6)
                    }
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                    RowArrow()
                }
                .padding(.vertical, 18)
                Hairline()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var largeOpen: some View {
        let open = store.outstandingEntries
        return VStack(alignment: .leading, spacing: 0) {
            openSum(open).padding(.vertical, 18)
            ForEach(next(of: open)) { entry in
                if let doc = store.document(entry.id) {
                    Hairline()
                    VStack(alignment: .leading, spacing: 0) {
                        if let due = doc.dueDate {
                            Text(ScalePen.shortDate(due)).font(.app(.body, .semibold)).monospacedDigit().foregroundStyle(Palette.ink)
                        }
                        nextRow(doc)
                    }
                    .padding(.vertical, 18)
                }
            }
        }
    }

    private func show(_ doc: BillingDocument) {
        navigator.paid = nil
        navigator.open(doc)
    }

    private func close() {
        navigator.closeAll()
        navigator.tab = "invoices"
    }

    private func title(_ doc: BillingDocument?) -> String {
        guard let name = doc?.customer.name, !name.isEmpty else { return T("paid.title.plain") }
        return T("paid.title", name)
    }

    // MARK: Was noch offen ist

    /// Die nächsten offenen Rechnungen. Schon Überfälliges steht im Satz.
    private func next(of open: [TapeModel.Entry]) -> [TapeModel.Entry] {
        Array(open.filter { entry in entry.due.map { moment.date.days(to: $0) >= 0 } ?? false }.prefix(Self.shown))
    }

    /// Das Band läuft unter dem Block weiter, im selben Maß.
    private func stillOpen(_ pace: CGFloat) -> some View {
        let open = store.outstandingEntries
        let model = TapeModel(next(of: open), today: moment.date, pace: pace)
        return TapeList(model: model, today: moment.date, above: PaidSpan.below, row: { entry in
            if let doc = store.document(entry.id) { nextRow(doc) }
        }, now: {
            openSum(open)
        })
    }

    @ViewBuilder
    private func openSum(_ open: [TapeModel.Entry]) -> some View {
        let late = store.invoices(in: .overdue).count
        if open.isEmpty {
            Text(T("start.allPaid")).font(.app(.body, .semibold)).foregroundStyle(Palette.ink)
        } else {
            VStack(alignment: .leading, spacing: 0) {
                SideBySide(alignment: .firstTextBaseline) {
                    Text(T("paid.stillOpen"))
                } trailing: {
                    Text(open.reduce(0) { $0 + $1.cents }.euro).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
                }
                .font(.app(.body, .semibold))
                .foregroundStyle(Palette.ink)
                // Alles im Ziel: Das zeigen schon die Tage darunter.
                if late > 0 {
                    Text(Self.countText(open.count, late: late)).font(.app(.subheadline)).foregroundStyle(Palette.muted)
                }
            }
            .accessibilityElement(children: .combine)
        }
    }

    private func nextRow(_ doc: BillingDocument) -> some View {
        let days = doc.dueDate.map { store.today.days(to: $0) }
        return TapeText(title: doc.customer.name.isEmpty ? T("doc.noCustomer") : doc.customer.name, amount: doc.totals.dueCents.euro,
                        details: days.map { [TapeText.Detail(text: TapeModel.dueText($0), tone: $0 < 0 ? .alert : .quiet)] } ?? [], isLight: true)
            .accessibilityElement(children: .combine)
    }

    static func countText(_ count: Int, late: Int) -> String {
        if count == 1 { return late == 0 ? T("paid.open.one") : T("paid.open.oneLate") }
        if late > 0 { return T("paid.open.some", count, late) }
        return count == 2 ? T("paid.open.both") : T("paid.open.all", count)
    }
}

/// Der bezahlte Zeitraum als ein Block in Limette: oben der Fälligkeitstag, unten der Zahltag, dazwischen Betrag und Rechnung.
/// Schrift, Striche und Kapsel darauf sind immer schwarz.
private struct PaidBlock: View {
    let due: Date?
    let moment: PaidMoment
    let number: String
    let isToday: Bool
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// 0: noch rot am Band, 1: der Rückstand ist Limette.
    @State private var turned: CGFloat = 0
    /// Der Block hat sich nach rechts geöffnet.
    @State private var isOpen = false
    @State private var isChecked = false

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var isShown: Bool { isOpen || reduceMotion }

    var body: some View {
        let span = PaidSpan(due: due, paid: moment.date)
        Group {
            if isLarge { largeContent(span) } else { content(span) }
        }
        .foregroundStyle(Palette.onLime)
        .opacity(isShown ? 1 : 0)
        .padding(.leading, Tape.text(isLarge))
        .padding(.trailing, Tape.margin)
        .frame(maxWidth: .infinity, minHeight: isLarge ? 0 : height(span), alignment: .topLeading)
        .background(alignment: .leading) {
            PaidStrip(span: span, due: due, isLarge: isLarge, turned: reduceMotion ? 1 : turned)
                .frame(width: Tape.band(isLarge))
                .accessibilityHidden(true)
        }
        .overlay(alignment: .bottomLeading) {
            if !isLarge { capsule }
        }
        .background {
            Palette.lime.scaleEffect(x: isShown ? 1 : 0, anchor: .leading)
        }
        .opacity(reduceMotion && !isChecked ? 0 : 1)
        .accessibilityElement(children: .combine)
        .task { await play() }
    }

    /// Pünktlich oder früher bezahlt: kein Zeitraum, nur Betrag und Zahltag.
    private func height(_ span: PaidSpan) -> CGFloat {
        span.late > 0 ? PaidSpan.above + span.height + PaidSpan.below : PaidSpan.least
    }

    private var capsule: some View {
        TapeCapsule(text: isToday ? T("scale.today") : ScalePen.shortDate(moment.date), isOnLime: true)
            .fixedSize()
            .padding(.leading, 10)
            .padding(.bottom, PaidSpan.below - 13)
            .accessibilityHidden(isToday)
    }

    private func content(_ span: PaidSpan) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if span.late > 0 {
                Text(T("paid.due")).font(.app(.body)).frame(minHeight: 22).padding(.top, PaidSpan.above - 11)
            }
            amount(64).padding(.top, 10)
            numberLine
            Spacer(minLength: 6)
            HStack(alignment: .center, spacing: 12) {
                paidLine(span)
                Spacer(minLength: 0)
                check(36)
            }
            .frame(minHeight: 36)
            .padding(.bottom, PaidSpan.below - 18)
        }
    }

    private func largeContent(_ span: PaidSpan) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if span.late > 0, let due {
                (Text(ScalePen.shortDate(due)).font(.app(.body, .semibold)) + Text(" " + T("paid.due")).font(.app(.body)))
            }
            amount(72)
            numberLine
            // „bezahlt,“ und die Tage je in einer Zeile, der Haken steht neben der ersten. Ohne Kreis: Beim Rollen bliebe er sonst als
            // schwarzer Rest unter der Uhr stehen.
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 8) {
                    Text(T("status.paid") + ",").font(.app(.body, .semibold)).lineLimit(1).minimumScaleFactor(0.6)
                    Spacer(minLength: 0)
                    Image(systemName: "checkmark")
                        .font(.system(size: 44, weight: .bold))
                        .foregroundStyle(Palette.onLime)
                        .opacity(isChecked ? 1 : 0)
                        .accessibilityHidden(true)
                }
                Text(span.text).font(.app(.body)).fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 8)
        }
        .padding(.vertical, 16)
    }

    private func amount(_ size: CGFloat) -> some View {
        Text(moment.cents.euro)
            .font(.appFixed(size, .light))
            .tracking(-1.8)
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .padding(.leading, -3)
    }

    @ViewBuilder
    private var numberLine: some View {
        if !number.isEmpty {
            Text(number).font(.app(.subheadline)).monospacedDigit()
        }
    }

    /// „bezahlt, 9 Tage später“
    private func paidLine(_ span: PaidSpan) -> some View {
        (Text(T("status.paid")).font(.app(.body, .semibold)) + Text(", " + span.text).font(.app(.body)))
            .fixedSize(horizontal: false, vertical: true)
    }

    private func check(_ size: CGFloat) -> some View {
        Image(systemName: "checkmark")
            .font(.system(size: size * 0.45, weight: .bold))
            .foregroundStyle(Palette.lime)
            .frame(width: size, height: size)
            .background(Palette.onLime, in: Circle())
            .scaleEffect(isChecked || reduceMotion ? 1 : 0.4)
            .opacity(isChecked ? 1 : 0)
            .accessibilityHidden(true)
    }

    @MainActor
    private func play() async {
        guard !isChecked else { return }
        guard !reduceMotion else {
            withAnimation(.easeOut(duration: 0.25)) { isChecked = true }
            Haptics.success()
            return
        }
        // Zusammen eine Sekunde: Das Rot läuft in Limette um (leises Ticken am Anfang), der Block öffnet sich, der Haken sitzt.
        // „Fertig“ und „Rückgängig“ gehen die ganze Zeit.
        try? await Task.sleep(for: .seconds(0.2))
        guard !Task.isCancelled else { return }
        Haptics.tick()
        withAnimation(.easeInOut(duration: 0.4)) { turned = 1 }
        try? await Task.sleep(for: .seconds(0.4))
        guard !Task.isCancelled else { return }
        withAnimation(.easeOut(duration: 0.2)) { isOpen = true }
        try? await Task.sleep(for: .seconds(0.2))
        guard !Task.isCancelled else { return }
        withAnimation(.snappy(duration: 0.2)) { isChecked = true }
        Haptics.success()
    }
}

/// Das Band im Block: erst wie auf der Startseite mit rotem Rückstand, dann von oben nach unten Limette.
private struct PaidStrip: View, Animatable {
    let span: PaidSpan
    let due: Date?
    let isLarge: Bool
    var turned: CGFloat

    var animatableData: CGFloat {
        get { turned }
        set { turned = newValue }
    }

    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Palette.band))
            let top = PaidSpan.above
            let length = max(0, size.height - top - PaidSpan.below)
            if span.late > 0 {
                let late = CGRect(x: size.width - Tape.late, y: top, width: Tape.late, height: length)
                context.fill(Path(late), with: .color(Palette.alert))
            }
            context.fill(Path(CGRect(x: 0, y: 0, width: size.width, height: size.height * turned)), with: .color(Palette.lime))
            guard span.late > 0, !isLarge, let due else { return }
            for day in span.tickedDays {
                TapePen.day(context, y: top + CGFloat(day) * length / CGFloat(span.late), width: size.width,
                            isMonday: TapePen.isMonday(due, plus: day), color: Palette.onLime.opacity(0.6))
            }
            // Der erste Tag nach dem Zahltag liegt noch im Block.
            if length > 0, span.dayPace < PaidSpan.below {
                TapePen.day(context, y: top + length + span.dayPace, width: size.width, isMonday: TapePen.isMonday(due, plus: span.late + 1),
                            color: Palette.onLime.opacity(0.6))
            }
            let date = Text(ScalePen.shortDate(due)).font(.appFixed(15, .semibold)).foregroundColor(turned > 0.1 ? Palette.onLime : Palette.alert)
            context.draw(date, at: CGPoint(x: Tape.margin, y: top), anchor: .leading)
        }
    }
}

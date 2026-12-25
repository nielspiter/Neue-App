import SwiftUI
import PhotoCore

/// Der beste Moment: „… hat bezahlt.“ Der Rückstand am Maßband wird Limette und öffnet sich zum Block mit dem Betrag, vom
/// Fälligkeitstag bis zum Zahltag. Darunter steht ehrlich, was noch offen ist und wann es kommt.
struct PaidView: View {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    @Environment(\.dynamicTypeSize) private var typeSize
    let moment: PaidMoment

    /// So viele der nächsten Rechnungen stehen darunter; alle stehen auf der Startseite.
    private static let shown = 3

    var body: some View {
        let doc = store.document(moment.id)
        FooterPage {
            VStack(alignment: .leading, spacing: 0) {
                Text(title(doc))
                    .font(.appSize(typeSize.isAccessibilitySize ? 34 : 46, .light, relativeTo: .largeTitle))
                    .tracking(-1)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.horizontal, 20)
                PaidBlock(due: doc?.dueDate, moment: moment, number: doc.map { $0.kind.title + " " + $0.number } ?? "")
                    .padding(.top, 44)
                stillOpen
            }
            .padding(.top, 24)
        } footer: {
            VStack(spacing: 2) {
                Button(T("common.done")) { close() }.buttonStyle(InkPillStyle())
                if let doc {
                    Button(T("paid.show")) {
                        navigator.paid = nil
                        navigator.open(doc)
                    }
                    .buttonStyle(QuietButtonStyle())
                }
            }
        }
        .coversStatusBar()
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

    /// Das Band läuft unter dem Zahltag weiter, mit den nächsten offenen Rechnungen. Schon Überfälliges steht im Satz.
    private var stillOpen: some View {
        let open = store.outstandingEntries
        let next = open.filter { entry in entry.due.map { moment.date.days(to: $0) >= 0 } ?? false }.prefix(Self.shown)
        let isToday = store.today.days(to: moment.date) == 0
        // Gleicher Maßstab wie auf der Startseite davor: Die Balken der anderen bleiben, wie sie waren.
        return TapeList(model: TapeModel(Array(next), today: moment.date, scale: moment.cents), today: moment.date, showsLead: false,
                        nowText: isToday ? nil : ScalePen.shortDate(moment.date)) { entry in
            if let doc = store.document(entry.id) { nextRow(doc) }
        } now: {
            openSum(open)
        }
    }

    @ViewBuilder
    private func openSum(_ open: [TapeModel.Entry]) -> some View {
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
                Text(Self.countText(open.count, late: store.invoices(in: .overdue).count))
                    .font(.app(.subheadline))
                    .foregroundStyle(Palette.muted)
            }
            .accessibilityElement(children: .combine)
        }
    }

    private func nextRow(_ doc: BillingDocument) -> some View {
        let days = doc.dueDate.map { store.today.days(to: $0) }
        return TapeText(title: doc.customer.name.isEmpty ? T("doc.noCustomer") : doc.customer.name, amount: doc.totals.dueCents.euro,
                        details: days.map { [TapeText.Detail(text: TapeModel.dueText($0), tone: $0 < 0 ? .alert : .quiet)] } ?? [])
            .accessibilityElement(children: .combine)
    }

    static func countText(_ count: Int, late: Int) -> String {
        if count == 1 { return late == 0 ? T("paid.open.one") : T("paid.open.oneLate") }
        if late > 0 { return T("paid.open.some", count, late) }
        return count == 2 ? T("paid.open.both") : T("paid.open.all", count)
    }
}

/// Der bezahlte Zeitraum: am Band vom Fälligkeitstag bis zum Zahltag, daneben, wie pünktlich, wie viel und welche Rechnung.
private struct PaidBlock: View {
    let due: Date?
    let moment: PaidMoment
    let number: String
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// 0: noch rot am Band, 1: der Rückstand ist Limette.
    @State private var turned: CGFloat = 0
    /// Der Block hat sich nach rechts geöffnet.
    @State private var isOpen = false
    @State private var isChecked = false

    /// Der Block beginnt ein Stück über dem Strich des Fälligkeitstags, damit das Datum darauf Platz hat.
    private static let above: CGFloat = 22

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let span = PaidSpan(due: due, paid: moment.date)
        content(span)
            .padding(.leading, Tape.text(isLarge))
            .padding(.trailing, Tape.margin)
            .padding(.bottom, isLarge ? 44 : 20)
            .frame(maxWidth: .infinity, minHeight: Self.above + span.height, alignment: .topLeading)
            .background(alignment: .leading) { strip(span).frame(width: Tape.band(isLarge)) }
            .background {
                Palette.lime.scaleEffect(x: isOpen || reduceMotion ? 1 : 0, anchor: .leading)
            }
            .opacity(reduceMotion && !isChecked ? 0 : 1)
            .accessibilityElement(children: .combine)
            .task { await play() }
    }

    private func content(_ span: PaidSpan) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                Text(span.text).font(.app(.body, .medium)).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                check
            }
            .padding(.top, isLarge ? 16 : 11)
            Spacer(minLength: isLarge ? 12 : 16)
            Text(moment.cents.euro)
                .font(.appFixed(isLarge ? 64 : 58, .light))
                .tracking(-1.5)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(.leading, -3)
            if !number.isEmpty {
                Text(number).font(.app(.subheadline)).monospacedDigit().padding(.top, 4)
            }
        }
        .foregroundStyle(Palette.onLime)
        .opacity(isOpen || reduceMotion ? 1 : 0)
    }

    private var check: some View {
        Image(systemName: "checkmark")
            .font(.system(size: 18, weight: .bold))
            .foregroundStyle(Palette.lime)
            .frame(width: 40, height: 40)
            .background(Palette.onLime, in: Circle())
            .scaleEffect(isChecked || reduceMotion ? 1 : 0.4)
            .opacity(isChecked ? 1 : 0)
            .accessibilityHidden(true)
    }

    /// Das Stück Band: erst wie auf der Startseite mit rotem Rückstand, dann von oben nach unten Limette.
    private func strip(_ span: PaidSpan) -> some View {
        PaidStrip(span: span, due: due, above: Self.above, isLarge: isLarge, turned: reduceMotion ? 1 : turned)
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
        try? await Task.sleep(for: .seconds(0.35))
        withAnimation(.easeInOut(duration: 0.5)) { turned = 1 }
        try? await Task.sleep(for: .seconds(0.5))
        withAnimation(.easeOut(duration: 0.25)) { isOpen = true }
        try? await Task.sleep(for: .seconds(0.25))
        withAnimation(.snappy(duration: 0.25)) { isChecked = true }
        Haptics.success()
    }
}

private struct PaidStrip: View, Animatable {
    let span: PaidSpan
    let due: Date?
    let above: CGFloat
    let isLarge: Bool
    var turned: CGFloat

    var animatableData: CGFloat {
        get { turned }
        set { turned = newValue }
    }

    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Palette.band))
            let length = size.height - above
            if span.late > 0 {
                let late = CGRect(x: size.width - Tape.late, y: above, width: Tape.late, height: length)
                context.fill(Path(late), with: .color(Palette.alert))
            }
            context.fill(Path(CGRect(x: 0, y: 0, width: size.width, height: size.height * turned)), with: .color(Palette.lime))
            guard span.late > 0, let due else { return }
            if span.isSqueezed {
                TapePen.gap(context, x: size.width / 2, y: above + length / 2, color: Palette.onLime)
            } else {
                for day in 1..<max(1, span.late) {
                    TapePen.day(context, y: above + CGFloat(day) * length / CGFloat(span.late), width: size.width,
                                isMonday: TapePen.isMonday(due, plus: day), color: Palette.tickOnLime)
                }
            }
            if !isLarge {
                let date = Text(ScalePen.shortDate(due)).font(.appFixed(15, .semibold)).foregroundColor(turned > 0.1 ? Palette.onLime : Palette.alert)
                context.draw(date, at: CGPoint(x: Tape.margin, y: above), anchor: .leading)
            }
        }
    }
}

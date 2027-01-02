import SwiftUI
import PhotoCore

/// Eine abgelaufene Frist in Rot, in beiden Gestaltungen von „Akte“. „Bisher“: groß, daneben gleich der Knopf zum Abhaken (bei sehr großer
/// Schrift darunter), und „+2 weitere“ führt zu „Fristen“. Neue Gestaltung: Das Vergangene steht kleiner, Tag und „vor 4 Tagen“ zusammen in einer
/// Zeile, darunter die Frage mit beiden Antworten („Ja, erledigt“, „Noch nicht“); was sonst noch ansteht, sagt `OtherDeadlines`.
struct OverdueHead: View {
    let doc: Doc
    let deadline: Deadline
    let today: Date
    let more: Int
    /// Neue Gestaltung: kleiner und dichter, und das Jahr entfällt, weil „vor 4 Tagen“ daneben steht.
    var isCalm = false
    let onEdit: () -> Void
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    /// Gelesen, damit sich der Knopf beim Ändern der Schriftgröße neu misst.
    @Environment(\.dynamicTypeSize) private var typeSize

    /// „Als gekündigt markieren“ ist zu lang für einen Platz neben dem Datum.
    private var isLong: Bool { deadline.kind == .cancelBy }
    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Der Knopf steht unter dem Datum statt daneben.
    private var isStacked: Bool { isLong || isLarge }

    var body: some View {
        let title = isCalm ? deadline.kind.overdueAnswer : deadline.kind.doneButton
        let points: CGFloat = min(UIFontMetrics(forTextStyle: .body).scaledValue(for: 17), 21)
        VStack(alignment: .leading, spacing: 4) {
            Button { nav.openDoc = doc } label: { titleRow.contentShape(Rectangle()) }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityAddTraits(.isButton)
                .accessibilityLabel(spoken)
                .modifier(DeadlineActions(doc: doc, onEdit: onEdit))
            if isCalm { calmDay } else { dayAndButton(title, points) }
            // Unklar gelesen: Das steht schon hier, nicht erst auf dem Papier.
            if deadline.certainty == .likely {
                Text(T("certainty.check").capitalizedFirst).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.warn)
            }
            if isCalm {
                toDo(title, points)
            } else if more > 0 {
                moreRow
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// „Bisher“: das Datum und daneben der Knopf.
    private func dayAndButton(_ title: String, _ points: CGFloat) -> some View {
        let layout = isStacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            Button { nav.openDoc = doc } label: {
                day(room: isStacked ? Typo.contentWidth : Typo.contentWidth - Self.pillWidth(title, points) - 24).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHidden(true)
            // Der Abstandhalter hat auf beiden Seiten 12 Punkt, darum oben 24.
            if !isStacked { Spacer(minLength: 0) }
            if isLarge {
                Button(title) { store.finish(doc) }.buttonStyle(.pillMain)
            } else {
                Button(title) { store.finish(doc) }.buttonStyle(StackDoneStyle(points: points))
            }
        }
    }

    /// Neue Gestaltung: der Tag und wie lange er her ist. Passt beides nicht nebeneinander, steht es untereinander.
    private var calmDay: some View {
        Button { nav.openDoc = doc } label: {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .lastTextBaseline, spacing: 10) {
                    pastDay
                    ago
                }
                VStack(alignment: .leading, spacing: 2) {
                    pastDay
                    ago
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHidden(true)
    }

    private var pastDay: some View {
        let text = daysAgo < 300 ? deadline.date.longDay : deadline.date.plainDay(from: today)
        return BigText(text: text, size: Self.calmSize, limit: 60, width: Typo.contentWidth, color: Palette.warn)
    }

    /// Die Frage und darunter beide Antworten: abhaken, oder zum Papier mit seiner Frist. Nebeneinander, solange sie passen.
    private func toDo(_ title: String, _ points: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(deadline.kind.overdueQuestion).font(Typo.text(16)).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            if isLarge {
                Button(title) { store.finish(doc) }.buttonStyle(.pillMain)
                notYet
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 4) {
                        calmDone(title, points)
                        notYet
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        calmDone(title, points)
                        notYet
                    }
                }
            }
        }
    }

    private func calmDone(_ title: String, _ points: CGFloat) -> some View {
        Button(title) { store.finish(doc) }.buttonStyle(StackDoneStyle(points: points - 1, height: 44))
    }

    private var notYet: some View {
        Button { nav.openDoc = doc } label: {
            Text(T("overdue.notYet")).font(Typo.text(16, .medium)).foregroundStyle(Palette.quiet)
                .lineLimit(1).fixedSize()
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("doc.openOriginal"))
        .accessibilityIdentifier("overdueNotYet")
    }

    /// Vergangenes führt nicht mehr: gut die Hälfte des großen Datums einer künftigen Frist (60).
    static let calmSize: CGFloat = 36

    private var daysAgo: Int { max(1, -daysUntil(deadline.date, from: today)) }

    private var spoken: String {
        let name = doc.listTitle(among: store.docs) + " " + deadline.kind.shortLabel
        return [name, deadline.date.plainDay(from: today), T("doc.daysAgo", count: daysAgo)].joined(separator: ", ")
    }

    @ViewBuilder private var titleRow: some View {
        if isCalm {
            headline.frame(maxWidth: .infinity, alignment: .leading)
        } else {
            titleAndAgo
        }
    }

    private var titleAndAgo: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                headline
                Spacer(minLength: 0)
                ago
            }
            VStack(alignment: .leading, spacing: 2) {
                headline
                ago
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var headline: some View {
        let name = doc.listTitle(among: store.docs)
        let title = Text(name).font(Typo.fitting(name, 19, .semibold, .title3, inset: 40)).foregroundColor(Palette.ink)
        let kind = Text(" " + deadline.kind.shortLabel).font(Typo.text(19, .regular, .title3)).foregroundColor(Palette.quiet)
        return (title + kind).fixedSize(horizontal: false, vertical: true).multilineTextAlignment(.leading)
    }

    private var ago: some View {
        Text(T("days.ago", count: daysAgo)).font(Typo.text(16)).foregroundStyle(Palette.warn).fixedSize()
    }

    /// Das Datum groß; bleibt neben dem Knopf zu wenig Platz („31. Dezember 2026“), der Monat kurz.
    private func day(room: CGFloat) -> some View {
        let size: CGFloat = Typo.contentWidth < 350 && !isStacked ? 52 : 60
        let long = deadline.date.plainDay(from: today)
        let short = deadline.date.plainShortDay(from: today)
        let isTight = Typo.bigSize(long, size, limit: 94, width: room) < 40
        return BigText(text: isTight ? short : long, size: size, limit: 94, width: room, color: Palette.warn)
            .frame(minHeight: 60)
    }

    private var moreRow: some View {
        Button { nav.tab = .deadlines } label: {
            HStack(spacing: 8) {
                Text(T("archive.moreOverdue", count: more)).font(Typo.text(16, .medium)).foregroundStyle(Palette.warn)
                Chevron()
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("archive.overdue", count: more + 1))
        .accessibilityHint(T("tab.deadlines"))
    }

    private static func pillWidth(_ title: String, _ points: CGFloat) -> CGFloat {
        let text = (title as NSString).size(withAttributes: [.font: Typo.uiFont(points, .medium)]).width
        return text.rounded(.up) + 2 * StackDoneStyle.side + 2
    }
}

/// Der dunkle Knopf neben dem abgelaufenen Datum.
struct StackDoneStyle: ButtonStyle {
    static let side: CGFloat = 22
    let points: CGFloat
    var height: CGFloat = 48

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.fixed(points, .medium)).foregroundStyle(Palette.onInk)
            .lineLimit(1).fixedSize()
            .padding(.horizontal, Self.side)
            .frame(height: height)
            .background(Palette.ink, in: Capsule())
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

extension View {
    /// Text am unteren Rand der Seite steht ganz da oder noch gar nicht; die Leiste schneidet nie durch eine Zeile.
    func hidesHalfLines() -> some View {
        padding(.bottom, 16).wholeOnly(true).padding(.bottom, -16)
    }
}

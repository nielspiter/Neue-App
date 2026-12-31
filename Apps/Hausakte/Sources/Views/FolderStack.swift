import SwiftUI
import PhotoCore

/// Was der Stapel der neuen Startseite zeigt: welche Frist oben steht, welches Papier den violetten Streifen trägt und in welcher
/// Reihenfolge die Mappen liegen. Ohne Oberfläche, damit es sich prüfen lässt.
struct FolderStackPlan {
    struct Row: Identifiable {
        let folder: Folder
        /// Das Papier, das im Stapel liegt; `nil` bei einer leeren Mappe.
        let paper: Doc?
        let count: Int
        let missing: [Doc]
        var id: Folder { folder }
    }

    /// Was nach dem Tag oben groß steht: Abgelaufenes zuerst, sonst die nächste Frist.
    let head: Doc?
    let overdue: [Doc]
    /// Die nächste Frist, wenn sie im Papier gefunden wurde. Ihre Zeile liegt in der Klammer auf genau diesem Papier.
    let strip: Doc?
    let rows: [Row]

    /// So viele weitere Fristen sind abgelaufen.
    var more: Int { max(0, overdue.count - 1) }

    /// `overdue`, `upcoming` und `docs(in:)` kommen fertig sortiert aus dem Verzeichnis.
    init(overdue: [Doc], upcoming: [Doc], docs: (Folder) -> [Doc]) {
        let head = overdue.first ?? upcoming.first
        let next = upcoming.first
        let strip = next?.deadline?.quote == nil ? nil : next
        let dated = overdue + upcoming
        let entries = Folder.allCases.map { folder -> Row in
            let all = docs(folder)
            var paper = all.first
            if let first = dated.first(where: { $0.folder == folder }) { paper = first }
            // Der Streifen liegt immer auf seinem Papier, auch wenn aus derselben Mappe schon etwas abgelaufen ist.
            if let strip, strip.folder == folder { paper = strip }
            return Row(folder: folder, paper: paper, count: all.count, missing: all.filter(\.missingDeadline))
        }
        self.head = head
        self.overdue = overdue
        self.strip = strip
        rows = Self.sorted(entries, first: head?.folder) { folder in dated.first { $0.folder == folder }?.deadline?.date }
    }

    /// Zuerst die Mappe der großen Frist, dann nach Datum, dann Mappen ohne Frist, leere zuletzt. Gleiches bleibt in fester Reihenfolge.
    static func sorted(_ rows: [Row], first: Folder?, date: (Folder) -> Date?) -> [Row] {
        struct Place {
            let row: Row
            let group: Int
            let date: Date
            let index: Int
        }
        let places = rows.enumerated().map { index, row -> Place in
            let day = date(row.folder)
            let group = row.folder == first ? 0 : day != nil ? 1 : row.count > 0 ? 2 : 3
            return Place(row: row, group: group, date: day ?? .distantFuture, index: index)
        }
        let ordered = places.sorted { a, b in
            if a.group != b.group { return a.group < b.group }
            if a.group == 1, a.date != b.date { return a.date < b.date }
            return a.index < b.index
        }
        return ordered.map(\.row)
    }
}

/// Maße des Stapels.
enum FolderStackLayout {
    /// So viel jedes Papiers ist mindestens zu sehen.
    static let step: CGFloat = 63
    /// So weit liegt es unter dem nächsten.
    static let tuck: CGFloat = 14
    /// So viel Papier bleibt unter dem violetten Streifen frei.
    static let tail: CGFloat = 16

    /// Linke Kante der Papiere, vom Bildschirmrand; auf schmalen iPhones etwas weiter links.
    static func paperLeft(page: CGFloat) -> CGFloat { page > 392 ? 162 : 154 }
    static func paperWidth(page: CGFloat) -> CGFloat { page - paperLeft(page: page) - 20 }
    /// Breite der Mappennamen links daneben.
    static func wordsWidth(page: CGFloat) -> CGFloat { paperLeft(page: page) - 20 - 10 }
}

/// Neue Gestaltung von „Akte“ (`LookVariant.bold`): die nächste oder abgelaufene Frist groß, darunter die Papiere aller Mappen als ein
/// Stapel nach Frist. Die Fundstelle liegt in der Klammer auf ihrem Papier. Bei sehr großer Schrift gilt der bisherige Aufbau.
struct FolderStackStart: View {
    let onEnter: ([Doc]) -> Void
    let onEdit: (Doc) -> Void
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav

    private var isNarrow: Bool { Typo.contentWidth < 350 }

    var body: some View {
        let plan = FolderStackPlan(overdue: store.overdue(from: nav.today), upcoming: store.upcoming(from: nav.today)) { store.docs(in: $0) }
        VStack(alignment: .leading, spacing: 0) {
            head(plan).padding(.top, isNarrow ? 12 : 16)
            // Sind Erinnerungen aus, steht hier wie bisher der Schritt dagegen.
            if !store.upcoming(from: nav.today).isEmpty, let status = nav.reminders, status != .on {
                ReminderLine(text: "").padding(.top, 2)
            }
            FolderStack(plan: plan, onEnter: onEnter, onEdit: onEdit).padding(.top, 14)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private func head(_ plan: FolderStackPlan) -> some View {
        if let doc = plan.head, let d = doc.deadline {
            if plan.overdue.isEmpty {
                next(doc, d)
            } else {
                OverdueHead(doc: doc, deadline: d, today: nav.today, more: plan.more, onEdit: { onEdit(doc) })
                    // Je Papier ein eigener Knopf: Der nächste übernimmt keinen angefangenen Tipp.
                    .id(doc.id)
            }
        } else {
            Text(store.doneDeadlines.isEmpty ? T("archive.noDeadlines") : T("deadlines.noneUpcoming"))
                .font(Typo.text(16)).foregroundStyle(Palette.quiet)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func next(_ doc: Doc, _ d: Deadline) -> some View {
        Button { nav.openDoc = doc } label: {
            VStack(alignment: .leading, spacing: 0) {
                DeadlineHead(doc: doc, deadline: d, today: nav.today, hasTimeLeft: true, isCompact: true, size: 60, hasReckoning: d.quote == nil)
                DeadlineOrigin(deadline: d).padding(.top, 6)
                if d.quote == nil {
                    Text(T("certainty.manual").capitalizedFirst).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                        .padding(.top, 8)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .modifier(DeadlineActions(doc: doc) { onEdit(doc) })
    }
}

/// Eine abgelaufene Frist groß in Rot, in beiden Gestaltungen von „Akte“, daneben gleich der Knopf zum Abhaken; bei sehr großer Schrift
/// darunter. Sind es mehrere, führt „+2 weitere“ zu „Fristen“.
struct OverdueHead: View {
    let doc: Doc
    let deadline: Deadline
    let today: Date
    let more: Int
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
        let title = deadline.kind.doneButton
        let points: CGFloat = min(UIFontMetrics(forTextStyle: .body).scaledValue(for: 17), 21)
        let layout = isStacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(spacing: 12))
        VStack(alignment: .leading, spacing: 4) {
            Button { nav.openDoc = doc } label: { titleRow.contentShape(Rectangle()) }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityAddTraits(.isButton)
                .accessibilityLabel(spoken)
                .modifier(DeadlineActions(doc: doc, onEdit: onEdit))
            layout {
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
            // Unklar gelesen: Das steht schon hier, nicht erst auf dem Papier.
            if deadline.certainty == .likely {
                Text(T("certainty.check").capitalizedFirst).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.warn)
            }
            if more > 0 { moreRow }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var daysAgo: Int { max(1, -daysUntil(deadline.date, from: today)) }

    private var spoken: String {
        let name = doc.listTitle(among: store.docs) + " " + deadline.kind.shortLabel
        return [name, deadline.date.plainDay(from: today), T("doc.daysAgo", count: daysAgo)].joined(separator: ", ")
    }

    private var titleRow: some View {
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
        let isTight = Typo.bigSize(long, size, limit: 94, width: room) < 40
        return BigText(text: isTight ? deadline.date.plainShortDay(from: today) : long, size: size, limit: 94, width: room, color: Palette.warn)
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

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.fixed(points, .medium)).foregroundStyle(Palette.onInk)
            .lineLimit(1).fixedSize()
            .padding(.horizontal, Self.side)
            .frame(height: 48)
            .background(Palette.ink, in: Capsule())
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

/// Alle Mappen als ein Stapel: links Name und Stand, rechts die obere Kante des Papiers. Jedes liegt über dem davor.
struct FolderStack: View {
    let plan: FolderStackPlan
    let onEnter: ([Doc]) -> Void
    let onEdit: (Doc) -> Void
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav

    private var page: CGFloat { Typo.contentWidth + 40 }
    private var words: CGFloat { FolderStackLayout.wordsWidth(page: page) }
    private var smallText: CGFloat { page > 392 ? 15 : 14 }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(plan.rows) { row in
                VStack(alignment: .leading, spacing: 0) {
                    text(row)
                    if let doc = plan.strip, doc.folder == row.folder, let d = doc.deadline, let quote = d.quote {
                        strip(doc, quote, page: d.page ?? 1)
                        Color.clear.frame(height: FolderStackLayout.tail)
                    }
                }
                .background(alignment: .topTrailing) { slip(row, isLast: row.folder == plan.rows.last?.folder) }
            }
        }
    }

    // MARK: Links

    private func text(_ row: FolderStackPlan.Row) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            NavigationLink(value: row.folder) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(row.folder.title).font(font(row.folder.title, 17, .medium, .body)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    status(row)
                }
                .multilineTextAlignment(.leading)
                .frame(width: words, alignment: .leading)
                .contentShape(Rectangle())
                .modifier(FolderSpoken(folder: row.folder))
            }
            .buttonStyle(.plain)
            if !row.missing.isEmpty { enterButton(row) }
        }
        .padding(.top, row.missing.isEmpty ? 10 : 4).padding(.bottom, 6)
        .hidesHalfLines()
        .frame(maxWidth: .infinity, minHeight: FolderStackLayout.step, alignment: .topLeading)
    }

    private func font(_ text: String, _ size: CGFloat, _ weight: Font.Weight, _ style: Font.TextStyle) -> Font {
        Typo.fitting(text, size, weight, style, inset: page - words)
    }

    /// Bei der großen Frist genügt der Name des Papiers, das Datum steht schon oben. Auf dem Streifen steht ein anderes Papier als oben: Dann
    /// nennt die Zeile Papier und Frist.
    private func status(_ row: FolderStackPlan.Row) -> some View {
        let line = Self.status(row, plan: plan, today: nav.today)
        let isLate = plan.overdue.contains { $0.id == row.paper?.id } && row.paper?.id != plan.head?.id
        return Text(line).font(font(line, smallText, .regular, .subheadline)).foregroundStyle(isLate ? Palette.warn : Palette.sub)
            .fixedSize(horizontal: false, vertical: true)
    }

    static func status(_ row: FolderStackPlan.Row, plan: FolderStackPlan, today: Date) -> String {
        guard let paper = row.paper else { return T("folder.empty") }
        let name = MissingLine.short(paper.shortTitle)
        if paper.id == plan.head?.id { return name }
        guard let d = paper.deadline, !d.isDone else { return T("me.papers", count: row.count) }
        let day = d.date.plainShortDay(from: today).replacingOccurrences(of: " ", with: "\u{00A0}")
        let kind = paper.id == plan.strip?.id ? name + " " + d.kind.shortLabel : d.kind.shortLabel.capitalizedFirst
        return kind + " " + day
    }

    private func enterButton(_ row: FolderStackPlan.Row) -> some View {
        let line = MissingLine.text(row.missing)
        return Button { onEnter(row.missing) } label: {
            Text(line).font(font(line, 14, .medium, .subheadline)).foregroundStyle(Palette.warn)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(width: words, alignment: .leading)
                .padding(.top, 8).padding(.bottom, 20)
                .contentShape(Rectangle())
                // Größere Tippfläche, ohne die Reihe zu dehnen.
                .padding(.top, -7).padding(.bottom, -20)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(line + ", " + row.folder.title)
        .accessibilityHint(T("deadline.add"))
    }

    // MARK: Papier

    /// Liegt hinter der ganzen Zeile, auch hinter dem Streifen, und reicht unter das nächste Papier.
    private func slip(_ row: FolderStackPlan.Row, isLast: Bool) -> some View {
        let width = FolderStackLayout.paperWidth(page: page)
        return GeometryReader { geo in
            NavigationLink(value: row.folder) {
                PaperSlip(url: row.paper.map { store.pdfURL(for: $0) }, width: width, height: geo.size.height + FolderStackLayout.tuck, isLast: isLast)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .frame(width: width)
        .accessibilityHidden(true)
    }

    private func strip(_ doc: Doc, _ quote: String, page: Int) -> some View {
        Button { nav.openDoc = doc } label: {
            FoundLine(source: .file(store.pdfURL(for: doc)), quote: quote, page: page, frame: .line, width: Typo.contentWidth)
                // Papier ist auch im Dunkeln hell, und der Streifen gehört dazu.
                .onPaper()
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(doc.shortTitle + ", " + T("found.spoken", quote))
        .modifier(DeadlineActions(doc: doc) { onEdit(doc) })
        // Beim Rollen verblasst die Klammer, bevor sie die Uhrzeit erreicht.
        .visualEffect { view, place in
            let top = Double(place.frame(in: .named(ArchiveView.space)).minY)
            let shown: Double = min(max(top / 28, 0), 1)
            return view.opacity(shown)
        }
    }
}

/// Ein Papier im Stapel, oben rund, unten vom nächsten verdeckt; ohne Papier ein gestrichelter leerer Platz.
struct PaperSlip: View {
    let url: URL?
    let width: CGFloat
    let height: CGFloat
    var isLast = false
    @Environment(\.colorScheme) private var scheme
    @State private var image: UIImage?

    var body: some View {
        let isDark = scheme == .dark, foot: CGFloat = isLast ? 12 : 0
        let shape = UnevenRoundedRectangle(topLeadingRadius: 12, bottomLeadingRadius: foot, bottomTrailingRadius: foot, topTrailingRadius: 12,
                                           style: .continuous)
        Group {
            if url == nil {
                shape.fill(Palette.paper)
                    .overlay(shape.strokeBorder(Palette.empty, style: StrokeStyle(lineWidth: 1.25, dash: [3.5, 3])))
            } else {
                Color.white
                    .overlay(alignment: .top) {
                        if let image {
                            Image(uiImage: image).resizable().interpolation(.high).frame(width: width, height: width * PaperBand.ratio)
                        }
                    }
                    .clipShape(shape)
                    .overlay(shape.stroke(Color.black.opacity(isDark ? 0 : 0.14), lineWidth: 0.75))
                    .brightness(isDark ? -0.07 : 0)
            }
        }
        .frame(width: width, height: height)
        .shadow(color: .black.opacity(isDark ? 0.4 : 0.1), radius: 6, y: -3)
        .accessibilityHidden(true)
        .task(id: url) {
            guard let url else { return }
            await ShotSignal.during { image = await PageThumbs.band(for: url) }
        }
    }
}

extension View {
    /// Text am unteren Rand der Seite steht ganz da oder noch gar nicht; die Leiste schneidet nie durch eine Zeile.
    func hidesHalfLines() -> some View {
        padding(.bottom, 16).wholeOnly(true).padding(.bottom, -16)
    }
}

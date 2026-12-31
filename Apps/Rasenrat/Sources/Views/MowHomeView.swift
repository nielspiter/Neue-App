import SwiftUI
import SwiftData
import PhotoCore

/// Startseite als Mäher-Bahn (`LookVariant.bold`): eine Arbeit groß oben, der Mäher fährt sie zum Haken, darunter der Rest des Monats.
/// Bei den großen Bedienungshilfe-Schriften bleibt die bisherige Seite.
struct MowHomeView<Scan: View>: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .largeTitle) private var titleScale: CGFloat = 1
    let book: LawnBook
    let wholeLawn: Bool
    @ViewBuilder let scan: Scan

    var body: some View {
        let page = MowPage.make(book, wholeLawn: wholeLawn)
        return GeometryReader { proxy in
            let isSmall = proxy.size.height < 560
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    head(page, width: proxy.size.width, isSmall: isSmall)
                    middle(page, width: proxy.size.width, isSmall: isSmall)
                    rows(page)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, isSmall ? 8 : 12)
                .padding(.bottom, 28)
            }
        }
        .bottomBar(fade: 12) { scan }
    }

    // MARK: Kopf

    private func head(_ page: MowPage, width: CGFloat, isSmall: Bool) -> some View {
        let room = width - 2 * Rasen.margin
        return VStack(alignment: .leading, spacing: isSmall ? 2 : 4) {
            Text(monthLine(page)).font(.subheadline).foregroundStyle(Rasen.mute)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("home.month")
            title(page, room: room, isSmall: isSmall)
            findingLine(page, isSmall: isSmall)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Rasen.margin)
    }

    /// „September · 1 von 4 gemacht“
    private func monthLine(_ page: MowPage) -> String {
        let month = MonthName.long(book.month)
        guard page.total > 0 else { return month }
        return "\(month) · \(T("calendar.lane", page.done.count, page.total))"
    }

    @ViewBuilder private func title(_ page: MowPage, room: CGFloat, isSmall: Bool) -> some View {
        let base = (isSmall ? 28 : 34) * titleScale
        if let current = page.current {
            NavigationLink(value: route(current)) {
                titleText(current.title, size: MowTitle.size(current.title, room: room - 24, base: base), hasArrow: true)
                    .frame(minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("home.now")
        } else {
            let text = T(page.done.isEmpty ? "home.month.none" : "home.month.allDone")
            titleText(text, size: MowTitle.size(text, room: room, base: base * 0.85))
        }
    }

    /// Der Pfeil gehört zum letzten Wort und bricht nie allein um.
    private func titleText(_ text: String, size: CGFloat, hasArrow: Bool = false) -> some View {
        let arrowSize: CGFloat = size * 0.5
        let arrow = Text(Image(systemName: "chevron.right"))
            .font(.system(size: arrowSize, weight: .semibold))
            .foregroundColor(Rasen.mute)
            .baselineOffset((size - arrowSize) * 0.35)
        let words: Text = hasArrow ? Text(text) + Text("\u{00A0}") + arrow : Text(text)
        return words
            .font(.system(size: size, weight: .semibold))
            .tracking(-0.6)
            .foregroundStyle(Rasen.ink)
            .multilineTextAlignment(.leading)
            .wholeWords()
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel(text)
            .accessibilityAddTraits(.isHeader)
    }

    /// „Am Zaun: Moos, kahle Stellen“ mit dem Foto der Stelle, führt zur Stelle.
    @ViewBuilder private func findingLine(_ page: MowPage, isSmall: Bool) -> some View {
        if let check = book.latest, let analysis = check.analysis {
            NavigationLink(value: check.spot.isEmpty ? Route.check(check.id) : Route.spot(check.spot)) {
                HStack(alignment: .center, spacing: 10) {
                    if page.showsPhoto, let photo = check.photo { LawnThumb(data: photo, size: isSmall ? 44 : 52) }
                    findingText("\(check.spot.isEmpty ? T("spot.whole") : check.spot): \(analysis.shortFinding)")
                }
                .frame(minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("home.finding")
        }
    }

    private func findingText(_ text: String) -> some View {
        let arrow = Text(Image(systemName: "chevron.right")).font(.footnote.weight(.semibold)).foregroundColor(Rasen.mute)
        let words: Text = Text(text) + Text("\u{00A0}") + arrow
        return words
            .font(.subheadline).foregroundStyle(Rasen.ink)
            .multilineTextAlignment(.leading)
            .wholeWords()
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel(text)
    }

    // MARK: Mitte: Menge, Hinweise, Bahn

    @ViewBuilder private func middle(_ page: MowPage, width: CGFloat, isSmall: Bool) -> some View {
        if let current = page.current {
            VStack(alignment: .leading, spacing: 6) {
                if let line = current.line {
                    Text(line).font(.title3.weight(.semibold)).foregroundStyle(Rasen.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                details(current)
            }
            .padding(.horizontal, Rasen.margin)
            if let hold = page.hold {
                holdBlock(hold).padding(.horizontal, Rasen.margin).padding(.top, 12)
            } else if let step = page.step {
                MowLane(ride: MowRide(width: width, height: isSmall ? 74 : 104, margin: Rasen.margin)) { finish(step) }
                    .id(step.id)
                    .padding(.top, isSmall ? 8 : 14)
                finishRow(step)
            }
        } else {
            VStack(alignment: .leading, spacing: 14) {
                if page.next == nil, let next = nextLine {
                    Text(next).font(.subheadline).foregroundStyle(Rasen.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, Rasen.margin)
                }
                // Alles gemäht: eine ganze Bahn ohne Mäher.
                if !page.done.isEmpty { StripView(height: isSmall ? 74 : 104) }
            }
            .padding(.top, 8)
        }
    }

    @ViewBuilder private func details(_ row: MowPage.Row) -> some View {
        if let hint = row.hint {
            Text(hint).font(.subheadline).foregroundStyle(Rasen.mute)
                .multilineTextAlignment(.leading)
                .wholeWords()
                .fixedSize(horizontal: false, vertical: true)
        }
        StepNoteList(notes: row.notes, showsSign: true).fontWeight(row.isAlarm ? .semibold : .regular)
    }

    @ViewBuilder private func holdBlock(_ hold: MowPage.Hold) -> some View {
        switch hold {
        case .pack(let slot):
            FeedQuestion(slot: slot)
        case .blocked(let text, let asksAmount):
            VStack(alignment: .leading, spacing: 12) {
                Text(text).font(.body).foregroundStyle(Rasen.ink)
                    .wholeWords()
                    .fixedSize(horizontal: false, vertical: true)
                if asksAmount { FeedEstimateButton(estimates: book.estimates) }
            }
        }
    }

    /// Der Mäher ist die Hauptbedienung; „Erledigt“ steht als Knopf mit Rand daneben für alle, die nicht ziehen wollen oder können.
    private func finishRow(_ step: WorkStep) -> some View {
        HStack(alignment: .center, spacing: 12) {
            Text(T("home.mow.hint")).font(.subheadline).foregroundStyle(Rasen.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityHidden(true)
            Spacer(minLength: 0)
            Button { finish(step) } label: {
                Text(T("home.markDone")).font(.subheadline.weight(.semibold)).foregroundStyle(Rasen.ink)
                    .lineLimit(1)
                    .padding(.horizontal, 18)
                    .frame(minHeight: 44)
                    .background(Rasen.soft, in: Capsule())
                    .overlay { Capsule().strokeBorder(Rasen.mute, lineWidth: 1) }
                    .contentShape(Capsule())
                    .fixedSize(horizontal: true, vertical: false)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("step.markDone", T(step.titleKey)))
            .accessibilityIdentifier("home.done")
        }
        .padding(.horizontal, Rasen.margin)
        .padding(.top, 8)
    }

    private var nextLine: String? {
        guard let next = book.upcoming(limit: 3).first(where: { $0.month != book.month }), let task = next.tasks.first else { return nil }
        return T("home.nextMonth", MonthName.long(next.month), T(task.titleKey))
    }

    // MARK: Der Rest des Monats

    /// Zwischen den Zeilen nur eine feine Linie; Gras gibt es allein in der Bahn des Mähers.
    private func rows(_ page: MowPage) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(page.open) { row in
                VStack(alignment: .leading, spacing: 0) {
                    if row.id != page.open.first?.id { Hairline().padding(.horizontal, Rasen.margin) }
                    openRow(row, month: book.month, year: book.year).padding(.vertical, 12)
                }
                .wholeLine()
            }
            ForEach(page.done) { row in
                VStack(alignment: .leading, spacing: 0) {
                    if !page.open.isEmpty || row.id != page.done.first?.id { Hairline().padding(.horizontal, Rasen.margin) }
                    doneRow(row)
                }
                .wholeLine()
            }
            if let next = page.next { nextMonth(next) }
        }
        .padding(.top, 8)
    }

    /// Bleibt diesen Monat nichts mehr offen, steht hier, was als Nächstes kommt.
    private func nextMonth(_ next: MowPage.NextMonth) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(MonthName.long(next.month)).font(.title3.weight(.semibold)).foregroundStyle(Rasen.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("home.next")
                .padding(.horizontal, Rasen.margin)
                .padding(.top, 20)
                .wholeLine()
            ForEach(next.rows) { row in
                VStack(alignment: .leading, spacing: 0) {
                    if row.id != next.rows.first?.id { Hairline().padding(.horizontal, Rasen.margin) }
                    openRow(row, month: next.month, year: next.year).padding(.vertical, 12)
                }
                .wholeLine()
            }
        }
    }

    private func openRow(_ row: MowPage.Row, month: Int, year: Int) -> some View {
        NavigationLink(value: Route.step(row.taskID, month: month, year: year)) {
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    rowTitle(row.title)
                    if let line = row.line {
                        Text(line).font(.subheadline).foregroundStyle(Rasen.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    details(row)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Chevron().padding(.top, 4)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, Rasen.margin)
    }

    private func doneRow(_ row: MowPage.Row) -> some View {
        NavigationLink(value: route(row)) {
            HStack(alignment: .center, spacing: 10) {
                Image(systemName: "checkmark").font(.body.weight(.semibold)).foregroundStyle(Rasen.halm).accessibilityHidden(true)
                rowTitle(row.title)
                Spacer(minLength: 0)
                Chevron()
            }
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(T("home.markDone"))
        .padding(.horizontal, Rasen.margin)
    }

    private func rowTitle(_ text: String) -> some View {
        Text(text).font(.body.weight(.semibold)).foregroundStyle(Rasen.ink)
            .multilineTextAlignment(.leading)
            .wholeWords()
            .fixedSize(horizontal: false, vertical: true)
    }

    private func route(_ row: MowPage.Row) -> Route { .step(row.taskID, month: book.month, year: book.year) }

    private func finish(_ step: WorkStep) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.3)) {
            _ = MowFinish.finish(step, book: book, context: context, badges: badges)
        }
    }
}

/// Größe der Überschrift: so groß wie vorgesehen. Etwas kleiner nur, wenn sie dann in einer Zeile steht oder das längste Wort sonst nicht passt.
enum MowTitle {
    /// Bis hierher wird die Überschrift für eine einzige Zeile kleiner.
    static let oneLine: CGFloat = 0.85

    static func size(_ text: String, room: CGFloat, base: CGFloat) -> CGFloat {
        let font = UIFont.systemFont(ofSize: base, weight: .semibold)
        let whole: CGFloat = (text as NSString).size(withAttributes: [.font: font]).width
        if whole > room, whole > 0, room / whole >= oneLine { return (base * room / whole).rounded(.down) }
        let words = text.split(separator: " ").map { String($0) }
        let widest = words.map { ($0 as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
        guard widest > room, widest > 0, room > 0 else { return base }
        return max(base * room / widest, base * 0.6).rounded(.down)
    }
}

/// Die Bahn mit dem Mäher zum Ziehen. VoiceOver nimmt den Knopf „Erledigt“ darunter.
private struct MowLane: View {
    let ride: MowRide
    let onFinish: () -> Void
    /// Fällt von selbst auf 0 zurück, auch wenn das Rollen der Seite die Bewegung abbricht.
    @GestureState private var pull: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let position = ride.position(pull)
        let isReady = ride.isEnough(pull)
        return ZStack(alignment: .topLeading) {
            StripView(height: ride.height, progress: position / max(ride.width, 1), showsMower: false)
            arrows
                .opacity(ride.arrowOpacity(pull))
                .position(x: ride.end - ride.circle / 2 - 56, y: ride.height / 2)
            target(isReady)
                .position(x: ride.end, y: ride.height / 2)
            MowerImage(deck: ride.deck, sideways: true)
                .shadow(color: .black.opacity(0.18), radius: 6, y: 4)
                .position(x: position, y: ride.height / 2)
        }
        .frame(width: ride.width, height: ride.height)
        .contentShape(Rectangle())
        .gesture(drag)
        .animation(pull == 0 && !reduceMotion ? .easeOut(duration: 0.25) : nil, value: pull)
        .onChange(of: isReady) { _, ready in
            if ready { Haptics.tick() }
        }
        .accessibilityHidden(true)
    }

    private var drag: some Gesture {
        DragGesture(minimumDistance: 12)
            .updating($pull) { value, state, _ in state = value.translation.width }
            .onEnded { value in
                if ride.isEnough(value.translation.width) { onFinish() }
            }
    }

    private var arrows: some View {
        HStack(spacing: 6) {
            ForEach(0..<3, id: \.self) { _ in Image(systemName: "chevron.right") }
        }
        .font(.system(size: 18, weight: .bold))
        .foregroundStyle(Color.white)
        .shadow(color: .black.opacity(0.35), radius: 2)
    }

    private func target(_ isReady: Bool) -> some View {
        Image(systemName: "checkmark")
            .font(.system(size: ride.circle * 0.38, weight: .semibold))
            .foregroundStyle(isReady ? Color.white : Color(hex: 0x14171A))
            .frame(width: ride.circle, height: ride.circle)
            .background(isReady ? Color(hex: 0x4F9120) : Color.white, in: Circle())
    }
}

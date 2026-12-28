import SwiftUI
import SwiftData
import PhotoCore

/// „Losgelassen“: die Dinge mit Bild und Namen, je Ziel eine Reihe, darunter Verlauf und Abzeichen.
struct GoneView: View {
    @Environment(BadgeStore.self) private var badges
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Space.createdAt, order: .reverse) private var spaces: [Space]
    @Query(sort: \FocusSession.date) private var sessions: [FocusSession]
    let onScan: () -> Void
    let onStartNext: () -> Void
    let onAfter: (Space) -> Void
    /// Alle Dinge der Seite stehen frei oder alle sind Kacheln.
    @State private var isFree = false

    private struct Gone: Identifiable {
        let id: String
        let decision: Decision
        let item: PlanItem
        let space: Space
    }

    /// Reihenfolge der Ziele auf der Seite.
    private static let targets: [Decision] = [.donate, .trash, .sell]

    private var gone: [Gone] {
        spaces.flatMap { space in
            space.items.filter(\.isGone).map { item in
                Gone(id: "\(space.persistentModelID.hashValue)|\(item.id)", decision: item.decision ?? .trash,
                     item: item, space: space)
            }
        }
    }

    var body: some View {
        let things = gone
        return NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header(hasThings: !things.isEmpty)
                    if !sessions.isEmpty {
                        Text(BlockText.sum(sessions.count, Achievements.minutesTotal(sessions))).font(.body).foregroundStyle(Style.mute)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, Style.gutter)
                            .padding(.top, 6)
                    }
                    if things.isEmpty {
                        Text(T("gone.empty.body")).font(.body).foregroundStyle(Style.ink)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, Style.gutter)
                            .padding(.top, 14)
                        if let before = Demo.image(.drawerBefore), let after = Demo.image(.drawerAfter) {
                            ExampleFade(before: before, top: 0.16, height: 0.84) { PhotoSlice(image: after, top: 0.16, height: 0.84) }
                                .padding(.top, 14)
                            Text(T("gone.empty.example")).font(.subheadline).foregroundStyle(Style.mute)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.horizontal, Style.gutter)
                                .padding(.top, 14)
                        }
                    }
                    ForEach(Self.targets) { target in
                        group(target, things.filter { $0.decision == target })
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        if !sessions.isEmpty {
                            NavigationLink { HistoryPage() } label: { ValueRow(title: T("progress.history")) }.buttonStyle(.plain)
                            Hairline()
                        }
                        NavigationLink {
                            BadgesPage(onScan: onScan, onStartNext: onStartNext, onAfter: onAfter)
                        } label: {
                            ValueRow(title: T("progress.badges"), value: T("progress.badges.count", badges.unlocked.count, badges.all.count))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, 32)
                }
                .padding(.bottom, 28)
            }
            .leichtPage()
            .toolbar(.hidden, for: .navigationBar)
            .task(id: things.map(\.id)) {
                let clean = await Cutouts.allClean(things.map { (item: $0.item, photo: $0.space.beforePhoto) })
                if !Task.isCancelled { isFree = clean }
            }
        }
    }

    /// Ein Ziel („Gespendet“) als leeres Fach über die ganze Breite, darunter seine Dinge; leere Ziele fehlen.
    @ViewBuilder
    private func group(_ target: Decision, _ things: [Gone]) -> some View {
        if !things.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                PaleShelf(name: target.gone.prefix(1).uppercased() + target.gone.dropFirst(), value: "\(things.count)", isDone: true)
                    .accessibilityAddTraits(.isHeader)
                if typeSize.isAccessibilitySize {
                    ForEach(things) { thing in GoneName(name: thing.item.name) }.padding(.horizontal, Style.gutter)
                } else {
                    let columns = Array(repeating: GridItem(.flexible(), spacing: 12, alignment: .top), count: 3)
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(things) { thing in GoneTile(item: thing.item, space: thing.space, isFree: isFree) }
                    }
                    .padding(.horizontal, Style.gutter)
                }
            }
            .padding(.top, 24)
        }
    }

    @ViewBuilder
    private func header(hasThings: Bool) -> some View {
        if hasThings {
            PageHeader(title: T("gone.title")) {
                ShareLink(item: ExportText.gone(in: spaces)) { RoundFace(symbol: "square.and.arrow.up") }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("gone.share"))
            }
        } else {
            PageTitle(text: T("gone.empty.title")).padding(.horizontal, Style.gutter).padding(.top, 8)
        }
    }
}

/// Das Ding, darunter sein Name.
private struct GoneTile: View {
    let item: PlanItem
    let space: Space
    let isFree: Bool

    var body: some View {
        VStack(spacing: 8) {
            ItemPicture(item: item, space: space, side: 96, isFree: isFree)
            Text(item.name).font(.subheadline).foregroundStyle(Style.ink)
                .multilineTextAlignment(.center)
                // Ein einzelnes langes Wort wird etwas kleiner statt getrennt („Schraubenzie-her“).
                .lineLimit(item.name.contains(" ") ? 3 : 1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

/// Bei sehr großer Schrift nur der Name.
private struct GoneName: View {
    @ScaledMetric(relativeTo: .title) private var size: CGFloat = 26
    let name: String

    var body: some View {
        Text(name).font(.system(size: min(size, 44))).tracking(-0.5).foregroundStyle(Style.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

enum BlockText {
    /// „in 6 Blöcken, zusammen 75 Minuten“
    static func sum(_ blocks: Int, _ minutes: Int) -> String {
        let time = minutes == 1 ? T("minutes.one") : T("minutes.many", minutes)
        return blocks == 1 ? T("gone.sum.one", time) : T("gone.sum", blocks, time)
    }
}

/// Alle Blöcke der letzten Zeit, dazu diese Woche und die Serie.
struct HistoryPage: View {
    @Query(sort: \FocusSession.date, order: .reverse) private var sessions: [FocusSession]

    var body: some View {
        let streak = Tally.gentleStreak(sessions.map(\.date))
        return ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                ValueRow(title: T("progress.week"), value: "\(Achievements.sessionsThisWeek(sessions))", symbol: nil)
                Hairline()
                ValueRow(title: T("progress.streak"), detail: T("progress.streak.rest"), value: "\(streak)", symbol: nil)
                SectionTitle(T("progress.blocks")).padding(.top, 28).padding(.bottom, 4)
                ForEach(sessions) { session in
                    if session.persistentModelID != sessions.first?.persistentModelID { Hairline() }
                    ValueRow(title: session.taskTitle.isEmpty ? session.spaceName : session.taskTitle,
                             detail: session.date.formatted(.dateTime.weekday(.wide).day().month(.wide)),
                             value: TimeText.limit(session.minutes), symbol: nil)
                }
            }
            .padding(.horizontal, Style.gutter)
            .padding(.bottom, 28)
        }
        .subHeader(T("progress.history"))
        .leichtPage()
    }
}

/// Der nächste Schritt der Reise und alle Abzeichen.
struct BadgesPage: View {
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Space.createdAt, order: .reverse) private var spaces: [Space]
    @Query(sort: \FocusSession.date) private var sessions: [FocusSession]
    let onScan: () -> Void
    let onStartNext: () -> Void
    let onAfter: (Space) -> Void
    @State private var choosesRoom = false

    private struct Goal: Identifiable {
        let id: String
        let done: Bool
        var actionTitle: String?
        var action: (() -> Void)?
    }

    private var goals: [Goal] {
        let letGo = Achievements.letGoTotal(spaces)
        let dates = sessions.map(\.date)
        let best = max(Streaks.compute(dates: dates).best, Tally.gentleStreak(dates))
        var after = Goal(id: "after", done: spaces.contains { $0.isFinished })
        let open = spaces.filter { !$0.isFinished }
        if let only = open.first {
            after.actionTitle = T("space.after")
            // Bei mehreren offenen Räumen sagt der Mensch, zu welchem das Foto gehört.
            after.action = { if open.count == 1 { onAfter(only) } else { choosesRoom = true } }
        }
        return [
            Goal(id: "photo", done: !spaces.isEmpty, actionTitle: T("scan.title"), action: onScan),
            Goal(id: "block", done: !sessions.isEmpty, actionTitle: T("progress.j.block.cta"), action: onStartNext),
            Goal(id: "ten", done: letGo >= 10),
            after,
            Goal(id: "streak", done: best >= 7),
            Goal(id: "hundred", done: letGo >= 100)
        ]
    }

    var body: some View {
        let all = goals
        let current = all.first { !$0.done }?.id
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SectionTitle(T("progress.journey")).padding(.top, 12)
                ForEach(all) { goal in
                    if goal.id != all.first?.id { Hairline() }
                    MarkRow(title: T("progress.j.\(goal.id)"), detail: T("progress.j.\(goal.id).d"), isOn: goal.done)
                    if goal.id == current, let title = goal.actionTitle, let action = goal.action {
                        Button(title, action: action).buttonStyle(.soft).padding(.bottom, 14)
                    }
                }
                SectionTitle(T("progress.badges")).padding(.top, 32)
                ForEach(badges.all) { badge in
                    if badge.id != badges.all.first?.id { Hairline() }
                    MarkRow(title: badge.title, detail: badge.detail, isOn: badges.isUnlocked(badge.id))
                }
            }
            .padding(.horizontal, Style.gutter)
            .padding(.bottom, 28)
        }
        .subHeader(T("progress.badges"))
        .leichtPage()
        .confirmationDialog(T("after.choose"), isPresented: $choosesRoom, titleVisibility: .visible) {
            ForEach(spaces.filter { !$0.isFinished }) { space in Button(space.name) { onAfter(space) } }
        }
    }
}

private struct MarkRow: View {
    let title: String
    let detail: String
    let isOn: Bool

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(.body).foregroundStyle(Style.ink)
                Text(detail).font(.subheadline).foregroundStyle(Style.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if isOn { DoneMark(size: 24) }
        }
        .padding(.vertical, 10)
        .frame(minHeight: 60)
        .accessibilityElement(children: .combine)
        .accessibilityValue(T(isOn ? "badge.has" : "badge.open"))
    }
}

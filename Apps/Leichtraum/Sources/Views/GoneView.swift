import SwiftUI
import SwiftData
import PhotoCore

/// „Losgelassen“: die Dinge beim Namen, darunter Verlauf und Abzeichen.
struct GoneView: View {
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Space.createdAt, order: .reverse) private var spaces: [Space]
    @Query(sort: \FocusSession.date) private var sessions: [FocusSession]
    let onScan: () -> Void
    let onStartNext: () -> Void
    let onAfter: (Space) -> Void

    private struct Gone: Identifiable {
        let id: String
        let name: String
        let word: String
    }

    private var gone: [Gone] {
        spaces.flatMap { space in
            space.items.filter(\.isGone).map { item in
                Gone(id: "\(space.persistentModelID.hashValue)|\(item.id)", name: item.name, word: item.decision?.gone ?? "")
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
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(things) { thing in
                            if thing.id != things.first?.id { Hairline() }
                            GoneRow(name: thing.name, word: thing.word)
                        }
                    }
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, 16)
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

/// Name groß, rechts wohin es ging; bei sehr großer Schrift untereinander.
private struct GoneRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .title) private var size: CGFloat = 26
    let name: String
    let word: String

    var body: some View {
        let shape = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 12))
        shape {
            Text(name).font(.system(size: min(size, 44))).tracking(-0.5).foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(word).font(.subheadline).foregroundStyle(Style.mute)
        }
        .padding(.vertical, 9)
        .accessibilityElement(children: .combine)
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
        .leichtPage()
        .navigationTitle(T("progress.history"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(Style.page, for: .navigationBar)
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
        if let open = spaces.first(where: { !$0.isFinished }) {
            after.actionTitle = T("space.after")
            after.action = { onAfter(open) }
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
        .leichtPage()
        .navigationTitle(T("progress.badges"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(Style.page, for: .navigationBar)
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
            if isOn { Image(systemName: "checkmark").font(.body.weight(.semibold)).foregroundStyle(Style.ink).accessibilityHidden(true) }
        }
        .padding(.vertical, 10)
        .frame(minHeight: 60)
        .accessibilityElement(children: .combine)
        .accessibilityValue(T(isOn ? "badge.has" : "badge.open"))
    }
}

import SwiftUI
import SwiftData
import PhotoCore

/// Start "Heute": der nächste kurze Block, die Serie und die Räume in Arbeit.
struct HomeView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Query(sort: \Space.createdAt, order: .reverse) private var spaces: [Space]
    @Query(sort: \FocusSession.date) private var sessions: [FocusSession]
    @AppStorage(AppRecipe.todayMinutesKey) private var todayMinutes = 0

    let onScan: () -> Void
    let onStart: (Space) -> Void
    let onAfter: (Space) -> Void

    private var open: [Space] { spaces.filter { !$0.isFinished } }
    private var nextSpace: Space? { open.first { $0.nextTask != nil } }
    private var readyForAfter: Space? { open.first { $0.nextTask == nil && $0.afterPhoto == nil } }
    private var streak: Int { Tally.gentleStreak(sessions.map(\.date)) }
    private var doneToday: Bool { sessions.contains { Calendar.current.isDateInToday($0.date) } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    dayHeader
                    Label(T("home.why", AppRecipe.goalText(OnboardingStore.load()["goal"])), systemImage: "heart.fill")
                        .font(theme.font(.footnote, weight: .semibold))
                        .foregroundStyle(theme.accent)
                    if let nextSpace, let task = nextSpace.nextTask {
                        nextBlock(nextSpace, task)
                    } else if spaces.isEmpty {
                        firstPhoto
                    } else if readyForAfter == nil {
                        newSpaceCard
                    }
                    if let readyForAfter { afterCard(readyForAfter) }
                    GrowingSteps(sessions: sessions, letGo: Achievements.letGoTotal(spaces))
                    statsRow
                    if !open.isEmpty {
                        SectionHeader(T("home.inprogress"), trailing: "\(open.count)")
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(open) { space in
                                    NavigationLink { SpaceDetailView(space: space, onStart: onStart, onAfter: onAfter) } label: {
                                        SpaceTile(space: space)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
            .screenBackground()
            .navigationTitle(T("tab.home"))
        }
    }

    /// Wochentag-Leiste: an welchen Tagen der letzten Woche wurde ausgemistet?
    private var dayHeader: some View {
        HStack(spacing: 8) {
            ForEach((0..<7).reversed(), id: \.self) { back in
                let day = Calendar.current.date(byAdding: .day, value: -back, to: .now) ?? .now
                let active = sessions.contains { Calendar.current.isDate($0.date, inSameDayAs: day) }
                VStack(spacing: 4) {
                    Text(day.formatted(.dateTime.weekday(.narrow))).font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .fill(active ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.secondary.opacity(0.15)))
                        .frame(height: 26)
                        .overlay {
                            if active { Image(systemName: "checkmark").font(.caption.weight(.bold)).foregroundStyle(theme.onAccent) }
                        }
                        .overlay {
                            if back == 0 && !active {
                                RoundedRectangle(cornerRadius: 5, style: .continuous).stroke(theme.accent, lineWidth: 2)
                            }
                        }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(T("home.streak.a11y", streak))
    }

    private func nextBlock(_ space: Space, _ task: PlanTask) -> some View {
        Card(padding: 20) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(doneToday ? T("home.next.again") : T("home.next")).font(.caption.weight(.bold)).foregroundStyle(theme.accent)
                    Spacer()
                    if streak > 0 { InfoPill(T("home.streak", streak), systemImage: "flame.fill", tint: theme.accentSecondary) }
                }
                Text(task.title).font(theme.font(.title2, weight: .bold))
                if streak == 0 && !sessions.isEmpty {
                    Text(T("home.welcomeback")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                if !task.why.isEmpty {
                    Text(T("task.why", task.why)).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                Label(T("home.next.meta", space.name, TimeText.range(task)), systemImage: AppRecipe.spaceSymbol(space.kind))
                    .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                energyPicker
                Button { onStart(space) } label: {
                    Label(T("home.next.start", min(task.timerMinutes, AppRecipe.sessionMinutes)), systemImage: "timer")
                }
                .buttonStyle(.primary)
            }
        }
    }

    /// Wie viel Zeit und Kraft heute? Passt Uhr und nächsten Plan an, ohne den Fragebogen zu ändern.
    private var energyPicker: some View {
        let current = todayMinutes > 0 ? todayMinutes : AppRecipe.sessionMinutes
        return VStack(alignment: .leading, spacing: 6) {
            Text(T("home.energy")).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            Picker(T("home.energy"), selection: Binding(get: { current }, set: { todayMinutes = $0; Haptics.tick() })) {
                Text(T("home.energy.5")).tag(5)
                Text(T("home.energy.15")).tag(15)
                Text(T("home.energy.60")).tag(60)
            }
            .pickerStyle(.segmented)
        }
    }

    private var firstPhoto: some View {
        Card(padding: 20) {
            VStack(alignment: .leading, spacing: 12) {
                Image(systemName: "square.grid.3x3.topleft.filled").font(.system(size: 36)).foregroundStyle(theme.accent)
                Text(T("home.first.title")).font(theme.font(.title2, weight: .bold))
                Text(T("home.first.sub")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                Button(action: onScan) { Label(T("scan.title"), systemImage: "camera.fill") }
                    .buttonStyle(.primary)
                if !core.purchases.hasAccess {
                    Text(T("home.free", core.gate.freeScansLeft)).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
    }

    private var newSpaceCard: some View {
        Card {
            HStack(spacing: 14) {
                Image(systemName: "plus.viewfinder").font(.title).foregroundStyle(theme.accent)
                VStack(alignment: .leading, spacing: 3) {
                    Text(T("home.new.title")).font(theme.font(.headline, weight: .bold))
                    Text(T("home.new.sub")).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Button(action: onScan) { Image(systemName: "camera.fill") }
                    .buttonStyle(.primary).frame(width: 64)
                    .accessibilityLabel(T("scan.title"))
            }
        }
    }

    private func afterCard(_ space: Space) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("home.after.title", space.name), systemImage: "rectangle.split.2x1.fill")
                    .font(theme.font(.headline, weight: .bold))
                Text(T("home.after.sub")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                Button { onAfter(space) } label: { Label(T("space.after"), systemImage: "camera.fill") }
                    .buttonStyle(.secondary)
            }
        }
    }

    private var statsRow: some View {
        HStack(spacing: 10) {
            LightStat(value: "\(Achievements.letGoTotal(spaces))", label: T("stat.letgo"))
            LightStat(value: "\(Achievements.minutesTotal(sessions))", label: T("stat.minutes"))
            LightStat(value: "\(spaces.filter(\.isFinished).count)", label: T("stat.finished"))
        }
        .padding(14)
        .cardSurface()
    }
}

/// Kachel eines Raums in Arbeit.
struct SpaceTile: View {
    @Environment(\.theme) private var theme
    let space: Space

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SpacePhoto(data: space.beforePhoto, kind: space.kind)
                .frame(width: 150, height: 100)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            Text(space.name).font(theme.font(.subheadline, weight: .bold)).lineLimit(1)
            ProgressView(value: space.progress).tint(theme.accent)
            Text(T("space.progress", Int((space.progress * 100).rounded()))).font(.caption).foregroundStyle(.secondary)
        }
        .frame(width: 150)
        .padding(12)
        .cardSurface()
    }
}

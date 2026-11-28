import SwiftUI
import SwiftData
import PhotoCore

/// Startseite: aktuelle Rasen-Note, was diesen Monat ansteht, Verlauf der Prüfungen.
struct LawnHomeView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \LawnCheck.date, order: .reverse) private var checks: [LawnCheck]
    @Query private var marks: [CareMark]
    let onScan: (CheckMode) -> Void
    let onShowCalendar: () -> Void

    @State private var appeared = false

    private var graded: [LawnCheck] { checks.filter(\.countsForGrade) }
    private var latest: LawnCheck? { graded.first }
    private var month: Int { Calendar.current.component(.month, from: .now) }
    private var year: Int { Calendar.current.component(.year, from: .now) }

    private var monthTasks: [CareTask] {
        let profile = LawnProfile(answers: OnboardingStore.load())
        let problems = Set(latest?.analysis?.problems.map(\.kind) ?? [])
        let all = CareCalendar.tasks(profile: profile, problems: problems, southern: Hemisphere.isSouthern())
        return CareCalendar.tasks(in: month, of: all)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    gradeCard.rise(appeared)
                    actions.rise(appeared, delay: 0.05)
                    monthCard.rise(appeared, delay: 0.1)
                    if graded.count >= 2 { trendCard.rise(appeared, delay: 0.15) }
                    if !checks.isEmpty { history.rise(appeared, delay: 0.2) }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 110)
            }
            .screenBackground()
            .navigationTitle(T("home.title"))
            .navigationDestination(for: UUID.self) { id in
                if let check = checks.first(where: { $0.id == id }) {
                    CheckDetailView(check: check)
                }
            }
            .onAppear { appeared = true }
        }
    }

    @ViewBuilder private var gradeCard: some View {
        if let latest, let analysis = latest.analysis {
            NavigationLink(value: latest.id) {
                Card {
                    VStack(alignment: .leading, spacing: 12) {
                        GradePlaque(score: latest.score, scores: analysis.scores, trend: LawnGrade.trend(checks))
                        Divider()
                        HStack {
                            Text(analysis.headline).font(theme.font(.subheadline)).foregroundStyle(.primary)
                                .multilineTextAlignment(.leading)
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                        }
                        Text(T("home.checked", latest.date.formatted(.relative(presentation: .named))))
                            .font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                }
            }
            .buttonStyle(.plain)
        } else {
            Card {
                VStack(spacing: 14) {
                    Image(systemName: "leaf.circle.fill").font(.system(size: 52)).foregroundStyle(theme.accent)
                    Text(T("home.empty.title")).font(theme.heading(.title3)).multilineTextAlignment(.center)
                    Text(T("home.empty.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }
        }
    }

    private var actions: some View {
        HStack(spacing: 12) {
            Button { onScan(.lawn) } label: {
                Label(T("mode.lawn.short"), systemImage: "square.grid.3x3.fill").frame(maxWidth: .infinity)
            }
            .buttonStyle(.primary)
            Button { onScan(.weed) } label: {
                Label(T("mode.weed.short"), systemImage: "camera.macro").frame(maxWidth: .infinity)
            }
            .buttonStyle(.secondary)
        }
    }

    private var monthCard: some View {
        Button(action: onShowCalendar) {
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(T("home.month", MonthName.long(month))).font(theme.heading(.headline)).foregroundStyle(.primary)
                        Spacer()
                        Text(T("home.calendar")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(theme.accent)
                        Image(systemName: "chevron.right").font(.caption).foregroundStyle(theme.accent)
                    }
                    if monthTasks.isEmpty {
                        Text(T("home.month.none")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    } else {
                        ForEach(monthTasks) { task in
                            let done = CareCalendar.isDone(task, marks: Set(marks.map(\.key)), year: year)
                            HStack(spacing: 12) {
                                Image(systemName: done ? "checkmark.circle.fill" : task.symbol)
                                    .foregroundStyle(done ? Color(hex: 0x2F7D1E) : theme.accent)
                                    .frame(width: 26)
                                Text(T(task.titleKey)).font(theme.font(.subheadline))
                                    .strikethrough(done).foregroundStyle(done ? Color.secondary : Color.primary)
                                Spacer()
                                if task.isFocus && !done {
                                    Text(T("calendar.focus")).font(theme.font(.caption2, weight: .bold))
                                        .foregroundStyle(theme.onAccent)
                                        .padding(.horizontal, 6).padding(.vertical, 3)
                                        .background(theme.accentSecondary, in: RoundedRectangle(cornerRadius: 4))
                                }
                            }
                        }
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var trendCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("home.trend")).font(theme.heading(.headline))
                ScoreTrendLine(values: graded.prefix(8).reversed().map(\.score))
                    .frame(height: 110)
                Text(T("home.trend.d", graded.count)).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
        }
    }

    private var history: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("home.history"), trailing: "\(checks.count)")
            ForEach(checks.prefix(12)) { check in
                NavigationLink(value: check.id) {
                    HStack(spacing: 12) {
                        LawnThumb(data: check.photo)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(check.headline.isEmpty ? T("home.history.untitled") : check.headline)
                                .font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.primary)
                                .lineLimit(2).multilineTextAlignment(.leading)
                            Text(check.date.formatted(date: .abbreviated, time: .omitted))
                                .font(theme.font(.caption)).foregroundStyle(.secondary)
                        }
                        Spacer()
                        if check.countsForGrade {
                            Text("\(check.score)")
                                .font(.system(.title3, design: .serif, weight: .heavy))
                                .foregroundStyle(LawnGrade.level(check.score).color)
                        } else {
                            Image(systemName: "camera.macro").foregroundStyle(theme.accentSecondary)
                        }
                    }
                    .padding(12)
                    .cardSurface()
                }
                .buttonStyle(.plain)
                .contextMenu {
                    Button(role: .destructive) {
                        context.delete(check)
                        try? context.save()
                    } label: { Label(T("common.delete"), systemImage: "trash") }
                }
            }
        }
    }
}

/// Gespeicherte Prüfung ansehen.
struct CheckDetailView: View {
    let check: LawnCheck

    var body: some View {
        ScrollView {
            if let analysis = check.analysis {
                LawnReport(analysis: analysis, mode: check.mode, photo: check.photo.flatMap { UIImage(data: $0) }, previousScore: nil)
                    .padding(.horizontal, 18)
                    .padding(.bottom, 40)
            }
        }
        .screenBackground()
        .navigationTitle(check.date.formatted(date: .abbreviated, time: .omitted))
        .navigationBarTitleDisplayMode(.inline)
    }
}

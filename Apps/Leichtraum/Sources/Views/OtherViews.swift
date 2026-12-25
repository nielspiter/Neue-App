import SwiftUI
import SwiftData
import PhotoCore

/// Erfolge: was schon gegangen ist, die Ausmist-Reise, Vorher/Nachher, Abzeichen.
struct ProgressScreen: View {
    @Environment(\.theme) private var theme
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Space.createdAt) private var spaces: [Space]
    @Query(sort: \FocusSession.date) private var sessions: [FocusSession]
    let onScan: () -> Void
    let onStartNext: () -> Void
    let onAfter: (Space) -> Void

    private var allItems: [PlanItem] { spaces.flatMap(\.items) }
    private var letGo: Int { Achievements.letGoTotal(spaces) }
    private var finished: [Space] { spaces.filter { $0.isFinished && $0.afterPhoto != nil } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    hero
                    HStack(spacing: 10) {
                        LightStat(value: "\(Achievements.minutesTotal(sessions))", label: T("stat.minutes"))
                        LightStat(value: "\(Achievements.sessionsThisWeek(sessions))", label: T("progress.week"))
                        LightStat(value: "\(Tally.gentleStreak(sessions.map(\.date)))", label: T("progress.streak"))
                    }
                    .padding(14)
                    .cardSurface()
                    SectionHeader(T("progress.journey"))
                    RoadmapView(steps: journey)
                    if !finished.isEmpty {
                        SectionHeader(T("progress.gallery"), trailing: "\(finished.count)")
                        ForEach(finished) { space in
                            VStack(alignment: .leading, spacing: 6) {
                                BeforeAfterSlider(before: space.beforePhoto, after: space.afterPhoto, kind: space.kind)
                                    .frame(height: 180)
                                Text(T("spaces.row.done.named", space.name, space.letGoDone))
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                    if !sessions.isEmpty {
                        SectionHeader(T("progress.history"), trailing: "\(sessions.count)")
                        Card(padding: 14) {
                            VStack(spacing: 0) {
                                let recent = Array(sessions.reversed().prefix(8))
                                ForEach(Array(recent.enumerated()), id: \.offset) { index, session in
                                    HStack(spacing: 10) {
                                        Image(systemName: "timer").foregroundStyle(theme.accent)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(session.taskTitle.isEmpty ? session.spaceName : session.taskTitle)
                                                .font(theme.font(.subheadline, weight: .semibold)).lineLimit(1)
                                            Text(session.date.formatted(.dateTime.weekday(.wide).day().month()))
                                                .font(.caption).foregroundStyle(.secondary)
                                        }
                                        Spacer()
                                        Text(T("profile.minutes", session.minutes)).font(.caption.weight(.semibold))
                                            .foregroundStyle(.secondary)
                                    }
                                    .padding(.vertical, 8)
                                    .accessibilityElement(children: .combine)
                                    if index < recent.count - 1 { Divider() }
                                }
                            }
                        }
                    }
                    SectionHeader(T("progress.badges"), trailing: "\(badges.unlocked.count)/\(badges.all.count)")
                    Card { BadgeGrid(store: badges) }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
            .screenBackground()
            .navigationTitle(T("tab.progress"))
        }
    }

    private var hero: some View {
        Card(padding: 20) {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("progress.letgo")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                CountUp(Double(letGo), font: .system(size: 60, weight: .heavy, design: theme.fontDesign))
                    .foregroundStyle(theme.accent)
                HStack(spacing: 14) {
                    ForEach([Decision.donate, .sell, .trash]) { decision in
                        Label("\(allItems.filter { $0.decision == decision && $0.isDone }.count)", systemImage: decision.systemImage)
                            .font(theme.font(.subheadline, weight: .bold))
                            .foregroundStyle(DecisionColor.of(decision, theme: theme))
                            .accessibilityLabel("\(decision.title): \(allItems.filter { $0.decision == decision && $0.isDone }.count)")
                    }
                }
            }
        }
    }

    private struct Goal {
        let id: String
        let done: Bool
        var actionTitle: String? = nil
        var action: (() -> Void)? = nil
    }

    private var journey: [RoadmapStep] {
        let best = max(Streaks.compute(dates: sessions.map(\.date)).best, Tally.gentleStreak(sessions.map(\.date)))
        var goals: [Goal] = []
        goals.append(Goal(id: "photo", done: !spaces.isEmpty, actionTitle: T("scan.title"), action: onScan))
        goals.append(Goal(id: "block", done: !sessions.isEmpty, actionTitle: T("progress.j.block.cta"), action: onStartNext))
        goals.append(Goal(id: "ten", done: letGo >= 10))
        var afterGoal = Goal(id: "after", done: spaces.contains { $0.isFinished })
        if let open = spaces.first(where: { !$0.isFinished }) {
            afterGoal.actionTitle = T("space.after")
            afterGoal.action = { onAfter(open) }
        }
        goals.append(afterGoal)
        goals.append(Goal(id: "streak", done: best >= 7))
        goals.append(Goal(id: "hundred", done: letGo >= 100))
        let current = goals.firstIndex { !$0.done }
        var steps: [RoadmapStep] = []
        for (index, goal) in goals.enumerated() {
            let state: RoadmapStep.Status = goal.done ? .done : (index == current ? .current : .upcoming)
            steps.append(RoadmapStep(
                id: goal.id,
                title: T("progress.j.\(goal.id)"),
                detail: T("progress.j.\(goal.id).d"),
                state: state,
                actionTitle: state == .current ? goal.actionTitle : nil,
                action: state == .current ? goal.action : nil
            ))
        }
        return steps
    }
}

/// Profil mit den gemeinsamen Einstellungen und der täglichen Erinnerung.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage("leichtraum.reminder") private var reminder = false
    @AppStorage("leichtraum.reminderHour") private var hour = 18

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                Section {
                    Toggle(T("profile.reminder"), isOn: $reminder)
                        .onChange(of: reminder) { _, _ in reschedule() }
                    if reminder {
                        Picker(T("profile.reminder.time"), selection: $hour) {
                            ForEach([8, 12, 17, 18, 19, 20], id: \.self) { Text(T("profile.hour", $0)).tag($0) }
                        }
                        .onChange(of: hour) { _, _ in reschedule() }
                    }
                    LabeledContent(T("profile.session"), value: T("profile.minutes", AppRecipe.sessionMinutes))
                    Button(T("profile.redo")) { OnboardingStore.reset() }
                } header: {
                    Text(T("profile.section"))
                } footer: {
                    Text(T("profile.footer"))
                }
            }
            .navigationTitle(T("tab.profile"))
        }
    }

    private func reschedule() {
        Task {
            Reminders.cancel(["leichtraum.daily"])
            guard reminder else { return }
            if await Reminders.requestPermission() {
                await Reminders.scheduleDaily(id: "leichtraum.daily", hour: hour, minute: 0, title: "Leichtraum",
                                              body: T("rem.daily", AppRecipe.goalText(OnboardingStore.load()["goal"])))
            } else {
                reminder = false
            }
        }
    }

    private func deleteAll() {
        try? context.delete(model: Space.self)
        try? context.delete(model: FocusSession.self)
        try? context.save()
        badges.reset()
        reminder = false
        Reminders.cancel(["leichtraum.daily", "leichtraum.timer"])
    }
}

/// Nach dem Fragebogen: so läuft dein Ausmisten.
struct PlanIntroView: View {
    @Environment(\.theme) private var theme
    let answers: OnboardingAnswers
    let onContinue: () -> Void
    @State private var appeared = false

    private var minutes: Int { answers.int("minutes") ?? 15 }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text(T("intro.title")).font(theme.font(.largeTitle, weight: .bold))
                    .multilineTextAlignment(.center)
                    .padding(.top, 36)
                Text(T("intro.sub", minutes)).font(theme.font(.body)).foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                VStack(spacing: 0) {
                    step(1, "camera.viewfinder", T("intro.s1"), T("intro.s1.d"))
                    step(2, "shippingbox.fill", T("intro.s2"), T("intro.s2.d"))
                    step(3, "timer", T("intro.s3", minutes), T("intro.s3.d"))
                    step(4, "rectangle.split.2x1.fill", T("intro.s4"), T("intro.s4.d"))
                }
                .padding(16)
                .cardSurface()
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 24)
                HStack(spacing: 10) {
                    InfoPill(AppRecipe.goalText(answers["goal"]), systemImage: "target", tint: theme.accent)
                    InfoPill(T("profile.minutes", minutes), systemImage: "timer", tint: theme.accent)
                }
                Text(T("intro.note")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 22)
        }
        .screenBackground()
        .safeAreaInset(edge: .bottom) {
            Button(T("intro.cta"), action: onContinue)
                .buttonStyle(.primary)
                .padding(.horizontal, 22)
                .padding(.vertical, 10)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) { appeared = true }
            Haptics.success()
        }
    }

    private func step(_ number: Int, _ icon: String, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous).fill(theme.accent.opacity(0.14))
                Image(systemName: icon).foregroundStyle(theme.accent)
            }
            .frame(width: 40, height: 40)
            VStack(alignment: .leading, spacing: 3) {
                Text("\(number). \(title)").font(theme.font(.headline, weight: .bold))
                Text(detail).font(theme.font(.subheadline)).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 8)
    }
}

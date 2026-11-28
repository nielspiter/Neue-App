import SwiftUI
import SwiftData
import PhotoCore

/// Jahres-Pflegekalender: Monatsleiste, Aufgaben mit Mengen für die eigene Fläche, abhaken, Erinnerungen.
struct CareCalendarView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \LawnCheck.date, order: .reverse) private var checks: [LawnCheck]
    @Query private var marks: [CareMark]
    @AppStorage(CareReminders.storageKey) private var remindersOn = false

    @State private var selected = Calendar.current.component(.month, from: .now)

    private var currentMonth: Int { Calendar.current.component(.month, from: .now) }
    private var year: Int { Calendar.current.component(.year, from: .now) }
    private var southern: Bool { Hemisphere.isSouthern() }
    private var profile: LawnProfile { LawnProfile(answers: OnboardingStore.load()) }
    private var markKeys: Set<String> { Set(marks.map(\.key)) }

    private var allTasks: [CareTask] {
        let latest = checks.first { $0.countsForGrade }
        let problems = Set(latest?.analysis?.problems.map(\.kind) ?? [])
        return CareCalendar.tasks(profile: profile, problems: problems, southern: southern)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    yearProgress
                    monthStrip
                    tasksOfMonth
                    reminderCard
                    if southern {
                        Label(T("calendar.southern"), systemImage: "globe.americas.fill")
                            .font(theme.font(.footnote)).foregroundStyle(.secondary)
                    }
                    Text(T("calendar.estimate")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 110)
            }
            .screenBackground()
            .navigationTitle(T("calendar.title"))
        }
    }

    private var yearProgress: some View {
        let done = allTasks.filter { CareCalendar.isDone($0, marks: markKeys, year: year) }.count
        let total = max(allTasks.count, 1)
        return Card {
            HStack(spacing: 16) {
                ProgressRing(progress: Double(done) / Double(total), lineWidth: 10)
                    .frame(width: 62, height: 62)
                    .overlay(Text("\(done)").font(.system(.title3, design: .serif, weight: .heavy)))
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("calendar.year", year)).font(theme.heading(.headline))
                    Text(T("calendar.year.d", done, allTasks.count)).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
        }
    }

    private var monthStrip: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(1...12, id: \.self) { month in
                        monthChip(month).id(month)
                    }
                }
                .padding(.vertical, 2)
            }
            .onAppear { proxy.scrollTo(selected, anchor: .center) }
        }
    }

    private func monthChip(_ month: Int) -> some View {
        let tasks = CareCalendar.tasks(in: month, of: allTasks)
        let isSelected = month == selected
        let focus = tasks.contains { $0.isFocus }
        return Button {
            Haptics.tick()
            withAnimation(.snappy) { selected = month }
        } label: {
            VStack(spacing: 6) {
                Text(MonthName.short(month)).font(theme.font(.subheadline, weight: .bold))
                HStack(spacing: 3) {
                    ForEach(0..<min(tasks.count, 4), id: \.self) { _ in
                        Capsule().frame(width: 4, height: 10)
                    }
                }
                .frame(height: 10)
                .foregroundStyle(isSelected ? theme.onAccent : (focus ? theme.accentSecondary : theme.accent.opacity(0.6)))
            }
            .foregroundStyle(isSelected ? theme.onAccent : Color.primary)
            .frame(width: 58, height: 64)
            .background(isSelected ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.cardBackground),
                        in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay {
                if month == currentMonth && !isSelected {
                    RoundedRectangle(cornerRadius: 8, style: .continuous).strokeBorder(theme.accent, lineWidth: 2)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(MonthName.long(month)), \(tasks.count)")
    }

    @ViewBuilder private var tasksOfMonth: some View {
        let tasks = CareCalendar.tasks(in: selected, of: allTasks)
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(MonthName.long(selected), trailing: selected == currentMonth ? T("calendar.now") : nil)
            if tasks.isEmpty {
                Card {
                    Label(T("calendar.rest"), systemImage: "moon.zzz.fill")
                        .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
            }
            ForEach(tasks) { task in taskCard(task) }
        }
    }

    private func taskCard(_ task: CareTask) -> some View {
        let done = CareCalendar.isDone(task, marks: markKeys, year: year)
        return Card {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 12) {
                    Image(systemName: task.symbol)
                        .font(.title3)
                        .foregroundStyle(theme.onAccent)
                        .frame(width: 42, height: 42)
                        .background(done ? Color.secondary.opacity(0.5) : theme.accent, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T(task.titleKey)).font(theme.heading(.headline))
                        Text(task.months.map(MonthName.short).joined(separator: " · "))
                            .font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                    Spacer()
                    if task.isFocus {
                        Text(T("calendar.focus")).font(theme.font(.caption2, weight: .bold))
                            .foregroundStyle(theme.onAccent)
                            .padding(.horizontal, 6).padding(.vertical, 3)
                            .background(theme.accentSecondary, in: RoundedRectangle(cornerRadius: 4))
                    }
                }
                Text(T(task.detailKey)).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                if let total = CareCalendar.total(task.amount, area: profile.area) {
                    Label(amountText(task, total), systemImage: "scalemass.fill")
                        .font(theme.font(.footnote, weight: .semibold))
                        .foregroundStyle(theme.accent)
                }
                Button { toggle(task, done: done) } label: {
                    Label(done ? T("calendar.done") : T("calendar.markDone"),
                          systemImage: done ? "checkmark.circle.fill" : "circle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.secondary)
            }
        }
        .opacity(done ? 0.75 : 1)
    }

    private func amountText(_ task: CareTask, _ total: (low: Double, high: Double, unit: String)) -> String {
        let area = Int(profile.area)
        let digits = total.unit == "kg" ? 1 : 0
        let low = total.low.formatted(.number.precision(.fractionLength(digits)))
        let high = total.high.formatted(.number.precision(.fractionLength(digits)))
        switch task.amount {
        case .litersPerSquareMeterWeekly:
            return T("amount.water", low, area)
        default:
            return T("amount.range", low, high, total.unit, area)
        }
    }

    private var reminderCard: some View {
        Card {
            Toggle(isOn: $remindersOn) {
                VStack(alignment: .leading, spacing: 3) {
                    Label(T("calendar.reminders"), systemImage: "bell.fill").font(theme.font(.headline, weight: .semibold))
                    Text(T("calendar.reminders.d")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
            }
            .tint(theme.accent)
            .onChange(of: remindersOn) { _, on in
                if on { CareReminders.schedule(allTasks) } else { CareReminders.cancelAll() }
            }
        }
    }

    private func toggle(_ task: CareTask, done: Bool) {
        if done {
            let key = CareMark.key(task.id, year)
            for mark in marks where mark.key == key { context.delete(mark) }
        } else {
            context.insert(CareMark(taskID: task.id, year: year))
            Haptics.success()
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
    }
}

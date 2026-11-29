import SwiftUI
import SwiftData
import PhotoCore

/// Ein Ausmist-Block: Uhr läuft rückwärts, Schritte der Aufgabe zum Abhaken.
struct FocusTimerView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(\.dismiss) private var dismiss

    let space: Space
    let task: PlanTask

    @State private var total: Int = 15 * 60
    @State private var endDate: Date?
    @State private var pausedLeft: Int?
    @State private var checked: Set<Int> = []
    @State private var finished = false
    @State private var reader = StepReader()

    private var reminderID: String { "leichtraum.timer" }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    if finished { doneView } else { clock; stepsList }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(space.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { Reminders.cancel([reminderID]); reader.stop(); dismiss() }
                }
                if !finished {
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            Haptics.tap()
                            reader.read(title: task.title, steps: task.steps)
                        } label: {
                            Label(T("timer.read"), systemImage: "speaker.wave.2.fill")
                        }
                    }
                }
            }
            .safeAreaInset(edge: .bottom) { controls }
            .overlay { if finished { ConfettiView(count: 60).allowsHitTesting(false) } }
        }
        .onAppear { total = max(1, min(task.timerMinutes, AppRecipe.sessionMinutes)) * 60 }
        .onDisappear { reader.stop() }
        .interactiveDismissDisabled(endDate != nil && !finished)
    }

    private func secondsLeft(at now: Date) -> Int {
        if let pausedLeft { return pausedLeft }
        guard let endDate else { return total }
        return max(0, Int(endDate.timeIntervalSince(now).rounded(.up)))
    }

    private var clock: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let left = secondsLeft(at: timeline.date)
            VStack(spacing: 14) {
                Text(task.title).font(theme.font(.title3, weight: .bold)).multilineTextAlignment(.center)
                Text(task.zone).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                ZStack {
                    ProgressRing(progress: 1 - Double(left) / Double(max(total, 1)), lineWidth: 16)
                    VStack(spacing: 2) {
                        Text(left.clock)
                            .font(.system(size: 54, weight: .bold, design: theme.fontDesign))
                            .monospacedDigit()
                            .contentTransition(.numericText())
                        Text(endDate == nil ? T("timer.ready") : pausedLeft != nil ? T("timer.paused") : T("timer.running"))
                            .font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                    }
                }
                .frame(width: 230, height: 230)
                .accessibilityElement(children: .combine)
            }
            .padding(.top, 16)
            .onChange(of: left) { _, value in
                if value == 0 && endDate != nil && !finished { complete() }
            }
        }
    }

    private var stepsList: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(T("timer.steps"))
            Card(padding: 14) {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(Array(task.steps.enumerated()), id: \.offset) { index, step in
                        Button {
                            Haptics.tick()
                            if checked.contains(index) { checked.remove(index) } else { checked.insert(index) }
                        } label: {
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: checked.contains(index) ? "checkmark.square.fill" : "square")
                                    .foregroundStyle(checked.contains(index) ? theme.accent : .secondary)
                                Text(step).font(theme.font(.subheadline))
                                    .foregroundStyle(checked.contains(index) ? .secondary : .primary)
                                    .multilineTextAlignment(.leading)
                                Spacer()
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            Text(T("timer.hint")).font(.caption).foregroundStyle(.secondary)
        }
    }

    private var doneView: some View {
        VStack(spacing: 14) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 70))
                .foregroundStyle(theme.accent)
                .padding(.top, 40)
            Text(T("timer.done.title")).font(theme.font(.title, weight: .bold)).multilineTextAlignment(.center)
            Text(T("timer.done.sub")).font(theme.font(.body)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            if let next = space.nextTask {
                Card {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("next.label")).font(.caption.weight(.semibold)).foregroundStyle(theme.accent)
                        Text(next.title).font(theme.font(.headline, weight: .bold))
                        Text(T("timer.done.next")).font(.caption).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                Text(T("timer.done.after")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(theme.accent)
                    .multilineTextAlignment(.center)
            }
        }
    }

    @ViewBuilder
    private var controls: some View {
        VStack(spacing: 8) {
            if finished {
                Button(T("timer.close")) { dismiss() }.buttonStyle(.primary)
            } else if endDate == nil {
                Button { start() } label: { Label(T("timer.start", total / 60), systemImage: "play.fill") }
                    .buttonStyle(.primary)
                Button(T("timer.skip")) { complete(countsAsSession: false) }.buttonStyle(.secondary)
            } else {
                Button { togglePause() } label: {
                    Label(pausedLeft == nil ? T("timer.pause") : T("timer.resume"), systemImage: pausedLeft == nil ? "pause.fill" : "play.fill")
                }
                .buttonStyle(.secondary)
                Button(T("timer.finish")) { complete() }.buttonStyle(.primary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.bar)
    }

    private func start() {
        Haptics.tap()
        let end = Date.now.addingTimeInterval(TimeInterval(total))
        endDate = end
        Task { await Reminders.scheduleOnce(id: reminderID, at: end, title: "Leichtraum", body: T("timer.rem")) }
    }

    private func togglePause() {
        Haptics.tap()
        if let left = pausedLeft {
            let end = Date.now.addingTimeInterval(TimeInterval(left))
            endDate = end
            pausedLeft = nil
            Task { await Reminders.scheduleOnce(id: reminderID, at: end, title: "Leichtraum", body: T("timer.rem")) }
        } else {
            pausedLeft = secondsLeft(at: .now)
            Reminders.cancel([reminderID])
        }
    }

    /// Block abschließen: Aufgabe erledigt, Zeit zählt für die Serie.
    /// Ohne Uhr ("schon erledigt") zählt keine Zeit für die Serie.
    private func complete(countsAsSession: Bool = true) {
        guard !finished else { return }
        Reminders.cancel([reminderID])
        if countsAsSession {
            let spentSeconds = total - secondsLeft(at: .now)
            let minutes = max(1, Int((Double(spentSeconds) / 60).rounded()))
            context.insert(FocusSession(minutes: minutes, spaceName: space.name, taskTitle: task.title))
        }
        var tasks = space.tasks
        if let index = tasks.firstIndex(where: { $0.id == task.id }) { tasks[index].isDone = true }
        space.tasks = tasks
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        Haptics.success()
        withAnimation(.spring) { finished = true }
    }
}

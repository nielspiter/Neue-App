import SwiftUI
import UserNotifications
import PhotoCore

/// Lernziel bis zur nächsten Arbeit: was wiederkommt, üben, als geübt abhaken, optional Erinnerung in 7 Tagen.
/// Ob es sitzt, zeigt erst die nächste Arbeit; „Geübt“ ist kein Lernfortschritt.
struct LearningGoalCard<Practice: View>: View {
    @Environment(\.theme) private var theme
    @AppStorage(Learner.countKey) private var learnerCount = 1
    let goal: LearningGoal
    /// Meldet, ob das Lernziel als geübt abgehakt ist (für die Wahl des einen schwarzen Hauptknopfs, Rotstift-D18).
    let onPracticed: (Bool) -> Void
    /// Übungs-Knopf; bekommt, ob schon geübt wurde (dann Nebenknopf statt Hauptknopf).
    let practice: (Bool) -> Practice
    @State private var practicedAt: Date?
    @State private var reminder: ReminderState = .none

    private enum ReminderState { case none, set, denied }

    init(goal: LearningGoal, onPracticed: @escaping (Bool) -> Void = { _ in },
         @ViewBuilder practice: @escaping (Bool) -> Practice) {
        self.goal = goal
        self.onPracticed = onPracticed
        self.practice = practice
    }

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Label(T("goal.title"), systemImage: "scope")
                    .font(.subheadline.weight(.semibold)).foregroundStyle(theme.accent)
                Text(goal.text).font(theme.heading(.title3)).fixedSize(horizontal: false, vertical: true)
                Text(meta).font(.subheadline).foregroundStyle(Color.subtleText)
                    .fixedSize(horizontal: false, vertical: true)
                practice(practicedAt != nil)
                if let practicedAt {
                    Label(T("goal.practiced", practicedAt.formatted(date: .abbreviated, time: .omitted)), systemImage: "checkmark.circle.fill")
                        .font(.subheadline).foregroundStyle(Color.verdictRight)
                        .fixedSize(horizontal: false, vertical: true)
                    switch reminder {
                    case .none:
                        Button { remind() } label: { Label(T("goal.remind"), systemImage: "bell") }
                            .font(.subheadline.weight(.semibold)).frame(minHeight: 44)
                    case .set:
                        Text(T("goal.remind.set")).font(.footnote).foregroundStyle(Color.subtleText)
                    case .denied:
                        Text(T("goal.remind.denied")).font(.footnote).foregroundStyle(Color.subtleText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } else {
                    Button {
                        Haptics.tick()
                        GoalLog.markPracticed(goal)
                        practicedAt = GoalLog.practicedAt(goal)
                    } label: {
                        Label(T("goal.done"), systemImage: "checkmark")
                            .font(.subheadline.weight(.semibold))
                            .frame(minHeight: 44)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(theme.accent)
                }
            }
        }
        .onAppear { practicedAt = GoalLog.practicedAt(goal) }
        .onChange(of: goal) { practicedAt = GoalLog.practicedAt(goal); reminder = .none }
        .onChange(of: practicedAt != nil, initial: true) { _, practiced in onPracticed(practiced) }
    }

    private var meta: String {
        let works = goal.works == 1 ? T("goal.works.one") : T("goal.works", goal.works)
        return learnerCount > 1 ? "\(goal.subject.title) · \(goal.learner.title) · \(works)" : "\(goal.subject.title) · \(works)"
    }

    /// Eine einzelne Erinnerung in 7 Tagen, nur wenn Mitteilungen erlaubt werden.
    private func remind() {
        let center = UNUserNotificationCenter.current()
        let goal = goal
        Task { @MainActor in
            let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
            guard granted else { reminder = .denied; return }
            let content = UNMutableNotificationContent()
            content.title = T("goal.notify.title")
            content.body = T("goal.notify.body", goal.text)
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 7 * 24 * 3600, repeats: false)
            center.removePendingNotificationRequests(withIdentifiers: [goal.id])
            do {
                try await center.add(UNNotificationRequest(identifier: goal.id, content: content, trigger: trigger))
                reminder = .set
            } catch {
                reminder = .denied
            }
        }
    }
}

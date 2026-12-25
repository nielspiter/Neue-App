import SwiftUI
import PhotoCore

/// Nach dem Fragebogen: der persönliche Rasenplan mit den nächsten Schritten.
struct LawnPlanView: View {
    @Environment(\.theme) private var theme
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    @State private var appeared = false

    private var profile: LawnProfile { LawnProfile(answers: answers) }
    private var southern: Bool { Hemisphere.isSouthern() }
    private var month: Int { Calendar.current.component(.month, from: .now) }
    private var tasks: [CareTask] { CareCalendar.tasks(profile: profile, problems: [], southern: southern) }

    /// Die nächsten Aufgaben ab diesem Monat (höchstens drei).
    private var upcoming: [CareTask] {
        var result: [CareTask] = []
        for offset in 0..<12 {
            let m = ((month - 1 + offset) % 12) + 1
            for task in CareCalendar.tasks(in: m, of: tasks) where !result.contains(where: { $0.id == task.id }) {
                result.append(task)
            }
            if result.count >= 3 { break }
        }
        return Array(result.prefix(3))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Image(systemName: "leaf.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(theme.onAccent)
                    .frame(width: 92, height: 92)
                    .background(theme.accent, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .scaleEffect(appeared ? 1 : 0.6)
                    .padding(.top, 26)
                VStack(spacing: 6) {
                    Text(T("plan.title")).font(theme.heading(.title))
                    Text(T("plan.sub", Int(profile.area), T("use.\(profile.use.rawValue)")))
                        .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
                .multilineTextAlignment(.center)

                HStack(spacing: 10) {
                    StatTile(value: "\(Int(profile.area)) m²", label: T("plan.area"), systemImage: "square.dashed")
                    StatTile(value: T("sun.\(profile.sun.rawValue)"), label: T("plan.sun"), systemImage: "sun.max")
                    StatTile(value: "\(tasks.count)", label: T("plan.tasks"), systemImage: "calendar")
                }
                .rise(appeared, delay: 0.1)

                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader(T("plan.next"))
                    RoadmapView(steps: steps)
                }
                .rise(appeared, delay: 0.2)

                if !profile.worries.isEmpty {
                    Card {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(T("plan.focus")).font(theme.heading(.headline))
                            ForEach(profile.worries, id: \.self) { worry in
                                BulletRow(text: T("plan.focus.\(worry)"), symbol: "scope")
                            }
                        }
                    }
                    .rise(appeared, delay: 0.3)
                }
                Label(T("plan.nochem"), systemImage: "hand.raised.fill")
                    .font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 20)
        }
        .screenBackground()
        .safeAreaInset(edge: .bottom) {
            Button(T("plan.cta"), action: onContinue)
                .buttonStyle(.primary)
                .padding(.horizontal, 22)
                .padding(.vertical, 10)
        }
        .onAppear {
            appeared = true
            Haptics.success()
        }
    }

    private var steps: [RoadmapStep] {
        var list = [RoadmapStep(id: "photo", title: T("plan.step.photo"), detail: T("plan.step.photo.d"), state: .current)]
        for task in upcoming {
            let months = task.months.map(MonthName.short).joined(separator: ", ")
            list.append(RoadmapStep(id: task.id, title: T(task.titleKey), detail: months, state: .upcoming))
        }
        return list
    }
}

import SwiftUI
import SwiftData
import PhotoCore

/// Eine gespeicherte Arbeit mit Nachbereitung: besprechen → Fehler verstehen → üben → nach einer Woche wiederholen.
struct CorrectionDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @AppStorage(GradingScale.storageKey) private var scaleRaw = ""
    @AppStorage(GradingScale.passMarkKey) private var passMark = 0.0
    @Bindable var correction: Correction

    @State private var audience: Audience = OnboardingStore.load()["role"] == "parent" ? .child : .adult
    @State private var confirmDelete = false
    @State private var celebrate = false

    var body: some View {
        ZStack {
            if let analysis = correction.analysis {
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 18) {
                            header(analysis)
                            SectionHeader(T("follow.title"))
                            RoadmapView(steps: steps(analysis, proxy: proxy))
                            if !analysis.practice.isEmpty { practice(analysis).id("practice") }
                            tasks(analysis).id("tasks")
                            if !analysis.strengths.isEmpty || !analysis.practiceFocus.isEmpty {
                                StrengthsCard(strengths: analysis.strengths, focus: analysis.practiceFocus)
                            }
                            Text(T("result.disclaimer")).font(theme.font(.caption)).foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)
                    }
                }
            } else {
                EmptyStateView(systemImage: "questionmark.circle", title: T("detail.broken.title"), message: T("detail.broken.body"))
            }
            if celebrate { ConfettiView().allowsHitTesting(false) }
        }
        .screenBackground()
        .navigationTitle(correction.subject.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button(role: .destructive) { confirmDelete = true } label: {
                        Label(T("detail.delete"), systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
                .accessibilityLabel(T("detail.more"))
            }
        }
        .confirmationDialog(T("detail.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("detail.delete"), role: .destructive) {
                context.delete(correction)
                try? context.save()
                dismiss()
            }
        }
    }

    private var grade: Grade {
        GradingScale.current.grade(percent: correction.percent, passMark: GradingScale.currentPassMark)
    }

    private func header(_ analysis: CorrectionAnalysis) -> some View {
        Card {
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    SubjectLabel(subject: correction.subject)
                    Text(correction.topic.isEmpty ? correction.subject.title : correction.topic)
                        .font(theme.heading(.title3))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(T("detail.meta", correction.createdAt.shortDay, correction.pointsAwarded.points, correction.pointsMax.points))
                        .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    if Learner.active.count > 1 {
                        Label(correction.learner.title, systemImage: correction.learner.symbol)
                            .font(theme.font(.caption, weight: .semibold)).foregroundStyle(theme.accentSecondary)
                    }
                }
                Spacer(minLength: 0)
                GradeStamp(grade: grade, size: 84)
            }
        }
    }

    // MARK: Nachbereitung

    private func steps(_ analysis: CorrectionAnalysis, proxy: ScrollViewProxy) -> [RoadmapStep] {
        let next = FollowUp.nextStep(correction)
        func state(_ step: FollowUpStep) -> RoadmapStep.Status {
            if FollowUp.isDone(step, correction) { return .done }
            return step == next ? .current : .upcoming
        }
        let repeatDate = FollowUp.repeatDate(for: correction)
        let repeatDue = Date.now >= repeatDate
        var repeatAction: (() -> Void)?
        if repeatDue { repeatAction = { mark { correction.repeatedAt = .now } } }
        return [
            RoadmapStep(
                id: "discuss", title: T("follow.discuss"), detail: T("follow.discuss.d"), state: state(.discuss),
                actionTitle: T("follow.discuss.action"), action: { mark { correction.discussedAt = .now } }
            ),
            RoadmapStep(
                id: "understand", title: T("follow.understand"),
                detail: analysis.mistakes.isEmpty ? T("follow.understand.none") : T("follow.understand.d", analysis.mistakes.count),
                state: state(.understand),
                actionTitle: T("follow.understand.action"),
                action: {
                    withAnimation { proxy.scrollTo("tasks", anchor: .top) }
                    mark { correction.understoodAt = .now }
                }
            ),
            RoadmapStep(
                id: "practice", title: T("follow.practice"),
                detail: T("follow.practice.d", correction.practiceDone.count, correction.practiceCount),
                state: state(.practice),
                actionTitle: T("follow.practice.action"),
                action: { withAnimation { proxy.scrollTo("practice", anchor: .top) } }
            ),
            RoadmapStep(
                id: "repeat", title: T("follow.repeat"),
                detail: repeatDue ? T("follow.repeat.d") : T("follow.repeat.later", repeatDate.shortDay),
                state: state(.repeatLater),
                actionTitle: repeatDue ? T("follow.repeat.action") : nil,
                action: repeatAction
            )
        ]
    }

    private func practice(_ analysis: CorrectionAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("detail.practice"), trailing: "\(correction.practiceDone.count)/\(analysis.practice.count)")
            Text(T("detail.practice.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
            ForEach(Array(analysis.practice.enumerated()), id: \.offset) { index, item in
                PracticeCard(index: index, item: item, isDone: correction.practiceDone.contains(index)) {
                    mark {
                        var done = correction.practiceDone
                        if done.contains(index) { done.remove(index) } else { done.insert(index) }
                        correction.practiceDone = done
                    }
                }
            }
        }
    }

    private func tasks(_ analysis: CorrectionAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("result.tasks"), trailing: T("result.tasks.count", analysis.correctCount, analysis.tasks.count))
            Picker(T("audience.label"), selection: $audience.animation()) {
                ForEach(Audience.allCases, id: \.self) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            ForEach(Array(analysis.tasks.enumerated()), id: \.offset) { _, task in
                TaskCard(task: task, audience: audience)
            }
        }
    }

    /// Änderung speichern, Abzeichen prüfen, bei fertiger Nachbereitung feiern.
    private func mark(_ change: () -> Void) {
        let wasComplete = FollowUp.isComplete(correction)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { change() }
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<Correction>())) ?? []
        Achievements.evaluate(corrections: all, badges: badges)
        if !wasComplete && FollowUp.isComplete(correction) {
            Haptics.success()
            celebrate = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.4) { celebrate = false }
        }
    }
}

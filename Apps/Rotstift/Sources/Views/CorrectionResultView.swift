import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: Note als Stempel, Aufgabe für Aufgabe, Erklärungen fürs Kind, dann Nachbereitung.
struct CorrectionResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage(GradingScale.storageKey) private var scaleRaw = ""
    @AppStorage(GradingScale.passMarkKey) private var passMark = 0.0

    let image: UIImage
    let analysis: CorrectionAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    /// Schließen; `true`, wenn die Arbeit gespeichert wurde.
    let onDone: (Bool) -> Void

    @State private var audience: Audience = OnboardingStore.load()["role"] == "parent" ? .child : .adult
    @State private var learner: Learner = Learner.active.first ?? .hare
    @State private var saved: Correction?
    @State private var showFollowUp = false

    private var grade: Grade {
        GradingScale.current.grade(percent: analysis.percent, passMark: GradingScale.currentPassMark)
    }

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsable { content } else { notRecognised }
            }
            .screenBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(saved != nil) }
                }
            }
            .navigationDestination(isPresented: $showFollowUp) {
                if let saved { CorrectionDetailView(correction: saved) }
            }
        }
    }

    private var notRecognised: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(uiImage: image).resizable().scaledToFill()
                .frame(width: 150, height: 200)
                .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
            Text(T("result.none.title")).font(theme.heading(.title2)).multilineTextAlignment(.center)
            Text(analysis.note.isEmpty ? T("result.none.body") : analysis.note)
                .font(theme.font(.body)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Text(T("result.none.free")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            Spacer()
            Button(T("result.none.retake"), action: onRetake).buttonStyle(.primary)
        }
        .padding(28)
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                Picker(T("audience.label"), selection: $audience.animation()) {
                    ForEach(Audience.allCases, id: \.self) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)

                if audience == .adult { adultSummary } else { childSummary }

                if analysis.legibility != "good" {
                    Label(T("result.legibility"), systemImage: "eye.trianglebadge.exclamationmark")
                        .font(theme.font(.footnote)).foregroundStyle(.orange)
                }

                SectionHeader(T("result.tasks"), trailing: T("result.tasks.count", analysis.correctCount, analysis.tasks.count))
                ForEach(Array(analysis.tasks.enumerated()), id: \.offset) { _, task in
                    TaskCard(task: task, audience: audience)
                }

                if !analysis.strengths.isEmpty || !analysis.practiceFocus.isEmpty {
                    StrengthsCard(strengths: analysis.strengths, focus: analysis.practiceFocus)
                }

                if !analysis.practice.isEmpty {
                    Card {
                        HStack(spacing: 12) {
                            Image(systemName: "pencil.and.list.clipboard").font(.title2).foregroundStyle(theme.accentSecondary)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(T("result.practice.title", analysis.practice.count)).font(theme.font(.headline, weight: .semibold))
                                Text(T("result.practice.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                            }
                        }
                    }
                }

                if !analysis.note.isEmpty {
                    Label(analysis.note, systemImage: "info.circle")
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                if isDemo { DemoPill() }
                Text(T("result.disclaimer")).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) { saveBar }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(uiImage: image)
                .resizable().scaledToFill()
                .frame(width: 92, height: 122)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).strokeBorder(Color.secondary.opacity(0.25)))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                SubjectLabel(subject: analysis.subjectKind)
                Text(analysis.topic.isEmpty ? analysis.subjectKind.title : analysis.topic)
                    .font(theme.heading(.title2))
                    .fixedSize(horizontal: false, vertical: true)
                if !analysis.levelGuess.isEmpty {
                    Text(analysis.levelGuess).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
            }
        }
        .padding(.top, 4)
    }

    /// Für Erwachsene: Notenvorschlag groß, Punkte und Schlüssel daneben.
    private var adultSummary: some View {
        Card(padding: 20) {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .center, spacing: 20) {
                    GradeStamp(grade: grade, size: 112)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(T("result.grade.caption")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text(analysis.pointsAwarded.points)
                                .font(.system(size: 40, weight: .semibold, design: .serif)).monospacedDigit()
                            Text(T("result.of.points", analysis.pointsMax.points))
                                .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        }
                        ProgressView(value: analysis.percent, total: 100)
                            .tint(gradeColor(grade.quality))
                        Text(T("result.percent", analysis.percent.percentText, GradingScale.current.title))
                            .font(theme.font(.caption)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if !analysis.pointsPrinted {
                    Label(T("result.points.estimated"), systemImage: "info.circle")
                        .font(theme.font(.caption)).foregroundStyle(.secondary)
                }
                if !analysis.summaryAdult.isEmpty {
                    Text(analysis.summaryAdult).font(theme.font(.body)).fixedSize(horizontal: false, vertical: true)
                }
                if let main = analysis.mainErrorType {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: main.symbol).foregroundStyle(theme.accentSecondary)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("result.mainError", main.title)).font(theme.font(.subheadline, weight: .semibold))
                            Text(main.advice).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
        }
    }

    /// Fürs Kind: keine Note, sondern richtige Aufgaben als Sterne und ein ermutigender Satz.
    private var childSummary: some View {
        Card(padding: 20) {
            VStack(alignment: .leading, spacing: 14) {
                Text(T("result.child.count", analysis.correctCount, analysis.tasks.count))
                    .font(theme.heading(.title2))
                FlowLayout(spacing: 6) {
                    ForEach(Array(analysis.tasks.enumerated()), id: \.offset) { _, task in
                        Image(systemName: task.verdict == .correct ? "star.fill" : (task.verdict == .partly ? "star.leadinghalf.filled" : "star"))
                            .font(.title2)
                            .foregroundStyle(task.verdict == .unanswered || task.verdict == .wrong ? Color.secondary.opacity(0.4) : Color(hex: 0xE0A400))
                    }
                }
                .accessibilityHidden(true)
                if !analysis.summaryChild.isEmpty {
                    Text(analysis.summaryChild).font(theme.font(.title3)).fixedSize(horizontal: false, vertical: true)
                }
                Text(T("result.child.tap")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
        }
    }

    private var saveBar: some View {
        VStack(spacing: 10) {
            if Learner.active.count > 1 {
                HStack(spacing: 8) {
                    Text(T("learner.for")).font(theme.font(.footnote, weight: .semibold)).foregroundStyle(.secondary)
                    ForEach(Learner.active) { item in
                        Button {
                            Haptics.tick()
                            learner = item
                        } label: {
                            Image(systemName: item.symbol)
                                .font(.body)
                                .frame(width: 38, height: 38)
                                .foregroundStyle(learner == item ? theme.onAccent : theme.accentSecondary)
                                .background(Circle().fill(learner == item ? theme.accentSecondary : theme.accentSecondary.opacity(0.1)))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(item.title)
                        .accessibilityAddTraits(learner == item ? .isSelected : [])
                    }
                }
            }
            Button {
                saveAndFollowUp()
            } label: {
                Label(T("result.save"), systemImage: "arrow.right")
            }
            .buttonStyle(.primary)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.bar)
    }

    /// Speichert die Arbeit und öffnet die Nachbereitung.
    private func saveAndFollowUp() {
        Haptics.tap()
        if saved == nil {
            let item = Correction(analysis: analysis, photo: ImagePrep.thumbnailJPEG(image), learner: learner)
            context.insert(item)
            try? context.save()
            saved = item
            let all = (try? context.fetch(FetchDescriptor<Correction>())) ?? []
            Achievements.evaluate(corrections: all, badges: badges)
        }
        showFollowUp = true
    }
}

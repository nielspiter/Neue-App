import SwiftUI
import SwiftData
import PhotoCore

/// Eine gespeicherte Arbeit mit Nachbereitung: besprechen → Fehler verstehen → üben → nach einer Woche wiederholen.
struct CorrectionDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @AppStorage(GradingScale.storageKey) private var scaleRaw = ""
    @AppStorage(GradingScale.passMarkKey) private var passMark = 0.0
    @AppStorage(GradingScale.changeKey) private var scaleChange = 0
    @AppStorage(Learner.countKey) private var learnerCount = 1
    @Environment(\.dynamicTypeSize) private var typeSize
    @Bindable var correction: Correction

    @State private var audience: Audience = OnboardingStore.load()["role"] == "parent" ? .child : .adult
    @State private var confirmDelete = false
    @State private var celebrate = false
    @State private var showSheet = false
    /// „Frag nach“ aus der Mappe läuft (Rotstift-P3).
    @State private var asking = false
    @State private var askError: String?

    var body: some View {
        ZStack {
            if let analysis = correction.analysis {
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 18) {
                            header(analysis)
                            if !correction.lastQuestion.isEmpty && !analysis.answer.isEmpty {
                                AnswerCard(question: correction.lastQuestion, answer: analysis.answer)
                            }
                            SectionHeader(T("follow.title"))
                            RoadmapView(steps: steps(analysis, proxy: proxy))
                            if let review = analysis.shownTextReview { TextReviewCard(review: review) }
                            if !analysis.practice.isEmpty { practice(analysis).id("practice") }
                            tasks(analysis).id("tasks")
                            if !analysis.strengths.isEmpty || !analysis.practiceFocus.isEmpty {
                                StrengthsCard(strengths: analysis.strengths, focus: analysis.practiceFocus)
                            }
                            // Frag nach wie im Ergebnis, mit den hier gespeicherten geschwärzten Seiten (ältere Arbeiten haben nur die Vorschau).
                            if FolderAsk.enabled && !correction.pages.isEmpty {
                                AskCard(asksLeft: correction.asksLeft, suggestions: askSuggestions(analysis), onAsk: ask,
                                        intro: T("folder.ask.intro"), busy: asking)
                                if let askError {
                                    Label(askError, systemImage: "exclamationmark.triangle")
                                        .font(.system(.footnote)).foregroundStyle(Color.subtleText)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                            Text(T("result.disclaimer")).font(.system(.caption)).foregroundStyle(Color.subtleText)
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)
                    }
                    // Platz unter dem letzten Inhalt (Rotstift-D3): Nichts Schwebendes verdeckt die Schritte der Nachbereitung.
                    .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: 72) }
                }
            } else {
                EmptyStateView(systemImage: "questionmark.circle", title: T("detail.broken.title"), message: T("detail.broken.body"))
            }
            if celebrate { ConfettiView().allowsHitTesting(false) }
        }
        .screenBackground()
        // Der schwebende Foto-Knopf der Menüleiste lag über „Fehler verstehen“ (Bild 5e); hier gibt es oben schon genug Wege.
        .hidesShellScanButton()
        .navigationTitle(correction.subject.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color(uiColor: .systemBackground), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .sheet(isPresented: $showSheet) {
            SourceCompareSheet(images: correction.sheetPages.compactMap { UIImage(data: $0) },
                               lines: sourceLines,
                               text: correction.analysis?.shownTextReview?.originalText ?? "",
                               hint: correction.hasStoredPages ? T("source.hint") : T("source.hint.preview"))
        }
        .toolbar {
            if let analysis = correction.analysis {
                ToolbarItem(placement: .topBarTrailing) {
                    SheetShareButton(analysis: analysis, date: correction.createdAt)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    // Falsches Lernprofil beim Speichern? Hier umhängen statt löschen und neu fotografieren.
                    if learnerCount > 1 {
                        Picker(T("learner.filter"), selection: learnerBinding) {
                            ForEach(Learner.active) { Label($0.title, systemImage: $0.symbol).tag($0) }
                        }
                        Divider()
                    }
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
                FollowUp.delete([correction], in: context)
                dismiss()
            }
        }
    }


    /// Lernprofil dieser Arbeit; ein Wechsel wird gleich gespeichert, Lernziele des alten Profils verschwinden mit.
    private var learnerBinding: Binding<Learner> {
        Binding(get: { correction.learner }, set: { new in
            guard new != correction.learner else { return }
            correction.learnerRaw = new.rawValue
            try? context.save()
            FollowUp.pruneGoals(in: context)
        })
    }

    private func header(_ analysis: CorrectionAnalysis) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
            let layout = typeSize >= .accessibility1
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) : AnyLayout(HStackLayout(spacing: 16))
            layout {
                VStack(alignment: .leading, spacing: 6) {
                    SubjectLabel(subject: correction.subject)
                    Text((correction.topic.isEmpty ? correction.subject.title : correction.topic).keepingSlashTogether)
                        .font(theme.heading(.title3))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(correction.metaLine)
                        .font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                    if Learner.active.count > 1 {
                        Label(correction.learner.title, systemImage: correction.learner.symbol)
                            .font(.system(.caption, weight: .semibold)).foregroundStyle(theme.accentSecondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if let grade = correction.grade {
                    GradeStamp(grade: grade, size: 84)
                }
            }
            // Lesungen später am Blatt prüfen: alle gespeicherten Seiten groß (Rotstift-P4).
            if !correction.sheetPages.isEmpty {
                Divider()
                Button { showSheet = true } label: {
                    Label(T("source.open"), systemImage: "doc.text.magnifyingglass")
                        .font(.system(.subheadline, weight: .semibold))
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                }
                .foregroundStyle(Color.primary)
            }
            // Warum (noch) keine Note: in derselben Karte direkt unter „Blatt ansehen“ statt einer eigenen Karte
            // mit großer Lücke davor (Rotstift-D10).
            if let hold = analysis.gradeHold {
                Divider()
                GradeHoldCard(hold: hold) {
                    var changed = analysis
                    changed.pointsConfirmed = true
                    correction.update(changed)
                    try? context.save()
                }
            }
            }
        }
    }

    /// Abschrift unter dem Blatt: Nummer, Aufgabe, gelesene Antwort (bei freiem Text nur der Text).
    private var sourceLines: [(String, String, String)] {
        guard let analysis = correction.analysis, !analysis.isOpenWork else { return [] }
        return analysis.tasks.map { ($0.number, $0.question, $0.studentAnswer) }
    }

    /// Vorschläge wie im Ergebnis.
    private func askSuggestions(_ analysis: CorrectionAnalysis) -> [String] {
        var list: [String] = []
        if let wrong = analysis.mistakes.first { list.append(T("ask.suggest.why", wrong.number).replacingOccurrences(of: "  ", with: " ")) }
        if let first = analysis.shownTextReview?.corrections.first { list.append(T("ask.suggest.rule", first.original)) }
        list.append(T("ask.suggest.simpler"))
        list.append(T("ask.suggest.similar"))
        return Array(list.prefix(3))
    }

    /// Rückfrage aus der Mappe: dieselben Felder wie im Ergebnis (geschwärzte Seiten, Rolle, Stufe, Frage).
    /// Die Antwort kommt dazu, Entscheidungen und Punkte bleiben (Rotstift-P3).
    private func ask(_ question: String) {
        let trimmed = question.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !asking, correction.asksLeft > 0, !trimmed.isEmpty else { return }
        let pages = correction.pages
        guard !pages.isEmpty else { return }
        let sent = FolderAsk.context(question: trimmed, answers: OnboardingStore.load())
        let client = core.analysis
        asking = true
        askError = nil
        Task { @MainActor in
            defer { asking = false }
            do {
                let reply = try await client.analyze(CorrectionAnalysis.self, imagesJPEG: pages, context: sent)
                guard let current = correction.analysis else { return }
                correction.update(current.merging(reply: reply))
                correction.lastQuestion = sent["user_question"] ?? trimmed
                correction.asksUsed += 1
                try? context.save()
                Haptics.success()
            } catch is CancellationError {
                return
            } catch {
                askError = error.localizedDescription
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
                detail: analysis.mistakes.isEmpty ? T("follow.understand.none")
                    : analysis.mistakes.count == 1 ? T("follow.understand.d.one") : T("follow.understand.d", analysis.mistakes.count),
                state: state(.understand),
                actionTitle: T("follow.understand.action"),
                action: {
                    withAnimation { proxy.scrollTo("tasks", anchor: .top) }
                    mark { correction.understoodAt = .now }
                }
            ),
            RoadmapStep(
                id: "practice", title: T("follow.practice"),
                detail: correction.practiceCount == 0 ? T("follow.practice.none")
                    : T("follow.practice.d", correction.practiceDone.count, correction.practiceCount),
                state: state(.practice),
                actionTitle: T("follow.practice.action"),
                action: { withAnimation { proxy.scrollTo("practice", anchor: .top) } }
            ),
            RoadmapStep(
                id: "repeat", title: T("follow.repeat"),
                detail: correction.practiceCount == 0 ? T("follow.practice.none")
                    : repeatDue ? T("follow.repeat.d") : T("follow.repeat.later", repeatDate.shortDay),
                state: state(.repeatLater),
                actionTitle: repeatDue ? T("follow.repeat.action") : nil,
                action: repeatAction
            )
        ]
    }

    private func practice(_ analysis: CorrectionAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("detail.practice"), trailing: "\(correction.practiceDone.count)/\(analysis.practice.count)")
            Text(T("detail.practice.body")).font(.system(.subheadline)).foregroundStyle(Color.subtleText)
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
            SectionHeader(T("result.tasks"), trailing: analysis.isOpenWork ? nil : T("result.tasks.count", analysis.correctCount, analysis.gradedCount))
            Picker(T("audience.label"), selection: $audience.animation()) {
                ForEach(Audience.allCases, id: \.self) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            if audience == .adult && !analysis.isOpenWork {
                Text(T("result.tasks.edit")).font(.system(.footnote)).foregroundStyle(Color.subtleText)
            }
            ForEach(analysis.tasks.indices, id: \.self) { index in
                TaskCard(task: taskBinding(analysis, index), audience: audience, maxEditable: !analysis.pointsPrinted,
                         markVariant: index % 3, showsPoints: !analysis.isOpenWork)
            }
        }
    }

    /// Punkte einer Aufgabe ändern und gleich speichern.
    private func taskBinding(_ analysis: CorrectionAnalysis, _ index: Int) -> Binding<TaskResult> {
        Binding(
            get: { correction.analysis?.tasks[safe: index] ?? analysis.tasks[index] },
            set: { newValue in
                guard var changed = correction.analysis, changed.tasks.indices.contains(index) else { return }
                changed.tasks[index] = newValue
                correction.update(changed)
                try? context.save()
            }
        )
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

extension Array {
    subscript(safe index: Int) -> Element? { indices.contains(index) ? self[index] : nil }
}

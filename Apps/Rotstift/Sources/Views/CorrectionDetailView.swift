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
    @State private var showSheet = false
    /// „Frag nach“ aus der Mappe läuft (Rotstift-P3).
    @State private var asking = false
    @State private var askError: String?
    @State private var showRight = false

    var body: some View {
        Group {
            if let analysis = correction.analysis {
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 0) {
                            paper(analysis)
                            VStack(alignment: .leading, spacing: 24) {
                                header(analysis)
                                if !correction.lastQuestion.isEmpty && !analysis.answer.isEmpty {
                                    AnswerCard(question: correction.lastQuestion, answer: analysis.answer)
                                }
                                followUp(analysis, proxy: proxy)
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
                                        Text(askError)
                                            .font(.system(.footnote)).foregroundStyle(Color.subtleText)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                }
                                VStack(alignment: .leading, spacing: 0) {
                                    Rectangle().fill(Color.hairline).frame(height: 1)
                                    SheetShareButton(analysis: analysis, date: correction.createdAt)
                                        .labelStyle(.titleOnly)
                                        .buttonStyle(.plain)
                                        .font(.system(.body, weight: .semibold))
                                        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                                    Rectangle().fill(Color.hairline).frame(height: 1)
                                }
                                Text(T("result.disclaimer")).font(.system(.footnote)).foregroundStyle(Color.subtleText)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 18)
                        }
                        .padding(.bottom, 24)
                    }
                    // Platz unter dem letzten Inhalt (Rotstift-D3): Nichts Schwebendes verdeckt die Schritte der Nachbereitung.
                    .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: 72) }
                }
            } else {
                broken
            }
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
                    // Beschriftet statt nur drei Punkte.
                    Text(T("detail.more")).font(.system(.body, weight: .semibold)).foregroundStyle(Color.primary)
                }
            }
        }
        // Mittig auf deckendem Grund und mit dem Namen der Arbeit: klar, was gelöscht wird.
        .alert(T("detail.delete.named", title), isPresented: $confirmDelete) {
            Button(T("detail.delete"), role: .destructive) {
                FollowUp.delete([correction], in: context)
                dismiss()
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("detail.delete.body"))
        }
    }

    private var title: String { correction.topic.isEmpty ? correction.subject.title : correction.topic }

    private var broken: some View {
        VStack(alignment: .leading, spacing: 12) {
            LinedPaper().padding(.horizontal, -20)
            Text(T("detail.broken.title")).font(.system(.title2, weight: .semibold)).padding(.top, 8)
            Text(T("detail.broken.body")).font(theme.font(.body)).foregroundStyle(Color.subtleText)
            Spacer()
        }
        .padding(.horizontal, 20)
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

    /// Das eigene Blatt über die volle Breite; ältere Arbeiten ohne Foto zeigen ein leeres Heftblatt.
    @ViewBuilder private func paper(_ analysis: CorrectionAnalysis) -> some View {
        let source = self.source(analysis)
        if source.images.isEmpty {
            LinedPaper(ratio: 0.3, lines: 4)
        } else {
            SheetPhotoStrip(images: source.images, marks: source.marks, gentle: audience == .child, animated: false,
                            onMarkTap: { _ in showSheet = true }) { showSheet = true }
        }
    }

    private func source(_ analysis: CorrectionAnalysis) -> SheetSource {
        let images = SheetImages.all(of: correction)
        return SheetSource(images: images, marks: PhotoMark.from(analysis.tasks, pageCount: images.count))
    }

    private func header(_ analysis: CorrectionAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            let layout = typeSize >= .accessibility1
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) : AnyLayout(HStackLayout(alignment: .top, spacing: 16))
            layout {
                VStack(alignment: .leading, spacing: 6) {
                    Text(title.keepingSlashTogether)
                        .font(.system(.title2, weight: .semibold))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(correction.metaLine)
                        .font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                        .fixedSize(horizontal: false, vertical: true)
                    if Learner.active.count > 1 {
                        Label(correction.learner.title, systemImage: correction.learner.symbol)
                            .font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if let grade = correction.grade {
                    GradeStamp(grade: grade, size: 76)
                }
            }
            // Warum (noch) keine Note; die offene Stelle selbst steht unten bei den Aufgaben.
            if let hold = analysis.gradeHold {
                GradeHoldCard(hold: hold) {
                    var changed = analysis
                    changed.pointsConfirmed = true
                    correction.update(changed)
                    try? context.save()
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

    /// Nachbereitung am Rand: erledigte Schritte mit Haken, der nächste mit Knopf, spätere still.
    /// Ist alles geschafft, steht statt der Liste ein großer Haken und ein Satz.
    @ViewBuilder
    private func followUp(_ analysis: CorrectionAnalysis, proxy: ScrollViewProxy) -> some View {
        if FollowUp.isComplete(correction) {
            VStack(alignment: .leading, spacing: 12) {
                MarkGlyph(kind: .check, size: 72, lineWidth: 5).accessibilityHidden(true)
                Text(T("follow.complete")).font(.system(.title, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("follow.complete.body")).font(.note())
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 8)
            .transition(.opacity)
            .accessibilityElement(children: .combine)
        } else {
            VStack(alignment: .leading, spacing: 4) {
                SectionHeader(T("follow.title"))
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(FollowUpStep.allCases, id: \.self) { step in
                        stepRow(step, analysis: analysis, proxy: proxy)
                    }
                }
            }
        }
    }

    private func stepRow(_ step: FollowUpStep, analysis: CorrectionAnalysis, proxy: ScrollViewProxy) -> some View {
        let done = FollowUp.isDone(step, correction)
        let current = !done && step == FollowUp.nextStep(correction)
        return MarginRow(divider: step != .repeatLater) {
            Group {
                if done {
                    MarkGlyph(kind: .check, variant: step.rawValue % 3, size: 20)
                } else {
                    Text("\(step.rawValue + 1)").font(.system(.body, weight: current ? .semibold : .regular)).monospacedDigit()
                        .foregroundStyle(current ? Color.primary : Color.subtleText)
                }
            }
            .accessibilityHidden(true)
        } content: {
            VStack(alignment: .leading, spacing: 6) {
                Text(stepTitle(step)).font(.system(.body, weight: done ? .regular : .semibold))
                    .foregroundStyle(done ? Color.subtleText : Color.primary)
                    .fixedSize(horizontal: false, vertical: true)
                if !done {
                    Text(stepDetail(step, analysis)).font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if current, let label = stepButton(step) {
                    Button(label) { act(step, proxy: proxy) }
                        .font(.system(.subheadline, weight: .semibold))
                        .buttonStyle(DecisionChipStyle())
                        .padding(.top, 4)
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityValue(done ? T("a11y.done") : "")
    }

    private var repeatDue: Bool { Date.now >= FollowUp.repeatDate(for: correction) }

    private func stepTitle(_ step: FollowUpStep) -> String {
        switch step {
        case .discuss: return T("follow.discuss")
        case .understand: return T("follow.understand")
        case .practice: return T("follow.practice")
        case .repeatLater: return T("follow.repeat")
        }
    }

    private func stepDetail(_ step: FollowUpStep, _ analysis: CorrectionAnalysis) -> String {
        switch step {
        case .discuss:
            return T("follow.discuss.d")
        case .understand:
            if analysis.mistakes.isEmpty { return T("follow.understand.none") }
            return analysis.mistakes.count == 1 ? T("follow.understand.d.one") : T("follow.understand.d", analysis.mistakes.count)
        case .practice:
            return correction.practiceCount == 0 ? T("follow.practice.none")
                : T("follow.practice.d", correction.practiceDone.count, correction.practiceCount)
        case .repeatLater:
            if correction.practiceCount == 0 { return T("follow.practice.none") }
            return repeatDue ? T("follow.repeat.d") : T("follow.repeat.later", FollowUp.repeatDate(for: correction).shortDay)
        }
    }

    /// Beschriftung des Knopfs am nächsten Schritt; Wiederholen erst, wenn die Woche um ist.
    private func stepButton(_ step: FollowUpStep) -> String? {
        switch step {
        case .discuss: return T("follow.discuss.action")
        case .understand: return T("follow.understand.action")
        case .practice: return T("follow.practice.action")
        case .repeatLater: return repeatDue ? T("follow.repeat.action") : nil
        }
    }

    private func act(_ step: FollowUpStep, proxy: ScrollViewProxy) {
        switch step {
        case .discuss:
            mark { correction.discussedAt = .now }
        case .understand:
            withAnimation { proxy.scrollTo("tasks", anchor: .top) }
            mark { correction.understoodAt = .now }
        case .practice:
            withAnimation { proxy.scrollTo("practice", anchor: .top) }
        case .repeatLater:
            mark { correction.repeatedAt = .now }
        }
    }

    private func practice(_ analysis: CorrectionAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(T("detail.practice"), trailing: "\(correction.practiceDone.count)/\(analysis.practice.count)")
            Text(T("detail.practice.body")).font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 6)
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
        let order = mistakesFirst(analysis.tasks)
        let right = order.filter { RightTasks.isRight(analysis.tasks[$0]) }
        let rest = order.filter { !RightTasks.isRight(analysis.tasks[$0]) }
        let sheet = source(analysis)
        return VStack(alignment: .leading, spacing: 12) {
            SectionHeader(T("result.tasks"))
            Picker(T("audience.label"), selection: $audience.animation()) {
                ForEach(Audience.allCases, id: \.self) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(rest, id: \.self) { index in
                    taskRow(analysis, index, sheet: sheet, divider: index != rest.last || !right.isEmpty)
                }
                if !right.isEmpty {
                    MarginRow(divider: showRight) {
                        MarkGlyph(kind: .check, size: 22).accessibilityHidden(true)
                    } content: {
                        Button {
                            withAnimation(.easeOut(duration: 0.22)) { showRight.toggle() }
                        } label: {
                            HStack(alignment: .firstTextBaseline, spacing: 10) {
                                Text(RightTasks.line(analysis.tasks))
                                    .font(.system(.body, weight: .semibold))
                                    .multilineTextAlignment(.leading)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                Image(systemName: "chevron.down")
                                    .font(.footnote.weight(.semibold)).foregroundStyle(Color.subtleText)
                                    .rotationEffect(.degrees(showRight ? 180 : 0))
                                    .accessibilityHidden(true)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint(showRight ? T("a11y.collapse") : T("a11y.expand"))
                    }
                    if showRight {
                        ForEach(right, id: \.self) { index in
                            taskRow(analysis, index, sheet: sheet, divider: index != right.last)
                        }
                    }
                }
            }
            if audience == .adult && !analysis.isOpenWork {
                Text(T("result.tasks.edit")).font(.system(.footnote)).foregroundStyle(Color.subtleText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func taskRow(_ analysis: CorrectionAnalysis, _ index: Int, sheet: SheetSource, divider: Bool) -> some View {
        TaskCard(task: taskBinding(analysis, index), audience: audience, maxEditable: !analysis.pointsPrinted,
                 markVariant: index % 3, showsPoints: !analysis.isOpenWork, source: sheet, index: index, divider: divider)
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

    /// Änderung speichern, Abzeichen prüfen; ist alles nachbereitet, erscheint der große Haken (`followUp`).
    private func mark(_ change: () -> Void) {
        let wasComplete = FollowUp.isComplete(correction)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { change() }
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<Correction>())) ?? []
        Achievements.evaluate(corrections: all, badges: badges)
        if !wasComplete && FollowUp.isComplete(correction) {
            Haptics.success()
        }
    }
}

extension Array {
    subscript(safe index: Int) -> Element? { indices.contains(index) ? self[index] : nil }
}

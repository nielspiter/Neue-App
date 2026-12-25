import SwiftUI
import SwiftData
import PhotoCore

/// Eine gespeicherte Arbeit mit Nachbereitung: besprechen → Fehler verstehen → üben → nach einer Woche wiederholen.
struct CorrectionDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(GradingScale.storageKey) private var scaleRaw = ""
    @AppStorage(GradingScale.passMarkKey) private var passMark = 0.0
    @AppStorage(GradingScale.changeKey) private var scaleChange = 0
    @AppStorage(Learner.countKey) private var learnerCount = 1
    @Query(sort: \Correction.createdAt, order: .reverse) private var all: [Correction]
    @Bindable var correction: Correction

    @State private var confirmDelete = false
    @State private var showSheet = false
    /// Denkfragen zu den Fehlern dieser Arbeit.
    @State private var showThink = false
    /// „Frag nach“ aus der Mappe läuft (Rotstift-P3).
    @State private var asking = false
    @State private var askError: String?
    /// Aufgaben mit Lösungen und Punkten, nur für Eltern: erst auf Tippen.
    @State private var showTasks = false
    /// Übungen, bevor sie an der Reihe sind: zugeklappt, damit oben nur EIN nächster Schritt steht.
    @State private var showPractice = false
    /// Punkte, Lösungen, Foto und Abschrift einer fertigen Arbeit: erst auf Tippen.
    @State private var showParents = false
    /// Aus nur in dem Moment, in dem gerade alles geschafft wurde: Dann kommt die Fläche mit einer kleinen Bewegung dazu.
    @State private var panelVisible = true
    /// Steigt, wenn die Arbeit gerade fertig geworden ist: nach oben zum Blatt rollen.
    @State private var finishedTick = 0
    /// Fertig geworden, während noch die Denkfragen darüber liegen: den Abschluss erst danach zeigen.
    @State private var celebrationWaits = false

    var body: some View {
        Group {
            if let analysis = correction.analysis {
                ScrollViewReader { proxy in
                    MarginPage { content(analysis, proxy: proxy) }
                        .onChange(of: finishedTick) { _, _ in
                            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.35)) { proxy.scrollTo("sheet", anchor: .top) }
                        }
                }
            } else {
                broken
            }
        }
        .childPage(correction.subject.title)
        .sheet(isPresented: $showSheet) {
            SourceCompareSheet(images: correction.sheetPages.compactMap { UIImage(data: $0) },
                               lines: sourceLines,
                               text: correction.analysis?.shownTextReview?.originalText ?? "",
                               hint: correction.hasStoredPages ? T("source.hint") : T("source.hint.preview"))
        }
        .fullScreenCover(isPresented: $showThink, onDismiss: {
            guard celebrationWaits else { return }
            celebrationWaits = false
            celebrate()
        }) {
            if let analysis = correction.analysis {
                ThinkFlow(analysis: analysis, source: source(analysis)) {
                    if correction.understoodAt == nil { mark { correction.understoodAt = .now } }
                }
            }
        }
        .toolbar { ToolbarItem(placement: .topBarTrailing) { moreMenu } }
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

    private var title: String { correction.displayTitle }

    /// Beschriftet statt nur drei Punkte.
    private var moreMenu: some View {
        Menu {
            // Falsches Lernprofil beim Speichern? Hier umhängen statt löschen und neu fotografieren.
            if learnerCount > 1 {
                Picker(T("learner.filter"), selection: learnerBinding) {
                    ForEach(Learner.active) { Label($0.title, systemImage: $0.symbol).tag($0) }
                }
                Divider()
            }
            if correction.understoodAt == nil && correction.analysis != nil {
                Button(T("follow.understand.manual")) { mark { correction.understoodAt = .now } }
            }
            if FollowUp.isComplete(correction) && correction.practiceCount > 0 {
                // Doch noch einmal üben: Haken weg, die Übungen stehen wieder offen da.
                Button(T("detail.practice.reopen")) {
                    mark {
                        correction.practiceDone = []
                        correction.repeatedAt = nil
                    }
                }
            }
            Button(role: .destructive) { confirmDelete = true } label: {
                Label(T("detail.delete"), systemImage: "trash")
            }
        } label: {
            Text(T("detail.more")).font(.system(size: 16, weight: .semibold)).foregroundStyle(Color.ink)
        }
    }

    private var broken: some View {
        MarginPage {
            MarginRow {
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("detail.broken.title")).sized(27, .semibold).wraps()
                    Text(T("detail.broken.body")).sized(17).foregroundStyle(Color.subtleText).wraps()
                }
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

    // MARK: Inhalt

    @ViewBuilder private func content(_ analysis: CorrectionAnalysis, proxy: ScrollViewProxy) -> some View {
        let source = self.source(analysis)
        let done = FollowUp.isComplete(correction)
        let solved = Solved.shown(analysis, understood: done || correction.understoodAt != nil)
        let lines = done ? SolvedLines.marks(source, solved: solved) : nil
        Group {
            if let lines {
                SolvedLines(source: source, marks: lines) { showSheet = true }
            } else {
                SheetPhotoStrip(source: source, signSize: done ? 28 : 22, air: solved.isEmpty && !done ? 0.17 : 0.035, solved: solved,
                                review: analysis.shownTextReview,
                                onMarkTap: { jump($0, analysis: analysis) }) { showSheet = true }
                    .padding(.top, Raster.sheetTop)
            }
        }
        .id("sheet")
        if done { finished(analysis, sums: lines == nil ? [] : sums(analysis)) } else { score(analysis) }
        if let open = analysis.tasksToCheck.first {
            OpenCheckCard(task: taskBinding(analysis, open), images: source.images, remaining: analysis.openCount,
                          onChange: {}, source: source, index: open)
        }
        if !correction.lastQuestion.isEmpty && !analysis.answer.isEmpty {
            AnswerCard(question: correction.lastQuestion, answer: analysis.answer)
        }
        if !done { steps(analysis, proxy: proxy) }
        if let review = analysis.shownTextReview, !done { TextReviewCard(review: review).id("text") }
        if done {
            parentsRow
            if showParents { more(analysis, source: source, done: true) }
            disclaimer
        } else {
            more(analysis, source: source, done: false)
            disclaimer
        }
    }

    /// Alles, was Eltern oder Lehrkräfte nachschlagen.
    @ViewBuilder private func more(_ analysis: CorrectionAnalysis, source: SheetSource, done: Bool) -> some View {
        if done { MarginRow(vertical: 6) { thenLine(analysis) } }
        if let review = analysis.shownTextReview, done { TextReviewCard(review: review).id("text") }
        if !analysis.isOpenWork { tasks(analysis, source: source, open: done).id("tasks") }
        if !analysis.strengths.isEmpty || !analysis.practiceFocus.isEmpty {
            StrengthsCard(strengths: analysis.strengths, focus: analysis.practiceFocus)
        }
        ask(analysis)
        goalRow
        closing(analysis)
    }

    private var parentsRow: some View {
        MarginRow(vertical: 14) {
            Button {
                withAnimation(.easeOut(duration: 0.22)) { showParents.toggle() }
            } label: {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(T("parents.title")).sized(17, .semibold).foregroundStyle(Color.ink).wraps()
                        Text(T("parents.detail")).sized(15).foregroundStyle(Color.subtleText).wraps()
                    }
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    RowChevron(name: "chevron.down", flipped: showParents)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(showParents ? T("a11y.collapse") : T("a11y.expand"))
        }
        .padding(.top, 8)
    }

    /// Die geklärten Aufgaben als Rechnung mit richtigem Ergebnis; die Heftzeilen darüber zeigen die alte Antwort.
    private func sums(_ analysis: CorrectionAnalysis) -> [SolvedSum] {
        guard !analysis.isOpenWork else { return [] }
        return ThinkFlow.order(analysis.tasks).map { SolvedSum(task: analysis.tasks[$0], index: $0) }
    }

    private func source(_ analysis: CorrectionAnalysis) -> SheetSource {
        let images = SheetImages.all(of: correction)
        return SheetSource(images: images, marks: PhotoMark.from(analysis.tasks, pageCount: images.count))
    }

    private func jump(_ index: Int, analysis: CorrectionAnalysis) {
        guard let task = analysis.tasks[safe: index] else { return }
        // Zu einem Fehler führt immer zuerst die Denkfrage; die Lösung steht unten bei den Eltern.
        if !task.needsCheck && task.verdict != .correct && !analysis.isOpenWork {
            showThink = true
        } else {
            showSheet = true
        }
    }

    private func score(_ analysis: CorrectionAnalysis) -> some View {
        MarginRow(vertical: 14) {
            VStack(alignment: .leading, spacing: 12) {
                ScoreHead(analysis: analysis, date: correction.createdAt)
                learnerLine
                if let note = analysis.excludedNote { Text(note).sized(15).foregroundStyle(Color.subtleText).wraps() }
                // Warum es keine Note gibt. Offene Lesungen stehen gleich darunter, geschätzte Punkte in ihrer eigenen Zeile.
                if let hold = analysis.gradeHold, !hold.isReadingCheck, hold != .estimatedPoints { GradeHoldCard(hold: hold) }
            }
        }
    }

    @ViewBuilder private var learnerLine: some View {
        if Learner.active.count > 1 {
            Label(correction.learner.title, systemImage: correction.learner.symbol)
                .sized(15).foregroundStyle(Color.subtleText)
        }
    }

    private func finished(_ analysis: CorrectionAnalysis, sums: [SolvedSum]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SuccessPanel(title: T("follow.complete"), sums: sums, visible: panelVisible)
                .padding(.top, 16)
                .padding(.bottom, 20)
            if Learner.active.count > 1 { MarginRow(vertical: 4) { learnerLine } }
            if !analysis.practice.isEmpty {
                MarginRow(vertical: 6) { BlockTitle(T("detail.practice.yours")) }
                ForEach(Array(analysis.practice.enumerated()), id: \.offset) { _, item in
                    MarginRow(.right, vertical: 12) { doneLine(item) }.accessibilityElement(children: .combine)
                }
            }
        }
    }

    /// Nach dem Üben zählt der Erfolg: Die alte Note steht nur noch klein da („Damals: 3+“) und führt zum Notenschlüssel.
    @ViewBuilder private func thenLine(_ analysis: CorrectionAnalysis) -> some View {
        let grade = analysis.gradeHold == nil
            ? GradingScale.current.grade(percent: analysis.percent, passMark: GradingScale.currentPassMark) : nil
        let count = ScoreHead.count(analysis)
        let value = grade?.short ?? count.number + " " + count.word
        let points: String? = grade == nil ? nil : pointsText(analysis.pointsAwarded, analysis.pointsMax)
        let parts: [String?] = [T("detail.then", value), points, correction.createdAt.longDay]
        let line = DotLine(parts: parts.compactMap { $0 })
            .sized(15).foregroundStyle(Color.subtleText)
        if let grade, grade.scale != .percent {
            NavigationLink {
                GradingKeyView(scale: GradingScale.current, passMark: GradingScale.currentPassMark)
            } label: { line.frame(minHeight: 44, alignment: .leading).contentShape(Rectangle()) }
            .buttonStyle(.plain)
            .accessibilityHint(T("result.key.link"))
        } else {
            line
        }
    }

    /// „436 + 278 = 714“, die Lösung kräftig.
    private func doneLine(_ item: PracticeItem) -> some View {
        var answer = AttributedString(item.answer)
        answer.inlinePresentationIntent = .stronglyEmphasized
        return Text(AttributedString(PracticeSheet.normalized(item.question) + " ") + answer).sized(20).wraps()
    }

    /// Was in mehreren Arbeiten wiederkommt und zu dieser gehört: gezielt üben.
    @ViewBuilder private var goalRow: some View {
        if let goal = Insights.goals(all).first(where: { $0.learner == correction.learner && $0.subject == correction.subject }) {
            MarginRow(.practise, vertical: 12, signOffset: 4) {
                NavigationLink {
                    MistakeCollectionView(corrections: all.filter { $0.learner == goal.learner }, initialSubject: goal.subject)
                } label: {
                    MarginLinkLabel(title: T("home.todo.goal", goal.text),
                                    detail: goal.works == 1 ? T("goal.works.one") : T("goal.works", goal.works))
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// Abschrift unter dem Blatt: Nummer, Aufgabe, gelesene Antwort (bei freiem Text nur der Text).
    private var sourceLines: [(String, String, String)] {
        guard let analysis = correction.analysis, !analysis.isOpenWork else { return [] }
        return analysis.tasks.map { ($0.number, $0.question, $0.studentAnswer) }
    }

    // MARK: Frag nach

    /// Wie im Ergebnis, mit den hier gespeicherten geschwärzten Seiten (ältere Arbeiten haben nur die Vorschau).
    @ViewBuilder private func ask(_ analysis: CorrectionAnalysis) -> some View {
        if FolderAsk.enabled && !correction.pages.isEmpty {
            AskCard(asksLeft: correction.asksLeft, suggestions: AskIdeas.list(for: analysis), onAsk: send,
                    intro: T("folder.ask.intro"), busy: asking)
            if let askError {
                MarginRow(vertical: 4) { Text(askError).sized(13).foregroundStyle(Color.subtleText).wraps() }
            }
        }
    }

    /// Rückfrage aus der Mappe: dieselben Felder wie im Ergebnis (geschwärzte Seiten, Rolle, Stufe, Frage).
    /// Die Antwort kommt dazu, Entscheidungen und Punkte bleiben (Rotstift-P3).
    private func send(_ question: String) {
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

    /// In der Reihenfolge 1 bis 4: klein mit Haken, was erledigt ist, dann der nächste Schritt groß mit dem einzigen schwarzen
    /// Knopf der Seite, darunter klein, was noch kommt.
    @ViewBuilder private func steps(_ analysis: CorrectionAnalysis, proxy: ScrollViewProxy) -> some View {
        let next = FollowUp.nextStep(correction)
        ForEach(FollowUp.doneSteps(correction), id: \.self) { step in quietStep(step, analysis: analysis) }
        if let next { currentStep(next, analysis: analysis, proxy: proxy) }
        if (next == .practice || next == .repeatLater) && !analysis.practice.isEmpty { practice(analysis) }
        VStack(alignment: .leading, spacing: 0) {
            ForEach(FollowUp.laterSteps(correction), id: \.self) { step in quietStep(step, analysis: analysis) }
        }
        .padding(.vertical, 4)
    }

    private func currentStep(_ step: FollowUpStep, analysis: CorrectionAnalysis, proxy: ScrollViewProxy) -> some View {
        MarginRow(.label("\(step.rawValue + 1)", current: true), vertical: 10) {
            VStack(alignment: .leading, spacing: 4) {
                BlockTitle(stepTitle(step))
                Text(stepDetail(step, analysis)).sized(15).foregroundStyle(Color.subtleText).wraps()
                if let label = stepButton(step) {
                    Button(label) { act(step, analysis: analysis, proxy: proxy) }
                        .buttonStyle(InkButtonStyle())
                        .padding(.top, 12)
                }
            }
        }
        .accessibilityElement(children: .contain)
    }

    /// Erledigt oder später: eine kleine Zeile. Die Übungen lassen sich dort schon vorher aufklappen.
    @ViewBuilder private func quietStep(_ step: FollowUpStep, analysis: CorrectionAnalysis) -> some View {
        let done = FollowUp.isDone(step, correction)
        let name = Text(stepTitle(step)).sized(15).foregroundStyle(Color.subtleText).wraps()
        let sign: MarginSign = done ? .stepDone : .label("\(step.rawValue + 1)", current: false)
        if step == .practice && !done && !analysis.practice.isEmpty {
            MarginRow(sign, vertical: 0, signOffset: 12, quiet: true) {
                Button {
                    withAnimation(.easeOut(duration: 0.22)) { showPractice.toggle() }
                } label: {
                    HStack(spacing: 10) {
                        name.frame(maxWidth: .infinity, alignment: .leading)
                        RowChevron(name: "chevron.down", flipped: showPractice)
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(showPractice ? T("a11y.collapse") : T("a11y.expand"))
            }
            if showPractice { practiceCards(analysis) }
        } else {
            MarginRow(sign, vertical: 8, quiet: true) { name }
                .accessibilityElement(children: .combine)
        }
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

    /// „Aufgaben a und e, Schritt für Schritt“; ohne lesbare Nummern die Anzahl.
    static func understandDetail(_ analysis: CorrectionAnalysis) -> String {
        if analysis.isOpenWork {
            let count = analysis.shownTextReview?.corrections.count ?? 0
            return count == 1 ? T("text.count.one") : T("text.count", count)
        }
        if analysis.mistakes.isEmpty { return T("follow.understand.none") }
        let numbers = analysis.mistakes.map { $0.number.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        if numbers.count == 1 && analysis.mistakes.count == 1 { return T("follow.understand.task", numbers[0]) }
        if numbers.count == analysis.mistakes.count && numbers.count <= 6 {
            return T("follow.understand.tasks", RightTasks.list(numbers))
        }
        return analysis.mistakes.count == 1 ? T("follow.understand.d.one") : T("follow.understand.d", analysis.mistakes.count)
    }

    private func stepDetail(_ step: FollowUpStep, _ analysis: CorrectionAnalysis) -> String {
        switch step {
        case .discuss: return T("follow.discuss.d")
        case .understand: return CorrectionDetailView.understandDetail(analysis)
        case .practice:
            let count = correction.practiceCount
            if count == 0 { return T("follow.practice.none") }
            if !correction.practiceDone.isEmpty { return T("follow.practice.d", correction.practiceDone.count, count) }
            return count == 1 ? T("follow.practice.count.one") : T("follow.practice.count", count)
        case .repeatLater:
            if correction.practiceCount == 0 { return T("follow.practice.none") }
            return repeatDue ? T("follow.repeat.d") : T("follow.repeat.later", FollowUp.repeatDate(for: correction).longDay)
        }
    }

    /// Beschriftung des Knopfs am nächsten Schritt; Wiederholen erst, wenn die Woche um ist.
    private func stepButton(_ step: FollowUpStep) -> String? {
        switch step {
        case .discuss: return T("follow.discuss.action")
        case .understand:
            guard let analysis = correction.analysis else { return nil }
            let hasPages = !analysis.isOpenWork && !analysis.mistakes.isEmpty
            return hasPages || analysis.shownTextReview != nil ? T("follow.understand.action") : T("follow.discuss.action")
        // Die Übungen stehen direkt darunter, ein Knopf dorthin wäre überflüssig.
        case .practice: return nil
        case .repeatLater: return repeatDue ? T("follow.repeat.action") : nil
        }
    }

    private func act(_ step: FollowUpStep, analysis: CorrectionAnalysis, proxy: ScrollViewProxy) {
        switch step {
        case .discuss:
            mark { correction.discussedAt = .now }
        case .understand:
            if !analysis.isOpenWork && !analysis.mistakes.isEmpty {
                showThink = true
            } else {
                withAnimation { proxy.scrollTo("text", anchor: .top) }
                mark { correction.understoodAt = .now }
            }
        case .practice: break
        case .repeatLater:
            mark { correction.repeatedAt = .now }
        }
    }

    private func practice(_ analysis: CorrectionAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            MarginRow(vertical: 8) {
                Text(T("detail.practice.body")).sized(15).foregroundStyle(Color.subtleText).wraps()
            }
            practiceCards(analysis)
        }
    }

    private func practiceCards(_ analysis: CorrectionAnalysis) -> some View {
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

    // MARK: Aufgaben und Punkte (nur für Eltern)

    private func tasks(_ analysis: CorrectionAnalysis, source: SheetSource, open: Bool) -> some View {
        let order = mistakesFirst(analysis.tasks).filter { $0 != analysis.tasksToCheck.first }
        let fitting = source.marks.filter { $0.kind != .check }
        // Geschätzte Punkte: eine Zeile führt zu den Aufgaben, bestätigt wird erst dort.
        let estimated = analysis.gradeHold == .estimatedPoints
        // Unter „Für Eltern“ steht die Liste gleich offen da: einmal tippen genügt.
        return VStack(alignment: .leading, spacing: 0) {
            if !open { tasksToggle(estimated: estimated) }
            if open || showTasks {
                trendLine
                if estimated {
                    MarginRow(vertical: 8) {
                        GradeHoldCard(hold: .estimatedPoints) {
                            var changed = analysis
                            changed.pointsConfirmed = true
                            correction.update(changed)
                            try? context.save()
                        }
                    }
                }
                ForEach(order, id: \.self) { index in
                    TaskCard(task: taskBinding(analysis, index), maxEditable: !analysis.pointsPrinted,
                             source: source, index: index, fitting: fitting, isSolved: correction.understoodAt != nil)
                }
                MarginRow(vertical: 6) {
                    Text(T("result.tasks.edit")).sized(13).foregroundStyle(Color.subtleText).wraps()
                }
            }
        }
    }

    private func tasksToggle(estimated: Bool) -> some View {
        MarginRow(vertical: 10) {
            Button {
                withAnimation(.easeOut(duration: 0.22)) { showTasks.toggle() }
            } label: {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(estimated ? T("hold.points.row") : T("detail.tasks")).sized(17, estimated ? .regular : .semibold)
                            .foregroundStyle(Color.ink).wraps()
                        if !estimated { Text(T("parents.only")).sized(15).foregroundStyle(Color.subtleText).wraps() }
                    }
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    RowChevron(name: "chevron.down", flipped: showTasks)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(showTasks ? T("a11y.collapse") : T("a11y.expand"))
        }
    }

    /// Vergleich mit der vorigen Arbeit im selben Fach: nur bei den Punkten für Eltern, nicht oben auf der Seite.
    @ViewBuilder private var trendLine: some View {
        if let trend = HomeView.trend(of: correction, in: all), abs(trend.rounded()) >= 1 {
            let amount = abs(trend.rounded()).points
            MarginRow(vertical: 6) {
                Text(trend > 0 ? T("progress.trend.up", amount) : T("progress.trend.down", amount))
                    .sized(15).foregroundStyle(Color.subtleText).wraps()
            }
        }
    }

    private func closing(_ analysis: CorrectionAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            MarginRow(vertical: 6) {
                Button { showSheet = true } label: { MarginLinkLabel(title: T("source.compare")) }.buttonStyle(.plain)
            }
            MarginRow(vertical: 6) { SheetShareButton(analysis: analysis, date: correction.createdAt) }
        }
    }

    private var disclaimer: some View {
        MarginRow { Text(T("result.disclaimer")).sized(13).foregroundStyle(Color.subtleText).wraps() }
            .padding(.bottom, 24)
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

    /// Änderung speichern, Abzeichen prüfen; ist alles nachbereitet, erscheint „Alles besprochen und geübt“.
    private func mark(_ change: () -> Void) {
        let wasComplete = FollowUp.isComplete(correction)
        withAnimation(.easeOut(duration: 0.25)) {
            change()
            if !wasComplete && FollowUp.isComplete(correction) { panelVisible = reduceMotion }
        }
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<Correction>())) ?? []
        Achievements.evaluate(corrections: all, badges: badges)
        if !wasComplete && FollowUp.isComplete(correction) {
            if showThink { celebrationWaits = true } else { celebrate() }
        }
    }

    /// Nach oben zum Blatt, dann kommt die Fläche mit dem Haken. Bei „Bewegung reduzieren“ steht sie sofort da.
    private func celebrate() {
        finishedTick += 1
        guard !reduceMotion else {
            panelVisible = true
            Haptics.success()
            return
        }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(420))
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) { panelVisible = true }
            Haptics.success()
        }
    }
}

extension Array {
    subscript(safe index: Int) -> Element? { indices.contains(index) ? self[index] : nil }
}

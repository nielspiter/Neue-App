import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto. „Eltern“: offene Stellen entscheiden, Fehler mit Lösung, Punkte, Note. „Kind“: eine Denkfrage je
/// Fehler, ohne Note; danach, was schon klappt und was geübt wird.
struct CorrectionResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    // Notenschlüssel beobachten, damit die Note einer Änderung sofort folgt.
    @AppStorage(GradingScale.storageKey) private var scaleRaw = ""
    @AppStorage(GradingScale.passMarkKey) private var passMark = 0.0

    /// Alle Seiten, geschwärzt, so wie sie gesendet wurden; die erste ist das Hauptfoto (Rotstift-P1).
    let images: [UIImage]
    /// Kennung der Aufnahme, für den Merker über Rückfragen hinweg.
    let captureID: UUID
    /// Arbeitskopie und gespeicherte Arbeit über eine Rückfrage hinweg (Rotstift-P2).
    let draft: ResultDraft
    let isDemo: Bool
    let onRetake: () -> Void
    /// Rückfrage, die in diesem Ergebnis beantwortet ist.
    let question: String?
    let asksLeft: Int
    let onAsk: (String) -> Void
    /// Schließen; `true`, wenn die Arbeit gespeichert wurde.
    let onDone: (Bool) -> Void
    /// Gespeichert und gleich die nächste Arbeit fotografieren (mehrere Arbeiten am Stück).
    var onNext: (() -> Void)?
    /// Zeichen am Foto zeigen (aus im Beispiel-Modus mit eigenem Foto: die Positionen gehören zum Beispielblatt).
    let showsMarks: Bool

    /// Arbeitskopie: Punkte lassen sich ändern, die Note rechnet sofort neu.
    @State private var analysis: CorrectionAnalysis

    init(images: [UIImage], analysis: CorrectionAnalysis, captureID: UUID, draft: ResultDraft, isDemo: Bool,
         onRetake: @escaping () -> Void,
         question: String? = nil, asksLeft: Int = 0, onAsk: @escaping (String) -> Void = { _ in },
         onDone: @escaping (Bool) -> Void, onNext: (() -> Void)? = nil, showsMarks: Bool = true) {
        self.onNext = onNext
        self.showsMarks = showsMarks
        self.images = images
        self.captureID = captureID
        self.draft = draft
        self.isDemo = isDemo
        self.onRetake = onRetake
        self.question = question
        self.asksLeft = asksLeft
        self.onAsk = onAsk
        self.onDone = onDone
        _analysis = State(initialValue: analysis)
        let start = CorrectionResultView.startAudience(role: OnboardingStore.load()["role"], openCount: analysis.openCount,
                                                      hasAnswer: question != nil && !analysis.answer.isEmpty)
        _audience = State(initialValue: ScreenshotSupport.audience ?? start)
    }

    /// Eltern sehen zuerst die Kinderansicht ohne Lösungen; ist eine Stelle unsicher gelesen, entscheiden sie das zuerst.
    /// Nach einer Rückfrage beginnt die Seite bei der Antwort, sonst wirkt sie verloren.
    static func startAudience(role: String?, openCount: Int, hasAnswer: Bool = false) -> Audience {
        role == "parent" && openCount == 0 && !hasAnswer ? .child : .adult
    }

    private enum Route: Hashable { case followUp }

    @State private var audience: Audience
    /// Vorschlag: das zuletzt gewählte Profil, damit die Arbeit nicht still beim falschen Kind landet.
    @State private var learner: Learner = Learner.suggested()
    @State private var path: [Route] = []
    /// Speichern ist fehlgeschlagen (z. B. Speicher voll): sagen statt still weiterzugehen.
    @State private var saveFailed = false
    @State private var showSource = ScreenshotSupport.open == "source"
    /// Rückfrage beim Schließen einer ungespeicherten Arbeit (Rotstift-P7).
    @State private var confirmClose = false
    /// Richtige Aufgaben stehen in einer Zeile; aufgeklappt einzeln (auch dort lassen sich Punkte ändern).
    @State private var showRight = false
    /// Solange eine Stelle offen ist, steht nur sie da; der Rest der Arbeit klappt auf Wunsch auf.
    @State private var showRest = ScreenshotSupport.focus != nil
    /// Welche Denkfrage das Kind gerade sieht; am Ende steht die Schlussseite.
    @State private var thinkPosition = 0
    /// Tippen auf eine Zeile im Foto: diese Aufgabe aufklappen und dorthin rollen (Rotstift-D1).
    @State private var openTask: Int?
    @State private var openTick = 0
    @State private var scrollTarget: String?

    private var isTeacher: Bool { OnboardingStore.load()["role"] == "teacher" }

    /// Hauptfoto (für Vorschau und „nicht erkannt“).
    private var image: UIImage { images.first ?? UIImage() }

    /// Gespeicherte Arbeit dieser Aufnahme, auch über eine Rückfrage hinweg.
    private var saved: Correction? { draft.savedCorrection }

    /// Schon verbrauchte Rückfragen (zählen in der Mappe weiter).
    private var asksUsed: Int { max(0, FolderAsk.perWork - asksLeft) }

    /// Aufgaben mit Fehlern, eine Denkfrage je Seite. Aufsätze haben keine einzelnen Aufgaben.
    private var thinkOrder: [Int] { analysis.isOpenWork ? [] : ThinkFlow.order(analysis.tasks) }
    private var isThinking: Bool { audience == .child && thinkPosition < thinkOrder.count }

    private var title: String {
        guard analysis.isUsable else { return "" }
        return isThinking ? T("think.position", thinkPosition + 1, thinkOrder.count) : analysis.subjectKind.title
    }

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if !analysis.isUsable {
                    notRecognised
                } else if audience == .adult {
                    adultPage
                } else {
                    childPages
                }
            }
            .childPage(title)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { CloseButton { close() } }
                if analysis.isUsable {
                    ToolbarItem(placement: .topBarTrailing) { AudienceMenu(audience: $audience) }
                }
            }
            // Als Hinweisfenster in der Mitte (Rotstift-D3): keine Blase über „Schließen“, alle drei Knöpfe ganz sichtbar.
            .alert(T("close.title"), isPresented: $confirmClose) {
                Button(T("close.save")) { if save() { onDone(true) } }
                Button(T("close.discard"), role: .destructive) { onDone(false) }
                Button(T("close.keep"), role: .cancel) {}
            } message: {
                // Im Beispiel-Modus wird nichts gezählt (Rotstift-P7b).
                Text(isDemo ? T("close.body.demo") : T("close.body"))
            }
            .alert(T("save.failed.title"), isPresented: $saveFailed) {
                Button(T("common.close"), role: .cancel) {}
            } message: {
                Text(T("save.failed.body"))
            }
            .navigationDestination(for: Route.self) { _ in followUpPage }
        }
        .sheet(isPresented: $showSource) {
            SourceCompareSheet(images: images,
                               lines: analysis.isOpenWork ? [] : analysis.tasks.map { ($0.number, $0.question, $0.studentAnswer) },
                               text: analysis.shownTextReview?.originalText ?? "")
        }
        .onAppear(perform: start)
        .onChange(of: analysis) { _, changed in draft.update(changed) }
        .onChange(of: audience) { _, _ in thinkPosition = 0 }
    }

    private func start() {
        // Neue Aufnahme: Merker zurücksetzen. Antwort auf eine Rückfrage: die gespeicherte Arbeit bekommt die Antwort.
        draft.begin(captureID: captureID, analysis: analysis)
        if let known = draft.learner ?? saved?.learner { learner = known }
        syncSaved()
        if ScreenshotSupport.asksOnClose {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { close() }
        }
    }

    @ViewBuilder private var followUpPage: some View {
        if let saved {
            CorrectionDetailView(correction: saved, offersUndo: false)
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    if let onNext {
                        Button(T("result.next")) { Haptics.tick(); onNext() }
                            .buttonStyle(OutlineButtonStyle())
                            .padding(.horizontal, Raster.side)
                            .padding(.vertical, 12)
                            .background(Color.ground)
                    }
                }
        }
    }

    /// Schließen: Ungespeichertes nicht stillschweigend verwerfen, die Korrektur ist schon verbraucht.
    private func close() {
        if saved == nil && analysis.isUsable {
            Haptics.tick()
            confirmClose = true
        } else {
            onDone(saved != nil)
        }
    }

    private var notRecognised: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Image(uiImage: image).resizable().scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: 260)
                    .accessibilityHidden(true)
                Text(T("result.none.title")).sized(27, .semibold).wraps()
                Text(analysis.note.isEmpty ? T("result.none.body") : analysis.note).sized(17).wraps()
                Text(T("result.none.free")).sized(15).foregroundStyle(Color.subtleText).wraps()
                Button(T("result.none.retake"), action: onRetake).buttonStyle(InkButtonStyle()).padding(.top, 12)
            }
            .padding(Raster.side)
        }
        .background(Color.ground.ignoresSafeArea())
    }

    /// Foto und Stellen für die Heftzeilen; ohne Stellen (Beispiel-Modus mit eigenem Foto) steht die Aufgabe getippt da.
    private var source: SheetSource {
        SheetSource(images: images, marks: showsMarks ? PhotoMark.from(analysis.tasks, pageCount: images.count) : [])
    }

    // MARK: Eltern

    private var adultPage: some View {
        ScrollViewReader { reader in
            MarginPage {
                EmptyView()
            } lined: {
                // Die Antwort auf „Frag nach“ steht oben im Ergebnis, wie versprochen.
                if let question, !analysis.answer.isEmpty {
                    AnswerCard(question: question, answer: analysis.answer).id("answer")
                }
                adultTop.padding(.top, Raster.sheetTop)
                if analysis.openCount > 0 { restRow }
                if analysis.openCount == 0 || showRest {
                    if let review = analysis.shownTextReview { TextReviewCard(review: review).id("text") }
                    adultTasks.id("tasks")
                    adultClosing
                    extras
                } else {
                    smallPrint
                }
            } foot: {
                adultFoot
            }
            .onChange(of: scrollTarget) { _, target in
                guard let target else { return }
                withAnimation(.easeInOut(duration: 0.35)) { reader.scrollTo(target, anchor: .top) }
                scrollTarget = nil
            }
            .task {
                // Nur für automatische Bildschirmfotos: zum gezeigten Teil rollen.
                guard let focus = ScreenshotSupport.focus else { return }
                try? await Task.sleep(for: .milliseconds(800))
                reader.scrollTo(focus, anchor: .top)
            }
        }
    }

    private var restRow: some View {
        MarginRow(vertical: 8) {
            Button {
                withAnimation(.easeOut(duration: 0.22)) { showRest.toggle() }
            } label: {
                HStack(spacing: 10) {
                    Text(T("result.rest")).sized(17, .semibold).foregroundStyle(Color.ink)
                        .multilineTextAlignment(.leading).wraps()
                        .frame(maxWidth: .infinity, alignment: .leading)
                    RowChevron(name: "chevron.down", flipped: showRest)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(showRest ? T("a11y.collapse") : T("a11y.expand"))
        }
    }

    /// Solange etwas offen ist, steht nur die offene Zeile da; danach das ganze Blatt mit Note oder Stand.
    @ViewBuilder private var adultTop: some View {
        if let checking = analysis.tasksToCheck.first {
            OpenCheckCard(task: $analysis.tasks[checking], images: images, remaining: analysis.openCount,
                          onChange: { syncSaved() }, source: source, index: checking, whole: true)
                .id("open")
        } else {
            VStack(alignment: .leading, spacing: 0) {
                SheetPhotoStrip(source: source, animated: true, review: analysis.shownTextReview, onMarkTap: jump(toTask:)) { showSource = true }
                MarginRow { ScoreHead(analysis: analysis) }
            }
        }
    }

    /// Stellen, die in dieser Ansicht als Streifen stehen: gleich groß geschrieben.
    private var focusMarks: [PhotoMark] { source.marks.filter { $0.kind != .check } }

    private var adultTasks: some View {
        let checking = analysis.tasksToCheck.first
        let order = mistakesFirst(analysis.tasks)
        let right = order.filter { RightTasks.isRight(analysis.tasks[$0]) }
        let rest = analysis.isOpenWork ? [] : order.filter { !RightTasks.isRight(analysis.tasks[$0]) && $0 != checking }
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(rest, id: \.self) { index in taskRow(index) }
            if !right.isEmpty && !analysis.isOpenWork {
                RightRow(title: RightTasks.line(analysis.tasks), open: $showRight) {
                    ForEach(right, id: \.self) { index in taskRow(index) }
                }
            }
        }
    }

    private func taskRow(_ index: Int) -> some View {
        TaskCard(task: $analysis.tasks[index], maxEditable: !analysis.pointsPrinted, showsPoints: !analysis.isOpenWork,
                 source: source, index: index, fitting: focusMarks, openSignal: openTask == index ? openTick : 0) { syncSaved() }
            .id("task-\(index)")
    }

    /// Unter den Aufgaben: was das Ergebnis bedeutet, geschätzte Punkte bestätigen, was am meisten hilft.
    private var adultClosing: some View {
        MarginRow {
            VStack(alignment: .leading, spacing: 16) {
                if let hold = analysis.gradeHold, !hold.isReadingCheck {
                    GradeHoldCard(hold: hold) {
                        Haptics.tick()
                        withAnimation { analysis.pointsConfirmed = true }
                        syncSaved()
                    }
                }
                if let note = analysis.sideNote { Text(note).sized(15).foregroundStyle(Color.subtleText).wraps() }
                // Der KI-Satz entstand vor der Entscheidung über die Stelle; danach würde er die Aufgabe noch „offen“ nennen.
                if let text = decidedSummary ?? (analysis.summaryAdult.isEmpty ? nil : analysis.summaryAdult) {
                    Text(text).sized(17).wraps()
                }
                if let main = analysis.mainErrorType {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("result.mainError", main.title)).sized(17, .semibold).wraps()
                        Text(main.advice).sized(15).foregroundStyle(Color.subtleText).wraps()
                    }
                }
                VStack(alignment: .leading, spacing: 6) {
                    if !analysis.pointsPrinted && analysis.pointsConfirmed { Text(T("result.points.estimated")).wraps() }
                    if !analysis.isOpenWork { Text(T("result.tasks.edit")).wraps() }
                }
                .sized(13).foregroundStyle(Color.subtleText)
            }
        }
    }

    @ViewBuilder private var adultFoot: some View {
        VStack(spacing: 10) {
            learnerPicker
            if analysis.openCount > 0 {
                Button(T("result.save.later")) {
                    Haptics.tap()
                    if save() { onDone(true) }
                }
                .buttonStyle(OutlineButtonStyle())
            } else {
                Button(T("result.save"), action: saveAndFollowUp).buttonStyle(InkButtonStyle())
            }
        }
    }

    // MARK: Kind

    @ViewBuilder private var childPages: some View {
        let order = thinkOrder
        if let index = order[safe: thinkPosition] {
            ThinkPage(task: analysis.tasks[index], index: index, source: source,
                      next: ThinkPage.next(after: thinkPosition, in: order, tasks: analysis.tasks)) {
                withAnimation(.easeInOut(duration: 0.25)) { thinkPosition += 1 }
            }
            .id("think-\(index)")
            .transition(.opacity)
        } else {
            childEnd
        }
    }

    /// Schlussseite: keine Note, sondern was schon stimmt; danach wird gespeichert und geübt.
    private var childEnd: some View {
        MarginPage {
            EmptyView()
        } lined: {
            SheetPhotoStrip(source: source, animated: false, review: analysis.shownTextReview) { showSource = true }
            MarginRow {
                VStack(alignment: .leading, spacing: 10) {
                    Text(CorrectionResultView.childHeadline(correct: analysis.correctCount, graded: analysis.gradedCount))
                        .sized(27, .semibold).wraps().accessibilityAddTraits(.isHeader)
                    if let summary = childSummary { Text(summary).sized(17).wraps() }
                    if let note = analysis.sideNote { Text(note).sized(15).foregroundStyle(Color.subtleText).wraps() }
                }
            }
            if let question, !analysis.answer.isEmpty { AnswerCard(question: question, answer: analysis.answer) }
            ForEach(analysis.tasksToCheck, id: \.self) { index in
                MarginRow(.open) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(analysis.tasks[index].label + " · " + T("child.open")).sized(17, .semibold).wraps()
                        Text(analysis.tasks[index].doubt == .none ? T("child.open.detail") : T("child.open.look")).sized(15).foregroundStyle(Color.subtleText).wraps()
                    }
                }
            }
            if let review = analysis.shownTextReview { TextReviewCard(review: review, forChild: true) }
            childRight
            extras
        } foot: {
            VStack(spacing: 10) {
                learnerPicker
                Button(T("result.save.child"), action: saveAndFollowUp).buttonStyle(InkButtonStyle())
            }
        }
    }

    @ViewBuilder private var childRight: some View {
        let right = analysis.tasks.indices.filter { RightTasks.isRight(analysis.tasks[$0]) }
        if !right.isEmpty && !analysis.isOpenWork {
            RightRow(title: RightTasks.line(analysis.tasks), open: $showRight) {
                ForEach(right, id: \.self) { index in
                    let task = analysis.tasks[index]
                    MarginRow(.right, vertical: 10) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text((task.question + " " + task.studentAnswer).keepingSums).sized(17).monospacedDigit().wraps()
                            RemarkLines(task: task)
                            if !task.explanationChild.isEmpty {
                                Text(task.explanationChild).sized(15).foregroundStyle(Color.subtleText).wraps()
                            }
                        }
                    }
                }
            }
        }
    }

    private var childSummary: String? {
        // Der KI-Satz wurde vor der Entscheidung geschrieben; nach einer entschiedenen Stelle wäre er veraltet.
        if analysis.hasDecidedReading { return analysis.mistakes.isEmpty ? T("child.summary.allright") : T("child.summary.decided") }
        return childSafe([analysis.summaryChild]).first
    }

    /// Bei freien Texten fürs Kind ohne Sätze, in denen schon eine Verbesserung steht („go → went“).
    private func childSafe(_ texts: [String]) -> [String] {
        guard let review = analysis.shownTextReview else { return texts.filter { !$0.isEmpty } }
        return review.childSafe(texts)
    }

    // MARK: In beiden Ansichten

    @ViewBuilder private var extras: some View {
        let strengths = audience == .child ? childSafe(analysis.strengths) : analysis.strengths
        let focus = audience == .child ? childSafe(analysis.practiceFocus) : analysis.practiceFocus
        if !strengths.isEmpty || !focus.isEmpty {
            StrengthsCard(strengths: strengths, focus: focus)
        }
        if !analysis.practice.isEmpty {
            MarginRow {
                VStack(alignment: .leading, spacing: 3) {
                    Text(analysis.practice.count == 1 ? T("result.practice.title.one") : T("result.practice.title", analysis.practice.count))
                        .sized(17, .semibold).wraps()
                    Text(T("result.practice.body")).sized(15).foregroundStyle(Color.subtleText).wraps()
                }
            }
        }
        if !isDemo {
            AskCard(asksLeft: asksLeft, suggestions: AskIdeas.list(for: analysis), onAsk: onAsk, isSaved: saved != nil).id("ask")
        }
        MarginRow(vertical: 6) {
            Button { showSource = true } label: { MarginLinkLabel(title: T("source.compare")) }.buttonStyle(.plain)
        }
        if audience == .adult {
            MarginRow(vertical: 6) { SheetShareButton(analysis: analysis, date: .now) }
        }
        smallPrint
    }

    private var smallPrint: some View {
        MarginRow {
            VStack(alignment: .leading, spacing: 10) {
                if analysis.legibility != "good" && analysis.tasksToCheck.isEmpty { Text(T("result.legibility")).wraps() }
                if !analysis.note.isEmpty { Text(analysis.note).wraps() }
                if isTeacher { Text(T("result.teacher.hint")).wraps() }
                Text(T("result.disclaimer")).wraps()
                if isDemo { DemoPill() }
            }
            .sized(13)
            .foregroundStyle(Color.subtleText)
        }
    }

    @ViewBuilder private var learnerPicker: some View {
        if Learner.active.count > 1 {
            HStack(spacing: 4) {
                Text(T("learner.for")).font(.footnote.weight(.semibold)).foregroundStyle(Color.subtleText)
                ForEach(Learner.active) { item in learnerButton(item) }
            }
        }
    }

    private func learnerButton(_ item: Learner) -> some View {
        Button {
            Haptics.tick()
            learner = item
            draft.learner = item
            Learner.remember(item)
            // Schon gespeichert: die Arbeit wandert mit.
            if let saved, saved.learner != item {
                saved.learnerRaw = item.rawValue
                if !ResultDraft.persist(context) { saveFailed = true }
            }
        } label: {
            Image(systemName: item.symbol)
                .font(.system(size: 18))
                .frame(width: 44, height: 44)
                .foregroundStyle(learner == item ? Color.ink : Color.subtleText)
                .background { if learner == item { Circle().fill(Color.boxRight) } }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.title)
        .accessibilityAddTraits(learner == item ? .isSelected : [])
    }

    /// Satz oben in der Kinderansicht: nennt, was schon stimmt, nie, was fehlt.
    static func childHeadline(correct: Int, graded: Int) -> String {
        if correct == 0 || graded == 0 { return T("child.head.none") }
        if correct >= graded { return T("child.head.all") }
        return correct == 1 ? T("child.head.one") : T("child.head.many", correct)
    }

    /// Zeile auf dem Foto angetippt: Aufgabe aufklappen und hinrollen.
    private func jump(toTask index: Int) {
        guard analysis.tasks.indices.contains(index) else { return }
        if RightTasks.isRight(analysis.tasks[index]) { showRight = true }
        openTask = index
        openTick += 1
        scrollTarget = "task-\(index)"
    }

    /// Ersatz für den veralteten KI-Satz nach einer entschiedenen Stelle, mit derselben Grundmenge wie überall.
    private var decidedSummary: String? {
        guard analysis.hasDecidedReading, analysis.openCount == 0 else { return nil }
        let excluded = analysis.tasks.filter(\.excluded).map(\.number).filter { !$0.isEmpty }
        let counts = T("result.summary.decided", analysis.correctCount, analysis.gradedCount)
        guard !excluded.isEmpty else { return counts }
        return T("result.summary.excluded", excluded.joined(separator: ", ")) + " " + counts
    }

    /// Speichert die Arbeit und öffnet die Nachbereitung.
    private func saveAndFollowUp() {
        Haptics.tap()
        if save() { path = [.followUp] }
    }

    /// Speichern: einmal anlegen (mit allen geschwärzten Seiten, Rotstift-P4), danach nur aktualisieren (Rotstift-P2).
    /// Gibt zurück, ob die Arbeit wirklich auf dem iPhone liegt.
    @discardableResult
    private func save() -> Bool {
        // Seiten nur beim ersten Speichern aufbereiten; in derselben Größe, in der sie zur Auswertung gingen.
        let pages = saved == nil ? images.compactMap { ImagePrep.uploadJPEG($0) } : []
        let result = draft.save(analysis, pages: pages, thumbnail: ImagePrep.thumbnailJPEG(image), learner: learner,
                                asksUsed: asksUsed, question: question, in: context)
        guard result.isStored else {
            // Erst nach dem Schließen der vorigen Rückfrage zeigen, sonst verschluckt iOS das zweite Hinweisfenster.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { saveFailed = true }
            return false
        }
        guard result.isNew else { return true }
        let all = (try? context.fetch(FetchDescriptor<Correction>())) ?? []
        Achievements.evaluate(corrections: all, badges: badges)
        FollowUp.scheduleRepeatReminder(for: result.correction)
        return true
    }

    /// Geänderte Punkte, Entscheidungen und die Antwort auf eine Rückfrage in die gespeicherte Arbeit übernehmen.
    private func syncSaved() {
        guard let saved else { return }
        saved.update(analysis)
        saved.asksUsed = max(saved.asksUsed, asksUsed)
        if let question, !question.isEmpty { saved.lastQuestion = question }
        if !ResultDraft.persist(context) { saveFailed = true }
    }
}

/// Stand einer Arbeit: Note mit Wort, solange sie feststeht, sonst „4 von 6 richtig, 1 offen“; freie Texte zählen Fehler.
/// Darunter Punkte, Prozent und Datum; ein Tipp darauf zeigt den Notenschlüssel.
struct ScoreHead: View {
    let analysis: CorrectionAnalysis
    /// Datum der gespeicherten Arbeit; im frischen Ergebnis steht dort das Thema.
    var date: Date?

    private var grade: Grade? {
        guard analysis.gradeHold == nil else { return nil }
        return GradingScale.current.grade(percent: analysis.percent, passMark: GradingScale.currentPassMark)
    }

    /// „4“ und „von 6 richtig, 1 offen“; gezählt werden immer alle gewerteten Aufgaben.
    static func count(_ analysis: CorrectionAnalysis) -> (number: String, word: String) {
        if analysis.isOpenWork {
            let mistakes = analysis.shownTextReview?.corrections.count ?? 0
            return (String(mistakes), mistakes == 1 ? T("score.mistakes.one") : T("score.mistakes"))
        }
        let word = analysis.openCount > 0 ? T("score.of.open", analysis.gradedCount, analysis.openCount) : T("score.of", analysis.gradedCount)
        return (String(analysis.correctCount), word)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            if let grade {
                BigNumber(number: grade.short, word: grade.word).accessibilityLabel(grade.spoken)
                if grade.scale == .percent {
                    meta
                } else {
                    NavigationLink {
                        GradingKeyView(scale: GradingScale.current, passMark: GradingScale.currentPassMark)
                    } label: { meta.frame(minHeight: 44, alignment: .top).contentShape(Rectangle()) }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("result.key.link"))
                }
            } else {
                let count = ScoreHead.count(analysis)
                BigNumber(number: count.number, word: count.word)
                if !second.isEmpty { DotLine(parts: second).sized(15).foregroundStyle(Color.subtleText) }
            }
        }
    }

    private var second: [String] {
        let topic: String? = analysis.topic.isEmpty ? nil : analysis.topic.keepingSlashTogether
        return [topic, date?.longDay].compactMap { $0 }
    }

    private var meta: some View {
        let points = pointsText(analysis.pointsAwarded, analysis.pointsMax)
        let parts: [String?] = [points, analysis.percent.percentExact, date?.longDay]
        return DotLine(parts: parts.compactMap { $0 }).sized(15).foregroundStyle(Color.subtleText)
    }
}

/// Vorschläge für „Frag nach“: bei Fehlern „Warum…“, bei Texten die Regel, sonst Üben.
enum AskIdeas {
    static func list(for analysis: CorrectionAnalysis) -> [String] {
        var list: [String] = []
        if let wrong = analysis.mistakes.first, !analysis.isOpenWork {
            list.append(T("ask.suggest.why", wrong.number).replacingOccurrences(of: "  ", with: " "))
        }
        if let first = analysis.shownTextReview?.corrections.first {
            list.append(T("ask.suggest.rule", first.original))
        }
        list.append(T("ask.suggest.simpler"))
        list.append(T("ask.suggest.similar"))
        return Array(list.prefix(3))
    }
}

/// Ein Chip der Kinderansicht: welche Aufgabe (Index) mit welchem Zeichen.
struct ChildChip: Equatable {
    let index: Int
    let kind: PhotoMark.Kind
}

/// Kinder-Chips (Rotstift-D14): Aufgaben mit Kreuz (falsch, ohne Antwort) zuerst, dann halb richtige, zuletzt richtige;
/// innerhalb gleich wie auf dem Blatt. Offene und nicht gewertete Aufgaben bekommen keinen Chip.
func childChipOrder(_ tasks: [TaskResult]) -> [ChildChip] {
    func rank(_ kind: PhotoMark.Kind) -> Int {
        switch kind {
        case .cross: return 0
        case .half: return 1
        case .check: return 2
        case .question: return 3
        }
    }
    let chips = tasks.indices.compactMap { index -> ChildChip? in
        let task = tasks[index]
        guard !task.excluded, !task.needsCheck else { return nil }
        return ChildChip(index: index, kind: PhotoMark.Kind.of(verdict: task.verdict, open: false))
    }
    return chips.sorted { lhs, rhs in
        let (l, r) = (rank(lhs.kind), rank(rhs.kind))
        return l == r ? lhs.index < rhs.index : l < r
    }
}

/// Indizes der Aufgaben: zuerst falsch, dann halb richtig, dann ohne Antwort, zuletzt richtig; innerhalb gleich wie auf dem Blatt.
func mistakesFirst(_ tasks: [TaskResult]) -> [Int] {
    func rank(_ verdict: Verdict) -> Int {
        switch verdict {
        case .wrong: return 0
        case .partly: return 1
        case .unanswered: return 2
        case .correct: return 3
        }
    }
    return tasks.indices.sorted { lhs, rhs in
        let (l, r) = (rank(tasks[lhs].verdict), rank(tasks[rhs].verdict))
        return l == r ? lhs < rhs : l < r
    }
}

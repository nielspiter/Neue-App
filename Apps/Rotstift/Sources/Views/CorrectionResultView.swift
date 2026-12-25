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
    var onNext: (() -> Void)? = nil
    /// Korrekturzeichen auf dem Foto zeigen (aus im Beispiel-Modus mit eigenem Foto: die Positionen gehören zum Beispielblatt).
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
    }

    @State private var audience: Audience = ScreenshotSupport.audience ?? (OnboardingStore.load()["role"] == "parent" ? .child : .adult)
    @State private var learner: Learner = Learner.active.first ?? .hare
    @State private var showFollowUp = false
    /// Speichern ist fehlgeschlagen (z. B. Speicher voll): sagen statt still weiterzugehen.
    @State private var saveFailed = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var showSource = ScreenshotSupport.open == "source"
    /// Rückfrage beim Schließen einer ungespeicherten Arbeit (Rotstift-P7).
    @State private var confirmClose = false
    /// Richtige Aufgaben stehen in einer Zeile; aufgeklappt einzeln (auch dort lassen sich Punkte ändern).
    @State private var showRight = false
    /// Tippen auf ein Zeichen im Foto: diese Aufgabe aufklappen und dorthin rollen (Rotstift-D1).
    @State private var openTask: Int?
    @State private var openTick = 0
    @State private var scrollTarget: String?

    private var grade: Grade {
        GradingScale.current.grade(percent: analysis.percent, passMark: GradingScale.currentPassMark)
    }

    private var isTeacher: Bool { OnboardingStore.load()["role"] == "teacher" }

    /// Hauptfoto (für Leseprüfung und „nicht erkannt“).
    private var image: UIImage { images.first ?? UIImage() }

    /// Gespeicherte Arbeit dieser Aufnahme, auch über eine Rückfrage hinweg.
    private var saved: Correction? { draft.savedCorrection }

    /// Schon verbrauchte Rückfragen (zählen in der Mappe weiter).
    private var asksUsed: Int { max(0, FolderAsk.perWork - asksLeft) }

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsable { content } else { notRecognised }
            }
            .screenBackground()
            .navigationTitle(analysis.isUsable ? analysis.subjectKind.title : "")
            .navigationBarTitleDisplayMode(.inline)
            // Deckende weiße Kopfleiste bis unter die Statusleiste: beim Rollen scheint kein Text hinter Uhr und „Schließen“ durch.
            .toolbarBackground(Color(uiColor: .systemBackground), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            // Drei Teile (Rotstift-D19): Kreuz zum Schließen, Titel mittig, „Für mich / Fürs Kind“.
            // Der Korrekturbogen steht als Zeile im Inhalt unter „Blatt vergleichen“.
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { close() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Color.primary)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel(T("common.close"))
                }
                if analysis.isUsable {
                    ToolbarItem(placement: .topBarTrailing) { audienceMenu }
                }
            }
            // Als Hinweisfenster in der Mitte (Rotstift-D3): keine Blase über „Schließen“, alle drei Knöpfe ganz sichtbar.
            .alert(T("close.title"), isPresented: $confirmClose) {
                Button(T("close.save")) {
                    if save() { onDone(true) }
                }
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
            .navigationDestination(isPresented: $showFollowUp) {
                if let saved {
                    CorrectionDetailView(correction: saved)
                        .safeAreaInset(edge: .bottom) {
                            if let onNext {
                                Button { Haptics.tick(); onNext() } label: {
                                    Text(T("result.next"))
                                }
                                .buttonStyle(.secondary)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .background(Color(uiColor: .systemBackground))
                                .overlay(alignment: .top) { FooterLine() }
                            }
                        }
                }
            }
        }
        .onAppear {
            // Neue Aufnahme: Merker zurücksetzen. Antwort auf eine Rückfrage: die gespeicherte Arbeit bekommt die Antwort.
            draft.begin(captureID: captureID, analysis: analysis)
            if let known = draft.learner ?? saved?.learner { learner = known }
            syncSaved()
            if ScreenshotSupport.asksOnClose {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { close() }
            }
        }
        .onChange(of: analysis) { _, changed in draft.update(changed) }
    }

    /// „Für mich / Fürs Kind“ als Menü rechts oben statt einer zweiten Schaltflächenreihe.
    private var audienceMenu: some View {
        Menu {
            Picker(T("audience.label"), selection: $audience.animation()) {
                ForEach(Audience.allCases, id: \.self) { Text($0.title).tag($0) }
            }
        } label: {
            HStack(spacing: 3) {
                Text(audience.title).font(.system(.subheadline, weight: .semibold))
                Image(systemName: "chevron.down").font(.caption2.weight(.bold))
            }
        }
        .accessibilityLabel(T("audience.label") + ": " + audience.title)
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

    /// Vorschläge passend zur Arbeit: bei Fehlern „Warum…“, bei Texten die Regel, sonst Üben.
    private var askSuggestions: [String] {
        var list: [String] = []
        if let wrong = analysis.mistakes.first {
            list.append(T("ask.suggest.why", wrong.number).replacingOccurrences(of: "  ", with: " "))
        }
        if let first = analysis.shownTextReview?.corrections.first {
            list.append(T("ask.suggest.rule", first.original))
        }
        list.append(T("ask.suggest.simpler"))
        list.append(T("ask.suggest.similar"))
        return Array(list.prefix(3))
    }

    private var notRecognised: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(uiImage: image).resizable().scaledToFit()
                .frame(maxHeight: 260)
                .overlay(Rectangle().strokeBorder(Color.sheetEdge, lineWidth: 1))
                .accessibilityHidden(true)
            Text(T("result.none.title")).font(theme.heading(.title2)).multilineTextAlignment(.center)
            Text(analysis.note.isEmpty ? T("result.none.body") : analysis.note)
                .font(theme.font(.body)).foregroundStyle(Color.subtleText).multilineTextAlignment(.center)
            Text(T("result.none.free")).font(.system(.footnote)).foregroundStyle(Color.subtleText)
            Spacer()
            Button(T("result.none.retake"), action: onRetake).buttonStyle(.primary)
        }
        .padding(28)
    }

    private var content: some View {
        ScrollViewReader { reader in
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                VStack(alignment: .leading, spacing: 24) {
                    if audience == .adult { adultSummary } else { childSummary }

                    if let question, !analysis.answer.isEmpty {
                        AnswerCard(question: question, answer: analysis.answer).id("answer")
                    }

                    if let review = analysis.shownTextReview { TextReviewCard(review: review).id("text") }

                    taskTrail.id("tasks")

                    if audience == .adult { adultClosing }

                    if !analysis.strengths.isEmpty || !analysis.practiceFocus.isEmpty {
                        StrengthsCard(strengths: analysis.strengths, focus: analysis.practiceFocus)
                    }

                    if !analysis.practice.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(analysis.practice.count == 1 ? T("result.practice.title.one") : T("result.practice.title", analysis.practice.count))
                                .font(theme.font(.headline, weight: .semibold))
                                .fixedSize(horizontal: false, vertical: true)
                            Text(T("result.practice.body")).font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }

                    if !isDemo {
                        AskCard(asksLeft: asksLeft, suggestions: askSuggestions, onAsk: onAsk, isSaved: saved != nil).id("ask")
                    }

                    sourceLinks
                    smallPrint
                }
                .padding(.horizontal, 20)
                .padding(.top, 18)
            }
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) { saveBar }
        .onChange(of: scrollTarget) { _, target in
            guard let target else { return }
            withAnimation(.easeInOut(duration: 0.35)) { reader.scrollTo(target, anchor: .top) }
            scrollTarget = nil
        }
        .onAppear {
            // Nur für automatische Bildschirmfotos: zum gezeigten Teil rollen.
            guard let focus = ScreenshotSupport.focus else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { reader.scrollTo(focus, anchor: .top) }
        }
        }
    }

    /// Foto und Zeichen für die Heftzeilen; ohne Zeichen (Beispiel-Modus mit eigenem Foto) steht die Aufgabe getippt da.
    private var source: SheetSource {
        SheetSource(images: images, marks: showsMarks ? PhotoMark.from(analysis.tasks, pageCount: images.count) : [])
    }

    /// Aufgaben am Rand: zuerst die offene Stelle, dann Fehler, zuletzt in einer Zeile, was stimmt.
    private var taskTrail: some View {
        let order = audience == .child ? childOrder : mistakesFirst(analysis.tasks)
        let checking = audience == .adult ? analysis.tasksToCheck.first : nil
        let right = order.filter { RightTasks.isRight(analysis.tasks[$0]) }
        let rest = order.filter { !RightTasks.isRight(analysis.tasks[$0]) && $0 != checking }
        let sheet = source
        return VStack(alignment: .leading, spacing: 0) {
            // Leseprüfung zuerst: erst klären, was auf dem Blatt steht.
            if let checking {
                OpenCheckCard(task: $analysis.tasks[checking], images: images, remaining: analysis.openCount,
                              onChange: { syncSaved() }, source: sheet, index: checking)
                    .id("open")
            }
            ForEach(rest, id: \.self) { index in
                taskRow(index, sheet: sheet, divider: index != rest.last || !right.isEmpty)
            }
            if !right.isEmpty {
                rightRow
                if showRight {
                    ForEach(right, id: \.self) { index in
                        taskRow(index, sheet: sheet, divider: index != right.last)
                    }
                }
            }
        }
    }

    private func taskRow(_ index: Int, sheet: SheetSource, divider: Bool) -> some View {
        TaskCard(task: $analysis.tasks[index], audience: audience, maxEditable: !analysis.pointsPrinted,
                 openSignal: openTask == index ? openTick : 0, markVariant: index % 3,
                 showsPoints: !analysis.isOpenWork, source: sheet, index: index, divider: divider) {
            syncSaved()
        }
        .id("task-\(index)")
    }

    private var rightRow: some View {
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
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Color.subtleText)
                        .rotationEffect(.degrees(showRight ? 180 : 0))
                        .accessibilityHidden(true)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(showRight ? T("a11y.collapse") : T("a11y.expand"))
        }
    }

    private var sourceLinks: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle().fill(Color.hairline).frame(height: 1)
            Button { showSource = true } label: {
                Text(T("source.compare"))
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if audience == .adult {
                Rectangle().fill(Color.hairline).frame(height: 1)
                SheetShareButton(analysis: analysis, date: .now)
                    .labelStyle(.titleOnly)
                    .buttonStyle(.plain)
                    .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            }
            Rectangle().fill(Color.hairline).frame(height: 1)
        }
        .font(.system(.body, weight: .semibold))
        .multilineTextAlignment(.leading)
        .sheet(isPresented: $showSource) {
            SourceCompareSheet(images: images,
                               lines: analysis.isOpenWork ? [] : analysis.tasks.map { ($0.number, $0.question, $0.studentAnswer) },
                               text: analysis.shownTextReview?.originalText ?? "")
        }
    }

    @ViewBuilder private var smallPrint: some View {
        VStack(alignment: .leading, spacing: 10) {
            if analysis.legibility != "good" && analysis.tasksToCheck.isEmpty {
                Text(T("result.legibility"))
            }
            if !analysis.note.isEmpty { Text(analysis.note) }
            if isTeacher { Text(T("result.teacher.hint")) }
            Text(T("result.disclaimer"))
            if isDemo { DemoPill() }
        }
        .font(.system(.footnote))
        .foregroundStyle(Color.subtleText)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Großer Stand „4 von 6 richtig“ unter dem Blatt: fürs Kind immer, für Erwachsene nur, solange etwas offen ist
    /// (oder bei freien Texten). Steht fest, zeigt der Teil darunter Note und Punkte; der Kopf wiederholt sie nicht (Rotstift-D16).
    private var showsHeaderScore: Bool {
        // Aufsatz: „0 von 1 richtig“ wäre falsch und entmutigend, dort zählen die Hinweise.
        !analysis.isOpenWork && (audience == .child || analysis.gradedCount > 0)
            && CorrectionResultView.headerScoreVisible(audience: audience, openCount: analysis.openCount, gradeHold: analysis.gradeHold)
    }

    static func headerScoreVisible(audience: Audience, openCount: Int, gradeHold: GradeHold?) -> Bool {
        audience == .child || openCount > 0 || gradeHold != nil
    }

    /// Satz oben in der Kinderansicht: nennt, was schon stimmt, nie, was fehlt.
    static func childHeadline(correct: Int, graded: Int) -> String {
        if correct == 0 || graded == 0 { return T("child.head.none") }
        if correct >= graded { return T("child.head.all") }
        return correct == 1 ? T("child.head.one") : T("child.head.many", correct)
    }

    /// Oben das eigene Blatt über die volle Breite, direkt darunter der Stand und worum es geht.
    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            SheetPhotoStrip(images: images, marks: source.marks, gentle: audience == .child,
                            onMarkTap: jump(toTask:)) { showSource = true }
            VStack(alignment: .leading, spacing: 6) {
                if showsHeaderScore {
                    Text(audience == .child
                         ? CorrectionResultView.childHeadline(correct: analysis.correctCount, graded: analysis.gradedCount)
                         : T("result.score", analysis.correctCount, analysis.gradedCount))
                        .font(.system(.largeTitle, weight: .semibold))
                        .monospacedDigit()
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(topicLine)
                    .font(showsHeaderScore ? Font.system(.subheadline) : Font.system(.title2, weight: .semibold))
                    .foregroundStyle(showsHeaderScore ? Color.subtleText : Color.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
        }
    }

    private var topicLine: String {
        let topic = (analysis.topic.isEmpty ? analysis.subjectKind.title : analysis.topic).keepingSlashTogether
        return analysis.levelGuess.isEmpty ? topic : topic + " · " + analysis.levelGuess
    }

    /// Notenvorschlag groß im Handkreis, Punkte und Schlüssel daneben – sobald alles entschieden ist.
    @ViewBuilder private var adultSummary: some View {
        if analysis.gradeHold == nil {
            let layout = typeSize >= .accessibility1
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16)) : AnyLayout(HStackLayout(alignment: .center, spacing: 20))
            layout {
                GradeStamp(grade: grade, size: 112)
                    .transition(.opacity)
                VStack(alignment: .leading, spacing: 4) {
                    Text(grade.scale != .percent ? T("result.grade.caption") : T("result.points.caption"))
                        .font(.system(.footnote)).foregroundStyle(Color.subtleText)
                    pointsLine
                    Text(T("result.percent", analysis.percent.percentText, GradingScale.current.titleWithSource))
                        .font(.system(.footnote)).foregroundStyle(Color.subtleText)
                        .fixedSize(horizontal: false, vertical: true)
                    // Notenschlüssel neben dem Vorschlag: Er ist nur glaubwürdig, wenn der Schlüssel sichtbar ist.
                    if grade.scale != .percent {
                        NavigationLink {
                            GradingKeyView(scale: GradingScale.current, passMark: GradingScale.currentPassMark)
                        } label: {
                            Text(T("result.key.link")).font(.system(.subheadline, weight: .semibold)).underline()
                                .multilineTextAlignment(.leading)
                                .frame(minHeight: 44)
                        }
                        .foregroundStyle(Color.primary)
                    }
                }
            }
        } else if let hold = analysis.gradeHold, hold == .openWork || hold == .nothingGraded {
            GradeHoldCard(hold: hold, onConfirmPoints: nil)
        }
    }

    private var pointsLine: some View {
        HStack(alignment: .firstTextBaseline, spacing: 5) {
            Text(analysis.pointsAwarded.points)
                .font(.system(.title, weight: .semibold)).monospacedDigit()
            Text(T("result.of.points", analysis.pointsMax.points))
                .font(.system(.body)).foregroundStyle(Color.subtleText)
        }
        .accessibilityElement(children: .combine)
    }

    /// Unter den Aufgaben: was das Ergebnis bedeutet, geschätzte Punkte bestätigen, was am meisten hilft.
    private var adultClosing: some View {
        VStack(alignment: .leading, spacing: 16) {
            if analysis.gradeHold == .estimatedPoints {
                VStack(alignment: .leading, spacing: 10) {
                    pointsLine
                    GradeHoldCard(hold: .estimatedPoints) {
                        Haptics.tick()
                        withAnimation { analysis.pointsConfirmed = true }
                        syncSaved()
                    }
                }
            }
            if let note = analysis.excludedNote {
                Text(note).font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // Der KI-Satz entstand vor der Entscheidung über die Lesung; danach würde er die Aufgabe noch „offen“ nennen.
            if let decided = decidedSummary {
                Text(decided).font(theme.font(.body)).fixedSize(horizontal: false, vertical: true)
            } else if !analysis.summaryAdult.isEmpty {
                Text(analysis.summaryAdult).font(theme.font(.body)).fixedSize(horizontal: false, vertical: true)
            }
            if let main = analysis.mainErrorType {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("result.mainError", main.title)).font(theme.font(.body, weight: .semibold))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(main.advice).font(.note(.body))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if !analysis.pointsPrinted && analysis.pointsConfirmed {
                Text(T("result.points.estimated"))
                    .font(.system(.footnote)).foregroundStyle(Color.subtleText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !analysis.isOpenWork {
                Text(T("result.tasks.edit")).font(.system(.footnote)).foregroundStyle(Color.subtleText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Fürs Kind: keine Note, sondern ein ermutigender Satz; was schon stimmt, steht groß darüber.
    private var childSummary: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Der KI-Satz wurde vor der Entscheidung geschrieben; nach einer entschiedenen Lesung wäre er veraltet.
            if hasDecidedReading {
                Text(analysis.mistakes.isEmpty ? T("child.summary.allright") : T("child.summary.decided"))
                    .font(theme.font(.body)).fixedSize(horizontal: false, vertical: true)
            } else if !analysis.summaryChild.isEmpty {
                Text(analysis.summaryChild).font(theme.font(.body)).fixedSize(horizontal: false, vertical: true)
            }
            if let note = analysis.excludedNote {
                Text(note).font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Zeichen auf dem Foto angetippt: offene Stelle → Leseprüfung oben, sonst die Aufgabe aufklappen und hinrollen.
    private func jump(toTask index: Int) {
        guard analysis.tasks.indices.contains(index) else { return }
        if audience == .adult && index == analysis.tasksToCheck.first {
            scrollTarget = "open"
            return
        }
        if RightTasks.isRight(analysis.tasks[index]) { showRight = true }
        openTask = index
        openTick += 1
        scrollTarget = "task-\(index)"
    }

    /// Zählung über der Aufgabenliste, gleiche Grundmenge wie in allen Ansichten.
    /// Eine unsichere Lesung wurde entschieden (richtig, falsch oder ohne Wertung) und ist nicht mehr offen.
    private var hasDecidedReading: Bool {
        analysis.tasks.contains { $0.confirmed && !$0.readingNote.isEmpty && !$0.needsCheck }
    }

    /// Ersatz für den veralteten KI-Satz nach einer entschiedenen Lesung, mit derselben Grundmenge wie überall.
    private var decidedSummary: String? {
        guard hasDecidedReading, analysis.openCount == 0 else { return nil }
        let excluded = analysis.tasks.filter(\.excluded).map(\.number).filter { !$0.isEmpty }
        let counts = T("result.summary.decided", analysis.correctCount, analysis.gradedCount)
        guard !excluded.isEmpty else { return counts }
        return T("result.summary.excluded", excluded.joined(separator: ", ")) + " " + counts
    }

    /// Reihenfolge der Kinderansicht: was wir noch einmal ansehen, dann halb Richtiges, Richtiges, zuletzt offene Stellen.
    private var childOrder: [Int] {
        let first = childChipOrder(analysis.tasks).map(\.index)
        return first + analysis.tasks.indices.filter { !first.contains($0) }
    }

    private var saveBar: some View {
        VStack(spacing: 10) {
            if Learner.active.count > 1 {
                HStack(spacing: 8) {
                    Text(T("learner.for")).font(.system(.footnote, weight: .semibold)).foregroundStyle(Color.subtleText)
                    ForEach(Learner.active) { item in
                        Button {
                            Haptics.tick()
                            learner = item
                            draft.learner = item
                            // Schon gespeichert: die Arbeit wandert mit.
                            if let saved, saved.learner != item {
                                saved.learnerRaw = item.rawValue
                                try? context.save()
                            }
                        } label: {
                            Image(systemName: item.symbol)
                                .font(.body)
                                .frame(width: 44, height: 44)
                                .foregroundStyle(learner == item ? Color.primary : Color.subtleText)
                                .overlay(alignment: .bottom) {
                                    if learner == item { Rectangle().fill(Color.primary).frame(width: 24, height: 2) }
                                }
                                .contentShape(Rectangle())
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
                Text(audience == .child ? T("result.save.child") : T("result.save"))
            }
            .buttonStyle(.primary)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        // Fußbereich weiß mit feiner Linie oben statt grauem Band (Rotstift-D5).
        .background(Color(uiColor: .systemBackground))
        .overlay(alignment: .top) { FooterLine() }
    }

    /// Speichert die Arbeit und öffnet die Nachbereitung.
    private func saveAndFollowUp() {
        Haptics.tap()
        if save() { showFollowUp = true }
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
        try? context.save()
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

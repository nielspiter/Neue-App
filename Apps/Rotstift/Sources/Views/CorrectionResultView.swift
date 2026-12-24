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
    /// „Nur offene Stellen“ (Abstimmung mit Astra): blendet richtige Aufgaben aus, bei langen Arbeiten.
    @State private var onlyOpen = false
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
                                    Label(T("result.next"), systemImage: "camera.fill")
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
            Image(uiImage: image).resizable().scaledToFill()
                .frame(width: 150, height: 200)
                .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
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
            VStack(alignment: .leading, spacing: 18) {
                header

                // Leseprüfung vor der Zusammenfassung: erst klären, was auf dem Blatt steht.
                if audience == .adult, let open = analysis.tasksToCheck.first {
                    OpenCheckCard(task: $analysis.tasks[open], images: images, remaining: analysis.openCount) { syncSaved() }
                        .id("open")
                }

                if audience == .adult { adultSummary } else { childSummary }

                VStack(alignment: .leading, spacing: 14) {
                    Button { showSource = true } label: {
                        Label(T("source.compare"), systemImage: "doc.text.magnifyingglass")
                            .font(.system(.subheadline, weight: .semibold))
                    }
                    SheetShareButton(analysis: analysis, date: .now)
                        .font(.system(.subheadline, weight: .semibold))
                }
                .sheet(isPresented: $showSource) {
                    SourceCompareSheet(images: images,
                                       lines: analysis.isOpenWork ? [] : analysis.tasks.map { ($0.number, $0.question, $0.studentAnswer) },
                                       text: analysis.shownTextReview?.originalText ?? "")
                }

                if analysis.legibility != "good" && analysis.tasksToCheck.isEmpty {
                    Label(T("result.legibility"), systemImage: "eye.trianglebadge.exclamationmark")
                        .font(.system(.footnote)).foregroundStyle(Color.coralText)
                }

                if let question, !analysis.answer.isEmpty {
                    AnswerCard(question: question, answer: analysis.answer).id("answer")
                }

                if let review = analysis.shownTextReview { TextReviewCard(review: review).id("text") }

                SectionHeader(T("result.tasks"), trailing: tasksHeaderCount)
                    .id("tasks")
                if audience == .adult && !analysis.isOpenWork {
                    Text(T("result.tasks.edit")).font(.system(.footnote)).foregroundStyle(Color.subtleText)
                }
                if analysis.tasks.count > 4 && analysis.tasks.contains(where: { $0.verdict == .correct && !$0.needsCheck }) {
                    Toggle(T("result.onlyOpen"), isOn: $onlyOpen.animation())
                        .font(.system(.subheadline))
                        .tint(Color.primary)
                }
                // Fehler nach oben (Entwürfe v2, Zweitprüfer): falsch und halb richtig zuerst, sonst Reihenfolge des Blatts.
                ForEach(mistakesFirst(analysis.tasks).filter { !onlyOpen || analysis.tasks[$0].verdict != .correct || analysis.tasks[$0].needsCheck }, id: \.self) { index in
                    // „124 oder 144?“ genau einmal: steht die Stelle schon in der Leseprüfung oben, hier nicht noch einmal.
                    TaskCard(task: $analysis.tasks[index], audience: audience, maxEditable: !analysis.pointsPrinted,
                             showsReadingNote: !(audience == .adult && index == analysis.tasksToCheck.first),
                             openSignal: openTask == index ? openTick : 0, markVariant: index % 3,
                             showsPoints: !analysis.isOpenWork) {
                        syncSaved()
                    }
                    .id("task-\(index)")
                }

                if !analysis.strengths.isEmpty || !analysis.practiceFocus.isEmpty {
                    StrengthsCard(strengths: analysis.strengths, focus: analysis.practiceFocus)
                }

                if !analysis.practice.isEmpty {
                    Card {
                        HStack(spacing: 12) {
                            Image(systemName: "pencil.and.list.clipboard").font(.title2).foregroundStyle(theme.accentSecondary)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(analysis.practice.count == 1 ? T("result.practice.title.one") : T("result.practice.title", analysis.practice.count)).font(theme.font(.headline, weight: .semibold))
                                Text(T("result.practice.body")).font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                            }
                        }
                    }
                }

                if !isDemo {
                    AskCard(asksLeft: asksLeft, suggestions: askSuggestions, onAsk: onAsk, isSaved: saved != nil).id("ask")
                }

                if !analysis.note.isEmpty {
                    Label(analysis.note, systemImage: "info.circle")
                        .font(.system(.footnote)).foregroundStyle(Color.subtleText)
                }
                if isTeacher {
                    Label(T("result.teacher.hint"), systemImage: "building.columns")
                        .font(.system(.footnote)).foregroundStyle(Color.subtleText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if isDemo { DemoPill() }
                Text(T("result.disclaimer")).font(.system(.caption)).foregroundStyle(Color.subtleText)
            }
            .padding(.horizontal, 20)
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

    /// Großer Stand „4 von 6 richtig“ unter dem Blatt: fürs Kind immer, für Erwachsene nur, solange etwas offen ist
    /// (oder bei freien Texten). Steht fest, zeigt die Karte darunter Note und Punkte; der Kopf wiederholt sie nicht (Rotstift-D16).
    private var showsHeaderScore: Bool {
        // Aufsatz: „0 von 1 richtig“ wäre falsch und entmutigend, dort zählen die Hinweise.
        !analysis.isOpenWork
            && CorrectionResultView.headerScoreVisible(audience: audience, openCount: analysis.openCount, gradeHold: analysis.gradeHold)
    }

    static func headerScoreVisible(audience: Audience, openCount: Int, gradeHold: GradeHold?) -> Bool {
        audience == .child || openCount > 0 || gradeHold != nil
    }

    /// Oben das Blatt über die volle Breite, direkt darunter der Stand „4 von 6 richtig“ (Rotstift-D1, D5).
    /// Auf dem Blatt: Haken und halber Haken in Graphit, Kreuz und „?“ in Koralle neben jeder Antwort, deren Stelle die KI angegeben hat.
    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            SheetPhotoStrip(images: images, height: 300, minHeight: 220,
                            marks: showsMarks ? PhotoMark.from(analysis.tasks, pageCount: images.count) : [],
                            onMarkTap: jump(toTask:)) { showSource = true }
                .padding(.top, 8)
            if showsHeaderScore {
                Text(T("result.score", analysis.correctCount, analysis.gradedCount))
                    .font(.system(size: 34, weight: .semibold))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .padding(.top, 6)
            }
            if analysis.openCount > 0 {
                Label(T("result.score.open", analysis.openCount), systemImage: "questionmark")
                    .font(.system(.subheadline, weight: .semibold))
                    .foregroundStyle(Color.coralText)
            }
            Text((analysis.topic.isEmpty ? analysis.subjectKind.title : analysis.topic).keepingSlashTogether)
                .font(theme.heading(.title3))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, showsHeaderScore ? 0 : 6)
            if !analysis.levelGuess.isEmpty {
                Text(analysis.levelGuess).font(.system(.subheadline)).foregroundStyle(Color.subtleText)
            }
        }
    }

    /// Für Erwachsene: Notenvorschlag groß, Punkte und Schlüssel daneben.
    private var adultSummary: some View {
        Card(padding: 20) {
            VStack(alignment: .leading, spacing: 16) {
                // Die Leseprüfung steht schon darüber; eine zweite gelbe Karte zur selben Stelle wäre doppelt.
                if let hold = analysis.gradeHold, !hold.isReadingCheck {
                    GradeHoldCard(hold: hold) {
                        Haptics.tick()
                        withAnimation { analysis.pointsConfirmed = true }
                        syncSaved()
                    }
                }
                // Solange etwas offen ist: keine Punkte, keine Prozente und keine zweite Zählung – der Stand steht
                // schon groß unter dem Blatt (Rotstift-D16: jede Zahl einmal).
                if analysis.openCount > 0 {
                    if let note = analysis.excludedNote {
                        Label(note, systemImage: "minus.circle").font(.system(.caption, weight: .semibold))
                            .foregroundStyle(Color.subtleText)
                    }
                } else if analysis.gradeHold != .openWork && analysis.gradeHold != .nothingGraded {
                let layout = typeSize >= .accessibility1
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16)) : AnyLayout(HStackLayout(alignment: .center, spacing: 20))
                layout {
                    if analysis.gradeHold == nil {
                        GradeStamp(grade: grade, size: 112)
                            .transition(.scale.combined(with: .opacity))
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text(analysis.gradeHold == nil && grade.scale != .percent ? T("result.grade.caption") : T("result.points.caption")).font(.system(.caption, weight: .semibold)).foregroundStyle(Color.subtleText)
                        if let note = analysis.excludedNote {
                            Label(note, systemImage: "minus.circle").font(.system(.caption, weight: .semibold))
                                .foregroundStyle(Color.subtleText)
                        }
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text(analysis.pointsAwarded.points)
                                .font(.system(size: 40, weight: .semibold, design: .default)).monospacedDigit()
                            Text(T("result.of.points", analysis.pointsMax.points))
                                .font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                        }
                        ProgressView(value: analysis.percent, total: 100)
                            .tint(analysis.gradeHold == nil ? gradeColor(grade.quality) : theme.accentSecondary)
                        Text(T("result.percent", analysis.percent.percentText, GradingScale.current.titleWithSource))
                            .font(.system(.caption)).foregroundStyle(Color.subtleText)
                            .fixedSize(horizontal: false, vertical: true)
                        // Notenschlüssel neben dem Vorschlag (Astra Runde 1: Vorschlag nur glaubwürdig, wenn der Schlüssel sichtbar ist).
                        if analysis.gradeHold == nil && grade.scale != .percent {
                            NavigationLink {
                                GradingKeyView(scale: GradingScale.current, passMark: GradingScale.currentPassMark)
                            } label: {
                                Text(T("result.key.link")).font(.system(.caption, weight: .semibold)).underline()
                            }
                            .foregroundStyle(Color.primary)
                        }
                    }
                }
                }
                if !analysis.pointsPrinted && analysis.pointsConfirmed {
                    Label(T("result.points.estimated"), systemImage: "info.circle")
                        .font(.system(.caption)).foregroundStyle(Color.subtleText)
                }
                // Der KI-Satz entstand vor der Entscheidung über die Lesung; danach würde er die Aufgabe noch „offen“ nennen.
                if let decided = decidedSummary {
                    Text(decided).font(theme.font(.body)).fixedSize(horizontal: false, vertical: true)
                } else if !analysis.summaryAdult.isEmpty {
                    Text(analysis.summaryAdult).font(theme.font(.body)).fixedSize(horizontal: false, vertical: true)
                }
                if let main = analysis.mainErrorType {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: main.symbol).foregroundStyle(theme.accentSecondary)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("result.mainError", main.title)).font(theme.font(.subheadline, weight: .semibold))
                            Text(main.advice).font(.system(.subheadline)).foregroundStyle(Color.subtleText)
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
                // Der Stand „x von y richtig“ steht schon groß unter dem Blatt.
                if let note = analysis.excludedNote {
                    Label(note, systemImage: "minus.circle").font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                }
                if UserDefaults.standard.bool(forKey: "childStars") {
                    // Alternative (vorbereitet, Startargument `-childStars YES`): ein Stern je Aufgabe.
                    FlowLayout(spacing: 6) {
                        ForEach(Array(analysis.tasks.enumerated()), id: \.offset) { _, task in
                            Image(systemName: starSymbol(task))
                                .font(.title2)
                                .foregroundStyle(starColor(task))
                        }
                    }
                    .accessibilityHidden(true)
                } else if !childChips.isEmpty {
                    // Astra 2-b: konkret nennen, was schon stimmt, statt Sterne (keine zweite, indirekte Note).
                    // Rotstift-D14: die Aufgaben mit Kreuz zuerst – der Satz darunter sagt „Schau dir die Aufgaben mit Kreuz an“.
                    // Dieselben Handstriche wie auf dem Foto und in der Liste (Rotstift-D24).
                    FlowLayout(spacing: 16) {
                        ForEach(childChips, id: \.index) { chip in
                            let task = analysis.tasks[chip.index]
                            HStack(spacing: 6) {
                                MarkGlyph(kind: chip.kind, variant: chip.index % 3, size: 16)
                                Text(task.label)
                                    .font(.system(.subheadline, weight: .semibold))
                                    .foregroundStyle(Color.primary)
                            }
                            .accessibilityElement(children: .ignore)
                            .accessibilityLabel(task.label + ", " + T("verdict.\(task.verdict.rawValue)"))
                        }
                    }
                }
                // Der KI-Satz wurde vor der Entscheidung geschrieben; nach einer entschiedenen Lesung wäre er veraltet.
                if hasDecidedReading {
                    Text(analysis.mistakes.isEmpty ? T("child.summary.allright") : T("child.summary.decided")).font(theme.font(.title3)).fixedSize(horizontal: false, vertical: true)
                } else if !analysis.summaryChild.isEmpty {
                    Text(analysis.summaryChild).font(theme.font(.title3)).fixedSize(horizontal: false, vertical: true)
                }
                if analysis.openCount > 0 {
                    Label(T("child.open.summary"), systemImage: "questionmark.circle")
                        .font(.system(.subheadline)).foregroundStyle(Color.coralText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(T("result.child.tap")).font(.system(.footnote)).foregroundStyle(Color.subtleText)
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
        if onlyOpen && analysis.tasks[index].verdict == .correct && !analysis.tasks[index].needsCheck {
            onlyOpen = false
        }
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

    private var tasksHeaderCount: String? {
        if analysis.isOpenWork { return analysis.excludedNote }
        let base = analysis.openCount > 0
            ? T("result.counts", analysis.correctCount, analysis.mistakes.count, analysis.openCount)
            : T("result.tasks.count", analysis.correctCount, analysis.gradedCount)
        return analysis.excludedNote.map { base + " · " + $0 } ?? base
    }

    /// Chips der Kinderansicht: zuerst mit Kreuz, dann halb richtig, dann richtig.
    private var childChips: [ChildChip] { childChipOrder(analysis.tasks) }

    private func starSymbol(_ task: TaskResult) -> String {
        if task.excluded { return "minus.circle" }
        if task.needsCheck { return "questionmark.circle" }
        switch task.verdict {
        case .correct: return "star.fill"
        case .partly: return "star.leadinghalf.filled"
        default: return "star"
        }
    }

    private func starColor(_ task: TaskResult) -> Color {
        if task.excluded || task.needsCheck { return Color.secondary.opacity(0.55) }
        return task.verdict == .unanswered || task.verdict == .wrong ? Color.secondary.opacity(0.4) : Color.verdictRight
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
                Label(audience == .child ? T("result.save.child") : T("result.save"),
                      systemImage: audience == .child ? "figure.2" : "arrow.right")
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

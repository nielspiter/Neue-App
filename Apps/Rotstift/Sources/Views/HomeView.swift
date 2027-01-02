import SwiftUI
import SwiftData
import PhotoCore

/// Heute: das letzte eigene Blatt mit seinen Zeichen, der Stand, EINE wartende Frage mit ihrer Rechnung und ein Hauptknopf dorthin.
/// Das nächste Foto steht still daneben. Ist nichts offen, ist das Foto der Hauptknopf.
struct HomeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(GradingScale.storageKey) private var scaleRaw = ""
    @AppStorage(GradingScale.passMarkKey) private var passMark = 0.0
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @Query(sort: \Correction.createdAt, order: .reverse) private var corrections: [Correction]
    /// Arbeit, deren Denkfragen gerade offen sind.
    @State private var thinking: Correction?
    /// Arbeit, an der gerade eine unsichere Stelle entschieden wird.
    @State private var reading: Correction?
    @State private var path: [Correction] = []
    let onScan: () -> Void

    var body: some View {
        NavigationStack(path: $path) {
            MarginPage(showsFoot: !(typeSize.isLarge && corrections.first != nil)) {
                if showsToday {
                    // Neue Gestaltung: Der Kopf gehört zum Blatt (`TodayPage`).
                    EmptyView()
                } else if let latest = corrections.first {
                    // Bei großer Schrift zuerst Blatt, Stand und Knopf; Thema und Datum stehen darunter.
                    if !typeSize.isLarge { workTitle(latest) }
                } else {
                    PageTitle(T("tab.home")) { freeLeft }
                }
            } lined: {
                if showsToday {
                    today
                } else if let latest = corrections.first {
                    latestWork(latest)
                } else {
                    firstTime
                }
            } foot: {
                if showsToday { todayFoot } else { foot }
            }
            .environment(\.showsUndo, true)
            .rootPage()
            .navigationDestination(for: Correction.self) { CorrectionDetailView(correction: $0) }
        }
        .task {
            // Nur für Bildschirmfotos.
            guard ScreenshotSupport.opensReading else { return }
            try? await Task.sleep(for: .milliseconds(600))
            reading = corrections.first
        }
        .fullScreenCover(item: $reading) { work in
            if let analysis = work.analysis {
                ReadingFlow(correction: work, analysis: analysis, source: HomeView.source(of: work, analysis)) { context.sichernOderMelden() }
            }
        }
        .fullScreenCover(item: $thinking) { work in
            if let analysis = work.analysis {
                ThinkFlow(analysis: analysis, source: HomeView.source(of: work, analysis)) { markUnderstood(work) }
            }
        }
    }

    static func source(of correction: Correction, _ analysis: CorrectionAnalysis) -> SheetSource {
        let images = SheetImages.all(of: correction)
        return SheetSource(images: images, marks: PhotoMark.from(analysis.tasks, pageCount: images.count))
    }

    private func markUnderstood(_ work: Correction) {
        guard work.understoodAt == nil else { return }
        work.understoodAt = .now
        context.sichernOderMelden()
        Achievements.evaluate(corrections: corrections, badges: badges)
    }

    @ViewBuilder private var freeLeft: some View {
        if !core.purchases.hasAccess {
            let left = ScreenshotSupport.freeLeft(core.gate.freeScansLeft)
            Text(left == 0 ? T("home.free.none") : T("home.free", left)).sized(15).foregroundStyle(Color.subtleText).wraps()
        }
    }

    // MARK: Noch nichts korrigiert

    /// Vor dem ersten Foto: ein Beispielblatt, ein Satz und was mit dem Foto geschieht.
    private var firstTime: some View {
        VStack(alignment: .leading, spacing: 0) {
            ExampleWithNote()
            MarginRow(vertical: 6) {
                VStack(alignment: .leading, spacing: 12) {
                    Text(T("home.first.body")).sized(17).wraps()
                    Text(T("home.privacy", core.config.aiService.name)).sized(15).foregroundStyle(Color.subtleText).wraps()
                }
            }
        }
    }

    // MARK: Letzte Arbeit

    /// Thema, darunter Fach und Tag; rechts, wie viele Fotos noch gratis sind.
    private func workTitle(_ work: Correction) -> some View {
        let layout = typeSize.isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        return layout {
            VStack(alignment: .leading, spacing: 2) {
                Text(work.displayTitle.keepingSlashTogether).sized(17, .semibold).foregroundStyle(Color.ink).wraps()
                    .accessibilityAddTraits(.isHeader)
                Text(HomeView.dayLine(work)).sized(15).foregroundStyle(Color.subtleText).wraps()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            freeLeft
        }
        .padding(.horizontal, Raster.side)
        .padding(.top, 8)
        .padding(.bottom, 10)
    }

    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }

    /// „Mathe, heute“; ohne Thema steht das Fach schon darüber.
    static func dayLine(_ work: Correction, now: Date = .now) -> String {
        let day = work.createdAt.dayWord(now: now)
        return work.topic.isEmpty ? day.capitalizedStart : work.subject.title + ", " + day
    }

    @ViewBuilder private func latestWork(_ work: Correction) -> some View {
        if let analysis = work.analysis {
            SheetPhotoStrip(source: HomeView.source(of: work, analysis),
                            solved: Solved.shown(analysis, understood: work.understoodAt != nil),
                            review: analysis.shownTextReview, onMarkTap: { tapped($0, work: work, analysis: analysis) }) {
                path = [work]
            }
            NavigationLink(value: work) {
                MarginRow(vertical: 14) {
                    VStack(alignment: .leading, spacing: 4) {
                        StateHeadline(HomeView.headline(analysis, understood: work.understoodAt != nil))
                        if !typeSize.isLarge, let legend = HomeView.legend(analysis, understood: work.understoodAt != nil) {
                            Text(legend).sized(15).foregroundStyle(Color.subtleText).wraps()
                        }
                    }
                    .multilineTextAlignment(.leading)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("home.work.a11y"))
            if typeSize.isLarge {
                foot.padding(.horizontal, Raster.side).padding(.top, 4).padding(.bottom, 20)
                workTitle(work)
            }
            nextQuestion(work, analysis)
        } else if typeSize.isLarge {
            workTitle(work)
            foot.padding(.horizontal, Raster.side).padding(.bottom, 20)
        }
        todo(work)
    }

    // MARK: Neue Gestaltung

    /// Neue Gestaltung für jede Arbeit mit Ergebnis und für die leere Seite; eine Arbeit ohne lesbares Ergebnis bleibt beim
    /// bisherigen Aufbau.
    private var showsToday: Bool {
        guard isBold else { return false }
        guard let latest = corrections.first else { return true }
        return latest.analysis != nil
    }

    @ViewBuilder private var today: some View {
        if let work = corrections.first, let analysis = work.analysis {
            TodayPage(work: work, analysis: analysis, source: HomeView.source(of: work, analysis), job: job,
                      onThink: { thinking = work }, onRead: { reading = work }, onOpen: { path = [work] },
                      onMarkTap: { tapped($0, work: work, analysis: analysis) },
                      onChoose: { text in if let job { choose(text, for: HomeView.index(of: job), in: work) } }) {
                todayButtons
            } note: {
                todayNote
            } next: {
                todo(work)
            }
            .id(work.id)
        } else {
            TodayFirst { PageTitle(T("tab.home")) { freeLeft } }
        }
    }

    /// Hauptknopf, Kamera und darunter der Hinweis; fest über der Menüleiste, nie weggerollt.
    private var todayFoot: some View {
        VStack(alignment: .leading, spacing: UIScreen.main.bounds.height < 700 ? 8 : 12) {
            todayButtons
            if corrections.first != nil { todayNote } else { PhotoGoesTo(service: core.config.aiService.name) }
        }
    }

    @ViewBuilder private var todayButtons: some View {
        if let latest = corrections.first, let analysis = latest.analysis, let job {
            let layout = typeSize.isLarge ? AnyLayout(VStackLayout(spacing: 12)) : AnyLayout(HStackLayout(spacing: 10))
            layout {
                jobButton(job, latest, analysis)
                ScanSideButton(round: !typeSize.isLarge, action: onScan)
            }
        } else {
            ScanButton(action: onScan)
        }
    }

    /// „Vorschlag der KI, ohne Gewähr …“ kräftig; darunter getrennt und leiser, wie viele Fotos noch gratis sind.
    private var todayNote: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T("result.disclaimer")).sized(14, .medium).foregroundStyle(Color.ink).wraps()
            if let free = HomeView.freeNote(core.purchases.hasAccess ? nil : ScreenshotSupport.freeLeft(core.gate.freeScansLeft)) {
                Text(free).sized(13).foregroundStyle(Color.subtleText).wraps()
            }
        }
    }

    /// „Gratis verbraucht“ oder „Noch 2 gratis“; mit Premium nichts.
    static func freeNote(_ left: Int?) -> String? {
        guard let left else { return nil }
        return left == 0 ? T("home.free.none") : T("home.free", left)
    }

    static func index(of job: Job) -> Int {
        switch job {
        case .clarify(let index), .decide(let index): return index
        }
    }

    /// „Ja“ oder die eingetippte Antwort gleich auf „Heute“: dieselbe Entscheidung wie in `ReadingFlow`. Lässt sie sich nicht einsetzen,
    /// geht es dort mit „richtig“ oder „falsch“ weiter.
    private func choose(_ option: String, for index: Int, in work: Correction) {
        guard var changed = work.analysis, changed.tasks.indices.contains(index), changed.tasks[index].needsCheck else { return }
        Haptics.tap()
        changed.tasks[index].decide(reading: option)
        withAnimation(.easeOut(duration: 0.25)) { work.update(changed) }
        context.sichernOderMelden()
        if ReadingFlow.staysOpen(changed.tasks[index]) { reading = work }
    }

    /// Eine Gruppe des Stands: wie viele Aufgaben, mit welchem Wort.
    struct Tally: Equatable {
        let key: String
        let count: Int
        var text: String { count == 1 ? T(key + ".one") : T(key, count) }
    }

    /// Alle Aufgaben, jede genau einmal: richtig, Frage (Fehler, der noch nicht besprochen ist) oder geklärt, unklar gelesen,
    /// nicht gewertet. Die Summe ist immer die Zahl der Aufgaben; leere Gruppen fehlen.
    static func tallies(_ analysis: CorrectionAnalysis, understood: Bool) -> [Tally] {
        let all = [
            Tally(key: "home.count.right", count: analysis.correctCount),
            Tally(key: understood ? "home.count.cleared" : "home.count.question", count: analysis.mistakes.count),
            Tally(key: "home.count.unclear", count: analysis.openCount),
            Tally(key: "home.count.excluded", count: analysis.excludedCount)
        ]
        return all.filter { $0.count > 0 }
    }

    /// „4 von 6 stimmen“; ist noch eine Lesung offen, „4 richtig, 1 Frage, 1 unklar“. Freie Texte zählen Fehler. Stimmt noch nichts, steht da, was jetzt kommt.
    static func headline(_ analysis: CorrectionAnalysis, understood: Bool = false) -> String {
        if analysis.isOpenWork {
            let count = analysis.shownTextReview?.corrections.count ?? 0
            return count == 1 ? T("text.count.one") : T("text.count", count)
        }
        if analysis.openCount > 0 {
            let parts = tallies(analysis, understood: understood).map(\.text)
            return parts.joined(separator: ", ").capitalizedStart
        }
        if analysis.correctCount == 0 { return T("child.head.none") }
        return T("home.right", analysis.correctCount, analysis.gradedCount)
    }

    /// Was das Zeichen auf dem Blatt heißt, das zum Hauptknopf gehört.
    static func legend(_ analysis: CorrectionAnalysis, understood: Bool) -> String? {
        switch job(analysis, understood: understood) {
        case .clarify?: return T("sign.legend.yellow")
        case .decide?: return T("sign.legend.dashed")
        case nil: return nil
        }
    }

    /// Die eine Frage, zu der der Hauptknopf führt: nach dem Stand das Zweitgrößte auf der Seite.
    @ViewBuilder private func nextQuestion(_ work: Correction, _ analysis: CorrectionAnalysis) -> some View {
        switch job {
        case .clarify(let index)?:
            Button { Haptics.tick(); thinking = work } label: {
                MarginRow(.again, vertical: 8) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(HomeView.question(analysis.tasks[index]).keepingSums).sized(20, .semibold).foregroundStyle(Color.ink)
                            .multilineTextAlignment(.leading).wraps()
                        if !typeSize.isLarge { SumPrompt(task: analysis.tasks[index]) }
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        case .decide(let index)?:
            Button { Haptics.tick(); reading = work } label: {
                MarginRow(.open, vertical: 14) {
                    Text(HomeView.openTitle(analysis, index, neutral: isBold)).sized(20, .semibold).foregroundStyle(Color.ink)
                        .multilineTextAlignment(.leading).wraps()
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        case nil:
            EmptyView()
        }
    }

    static func question(_ task: TaskResult) -> String {
        task.thinkQuestion.isEmpty ? T("child.think.default") : task.thinkQuestion
    }

    /// Gelbe Zeile auf dem Foto: gleich zur Denkfrage; gestrichelte: zur Entscheidung; alles andere öffnet die Arbeit.
    private func tapped(_ index: Int, work: Correction, analysis: CorrectionAnalysis) {
        if let task = analysis.tasks[safe: index], !analysis.isOpenWork, task.needsCheck || task.verdict != .correct {
            if task.needsCheck { reading = work } else { thinking = work }
        } else {
            path = [work]
        }
    }

    /// Unterschied in Prozentpunkten zur vorigen fest bewerteten Arbeit im selben Fach für dasselbe Kind; ohne vorige nil.
    static func trend(of correction: Correction, in corrections: [Correction]) -> Double? {
        guard correction.countsForProgress else { return nil }
        let previous = corrections
            .filter { $0.countsForProgress && $0.subject == correction.subject && $0.learner == correction.learner
                && $0.createdAt < correction.createdAt }
            .max { $0.createdAt < $1.createdAt }
        guard let previous else { return nil }
        return correction.percent - previous.percent
    }

    // MARK: Zu tun

    /// Was an der letzten Arbeit noch offen ist: zuerst eine unsicher gelesene Stelle (sonst fragt die App vielleicht nach einem
    /// Fehler, der keiner ist), dann der nächste Fehler, zuletzt Stellen, die niemand lesen konnte.
    enum Job: Equatable { case clarify(Int), decide(Int) }

    static func job(_ analysis: CorrectionAnalysis?, understood: Bool) -> Job? {
        guard let analysis else { return nil }
        let open = analysis.tasksToCheck
        if let unsure = open.first(where: { !analysis.tasks[$0].unreadable }) { return .decide(unsure) }
        if !understood, !analysis.isOpenWork, let mistake = ThinkFlow.order(analysis.tasks).first { return .clarify(mistake) }
        return open.first.map { Job.decide($0) }
    }

    private var job: Job? { HomeView.job(corrections.first?.analysis, understood: corrections.first?.understoodAt != nil) }

    @ViewBuilder private var foot: some View {
        if let latest = corrections.first, let analysis = latest.analysis, let job {
            if typeSize.isLarge {
                VStack(spacing: 12) { jobButton(job, latest, analysis); ScanSideButton(action: onScan) }
            } else {
                // Genau ein nächster Schritt: Er allein ist ein schwarzer Knopf.
                HStack(spacing: 10) { jobButton(job, latest, analysis); ScanSideButton(round: true, action: onScan) }
            }
        } else {
            ScanButton(action: onScan)
        }
    }

    private func jobButton(_ job: Job, _ work: Correction, _ analysis: CorrectionAnalysis) -> some View {
        Button {
            Haptics.tick()
            if case .decide = job { reading = work } else { thinking = work }
        } label: {
            switch job {
            case .clarify(let index):
                if isBold, !typeSize.isLarge {
                    // Eine Zeile: Auf schmalen iPhones oder in langen Sprachen die kurze Fassung.
                    ViewThatFits(in: .horizontal) {
                        Text(HomeView.togetherTitle(analysis, index)).lineLimit(1)
                        Text(HomeView.clarifyTitle(analysis, index))
                    }
                } else {
                    Text(typeSize.isLarge ? HomeView.clarifyTitle(analysis, index) : HomeView.togetherTitle(analysis, index))
                }
            case .decide(let index): Text(HomeView.decideTitle(analysis, index))
            }
        }
        .buttonStyle(InkButtonStyle())
    }

    /// „Aufgabe a klären“; ohne lesbare Nummer die Stelle in der Reihenfolge des Blatts.
    static func clarifyTitle(_ analysis: CorrectionAnalysis, _ index: Int) -> String {
        T("home.clarify", number(analysis, index))
    }

    /// „Aufgabe a gemeinsam klären“; bei großer Schrift die kurze Fassung.
    static func togetherTitle(_ analysis: CorrectionAnalysis, _ index: Int) -> String {
        T("home.clarify.together", number(analysis, index))
    }

    /// „Aufgabe e prüfen“, die Frage „124 oder 144?“ steht darüber.
    static func decideTitle(_ analysis: CorrectionAnalysis, _ index: Int) -> String {
        T("home.decide", number(analysis, index))
    }

    /// „Aufgabe e: 124 oder 144?“
    /// `neutral`: nur die gelesene Zahl, damit die Auswahl nicht die Lösung verrät.
    static func openTitle(_ analysis: CorrectionAnalysis, _ index: Int, neutral: Bool = false) -> String {
        let task: TaskResult = analysis.tasks[index]
        let title: String = neutral ? OpenCheckCard.neutral(task).title : OpenCheckCard.reading(task).title
        return T("home.open.task", number(analysis, index), title)
    }

    private static func number(_ analysis: CorrectionAnalysis, _ index: Int) -> String {
        let number = analysis.tasks[index].number.trimmingCharacters(in: .whitespaces)
        return number.isEmpty ? String(index + 1) : number
    }

    /// Nur, wenn an der letzten Arbeit nichts mehr offen ist, höchstens eine Zeile: eine offene Stelle einer älteren Arbeit, sonst
    /// der nächste Schritt der Nachbereitung.
    @ViewBuilder private func todo(_ latest: Correction) -> some View {
        let open = corrections.first { !$0.isSettled }
        if job == nil, let open, let openAnalysis = open.analysis, let index = openAnalysis.tasksToCheck.first {
            MarginRow(.open, vertical: 10, signOffset: 4) {
                NavigationLink(value: open) {
                    MarginLinkLabel(title: HomeView.openTitle(openAnalysis, index, neutral: isBold), detail: open.displayTitle)
                }
                .buttonStyle(.plain)
            }
        }
        if job == nil && open == nil, let next = FollowUp.nextUp(corrections), let step = FollowUp.nextStep(next) {
            MarginRow(.practise, vertical: 10, signOffset: 4) {
                NavigationLink(value: next) {
                    MarginLinkLabel(title: T("next.\(step.key)"), detail: next.displayTitle)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// Die Rechnung zur wartenden Frage mit leerem Feld. Antippen öffnet die Denkfrage; dort ist das Feld gleich zum Schreiben bereit.
/// Ohne Rechnung, die Margino selbst nachrechnen kann, steht hier nichts.
private struct SumPrompt: View {
    let task: TaskResult

    var body: some View {
        if AnswerCheck.expected(for: task) != nil {
            HStack(spacing: 12) {
                Text(task.question.keepingSums).sized(34, .light).foregroundStyle(Color.ink).lineLimit(1).minimumScaleFactor(0.5)
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Color.ink, lineWidth: 2)
                    .frame(width: 104, height: 56)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("think.field.a11y", task.question))
        }
    }
}

/// „4 von 6 stimmen“ in einer Zeile; passt sie bei großer Schrift nicht ganz, etwas kleiner, erst dann mit Umbruch.
struct StateHeadline: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            Text(text).sized(32, .bold).lineLimit(1)
            Text(text).sized(26, .bold).lineLimit(1)
            Text(text).sized(23, .bold).lineLimit(1)
            Text(text).sized(26, .bold).wraps()
        }
        .foregroundStyle(Color.ink)
        .accessibilityAddTraits(.isHeader)
    }
}

extension Correction {
    /// Thema, ohne Thema das Fach.
    var displayTitle: String { topic.isEmpty ? subject.title : topic }
}

extension Date {
    /// „heute“, „gestern“, sonst „12. November“, in der Sprache der App.
    func dayWord(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> String {
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: self), to: calendar.startOfDay(for: now)).day ?? 0
        guard days == 0 || days == 1 else { return longDay }
        let formatter = RelativeDateTimeFormatter()
        formatter.dateTimeStyle = .named
        formatter.locale = AppSprache.locale
        return formatter.localizedString(from: DateComponents(day: -days))
    }
}

extension String {
    /// Erster Buchstabe groß („Heute“ am Zeilenanfang).
    var capitalizedStart: String { prefix(1).uppercased() + dropFirst() }
}

extension FollowUpStep {
    var key: String {
        switch self {
        case .discuss: return "discuss"
        case .understand: return "understand"
        case .practice: return "practice"
        case .repeatLater: return "repeat"
        }
    }
}
